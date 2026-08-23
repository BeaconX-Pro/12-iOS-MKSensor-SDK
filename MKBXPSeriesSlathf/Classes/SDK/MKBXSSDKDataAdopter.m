//
//  MKBXSSDKDataAdopter.m
//  MKBXPSeriesSlathf_Example
//
//  Created by aa on 2024/1/16.
//  Copyright © 2024 aadyx2007@163.com. All rights reserved.
//

#import "MKBXSSDKDataAdopter.h"

#import "MKBLEBaseSDKAdopter.h"
#import "MKBLEBaseSDKDefines.h"

#import "MKBXSConnectManager.h"

@implementation MKBXSSDKDataAdopter

+ (NSString *)getUrlscheme:(char)hexChar{
    switch (hexChar) {
        case 0x00:
            return @"http://www.";
        case 0x01:
            return @"https://www.";
        case 0x02:
            return @"http://";
        case 0x03:
            return @"https://";
        default:
            return @"";
    }
}

+ (NSString *)getEncodedString:(char)hexChar{
    switch (hexChar) {
        case 0x00:
            return @".com/";
        case 0x01:
            return @".org/";
        case 0x02:
            return @".edu/";
        case 0x03:
            return @".net/";
        case 0x04:
            return @".info/";
        case 0x05:
            return @".biz/";
        case 0x06:
            return @".gov/";
        case 0x07:
            return @".com";
        case 0x08:
            return @".org";
        case 0x09:
            return @".edu";
        case 0x0a:
            return @".net";
        case 0x0b:
            return @".info";
        case 0x0c:
            return @".biz";
        case 0x0d:
            return @".gov";
        default:
            return [NSString stringWithFormat:@"%c", hexChar];
    }
}

+ (NSString *)fetchThreeAxisDataRate:(mk_bxs_threeAxisDataRate)dataRate {
    switch (dataRate) {
        case mk_bxs_threeAxisDataRate1hz:
            return @"00";
        case mk_bxs_threeAxisDataRate10hz:
            return @"01";
        case mk_bxs_threeAxisDataRate25hz:
            return @"02";
        case mk_bxs_threeAxisDataRate50hz:
            return @"03";
        case mk_bxs_threeAxisDataRate100hz:
            return @"04";
    }
}

+ (NSString *)fetchThreeAxisDataAG:(mk_bxs_threeAxisDataAG)ag {
    switch (ag) {
        case mk_bxs_threeAxisDataAG0:
            return @"00";
        case mk_bxs_threeAxisDataAG1:
            return @"01";
        case mk_bxs_threeAxisDataAG2:
            return @"02";
        case mk_bxs_threeAxisDataAG3:
            return @"03";
    }
}

+ (NSString *)fetchTxPower:(mk_bxs_txPower)txPower {
    if ([MKBXSConnectManager shared].deviceType == MKBXSDeviceType_Atmosic) {
        switch (txPower) {
            case 0: return @"ec"; // -20dBm
            case 1: return @"f6"; // -10dBm
            case 2: return @"fa"; // -6dBm
            case 3: return @"fc"; // -4dBm
            case 4: return @"fe"; // -2dBm
            case 5: return @"00"; // 0dBm
            case 6: return @"02"; // +2dBm
            case 7: return @"04"; // +4dBm
            default: return @"ec";
        }
    }
    switch (txPower) {
        case mk_bxs_txPower8dBm:
            return @"08";
            
        case mk_bxs_txPower6dBm:
            return @"06";
            
        case mk_bxs_txPower4dBm:
            return @"04";
            
        case mk_bxs_txPower3dBm:
            return @"03";
            
        case mk_bxs_txPower0dBm:
            return @"00";
            
        case mk_bxs_txPowerNeg4dBm:
            return @"fc";
            
        case mk_bxs_txPowerNeg8dBm:
            return @"f8";
            
        case mk_bxs_txPowerNeg12dBm:
            return @"f4";
            
        case mk_bxs_txPowerNeg16dBm:
            return @"f0";
            
        case mk_bxs_txPowerNeg20dBm:
            return @"ec";
    }
}

