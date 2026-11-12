//
//  MKBXSExcelManager.m
//  MKBXPSeriesSlathf_Example
//
//  Created by aa on 2025/2/26.
//  Copyright © 2025 lovexiaoxia. All rights reserved.
//

#import "MKBXSExcelManager.h"

#import "xlsxwriter.h"

#import "MKMacroDefines.h"
#import "NSString+MKAdd.h"

@implementation MKBXSExcelManager

+ (void)exportExcelWithTHDataList:(NSArray <NSDictionary *>*)list
                       summaryInfo:(NSDictionary *)summaryInfo
                         sucBlock:(void(^)(void))sucBlock
                      failedBlock:(void(^)(NSError *error))failedBlock {
    if (!ValidArray(list)) {
        if (sucBlock) {
            moko_dispatch_main_safe(^{ sucBlock(); });
        }
        return;
    }
    
    BOOL hasHumidity = [summaryInfo[@"hasHumidity"] boolValue];
    
    // 文件名
    NSString *documentPath = [NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) objectAtIndex:0];
    NSString *fileName = hasHumidity ? @"Temperature&HumidityDatas.xlsx" : @"Temperature.xlsx";
    NSString *path = [documentPath stringByAppendingPathComponent:fileName];
    
    lxw_workbook *workbook = workbook_new([path UTF8String]);
    
    // Sheet 1: Logger Data Records
    [self writeDataRecordsSheet:workbook list:list hasHumidity:hasHumidity];
    
    // Sheet 2: Logger Summary
    [self writeLoggerSummarySheet:workbook
                              list:list
                       summaryInfo:summaryInfo
                        hasHumidity:hasHumidity];
    
    lxw_error err = workbook_close(workbook);
    if (err != LXW_NO_ERROR) {
        NSError *error = [[NSError alloc] initWithDomain:@"excelOperation"
                                                    code:-999
                                                userInfo:@{@"errorInfo":@"Export Failed"}];
        if (failedBlock) {
            moko_dispatch_main_safe(^{ failedBlock(error); });
        }
        return;
    }
    if (sucBlock) {
        moko_dispatch_main_safe(^{ sucBlock(); });
    }
}

#pragma mark - Sheet 1: Logger Data Records

+ (void)writeDataRecordsSheet:(lxw_workbook *)workbook
                         list:(NSArray *)list
                  hasHumidity:(BOOL)hasHumidity {
    lxw_sheet *ws = workbook_add_worksheet(workbook, "Logger Data Records");
    worksheet_set_column(ws, 0, hasHumidity ? 2 : 1, 50, NULL);
    
    lxw_format *headerFmt = workbook_add_format(workbook);
    format_set_bold(headerFmt);
    format_set_align(headerFmt, LXW_ALIGN_VERTICAL_CENTER);
    
    worksheet_write_string(ws, 0, 0, "Date", headerFmt);
    worksheet_write_string(ws, 0, 1, "Temperature", headerFmt);
    if (hasHumidity) {
        worksheet_write_string(ws, 0, 2, "Humidity", headerFmt);
    }
    
    for (NSInteger i = 0; i < list.count; i++) {
        NSDictionary *d = list[i];
        worksheet_write_string(ws, i + 1, 0, [SafeStr(d[@"date"]) UTF8String], NULL);
        worksheet_write_string(ws, i + 1, 1, [SafeStr(d[@"temperature"]) UTF8String], NULL);
        if (hasHumidity) {
            worksheet_write_string(ws, i + 1, 2, [SafeStr(d[@"humidity"]) UTF8String], NULL);
        }
    }
}

#pragma mark - Sheet 2: Logger Summary

