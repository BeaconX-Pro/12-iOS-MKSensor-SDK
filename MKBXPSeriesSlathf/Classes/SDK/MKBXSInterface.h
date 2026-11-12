//
//  MKBXSInterface.h
//  MKBXPSeriesSlathf_Example
//
//  Created by aa on 2024/1/16.
//  Copyright © 2024 aadyx2007@163.com. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface MKBXSInterface : NSObject

#pragma mark - ==================== Custom (0x20 - 0x2F) ====================

/// Read the mac address of the device. (0x20)
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_readMacAddressWithSucBlock:(void (^)(id returnData))sucBlock
                           failedBlock:(void (^)(NSError *error))failedBlock;

/**
 Read the sampling rate, scale and sensitivity of the 3-axis accelerometer sensor (0x21)
 
 @{
    @"samplingRate": The 3-axis accelerometer sampling rate is 5 levels in total, 00--1hz，01--10hz，02--25hz，03--50hz，04--100hz
    @"gravityReference": The 3-axis accelerometer scale is 4 levels, which are 00--±2g；01--±4g；02--±8g；03--±16g
    @"motionThreshold": ±2g----->Unit:3.91mg, ±4g----->Unit:7.81mg, ±8g----->Unit:15.63mg, ±16g----->Unit:31.25mg
 }
 @param sucBlock success callback
 @param failedBlock failed callback
 */
+ (void)bxs_readThreeAxisDataParamsWithSucBlock:(void (^)(id returnData))sucBlock
                                    failedBlock:(void (^)(NSError *error))failedBlock;

/// Reset Device by button. (0x23)
/*
 @{
    @"isOn":@(YES)
 }
 */
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_readResetDeviceByButtonStatusWithSucBlock:(void (^)(id returnData))sucBlock
                                          failedBlock:(void (^)(NSError *error))failedBlock;

/// Read the broadcast parameters of the channel after triggering. (0x24)
/*
 @{
    @"slotIndex":@"1",         //Number of the channel.
    @"advInterval":@"10",      //Adv Interval.(Unit:100ms)
    @"advTotalDuration":@"10", //Adv Total Duration.(Unit:s)
    @"rssi":@"-10",            //Rssi,dBm
    @"txPower":@"0dBm",        //Tx Power
 };
 */
/// @param index 0~2.Number of the channel.
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_readTriggeredSlotParamsWithIndex:(NSInteger)index
                                    sucBlock:(void (^)(id returnData))sucBlock
                                 failedBlock:(void (^)(NSError *error))failedBlock;

/// Read Hall Sensor Status. (0x25)
/*
 @{
    @"isOn":@(YES)    //YES:Turn on the Hall switch function. NO:Turn off the Hall switch function
 }
 */
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_readHallSensorStatusWithSucBlock:(void (^)(id returnData))sucBlock
                                 failedBlock:(void (^)(NSError *error))failedBlock;

/// Read device firmware information (0x29)
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_readFirmwareWithSucBlock:(void (^)(id returnData))sucBlock
                         failedBlock:(void (^)(NSError *error))failedBlock;

/// Read device manufacturer information (0x2a)
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_readManufacturerWithSucBlock:(void (^)(id returnData))sucBlock
                             failedBlock:(void (^)(NSError *error))failedBlock;

/**
 Reading the production date of device (0x2b)
 @param sucBlock success callback
 @param failedBlock failed callback
 */
+ (void)bxs_readProductionDateWithSucBlock:(void (^)(id returnData))sucBlock
                               failedBlock:(void (^)(NSError *error))failedBlock;

/// Read device software information (0x2c)
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_readSoftwareWithSucBlock:(void (^)(id returnData))sucBlock
                         failedBlock:(void (^)(NSError *error))failedBlock;

/// Read device hardware information (0x2d)
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_readHardwareWithSucBlock:(void (^)(id returnData))sucBlock
                         failedBlock:(void (^)(NSError *error))failedBlock;

