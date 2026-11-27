package com.newland.plugins.hikvision;

import com.newland.plugins.core.HardwarePlugin;
import com.newland.plugins.core.PluginCategory;

public final class HikvisionScannerPlugin implements HardwarePlugin {

    public static final String ID = "hikvision-scanner";

    @Override
    public String id() {
        return ID;
    }

    @Override
    public String displayName() {
        return "Hikvision Infrared Scanner";
    }

    @Override
    public PluginCategory category() {
        return PluginCategory.BARCODE_SCANNER;
    }

    @Override
    public String artifactId() {
        return ID;
    }
}