+ (void)writeLoggerSummarySheet:(lxw_workbook *)workbook
                           list:(NSArray *)list
                    summaryInfo:(NSDictionary *)summaryInfo
                     hasHumidity:(BOOL)hasHumidity {
    lxw_sheet *ws = workbook_add_worksheet(workbook, "Logger Summary");
    worksheet_set_column(ws, 0, 0, 28, NULL);
    worksheet_set_column(ws, 1, 1, 50, NULL);
    
    // 格式
    lxw_format *titleFmt = workbook_add_format(workbook);
    format_set_bold(titleFmt);
    format_set_align(titleFmt, LXW_ALIGN_CENTER);
    format_set_align(titleFmt, LXW_ALIGN_VERTICAL_CENTER);
    
    lxw_format *labelFmt = workbook_add_format(workbook);
    format_set_bold(labelFmt);
    format_set_align(labelFmt, LXW_ALIGN_LEFT);
    format_set_align(labelFmt, LXW_ALIGN_VERTICAL_CENTER);
    
    lxw_format *valueFmt = workbook_add_format(workbook);
    format_set_align(valueFmt, LXW_ALIGN_LEFT);
    format_set_align(valueFmt, LXW_ALIGN_VERTICAL_CENTER);
    
    // 标题合并
    worksheet_merge_range(ws, 0, 0, 0, 1, "Logger Summary", titleFmt);
    
    // 计算汇总
    NSDictionary *calc = [self calculateSummary:list hasHumidity:hasHumidity];
    
    NSInteger row = 2;
    [self put:ws row:&row label:"MAC Address" value:SafeStr(summaryInfo[@"macAddress"]) lfmt:labelFmt vfmt:valueFmt];
    
    NSString *si = [SafeStr(summaryInfo[@"samplingInterval"]) stringByAppendingString:@" s"];
    [self put:ws row:&row label:"Sampling interval" value:si lfmt:labelFmt vfmt:valueFmt];
    
    // Storage interval 自动换算
    NSInteger storageSec = [SafeStr(summaryInfo[@"storageInterval"]) integerValue];
    NSString *storageDisp;
    if (storageSec >= 60 && storageSec % 60 == 0) {
        storageDisp = [NSString stringWithFormat:@"%ld min", (long)(storageSec / 60)];
    } else {
        storageDisp = [NSString stringWithFormat:@"%ld s", (long)storageSec];
    }
    [self put:ws row:&row label:"Storage interval" value:storageDisp lfmt:labelFmt vfmt:valueFmt];
    
    [self put:ws row:&row label:"Start Time" value:SafeStr(calc[@"startTime"]) lfmt:labelFmt vfmt:valueFmt];
    [self put:ws row:&row label:"End Time" value:SafeStr(calc[@"endTime"]) lfmt:labelFmt vfmt:valueFmt];
    [self put:ws row:&row label:"Total Duration Recorded" value:SafeStr(calc[@"duration"]) lfmt:labelFmt vfmt:valueFmt];
    [self put:ws row:&row label:"Total Data Recorded" value:[NSString stringWithFormat:@"%ld", (long)list.count] lfmt:labelFmt vfmt:valueFmt];
    
    // 温度
    [self put:ws row:&row label:"Max Temperature" value:SafeStr(calc[@"maxTemp"]) lfmt:labelFmt vfmt:valueFmt];
    NSString *mt = SafeStr(calc[@"maxTempTime"]);
    if (mt.length > 0) { [self put:ws row:&row label:"" value:mt lfmt:labelFmt vfmt:valueFmt]; }
    
    [self put:ws row:&row label:"Min Temperature" value:SafeStr(calc[@"minTemp"]) lfmt:labelFmt vfmt:valueFmt];
    NSString *mit = SafeStr(calc[@"minTempTime"]);
    if (mit.length > 0) { [self put:ws row:&row label:"" value:mit lfmt:labelFmt vfmt:valueFmt]; }
    
    [self put:ws row:&row label:"Average Temperature" value:SafeStr(calc[@"avgTemp"]) lfmt:labelFmt vfmt:valueFmt];
    
    // 湿度
    if (hasHumidity) {
        [self put:ws row:&row label:"Max Humidity" value:SafeStr(calc[@"maxHum"]) lfmt:labelFmt vfmt:valueFmt];
        NSString *mh = SafeStr(calc[@"maxHumTime"]);
        if (mh.length > 0) { [self put:ws row:&row label:"" value:mh lfmt:labelFmt vfmt:valueFmt]; }
        
        [self put:ws row:&row label:"Min Humidity" value:SafeStr(calc[@"minHum"]) lfmt:labelFmt vfmt:valueFmt];
        NSString *mih = SafeStr(calc[@"minHumTime"]);
        if (mih.length > 0) { [self put:ws row:&row label:"" value:mih lfmt:labelFmt vfmt:valueFmt]; }
        
        [self put:ws row:&row label:"Average Humidity" value:SafeStr(calc[@"avgHum"]) lfmt:labelFmt vfmt:valueFmt];
    }
}

+ (void)put:(lxw_sheet *)ws
        row:(NSInteger *)row
      label:(const char *)label
      value:(NSString *)value
      lfmt:(lxw_format *)lfmt
      vfmt:(lxw_format *)vfmt {
    worksheet_write_string(ws, *row, 0, label, lfmt);
    worksheet_write_string(ws, *row, 1, [value UTF8String], vfmt);
    (*row)++;
}

