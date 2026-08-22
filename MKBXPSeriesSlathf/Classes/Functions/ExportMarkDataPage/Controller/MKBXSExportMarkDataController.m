//
//  MKBXSExportMarkDataController.m
//  MKBXPSeriesSlathf_Example
//
//  Created by aa on 2026/8/21.
//  Copyright © 2026 lovexiaoxia. All rights reserved.
//

#import "MKBXSExportMarkDataController.h"

#import <MessageUI/MessageUI.h>

#import "Masonry.h"

#import "MKMacroDefines.h"
#import "UIView+MKAdd.h"

#import "MKHudManager.h"
#import "MKCustomUIAdopter.h"
#import "MKAlertView.h"

#import "MKBLEBaseSDKAdopter.h"

#import "MKBXSConnectManager.h"
#import "MKBXSCentralManager.h"
#import "MKBXSInterface+MKBXSConfig.h"

#import "MKBXSExportMarkDataHeaderView.h"

#define textBackViewHeight (kViewHeight - kTopBarHeight - 110.f)

static CGFloat timeViewWidth = 130.f;
static CGFloat tempTextViewWidth = 80.f;
static CGFloat tTextViewOffset_Y = 70.f;

#define textViewSpace (kViewWidth - 30.f - timeViewWidth - 2 * tempTextViewWidth) / 4

@interface MKBXSExportMarkDataController ()<
MFMailComposeViewControllerDelegate,
MKBXSExportMarkDataHeaderViewDelegate
>

@property (nonatomic, strong)UIView *backView;

@property (nonatomic, strong)MKBXSExportMarkDataHeaderView *topView;

@property (nonatomic, strong)UITextView *textView;

@property (nonatomic, strong)UIView *textBackView;

@property (nonatomic, strong)NSMutableArray *dataList;

@property (nonatomic, strong)NSDateFormatter *dateFormatter;

@property (nonatomic, strong)NSDate *runDate;

@property (nonatomic, assign)BOOL hasHumidity;

@end

@implementation MKBXSExportMarkDataController

- (void)dealloc {
    NSLog(@"MKBXSExportMarkDataController销毁");
}

- (void)viewDidLoad {
    [super viewDidLoad];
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

#pragma mark - MKBXSExportMarkDataHeaderViewDelegate
- (void)bxs_markSyncButtonPressed {
    // 读取 Mark 数据
    [[MKHudManager share] showHUDWithTitle:@"Reading..." inView:self.view isPenetration:NO];
    [MKBXSInterface bxs_readDeviceMarkDataWithSucBlock:^(id  _Nonnull returnData) {
        [[MKHudManager share] hide];
        [self parseTemperatureHumidityData:returnData[@"result"][@"content"]];
    } failedBlock:^(NSError * _Nonnull error) {
        [[MKHudManager share] hide];
        [self.view showCentralToast:error.userInfo[@"errorInfo"]];
    }];
}

- (void)bxs_markDeleteButtonPressed {
    @weakify(self);
    MKAlertViewAction *cancelAction = [[MKAlertViewAction alloc] initWithTitle:@"Cancel" handler:^{
    }];
    
    MKAlertViewAction *confirmAction = [[MKAlertViewAction alloc] initWithTitle:@"OK" handler:^{
        @strongify(self);
        [self clearMarkData];
    }];
    NSString *msg = @"Are you sure to erase all the saved mark datas?";
    MKAlertView *alertView = [[MKAlertView alloc] init];
    [alertView addAction:cancelAction];
    [alertView addAction:confirmAction];
    [alertView showAlertWithTitle:@"Warning!" message:msg notificationName:@"mk_bxs_needDismissAlert"];
}

- (void)bxs_markExportButtonPressed {
    // TODO: 导出 Mark 数据
    [self.view showCentralToast:@"Export Mark Data"];
}

#pragma mark - interface
- (void)readDeviceRunTimes {
    [[MKHudManager share] showHUDWithTitle:@"Reading..." inView:self.view isPenetration:NO];
    [MKBXSInterface bxs_readDeviceRuntimeWithSucBlock:^(id  _Nonnull returnData) {
        [[MKHudManager share] hide];
        NSInteger count = [returnData[@"result"][@"time"] integerValue];
        NSTimeInterval current = [[NSDate date] timeIntervalSince1970];
        self.runDate = [NSDate dateWithTimeIntervalSince1970:(current - count)];
        [self loadSubViews];
    } failedBlock:^(NSError * _Nonnull error) {
        [[MKHudManager share] hide];
        [self.view showCentralToast:error.userInfo[@"errorInfo"]];
    }];
}

- (void)clearMarkData {
    [[MKHudManager share] showHUDWithTitle:@"Clearing..." inView:self.view isPenetration:NO];
    [MKBXSInterface bxs_clearMarkDataWithSucBlock:^{
        [[MKHudManager share] hide];
        [self.dataList removeAllObjects];
        self.textView.text = @"";
        [self.view showCentralToast:@"Empty successfully!"];
    } failedBlock:^(NSError * _Nonnull error) {
        [[MKHudManager share] hide];
        [self.view showCentralToast:error.userInfo[@"errorInfo"]];
    }];
}

#pragma mark - private method
- (void)parseTemperatureHumidityData:(NSString *)content {
    [self.dataList removeAllObjects];
    NSMutableString *text = [NSMutableString string];
    NSInteger total = content.length / 16;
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

        NSString *tempHex = [subContent substringWithRange:NSMakeRange(8, 4)];
        NSString *temperature;
        if ([tempHex.uppercaseString isEqualToString:@"7FFF"]) {
            temperature = @"N/A";
        } else {
            NSInteger tempTemp = [[MKBLEBaseSDKAdopter signedHexTurnString:tempHex] integerValue];
            temperature = [NSString stringWithFormat:@"%.1f℃", (tempTemp * 0.1)];
        }

        if (self.hasHumidity) {
            NSString *humiHex = [subContent substringWithRange:NSMakeRange(12, 4)];
            NSString *humidity;
            if ([humiHex.uppercaseString isEqualToString:@"7FFF"]) {
                humidity = @"N/A";
            } else {
                NSInteger tempHui = strtoul([humiHex UTF8String], 0, 16);
                humidity = [NSString stringWithFormat:@"%.1f%%RH", (tempHui * 0.1)];
            }
            [text appendFormat:@"\n%@\t\t%@\t\t%@", timestamp, temperature, humidity];
            [self.dataList addObject:@{
                @"temperature": temperature,
                @"humidity": humidity,
                @"date": timestamp,
            }];
        } else {
            [text appendFormat:@"\n%@\t\t%@", timestamp, temperature];
            [self.dataList addObject:@{
                @"temperature": temperature,
                @"date": timestamp,
            }];
        }
    }

    if (self.dataList.count == 0) {
        self.textView.text = @"";
    } else {
        self.textView.text = text;
        [self.textView scrollRangeToVisible:NSMakeRange(self.textView.text.length, 1)];
    }
}