/// Read product model (0x2e)
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_readDeviceModelWithSucBlock:(void (^)(id returnData))sucBlock
                            failedBlock:(void (^)(NSError *error))failedBlock;

/// Read device type. (0x2f)
/*
 @{
    @"chipType":@"23",              //EFR32BG22C112F352GM32-C
    @"threeAxis":@(threeAxis),      //Whether with three-axis sensor.
    @"tempHumidity":@(tempHumidity),//Whether with Temperature-Humidity sensor
    @"hall":@(hall),                //Whether with hall sensor
    @"infrared":@(infrared),        //Whether with Infrared sensor
    @"sixAxis":@(sixAxis),          //Whether with six-axis sensor
    @"flash":@(flash),              //Whether with flash
    @"pir":@(pir),                  //Whether with Pir sensor
 }
 */
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_readDeviceTypeWithSucBlock:(void (^)(id returnData))sucBlock
                           failedBlock:(void (^)(NSError *error))failedBlock;

#pragma mark - ==================== Custom (0x30 - 0x3F) ====================

/// Slot Type. (0x30)
/*
 @{
    @"slotList":@[@"00",@"10",@"ff"],
 }
 @"00":UID   @"10":URL   @"20":TLM   @"50":iBeacon   @"70":T&HInfo   @"80":tag   @"FF":No data
 */
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_readSlotTypeWithSucBlock:(void (^)(id returnData))sucBlock
                         failedBlock:(void (^)(NSError *error))failedBlock;

/// Read Slot Trigger Data (0x31)
/*
 //No trigger
 @{
    @"slotIndex":@"0",
    @"triggerType":@"00",
 };
 */
/// @param index Slot number,0~2
/// @param sucBlock success callback
/// @param failedBlock failed callback
+ (void)bxs_readSlotTriggerDataWithIndex:(NSInteger)index
                                sucBlock:(void (^)(id returnData))sucBlock
                             failedBlock:(void (^)(NSError *error))failedBlock;

/// Pre-trigger broadcasting and related advertising parameters. (0x32)
/*
 @{
    @"slotIndex":@"1",         //Number of the channel.
    @"slotType":@"ff",
    @"advInterval":@"10",      //Adv Interval.(Unit:100ms)
    @"advDuration":@"10",      //Adv Duration.(Unit:s)
    @"standbyDuration":@"0",   //Standby Duration.(Unit:s)
    @"rssi":@"-10",            //Rssi,dBm
    @"txPower":@"0dBm",        //Tx Power
    @"advContent":@{}          //Broadcast content
 };
 */
/// @param index 0~5.Number of the channel.(Channels 0~2 are normal broadcast channels, and channels 3~5 are trigger frame broadcast channels.)
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_readBeforeTriggerSlotDataWithIndex:(NSInteger)index
                                      sucBlock:(void (^)(id returnData))sucBlock
                                   failedBlock:(void (^)(NSError *error))failedBlock;

/// Advertising parameters of trigger event occurs. (0x33)
/*
 @{
    @"slotIndex":@"1",         //Number of the channel.
    @"slotType":@"ff",
    @"advInterval":@"10",      //Adv Interval.(Unit:100ms)
    @"advDuration":@"10",      //Adv Duration.(Unit:s)
    @"standbyDuration":@"0",   //Standby Duration.(Unit:s)
    @"rssi":@"-10",            //Rssi,dBm
    @"txPower":@"0dBm",        //Tx Power
    @"advContent":@{}          //Broadcast content
 };
 */
/// @param index 0~5.Number of the channel.(Channels 0~2 are normal broadcast channels, and channels 3~5 are trigger frame broadcast channels.)
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_readTriggerSlotDataWithIndex:(NSInteger)index
                                sucBlock:(void (^)(id returnData))sucBlock
                             failedBlock:(void (^)(NSError *error))failedBlock;

