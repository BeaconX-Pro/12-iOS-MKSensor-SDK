//
//  MKBXSNewExportDataController.m
//  MKBXPSeriesSlathf_Example
//
//  Created by aa on 2026/9/1.
//  Copyright © 2026 lovexiaoxia. All rights reserved.
//

#import "MKBXSNewExportDataController.h"

#import <MessageUI/MessageUI.h>
#import <sys/utsname.h>

#import "Masonry.h"

#import "MKMacroDefines.h"
#import "UIView+MKAdd.h"

#import "MKHudManager.h"
#import "MKCustomUIAdopter.h"
#import "MKAlertView.h"

#import "MKBXSConnectManager.h"
#import "MKBXSExcelManager.h"
#import "MKBXSExportSummaryModel.h"

#import "MKBLEBaseSDKAdopter.h"
#import "MKBXSCentralManager.h"
#import "MKBXSInterface+MKBXSConfig.h"

#import "MKBXSExportDataHeaderView.h"
#import "MKBXSFilterHistoryDataView.h"
#import "MKBXSHistoryDataMaskView.h"

#import "MKBXSExportHTDataCurveView.h"
#import "MKBXSExportTempDataCurveView.h"

#import "MKBXSFilterHistoryDataController.h"

#define textBackViewHeight (kViewHeight - kTopBarHeight - 170.f)

static CGFloat timeTextViewWidth = 130.f;
static CGFloat htTextViewWidth = 80.f;
static CGFloat htTextViewOffset_Y = 190.f;

#define textViewSpace (kViewWidth - 30.f - timeTextViewWidth - 2 * htTextViewWidth) / 4

/// 每次 parseTimer 触发时批量处理的包数上限，防止单次占用主线程过久
static const NSInteger kBatchProcessLimit = 50;

@interface MKBXSNewExportDataController ()<
MFMailComposeViewControllerDelegate,
MKBXSExportDataHeaderViewDelegate,
MKBXSFilterHistoryDataViewDelegate
>

@property (nonatomic, strong)UIView *backView;

@property (nonatomic, strong)MKBXSExportDataHeaderView *topView;

@property (nonatomic, strong)MKBXSFilterHistoryDataView *filterView;

@property (nonatomic, strong)UITextView *textView;

@property (nonatomic, strong)UIView *curveContainerView;

/// 接收数据定时器
@property (nonatomic, strong)dispatch_source_t parseTimer;

@property (nonatomic, assign)BOOL receiveComplete;

@property (nonatomic, strong)NSMutableArray *temperatureList;

@property (nonatomic, strong)NSMutableArray *humidityList;

@property (nonatomic, strong)UIView *textBackView;

@property (nonatomic, strong)NSMutableArray *dataList;

@property (nonatomic, strong)NSMutableArray *contentList;

@property (nonatomic, strong)NSDateFormatter *dateFormatter;

@property (nonatomic, strong)NSDate *runDate;

/// 用 NSMutableString 避免 stringByAppendingString 的 O(n²) 内存复制
@property (nonatomic, strong)NSMutableString *textMsg;

@property (nonatomic, strong)MKBXSHistoryDataMaskView *maskView;

@property (nonatomic, assign)NSInteger totalCount;

/// 设备接口返回的真实总记录数（固定值，用于 Sum records 显示）
@property (nonatomic, assign)NSInteger recordTotalCount;

@property (nonatomic, assign)NSInteger parseIndex;

@property (nonatomic, assign)BOOL hasHumidity;

/// 断点存储间隔队列 (AA0B / 0x81)
@property (nonatomic, strong) NSMutableArray *intervalList;
/// 当前断点索引
@property (nonatomic, assign) NSInteger breakpointIndex;
/// 上一条计算出的时间戳
@property (nonatomic, strong) NSDate *lastCalculatedDate;
/// AA0B 间隔数据是否已就绪
@property (nonatomic, assign) BOOL intervalReady;

@end

@implementation MKBXSNewExportDataController

- (void)dealloc {
    NSLog(@"MKBXSNewExportDataController销毁");
    [[NSNotificationCenter defaultCenter] removeObserver:self];
    [[MKBXSCentralManager shared] notifyRecordTHData:NO];
    if (self.parseTimer) {
        dispatch_cancel(self.parseTimer);
    }
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    self.navigationController.interactivePopGestureRecognizer.enabled = YES;
}

