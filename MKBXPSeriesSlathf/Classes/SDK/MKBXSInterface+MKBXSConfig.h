//
//  MKBXSInterface+MKBXSConfig.h
//  MKBXPSeriesSlathf_Example
//
//  Created by aa on 2024/1/16.
//  Copyright © 2024 aadyx2007@163.com. All rights reserved.
//

#import "MKBXSInterface.h"

#import "MKBXSSDKNormalDefines.h"

NS_ASSUME_NONNULL_BEGIN

@interface MKBXSInterface (MKBXSConfig)

#pragma mark - ==================== 0x21 三轴传感器配置 ====================

/**
 Setting the sampling rate, scale and sensitivity of the 3-axis accelerometer sensor (0x21)

 @param dataRate sampling rate
 @param acceleration acceleration
 @param motionThreshold  1~255.
 mk_bxs_threeAxisDataAG0(±2g)----->Unit:3.91mg
 mk_bxs_threeAxisDataAG1(±4g)------>Unit:7.81mg
 mk_bxs_threeAxisDataAG2(±8g)------>Unit:15.63mg
 mk_bxs_threeAxisDataAG3(±16g)------>Unit:31.25mg
 @param sucBlock Success callback
 @param failedBlock Failure callback
 */
+ (void)bxs_configThreeAxisDataParams:(mk_bxs_threeAxisDataRate)dataRate
                         acceleration:(mk_bxs_threeAxisDataAG)acceleration
                      motionThreshold:(NSInteger)motionThreshold
                             sucBlock:(void (^)(void))sucBlock
                          failedBlock:(void (^)(NSError *error))failedBlock;

#pragma mark - ==================== 0x23 按键复位配置 ====================

/// Reset Device by button. (0x23)
/// @param isOn isOn
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_configResetDeviceByButtonStatus:(BOOL)isOn
                                   sucBlock:(void (^)(void))sucBlock
                                failedBlock:(void (^)(NSError *error))failedBlock;

#pragma mark - ==================== 0x24 触发后通道广播参数配置 ====================

/// The broadcast parameters of the channel after triggering. (0x24)
/// @param index Number of the channel.(0~2)
/// @param advInterval Adv Interval.1~100(Unit:100ms)
/// @param advDuration Adv Duration.1s~65535s.
/// @param rssi -127dBm~0dBm.
/// @param txPower Tx Power.
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_configTriggeredSlotParamWithIndex:(NSInteger)index
                                  advInterval:(NSInteger)advInterval
                                  advDuration:(NSInteger)advDuration
                                         rssi:(NSInteger)rssi
                                      txPower:(mk_bxs_txPower)txPower
                                     sucBlock:(void (^)(void))sucBlock
                                  failedBlock:(void (^)(NSError *error))failedBlock;

#pragma mark - ==================== 0x25 霍尔开关机配置 ====================

/// Hall Sensor Status. (0x25)
/// @param isOn isOn
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_configHallSensorStatus:(BOOL)isOn
                          sucBlock:(void (^)(void))sucBlock
                       failedBlock:(void (^)(NSError *error))failedBlock;

#pragma mark - ==================== 0x26 关机 ====================

/**
 Setting device power off (0x26)
 @param sucBlock Success callback
 @param failedBlock Failure callback
 */
+ (void)bxs_configPowerOffWithSucBlock:(void (^)(void))sucBlock
                           failedBlock:(void (^)(NSError *error))failedBlock;

#pragma mark - ==================== 0x28 恢复出厂设置 ====================

/// Reset. (0x28)
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_factoryResetWithSucBlock:(void (^)(void))sucBlock
                         failedBlock:(void (^)(NSError *error))failedBlock;

#pragma mark - ==================== 0x31 触发参数配置 ====================

