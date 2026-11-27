-keep class com.hikvision.scannerservice.** { *; }
-keep class com.hikvision.scanner.** { *; }
-keepclassmembers class * implements android.os.IInterface {
    public static *** asInterface(android.os.IBinder);
}
