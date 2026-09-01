//
//  MKBXSSensorAdvancedController.m
//  MKBXPSeriesSlathf_Example
//
//  Created by aa on 2026/8/21.
//  Copyright © 2026 lovexiaoxia. All rights reserved.
//

#import "MKBXSSensorAdvancedController.h"

#import "Masonry.h"

#import "MLInputDodger.h"

#import "MKMacroDefines.h"
#import "MKBaseTableView.h"
#import "UIView+MKAdd.h"
#import "UITableView+MKAdd.h"

#import "MKHudManager.h"
#import "MKTextSwitchCell.h"
#import "MKSettingTextCell.h"
#import "MKTextFieldCell.h"
#import "MKTableSectionLineHeader.h"

#import "MKBXSConnectManager.h"

#import "MKBXSCentralManager.h"
#import "MKBXSInterface+MKBXSConfig.h"

#import "MKBXSSensorModel.h"
#import "MKBXSTempAlertThresholdCell.h"

#import "MKBXSSensorHeaderView.h"
#import "MKBXSSyncTimeCell.h"

#import "MKBXSNewExportDataController.h"
#import "MKBXSExportMarkDataController.h"

@interface MKBXSSensorAdvancedController ()<
UITableViewDelegate,
UITableViewDataSource,
mk_textSwitchCellDelegate,
MKTextFieldCellDelegate,
MKBXSSensorHeaderViewDelegate,
MKBXSSyncTimeCellDelegate,
MKBXSTempAlertThresholdCellDelegate
>

@property (nonatomic, strong)MKBXSSensorHeaderViewModel *headerViewModel;

@property (nonatomic, strong)MKBXSSensorHeaderView *headerView;

@property (nonatomic, strong)MKBaseTableView *tableView;

@property (nonatomic, strong)NSMutableArray *section0List;

@property (nonatomic, strong)NSMutableArray *section1List;

@property (nonatomic, strong)NSMutableArray *section2List;

@property (nonatomic, strong)NSMutableArray *section3List;

@property (nonatomic, strong)NSMutableArray *section4List;

@property (nonatomic, strong)NSMutableArray *section5List;

@property (nonatomic, strong)NSMutableArray *headerList;

@property (nonatomic, strong)MKBXSSensorModel *dataModel;

@property (nonatomic, assign)BOOL hasHumidity;

@end

@implementation MKBXSSensorAdvancedController

- (void)dealloc {
    NSLog(@"MKBXSSensorAdvancedController销毁");
    [[MKBXSCentralManager shared] notifyTHSensorData:NO];
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    self.view.shiftHeightAsDodgeViewForMLInputDodger = 50.0f;
    [self.view registerAsDodgeViewForMLInputDodgerWithOriginalY:self.view.frame.origin.y];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    
    // 判断是否带湿度
    // thStatus: 0=无传感器, 1=SHT30/SHT31(温湿度), 2=SHT40(温湿度), 3=STS40(温度), 4=SHT43(温湿度)
    // 只有 thStatus == 3 时才是纯温度，其他带湿度的情况都显示温湿度
    MKBXSConnectManager *manager = [MKBXSConnectManager shared];
    self.hasHumidity = (manager.thSensorType == MKBXSTHSensorType_TH);
    
    [self loadSubViews];
    [self readDataFromDevice];
}

#pragma mark - super method
- (void)rightButtonMethod {
    [[MKHudManager share] showHUDWithTitle:@"Config..." inView:self.view isPenetration:NO];
    @weakify(self);
    [self.dataModel configWithSucBlock:^{
        @strongify(self);
        [[MKHudManager share] hide];
        [self.view showCentralToast:@"Success"];
    } failedBlock:^(NSError * _Nonnull error) {
        @strongify(self);
        [[MKHudManager share] hide];
        [self.view showCentralToast:error.userInfo[@"errorInfo"]];
    }];
}

#pragma mark - UITableViewDelegate
- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.section == 2) {
        // MKBXSTempAlertThresholdCell 高度
        return 140.f;
    }
    if (indexPath.section == 3) {
        return 80.f;
    }
    return 44.f;
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return 10.f;
}

- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    MKTableSectionLineHeader *headerView = [MKTableSectionLineHeader initHeaderViewWithTableView:tableView];
    headerView.headerModel = self.headerList[section];
    return headerView;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.section == 4 && indexPath.row == 0) {
        //Export data
        MKBXSNewExportDataController *vc = [[MKBXSNewExportDataController alloc] init];
        [self.navigationController pushViewController:vc animated:YES];
        return;
    }
    if (indexPath.section == 5 && indexPath.row == 0) {
        //Export Mark data
        MKBXSExportMarkDataController *vc = [[MKBXSExportMarkDataController alloc] init];
        [self.navigationController pushViewController:vc animated:YES];
        return;
    }
}

