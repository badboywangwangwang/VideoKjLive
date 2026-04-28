#import "homepageController.h"
#import "Hotpage.h"
#import "Hotpage.h"
#import "attentionViewC.h"
#import "searchVC.h"
#import "Loginbonus.h"  //每天第一次登录
#import "ZYTabBar.h"
#import "myVideoV.h"
#import "MessageListVC.h"
#import "NearVC.h"
#import "SexGirlViewController.h"
#import "RankVC.h"
#import "WelfareViewController.h"// 福利区
@import CoreLocation;
@interface homepageController ()<CLLocationManagerDelegate,FirstLogDelegate,JMessageDelegate>
{
    CLLocationManager   *_lbsManager;
    /********* firstLV -> ************/
    Loginbonus *firstLV;
    NSString *bonus_switch;
    NSString *bonus_day;
    NSArray  *bonus_list;
    NSString *dayCount;
    NSMutableArray  *coins;
    NSMutableArray  *days;
    //测试用变量
    NSString *testDay;//仅仅测试用（已注释）
    /********* <- firstLV ************/
}
@property(nonatomic,strong)NSArray *infoArrays;

@end
@implementation homepageController
-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    [self getUnreadCount];
}
-(void)getUnreadCount{
    [self labeiHid];
}
-(void)onReceiveMessage:(JMSGMessage *)message error:(NSError *)error{
    //显示消息数量
    [self labeiHid];
}
-(void)onUnreadChanged:(NSUInteger)newCount{
    [self labeiHid];
}
-(void)labeiHid{
    dispatch_queue_t queue = dispatch_queue_create("GetIMMessage", DISPATCH_QUEUE_SERIAL);
    dispatch_async(queue, ^{
        unRead = [minstr([JMSGConversation getAllUnreadCount]) intValue];
        dispatch_async(dispatch_get_main_queue(), ^{
            label.text = [NSString stringWithFormat:@"%d",unRead];
            if ([label.text isEqual:@"0"]) {
                label.hidden =YES;
            }else{
                label.hidden = NO;
            }
        });
    });
}
- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.navigationController.navigationBarHidden = YES;
    //9-20 临时注销=============
    /*
    // 支持定位才开启lbs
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
    //9-20 临时注销=============
    self.adjustStatusBarHeight = YES;
    self.cellSpacing = 8;
    self.infoArrays = [NSArray arrayWithObjects:YZMsg(@"关注"),YZMsg(@"福利"),YZMsg(@"直播"),YZMsg(@"视频"),YZMsg(@"排行"), nil];
    /**
     TYPagerBarStyleNoneView,
        TYPagerBarStyleProgressView,
        TYPagerBarStyleProgressBounceView,
        TYPagerBarStyleCoverView
     */
    [self setBarStyle:TYPagerBarStyleProgressBounceView];
    [self setContentFrame];
    //创建搜索按钮
    [self setView];
    self.view.backgroundColor = [UIColor whiteColor];
    //获取所有未读消息
    [JMessage addDelegate:self withConversation:nil];
    [self getUnreadCount];
}

