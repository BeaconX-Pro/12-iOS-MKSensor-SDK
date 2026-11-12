//
//  MKBXSOperationID.h
//  MKBXPSeriesSlathf_Example
//
//  Created by aa on 2024/1/16.
//  Copyright © 2024 aadyx2007@163.com. All rights reserved.
//

#ifndef MKBXSOperationID_h
#define MKBXSOperationID_h

typedef NS_ENUM(NSInteger, mk_bxs_taskOperationID) {
    mk_bxs_defaultTaskOperationID,
    
    // ==================== AA01 自定义读取 (0x20 - 0x2F) ====================
    mk_bxs_taskReadMacAddressOperation,                     // 0x20 读取mac地址
    mk_bxs_taskReadThreeAxisDataParamsOperation,            // 0x21 读取三轴传感器参数
    mk_bxs_taskReadResetDeviceByButtonStatusOperation,      // 0x23 读取按键复位功能
    mk_bxs_taskReadTriggeredSlotParamsOperation,            // 0x24 读取触发后通道广播参数
    mk_bxs_taskReadHallSensorStatusOperation,               // 0x25 读取霍尔开关机功能
    mk_bxs_taskReadFirmwareOperation,                       // 0x29 读取固件版本
    mk_bxs_taskReadManufacturerOperation,                   // 0x2a 读取厂商信息
    mk_bxs_taskReadProductDateOperation,                    // 0x2b 读取生产日期
    mk_bxs_taskReadSoftwareOperation,                       // 0x2c 读取软件版本
    mk_bxs_taskReadHardwareOperation,                       // 0x2d 读取硬件类型
    mk_bxs_taskReadDeviceModelOperation,                    // 0x2e 读取产品型号
    mk_bxs_taskReadDeviceTypeOperation,                     // 0x2f 读取设备类型
    
    // ==================== AA01 自定义读取 (0x30 - 0x3F) ====================
    mk_bxs_taskReadSlotTypeOperation,                       // 0x30 读取广播通道类型
    mk_bxs_taskReadSlotTriggerDataOperation,                // 0x31 读取通道触发类型
    mk_bxs_taskReadBeforeTriggerSlotDataOperation,          // 0x32 读取触发前广播参数
    mk_bxs_taskReadTriggerSlotDataOperation,                // 0x33 读取触发广播参数
    mk_bxs_taskReadSlotDataOperation,                       // 0x34 读取通道广播内容
    mk_bxs_taskReadADVChannelOperation,                     // 0x35 读取ADV信道
    mk_bxs_taskReadDirectionFindingStatusOperation,         // 0x36 读取AOA CTE 广播帧状态
    mk_bxs_taskReadConnectableOperation,                    // 0x37 读取可连接性
    mk_bxs_taskTagIDAutofillStatusOperation,                // 0x3c 读取Tag ID自动填充状态
    mk_bxs_taskDeviceRuntimeOperation,                      // 0x3e 读取系统运行时间
    mk_bxs_taskReadDeviceUTCTimeOperation,                  // 0x3f 读取设备的UTC时间
    
    // ==================== AA01 自定义读取 (0x40 - 0x4F) ====================
    mk_bxs_taskReadTHDataStoreStatusOperation,              // 0x40 读取温湿度数据存储开关状态
    mk_bxs_taskReadTHSamplingRateOperation,                 // 0x41 读取温湿度采样率
    mk_bxs_taskReadHTRecordTotalNumbersOperation,           // 0x43 读取温湿度历史数据总条数
    mk_bxs_taskReadSensorTypeOperation,                     // 0x4a 读取传感器型号
    
    // ==================== AA01 自定义读取 (0x60 - 0x6F) ====================
    mk_bxs_taskReadRemoteReminderBuzzerFrequencyOperation,  // 0x63 读取蜂鸣器频率
    mk_bxs_taskReadTriggerLEDIndicatorStatusOperation,      // 0x65 读取触发led提醒状态
    mk_bxs_taskReadHallTriggerCountOperation,               // 0x68 读取霍尔传感器触发次数
    mk_bxs_taskReadMotionTriggerCountOperation,             // 0x69 读取移动触发次数
    mk_bxs_taskReadBatteryVoltageOperation,                 // 0x6a 读取电池电压
    mk_bxs_taskReadBatteryPercentageOperation,              // 0x6b 读取电池剩余电量百分比
    mk_bxs_taskReadBatteryADVModeOperation,                    // 0x6c 读取电量百分比/电压值 (Battery ADV Mode)
    mk_bxs_taskReadHallDataStoreStatusOperation,            // 0x6d 读取霍尔记录开关
    mk_bxs_taskReadHallHistoryDataOperation,                // 0x6e 读取霍尔传感器历史数据
    mk_bxs_taskReadTemperatureTriggerParamsOperation,       // 0x71 读取温度异常检测触发参数
    mk_bxs_taskReadTempTriggerCountOperation,               // 0x72  读取温度异常检测触发次数
    mk_bxs_taskReadStorageStartDelayOperation,              // 0x74  读取温度存储&温度异常检测延时功能
    mk_bxs_taskReadDeviceBoardTypeOperation,                // 0x75 读取设备的板类型
    mk_bxs_taskReadDeviceMarkDataOperation,                 // 0x76  读取设备的MARK记录
    
    // ==================== AA06 温湿度 ====================
    mk_bxs_taskReadTemperatureHumidityDataOperation,        // 0x70 读取温湿度实时数据
    
    // ==================== AA07 密码特征 ====================
    mk_bxs_taskReadNeedPasswordOperation,                   // 0x53 读取设备是否需要连接密码
    
    // ==================== AA08 霍尔传感器特征 ====================
    mk_bxs_taskReadMagnetStatusOperation,                   // 0x90 读取霍尔传感器状态
    
    // ==================== AA01 自定义配置 (0x21 - 0x2F) ====================
    mk_bxs_taskConfigThreeAxisDataParamsOperation,          // 0x21 配置三轴传感器参数
    mk_bxs_taskConfigResetDeviceByButtonStatusOperation,    // 0x23 配置按键复位功能
    mk_bxs_taskConfigTriggeredSlotParamOperation,           // 0x24 配置触发后通道广播参数
    mk_bxs_taskConfigHallSensorStatusOperation,             // 0x25 配置霍尔开关机状态
    mk_bxs_taskPowerOffOperation,                           // 0x26 关机
    mk_bxs_taskFactoryResetOperation,                       // 0x28 恢复出厂设置
    
    // ==================== AA01 自定义配置 (0x30 - 0x3F) ====================
    mk_bxs_taskConfigSlotTriggerParamsOperation,            // 0x31 配置触发参数
    mk_bxs_taskConfigBeforeTriggerSlotDataOperation,        // 0x32 配置触发前广播参数
    mk_bxs_taskConfigTriggerSlotDataOperation,              // 0x33 配置触发广播参数
    mk_bxs_taskConfigSlotDataOperation,                     // 0x34 配置触发前通道广播内容
    mk_bxs_taskConfigADVChannelOperation,                   // 0x35 配置广播信道开启
    mk_bxs_taskConfigDirectionFindingStatusOperation,       // 0x36 配置AOA CTE 广播帧
    mk_bxs_taskConfigConnectableOperation,                  // 0x37 配置可连接状态
    mk_bxs_taskConfigTagIDAutofillStatusOperation,          // 0x3c 配置Tag ID自动填充状态
    mk_bxs_taskConfigDeviceTimeOperation,                   // 0x3f 配置设备UTC时间
    
    // ==================== AA01 自定义配置 (0x40 - 0x4F) ====================
    mk_bxs_taskConfigTHDataStoreStatusOperation,            // 0x40 配置温湿度存储参数
    mk_bxs_taskConfigTHSamplingRateOperation,               // 0x41 配置温湿度采样率
    mk_bxs_taskDeleteBXPRecordHTDatasOperation,             // 0x42 清除温湿度历史数据
    
    // ==================== AA01 自定义配置 (0x60 - 0x6F) ====================
    mk_bxs_taskConfigRemoteReminderLEDNotiParamsOperation,  // 0x61 配置远程控制LED
    mk_bxs_taskConfigRemoteReminderBuzzerNotiParamsOperation,// 0x62 配置远程蜂鸣器
    mk_bxs_taskConfigRemoteReminderBuzzerFrequencyOperation,// 0x63 配置蜂鸣器频率
    mk_bxs_taskConfigTriggerLEDIndicatorStatusOperation,    // 0x65 配置触发led提醒状态
    mk_bxs_taskClearHallTriggerCountOperation,              // 0x68 清除霍尔传感器触发次数
    mk_bxs_taskClearMotionTriggerCountOperation,            // 0x69 清除移动触发次数
    mk_bxs_taskConfigBatteryResetOperation,                 // 0x6b 配置电池容量
    mk_bxs_taskConfigBatteryADVModeOperation,               // 0x6c 配置电量百分比/电压值
    mk_bxs_taskConfigHallDataStoreStatusOperation,          // 0x6d 配置霍尔记录开关状态
    mk_bxs_taskClearHallHistoryDataOperation,               // 0x6f 清除霍尔传感器历史数据
    mk_bxs_taskConfigTempTriggerParamsOperation,            // 0x71  配置温度异常检测触发参数
    mk_bxs_taskClearTemperatureTriggerCountOperation,       // 0x72  清除温度异常检测触发次数
    mk_bxs_taskConfigStorageStartDelayOperation,            // 0x74  配置温度存储&温度异常检测延时功能
    mk_bxs_taskClearMarkDataOperation,                      // 0x76  清除MARK数据
    
    // ==================== AA07 密码相关 (0x51, 0x52, 0x53) ====================
    mk_bxs_connectPasswordOperation,                        // 0x51 验证连接密码
    mk_bxs_taskConfigConnectPasswordOperation,              // 0x52 修改密码
    mk_bxs_taskConfigPasswordVerificationOperation,         // 0x53 配置是否需要连接密码
    
    // ==================== Scan Response Packet (0x38) ====================
    mk_bxs_taskReadScanResponsePacketOperation,             // 0x38 读取Scan Response Packet状态
    mk_bxs_taskConfigScanResponsePacketOperation,           // 0x38 配置Scan Response Packet
};

#endif /* MKBXSOperationID_h */
