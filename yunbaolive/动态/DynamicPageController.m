//
//  DynamicPageController.m
//  yunbaolive
//
//  Created by ybRRR on 2019/11/11.
//  Copyright © 2019 cat. All rights reserved.
//

#import "DynamicPageController.h"
#import "searchVC.h"
#import "MessageListVC.h"
#import "NewDynamicVC.h"
#import "FollowDynamicVC.h"
#import "RecommendDynamicVC.h"
#import "ZYTabBar.h"
#import "PublishDynamicViewController.h"
#import "SexGirlViewController.h"
@interface DynamicPageController ()
@property(nonatomic,strong)NSArray *infoArrays;

@end

@implementation DynamicPageController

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
    self.view.backgroundColor = [UIColor whiteColor];
    self.adjustStatusBarHeight = YES;
    self.cellSpacing = 8;
    self.IdentificationImgView.hidden = YES;
    self.infoArrays = [NSArray arrayWithObjects:YZMsg(@"推荐"),YZMsg(@"关注"),YZMsg(@"最新"),YZMsg(@"空降"), nil];
//    [self setBarStyle:TYPagerBarStyleProgressView];
    [self setBarStyle:TYPagerBarStyleProgressBounceView];
    [self setFromWhere:@"video"];
    [self setContentFrame];
    //创建搜索按钮
    [self setView];
    //获取所有未读消息
    [JMessage addDelegate:self withConversation:nil];
    [self getUnreadCount];

    
}
-(void)setView{
    //私信
    UIButton *messageBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    
    messageBtn.frame = CGRectMake(_window_width-40,24 +statusbarHeight,40,40);
    messageBtn.imageView.contentMode = UIViewContentModeScaleAspectFit;
    [messageBtn setImage:[UIImage imageNamed:@"home_message"] forState:UIControlStateNormal];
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

    //发布动态按钮
    UIButton *searchBTN = [UIButton buttonWithType:UIButtonTypeCustom];
    [searchBTN setImage:[UIImage imageNamed:@"addDynamic"] forState:UIControlStateNormal];
    searchBTN.frame = CGRectMake(messageBtn.left-40,24 +statusbarHeight,40,40);
    searchBTN.contentMode = UIViewContentModeScaleAspectFit;
    [searchBTN addTarget:self action:@selector(search) forControlEvents:UIControlEventTouchUpInside];
    searchBTN.imageEdgeInsets = UIEdgeInsetsMake(10, 10, 10, 10);
    [self.pagerBarView addSubview:searchBTN];
    
    [[YBToolClass sharedInstance] lineViewWithFrame:CGRectMake(0, 63+statusbarHeight, _window_width, 1) andColor:RGB(244, 245, 246) andView:self.pagerBarView];
    
}
-(void)messageBtnClick{
    MessageListVC *MC = [[MessageListVC alloc]init];
    [[MXBADelegate sharedAppDelegate]pushViewController:MC animated:YES];
}
-(void)search{
    LiveUser *userInfo = [Config myProfile];
    if ([userInfo.isVIp intValue]==1) {
        PublishDynamicViewController *vc = [[PublishDynamicViewController alloc]init];
        [[MXBADelegate sharedAppDelegate] pushViewController:vc animated:YES];
    }else{
        PlayTJAlert * pAlert =(PlayTJAlert *)[[[NSBundle mainBundle] loadNibNamed:@"PlayTJAlert" owner:nil options:nil] lastObject];
        __block PlayTJAlert *weakpAlert = pAlert;
        pAlert.frame = CGRectMake(0, 0, Screen_width, Screen_height);
        [[UIApplication sharedApplication].keyWindow addSubview:pAlert];
        pAlert.type = 1;
        pAlert.infolab.text = @"未开通vip权限";
        [pAlert.shareBtn setTitle:@"取消" forState:UIControlStateNormal];
        pAlert.shareimg.hidden = YES;
        pAlert.sharetoplab.hidden = YES;
        pAlert.shareBomlab.hidden = YES;
        pAlert.ShareBlock = ^{
          //消息
             [weakpAlert removeFromSuperview];
        };
        pAlert.vipBlock = ^{
            NSString * webUrl = [NSString stringWithFormat:@"%@wap/funpay/buyvips?uid=%@&token=%@&mobile=%@",h5url,[Config getOwnID],[Config getOwnToken],[Config getphoneNubmer]];
            YBWebViewController *VC = [[YBWebViewController alloc]init];
            VC.titles =@"充值";
            VC.urls = webUrl;
            VC.itemID = @"1000";
            [[MXBADelegate sharedAppDelegate] pushViewController:VC animated:YES];
        };
        pAlert.closeBlock = ^{
            [weakpAlert removeFromSuperview];
        };
    }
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
        RecommendDynamicVC *recommentView= [[RecommendDynamicVC alloc]init];
        recommentView.pageView = self.pagerBarView;
        return recommentView;
    }
    else if(index == 1){
        FollowDynamicVC *followView= [[FollowDynamicVC alloc]init];
        followView.pageView = self.pagerBarView;
        return followView;
    }
    else if(index == 2){
        NewDynamicVC *newView= [[NewDynamicVC alloc]init];
        newView.pageView = self.pagerBarView;
        return newView;

    }
    else{
        SexGirlViewController * VC =[[SexGirlViewController alloc]init];
        VC.pageView = self.pagerBarView;
        return VC;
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
