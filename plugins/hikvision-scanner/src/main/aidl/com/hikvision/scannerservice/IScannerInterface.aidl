// IScannerInterface.aidl
package com.hikvision.scannerservice;

// Declare any non-default types here with import statements

interface IScannerInterface {

        /**
         * 设置扫码开关
         * @param scanSwitch true-开启  false-关闭
         * @return 0-成功  -1-失败
         */
        int setScanSwitch(boolean scanSwitch);

        /**
         * 获取扫码开关
         * @return true-开启  false-关闭
         */
        boolean isScanSwitch();

        /**
         * 设置是否开启提示音
         * @param tone true-开启  false-关闭
         * @return 0-成功  -1-失败
         */
        int setTone(boolean tone);

        /**
         * 获取是否打开提示音
         * @return true-开启  false-关闭
         */
        boolean isTone();

        /**
         * 设置是否开启震动
         * @param vibrate true-开启  false-关闭
         * @return 0-成功  -1-失败
         */
        int setVibrate(boolean vibrate);

        /**
         * 获取是否开启震动
         * @return  true-开启  false-关闭
         */
        boolean isVibrate();

        /**
         * 设置是否开启连续扫码
         * @param continuousScan true-开启  false-关闭
         * @return 0-成功  -1-失败
         */
        int setContinuousScan(boolean continuousScan);

        /**
         * 获取是否开启连续扫码
         * @return true-开启  false-关闭
         */
        boolean isContinuousScan();

        /**
         * 设置扫码超时(连续扫码无效)
         * @param scanTimeout 超时时间，取值范围0~10（s）
         *        0为按键松开停止
         * @return 0-成功  -1-失败
         */
        int setScanTimeout(String scanTimeout);

        /**
         * 获取扫码超时
         * @return 超时时间
         */
        String getScanTimeout();

        /**
         * 设置扫码间隔
         * @param scanInterval 扫码间隔，取值范围10~2000（ms）
         * @return 0-成功  -1-失败
         */
        int setScanInterval(String scanInterval);

        /**
         * 获取扫码间隔
         * @return 扫码间隔
         */
        String getScanInterval();

        /**
         * 设置输出模式
         * @param outputMode 输出模式
         *                  0-焦点
         *                  1-覆盖
         *                  4-不输出
         * @return 0-成功  -1-失败
         */
        int setOutputMode(String outputMode);

        /**
         * 获取输出模式
         * @return 输出模式
         */
        String getOutputMode();

        /**
         * 设置广播动作
         * @param broadcastAction 广播动作
         * @return 0-成功  -1-失败
         */
        int setBroadcastAction(String broadcastAction);

        /**
         * 获取广播动作
         * @return 广播动作
         */
        String getBroadcastAction();

        /**
         * 设置广播数据标签
         * @param broadcastDataLabel 广播数据标签
         * @return 0-成功  -1-失败
         */
        int setBroadcastDataLabel(String broadcastDataLabel);

        /**
         * 获取广播数据标签
         * @return 广播数据标签
         */
        String getBroadcastDataLabel();

        /**
         * 设置结束补充符
         * @param endSupplement 结束补充符
         *                  0-无
         *                  1-回车
         *                  2-制表
         *                  3-空格
         * @return 0-成功  -1-失败
         */
        int setEndSupplement(String endSupplement);

        /**
         * 获取结束补充符
         * @return 结束补充符
         */
        String getEndSupplement();

        /**
         * 设置补充模式
         * @param supplementMode 补充模式
         *                  0-键盘
         *                  1-符号
         *                  2-输入法
         * @return 0-成功  -1-失败
         */
        int setSupplementMode(String supplementMode);

        /**
         * 获取补充模式
         * @return 补充模式
         */
        String getSupplementMode();

        /**
         * 设置过滤前缀
         * @param filterPrefix 过滤前缀
         * @return 0-成功  -1-失败
         */
        int setFilterPrefix(String filterPrefix);

        /**
         * 获取过滤前缀
         * @return 过滤前缀
         */
        String getFilterPrefix();

        /**
         * 设置过滤后缀
         * @param filterSuffix 过滤后缀
         * @return 0-成功  -1-失败
         */
        int setFilterSuffix(String filterSuffix);