+ (NSString *)fetchTxPowerValueString:(NSString *)content {
    if ([content isEqualToString:@"08"]) {
        return @"8dBm";
    }
    if ([content isEqualToString:@"06"]) {
        return @"6dBm";
    }
    if ([content isEqualToString:@"04"]) {
        return @"4dBm";
    }
    if ([content isEqualToString:@"03"]) {
        return @"3dBm";
    }
    if ([content isEqualToString:@"02"]) {
        return @"2dBm";
    }
    if ([content isEqualToString:@"00"]) {
        return @"0dBm";
    }
    if ([content isEqualToString:@"fe"]) {
        return @"-2dBm";
    }
    if ([content isEqualToString:@"fc"]) {
        return @"-4dBm";
    }
    if ([content isEqualToString:@"fa"]) {
        return @"-6dBm";
    }
    if ([content isEqualToString:@"f8"]) {
        return @"-8dBm";
    }
    if ([content isEqualToString:@"f6"]) {
        return @"-10dBm";
    }
    if ([content isEqualToString:@"f4"]) {
        return @"-12dBm";
    }
    if ([content isEqualToString:@"f0"]) {
        return @"-16dBm";
    }
    if ([content isEqualToString:@"ec"]) {
        return @"-20dBm";
    }
    return @"0dBm";
}

+ (NSDictionary *)parseSlotData:(NSString *)content advData:(NSData *)advData hasStandbyDuration:(BOOL)hasStandbyDuration {
    if (content.length < 4 || advData.length < 6) {
        return @{};
    }
    NSMutableDictionary *resultDic = [NSMutableDictionary dictionary];
    NSInteger contentIndex = 0;
    NSInteger dataIndex = (hasStandbyDuration ? 14 : 12);
    NSString *slotIndex = [MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(contentIndex, 2)];
    [resultDic setObject:slotIndex forKey:@"slotIndex"];
    contentIndex += 2;
    NSString *advInterval = [MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(contentIndex, 4)];
    [resultDic setObject:advInterval forKey:@"advInterval"];
    contentIndex += 4;
    NSString *advDuration = [MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(contentIndex, 4)];
    [resultDic setObject:advDuration forKey:@"advDuration"];
    contentIndex += 4;
    
    if (hasStandbyDuration) {
        NSString *standbyDuration = [MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(contentIndex, 4)];
        [resultDic setObject:standbyDuration forKey:@"standbyDuration"];
        contentIndex += 4;
    }
    
    NSString *rssi = [NSString stringWithFormat:@"%@",[MKBLEBaseSDKAdopter signedHexTurnString:[content substringWithRange:NSMakeRange(contentIndex, 2)]]];
    [resultDic setObject:rssi forKey:@"rssi"];
    contentIndex += 2;
    NSString *txPower = [self fetchTxPowerValueString:[content substringWithRange:NSMakeRange(contentIndex, 2)]];
    [resultDic setObject:txPower forKey:@"txPower"];
    contentIndex += 2;
    NSString *slotType = [content substringWithRange:NSMakeRange(contentIndex, 2)];
    [resultDic setObject:slotType forKey:@"slotType"];
    contentIndex += 2;
    NSDictionary *advDic = @{};
    if ([[slotType uppercaseString] isEqualToString:@"FF"]) {
        //No Data
    }else if ([slotType isEqualToString:@"00"]) {
        //UID
        NSString *namespaceID = [content substringWithRange:NSMakeRange(contentIndex, 20)];
        contentIndex += 20;
        NSString *instanceID = [content substringWithRange:NSMakeRange(contentIndex, 12)];
        contentIndex += 12;
        advDic = @{
            @"namespaceID":namespaceID,
            @"instanceID":instanceID
        };
    }else if ([slotType isEqualToString:@"10"]) {
        //URL
        NSString *urlType = [MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(contentIndex, 2)];
        contentIndex += 2;
        dataIndex ++;
        NSData *subData = [advData subdataWithRange:NSMakeRange(dataIndex, advData.length - dataIndex)];
        NSString *urlContent = @"";
        
        const unsigned char *cData = [subData bytes];
        unsigned char *data = malloc(sizeof(unsigned char) * subData.length);
        if (!data) {
            return @{};
        }
        for (int i = 0; i < subData.length; i++) {
            data[i] = *cData++;
        }
        for (int i = 0; i < subData.length; i++) {
            urlContent = [urlContent stringByAppendingString:[self getEncodedString:*(data + i)]];
        }
        
        advDic = @{
            @"urlType":urlType,
            @"urlContent":urlContent,
            @"advData":advData
        };
    }else if ([slotType isEqualToString:@"20"]) {
        //TLM
    }else if ([slotType isEqualToString:@"50"]) {
        //iBeacon
        NSString *uuid = [content substringWithRange:NSMakeRange(contentIndex, 32)];
        contentIndex += 32;
        NSString *major = [MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(contentIndex, 4)];
        contentIndex += 4;
        NSString *minor = [MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(contentIndex, 4)];
        contentIndex += 4;
        
        advDic = @{
            @"major":major,
            @"minor":minor,
            @"uuid":uuid
        };
    }else if ([slotType isEqualToString:@"80"]) {
        //Sensor Info
        NSInteger nameLen = [MKBLEBaseSDKAdopter getDecimalWithHex:content range:NSMakeRange(contentIndex, 2)];
        contentIndex += 2;
        dataIndex ++;
        NSString *deviceName = [[NSString alloc] initWithData:[advData subdataWithRange:NSMakeRange(dataIndex, nameLen)] encoding:NSUTF8StringEncoding];
        contentIndex += (nameLen * 2);
        dataIndex += nameLen;
        NSInteger tagLen = [MKBLEBaseSDKAdopter getDecimalWithHex:content range:NSMakeRange(contentIndex, 2)];
        contentIndex += 2;
        NSString *tagID = [content substringFromIndex:(contentIndex)];
        advDic = @{
            @"deviceName":deviceName,
            @"tagID":tagID
        };
    }
    [resultDic setObject:advDic forKey:@"advContent"];
    return resultDic;
}

