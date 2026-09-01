//
//  MKBXSPeripheral.m
//  MKBXPSeriesSlathf_Example
//
//  Created by aa on 2024/1/16.
//  Copyright © 2024 aadyx2007@163.com. All rights reserved.
//

#import "MKBXSPeripheral.h"

#import <CoreBluetooth/CoreBluetooth.h>

#import "CBPeripheral+MKBXSAdd.h"
#import "MKBXSSDKNormalDefines.h"

@interface MKBXSPeripheral ()

@property (nonatomic, strong)CBPeripheral *peripheral;

@property (nonatomic, assign)BOOL dfu;

@end

@implementation MKBXSPeripheral

- (instancetype)initWithPeripheral:(CBPeripheral *)peripheral dfuMode:(BOOL)dfu {
    if (self = [super init]) {
        self.peripheral = peripheral;
        self.dfu = dfu;
    }
    return self;
}

- (void)discoverServices {
    NSArray *services = @[[CBUUID UUIDWithString:@"180A"],  //厂商信息
                          [CBUUID UUIDWithString:@"AA00"],
                          [CBUUID UUIDWithString:kBXTOtaServerUUIDString]]; //自定义
    [self.peripheral discoverServices:services];
}

- (void)discoverCharacteristics {
    for (CBService *service in self.peripheral.services) {
        [self.peripheral discoverCharacteristics:nil forService:service];
    }
}

- (void)updateCharacterWithService:(CBService *)service {
    [self.peripheral bxs_updateCharacterWithService:service];
}

- (void)updateCurrentNotifySuccess:(CBCharacteristic *)characteristic {
    [self.peripheral bxs_updateCurrentNotifySuccess:characteristic];
}

- (BOOL)connectSuccess {
    return [self.peripheral bxs_connectSuccess:self.dfu];
}

- (void)setNil {
    [self.peripheral bxs_setNil];
}

@end