/// Close Slot Trigger. (0x31)
/// @param index Number of the channel.(0~2)
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_closeSlotTriggerWithIndex:(NSInteger)index
                             sucBlock:(void (^)(void))sucBlock
                          failedBlock:(void (^)(NSError *error))failedBlock;

/// Temperature triggered parameters. (0x31)
/// @param slotIndex 0~2.Number of the channel.
/// @param event 0:Temperature is more than or equal to the threshold.  1:Temperature is less than the threshold.
/// @param temperature -40℃~150℃.
/// @param lockedADV Lock Event Occurs ADV Duration.
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_configTemperatureTriggerParams:(NSInteger)slotIndex
                              triggerEvent:(NSInteger)event
                               temperature:(NSInteger)temperature
                                 lockedADV:(BOOL)lockedADV
                                  sucBlock:(void (^)(void))sucBlock
                               failedBlock:(void (^)(NSError *error))failedBlock;

/// Humidity triggered parameters. (0x31)
/// @param slotIndex 0~2.Number of the channel.
/// @param event 0:Humidity is more than or equal to the threshold.  1:Humidity is less than the threshold.
/// @param humidity 0 %RH~100 %RH.
/// @param lockedADV Lock Event Occurs ADV Duration.
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_configHumidityTriggerParams:(NSInteger)slotIndex
                           triggerEvent:(NSInteger)event
                               humidity:(NSInteger)humidity
                              lockedADV:(BOOL)lockedADV
                               sucBlock:(void (^)(void))sucBlock
                            failedBlock:(void (^)(NSError *error))failedBlock;

/// Motion Detection triggered parameters. (0x31)
/// @param slotIndex 0~2.Number of the channel.
/// @param event 0:Device start moving. 1:Device remains stationary.
/// @param period 1s~65535s.
/// @param lockedADV Lock Event Occurs ADV Duration.
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_configMotionDetectionTriggerParams:(NSInteger)slotIndex
                                  triggerEvent:(NSInteger)event
                                        period:(NSInteger)period
                                     lockedADV:(BOOL)lockedADV
                                      sucBlock:(void (^)(void))sucBlock
                                   failedBlock:(void (^)(NSError *error))failedBlock;

/// Hall triggered parameters. (0x31)
/// @param slotIndex 0~2.Number of the channel.
/// @param event 0:Door open. 1:Door close.
/// @param lockedADV Lock Event Occurs ADV Duration.
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_configHallTriggerParams:(NSInteger)slotIndex
                       triggerEvent:(NSInteger)event
                          lockedADV:(BOOL)lockedADV
                           sucBlock:(void (^)(void))sucBlock
                        failedBlock:(void (^)(NSError *error))failedBlock;

#pragma mark - ==================== 0x32 触发前广播参数配置 ====================

/// Configure channel data (Pre-trigger) as NO DATA. (0x32)
/// @param index Number of the channel.(0~2)
/// @param advParams ADV Params
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_configSlotNoDataWithIndex:(NSInteger)index
                                 type:(mk_bxs_slotDataType)type
                            advParams:(id <mk_bxs_slotAdvContentParam>)param
                             sucBlock:(void (^)(void))sucBlock
                          failedBlock:(void (^)(NSError *error))failedBlock;

/// Configure channel data (Pre-trigger) as UID. (0x32)
/// @param index Number of the channel.(0~2)
/// @param advParams ADV Params
/// @param namespaceID 10 Bytes.
/// @param instanceID 6 Bytes.
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_configSlotUIDWithIndex:(NSInteger)index
                              type:(mk_bxs_slotDataType)type
                         advParams:(id <mk_bxs_slotAdvContentParam>)param
                       namespaceID:(NSString *)namespaceID
                        instanceID:(NSString *)instanceID
                          sucBlock:(void (^)(void))sucBlock
                       failedBlock:(void (^)(NSError *error))failedBlock;