- (void)viewDidAppear:(BOOL)animated{
    [super viewDidAppear:animated];
    //本页面禁止右划退出手势
    self.navigationController.interactivePopGestureRecognizer.enabled = NO;
}

- (void)viewDidLoad {
    [super viewDidLoad];

    // 判断是否带湿度
    // thStatus: 0=无传感器, 1=SHT30/SHT31(温湿度), 2=SHT40(温湿度), 3=STS40(温度), 4=SHT43(温湿度)
    // 只有 thStatus == 3 时才是纯温度，其他带湿度的情况都显示温湿度
    MKBXSConnectManager *manager = [MKBXSConnectManager shared];
    self.hasHumidity = (manager.thSensorType == MKBXSTHSensorType_TH);

    [self readDeviceRunTimes];
}

#pragma mark - MFMailComposeViewControllerDelegate
- (void)mailComposeController:(MFMailComposeViewController *)controller didFinishWithResult:(MFMailComposeResult)result error:(NSError *)error{
    switch (result) {
        case MFMailComposeResultCancelled:  //取消
            break;
        case MFMailComposeResultSaved:      //用户保存
            break;
        case MFMailComposeResultSent:       //用户点击发送
            [self.view showCentralToast:@"send success"];
            break;
        case MFMailComposeResultFailed: //用户尝试保存或发送邮件失败
            break;
        default:
            break;
    }
    [self dismissViewControllerAnimated:YES completion:nil];
}

#pragma mark - MKBXSExportDataHeaderViewDelegate

- (void)bxs_syncButtonPressed:(BOOL)selected {
    if (selected) {
        //开始旋转
        self.textView.text = @"";
        [self.textMsg setString:@""];
        [self.contentList removeAllObjects];
        [self.dataList removeAllObjects];
        [self.temperatureList removeAllObjects];
        [self.humidityList removeAllObjects];
        [self.intervalList removeAllObjects];
        self.breakpointIndex = 0;
        self.lastCalculatedDate = nil;

        [self readTotalNumbers];
        return;
    }
    [[MKBXSCentralManager shared] notifyRecordTHData:NO];
    self.receiveComplete = NO;
    self.totalCount = 0;
    self.parseIndex = 0;
    [self.filterView updateSumRecords:0 filterRecords:0];
    if (self.parseTimer) {
        dispatch_cancel(self.parseTimer);
    }
}

- (void)bxs_switchButtonPressed:(BOOL)selected {
    if (selected) {
        //显示曲线图
        [UIView animateWithDuration:.3f animations:^{
            self.textBackView.frame = CGRectMake(-(kViewWidth - 10.f), htTextViewOffset_Y, kViewWidth - 30.f, textBackViewHeight);
            self.curveContainerView.frame = CGRectMake(10.f, htTextViewOffset_Y, kViewWidth - 30.f, textBackViewHeight);
        } completion:^(BOOL finished) {
            [self drawCurveView];
        }];
        return;
    }
    //显示textView
    [UIView animateWithDuration:.3f animations:^{
        self.textBackView.frame = CGRectMake(10.f, htTextViewOffset_Y, kViewWidth - 30.f, textBackViewHeight);
        self.curveContainerView.frame = CGRectMake(kViewWidth - 10.f, htTextViewOffset_Y, kViewWidth - 30.f, textBackViewHeight);
    } completion:^(BOOL finished) {

    }];
}

- (void)bxs_deleteButtonPressed {
    @weakify(self);
    MKAlertViewAction *cancelAction = [[MKAlertViewAction alloc] initWithTitle:@"Cancel" handler:^{
    }];

    MKAlertViewAction *confirmAction = [[MKAlertViewAction alloc] initWithTitle:@"OK" handler:^{
        @strongify(self);
        [self deleteRecordDatas];
    }];
    NSString *msg = self.hasHumidity ? @"Are you sure to erase all the saved T&H datas?" : @"Are you sure to erase all the saved temperature datas?";
    MKAlertView *alertView = [[MKAlertView alloc] init];
    [alertView addAction:cancelAction];
    [alertView addAction:confirmAction];
    [alertView showAlertWithTitle:@"Warning!" message:msg notificationName:@"mk_bxs_needDismissAlert"];
}