        /**
         * 获取过滤后缀
         * @return 过滤后缀
         */
        String getFilterSuffix();

        /**
         * 设置最短条码数
         * @param minCodeLength 最短条码数，取值范围0~4096
         * @return 0-成功  -1-失败
         */
        int setMinCodeLength(String minCodeLength);

        /**
         * 获取最短条码数
         * @return 最短条码数
         */
        String getMinCodeLength();

        /**
         * 设置最长条码数
         * @param maxCodeLength 最长条码数，取值范围0~4096
         * @return 最长条码数
         */
        int setMaxCodeLength(String maxCodeLength);

        /**
         * 获取最长条码数
         * @return 最长条码数
         */
        String getMaxCodeLength();

        /**
         * 设置重复过滤超时
         * @param filterTimeout 重复过滤超时，取值范围0~10（s），其中0代表关闭
         * @return 0-成功  -1-失败
         */
        int setFilterTimeout(String filterTimeout);

        /**
         * 获取重复过滤超时
         * @return 重复过滤超时
         */
        String getFilterTimeout();

        /**
         * 开始/结束扫码 可直接使用广播开关扫码
         * 功能已不适用于SDK版本号2以上版本
         */
        void scan();

        /**
         * 设置条码
         * @param list 条码列表
         * @return 0-成功  -1-失败
         */
        int setBarCode(in List<String> list);

        /**
         * 获取条码列表
         * @return 条码列表
         */
        List<String> getBarCode();

        /**
         * 获取SDK版本号
         * @return SDK版本号
         */
        long getSdkVersion();

        /**
         * 设置触发方式
         * @param mode 触发方式
         *             0-左侧扫码键
         *             1-右侧扫码键
         *             2-左右都支持
         * @return 0-成功  -1-失败
         */
        int setTriggerMode(String mode);

        /**
         * 获取触发方式
         * @return 触发方式
         */
        String getTriggerMode();

        /**
         * 设置是否开启指示灯
         * @param lamp true-开启  false-关闭
         * @return 0-成功  -1-失败
         */
        int setLamp(boolean lamp);

        /**
         * 获取是否开启指示灯
         * @return  true-开启  false-关闭
         */
        boolean isLamp();

        /**
         * 设置广播开关
         * @param broadcastSwitch true-开启  false-关闭
         * @return 0-成功  -1-失败
         */
        int setBroadcastSwitch(boolean broadcastSwitch);

        /**
         * 获取广播开关
         * @return true-开启  false-关闭
         */
        boolean isBroadcastSwitch();

        /**
         * 设置原始数据
         * @param broadcastRawData 原始数据
         * @return 0-成功  -1-失败
         */
        int setBroadcastRawData(String broadcastRawData);

        /**
         * 获取原始数据
         * @return 原始数据
         */
        String getBroadcastRawData();

        /**
         * 设置类型
         * @param broadcastCodeType 类型
         * @return 0-成功  -1-失败
         */
        int setBroadcastCodeType(String broadcastCodeType);

        /**
         * 获取类型
         * @return 类型
         */
        String getBroadcastCodeType();

        /**
         * 设置类型名称
         * @param broadcastCodeTypeName 类型名称
         * @return 0-成功  -1-失败
         */
        int setBroadcastCodeTypeName(String broadcastCodeTypeName);

        /**
         * 获取类型名称
         * @return 类型名称
         */
        String getBroadcastCodeTypeName();

        /**
         * 设置开始广播
         * @param broadcastStart 开始广播
         * @return 0-成功  -1-失败
         */
        int setBroadcastStart(String broadcastStart);

        /**
         * 获取开始广播
         * @return 开始广播
         */
        String getBroadcastStart();

        /**
         * 设置结束广播
         * @param broadcastEnd 结束广播
         * @return 0-成功  -1-失败
         */
        int setBroadcastEnd(String broadcastEnd);

        /**
         * 获取结束广播
         * @return 结束广播
         */
        String getBroadcastEnd();

        /**
         * 设置添加前缀
         * @param addPrefix 添加前缀
         * @return 0-成功  -1-失败
         */
        int setAddPrefix(String addPrefix);

        /**
         * 获取添加前缀
         * @return 添加前缀
         */
        String getAddPrefix();