/// Configure channel data (Pre-trigger) as URL. (0x32)
/// @param index Number of the channel.(0~2)
/// @param advParams ADV Params
/// @param urlType urlType
/// @param urlContent 1~17 ascii characters.
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_configSlotURLWithIndex:(NSInteger)index
                              type:(mk_bxs_slotDataType)type
                         advParams:(id <mk_bxs_slotAdvContentParam>)param
                           urlType:(mk_bxs_urlHeaderType)urlType
                        urlContent:(NSString *)urlContent
                          sucBlock:(void (^)(void))sucBlock
                       failedBlock:(void (^)(NSError *error))failedBlock;

/// Configure channel data (Pre-trigger) as TLM. (0x32)
/// @param index Number of the channel.(0~2)
/// @param advParams ADV Params
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_configSlotTLMWithIndex:(NSInteger)index
                              type:(mk_bxs_slotDataType)type
                         advParams:(id <mk_bxs_slotAdvContentParam>)param
                          sucBlock:(void (^)(void))sucBlock
                       failedBlock:(void (^)(NSError *error))failedBlock;

/// Configure channel data (Pre-trigger) as iBeacon. (0x32)
/// @param index Number of the channel.(0~2)
/// @param advParams ADV Params
/// @param major 0~65535
/// @param minor 0~65535
/// @param uuid 16 Bytes.
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_configSlotBeaconWithIndex:(NSInteger)index
                                 type:(mk_bxs_slotDataType)type
                            advParams:(id <mk_bxs_slotAdvContentParam>)param
                                major:(NSInteger)major
                                minor:(NSInteger)minor
                                 uuid:(NSString *)uuid
                             sucBlock:(void (^)(void))sucBlock
                          failedBlock:(void (^)(NSError *error))failedBlock;

/// Configure channel data (Pre-trigger) as Sensor Info. (0x32)
/// @param index Number of the channel.(0~2)
/// @param advParams ADV Params
/// @param deviceName 1~20 ascii characters.
/// @param tagID 1~6 Bytes.
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_configSlotSensorInfoWithIndex:(NSInteger)index
                                     type:(mk_bxs_slotDataType)type
                                advParams:(id <mk_bxs_slotAdvContentParam>)param
                               deviceName:(NSString *)deviceName
                                    tagID:(NSString *)tagID
                                 sucBlock:(void (^)(void))sucBlock
                              failedBlock:(void (^)(NSError *error))failedBlock;

#pragma mark - ==================== 0x33 触发广播参数配置 ====================

/// Configure channel triggered data as NO DATA. (0x33)
/// @param index Number of the channel.(0~2)
/// @param advParams ADV Params
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_configSlotTriggeredNoDataWithIndex:(NSInteger)index
                                     advParams:(id <mk_bxs_slotTriggeredAdvContentParam>)param
                                      sucBlock:(void (^)(void))sucBlock
                                   failedBlock:(void (^)(NSError *error))failedBlock;

/// Configure channel triggered data as UID. (0x33)
/// @param index Number of the channel.(0~2)
/// @param advParams ADV Params
/// @param namespaceID 10 Bytes.
/// @param instanceID 6 Bytes.
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_configSlotTriggeredUIDWithIndex:(NSInteger)index
                                  advParams:(id <mk_bxs_slotTriggeredAdvContentParam>)param
                                namespaceID:(NSString *)namespaceID
                                 instanceID:(NSString *)instanceID
                                   sucBlock:(void (^)(void))sucBlock
                                failedBlock:(void (^)(NSError *error))failedBlock;

/// Configure channel triggered data as URL. (0x33)
/// @param index Number of the channel.(0~2)
/// @param advParams ADV Params
/// @param urlType urlType
/// @param urlContent 1~17 ascii characters.
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_configSlotTriggeredURLWithIndex:(NSInteger)index
                                  advParams:(id <mk_bxs_slotTriggeredAdvContentParam>)param
                                    urlType:(mk_bxs_urlHeaderType)urlType
                                 urlContent:(NSString *)urlContent
                                   sucBlock:(void (^)(void))sucBlock
                                failedBlock:(void (^)(NSError *error))failedBlock;

