package com.hikvision.scanner;

import android.content.BroadcastReceiver;
import android.content.ComponentName;
import android.content.Context;
import android.content.Intent;
import android.content.IntentFilter;
import android.content.ServiceConnection;
import android.os.Build;
import android.os.Bundle;
import android.os.Handler;
import android.os.IBinder;
import android.os.Looper;
import android.os.RemoteException;
import android.util.Log;

import com.hikvision.scannerservice.IScanDataListener;
import com.hikvision.scannerservice.IScanDecodeManager;
import com.hikvision.scannerservice.IScannerInterface;

import java.nio.charset.StandardCharsets;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.atomic.AtomicBoolean;

/**
 * Hikvision infrared barcode scanner facade.
 * Controls the system scan service over AIDL and starts/stops decode with
 * the same broadcast actions used by {@code scandemo}.
 * <p>
 * API shape matches {@code com.hc.n1scanner.N1Scanner}:
 * {@link #open()} / {@link #startScan()} / {@link #stopScan()} / {@link #close()}.
 */
public class HikvisionScanner {

    public static final String SERVICE_PACKAGE = "com.hikvision.scannerservice";
    public static final String ACTION_SCANNER_SERVICE = "android.intent.action.SCANNER_SERVICE";
    public static final String ACTION_SCANNER_SERVICE_DECODE =
            "android.intent.action.SCANNER_SERVICE_DECODE";

    /** Default result broadcast action (扫码工具 → 输出配置). */
    public static final String ACTION_SCAN_OUTPUT = "android.intent.ACTION_SCAN_OUTPUT";
    /** Default barcode extra key. */
    public static final String CODE_LABEL = "barcode";
    public static final String RAW_DATA_LABEL = "rawData";
    public static final String CODE_TYPE_LABEL = "codeType";
    public static final String CODE_TYPE_NAME_LABEL = "codeTypeName";

    /** Default start / stop control broadcasts (扫码工具 → 扫码配置). */
    public static final String ACTION_SCAN_START = "android.intent.ACTION_SCAN_START";
    public static final String ACTION_SCAN_STOP = "android.intent.ACTION_SCAN_STOP";

    /** Output mode: do not inject into the focused field; deliver via broadcast only. */
    public static final String OUTPUT_MODE_NONE = "4";

    private static final String TAG = "HikvisionScanner";
    private static final long BIND_TIMEOUT_MS = 3000L;

    public interface OnScanResultListener {
        void onScanResult(byte[] data, int length);
    }

    public interface OnConnectionListener {
        void onConnected();

        void onDisconnected();
    }

    public interface OnDecodeResultListener {
        /**
         * @param json payload from {@link IScanDataListener#onScanDataChange(String)}
         */
        void onDecodeResult(String json);
    }

    private final Context appContext;
    private final Handler mainHandler = new Handler(Looper.getMainLooper());
    private final Object sessionLock = new Object();
    private final AtomicBoolean receiverRegistered = new AtomicBoolean(false);

    private OnScanResultListener listener;
    private OnConnectionListener connectionListener;
    private OnDecodeResultListener decodeListener;

    private volatile IScannerInterface scanner;
    private volatile IScanDecodeManager decodeManager;
    private volatile boolean opened;
    private volatile boolean binding;
    private volatile boolean scanning;
    private volatile boolean oneShot;
    private volatile boolean oneShotEmitted;
    private volatile boolean continuousRequested;
    private volatile CountDownLatch bindLatch;

    private String outputAction = ACTION_SCAN_OUTPUT;
    private String codeLabel = CODE_LABEL;
    private String startAction = ACTION_SCAN_START;
    private String stopAction = ACTION_SCAN_STOP;

    private final ServiceConnection scannerConnection = new ServiceConnection() {
        @Override
        public void onServiceConnected(ComponentName name, IBinder service) {
            final IScannerInterface api = IScannerInterface.Stub.asInterface(service);
            scanner = api;
            binding = false;
            // setScanSwitch creates the decode engine and can block; keep it off main.
            new Thread(() -> {
                applyDefaultConfig(api);
                if (continuousRequested) {
                    try {
                        api.setContinuousScan(true);
                    } catch (RemoteException e) {
                        Log.w(TAG, "restore continuous failed", e);
                    }
                }
            }, "hik-scan-cfg").start();
            CountDownLatch latch = bindLatch;
            if (latch != null) {
                latch.countDown();
            }
            OnConnectionListener cb = connectionListener;
            if (cb != null) {
                mainHandler.post(cb::onConnected);
            }
            Log.i(TAG, "scanner service connected");
        }

        @Override
        public void onServiceDisconnected(ComponentName name) {
            scanner = null;
            binding = false;
            opened = false;
            scanning = false;
            OnConnectionListener cb = connectionListener;
            if (cb != null) {
                mainHandler.post(cb::onDisconnected);
            }
            Log.w(TAG, "scanner service disconnected");
        }
    };

