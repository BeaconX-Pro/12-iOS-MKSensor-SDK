//
//  MKBXSConnectManager.h
//  MKBXPSeriesSlathf_Example
//
//  Created by aa on 2024/1/16.
//  Copyright © 2024 lovexiaoxia. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, MKBXSDeviceType) {
    MKBXSDeviceType_SLATHF          = 0,  // 主线/0x02(L03)/0x03(M1P)/0x05(M5) — 基线功能
    MKBXSDeviceType_SLATHF_S05T     = 1,  // 板类型0x04 (S05T泡沫棉)
    MKBXSDeviceType_SLATHF_DL002    = 2,  // 板类型0x06 / BXP-S06-SLATHF (EM4)(DL002)
    MKBXSDeviceType_Atmosic         = 3,  // BXP-S-A
    MKBXSDeviceType_Nordic          = 4,  // BXP-S-E(DL001)
};

@class CBPeripheral;
@interface MKBXSConnectManager : NSObject

/// 当前连接密码
@property (nonatomic, copy)NSString *password;

/// 是否需要密码连接
@property (nonatomic, assign)BOOL needPassword;

@property (nonatomic, copy, readonly)NSString *macAddress;

/// 是否打开了tag ID自动填充，如果打开了，则tag ID应该为设备的mac地址且不可修改
@property (nonatomic, assign)BOOL tagIdAutoFill;

/// YES:打开了霍尔开关机   NO:关闭了霍尔开关机
@property (nonatomic, assign)BOOL hallStatus;

/// 按键关机状态
@property (nonatomic, assign)BOOL resetByButton;

/// 0:No three-axis sensor 1:Lis2DH/Lis3DH 2:STK8328
@property (nonatomic, assign)NSInteger accStatus;

/// @"0":No temperature and humidity sensor   @"1":SHT30/SHT31(温湿度)    @"2":SHT40(温湿度)   @"3":STS40(温度)  @"4":SHT43(温湿度)
@property (nonatomic, assign)NSInteger thStatus;

/// 设备类型
@property (nonatomic, assign, readonly)MKBXSDeviceType deviceType;

+ (MKBXSConnectManager *)shared;

/// 连接设备
/// @param peripheral 设备
/// @param password 密码
/// @param sucBlock 成功回调
/// @param failedBlock 失败回调
- (void)connectDevice:(CBPeripheral *)peripheral
             password:(NSString *)password
             sucBlock:(void (^)(void))sucBlock
          failedBlock:(void (^)(NSError *error))failedBlock;

@end

NS_ASSUME_NONNULL_END
