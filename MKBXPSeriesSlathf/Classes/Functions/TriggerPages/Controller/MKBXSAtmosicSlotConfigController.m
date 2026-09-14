//
//  MKBXSAtmosicSlotConfigController.m
//  MKBXPSeriesSlathf_Example
//
//  Created by aa on 2026/8/23.
//  Copyright © 2026 lovexiaoxia. All rights reserved.
//

#import "MKBXSAtmosicSlotConfigController.h"

#import "Masonry.h"

#import "MLInputDodger.h"

#import "MKBaseTableView.h"
#import "MKMacroDefines.h"
#import "UIView+MKAdd.h"
#import "UITableView+MKAdd.h"
#import "MKAlertView.h"

#import "MKHudManager.h"
#import "MKTableSectionLineHeader.h"

#import "MKBXSConnectManager.h"

#import "MKBXSSlotSensorInfoCell.h"

#import "MKBXSAtmosicSlotConfigModel.h"

#import "MKBXSSlotParamCell.h"

@interface MKBXSAtmosicSlotConfigController ()<UITableViewDelegate,
UITableViewDataSource,
MKBXSSlotSensorInfoCellDelegate,
MKBXSSlotParamCellDelegate>

@property (nonatomic, strong)MKBaseTableView *tableView;

@property (nonatomic, strong)NSMutableArray *section0List;

@property (nonatomic, strong)NSMutableArray *section1List;

@property (nonatomic, strong)NSMutableArray *headerList;

@property (nonatomic, strong)MKBXSAtmosicSlotConfigModel *dataModel;

@end

@implementation MKBXSAtmosicSlotConfigController

- (void)dealloc {
    NSLog(@"MKBXSAtmosicSlotConfigController销毁");
}

- (void)viewDidAppear:(BOOL)animated{
    [super viewDidAppear:animated];
    self.view.shiftHeightAsDodgeViewForMLInputDodger = 50.0f;
    [self.view registerAsDodgeViewForMLInputDodgerWithOriginalY:self.view.frame.origin.y];
    self.navigationController.interactivePopGestureRecognizer.enabled = NO;
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    self.navigationController.interactivePopGestureRecognizer.enabled = YES;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    [self loadSubViews];
    [self readDataFromDevice];
}

#pragma mark - super method
- (void)rightButtonMethod {
    [self saveDataToDevice];
}

#pragma mark - UITableViewDelegate
- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.section == 0 && indexPath.row == 0) {
        return 120.f;
    }
    if (indexPath.section == 1 && indexPath.row == 0) {
        return (self.dataModel.powerModeIsOn ? 300.f : 220.f);
    }
    return 0.f;
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return 10.f;
}

- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    MKTableSectionLineHeader *headerView = [MKTableSectionLineHeader initHeaderViewWithTableView:tableView];
    headerView.headerModel = self.headerList[section];
    return headerView;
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
        return self.section1List.count;
    }
    return 0;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.section == 0) {
        return [self loadSection0Cell:indexPath.row];
    }
    return [self loadSection1Cell:indexPath.row];
}

#pragma mark - MKBXSSlotSensorInfoCellDelegate
- (void)bxs_advContent_tagInfo_deviceNameChanged:(NSString *)text {
    self.dataModel.deviceName = text;
}

- (void)bxs_advContent_tagInfo_tagIDChanged:(NSString *)text {
    self.dataModel.tagID = text;
}

#pragma mark - MKBXSSlotParamCellDelegate
- (void)bxs_slotParam_advIntervalChanged:(NSString *)interval {
    self.dataModel.advInterval = interval;
}

- (void)bxs_slotParam_advDurationChanged:(NSString *)duration {
    self.dataModel.advDuration = duration;
}

- (void)bxs_slotParam_standbyDurationChanged:(NSString *)duration {
    self.dataModel.standbyDuration = duration;
}

- (void)bxs_slotParam_rssiChanged:(NSInteger)rssi {
    self.dataModel.rssi = rssi;
}

- (void)bxs_slotParam_txPowerChanged:(mk_bxs_txPower)txPower {
    self.dataModel.txPower = txPower;
}