/// Configure channel triggered data as TLM. (0x33)
/// @param index Number of the channel.(0~2)
/// @param advParams ADV Params
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_configSlotTriggeredTLMWithIndex:(NSInteger)index
                                  advParams:(id <mk_bxs_slotTriggeredAdvContentParam>)param
                                   sucBlock:(void (^)(void))sucBlock
                                failedBlock:(void (^)(NSError *error))failedBlock;

/// Configure channel triggered data as iBeacon. (0x33)
/// @param index Number of the channel.(0~2)
/// @param advParams ADV Params
/// @param major 0~65535
/// @param minor 0~65535
/// @param uuid 16 Bytes.
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_configSlotTriggeredBeaconWithIndex:(NSInteger)index
                                     advParams:(id <mk_bxs_slotTriggeredAdvContentParam>)param
                                         major:(NSInteger)major
                                         minor:(NSInteger)minor
                                          uuid:(NSString *)uuid
                                      sucBlock:(void (^)(void))sucBlock
                                   failedBlock:(void (^)(NSError *error))failedBlock;

/// Configure channel triggered data as Sensor Info. (0x33)
/// @param index Number of the channel.(0~2)
/// @param advParams ADV Params
/// @param deviceName 1~20 ascii characters.
/// @param tagID 1~6 Bytes.
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_configSlotTriggeredSensorInfoWithIndex:(NSInteger)index
                                         advParams:(id <mk_bxs_slotTriggeredAdvContentParam>)param
                                        deviceName:(NSString *)deviceName
                                             tagID:(NSString *)tagID
                                          sucBlock:(void (^)(void))sucBlock
                                       failedBlock:(void (^)(NSError *error))failedBlock;

#pragma mark - ==================== 0x35 ADV信道配置 ====================

/// Configure ADV Channel. (0x35)
/// @param channel channel
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_configADVChannel:(mk_bxs_advChannel)channel
                    sucBlock:(void (^)(void))sucBlock
                 failedBlock:(void (^)(NSError *error))failedBlock;

#pragma mark - ==================== 0x36 AOA CTE配置 ====================

/// Direction finding(CTE). (0x36)
/// @param isOn isOn
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_configDirectionFindingStatus:(BOOL)isOn
                                sucBlock:(void (^)(void))sucBlock
                             failedBlock:(void (^)(NSError *error))failedBlock;

#pragma mark - ==================== 0x37 可连接状态配置 ====================

/// Configure the connectable state of the device. (0x37)
/// @param connectable connectable
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_configConnectable:(BOOL)connectable
                     sucBlock:(void (^)(void))sucBlock
                  failedBlock:(void (^)(NSError *error))failedBlock;

#pragma mark - ==================== 0x38 Scan Response Packet配置 ====================

/// Configure the scan response packet state of the device. (0x38)
/// @param isOn isOn
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_configScanResponsePacket:(BOOL)isOn
                            sucBlock:(void (^)(void))sucBlock
                         failedBlock:(void (^)(NSError *error))failedBlock;

#pragma mark - ==================== 0x3c Tag ID自动填充配置 ====================

/// Tag ID Autofill status. (0x3c)
/// @param isOn isOn
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_configTagIDAutofillStatus:(BOOL)isOn
                             sucBlock:(void (^)(void))sucBlock
                          failedBlock:(void (^)(NSError *error))failedBlock;

#pragma mark - ==================== 0x3f 设备时间同步 ====================

/// Sync device time. (0x3f)
/// @param timestamp UTC
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_configDeviceTime:(unsigned long)timestamp
                    sucBlock:(void (^)(void))sucBlock
                 failedBlock:(void (^)(NSError *error))failedBlock;

#pragma mark - ==================== 0x40 温湿度存储配置 ====================

