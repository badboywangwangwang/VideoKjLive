//
//  RecommendDynamicVC.m
//  yunbaolive
//
//  Created by ybRRR on 2019/11/11.
//  Copyright © 2019 cat. All rights reserved.
//

#import "RecommendDynamicVC.h"
#import "userCenterDTview.h"
@interface RecommendDynamicVC ()<dtHideTabBarDelegate>
{
    UIView *nothingView;
    CGFloat oldOffset;
}
@property (nonatomic,strong) userCenterDTview *dtView;

@end

@implementation RecommendDynamicVC

- (void)viewDidLoad {
    [super viewDidLoad];
    
    [[NSNotificationCenter defaultCenter]addObserver:self selector:@selector(reloadRecommendData) name:@"reloadRecommendData" object:nil];
    oldOffset = 0;
    
    [self.view addSubview:self.dtView];
    
    
}
-(void)reloadRecommendData{
    [_dtView reloadDataWithService:@"Dynamic.getRecommendDynamics"];
}
-(void)viewWillDisappear:(BOOL)animated
{
    [super viewWillDisappear:YES];
    [[NSNotificationCenter defaultCenter]postNotificationName:VOICEPAUSE object:nil];

}
- (userCenterDTview *)dtView{
    if (!_dtView) {
        _dtView = [[userCenterDTview alloc]initWithFrame:CGRectMake(0, 0, _window_width, _window_height-ShowDiff) andTouserID:[Config getOwnID] andRequestUrl:@"Dynamic.getRecommendDynamics"];
        _dtView.delegate = self;
    }
    return _dtView;
}

//- (void)scrollViewWillBeginDragging:(UIScrollView *)scrollView {
//    oldOffset = scrollView.contentOffset.y;
//}
//- (void)scrollViewDidScroll:(UIScrollView *)scrollView{
//    if (scrollView.contentOffset.y > oldOffset) {
//        if (scrollView.contentOffset.y > 0) {
//            _pageView.hidden = YES;
//            [self hideTabBar];
//        }
//    }else{
//        _pageView.hidden = NO;
//        [self showTabBar];
//    }
//}
//- (void)scrollViewDidEndDecelerating:(UIScrollView *)scrollView {
//    DLog(@"%f",oldOffset);
//}
//
-(void)hideTabBar:(BOOL)ishide
{
    if (ishide) {
        _pageView.hidden = YES;
        [self hideTabBar];

    }else{
        _pageView.hidden = NO;
        [self showTabBar];

    }
}
#pragma mark ================ 隐藏和显示tabbar ===============
- (void)hideTabBar {
    
    if (self.tabBarController.tabBar.hidden == YES) {
        return;
    }
    self.tabBarController.tabBar.hidden = YES;
    ZYTabBar *tabbar = (ZYTabBar *)self.tabBarController.tabBar;
    tabbar.plusBtn.hidden = YES;
}
- (void)showTabBar

{
    if (self.tabBarController.tabBar.hidden == NO)
    {
        return;
    }
    self.tabBarController.tabBar.hidden = NO;
    ZYTabBar *tabbar = (ZYTabBar *)self.tabBarController.tabBar;
    tabbar.plusBtn.hidden = NO;

}
@end