/// Read channel broadcast content. (0x34)
/*
 @{
    @"slotIndex":@"1",         //Number of the channel.
    @"slotType":@"ff",
    @"advInterval":@"10",      //Adv Interval.(Unit:100ms)
    @"advDuration":@"10",      //Adv Duration.(Unit:s)
    @"standbyDuration":@"0",   //Standby Duration.(Unit:s)
    @"rssi":@"-10",            //Rssi,dBm
    @"txPower":@"0dBm",        //Tx Power
    @"advContent":@{}          //Broadcast content
 };
 */
/// @param index 0~5.Number of the channel.(Channels 0~2 are normal broadcast channels, and channels 3~5 are trigger frame broadcast channels.)
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_readSlotDataWithIndex:(NSInteger)index
                         sucBlock:(void (^)(id returnData))sucBlock
                      failedBlock:(void (^)(NSError *error))failedBlock;

/// Read ADV Channel. (0x35)
/*
 @{
    @"channel":@"1"    //1:CH37  2:CH38 3:CH37&38 4:CH39 5:CH37&39 6:CH38&39 7:CH37&38&39
 }
 */
/// @param sucBlock success callback
/// @param failedBlock failed callback
+ (void)bxs_readADVChannelWithSucBlock:(void (^)(id returnData))sucBlock
                           failedBlock:(void (^)(NSError *error))failedBlock;

/// Direction finding(CTE). (0x36)
/*
 @{
    @"isOn":@(YES)
 }
 */
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_readDirectionFindingStatusWithSucBlock:(void (^)(id returnData))sucBlock
                                       failedBlock:(void (^)(NSError *error))failedBlock;

/// Read the connectable status of the device. (0x37)
/*
 @{
    @"connectable":@(YES)
 }
 */
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_readConnectableWithSucBlock:(void (^)(id returnData))sucBlock
                            failedBlock:(void (^)(NSError *error))failedBlock;

/// Scan response packet status. (0x38)
/*
 @{
    @"isOn":@(YES)
 }
 */
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_readScanResponsePacketWithSucBlock:(void (^)(id returnData))sucBlock
                                   failedBlock:(void (^)(NSError *error))failedBlock;

/// Tag ID Autofill status. (0x3c)
/*
 @{
    @"isOn":@(YES)
 }
 */
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_readTagIDAutofillStatusWithSucBlock:(void (^)(id returnData))sucBlock
                                    failedBlock:(void (^)(NSError *error))failedBlock;

/// Device's operating time. (0x3e)
/*
 @{
    @"time":@"11111" //Unit:s
 }
 */
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_readDeviceRuntimeWithSucBlock:(void (^)(id returnData))sucBlock
                              failedBlock:(void (^)(NSError *error))failedBlock;

/// Read the UTC time of the device. (0x3f)
/*
 @{
    @"timestamp":@"1706148753"
 }
 */
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_readDeviceUTCTimeWithSucBlock:(void (^)(id returnData))sucBlock
                              failedBlock:(void (^)(NSError *error))failedBlock;

#pragma mark - ==================== Custom (0x40 - 0x4F) ====================

/// T&H Data Store Params. (0x40)
/*
 @{
    @"isOn":@(YES),    //Whether to store temperature and humidity data.
    @"interval":@"50", //Temperature and humidity data storage time interval,Unit:S
 }
 */
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_readTHDataStoreParamsWithSucBlock:(void (^)(id returnData))sucBlock
                                  failedBlock:(void (^)(NSError *error))failedBlock;

/**
 Read temperature and humidity sampling rate (0x41)
 @{
    @"samplingRate":@"5",       //Unit:s
 }
 @param sucBlock success callback
 @param failedBlock failed callback
 */
+ (void)bxs_readHTSamplingRateWithSucBlock:(void (^)(id returnData))sucBlock
                               failedBlock:(void (^)(NSError *error))failedBlock;

/**
 Read temperature and humidity recorded datas numbers. (0x43)
 @{
    @"count":@"150",
 }
 @param sucBlock success callback
 @param failedBlock failed callback
 */