#pragma mark - UITableViewDataSource
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return self.headerList.count;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if (section == 0) {
        return self.section0List.count;
    }
    if (section == 1) {
        return (self.dataModel.dataStore ? self.section1List.count : 0);
    }
    if (section == 2) {
        // 如果支持高级功能，显示温度告警阈值Cell
        if (self.dataModel.supportAdvancedFeatures) {
            return self.section2List.count;
        }
        return 0;
    }
    if (section == 3) {
        return self.section3List.count;
    }
    if (section == 4) {
        return self.section4List.count;
    }
    if (section == 5) {
        return ([MKBXSConnectManager shared].deviceType == MKBXSDeviceType_Nordic ? self.section5List.count : 0);
    }
    
    return 0;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.section == 0) {
        MKTextSwitchCell *cell = [MKTextSwitchCell initCellWithTableView:tableView];
        cell.dataModel = self.section0List[indexPath.row];
        cell.delegate = self;
        return cell;
    }
    if (indexPath.section == 1) {
        MKTextFieldCell *cell = [MKTextFieldCell initCellWithTableView:tableView];
        cell.dataModel = self.section1List[indexPath.row];
        cell.delegate = self;
        return cell;
    }
    if (indexPath.section == 2) {
        MKBXSTempAlertThresholdCell *cell = [MKBXSTempAlertThresholdCell initCellWithTableView:tableView];
        cell.dataModel = self.section2List[indexPath.row];
        cell.delegate = self;
        return cell;
    }
    if (indexPath.section == 3) {
        MKBXSSyncTimeCell *cell = [MKBXSSyncTimeCell initCellWithTableView:tableView];
        cell.dataModel = self.section3List[indexPath.row];
        cell.delegate = self;
        return cell;
    }
    if (indexPath.section == 4) {
        MKSettingTextCell *cell = [MKSettingTextCell initCellWithTableView:tableView];
        cell.dataModel = self.section4List[indexPath.row];
        return cell;
    }
    if (indexPath.section == 5) {
        MKSettingTextCell *cell = [MKSettingTextCell initCellWithTableView:tableView];
        cell.dataModel = self.section5List[indexPath.row];
        return cell;
    }
    
    return [UITableViewCell new];
}

#pragma mark - mk_textSwitchCellDelegate
- (void)mk_textSwitchCellStatusChanged:(BOOL)isOn index:(NSInteger)index {
    if (index == 0) {
        //Data Store
        self.dataModel.dataStore = isOn;
        MKTextSwitchCellModel *cellModel = self.section0List[0];
        cellModel.isOn = isOn;
        [self.tableView mk_reloadSection:1 withRowAnimation:UITableViewRowAnimationNone];
        return;
    }
}

#pragma mark - MKTextFieldCellDelegate
- (void)mk_deviceTextCellValueChanged:(NSInteger)index textValue:(NSString *)value {
    if (index == 0) {
        //Storage interval
        self.dataModel.interval = value;
        MKTextFieldCellModel *cellModel = self.section1List[0];
        cellModel.textFieldValue = value;
        return;
    }
    if (index == 1) {
        //Storage start delay
        self.dataModel.storageStartDelay = value;
        MKTextFieldCellModel *cellModel = self.section1List[1];
        cellModel.textFieldValue = value;
        return;
    }
}

#pragma mark - MKBXSSensorHeaderViewDelegate
- (void)bxs_sensorHeaderView_samplingIntervalChanged:(NSString *)interval {
    self.dataModel.samplingInterval = interval;
    self.headerViewModel.interval = interval;
}

#pragma mark - MKBXSSyncTimeCellDelegate
- (void)bxs_syncTimeCell_syncTimePressed {
    [self syncTime];
}

#pragma mark - MKBXSTempAlertThresholdCellDelegate
- (void)bxs_tempAlertThresholdCell_thresholdStatusChanged:(BOOL)isOn {
    self.dataModel.temperatureTriggerOn = isOn;
    MKBXSTempAlertThresholdCellModel *cellModel = self.section2List[0];
    cellModel.isOn = isOn;
}

- (void)bxs_tempAlertThresholdCell_temperatureChanged:(NSString *)maxTemperature
                                       minTemperature:(NSString *)minTemperature {
    self.dataModel.maxTemperature = maxTemperature;
    self.dataModel.minTemperature = minTemperature;
    MKBXSTempAlertThresholdCellModel *cellModel = self.section2List[0];
    cellModel.maxTemperature = maxTemperature;
    cellModel.minTemperature = minTemperature;
}

- (void)bxs_tempAlertThresholdCell_tempAlertStatusClear {
    [self clearTemperatureTriggerCount];
}