    private final ServiceConnection decodeConnection = new ServiceConnection() {
        @Override
        public void onServiceConnected(ComponentName name, IBinder service) {
            decodeManager = IScanDecodeManager.Stub.asInterface(service);
            try {
                decodeManager.registerListener(decodeStub);
            } catch (RemoteException e) {
                Log.e(TAG, "register decode listener failed", e);
            }
            Log.i(TAG, "decode service connected");
        }

        @Override
        public void onServiceDisconnected(ComponentName name) {
            decodeManager = null;
            Log.w(TAG, "decode service disconnected");
        }
    };

    private final IScanDataListener.Stub decodeStub = new IScanDataListener.Stub() {
        @Override
        public void onScanDataChange(String data) {
            OnDecodeResultListener cb = decodeListener;
            if (cb != null) {
                mainHandler.post(() -> cb.onDecodeResult(data));
            }
        }
    };

    private final BroadcastReceiver scanResultReceiver = new BroadcastReceiver() {
        @Override
        public void onReceive(Context context, Intent intent) {
            if (intent == null || !outputAction.equals(intent.getAction())) {
                return;
            }
            if (!scanning || oneShotEmitted) {
                return;
            }
            Bundle extras = intent.getExtras();
            if (extras == null) {
                return;
            }
            String barcode = extras.getString(codeLabel);
            if (barcode == null || barcode.isEmpty()) {
                barcode = extras.getString(RAW_DATA_LABEL);
            }
            if (barcode == null || barcode.isEmpty()) {
                return;
            }
            if (oneShot) {
                oneShotEmitted = true;
                scanning = false;
                sendControlBroadcast(stopAction);
            }
            OnScanResultListener current = listener;
            if (current == null) {
                return;
            }
            byte[] out = barcode.getBytes(StandardCharsets.UTF_8);
            current.onScanResult(out, out.length);
        }
    };

    public HikvisionScanner(Context context) {
        if (context == null) {
            throw new IllegalArgumentException("context required");
        }
        this.appContext = context.getApplicationContext();
    }

    public void setListener(OnScanResultListener listener) {
        this.listener = listener;
    }

    public void setConnectionListener(OnConnectionListener connectionListener) {
        this.connectionListener = connectionListener;
    }

    public void setDecodeListener(OnDecodeResultListener decodeListener) {
        this.decodeListener = decodeListener;
    }

    /**
     * Override broadcast actions / labels when the device tool is not on defaults.
     */
    public void setBroadcastConfig(String outputAction, String codeLabel,
                                   String startAction, String stopAction) {
        if (outputAction != null && !outputAction.isEmpty()) {
            this.outputAction = outputAction;
        }
        if (codeLabel != null && !codeLabel.isEmpty()) {
            this.codeLabel = codeLabel;
        }
        if (startAction != null && !startAction.isEmpty()) {
            this.startAction = startAction;
        }
        if (stopAction != null && !stopAction.isEmpty()) {
            this.stopAction = stopAction;
        }
    }