+ (void)bxs_readHTRecordTotalNumbersWithSucBlock:(void (^)(id returnData))sucBlock
                                     failedBlock:(void (^)(NSError *error))failedBlock;

/// Read sensor type. (0x4a)
/*
 @{
    @"axis":@"0",          //@"0":No three-axis sensor   @"1":Lis2DH/Lis3DH @"2":STK8328
    @"tempHumidity":@"0",  //@"0":No temperature and humidity sensor  @"1":SHT30/SHT31  @"2":SHT40  @"3":STS40 @"4":SHT43
    @"lightSensor":@"0",   //@"0":No light sensor  @"1":SMD0805-20
    @"pir":@"0",           //@"0":No PIR sensor  @"1":BL612
    @"tof":@"0",           //@"0":No TOF sensor  @"1":VL53K3CXV0DH
 }
 */
/// @param sucBlock success callback
/// @param failedBlock failed callback
+ (void)bxs_readSensorTypeWithSucBlock:(void (^)(id returnData))sucBlock
                           failedBlock:(void (^)(NSError *error))failedBlock;

#pragma mark - ==================== Custom (0x60 - 0x6F) ====================

/// Remote Buzzer reminder ringing frequency. (0x63)
/*
 @{
    @"frequency":@"0",      //@"0":4000Hz   @"1":4500Hz
 }
 */
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_readRemoteReminderBuzzerFrequencyWithSucBlock:(void (^)(id returnData))sucBlock
                                              failedBlock:(void (^)(NSError *error))failedBlock;

/// Read the trigger LED indicator light reminder status. (0x65)
/*
 @{
    @"isOn":@(YES)
 }
 */
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_readTriggerLEDIndicatorStatusWithSucBlock:(void (^)(id returnData))sucBlock
                                          failedBlock:(void (^)(NSError *error))failedBlock;

/// Magnetic trigger count. (0x68)
/*
 @{
    @"count":@"100",
 }
 */
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_readHallTriggerCountWithSucBlock:(void (^)(id returnData))sucBlock
                                 failedBlock:(void (^)(NSError *error))failedBlock;

/// Motion trigger count. (0x69)
/*
 @{
    @"count":@"100",
 }
 */
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_readMotionTriggerCountWithSucBlock:(void (^)(id returnData))sucBlock
                                   failedBlock:(void (^)(NSError *error))failedBlock;

/// Read the Voltage of the device. (0x6a)
/*
 @{
    @"voltage":@"3330",        //mV
 }
 */
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_readBatteryVoltageWithSucBlock:(void (^)(id returnData))sucBlock
                               failedBlock:(void (^)(NSError *error))failedBlock;

/// Read Battery Percentage. (0x6b)
/*
 @{
    @"percentage":@"100"
 }
 */
/// @param sucBlock success callback
/// @param failedBlock failed callback
+ (void)bxs_readBatteryPercentageWithSucBlock:(void (^)(id returnData))sucBlock
                                  failedBlock:(void (^)(NSError *error))failedBlock;

/// Read Battery ADV Mode. (0x6c)
/*
 @{
    @"mode":@"0"    //@"0":Voltage  @"1":Percentage
 }
 */
/// @param sucBlock success callback
/// @param failedBlock failed callback
+ (void)bxs_readBatteryADVModeWithSucBlock:(void (^)(id returnData))sucBlock
                               failedBlock:(void (^)(NSError *error))failedBlock;

/// Hall sensor status data store. (0x6d)
/*
 @{
    @"isOn":@(YES)
 }
 */
/// @param sucBlock success callback
/// @param failedBlock failed callback
+ (void)bxs_readHallDataStoreStatusWithSucBlock:(void (^)(id returnData))sucBlock
                                    failedBlock:(void (^)(NSError *error))failedBlock;

/// Read Hall sensor historical data. (0x6e)
/// @param sucBlock success callback
/// @param failedBlock failed callback
+ (void)bxs_readHallHistoryDataWithSucBlock:(void (^)(id returnData))sucBlock
                                failedBlock:(void (^)(NSError *error))failedBlock;