#pragma mark - 计算汇总

+ (NSDictionary *)calculateSummary:(NSArray *)list hasHumidity:(BOOL)hasHumidity {
    NSMutableDictionary *result = [NSMutableDictionary dictionary];
    if (list.count == 0) return result;
    
    NSDateFormatter *fmt = [[NSDateFormatter alloc] init];
    fmt.dateFormat = @"dd/MM/yyyy HH:mm:ss";
    
    NSDate *startDate = nil, *endDate = nil;
    NSString *startTime = @"", *endTime = @"";
    
    CGFloat maxTemp = -FLT_MAX, minTemp = FLT_MAX, tempSum = 0;
    NSInteger tempCount = 0;
    NSString *maxTempTime = @"", *minTempTime = @"";
    BOOL hasT = NO;
    
    CGFloat maxHum = -FLT_MAX, minHum = FLT_MAX, humSum = 0;
    NSInteger humCount = 0;
    NSString *maxHumTime = @"", *minHumTime = @"";
    BOOL hasH = NO;
    
    for (NSDictionary *d in list) {
        // 日期
        NSString *ds = d[@"date"];
        NSDate *dt = [fmt dateFromString:ds];
        if (dt) {
            if (!startDate || [dt compare:startDate] == NSOrderedAscending) {
                startDate = dt; startTime = ds;
            }
            if (!endDate || [dt compare:endDate] == NSOrderedDescending) {
                endDate = dt; endTime = ds;
            }
        }
        
        // 温度
        NSString *ts = d[@"temperature"];
        if (ts.length > 0 && ![ts isEqualToString:@"N/A"]) {
            CGFloat t = [ts floatValue];
            if (t > maxTemp || !hasT) { maxTemp = t; maxTempTime = ds; }
            if (t < minTemp || !hasT) { minTemp = t; minTempTime = ds; }
            tempSum += t; tempCount++; hasT = YES;
        }
        
        // 湿度
        if (hasHumidity) {
            NSString *hs = d[@"humidity"];
            if (hs.length > 0 && ![hs isEqualToString:@"N/A"]) {
                CGFloat h = [hs floatValue];
                if (h > maxHum || !hasH) { maxHum = h; maxHumTime = ds; }
                if (h < minHum || !hasH) { minHum = h; minHumTime = ds; }
                humSum += h; humCount++; hasH = YES;
            }
        }
    }
    
    // Total Duration
    NSString *duration = @"";
    if (startDate && endDate) {
        NSInteger sec = (NSInteger)[endDate timeIntervalSinceDate:startDate];
        NSInteger days = sec / 86400;
        NSInteger hours = (sec % 86400) / 3600;
        NSInteger mins = (sec % 3600) / 60;
        NSInteger s = sec % 60;
        if (days > 0) {
            duration = [NSString stringWithFormat:@"%ld Day %ld Hour %ld Min %ld Sec", (long)days, (long)hours, (long)mins, (long)s];
        } else if (hours > 0) {
            duration = [NSString stringWithFormat:@"%ld Hour %ld Min %ld Sec", (long)hours, (long)mins, (long)s];
        } else if (mins > 0) {
            duration = [NSString stringWithFormat:@"%ld Min %02ld Sec", (long)mins, (long)s];
        } else {
            duration = [NSString stringWithFormat:@"%ld Sec", (long)s];
        }
    }
    
    result[@"startTime"] = startTime;
    result[@"endTime"] = endTime;
    result[@"duration"] = duration;
    result[@"maxTemp"]    = hasT ? [NSString stringWithFormat:@"%.1f°C", maxTemp] : @"N/A";
    result[@"maxTempTime"] = maxTempTime;
    result[@"minTemp"]    = hasT ? [NSString stringWithFormat:@"%.1f°C", minTemp] : @"N/A";
    result[@"minTempTime"] = minTempTime;
    result[@"avgTemp"]    = hasT ? [NSString stringWithFormat:@"%.1f°C", tempSum / tempCount] : @"N/A";
    
    if (hasHumidity) {
        result[@"maxHum"]     = hasH ? [NSString stringWithFormat:@"%.1f%%RH", maxHum] : @"N/A";
        result[@"maxHumTime"] = maxHumTime;
        result[@"minHum"]     = hasH ? [NSString stringWithFormat:@"%.1f%%RH", minHum] : @"N/A";
        result[@"minHumTime"] = minHumTime;
        result[@"avgHum"]     = hasH ? [NSString stringWithFormat:@"%.1f%%RH", humSum / humCount] : @"N/A";
    }
    
    return result;
}

@end