-(void)setView{
    //私信
    UIButton *messageBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    
    messageBtn.frame = CGRectMake(_window_width-40-7
                                  ,24 +statusbarHeight,40,40);
    messageBtn.imageView.contentMode = UIViewContentModeScaleAspectFit;
    [messageBtn setImage:[UIImage imageNamed:@"zn_indexMessage"] forState:UIControlStateNormal];
    [messageBtn addTarget:self action:@selector(messageBtnClick) forControlEvents:UIControlEventTouchUpInside];
    messageBtn.imageEdgeInsets = UIEdgeInsetsMake(10, 10, 10, 10);
    [self.pagerBarView addSubview:messageBtn];
    label = [[UILabel alloc]initWithFrame:CGRectMake(20,5 , 16, 16)];
    label.layer.masksToBounds = YES;
    label.layer.cornerRadius = 8;
    label.hidden = YES;
    label.backgroundColor = [UIColor redColor];
    label.textColor = [UIColor whiteColor];
    label.font = [UIFont systemFontOfSize:13];
    label.text = [NSString stringWithFormat:@"%d",unRead];
    label.textAlignment = NSTextAlignmentCenter;
    [messageBtn addSubview:label];

    //搜索按钮
    UIButton *searchBTN = [UIButton buttonWithType:UIButtonTypeCustom];
    [searchBTN setImage:[UIImage imageNamed:@"zn_indexSeach"] forState:UIControlStateNormal];
    searchBTN.frame = CGRectMake(messageBtn.left-40,24 +statusbarHeight,40,40);
    searchBTN.contentMode = UIViewContentModeScaleAspectFit;
    [searchBTN addTarget:self action:@selector(search) forControlEvents:UIControlEventTouchUpInside];
    searchBTN.imageEdgeInsets = UIEdgeInsetsMake(10, 10, 10, 10);
    [self.pagerBarView addSubview:searchBTN];
    
//    [[YBToolClass sharedInstance] lineViewWithFrame:CGRectMake(0, 63+statusbarHeight, _window_width, 1) andColor:RGB(244, 245, 246) andView:self.pagerBarView];
    
    //每天第一次登录
    [self pullInternet];
    //登录奖励后台回到前台
    [[NSNotificationCenter defaultCenter]removeObserver:self name:UIApplicationWillEnterForegroundNotification
                                                 object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(onAppWillEnterForeground:) name:UIApplicationWillEnterForegroundNotification object:nil];
}
/**********************每天第一次登录-->>**********************/
-(void)pullInternet {
    [YBToolClass postNetworkWithUrl:@"User.Bonus" andParameter:nil success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        if (code == 0) {
            NSArray *infos = info;
            bonus_switch = [NSString stringWithFormat:@"%@",[[infos lastObject] valueForKey:@"bonus_switch"]];
            bonus_day = [[infos lastObject] valueForKey:@"bonus_day"];
            bonus_list = [[infos lastObject] valueForKey:@"bonus_list"];
            
            //测试
            //bonus_day = testDay;
            
            int day = [bonus_day intValue];
            dayCount = minstr([[infos lastObject] valueForKey:@"count_day"]);
            if ([bonus_switch isEqual:@"1"] && day > 0 ) {
            
                [self firstLog];
                
            }
        }

    } fail:^{
        
    }];
}
-(void)onAppWillEnterForeground:(UIApplication*)app {
    //firstLV不存在 (避免一整天不杀进程第二天登录无奖励)
    //这里加uid判断或者把网络请求改为get请求
    NSString *uid = [Config getOwnID];
    if (!firstLV && uid) {
        [self pullInternet];
    }
}
-(void)firstLog{
    firstLV = [[Loginbonus alloc]initWithFrame:CGRectMake(0, 0, _window_width, _window_height)AndNSArray:bonus_list AndDay:bonus_day andDayCount:dayCount];
    firstLV.delegate = self;
    [[UIApplication sharedApplication].delegate.window addSubview:firstLV];
}
#pragma mark - 代理  动画结束释放空视图
-(void)removeView:(NSDictionary*)dic{
    [firstLV removeFromSuperview];
    firstLV = nil;
  
}
-(void)dealloc {
    
    [[NSNotificationCenter defaultCenter]removeObserver:self
                  name:UIApplicationWillEnterForegroundNotification
                object:nil];
}
/**********************<<--每天第一次登录**********************/
-(void)messageBtnClick{
    
    
    MessageListVC *msgVC = [[MessageListVC alloc]init];

    [[MXBADelegate sharedAppDelegate]pushViewController:msgVC animated:YES];
}
-(void)search{
    searchVC *search = [[searchVC alloc]init];
    UINavigationController *naviSearch = [[UINavigationController alloc]initWithRootViewController:search];
//    [self presentViewController:naviSearch animated:YES completion:nil];
    [[MXBADelegate sharedAppDelegate]pushViewController:search animated:YES];
}