- (void)bxs_exportButtonPressed {
    [[MKHudManager share] showHUDWithTitle:@"Reading..." inView:self.view isPenetration:NO];
    MKBXSExportSummaryModel *model = [[MKBXSExportSummaryModel alloc] init];
    [model readWithSucBlock:^{
        [[MKHudManager share] hide];
        [[MKHudManager share] showHUDWithTitle:@"Waiting..." inView:self.view isPenetration:NO];
        [MKBXSExcelManager exportExcelWithTHDataList:self.dataList
                                       summaryInfo:model.summaryInfo
                                          sucBlock:^{
            [[MKHudManager share] hide];
            [self sharedExcel];
        } failedBlock:^(NSError * _Nonnull error) {
            [[MKHudManager share] hide];
            [self.view showCentralToast:error.userInfo[@"errorInfo"]];
        }];
    } failedBlock:^(NSError *error) {
        [[MKHudManager share] hide];
        [self.view showCentralToast:error.userInfo[@"errorInfo"]];
    }];
}

#pragma mark - MKBXSFilterHistoryDataViewDelegate
- (void)bxs_dateSelectedView_startPressed:(NSString *)startDate endDate:(NSString *)endDate {
    NSLog(@"%@   %@",startDate,endDate);
    [[MKHudManager share] showHUDWithTitle:@"Loading..." inView:self.view isPenetration:NO];
    NSDate *start = [self.dateFormatter dateFromString:startDate];
    NSDate *end = [self.dateFormatter dateFromString:endDate];
    NSArray *allDataList = [self.dataList copy];
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        NSPredicate *predicate = [NSPredicate predicateWithBlock:^BOOL(NSDictionary *data, NSDictionary *bindings) {
            NSDate *date = [self.dateFormatter dateFromString:data[@"date"]];
            return ([date compare:start] != NSOrderedAscending) && ([date compare:end] != NSOrderedDescending);
        }];
        NSArray *filteredDataList = [allDataList filteredArrayUsingPredicate:predicate];
        moko_dispatch_main_safe(^{
            [[MKHudManager share] hide];
            if (!ValidArray(filteredDataList)) {
                [self.view showCentralToast:@"No matching data!"];
                return;
            }
            MKBXSFilterHistoryDataController *vc = [[MKBXSFilterHistoryDataController alloc] init];
            vc.dataList = [NSArray arrayWithArray:filteredDataList];
            [self.navigationController pushViewController:vc animated:YES];
        });
    });
}

#pragma mark - note
- (void)receiveRecordHTData:(NSNotification *)note {
    NSString *content = note.userInfo[@"content"];
    NSInteger total = [MKBLEBaseSDKAdopter getDecimalWithHex:content range:NSMakeRange(6, 4)];
    NSInteger index = [MKBLEBaseSDKAdopter getDecimalWithHex:content range:NSMakeRange(10, 4)];
    self.totalCount = total;

    // 按包索引存储，确保顺序正确
    while (self.contentList.count <= index) {
        [self.contentList addObject:[NSNull null]];
    }
    [self.contentList replaceObjectAtIndex:index withObject:content];

    if (total == (index + 1)) {
        [[MKBXSCentralManager shared] notifyRecordTHData:NO];
    }
}

- (void)receiveAbnormalCheckpointInterval:(NSNotification *)note {
    NSString *content = note.userInfo[@"content"];
    NSInteger total = [MKBLEBaseSDKAdopter getDecimalWithHex:content range:NSMakeRange(6, 4)];
    NSInteger index = [MKBLEBaseSDKAdopter getDecimalWithHex:content range:NSMakeRange(10, 4)];

    // 跳过 8 字节包头，解析 10 字节/条的间隔记录
    NSString *dataHex = [content substringFromIndex:16];
    NSInteger recordCount = dataHex.length / 20;
    for (NSInteger i = 0; i < recordCount; i++) {
        NSString *record = [dataHex substringWithRange:NSMakeRange(i * 20, 20)];
        // 2字节 index + 4字节 recordTime(MC) + 4字节 interval(MS)
        NSInteger recordIndex = strtoul([[record substringWithRange:NSMakeRange(0, 4)] UTF8String], 0, 16);
        NSInteger recordTime = strtoul([[record substringWithRange:NSMakeRange(4, 8)] UTF8String], 0, 16);
        NSInteger interval = strtoul([[record substringWithRange:NSMakeRange(12, 8)] UTF8String], 0, 16);

        [self.intervalList addObject:@{
            @"index": @(recordIndex),
            @"recordTime": @(recordTime),
            @"interval": @(interval),
        }];
    }

    if (total == (index + 1)) {
        [[MKBXSCentralManager shared] notifyAbnormalPointInterval:NO];
        if (!self.intervalReady) {
            self.intervalReady = YES;
            [self startTHDataReceive];
        }
    }
}