        /**
         * 设置添加后缀
         * @param addSuffix 添加后缀
         * @return 0-成功  -1-失败
         */
        int setAddSuffix(String addSuffix);

        /**
         * 获取添加后缀
         * @return 添加后缀
         */
        String getAddSuffix();

        /**
         * 设置截取方式
         * @param captureMode 截取方式
         *                  0-按位置
         *                  1-字符串
         * @return 0-成功  -1-失败
         */
        int setCaptureMode(String captureMode);

        /**
         * 获取截取方式
         * @return 截取方式
         */
        String getCaptureMode();

        /**
         * 设置开始截取位置
         * @param startPosition 开始截取位置
         * @return 0-成功  -1-失败
         */
        int setCaptureStartPosition(String startPosition);

        /**
         * 获取开始截取位置
         * @return 开始截取位置
         */
        String getCaptureStartPosition();

        /**
         * 设置结束截取位置
         * @param endPosition 结束截取位置
         * @return 0-成功  -1-失败
         */
        int setCaptureEndPosition(String endPosition);

        /**
         * 获取结束截取位置
         * @return 结束截取位置
         */
        String getCaptureEndPosition();

        /**
         * 设置开始截取字符
         * @param startCharacter 开始截取字符
         * @return 0-成功  -1-失败
         */
        int setCaptureStartCharacter(String startCharacter);

        /**
         * 获取开始截取字符
         * @return 开始截取字符
         */
        String getCaptureStartCharacter();

        /**
         * 设置结束截取字符
         * @param endCharacter 结束截取字符
         * @return 0-成功  -1-失败
         */
        int setCaptureEndCharacter(String endCharacter);

        /**
         * 获取结束截取字符
         * @return 结束截取字符
         */
        String getCaptureEndCharacter();

        /**
         * 设置字符替换原始字符
         * @param originalCharacter 字符替换原始字符
         * @return 0-成功  -1-失败
         */
        int setOriginalCharacter(String originalCharacter);

        /**
         * 获取字符替换原始字符
         * @return 字符替换原始字符
         */
        String getOriginalCharacter();

        /**
         * 设置字符替换目标字符
         * @param replacedCharacter 字符替换目标字符
         * @return 0-成功  -1-失败
         */
        int setReplacedCharacter(String replacedCharacter);

        /**
         * 获取字符替换目标字符
         * @return 字符替换目标字符
         */
        String getReplacedCharacter();

        /**
         * 设置编码格式
         * @param codeFormat 编码格式
         *                  1-自动
         *                  2-UTF-8
         *                  4-GB2312
         *                  8-GBK
         *                  9-Shift_JIS
         *                  10-BIG5
         *                  11-ISO-8859-1
         *                  12-windows-1252
         *                  13-windows-874
         *                  14-EUC-JP
         *                  0-base64数据
         * @return 0-成功  -1-失败
         */
        int setCodeFormat(String codeFormat);

        /**
         * 获取编码格式
         * @return 编码格式
         */
        String getCodeFormat();

        /**
         *
         * 以下配置，23 版本后支持配置功能
         *
         * 设置连续扫码超时时间
         * @param scanTimeout 取值范围2-999999（s）
         * @return  0-成功  -1-失败
         */
        int setScanTimeoutContinuous(String scanTimeout);

        /**
         * 获取连续扫码超时时间
         * @return 连续扫码超时时间
         */
        String getScanTimeoutContinuous();

        /**
         * toneSelect 设置提示音选择
         *              0-尖锐
         *              1-柔和
         * @return  0-成功  -1-失败
         */
        int setToneSelect(String toneSelect);

        /**
         * 获取提示音选择
         * @return 提示音选择
         */
        String getToneSelect();

        /**
         * 设置扫码区域
         * @param scanArea
         *        0-全帧扫码
         *        1-中心扫码
         * @return  0-成功  -1-失败
         */
        int setScanArea(String scanArea);

        /**
         * 获取扫码区域
         * @return 0-全帧扫码  1-中心扫码
         */
        String getScanArea();

        /**
         * 设置过滤内容相同条码（连续扫码）
         * @param true-开启  false-关闭
         * @return  0-成功  -1-失败
         */
        int setFilterSwitch(boolean filterSwitch);