+ (NSString *)fetchUrlString:(mk_bxs_urlHeaderType)urlType urlContent:(NSString *)urlContent {
    if (!MKValidStr(urlContent)) {
        return @"";
    }
    NSString *header = @"";
    if (urlType == mk_bxs_urlHeaderType1) {
        header = @"http://www.";
    }else if (urlType == mk_bxs_urlHeaderType2){
        header = @"https://www.";
    }else if (urlType == mk_bxs_urlHeaderType3){
        header = @"http://";
    }else if (urlType == mk_bxs_urlHeaderType4){
        header = @"https://";
    }
    NSString *url = [header stringByAppendingString:urlContent];
    BOOL legal = [self regularUrl:url];
    if (legal) {
        //合法的URL
        NSString *tempString = [self getUrlIllegalContent:urlContent];
        return [[self fetchUrlTypeString:urlType] stringByAppendingString:tempString];
    }
    //如果不合法
    if (urlContent.length > 17 || urlContent.length < 2) {
        return @"";
    }
    NSString *content = [self fetchUrlTypeString:urlType];
    for (NSInteger i = 0; i < urlContent.length; i ++) {
        int asciiCode = [urlContent characterAtIndex:i];
        content = [content stringByAppendingString:[NSString stringWithFormat:@"%1lx",(unsigned long)asciiCode]];
    }
    return content;
}