#pragma mark - interface
- (void)deleteRecordDatas {
    [self.dataList removeAllObjects];
    [self.temperatureList removeAllObjects];
    [self.humidityList removeAllObjects];
    [self.contentList removeAllObjects];
    [self.intervalList removeAllObjects];
    self.breakpointIndex = 0;
    self.lastCalculatedDate = nil;
    [self.textView setText:@""];
    [self.textMsg setString:@""];
    [self.topView resetAllStatus];
    [self.filterView updateSumRecords:0 filterRecords:0];
    //显示textView
    [UIView animateWithDuration:.3f animations:^{
        self.textBackView.frame = CGRectMake(10.f, htTextViewOffset_Y, kViewWidth - 30.f, textBackViewHeight);
        self.curveContainerView.frame = CGRectMake(kViewWidth - 10.f, htTextViewOffset_Y, kViewWidth - 30.f, textBackViewHeight);
    } completion:nil];
    [[MKBXSCentralManager shared] notifyRecordTHData:NO];
    [[MKHudManager share] showHUDWithTitle:@"Setting..." inView:self.view isPenetration:NO];
    [MKBXSInterface bxs_deleteBXPRecordHTDatasWithSucBlock:^{
        [[MKHudManager share] hide];
        [self.view showCentralToast:@"Empty successfully!"];
    } failedBlock:^(NSError * _Nonnull error) {
        [[MKHudManager share] hide];
        [self.view showCentralToast:error.userInfo[@"errorInfo"]];
    }];
}

- (void)readDeviceRunTimes {
    [[MKHudManager share] showHUDWithTitle:@"Reading..." inView:self.view isPenetration:NO];
    [MKBXSInterface bxs_readDeviceRuntimeWithSucBlock:^(id  _Nonnull returnData) {
        NSInteger count = [returnData[@"result"][@"time"] integerValue];
        NSTimeInterval current = [[NSDate date] timeIntervalSince1970];
        self.runDate = [NSDate dateWithTimeIntervalSince1970:(current - count)];

        [[MKBXSCentralManager shared] notifyAbnormalPointInterval:NO];

        [self loadSubViews];
        [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector(receiveAbnormalCheckpointInterval:)
                                                     name:mk_bxs_receiveAbnormalCheckpointIntervalNotification
                                                   object:nil];
        [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector(receiveRecordHTData:)
                                                     name:mk_bxs_receiveRecordHTDataNotification
                                                   object:nil];
        [[MKHudManager share] hide];
    } failedBlock:^(NSError * _Nonnull error) {
        [[MKHudManager share] hide];
        [self.view showCentralToast:error.userInfo[@"errorInfo"]];
    }];
}

- (void)readTotalNumbers {
    [[MKHudManager share] showHUDWithTitle:@"Reading..." inView:self.view isPenetration:NO];
    self.receiveComplete = NO;
    self.totalCount = 0;
    self.recordTotalCount = 0;
    self.parseIndex = 0;
    [MKBXSInterface bxs_readHTRecordTotalNumbersWithSucBlock:^(id  _Nonnull returnData) {
        [[MKHudManager share] hide];
        NSInteger count = [returnData[@"result"][@"count"] integerValue];
        self.recordTotalCount = count;
        [self.maskView showWithView:self.view];
        [self.maskView updateTotalNumber:returnData[@"result"][@"count"]];
        [self.filterView updateSumRecords:count filterRecords:0];
        if (count == 0) {
            [self.topView resetAllStatus];
            self.textView.text = @"";
            [self.textMsg setString:@""];
            [self.maskView updateCurrentNumber:@"0"];
            [self.filterView updateSumRecords:0 filterRecords:0];
            [self performSelector:@selector(dismissMaskView) withObject:nil afterDelay:2.f];
            return;
        }
        // 先读取 AA0B 间隔队列数据，完成后才启动 AA09
        self.intervalReady = NO;
        [[MKBXSCentralManager shared] notifyAbnormalPointInterval:YES];
        // 3秒超时保护：如果 AA0B 无数据，直接读取温湿度
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 3 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{
            if (!self.intervalReady) {
                self.intervalReady = YES;
                [self startTHDataReceive];
            }
        });
    } failedBlock:^(NSError * _Nonnull error) {
        [[MKHudManager share] hide];
        [self.view showCentralToast:error.userInfo[@"errorInfo"]];
    }];
}