#pragma mark - Notes
- (void)receiveHTData:(NSNotification *)note {
    NSDictionary *dic = note.userInfo;
    if (!ValidDict(dic)) {
        return;
    }
    self.headerViewModel.temperature = dic[@"temperature"];
    if (self.hasHumidity) {
        self.headerViewModel.humidity = dic[@"humidity"];
    }
    [self.headerView setDataModel:self.headerViewModel];
}

#pragma mark - Interface
- (void)syncTime {
    [[MKHudManager share] showHUDWithTitle:@"Config..." inView:self.view isPenetration:NO];
    @weakify(self);
    NSDate *date = [NSDate date];
    NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
    [dateFormatter setDateFormat:@"dd/MM/yyyy HH:mm:ss"];
    NSString *timestamp = [dateFormatter stringFromDate:date];
    [MKBXSInterface bxs_configDeviceTime:[date timeIntervalSince1970] sucBlock:^{
        [[MKHudManager share] hide];
        MKBXSSyncTimeCellModel *cellModel = self.section3List[0];
        cellModel.date = timestamp;
        self.dataModel.deviceTime = timestamp;
        
        [self.tableView reloadData];
    } failedBlock:^(NSError * _Nonnull error) {
        [[MKHudManager share] hide];
        [self.view showCentralToast:error.userInfo[@"errorInfo"]];
    }];
}

- (void)clearTemperatureTriggerCount {
    [[MKHudManager share] showHUDWithTitle:@"Clearing..." inView:self.view isPenetration:NO];
    @weakify(self);
    [self.dataModel clearTemperatureTriggerCountWithSucBlock:^{
        @strongify(self);
        [[MKHudManager share] hide];
        self.dataModel.temperatureTriggerCount = @"0";
        MKBXSTempAlertThresholdCellModel *cellModel = self.section2List[0];
        cellModel.count = @"0";
        [self.tableView reloadData];
        [self.view showCentralToast:@"Clear Success"];
    } failedBlock:^(NSError * _Nonnull error) {
        @strongify(self);
        [[MKHudManager share] hide];
        [self.view showCentralToast:error.userInfo[@"errorInfo"]];
    }];
}

#pragma mark - 读取数据
- (void)readDataFromDevice {
    [[MKHudManager share] showHUDWithTitle:@"Reading..." inView:self.view isPenetration:NO];
    @weakify(self);
    [self.dataModel readWithSucBlock:^{
        @strongify(self);
        [[MKHudManager share] hide];
        self.headerViewModel.interval = self.dataModel.samplingInterval;
        [self loadSectionDatas];
        [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector(receiveHTData:)
                                                     name:mk_bxs_receiveHTDataNotification
                                                   object:nil];
        [[MKBXSCentralManager shared] notifyTHSensorData:YES];
    } failedBlock:^(NSError * _Nonnull error) {
        @strongify(self);
        [[MKHudManager share] hide];
        [self.view showCentralToast:error.userInfo[@"errorInfo"]];
    }];
}

#pragma mark - 列表加载
- (void)loadSectionDatas {
    [self loadSection0Datas];
    [self loadSection1Datas];
    [self loadSection2Datas];
    [self loadSection3Datas];
    [self loadSection4Datas];
    [self loadSection5Datas];
    
    // section数量: 6个 (0: 存储开关, 1: 存储参数, 2: 温度告警阈值, 3: 同步时间, 4: Export, 5: ExportMark)
    for (NSInteger i = 0; i < 6; i ++) {
        MKTableSectionLineHeaderModel *headerModel = [[MKTableSectionLineHeaderModel alloc] init];
        [self.headerList addObject:headerModel];
    }
    
    [self.tableView reloadData];
}

- (void)loadSection0Datas {
    MKTextSwitchCellModel *cellModel = [[MKTextSwitchCellModel alloc] init];
    cellModel.msg = self.hasHumidity ? @"T&H Data Store" : @"Temperature Data Store";
    cellModel.index = 0;
    cellModel.isOn = self.dataModel.dataStore;
    [self.section0List addObject:cellModel];
}

- (void)loadSection1Datas {
    MKTextFieldCellModel *cellModel1 = [[MKTextFieldCellModel alloc] init];
    cellModel1.msg = @"Storage interval";
    cellModel1.index = 0;
    cellModel1.textFieldType = mk_realNumberOnly;
    cellModel1.textPlaceholder = self.hasHumidity ? @"0~65535" : @"1~65535";
    cellModel1.maxLength = 5;
    cellModel1.textFieldValue = self.dataModel.interval;
    cellModel1.unit = @"min";
    [self.section1List addObject:cellModel1];
    
    MKTextFieldCellModel *cellModel2 = [[MKTextFieldCellModel alloc] init];
    cellModel2.msg = @"Storage start delay";
    cellModel2.index = 1;
    cellModel2.textFieldType = mk_realNumberOnly;
    cellModel2.textPlaceholder = @"0~1440";
    cellModel2.maxLength = 4;
    cellModel2.textFieldValue = self.dataModel.storageStartDelay;
    cellModel2.unit = @"min";
    [self.section1List addObject:cellModel2];
}