- (void)bxs_slotParam_lowerPowerDetailPressed {
    @weakify(self);
    MKAlertViewAction *confirmAction = [[MKAlertViewAction alloc] initWithTitle:@"OK" handler:^{
        @strongify(self);
    }];
    NSString *msg = @"If this function is enabled, the device will periodically sleeps for a period of time during broadcast.";
    MKAlertView *alertView = [[MKAlertView alloc] init];
    [alertView addAction:confirmAction];
    [alertView showAlertWithTitle:@"Low-power mode" message:msg notificationName:@"mk_bxs_needDismissAlert"];
}

- (void)bxs_slotParam_lowerPowerModeChanged:(BOOL)isOn {
    self.dataModel.powerModeIsOn = isOn;
    [self loadSectionDatas];
}

#pragma mark - interface
- (void)readDataFromDevice {
    [[MKHudManager share] showHUDWithTitle:@"Reading..." inView:self.view isPenetration:NO];
    @weakify(self);
    [self.dataModel readWithSucBlock:^{
        @strongify(self);
        [[MKHudManager share] hide];
        [self loadSectionDatas];
    } failedBlock:^(NSError * _Nonnull error) {
        @strongify(self);
        [[MKHudManager share] hide];
        [self.view showCentralToast:error.userInfo[@"errorInfo"]];
    }];
}

- (void)saveDataToDevice {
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

#pragma mark - private method
- (UITableViewCell *)loadSection0Cell:(NSInteger)row {
    MKBXSSlotSensorInfoCell *cell = [MKBXSSlotSensorInfoCell initCellWithTableView:self.tableView];
    cell.dataModel = self.section0List[row];
    cell.delegate = self;
    return cell;
}

- (UITableViewCell *)loadSection1Cell:(NSInteger)row {
    MKBXSSlotParamCell *cell = [MKBXSSlotParamCell initCellWithTableView:self.tableView];
    cell.dataModel = self.section1List[row];
    cell.delegate = self;
    return cell;
}

- (void)loadSectionDatas {
    [self loadSection0Datas];
    [self loadSection1Datas];

    [self.headerList removeAllObjects];

    for (NSInteger i = 0; i < 2; i ++) {
        MKTableSectionLineHeaderModel *headerModel = [[MKTableSectionLineHeaderModel alloc] init];
        [self.headerList addObject:headerModel];
    }

    [self.tableView reloadData];
}

- (void)loadSection0Datas {
    [self.section0List removeAllObjects];

    MKBXSSlotSensorInfoCellModel *cell = [[MKBXSSlotSensorInfoCellModel alloc] init];
    cell.deviceName = self.dataModel.deviceName;
    cell.tagEnable = ![MKBXSConnectManager shared].tagIdAutoFill;
    if ([MKBXSConnectManager shared].tagIdAutoFill) {
        NSString *macAddress = [MKBXSConnectManager shared].macAddress;
        cell.tagID = [macAddress stringByReplacingOccurrencesOfString:@":" withString:@""];
    } else {
        cell.tagID = self.dataModel.tagID;
    }

    [self.section0List addObject:cell];
}

- (void)loadSection1Datas {
    [self.section1List removeAllObjects];

    MKBXSSlotParamCellModel *cellModel = [[MKBXSSlotParamCellModel alloc] init];
    cellModel.cellType = bxs_slotType_sensorInfo;
    cellModel.interval = self.dataModel.advInterval;
    cellModel.advDuration = self.dataModel.advDuration;
    cellModel.standbyDuration = self.dataModel.standbyDuration;
    cellModel.rssi = self.dataModel.rssi;
    cellModel.txPower = self.dataModel.txPower;
    cellModel.powerModeIsOn = self.dataModel.powerModeIsOn;
    [self.section1List addObject:cellModel];
}

#pragma mark - UI
- (void)loadSubViews {
    self.defaultTitle = [NSString stringWithFormat:@"SLOT%@",@(self.slotIndex + 1)];
    [self.rightButton setImage:LOADICON(@"MKBXPSeriesSlathf", @"MKBXSSlotConfigController", @"bxs_slotSaveIcon.png") forState:UIControlStateNormal];
    [self.view addSubview:self.tableView];
    [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(0);
        make.right.mas_equalTo(0);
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
    }
    return _tableView;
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

- (MKBXSAtmosicSlotConfigModel *)dataModel {
    if (!_dataModel) {
        _dataModel = [[MKBXSAtmosicSlotConfigModel alloc] initWithSlotIndex:self.slotIndex];
    }
    return _dataModel;
}

- (NSMutableArray *)headerList {
    if (!_headerList) {
        _headerList = [NSMutableArray array];
    }
    return _headerList;
}

@end