#pragma mark - UI
- (void)loadSubViews {
    self.defaultTitle = @"Export Mark Data";
    [self setNavTitleFont:MKFont(15.f)];
    [self.view setBackgroundColor:RGBCOLOR(242, 242, 242)];
    
    // 判断是否带湿度
    // thStatus: 0=无传感器, 1=SHT30/SHT31(温湿度), 2=SHT40(温湿度), 3=STS40(温度), 4=SHT43(温湿度)
    // 只有 thStatus == 3 时才是纯温度，其他带湿度的情况都显示温湿度
    MKBXSConnectManager *manager = [MKBXSConnectManager shared];
    self.hasHumidity = (manager.thSensorType == MKBXSTHSensorType_TH);
    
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
    
    [self.backView addSubview:self.textBackView];
    [self.textBackView addSubview:self.textView];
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

- (MKBXSExportMarkDataHeaderView *)topView {
    if (!_topView) {
        _topView = [[MKBXSExportMarkDataHeaderView alloc] init];
        _topView.delegate = self;
    }
    return _topView;
}

- (UITextView *)textView {
    if (!_textView) {
        CGFloat textViewHeight = textBackViewHeight - 55.f - MKFont(13.f).lineHeight;
        _textView = [[UITextView alloc] initWithFrame:CGRectMake(10.f, 3 * 5.f + MKFont(13.f).lineHeight, kViewWidth - 30.f - 2 * 10.f, textViewHeight)];
        _textView.backgroundColor = COLOR_WHITE_MACROS;
        _textView.font = MKFont(13.f);
        _textView.layoutManager.allowsNonContiguousLayout = NO;
        _textView.editable = NO;
        _textView.textColor = DEFAULT_TEXT_COLOR;
        _textView.text = @"";
    }
    return _textView;
}

- (UIView *)textBackView {
    if (!_textBackView) {
        _textBackView = [[UIView alloc] initWithFrame:CGRectMake(10.f, tTextViewOffset_Y, kViewWidth - 30.f, textBackViewHeight)];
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
            timeLabel.frame = CGRectMake(textViewSpace, 5.f, timeViewWidth, MKFont(13.f).lineHeight);
            tempLabel.frame = CGRectMake(2 * textViewSpace + timeViewWidth, 5.f, tempTextViewWidth, MKFont(13.f).lineHeight);
            humidityLabel.frame = CGRectMake(3 * textViewSpace + timeViewWidth + tempTextViewWidth, 5.f, tempTextViewWidth, MKFont(13.f).lineHeight);
        } else {
            // 只带温度: 2列
            timeLabel.frame = CGRectMake(textViewSpace, 5.f, timeViewWidth, MKFont(13.f).lineHeight);
            tempLabel.frame = CGRectMake(2 * textViewSpace + timeViewWidth, 5.f, tempTextViewWidth, MKFont(13.f).lineHeight);
        }
    }
    return _textBackView;
}

- (NSMutableArray *)dataList {
    if (!_dataList) {
        _dataList = [NSMutableArray array];
    }
    return _dataList;
}

- (NSDateFormatter *)dateFormatter {
    if (!_dateFormatter) {
        _dateFormatter = [[NSDateFormatter alloc] init];
        _dateFormatter.dateFormat = @"dd/MM/yyyy HH:mm:ss";
    }
    return _dateFormatter;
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