        /**
         * 获取过滤内容相同条码（连续扫码）
         * @return true-开启  false-关闭
         */
        boolean isFilterSwitch();

        /**
         * 设置扫码个数
         * @param scanNumber 取值范围 1-200
         * @return  0-成功  -1-失败
         */
        int setScanNumber(String scanNumber);

        /**
         * 获取扫码个数
         * @return 扫码个数
         */
        String getScanNumber();

        /**
         * 设置补光灯开关
         * @param true-开启  false-关闭
         * @return  0-成功  -1-失败
         */
        int setFillLight(boolean fillLight);

        /**
         * 获取补光灯
         * @return true-开启  false-关闭
         */
        boolean isFillLight();

        /**
         * 设置补光灯强度
         * @param strength，取值范围 1-10
         * @return  0-成功  -1-失败
         */
        int setStrength(String strength);

        /**
         * 获取补光灯强度
         * @return 补光灯强度
         */
        String getStrength();

        /**
         * 设置激光灯开关
         * @param true-开启  false-关闭
         * @return  0-成功  -1-失败
         */
        int setLaserLight(boolean laserLight);

        /**
         * 获取激光灯开关
         * @return true-开启  false-关闭
         */
        boolean isLaserLight();

        /**
         * 设置曝光模式
         * @param 0-手动曝光  1-自动曝光
         * @return  0-成功  -1-失败
         */
        int setExposure(String exposure);

        /**
         * 获取曝光模式
         * @return 0-手动曝光  1-自动曝光
         */
        String getExposure();

        /**
         * 设置曝光时间
         * @param 取值范围 60-2000 (us)
         * @return  0-成功  -1-失败
         */
        int setExposureTime(String exposureTime);

        /**
         * 获取曝光时间
         * @return  60-2000 (us)
         */
        String getExposureTime();

        /**
         * 设置曝光增益
         * @param 取值范围 1-15
         * @return  0-成功  -1-失败
         */
        int setExposureGain(String exposureGain);

        /**
         * 获取曝光增益
         * @return 曝光增益
         */
        String getExposureGain();

        /**
         * 设置目标图像亮度
         * @param 取值范围 0-200
         * @return  0-成功  -1-失败
         */
        int setScanStrengthLight(String scanStrengthLight);

        /**
         * 获取目标图像亮度
         * @return 目标图像亮度
         */
        String getScanStrengthLight();

        /**
         * 设置读码模式
         * @param 取值范围 0-均衡模式  1-高性能模式  2-快速模式
         * @return  0-成功  -1-失败
         */
        int setScanReadCodeMode(String scanReadCodeMode);

        /**
         * 获取读码模式
         * @return 0-均衡模式  1-高性能模式  2-快速模式
         */
        String getScanReadCodeMode();

        /**
         * 设置场景配置
         * @param 取值范围 0-自动  1-标准  2-日光  3-屏幕
         * @return  0-成功  -1-失败
         */
        int setScanScenarioConfig(String scanScenarioConfig);

        /**
         * 获取场景配置
         * @return 0-自动  1-标准  2-日光  3-屏幕
         */
        String getScanScenarioConfig();

        /**
         * 设置颜色翻转
         * @param 取值范围 0-白底黑码  1-黑底白码  2-自动
         * @return  0-成功  -1-失败
         */
        int setScanColorInversion(String scanColorInversion);

        /**
         * 获取颜色翻转
         * @return 0-白底黑码  1-黑底白码  2-自动
         */
        String getScanColorInversion();

        /**
         * toneSelect 设置节能模式
         * @param true-开启  false-关闭
         * @return  0-成功  -1-失败
         */
        int setPowerSaving(boolean powerSaving);

        /**
         * 获取节能模式
         * @return true-开启  false-关闭
         */
        boolean isPowerSaving();

        /**
         * toneSelect 设置网址跳转开关
         * @param true-开启  false-关闭
         * @return  0-成功  -1-失败
         */
        int setUrlJump(boolean urlJump);

        /**
         * 获取网址跳转开关
         * @return true-开启  false-关闭
         */
        boolean isUrlJump();
        /**
         * toneSelect 设置扫码预览
         * @param true-开启  false-关闭
         * @return  0-成功  -1-失败
         */
        int setDisplayEnable(boolean displayEnable);

