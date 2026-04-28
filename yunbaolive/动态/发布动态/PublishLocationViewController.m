//
//  PublishLocationViewController.m
//  YBPlaying
//
//  Created by IOS1 on 2019/10/30.
//  Copyright © 2019 IOS1. All rights reserved.
//

#import "PublishLocationViewController.h"
#import "PublishAdressCell.h"
#import <QMapKit/QMapKit.h>
#import <QMapSearchKit/QMapSearchKit.h>
#import "CLLocation+sino.h"
@interface PublishLocationViewController ()<CLLocationManagerDelegate,UITableViewDelegate,UITableViewDataSource,QMSSearchDelegate>{
    NSMutableArray *infoArray;
    NSInteger selectIndex;
    CLLocation *curLocation;
    NSInteger page;
}
@property (nonatomic,strong) CLLocationManager *lbsManager;
@property (nonatomic,strong) UITableView *addressTableView;
@property(nonatomic,strong)QMSReverseGeoCodeSearchOption *regeocoder;
@property (nonatomic,strong)QMSSearcher *searcher;
@property (nonatomic,assign)NSInteger isSearchPage; //1:YES  2:NO

@end

@implementation PublishLocationViewController
#pragma mark ============定位=============
- (void)stopLbs {
    [_lbsManager stopUpdatingHeading];
    _lbsManager.delegate = nil;
    _lbsManager = nil;
}
- (void)locationManager:(CLLocationManager *)manager didChangeAuthorizationStatus:(CLAuthorizationStatus)status {
    if (status == kCLAuthorizationStatusRestricted || status == kCLAuthorizationStatusDenied) {
        [self stopLbs];
        
    } else {
        [_lbsManager startUpdatingLocation];
    }
}
- (void)locationManager:(CLLocationManager *)manager didFailWithError:(NSError *)error
{
    [self stopLbs];
    
}
- (void)locationManager:(CLLocationManager *)manager didUpdateLocations:(NSArray *)locations
{
    
    
//    CLLocation *newLocatioinsss = locations[0];
//    NSString *latitude = [NSString stringWithFormat:@"%f",newLocatioinsss.coordinate.latitude];
//    NSString *longitude = [NSString stringWithFormat:@"%f",newLocatioinsss.coordinate.longitude];
    //地球地址转化为火星地址
//    newLocatioin = [newLocatioin locationMarsFromEarth];

//    for (CLLocation *location in locations) {
//        // 根据获取到的location实例，反编译地理位置信息
//        [self reverseGeocodeWithLocation:location];
//    }

    
    CLLocation *newLocatioin = manager.location;

    newLocatioin = [newLocatioin locationMarsFromEarth:newLocatioin.coordinate.latitude lngs:newLocatioin.coordinate.longitude];

    [self reverseGeocodeWithLocation:newLocatioin];

    [self stopLbs];
}
// 反编译地理信息
- (void) reverseGeocodeWithLocation:(CLLocation *) location {
    
    if (!location) {
        return ;
    }
    curLocation = location;
    self.regeocoder = [[QMSReverseGeoCodeSearchOption alloc] init];
    self.regeocoder.location = [NSString stringWithFormat:@"%f,%f",location.coordinate.latitude,location.coordinate.longitude];
    [self.regeocoder setCoord_type:QMSReverseGeoCodeCoordinateTencentGoogleGaodeType];
    //QMSSearcher
    self.searcher = [[QMSSearcher alloc] init];
    [self.searcher setDelegate:self];
    [self.searcher searchWithReverseGeoCodeSearchOption:self.regeocoder];
    [self dosearch];
//    request.naturalLanguageQuery = @"Restaurants";
//    //,cafe,supermarket,village,Community,Shop,School,hospital,Company,Street,Convenience,store,Shopping Centre,Place names,Hotel,Grocery store";
//    MKLocalSearch *localSearch = [[MKLocalSearch alloc]initWithRequest:request];
//    [localSearch startWithCompletionHandler:^(MKLocalSearchResponse *response, NSError *error){
//        if (!error) {
//            //do something.
//            DLog(@"%@",response);
//        }else{
//            //do something.
//        }
//    }];

//    CLGeocoder *coder = [[CLGeocoder alloc]init];
//    [coder reverseGeocodeLocation:location completionHandler:^(NSArray<CLPlacemark *> * _Nullable placemarks, NSError * _Nullable error) {
//
//        if (placemarks && placemarks.count > 0) {
//            CLPlacemark *mark = [placemarks firstObject];
//
//            // 地级市/直辖市
//            DLog(@"locality %@", mark.locality);
//            liveCity *city = [cityDefault myProfile];
//            city.city = mark.locality;
//
//            [cityDefault saveProfile:city];
//
//        }
//    }];

}
- (void)dosearch{
    QMSPoiSearchOption *poiSearchOption = [[QMSPoiSearchOption alloc] init];
//    poiSearchOption.keyword = @"酒店|商店|公交站|小区|学校|医院|大厦";
    [poiSearchOption setFilterByCategories:@"教育学校",@"基础设施",@"美食",@"购物",@"生活服务",@"娱乐休闲",@"酒店宾馆",@"旅游景点",@"房产小区",nil];

    NSString *boundary = [NSString stringWithFormat:@"nearby(%f,%f)",curLocation.coordinate.latitude,curLocation.coordinate.longitude];
    poiSearchOption.boundary = boundary;   //@"region(北京,1)"
    poiSearchOption.page_size = 20;
    poiSearchOption.page_index = page;
    [poiSearchOption setBoundaryByNearbyWithCenterCoordinate:curLocation.coordinate radius:1000];
    [poiSearchOption setOrderbyDisanceAsc:YES];
    [self.searcher searchWithPoiSearchOption:poiSearchOption];

}
#pragma mark - poi查询结果回调函数
- (void)searchWithPoiSearchOption:(QMSPoiSearchOption *)poiSearchOption didReceiveResult:(QMSPoiSearchResult *)poiSearchResult {
    [_addressTableView.mj_footer endRefreshing];
    for (QMSPoiData *data in poiSearchResult.dataArray) {
        DLog(@"%@-- %@-- %@",data.title,data.address,data.category);
    }
    //手滑动重新赋值数据源
    [infoArray addObjectsFromArray:poiSearchResult.dataArray];
    [_addressTableView reloadData];
    if (poiSearchResult.dataArray.count < 20) {
        [_addressTableView.mj_footer endRefreshingWithNoMoreData];
    }
}
/*!
 *  @brief  查询出现错误
 *
 *  @param searchOption 查询参数
 *  @param error        错误
 */