- (void)startTHDataReceive {
    [[MKBXSCentralManager shared] notifyRecordTHData:YES];
    [self startParseTimer];
}

#pragma mark - private method
- (void)startParseTimer {
    self.parseTimer = dispatch_source_create(DISPATCH_SOURCE_TYPE_TIMER, 0, 0,dispatch_get_global_queue(0, 0));
    // 0.1s 间隔 + 批量处理，让解析速度跟上 BLE 接收速度（约 20 包/s）
    dispatch_source_set_timer(self.parseTimer, dispatch_time(DISPATCH_TIME_NOW, 0.1 * NSEC_PER_SEC),  0.1 * NSEC_PER_SEC, 0);
    @weakify(self);
    dispatch_source_set_event_handler(self.parseTimer, ^{
        @strongify(self);
        if (self.receiveComplete) {
            //数据接收完毕并且已经解析完毕
            dispatch_async(dispatch_get_main_queue(), ^{
                dispatch_cancel(self.parseTimer);
                [self.topView resetAllStatus];
                self.textView.text = self.textMsg;
                [self.textView scrollRangeToVisible:NSMakeRange(0, 1)];
                [self performSelector:@selector(dismissMaskView) withObject:nil afterDelay:2.f];
            });
        }
        dispatch_async(dispatch_get_main_queue(), ^{
            // 批量处理：每次最多 kBatchProcessLimit 包，比原来每 0.3s 只处理 1 包快几十倍
            NSInteger limit = kBatchProcessLimit;
            while (limit-- > 0) {
                if (self.parseIndex >= self.contentList.count) {
                    break;
                }
                id content = self.contentList[self.parseIndex];
                if ([content isKindOfClass:[NSNull class]]) {
                    // 还没到这个包，停下来等下一轮
                    break;
                }
                NSString *text = [self parseTemperatureHumidityData:[content substringFromIndex:16]];
                // NSMutableString appendString 是摊还 O(1)，比原来 immutable stringByAppendingString 的 O(n²) 快很多
                [self.textMsg appendString:text];
                [self.maskView updateCurrentNumber:[NSString stringWithFormat:@"%ld",(long)self.dataList.count]];
                [self.filterView updateSumRecords:self.recordTotalCount filterRecords:self.dataList.count];

                self.parseIndex ++;
                if (self.parseIndex == self.totalCount) {
                    self.receiveComplete = YES;
                    break;
                }
            }
        });

    });
    dispatch_resume(self.parseTimer);
}

- (void)drawCurveView {
    [[MKHudManager share] showHUDWithTitle:@"Loading..." inView:self.view isPenetration:NO];

    if (self.hasHumidity) {
        // 温湿度曲线
        MKBXSExportHTDataCurveView *curveView = (MKBXSExportHTDataCurveView *)[self.curveContainerView viewWithTag:100];
        if (curveView) {
            [curveView updateTemperatureDatas:self.temperatureList
                               temperatureMax:[[self.temperatureList valueForKeyPath:@"@max.floatValue"] floatValue]
                               temperatureMin:[[self.temperatureList valueForKeyPath:@"@min.floatValue"] floatValue]
                                 humidityList:self.humidityList
                                  humidityMax:[[self.humidityList valueForKeyPath:@"@max.floatValue"] floatValue]
                                  humidityMin:[[self.humidityList valueForKeyPath:@"@min.floatValue"] floatValue]
                                completeBlock:^{
                [[MKHudManager share] hide];
            }];
        }
    } else {
        // 温度曲线
        MKBXSExportTempDataCurveView *curveView = (MKBXSExportTempDataCurveView *)[self.curveContainerView viewWithTag:101];
        if (curveView) {
            [curveView updateTemperatureDatas:self.temperatureList
                               temperatureMax:[[self.temperatureList valueForKeyPath:@"@max.floatValue"] floatValue]
                               temperatureMin:[[self.temperatureList valueForKeyPath:@"@min.floatValue"] floatValue]
                                completeBlock:^{
                [[MKHudManager share] hide];
            }];
        }
    }
}

- (void)dismissMaskView {
    [self.maskView dismiss];
}