/// T&H Data Store Params. (0x40)
/// @param isOn isOn
/// @param interval Temperature and humidity data storage time interval.0s~65535s.
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_configTHDataStoreStatus:(BOOL)isOn
                           interval:(NSInteger)interval
                           sucBlock:(void (^)(void))sucBlock
                        failedBlock:(void (^)(NSError *error))failedBlock;

#pragma mark - ==================== 0x41 温湿度采样率配置 ====================

/**
 Setting the temperature and humidity sampling rate (0x41)
 @param rate Sampling rate, the unit is S, that is, how many seconds to sample the temperature and humidity data, 1s~65535s
 @param sucBlock success callback
 @param failedBlock failed callback
 */
+ (void)bxs_configTHSamplingRate:(NSInteger)rate
                        sucBlock:(void (^)(void))sucBlock
                     failedBlock:(void (^)(NSError *error))failedBlock;

#pragma mark - ==================== 0x42 删除温湿度历史数据 ====================

/// Delete the temperature and humidity data stored in the device. (0x42)
/// @param sucBlock success callback
/// @param failedBlock failed callback
+ (void)bxs_deleteBXPRecordHTDatasWithSucBlock:(void (^)(void))sucBlock
                                   failedBlock:(void (^)(NSError *error))failedBlock;

#pragma mark - ==================== 0x61 远程LED提醒配置 ====================

/// Remote LED reminder parameters. (0x61)
/// @param blinkingTime Blinking time.1 ~ 600(Unit:100ms)
/// @param blinkingInterval Blinking interval.1 ~ 100(Unit:100ms)
/// @param color LED color. BXP-S-A:0D, DL001:28, others:03
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_configRemoteReminderLEDNotiParams:(NSInteger)blinkingTime
                             blinkingInterval:(NSInteger)blinkingInterval
                                        color:(NSString *)color
                                     sucBlock:(void (^)(void))sucBlock
                                  failedBlock:(void (^)(NSError *error))failedBlock;
#pragma mark - ==================== 0x62 远程蜂鸣器提醒配置 ====================

/// Remote Buzzer reminder parameters. (0x62)
/// @param ringTime Ringing time.1 ~ 600(Unit:100ms)
/// @param ringInterval Ringing interval.1 ~ 100(Unit:100ms)
/// @param io IO value. S06(DL002):06, Board 02(L03)/03(M1P):03
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_configRemoteReminderBuzzerNotiParams:(NSInteger)ringTime
                                blinkingInterval:(NSInteger)ringInterval
                                              io:(NSString *)io
                                        sucBlock:(void (^)(void))sucBlock
                                     failedBlock:(void (^)(NSError *error))failedBlock;

#pragma mark - ==================== 0x63 蜂鸣器频率配置 ====================

/// Remote Buzzer reminder ringing frequency. (0x63)
/// @param frequency frequency.
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_configRemoteReminderBuzzerFrequency:(mk_bxs_buzzerRingingFrequencyType)frequency
                                       sucBlock:(void (^)(void))sucBlock
                                    failedBlock:(void (^)(NSError *error))failedBlock;

#pragma mark - ==================== 0x65 触发LED提醒状态配置 ====================

/// Configure the trigger LED indicator light reminder status. (0x65)
/// @param isOn isOn
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_configTriggerLEDIndicatorStatus:(BOOL)isOn
                                   sucBlock:(void (^)(void))sucBlock
                                failedBlock:(void (^)(NSError *error))failedBlock;

#pragma mark - ==================== 0x68 清除霍尔触发次数 ====================

/// Clear the count of the Magnetic trigger. (0x68)
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_clearHallTriggerCountWithSucBlock:(void (^)(void))sucBlock
                                  failedBlock:(void (^)(NSError *error))failedBlock;

#pragma mark - ==================== 0x69 清除移动触发次数 ====================