+ (NSDictionary *)parseSlotTriggerParam:(NSString *)content {
    if (!MKValidStr(content) || content.length < 4) {
        return @{};
    }
    NSString *slotIndex = [MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(0, 2)];
    NSString *triggerType = [content substringWithRange:NSMakeRange(2, 2)];
    if ([triggerType isEqualToString:@"00"]) {
        //无触发
        return @{
            @"slotIndex":slotIndex,
            @"triggerType":triggerType,
        };
    }
    if ([triggerType isEqualToString:@"01"]) {
        //温度触发
        NSString *event = ([[content substringWithRange:NSMakeRange(4, 2)] isEqualToString:@"10"] ? @"0" : @"1");
        NSString *temperature = [NSString stringWithFormat:@"%@",[MKBLEBaseSDKAdopter signedHexTurnString:[content substringWithRange:NSMakeRange(6, 4)]]];
        BOOL lockedAdv = [[content substringWithRange:NSMakeRange(10, 2)] isEqualToString:@"01"];
        return @{
            @"slotIndex":slotIndex,
            @"triggerType":triggerType,
            @"event":event,
            @"temperature":temperature,
            @"lockedAdv":@(lockedAdv)
        };
    }
    if ([triggerType isEqualToString:@"02"]) {
        //湿度触发
        NSString *event = ([[content substringWithRange:NSMakeRange(4, 2)] isEqualToString:@"20"] ? @"0" : @"1");
        NSString *humidity = [MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(6, 4)];
        BOOL lockedAdv = [[content substringWithRange:NSMakeRange(10, 2)] isEqualToString:@"01"];
        return @{
            @"slotIndex":slotIndex,
            @"triggerType":triggerType,
            @"event":event,
            @"humidity":humidity,
            @"lockedAdv":@(lockedAdv)
        };
    }
    if ([triggerType isEqualToString:@"03"]) {
        //移动触发
        NSString *event = ([[content substringWithRange:NSMakeRange(4, 2)] isEqualToString:@"30"] ? @"0" : @"1");
        BOOL lockedAdv = [[content substringWithRange:NSMakeRange(10, 2)] isEqualToString:@"01"];
        NSString *period = [MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(12, 4)];
        return @{
            @"slotIndex":slotIndex,
            @"triggerType":triggerType,
            @"event":event,
            @"lockedAdv":@(lockedAdv),
            @"period":period,
        };
    }
    if ([triggerType isEqualToString:@"04"]) {
        //霍尔触发
        NSString *event = ([[content substringWithRange:NSMakeRange(4, 2)] isEqualToString:@"40"] ? @"0" : @"1");
        BOOL lockedAdv = [[content substringWithRange:NSMakeRange(10, 2)] isEqualToString:@"01"];
        return @{
            @"slotIndex":slotIndex,
            @"triggerType":triggerType,
            @"event":event,
            @"lockedAdv":@(lockedAdv),
        };
    }
    
    return @{};
}

+ (NSArray *)parseHallData:(NSArray *)list {
    if (!MKValidArray(list)) {
        return @[];
    }
    
    NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
    [dateFormatter setDateFormat:@"dd/MM/yyyy HH:mm:ss"];
    NSMutableArray *tempList = [NSMutableArray array];
    for (NSInteger i = 0; i < list.count; i ++) {
        NSString *content = list[i];
        NSInteger totalNumber = (content.length / 10);
        for (NSInteger j = 0; j < totalNumber; j ++) {
            NSString *subContent = [content substringWithRange:NSMakeRange(j * 10, 10)];
            NSInteger time = [MKBLEBaseSDKAdopter getDecimalWithHex:subContent range:NSMakeRange(0, 8)];
            NSDate *date = [NSDate dateWithTimeIntervalSince1970:time];
            NSString *timestamp = [dateFormatter stringFromDate:date];
            BOOL moved = [[subContent substringWithRange:NSMakeRange(8, 2)] isEqualToString:@"01"];
            NSDictionary *dic = @{
                @"timestamp":timestamp,
                @"moved":@(moved),
            };
            [tempList addObject:dic];
        }
    }
    return tempList;
}

+ (NSArray *)parseTemperatureHumidityData:(NSString *)content {
    if (!MKValidStr(content)) {
        return @[];
    }
    
    NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
    [dateFormatter setDateFormat:@"dd/MM/yyyy HH:mm:ss"];
    NSInteger total = content.length / 16;
    NSMutableArray *tempList = [NSMutableArray array];
    for (NSInteger i = 0; i < total; i ++) {
        NSString *subContent = [content substringWithRange:NSMakeRange(i * 16, 16)];
        NSInteger time = [MKBLEBaseSDKAdopter getDecimalWithHex:subContent range:NSMakeRange(0, 8)];
        NSDate *date = [NSDate dateWithTimeIntervalSince1970:time];
        NSString *timestamp = [dateFormatter stringFromDate:date];
        
        NSInteger tempTemp = [[MKBLEBaseSDKAdopter signedHexTurnString:[subContent substringWithRange:NSMakeRange(8, 4)]] integerValue];
        NSInteger tempHui = [MKBLEBaseSDKAdopter getDecimalWithHex:subContent range:NSMakeRange(12, 4)];
        NSString *temperature = [NSString stringWithFormat:@"%.1f",(tempTemp * 0.1)];
        NSString *humidity = [NSString stringWithFormat:@"%.1f",(tempHui * 0.1)];
        NSDictionary *htData = @{
                                 @"temperature":temperature,
                                 @"humidity":humidity,
                                 @"date":timestamp,
                                 };
        [tempList addObject:htData];
    }
    return tempList;
}