- (NSString *)parseTemperatureHumidityData:(NSString *)content {
    NSInteger total = content.length / 16;
    NSMutableString *text = [NSMutableString string];
    for (NSInteger i = 0; i < total; i++) {
        NSString *subContent = [content substringWithRange:NSMakeRange(i * 16, 16)];
        NSInteger recordTime = strtoul([[subContent substringWithRange:NSMakeRange(0, 8)] UTF8String], 0, 16);

        NSDate *timestamp = nil;
        if (recordTime < 1577808000) {
            // Counter 值，需要反推
            if (self.dataList.count == 0) {
                // 第一条数据
                NSInteger mCount = (NSInteger)[[NSDate date] timeIntervalSinceDate:self.runDate];
                if (recordTime >= mCount) {
                    // Counter >= 设备运行时间，设备已有≥32条存储后重新上电
                    timestamp = [NSDate date];
                } else {
                    timestamp = [self.runDate dateByAddingTimeInterval:recordTime];
                }
            } else {
                // 第二条及之后，用上一条时间戳减去存储间隔
                if (self.breakpointIndex < self.intervalList.count) {
                    NSDictionary *interval = self.intervalList[self.breakpointIndex];
                    NSInteger intervalRecordTime = [interval[@"recordTime"] integerValue];
                    NSInteger intervalValue = [interval[@"interval"] integerValue];

                    if (recordTime < intervalRecordTime) {
                        // 已跨过当前断点，切换到下一个间隔
                        self.breakpointIndex++;
                        if (self.breakpointIndex < self.intervalList.count) {
                            interval = self.intervalList[self.breakpointIndex];
                            intervalValue = [interval[@"interval"] integerValue];
                        }
                    } else if (recordTime == intervalRecordTime) {
                        // 正好到断点，下一条用新间隔
                        self.breakpointIndex++;
                    }
                    timestamp = [self.lastCalculatedDate dateByAddingTimeInterval:-intervalValue];
                } else {
                    // 间隔队列已用完，用上一条时间戳近似
                    timestamp = self.lastCalculatedDate;
                }
            }
        } else {
            // 真实时间戳，直接使用
            timestamp = [NSDate dateWithTimeIntervalSince1970:recordTime];
        }
        self.lastCalculatedDate = timestamp;
        NSString *timeStr = [self.dateFormatter stringFromDate:timestamp];

        // 温度 (有符号 short * 0.1)
        NSString *tempHex = [subContent substringWithRange:NSMakeRange(8, 4)];
        NSString *temperature;
        NSString *tempDisplay;
        if ([tempHex.uppercaseString isEqualToString:@"7FFF"]) {
            temperature = @"N/A";
            tempDisplay = @"N/A℃";
        } else {
            NSInteger tempRaw = [[MKBLEBaseSDKAdopter signedHexTurnString:tempHex] integerValue];
            temperature = [NSString stringWithFormat:@"%.1f", tempRaw * 0.1];
            tempDisplay = [NSString stringWithFormat:@"%@℃", temperature];
        }
        [self.temperatureList addObject:temperature];

        NSString *tempString;
        if (self.hasHumidity) {
            NSString *humHex = [subContent substringWithRange:NSMakeRange(12, 4)];
            NSString *humidity;
            NSString *humDisplay;
            if ([humHex.uppercaseString isEqualToString:@"7FFF"]) {
                humidity = @"N/A";
                humDisplay = @"N/A%RH";
            } else {
                NSInteger humRaw = strtoul([humHex UTF8String], 0, 16);
                humidity = [NSString stringWithFormat:@"%.1f", humRaw * 0.1];
                humDisplay = [NSString stringWithFormat:@"%@%%RH", humidity];
            }
            [self.humidityList addObject:humidity];
            tempString = [NSString stringWithFormat:@"\n%@\t\t%@\t\t%@", timeStr, tempDisplay, humDisplay];
            [self.dataList addObject:@{
                @"temperature": temperature,
                @"humidity": humidity,
                @"date": timeStr,
            }];
        } else {
            tempString = [NSString stringWithFormat:@"\n%@\t\t%@", timeStr, tempDisplay];
            [self.dataList addObject:@{
                @"temperature": temperature,
                @"date": timeStr,
            }];
        }
        // 时间计算逻辑已从新到旧，正序追加即可保证最新数据在最上面
        [text appendString:tempString];
    }
    return text;
}