        /**
         * 获取扫码预览
         * @return true-开启  false-关闭
         */
        boolean isDisplayEnable();

        /**
         * toneSelect 设置无码存图
         * @param true-开启  false-关闭
         * @return  0-成功  -1-失败
         */
        int setCodelessCap(boolean codelessCap);

        /**
         * 获取无码存图
         * @return true-开启  false-关闭
         */
        boolean isCodelessCap();

        /**
         * toneSelect 设置GS1开关
         * @param true-开启  false-关闭
         * @return  0-成功  -1-失败
         */
        int setGs1(boolean Gs1);

        /**
         * 获取GS1开关
         * @return true-开启  false-关闭
         */
        boolean isGs1();

        /**
         * toneSelect 设置一维码校验处理
         * @param true-开启  false-关闭
         * @return  0-成功  -1-失败
         */
        int setCheckBit1D(boolean checkBit1D);

        /**
         * 获取一维码校验处理
         * @return true-开启  false-关闭
         */
        boolean isCheckBit1D();

        /**
         * 设置扫码数据导出开关
         * @param true-开启  false-关闭
         * @return  0-成功  -1-失败
         */
        int setScanLogEnabled(boolean scanLogEnabled);

        /**
         * 获取扫码数据导出开关
         * @return true-开启  false-关闭
         */
        boolean isScanLogEnabled();

        /**
         * 以下配置为扫码2.4.0以后版本支持功能
         * 设置连续扫码次数
         * @param 取值范围 0~100万 0为关闭
         * @return  0-成功  -1-失败
         */
        int setScanContinuousCount(String scanContinuousCount);

        /**
         * 获取连续扫码次数
         * @return 扫码次数
         */
        String getScanContinuousCount();

        /**
         * 设置连续扫码快捷启动（同时按住扫码键启动连续扫码）
         * @param true-开启  false-关闭
         * @return  0-成功  -1-失败
         */
        int setScanContinuousQuickLaunch(boolean scanContinuousQuickLaunch);

        /**
         * 获取连续扫码快捷启动开关
         * @return true-开启  false-关闭
         */
        boolean isScanContinuousQuickLaunch();

        /**
         * 设置按键松开识别开关
         * @param true-开启  false-关闭
         * @return  0-成功  -1-失败
         */
        int setScanKeyLoosenRecognition(boolean scanKeyLoosenRecognition);

        /**
         * 获取按键松开识别开关
         * @return true-开启  false-关闭
         */
        boolean isScanKeyLoosenRecognition();

        /**
         * 设置扫码图片数据开关
         * @param true-开启  false-关闭
         * @return  0-成功  -1-失败
         */
        int setScanJpeg(boolean scanJpeg);

        /**
         * 获取扫码图片数据开关
         * @return true-开启  false-关闭
         */
        boolean isScanJpeg();

        /**
         * @param broadcastScanJpeg 扫码图片数据广播标签
         * @return  0-成功  -1-失败
         */
        int setBroadcastScanJpeg(String broadcastScanJpeg);

        /**
         * @return 获取扫码图片数据广播标签
         */
        String getBroadcastScanJpeg();

        /**
         * 扫码图片数据广播图片编码格式
         * @param 0-Bitmap封装 1-Base64
         * @return  0-成功  -1-失败
         */
        int setBroadcastScanJpegEncoding(String broadcastScanJpegEncoding);

        /**
         * 获取扫码图片数据广播图片编码格式
         * @return 0-Bitmap封装 1-Base64
         */
        String getBroadcastScanJpegEncoding();

        /**
         * toneSelect 设置AIM前缀开关
         * @param true-开启  false-关闭
         * @return  0-成功  -1-失败
         */
        int setAimPrefix(boolean aimPrefix);

        /**
         * 获取AIM前缀开关
         * @return true-开启  false-关闭
         */
        boolean isAimPrefix();

        /**
         * 设置更多字符替换规则
         * @param json: a:原始字符 b:目标字符
         *   [{\"a\":\"value1\",\"b\":\"value1\"},{\"a\":\"value2\",\"b\":\"value2\"}]
         * @return  0-成功  -1-失败
         */
        int setReplaceCharactersMore(String replaceCharactersMore);