+ (NSString *)fetchAdvChannelCmd:(mk_bxs_advChannel)channel {
    switch (channel) {
        case mk_bxs_advChannel_ch37:
            return @"01";
        case mk_bxs_advChannel_ch38:
            return @"02";
        case mk_bxs_advChannel_ch37Andch38:
            return @"03";
        case mk_bxs_advChannel_ch39:
            return @"04";
        case mk_bxs_advChannel_ch37Andch39:
            return @"05";
        case mk_bxs_advChannel_ch38Andch39:
            return @"06";
        case mk_bxs_advChannel_all:
            return @"07";
    }
}

+ (NSString *)fetchSlotAdvParamsCmd:(id <mk_bxs_slotAdvContentParam>)param {
    if (param.advInterval < 20 || param.advInterval > 65535
        || param.advDuration < 1 || param.advDuration > 65535
        || param.standbyDuration < 0 || param.standbyDuration > 65535
        || param.rssi < -100 || param.rssi > 0
        || param.txPower < 0 || param.txPower > 9) {
        return @"";
    }
    NSString *advInterval = [MKBLEBaseSDKAdopter fetchHexValue:param.advInterval byteLen:2];
    NSString *advDuration = [MKBLEBaseSDKAdopter fetchHexValue:param.advDuration byteLen:2];
    NSString *standbyDuration = [MKBLEBaseSDKAdopter fetchHexValue:param.standbyDuration byteLen:2];
    NSString *rssi = [MKBLEBaseSDKAdopter hexStringFromSignedNumber:param.rssi];
    NSString *txPower = [self fetchTxPower:param.txPower];
    return [NSString stringWithFormat:@"%@%@%@%@%@",advInterval,advDuration,standbyDuration,rssi,txPower];
}

+ (NSString *)fetchSlotTriggerdAdvParamsCmd:(id <mk_bxs_slotTriggeredAdvContentParam>)param {
    if (param.advInterval < 20 || param.advInterval > 65535
        || param.advDuration < 0 || param.advDuration > 65535
        || param.rssi < -100 || param.rssi > 0
        || param.txPower < 0 || param.txPower > 9) {
        return @"";
    }
    NSString *advInterval = [MKBLEBaseSDKAdopter fetchHexValue:param.advInterval byteLen:2];
    NSString *advDuration = [MKBLEBaseSDKAdopter fetchHexValue:param.advDuration byteLen:2];
    NSString *rssi = [MKBLEBaseSDKAdopter hexStringFromSignedNumber:param.rssi];
    NSString *txPower = [self fetchTxPower:param.txPower];
    return [NSString stringWithFormat:@"%@%@%@%@",advInterval,advDuration,rssi,txPower];
}

+ (NSString *)temperatureToHexString:(NSInteger)temperature {
    // 1. 处理符号和范围
    uint8_t highByte = 0x00;
    uint8_t lowByte;
    
    if (temperature >= -128 && temperature <= 127) {
        // 使用 int8_t 存储（-128~127）
        lowByte = (uint8_t)(int8_t)temperature;
        highByte = (temperature < 0) ? 0xFF : 0x00;
    } else if (temperature >= 128 && temperature <= 150) {
        // 超出 int8_t 正范围，按无符号处理
        lowByte = (uint8_t)temperature;
        highByte = 0x00;
    } else {
        // 超出范围，强制截断（按业务需求调整）
        lowByte = (temperature < 0) ? 0x80 : 0x7F;
        highByte = (temperature < 0) ? 0xFF : 0x00;
    }
    
    // 2. 组合成十六进制字符串（大写，补零）
    NSString *hexString = [NSString stringWithFormat:@"%02X%02X", highByte, lowByte];
    return hexString;
}

+ (NSString *)temperatureValueToHexString:(NSInteger)temperature {
    // 温度值范围: -1280 ~ 1270 (对应 -128.0℃ ~ 127.0℃)
    if (temperature < -1280 || temperature > 1270) {
        return @"0000";
    }
    
    // 将温度值转为十六进制
    // 对于负数，先取绝对值，然后按位取反加1
    NSInteger value = temperature;
    NSString *hexString = @"";
    
    if (value >= 0) {
        // 正数：直接转十六进制
        hexString = [NSString stringWithFormat:@"%lX", (long)value];
    } else {
        // 负数：取绝对值，按位取反加1，得到补码
        NSInteger absValue = -value;
        // 16位补码：0xFFFF - absValue + 1
        NSInteger complement = 0x10000 - absValue;
        hexString = [NSString stringWithFormat:@"%lX", (long)complement];
    }
    
    // 补齐到4位
    while (hexString.length < 4) {
        hexString = [@"0" stringByAppendingString:hexString];
    }
    
    return hexString;
}