    /**
     * Register the result receiver and bind {@link IScannerInterface}.
     * Start/stop already works through broadcasts (same as scandemo); AIDL is
     * used to force broadcast output defaults once the service connects.
     * <p>
     * Safe on the main thread: does not block waiting for {@code bindService}.
     * Off the main thread it waits up to {@link #BIND_TIMEOUT_MS} for the binder.
     */
    public boolean open() {
        CountDownLatch waitLatch = null;
        synchronized (sessionLock) {
            ensureReceiverRegistered();
            if (opened && scanner != null) {
                return true;
            }
            opened = true;
            if (scanner != null) {
                final IScannerInterface api = scanner;
                new Thread(() -> applyDefaultConfig(api), "hik-scan-cfg").start();
                return true;
            }
            if (!binding) {
                bindLatch = new CountDownLatch(1);
                waitLatch = bindLatch;
                Intent intent = new Intent(ACTION_SCANNER_SERVICE);
                intent.setPackage(SERVICE_PACKAGE);
                boolean bound;
                try {
                    bound = appContext.bindService(
                            intent, scannerConnection, Context.BIND_AUTO_CREATE);
                } catch (RuntimeException e) {
                    Log.e(TAG, "bind scanner service failed", e);
                    binding = false;
                    bindLatch = null;
                    // Receiver is enough for start/stop; keep opened=true.
                    return true;
                }
                if (!bound) {
                    Log.w(TAG, "bindService returned false; broadcast-only mode");
                    binding = false;
                    bindLatch = null;
                    return true;
                }
                binding = true;
            } else {
                waitLatch = bindLatch;
            }
        }
        if (waitLatch == null || Looper.myLooper() == Looper.getMainLooper()) {
            Log.i(TAG, "open accepted (broadcast ready, AIDL pending=" + binding + ")");
            return true;
        }
        try {
            waitLatch.await(BIND_TIMEOUT_MS, TimeUnit.MILLISECONDS);
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        }
        Log.i(TAG, "open done binder=" + (scanner != null));
        return true;
    }

    /**
     * Open if needed, then fire the start-scan broadcast.
     * Stops automatically after the first barcode (same one-shot feel as N1).
     */
    public boolean startScan() {
        synchronized (sessionLock) {
            return startScanLocked(false);
        }
    }

    /**
     * Open if needed, enable continuous decode on the service, then start.
     * Keeps scanning until {@link #stopScan()} or {@link #close()}.
     */
    public boolean startContinuousScan() {
        synchronized (sessionLock) {
            return startScanLocked(true);
        }
    }

    private boolean startScanLocked(boolean continuous) {
        if (!opened) {
            if (!open()) {
                return false;
            }
        }
        continuousRequested = continuous;
        oneShot = !continuous;
        oneShotEmitted = false;
        try {
            if (scanner != null) {
                scanner.setContinuousScan(continuous);
            }
        } catch (RemoteException e) {
            Log.w(TAG, "setContinuousScan failed", e);
        }
        ensureReceiverRegistered();
        sendControlBroadcast(startAction);
        scanning = true;
        Log.i(TAG, "startScan continuous=" + continuous + " binder=" + (scanner != null));
        return true;
    }

    public boolean stopScan() {
        synchronized (sessionLock) {
            scanning = false;
            oneShotEmitted = true;
            sendControlBroadcast(stopAction);
            if (continuousRequested) {
                try {
                    if (scanner != null) {
                        scanner.setContinuousScan(false);
                    }
                } catch (RemoteException e) {
                    Log.w(TAG, "clear continuous failed", e);
                }
                continuousRequested = false;
            }
            Log.i(TAG, "stopScan");
            return true;
        }
    }

    public void close() {
        synchronized (sessionLock) {
            scanning = false;
            oneShotEmitted = true;
            sendControlBroadcast(stopAction);
            unregisterReceiverQuietly();
            unbindDecodeLocked();
            try {
                if (scanner != null) {
                    try {
                        scanner.setContinuousScan(false);
                    } catch (RemoteException ignored) {
                    }
                }
            } finally {
                safeUnbind(scannerConnection);
                scanner = null;
                binding = false;
                bindLatch = null;
                opened = false;
                continuousRequested = false;
                Log.i(TAG, "close");
            }
        }
    }

    public boolean isOpen() {
        return opened;
    }

    public boolean isBound() {
        return scanner != null;
    }

    public boolean isScanning() {
        return scanning && opened;
    }

    /**
     * Bound AIDL config interface. Null until {@link #open()} succeeds.
     * Use for advanced settings not wrapped by this facade.
     */
    public IScannerInterface getScannerInterface() {
        return scanner;
    }

    public boolean setTone(boolean tone) {
        return invokeConfig(() -> scanner.setTone(tone));
    }

    public boolean setVibrate(boolean vibrate) {
        return invokeConfig(() -> scanner.setVibrate(vibrate));
    }

    public boolean setLamp(boolean lamp) {
        return invokeConfig(() -> scanner.setLamp(lamp));
    }

    public boolean setScanTimeout(int seconds) {
        return invokeConfig(() -> scanner.setScanTimeout(String.valueOf(seconds)));
    }

    public boolean setScanInterval(int millis) {
        return invokeConfig(() -> scanner.setScanInterval(String.valueOf(millis)));
    }