/// Clear the count of the motion trigger. (0x69)
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_clearMotionTriggerCountWithSucBlock:(void (^)(void))sucBlock
                                    failedBlock:(void (^)(NSError *error))failedBlock;

#pragma mark - ==================== 0x6b 电池重置 ====================

/// Battery Reset. (0x6b)
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_batteryResetWithSucBlock:(void (^)(void))sucBlock
                         failedBlock:(void (^)(NSError *error))failedBlock;

#pragma mark - ==================== 0x6c 电池广播模式配置 ====================

/// Configure Battery ADV Mode. (0x6c)
/// @param mode mode
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_configBatteryADVMode:(mk_bxs_batteryADVMode)mode
                        sucBlock:(void (^)(void))sucBlock
                     failedBlock:(void (^)(NSError *error))failedBlock;

#pragma mark - ==================== 0x6d 霍尔记录开关配置 ====================

/// Hall sensor status data store. (0x6d)
/// @param isOn isOn
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_configHallDataStoreStatus:(BOOL)isOn
                             sucBlock:(void (^)(void))sucBlock
                          failedBlock:(void (^)(NSError *error))failedBlock;

#pragma mark - ==================== 0x6f 清除霍尔历史数据 ====================

/// Clear Hall sensor history data. (0x6f)
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_clearHallHistoryDataWithSucBlock:(void (^)(void))sucBlock
                                 failedBlock:(void (^)(NSError *error))failedBlock;

#pragma mark - ==================== 0x71 温度异常检测触发参数 ====================
/// Configure temperature abnormal detection trigger parameters.
/// @param isOn Temperature trigger status
/// @param maxTemperature Threshold temperature. minTemperature ~ 127.0℃
/// @param minTemperature Threshold temperature. -128.0℃ ~ maxTemperature
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_configTemperatureTrigger:(BOOL)isOn
                      maxTemperature:(float)maxTemperature
                      minTemperature:(float)minTemperature
                            sucBlock:(void (^)(void))sucBlock
                         failedBlock:(void (^)(NSError *error))failedBlock;

#pragma mark - ==================== 0x72 清除温度异常检测触发次数 ====================
/// Clear temperature abnormal detection trigger count.
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_clearTemperatureTriggerCountWithSucBlock:(void (^)(void))sucBlock
                                         failedBlock:(void (^)(NSError *error))failedBlock;

#pragma mark - ==================== 0x74 温度存储&温度异常检测延时功能 ====================
/// Temperature Storage Start Delay.
/// @param delay 0~1440Mins.
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_configStorageStartDelay:(NSInteger)delay
                           sucBlock:(void (^)(void))sucBlock
                        failedBlock:(void (^)(NSError *error))failedBlock;

#pragma mark - ==================== 0x76 清除mark数据 ====================
/// Clear the device's mark data.
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_clearMarkDataWithSucBlock:(void (^)(void))sucBlock
                          failedBlock:(void (^)(NSError *error))failedBlock;

#pragma mark - ==================== AA07 密码相关 (0x51, 0x52) ====================

/// Verify the current connection password of the device. (0x51)
/// @param password 1~16 ascii characters.
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_verifyConnectPassword:(NSString *)password
                         sucBlock:(void (^)(void))sucBlock
                      failedBlock:(void (^)(NSError *error))failedBlock;

/// Configure the current connection password of the device. (0x52)
/// @param password 1~16 ascii characters.
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_configConnectPassword:(NSString *)password
                         sucBlock:(void (^)(void))sucBlock
                      failedBlock:(void (^)(NSError *error))failedBlock;

/// Whether the device has enabled password verification when connecting. (0x53)
/// @param isOn isOn
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_configPasswordVerification:(BOOL)isOn
                              sucBlock:(void (^)(void))sucBlock
                           failedBlock:(void (^)(NSError *error))failedBlock;

@end

NS_ASSUME_NONNULL_END