        /**
         * @return 获取更多字符替换规则
         */
        String getReplaceCharactersMore();

        /**
         * 设置输入特定编码格式输出
         * @param 用于java中new String的编码格式,类似UTF-8
         * @return  0-成功  -1-失败
         */
        int setInputCodeFormat(String inputCodeFormat);

        /**
         * @return 获取输入特定编码格式输出
         */
        String getInputCodeFormat();

        /**
         * 设置预置码数配置
         * @param 范围0-200
         * @return  0-成功  -1-失败
         */
        int setScanPresetCodeNum(String scanPresetCodeNum);

        /**
         * 获取预置码数配置
         * @return 范围0-200
         */
        String getScanPresetCodeNum();

        /**
         * 设置多条码连接符
         * @param 可自定义参数，其中：\0 - 无；\n-回车；" " - 空格
         * @return  0-成功  -1-失败
         */
        int setScanMultiCodeConnector(String scanMultiCodeConnector);

        /**
         * 获取扫码数据导出开关
         * @return 自定义参数，\0 - 无；\n-回车；" " - 空格
         */
        String getScanMultiCodeConnector();

        /**
         * 设置自动模式下限制最大曝光时间
         * @param 60-8000
         * @return  0-成功  -1-失败
         */
        int setAutoMaximumLimitExposureTime(String autoMaximumLimitExposureTime);

        /**
         * @return 获取自动模式下限制最大曝光时间
         */
        String getAutoMaximumLimitExposureTime();

        /**
         * 设置存图图片格式选择
         * @param 0-RAW 1-JPG
         * @return  0-成功  -1-失败
         */
        int setImgFormat(String imgFormat);

        /**
         * 获取存图图片格式选择
         * @return 0-RAW 1-JPG
         */
        String getImgFormat();

        /**
         * 设置图片循环覆盖张数
         * @param 10~10000
         * @return  0-成功  -1-失败
         */
        int setImgCyclicCovering(String imgCyclicCovering);

        /**
         * @return 获取图片循环覆盖张数 10~10000
         */
        String getImgCyclicCovering();

        /**
         * 设置识别存图开关
         * @param true-开启  false-关闭
         * @return  0-成功  -1-失败
         */
        int setRecognitionStockPicture(boolean recognitionStockPicture);

        /**
         * 获取识别存图开关
         * @return true-开启  false-关闭
         */
        boolean isRecognitionStockPicture();

        /**
         * 设置非节能模式时间配置
         * @param 100~60000
         * @return  0-成功  -1-失败
         */
        int setPowerSavingUnTime(String powerSavingUnTime);

        /**
         * 获取非节能模式时间配置
         * @return 100~60000
         */
        String getPowerSavingUnTime();

        /**
         * 设置一维码详细配置,每个码制的范围0,4096
         * @param
         * 11个一维码
         * 0,4096;0,4096;0,4096;0,4096;0,4096;0,4096;0,4096;0,4096;0,4096;0,4096;0,4096
         * ean;codabar;itf;matrix;msi;code11;ind25;code39;code93;code128;chinapost
         * @return  0-成功  -1-失败
         */
        int setScanCodeDetailedConfigOne(String scanCodeDetailedConfigOne);

        /**
         * 获取一维码详细配置
         * @return true-开启  false-关闭
         */
        String getScanCodeDetailedConfigOne();

        /**
         * 设置二维码详细配置,每个码制的范围0,4096
         * @param
         * 8个二维码
         * 0,4096;0,4096;0,4096;0,4096;0,4096;0,4096;0,4096;0,4096
         * dm:qr:MicroQR;Aztec;Hanxin;pdf417;micropdf417;maxicode
         * @return  0-成功  -1-失败
         */
        int setScanCodeDetailedConfigTwo(String scanCodeDetailedConfigTwo);

        /**
         * 获取二维码详细配置
         * @return true-开启  false-关闭
         */
        String getScanCodeDetailedConfigTwo();

        /**
         * 设置预置广播配置
         * @param  广播标签##数据标签
         * @return  0-成功  -1-失败
         */
        int setScanBroadcastOut(String scanBroadcastOut);

        /**
         * 获取预置广播配置
         * @return 广播标签##数据标签
         */
        String getScanBroadcastOut();
}
