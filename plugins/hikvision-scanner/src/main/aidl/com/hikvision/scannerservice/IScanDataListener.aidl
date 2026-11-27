// IScannerInterface.aidl
package com.hikvision.scannerservice;

// Declare any non-default types here with import statements

interface IScanDataListener {
      /**
       * 获取图片条码数据
       * @return {"ImgPath":"","Raw64":"","State":1,"Type":131,"UserTime":21}
       *  ImgPath 解码图片路径；Raw64：解码数据（Base64类型），可使用Base64解码获取具体数据；State：解码状态，1解码成功，0解码失败；Type：条码类型；UserTime：解码耗时
       */
      void onScanDataChange(String data);
}
