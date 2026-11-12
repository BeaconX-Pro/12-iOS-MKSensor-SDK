//
//  MKBXSExportDataController.m
//  MKBXPSeriesSlathf_Example
//
//  Created by aa on 2026/8/21.
//  Copyright © 2026 lovexiaoxia. All rights reserved.
//

#import "MKBXSExportDataController.h"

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

@interface MKBXSExportDataController ()<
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

@property (nonatomic, strong)NSMutableString *textMsg;

@property (nonatomic, strong)MKBXSHistoryDataMaskView *maskView;

@property (nonatomic, assign)NSInteger totalCount;

/// 设备接口返回的真实总记录数（固定值，用于 Sum records 显示）
@property (nonatomic, assign)NSInteger recordTotalCount;

@property (nonatomic, assign)NSInteger parseIndex;

@property (nonatomic, assign)BOOL hasHumidity;

@end

@implementation MKBXSExportDataController

- (void)dealloc {
    NSLog(@"MKBXSExportDataController销毁");
    [[NSNotificationCenter defaultCenter] removeObserver:self
                                                    name:mk_bxs_receiveRecordHTDataNotification
                                                  object:nil];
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
    [self.contentList addObject:content];
    if (total == (index + 1)) {
        [[MKBXSCentralManager shared] notifyRecordTHData:NO];
        return;
    }
}

#pragma mark - interface
- (void)deleteRecordDatas {
    [self.dataList removeAllObjects];
    [self.temperatureList removeAllObjects];
    [self.humidityList removeAllObjects];
    [self.contentList removeAllObjects];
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
        [[MKHudManager share] hide];
        NSInteger count = [returnData[@"result"][@"time"] integerValue];
        NSTimeInterval current = [[NSDate date] timeIntervalSince1970];
        self.runDate = [NSDate dateWithTimeIntervalSince1970:(current - count)];
        
        [self loadSubViews];
        [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector(receiveRecordHTData:)
                                                     name:mk_bxs_receiveRecordHTDataNotification
                                                   object:nil];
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
        [[MKBXSCentralManager shared] notifyRecordTHData:YES];
        [self startParseTimer];
    } failedBlock:^(NSError * _Nonnull error) {
        [[MKHudManager share] hide];
        [self.view showCentralToast:error.userInfo[@"errorInfo"]];
    }];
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
                // 原始 prepend 语义：最新数据在 textMsg 末尾，滚到底显示
                [self.textView scrollRangeToVisible:NSMakeRange(self.textView.text.length, 1)];
                [self performSelector:@selector(dismissMaskView) withObject:nil afterDelay:2.f];
            });
        }
        dispatch_async(dispatch_get_main_queue(), ^{
            // 批量处理：每次最多 kBatchProcessLimit 包
            // 保持原始 prepend 语义：batchString 内部也每包 insertString:atIndex:0，再整体 prepend 到 textMsg
            // 原始每包 immutable stringByAppendingString 是 O(n²) 内存复制，改成 NSMutableString insert 后内存分配减少
            NSMutableString *batchString = [NSMutableString string];
            NSInteger limit = kBatchProcessLimit;
            while (limit-- > 0 && !self.receiveComplete) {
                if (self.parseIndex >= self.contentList.count) {
                    break;
                }
                id content = self.contentList[self.parseIndex];
                if (!content || content == [NSNull null]) {
                    break;
                }
                NSString *text = [self parseTemperatureHumidityData:[content substringFromIndex:16]];
                // 保持 prepend 语义：新 text 插到 batchString 头部
                [batchString insertString:text atIndex:0];

                self.parseIndex ++;
                if (self.parseIndex == self.totalCount) {
                    self.receiveComplete = YES;
                    break;
                }
            }
            if (batchString.length > 0) {
                // 保持 prepend 语义：batchString 整体插到 textMsg 头部
                [self.textMsg insertString:batchString atIndex:0];
                [self.maskView updateCurrentNumber:[NSString stringWithFormat:@"%ld",(long)self.dataList.count]];
                [self.filterView updateSumRecords:self.recordTotalCount filterRecords:self.dataList.count];
            }
        });
        
    });
    dispatch_resume(self.parseTimer);
}

- (void)dismissMaskView {
    [self.maskView dismiss];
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

- (NSString *)parseTemperatureHumidityData:(NSString *)content {
    NSInteger total = content.length / 16;
    NSMutableString *text = [NSMutableString string];
    for (NSInteger i = 0; i < total; i ++) {
        NSString *subContent = [content substringWithRange:NSMakeRange(i * 16, 16)];
        NSInteger time = strtoul([[subContent substringWithRange:NSMakeRange(0, 8)] UTF8String],0,16);
        NSString *timestamp = @"";
        if (time < 1577808000) {
            //需要反推
            timestamp = [self.dateFormatter stringFromDate:[self.runDate dateByAddingTimeInterval:time]];
        }else {
            timestamp = [self.dateFormatter stringFromDate:[NSDate dateWithTimeIntervalSince1970:time]];
        }
        
        NSInteger tempTemp = [[MKBLEBaseSDKAdopter signedHexTurnString:[subContent substringWithRange:NSMakeRange(8, 4)]] integerValue];
        NSString *temperature = [NSString stringWithFormat:@"%.1f",(tempTemp * 0.1)];
        NSString *tempTemperature = [NSString stringWithFormat:@"%@%@",temperature,@"℃"];
        [self.temperatureList addObject:temperature];
        
        NSString *tempString = @"";
        if (self.hasHumidity) {
            // 带温湿度: 3列
            NSInteger tempHui = strtoul([[subContent substringWithRange:NSMakeRange(12, 4)] UTF8String],0,16);
            NSString *humidity = [NSString stringWithFormat:@"%.1f",(tempHui * 0.1)];
            NSString *tempHumidity = [NSString stringWithFormat:@"%@%@",humidity,@"%RH"];
            [self.humidityList addObject:humidity];
            tempString = [NSString stringWithFormat:@"\n%@\t\t%@\t\t%@",timestamp,tempTemperature,tempHumidity];
            NSDictionary *htData = @{
                @"temperature":temperature,
                @"humidity":humidity,
                @"date":timestamp,
            };
            [self.dataList addObject:htData];
        } else {
            // 只带温度: 2列
            tempString = [NSString stringWithFormat:@"\n%@\t\t%@",timestamp,tempTemperature];
            NSDictionary *htData = @{
                @"temperature":temperature,
                @"date":timestamp,
            };
            [self.dataList addObject:htData];
        }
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