#pragma mark - private method
+ (NSString *)fetchUrlTypeString:(mk_bxs_urlHeaderType)urlType {
    switch (urlType) {
        case mk_bxs_urlHeaderType1:
            return @"00";
        case mk_bxs_urlHeaderType2:
            return @"01";
        case mk_bxs_urlHeaderType3:
            return @"02";
        case mk_bxs_urlHeaderType4:
            return @"03";
    }
}

+ (NSString *)getUrlIllegalContent:(NSString *)urlContent{
    if (!MKValidStr(urlContent)) {
        return @"";
    }
    NSArray *tempList = [urlContent componentsSeparatedByString:@"."];
    if (!MKValidArray(tempList)) {
        return @"";
    }
    NSString *content = @"";
    NSString *expansion = [self getExpansionHex:[@"." stringByAppendingString:[tempList lastObject]]];
    if (!MKValidStr(expansion)) {
        //如果不是符合官方要求的后缀名，判断长度是否小于2，如果是小于2则认为错误，否则直接认为符合要求
        //如果不是符合官方要求的后缀名，判断长度是否大于17，如果是大于17则认为错误，否则直接认为符合要求
        if (urlContent.length > 17 || urlContent.length < 2) {
            return @"";
        }
        for (NSInteger i = 0; i < urlContent.length; i ++) {
            int asciiCode = [urlContent characterAtIndex:i];
            content = [content stringByAppendingString:[NSString stringWithFormat:@"%1lx",(unsigned long)asciiCode]];
        }
    }else{
        NSString *tempString = @"";
        for (NSInteger i = 0; i < tempList.count - 1; i ++) {
            tempString = [tempString stringByAppendingString:[NSString stringWithFormat:@".%@",tempList[i]]];
        }
        tempString = [tempString substringFromIndex:1];
        if (tempString.length > 16 || tempString.length < 1) {
            return @"";
        }
        for (NSInteger i = 0; i < tempString.length; i ++) {
            int asciiCode = [tempString characterAtIndex:i];
            content = [content stringByAppendingString:[NSString stringWithFormat:@"%1lx",(unsigned long)asciiCode]];
        }
        content = [content stringByAppendingString:expansion];
    }
    return content;
}

+ (BOOL)regularUrl:(NSString *)url{
    if (!MKValidStr(url)) {
        return NO;
    }
    NSPredicate *pred = [NSPredicate predicateWithFormat:@"SELF MATCHES %@",@"[a-zA-z]+://[^\\s]*"];
    return [pred evaluateWithObject:url];
}

/**
 根据后缀名返回写入数据时候的hex
 
 @param expansion 后缀名
 @return hex
 */
+ (NSString *)getExpansionHex:(NSString *)expansion{
    if (!MKValidStr(expansion)) {
        return @"";
    }
    if ([expansion isEqualToString:@".com/"]) {
        return @"00";
    }else if ([expansion isEqualToString:@".org/"]){
        return @"01";
    }else if ([expansion isEqualToString:@".edu/"]){
        return @"02";
    }else if ([expansion isEqualToString:@".net/"]){
        return @"03";
    }else if ([expansion isEqualToString:@".info/"]){
        return @"04";
    }else if ([expansion isEqualToString:@".biz/"]){
        return @"05";
    }else if ([expansion isEqualToString:@".gov/"]){
        return @"06";
    }else if ([expansion isEqualToString:@".com"]){
        return @"07";
    }else if ([expansion isEqualToString:@".org"]){
        return @"08";
    }else if ([expansion isEqualToString:@".edu"]){
        return @"09";
    }else if ([expansion isEqualToString:@".net"]){
        return @"0a";
    }else if ([expansion isEqualToString:@".info"]){
        return @"0b";
    }else if ([expansion isEqualToString:@".biz"]){
        return @"0c";
    }else if ([expansion isEqualToString:@".gov"]){
        return @"0d";
    }else{
        return @"";
    }
}

@end