- (void)sharedExcel {
    if (![MFMailComposeViewController canSendMail]) {
        //如果是未绑定有效的邮箱，则跳转到系统自带的邮箱去处理
        [[UIApplication sharedApplication]openURL:[NSURL URLWithString:@"MESSAGE://"]
                                          options:@{}
                                completionHandler:nil];
        return;
    }
    NSString *documentPath = [NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) objectAtIndex:0];
    NSString *fileName = self.hasHumidity ? @"Temperature&HumidityDatas.xlsx" : @"Temperature.xlsx";
    NSString *path = [documentPath stringByAppendingPathComponent:fileName];
    if (![[NSFileManager defaultManager] fileExistsAtPath:path]) {
        [self.view showCentralToast:@"File not exist"];
        return;
    }
    NSData *data = [[NSFileManager defaultManager] contentsAtPath:path];
    if (!ValidData(data)) {
        [self.view showCentralToast:@"Load file error"];
        return;
    }
    NSDictionary *infoDictionary = [[NSBundle mainBundle] infoDictionary];
    NSString *version = [infoDictionary objectForKey:@"CFBundleShortVersionString"];
    NSString *bodyMsg = [NSString stringWithFormat:@"APP Version: %@ + + OS: %@",
                         version,
                         kSystemVersionString];
    MFMailComposeViewController *mailComposer = [[MFMailComposeViewController alloc] init];
    mailComposer.mailComposeDelegate = self;
    
    //收件人
    [mailComposer setToRecipients:@[@"Development@mokotechnology.com"]];
    //邮件主题
    [mailComposer setSubject:@"Feedback of mail"];
    [mailComposer addAttachmentData:data
                           mimeType:@"application/xlsx"
                           fileName:fileName];
    [mailComposer setMessageBody:bodyMsg isHTML:NO];
    [self presentViewController:mailComposer animated:YES completion:nil];
}


#pragma mark - UI

- (void)loadSubViews {
    self.defaultTitle = self.hasHumidity ? @"Export T&H Data" : @"Export Temperature Data";
    [self setNavTitleFont:MKFont(15.f)];
    [self.view setBackgroundColor:RGBCOLOR(242, 242, 242)];
    [self.view addSubview:self.backView];
    [self.backView mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(5.f);
        make.right.mas_equalTo(-5.f);
        make.top.equalTo(self.view).offset(kTopBarHeight + 10.f);
        make.bottom.equalTo(self.view).offset(-(kSafeAreaHeight + 10.f));
    }];
    [self.backView addSubview:self.topView];
    [self.topView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(10.f);
        make.right.mas_equalTo(-10.f);
        make.top.mas_equalTo(5.f);
        make.height.mas_equalTo(50.f);
    }];
    [self.backView addSubview:self.filterView];
    [self.filterView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(10.f);
        make.right.mas_equalTo(-10.f);
        make.top.mas_equalTo(self.topView.mas_bottom).mas_offset(20.f);
        make.height.mas_equalTo(115.f);
    }];

    [self.backView addSubview:self.textBackView];
    [self.textBackView addSubview:self.textView];
    [self.backView addSubview:self.curveContainerView];
}

#pragma mark - setter & getter
- (UIView *)backView {
    if (!_backView) {
        _backView = [[UIView alloc] init];
        _backView.backgroundColor = COLOR_WHITE_MACROS;

        _backView.layer.masksToBounds = YES;
        _backView.layer.cornerRadius = 8.f;
    }
    return _backView;
}

- (MKBXSExportDataHeaderView *)topView {
    if (!_topView) {
        _topView = [[MKBXSExportDataHeaderView alloc] init];
        _topView.delegate = self;
    }
    return _topView;
}

- (MKBXSFilterHistoryDataView *)filterView {
    if (!_filterView) {
        _filterView = [[MKBXSFilterHistoryDataView alloc] init];
        _filterView.delegate = self;
    }
    return _filterView;
}

- (UITextView *)textView {
    if (!_textView) {
        _textView = [[UITextView alloc] initWithFrame:CGRectMake(10.f, 3 * 5.f + MKFont(13.f).lineHeight, kViewWidth - 30.f - 2 * 10.f, textBackViewHeight - 55.f - MKFont(13.f).lineHeight)];
        _textView.font = MKFont(13.f);
        _textView.layoutManager.allowsNonContiguousLayout = NO;
        _textView.editable = NO;
        _textView.textColor = DEFAULT_TEXT_COLOR;
    }
    return _textView;
}