#pragma mark - TYPagerControllerDataSource
- (NSInteger)numberOfControllersInPagerController
{
    return self.infoArrays.count;
}
- (NSString *)pagerController:(TYPagerController *)pagerController titleForIndex:(NSInteger)index
{
    return self.infoArrays[index];
}
- (UIViewController *)pagerController:(TYPagerController *)pagerController controllerForIndex:(NSInteger)index
{
    if (index == 0) {
        attentionViewC *hotView= [[attentionViewC alloc]init];
        hotView.pageView = self.pagerBarView;
        return hotView;
    }
    else if (index == 1){
        WelfareViewController * welfViewC = [[WelfareViewController alloc]init];
        return welfViewC;
    }
    else if(index == 2){
        Hotpage *hotView= [[Hotpage alloc]init];
        hotView.pageView = self.pagerBarView;
        return hotView;
    }
    else  if(index == 3){
        myVideoV *videoVC= [[myVideoV alloc]init];
        videoVC.ismyvideo = 0;
        NSString *url = [purl stringByAppendingFormat:@"?service=Video.getVideoList&uid=%@&type=0",[Config getOwnID]];
        videoVC.url = url;
        videoVC.pageView = self.pagerBarView;
        return videoVC;

    }
   else {
         RankVC *rVC = [[RankVC alloc]init];
        rVC.pageView = self.pagerBarView;
        return rVC;;
    }
}

// transition from index to index with animated
- (void)pagerController:(TYPagerController *)pagerController transitionFromIndex:(NSInteger)fromIndex toIndex:(NSInteger)toIndex animated:(BOOL)animated{
    [self showTabBar];
    DLog(@"animatedanimatedanimatedanimatedanimatedanimatedanimatedanimated");
}

// transition from index to index with progress
- (void)pagerController:(TYPagerController *)pagerController transitionFromIndex:(NSInteger)fromIndex toIndex:(NSInteger)toIndex progress:(CGFloat)progress{
    [self showTabBar];
    DLog(@"progressprogressprogressprogressprogressprogressprogressprogress");
}



- (void)stopLbs {
    [_lbsManager stopUpdatingHeading];
    _lbsManager.delegate = nil;
    _lbsManager = nil;
}
- (void)locationManager:(CLLocationManager *)manager didChangeAuthorizationStatus:(CLAuthorizationStatus)status {
    if (status == kCLAuthorizationStatusRestricted || status == kCLAuthorizationStatusDenied) {
        if (status == kCLAuthorizationStatusDenied) {
            liveCity *cityU = [cityDefault myProfile];
            cityU.lat = @"";
            cityU.lng = @"";
            cityU.city = YZMsg(@"好像在火星");
            cityU.addr = @"";
            [cityDefault saveProfile:cityU];
        }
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
    CLLocation *newLocatioin = locations[0];
    liveCity *cityU = [cityDefault myProfile];
    cityU.lat = [NSString stringWithFormat:@"%f",newLocatioin.coordinate.latitude];
    cityU.lng = [NSString stringWithFormat:@"%f",newLocatioin.coordinate.longitude];
    CLGeocoder *geocoder = [[CLGeocoder alloc] init];
    [geocoder reverseGeocodeLocation:newLocatioin completionHandler:^(NSArray *placemarks, NSError *error) {
        if (!error)
        {
            CLPlacemark *placeMark = placemarks[0];
            NSString *city      = placeMark.locality;
            NSString *addr = [NSString stringWithFormat:@"%@%@%@%@%@",placeMark.country,placeMark.administrativeArea,placeMark.locality,placeMark.subLocality,placeMark.thoroughfare];
            LiveUser *user = [Config myProfile];
            user.city = city;
            cityU.addr = addr;
            [Config updateProfile:user];
            cityU.city = city;
            [cityDefault saveProfile:cityU];
        }
    }];
    [self stopLbs];
}
- (void)showTabBar
{
    if (self.tabBarController.tabBar.hidden == NO)
    {
        return;
    }
    self.pagerBarView.hidden = NO;
    self.tabBarController.tabBar.hidden = NO;
    ZYTabBar *tabbar = (ZYTabBar *)self.tabBarController.tabBar;
    tabbar.plusBtn.hidden = NO;
    
}

@end