- (void)searchWithSearchOption:(QMSSearchOption *)searchOption didFailWithError:(NSError*)error{
    DLog(@"error=%@",error);
    [_addressTableView.mj_footer endRefreshing];

}

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.titleL.text = @"所在位置";
    selectIndex = 0;
    page = 1;
    infoArray = [NSMutableArray array];
    [infoArray addObject:@"不显示位置"];
    [self.view addSubview:self.addressTableView];
    /* 9-20 临时注销
    if (!_lbsManager)
    {
        _lbsManager = [[CLLocationManager alloc] init];
        [_lbsManager setDesiredAccuracy:kCLLocationAccuracyBest];
        _lbsManager.delegate = self;
        // 兼容iOS8定位
        SEL requestSelector = NSSelectorFromString(@"requestWhenInUseAuthorization");
        if ([CLLocationManager authorizationStatus] == kCLAuthorizationStatusNotDetermined && [_lbsManager respondsToSelector:requestSelector]) {
            [_lbsManager requestWhenInUseAuthorization];//调用了这句,就会弹出允许框了.
        } else {
            [_lbsManager startUpdatingLocation];
        }
    }
     */

}
-(UITableView *)addressTableView{
    if (!_addressTableView) {
        _addressTableView  =[[UITableView alloc]initWithFrame:CGRectMake(0, 64+statusbarHeight, _window_width, _window_height-64-statusbarHeight-ShowDiff) style:0];
        _addressTableView.delegate = self;
        _addressTableView.dataSource = self;
        _addressTableView.backgroundColor = [UIColor whiteColor];
        _addressTableView.separatorStyle = 0;
        _addressTableView.mj_footer = [MJRefreshBackNormalFooter footerWithRefreshingBlock:^{
            page ++ ;
            [self dosearch];
        }];
    }
    return _addressTableView;
}
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    return infoArray.count;
}
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    PublishAdressCell *cell = [tableView dequeueReusableCellWithIdentifier:@"PublishAdressCELL"];
    if (!cell) {
        cell = [[[NSBundle mainBundle] loadNibNamed:@"PublishAdressCell" owner:nil options:nil] lastObject];
    }
    if (indexPath.row == 0) {
        cell.singleNameL.hidden = NO;
        cell.singleNameL.text = infoArray[0];
        cell.nameL.text = @"";
        cell.adressL.text = @"";

    }else{
        cell.singleNameL.hidden = YES;
        QMSPoiData *item = infoArray[indexPath.row];
        cell.nameL.text = item.title;
        cell.adressL.text = item.address;
    }
//    if (indexPath.row == selectIndex) {
//        cell.selectImgV.hidden = NO;
//    }else{
//        cell.selectImgV.hidden = YES;
//    }
    return cell;

}
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
//    selectIndex = indexPath.row;
//    [tableView reloadData];
    if (self.block) {
        if (indexPath.row == 0) {
            self.block(@{});
        }else{
            QMSPoiData *item = infoArray[indexPath.row];

            NSDictionary *dic = @{@"address":item.title,@"lat":@(item.location.latitude),@"lng":@(item.location.longitude)};
            self.block(dic);
        }
        [self doReturn];

    }
}
/*
#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
*/

@end