    public long getSdkVersion() {
        IScannerInterface api = scanner;
        if (api == null) {
            return -1L;
        }
        try {
            return api.getSdkVersion();
        } catch (RemoteException e) {
            Log.w(TAG, "getSdkVersion failed", e);
            return -1L;
        }
    }

    /**
     * Bind the external image-decode service (SDK ≥ 24 / tool ≥ 2.4.0).
     * Results arrive on {@link #setDecodeListener(OnDecodeResultListener)}.
     */
    public boolean openDecode() {
        synchronized (sessionLock) {
            if (decodeManager != null) {
                return true;
            }
            Intent intent = new Intent(ACTION_SCANNER_SERVICE_DECODE);
            intent.setPackage(SERVICE_PACKAGE);
            try {
                return appContext.bindService(intent, decodeConnection, Context.BIND_AUTO_CREATE);
            } catch (RuntimeException e) {
                Log.e(TAG, "bind decode service failed", e);
                return false;
            }
        }
    }

    /**
     * Decode a 1280×800 JPG offline. Requires {@link #openDecode()}.
     *
     * @param fileType pass {@code 3} per Hikvision docs
     */
    public boolean decodeImage(int fileType, String filePath) {
        IScanDecodeManager api = decodeManager;
        if (api == null || filePath == null) {
            return false;
        }
        try {
            api.scanExtDecodeImg(fileType, filePath);
            return true;
        } catch (RemoteException e) {
            Log.e(TAG, "decodeImage failed", e);
            return false;
        }
    }

    private void applyDefaultConfig(IScannerInterface api) {
        if (api == null) {
            return;
        }
        try {
            // Enabling scan creates the decode engine; may be slow on some builds.
            api.setScanSwitch(true);
            api.setBroadcastSwitch(true);
            api.setBroadcastAction(outputAction);
            api.setBroadcastDataLabel(codeLabel);
            api.setBroadcastStart(startAction);
            api.setBroadcastEnd(stopAction);
            // Avoid focus/keyboard injection when the host app owns the result.
            api.setOutputMode(OUTPUT_MODE_NONE);
            api.setContinuousScan(false);
        } catch (RemoteException e) {
            Log.w(TAG, "applyDefaultConfig failed", e);
        }
    }

    private void ensureReceiverRegistered() {
        if (receiverRegistered.get()) {
            return;
        }
        IntentFilter filter = new IntentFilter(outputAction);
        filter.setPriority(1000);
        try {
            if (Build.VERSION.SDK_INT >= 33) {
                appContext.registerReceiver(scanResultReceiver, filter, Context.RECEIVER_EXPORTED);
            } else {
                appContext.registerReceiver(scanResultReceiver, filter);
            }
            receiverRegistered.set(true);
        } catch (RuntimeException e) {
            Log.e(TAG, "registerReceiver failed", e);
        }
    }

    private void unregisterReceiverQuietly() {
        if (!receiverRegistered.compareAndSet(true, false)) {
            return;
        }
        try {
            appContext.unregisterReceiver(scanResultReceiver);
        } catch (RuntimeException e) {
            Log.w(TAG, "unregisterReceiver failed", e);
        }
    }

    private void sendControlBroadcast(String action) {
        if (action == null || action.isEmpty()) {
            return;
        }
        try {
            Intent intent = new Intent(action);
            intent.setPackage(SERVICE_PACKAGE);
            appContext.sendBroadcast(intent);
            // Some firmwares only listen without a package; send a second global one.
            appContext.sendBroadcast(new Intent(action));
        } catch (RuntimeException e) {
            Log.e(TAG, "sendBroadcast " + action + " failed", e);
        }
    }

    private void unbindDecodeLocked() {
        IScanDecodeManager api = decodeManager;
        if (api != null) {
            try {
                api.unregisterListener(decodeStub);
            } catch (RemoteException e) {
                Log.w(TAG, "unregister decode listener failed", e);
            }
        }
        safeUnbind(decodeConnection);
        decodeManager = null;
    }

    private void safeUnbind(ServiceConnection connection) {
        try {
            appContext.unbindService(connection);
        } catch (RuntimeException e) {
            Log.w(TAG, "unbind failed", e);
        }
    }

    private interface ConfigCall {
        int run() throws RemoteException;
    }

    private boolean invokeConfig(ConfigCall call) {
        IScannerInterface api = scanner;
        if (api == null) {
            return false;
        }
        try {
            return call.run() == 0;
        } catch (RemoteException e) {
            Log.w(TAG, "config call failed", e);
            return false;
        }
    }
}