/// Read temperature abnormal detection trigger parameters.(0x71)
/*
 @{
    @"isOn":@(YES),              // Temperature trigger status
    @"maxTemperature":@"45",       // Threshold temperature. Unit:℃
    @"minTemperature":@"-30",        // Threshold temperature. Unit:℃
 }
 */
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_readTemperatureTriggerWithSucBlock:(void (^)(id returnData))sucBlock
                                   failedBlock:(void (^)(NSError *error))failedBlock;

/// Read temperature abnormal detection trigger count.(0x72)
/*
 @{
    @"count":@"100"
 }
 */
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_readTemperatureTriggerCountWithSucBlock:(void (^)(id returnData))sucBlock
                                        failedBlock:(void (^)(NSError *error))failedBlock;

/// Temperature Storage Start Delay.(0x74)
/*
 @{
    @"delay":@"100",    //Unit: Minutes
 }
 */
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_readStorageStartDelayWithSucBlock:(void (^)(id returnData))sucBlock
                                  failedBlock:(void (^)(NSError *error))failedBlock;

/// Read the device's board type. (0x75)(Currently, only used to check the BG22C224)
/*
 @{
    @"board":@"1"
 }
 @"1":M4/M4 Pro /L01 / L02 / M2 Sensor/H4
 @"2":L03
 @"3":M1P
 @"4":S05T
 @"5":M5
 @"6":EM4(DL002)
 */
/// @param sucBlock success callback
/// @param failedBlock failed callback
+ (void)bxs_readDeviceBoardTypeWithSucBlock:(void (^)(id returnData))sucBlock
                                failedBlock:(void (^)(NSError *error))failedBlock;

/// Read the device's mark data. (0x76)(Only BXP-S-E(DL001))
/*
    @{
        @"content":content  //Include many datas. Each data contains 8 bytes. Byte 0 to 3 is the timestamp. Byte 4 to 5 is the temperature data. Byte 6 to 7 is the humidity data.
    }
    @{
    @"list":@[
        @{
            @"date":21/08/2026 15:35:32,
            @"temperature":@"-5.1",
            @"humidity":@"10.5",
        },
         @{
             @"date":21/08/2026 15:38:32,
             @"temperature":@"-7.1",
             @"humidity":@"15.5",
         }
    ]
 }
 */
/// @param sucBlock success callback
/// @param failedBlock failed callback
+ (void)bxs_readDeviceMarkDataWithSucBlock:(void (^)(id returnData))sucBlock
                               failedBlock:(void (^)(NSError *error))failedBlock;

#pragma mark - ==================== AA06 温湿度相关 (0x70) ====================

/// Read Temperature Humidity Datas. (0x70)
/*
 @{
    @"temperature":@"23.2", //℃
    @"humidity":@"1.0",     //%RH
 }
 */
/// @param sucBlock success callback
/// @param failedBlock failed callback
+ (void)bxs_readTemperatureHumidityDataWithSucBlock:(void (^)(id returnData))sucBlock
                                        failedBlock:(void (^)(NSError *error))failedBlock;

#pragma mark - ==================== AA07 密码相关 (0x53) ====================

/// Whether the device has enabled password verification when connecting. (0x53)
/*
 @{
    @"isOn":@(YES)
 }
 */
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_readPasswordVerificationWithSucBlock:(void (^)(id returnData))sucBlock
                                     failedBlock:(void (^)(NSError *error))failedBlock;

#pragma mark - ==================== AA08 霍尔传感器数据 (0x90) ====================

/// Read Hall Sensor Status. (0x90)
/*
 @{
    @"moved":@(YES)    //YES:Absent   NO:Present
 }
 */
/// @param sucBlock Success callback
/// @param failedBlock Failure callback
+ (void)bxs_readMagnetStatusWithSucBlock:(void (^)(id returnData))sucBlock
                             failedBlock:(void (^)(NSError *error))failedBlock;

@end

NS_ASSUME_NONNULL_END
