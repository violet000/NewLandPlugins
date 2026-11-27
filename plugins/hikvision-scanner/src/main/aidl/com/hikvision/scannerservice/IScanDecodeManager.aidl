// IScannerInterface.aidl
package com.hikvision.scannerservice;

// Declare any non-default types here with import statements
import com.hikvision.scannerservice.IScanDataListener;

interface IScanDecodeManager {
      /**
       * 注册监听
       * @return
       */
      void registerListener(IScanDataListener listener);

      /**
       * 反注册监听
       */
      void unregisterListener(IScanDataListener listener);

      /**
       * 解码；fileType：类型传3；filePath：图片路径（当前仅支持1280*800的jpg图片）
       */
      void scanExtDecodeImg(int fileType, String filePath);
}