- (void)loadSection2Datas {
    MKBXSTempAlertThresholdCellModel *cellModel = [[MKBXSTempAlertThresholdCellModel alloc] init];
    cellModel.isOn = self.dataModel.temperatureTriggerOn;
    cellModel.maxTemperature = self.dataModel.maxTemperature ?: @"0.0";
    cellModel.minTemperature = self.dataModel.minTemperature ?: @"0.0";
    cellModel.count = self.dataModel.temperatureTriggerCount ?: @"0";
    [self.section2List addObject:cellModel];
}

- (void)loadSection3Datas {
    MKBXSSyncTimeCellModel *cellModel = [[MKBXSSyncTimeCellModel alloc] init];
    cellModel.date = self.dataModel.deviceTime;
    [self.section3List addObject:cellModel];
}

- (void)loadSection4Datas {
    MKSettingTextCellModel *cellModel = [[MKSettingTextCellModel alloc] init];
    cellModel.leftMsg = self.hasHumidity ? @"Export T&H data" : @"Export Temperature data";
    [self.section4List addObject:cellModel];
}

- (void)loadSection5Datas {
    MKSettingTextCellModel *cellModel = [[MKSettingTextCellModel alloc] init];
    cellModel.leftMsg = @"ExportMark data";
    [self.section5List addObject:cellModel];
}

#pragma mark - UI
- (void)loadSubViews {
    [self setNavTitleFont:MKFont(15.f)];
    self.defaultTitle = self.hasHumidity ? @"Temperature & Humidity" : @"Temperature";
    [self.rightButton setImage:LOADICON(@"MKBXPSeriesSlathf", @"MKBXSSensorAdvancedController", @"bxs_slotSaveIcon.png") forState:UIControlStateNormal];
    self.view.backgroundColor = RGBCOLOR(242, 242, 242);
    [self.view addSubview:self.tableView];
    [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(5.f);
        make.right.mas_equalTo(-5.f);
        make.top.equalTo(self.view).offset(kTopBarHeight);
        make.bottom.equalTo(self.view).offset(-kSafeAreaHeight);
    }];
}

#pragma mark - getter
- (MKBaseTableView *)tableView {
    if (!_tableView) {
        _tableView = [[MKBaseTableView alloc] initWithFrame:CGRectZero style:UITableViewStylePlain];
        _tableView.backgroundColor = RGBCOLOR(242, 242, 242);
        _tableView.delegate = self;
        _tableView.dataSource = self;
        
        _tableView.tableHeaderView = self.headerView;
    }
    return _tableView;
}

- (MKBXSSensorHeaderViewModel *)headerViewModel {
    if (!_headerViewModel) {
        _headerViewModel = [[MKBXSSensorHeaderViewModel alloc] init];
        _headerViewModel.humidity = @"--";
    }
    return _headerViewModel;
}

- (MKBXSSensorHeaderView *)headerView {
    if (!_headerView) {
        CGFloat height = self.hasHumidity ? 200.f : 170.f;
        _headerView = [[MKBXSSensorHeaderView alloc] initWithFrame:CGRectMake(0, 0, kViewWidth, height)];
        _headerView.delegate = self;
        _headerView.hasHumidity = self.hasHumidity;
    }
    return _headerView;
}

- (NSMutableArray *)section0List {
    if (!_section0List) {
        _section0List = [NSMutableArray array];
    }
    return _section0List;
}

- (NSMutableArray *)section1List {
    if (!_section1List) {
        _section1List = [NSMutableArray array];
    }
    return _section1List;
}

- (NSMutableArray *)section2List {
    if (!_section2List) {
        _section2List = [NSMutableArray array];
    }
    return _section2List;
}

- (NSMutableArray *)section3List {
    if (!_section3List) {
        _section3List = [NSMutableArray array];
    }
    return _section3List;
}

- (NSMutableArray *)section4List {
    if (!_section4List) {
        _section4List = [NSMutableArray array];
    }
    return _section4List;
}

- (NSMutableArray *)section5List {
    if (!_section5List) {
        _section5List = [NSMutableArray array];
    }
    return _section5List;
}

- (NSMutableArray *)headerList {
    if (!_headerList) {
        _headerList = [NSMutableArray array];
    }
    return _headerList;
}

- (MKBXSSensorModel *)dataModel {
    if (!_dataModel) {
        _dataModel = [[MKBXSSensorModel alloc] init];
    }
    return _dataModel;
}

@end