- (UIView *)textBackView {
    if (!_textBackView) {
        _textBackView = [[UIView alloc] initWithFrame:CGRectMake(10.f, htTextViewOffset_Y, kViewWidth - 30.f, textBackViewHeight)];
        _textBackView.layer.masksToBounds = YES;
        _textBackView.layer.borderWidth = 0.5f;
        _textBackView.layer.cornerRadius = 2.f;
        _textBackView.layer.borderColor = [UIColor colorWithRed:227.0 / 255 green:227.0 / 255 blue:227.0 / 255 alpha:1].CGColor;

        UILabel *timeLabel = [self loadTextLabel:@"Time"];
        UILabel *tempLabel = [self loadTextLabel:@"Temperature"];

        [_textBackView addSubview:timeLabel];
        [_textBackView addSubview:tempLabel];

        if (self.hasHumidity) {
            // 带温湿度: 3列
            UILabel *humidityLabel = [self loadTextLabel:@"Humidity"];
            [_textBackView addSubview:humidityLabel];
            timeLabel.frame = CGRectMake(textViewSpace, 5.f, timeTextViewWidth, MKFont(13.f).lineHeight);
            tempLabel.frame = CGRectMake(2 * textViewSpace + timeTextViewWidth, 5.f, htTextViewWidth, MKFont(13.f).lineHeight);
            humidityLabel.frame = CGRectMake(3 * textViewSpace + timeTextViewWidth + htTextViewWidth, 5.f, htTextViewWidth, MKFont(13.f).lineHeight);
        } else {
            // 只带温度: 2列
            timeLabel.frame = CGRectMake(textViewSpace, 5.f, timeTextViewWidth, MKFont(13.f).lineHeight);
            tempLabel.frame = CGRectMake(2 * textViewSpace + timeTextViewWidth, 5.f, htTextViewWidth, MKFont(13.f).lineHeight);
        }
    }
    return _textBackView;
}

- (UIView *)curveContainerView {
    if (!_curveContainerView) {
        _curveContainerView = [[UIView alloc] initWithFrame:CGRectMake(kViewWidth - 10.f, htTextViewOffset_Y, kViewWidth - 30.f, textBackViewHeight)];
        _curveContainerView.clipsToBounds = YES;

        if (self.hasHumidity) {
            // 温湿度曲线
            MKBXSExportHTDataCurveView *curveView = [[MKBXSExportHTDataCurveView alloc] initWithFrame:_curveContainerView.bounds];
            curveView.tag = 100;
            [_curveContainerView addSubview:curveView];
        } else {
            // 温度曲线
            MKBXSExportTempDataCurveView *curveView = [[MKBXSExportTempDataCurveView alloc] initWithFrame:_curveContainerView.bounds];
            curveView.tag = 101;
            [_curveContainerView addSubview:curveView];
        }
    }
    return _curveContainerView;
}

- (NSMutableArray *)temperatureList {
    if (!_temperatureList) {
        _temperatureList = [NSMutableArray array];
    }
    return _temperatureList;
}

- (NSMutableArray *)humidityList {
    if (!_humidityList) {
        _humidityList = [NSMutableArray array];
    }
    return _humidityList;
}

- (NSMutableArray *)dataList {
    if (!_dataList) {
        _dataList = [NSMutableArray array];
    }
    return _dataList;
}

- (NSMutableArray *)contentList {
    if (!_contentList) {
        _contentList = [NSMutableArray array];
    }
    return _contentList;
}

- (NSMutableArray *)intervalList {
    if (!_intervalList) {
        _intervalList = [NSMutableArray array];
    }
    return _intervalList;
}

- (NSMutableString *)textMsg {
    if (!_textMsg) {
        _textMsg = [NSMutableString string];
    }
    return _textMsg;
}

- (NSDateFormatter *)dateFormatter {
    if (!_dateFormatter) {
        _dateFormatter = [[NSDateFormatter alloc] init];
        _dateFormatter.dateFormat = @"dd/MM/yyyy HH:mm:ss";
    }
    return _dateFormatter;
}

- (MKBXSHistoryDataMaskView *)maskView {
    if (!_maskView) {
        _maskView = [[MKBXSHistoryDataMaskView alloc] init];
    }
    return _maskView;
}

- (UILabel *)loadTextLabel:(NSString *)text {
    UILabel *label = [[UILabel alloc] init];
    label.textColor = DEFAULT_TEXT_COLOR;
    label.font = MKFont(13.f);
    label.textAlignment = NSTextAlignmentCenter;
    label.text = text;
    return label;
}

@end
