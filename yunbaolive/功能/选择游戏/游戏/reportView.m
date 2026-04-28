//
//  reportView.m
//  happlylive
//
//  Created by mac on 2020/4/23.
//  Copyright © 2020 cat. All rights reserved.
//

#import "reportView.h"

@implementation reportView
{
    UIScrollView *scr;
    UIScrollView *scroll;
    ///标题
    UILabel *title;
    UILabel *title2;
}
- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        
            self.backgroundColor = [UIColor whiteColor];
            //设置圆角
            self.layer.cornerRadius = 15;
             //将多余的部分切掉
            self.layer.masksToBounds = YES;

            scroll = [[UIScrollView alloc] initWithFrame:CGRectMake(0, 50, _window_width, self.frame.size.height -330)];
            //设置代理
    //        scroll.delegate = self;
            //是否显示竖直方向的显示条
            scroll.showsVerticalScrollIndicator = NO;
            //是否显示水平方向的显示条
            scroll.showsHorizontalScrollIndicator = NO;
            //是否分页显示
            //    scr.pagingEnabled = YES;
            //是否显示边界
            scroll.bounces = NO;
            //偏移量
            scroll.contentOffset = CGPointMake(0, 0);
            scroll.backgroundColor = [UIColor whiteColor];
            
//            [self addSubview:scroll];
//        [self UIView];
       
        }
         return self;
}
//遮罩显示菜单页面
+ (instancetype)showOnView:(UIView *)view WithFrame:(CGRect)frame andUrl:(NSString *)url{
    
    reportView *VC = [[reportView alloc]initWithFrame:frame];
    
    VC.mask = [[UIView alloc] initWithFrame:CGRectMake(0, 0, _window_width, _window_height)];
    VC.mask.backgroundColor = [UIColor whiteColor];
    VC.mask.alpha = 0.1;
    
    [view addSubview:VC.mask];
    [view addSubview:VC];
     [VC webLoadWithUrl:url];
    return VC;
}
-(void)drawRect:(CGRect)rect {
    [self addDanjiTap];
}
//遮罩添加点击手势
-(void)addDanjiTap{
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(removeSelfMaskView)];
    [self.mask addGestureRecognizer:tap];
}
//移除遮罩和本身
-(void)removeSelfMaskView {
    [self.mask removeFromSuperview];
    [self removeFromSuperview];
    
}
-(void)webLoadWithUrl:(NSString *)url{
    UIWebView * webView = [[UIWebView alloc]initWithFrame:CGRectMake(0, 0, 110, 110)];
    NSString * encodedString = [url stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLQueryAllowedCharacterSet]];
    [webView loadRequest:[NSURLRequest requestWithURL:[NSURL URLWithString:encodedString]]];
    [self addSubview:webView];
    [webView mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_offset(0);
        make.right.mas_offset(0);
        make.left.mas_offset(0);
        make.bottom.mas_offset(0);
    }];
}
/*
-(void)UIView{
    title = [UILabel new];
    [self addSubview:title];
    title.sd_layout
    .topSpaceToView(self, 20)
    .leftSpaceToView(self, 30)
    .widthIs(SCREEN_WIDTH-60)
    .heightIs(10);
    title.textColor = [UIColor blackColor];
     title.font = [UIFont fontWithName:@"Helvetica-Bold" size:25];
    title.textAlignment=NSTextAlignmentCenter;
    title.text=@"【文明直播，举报有奖】";
    title2 = [UILabel new];
    [self addSubview:title2];
    title2.sd_layout
    .topSpaceToView(self, 1)
    .leftSpaceToView(self, 10)
    .widthIs(SCREEN_WIDTH)
    .heightIs(SCREEN_HEIGHT);
    title2.textAlignment = NSTextAlignmentLeft;
    title2.textColor = [UIColor blackColor];
    title2.text = @"1.如发现主播私自建群，拉群。请您保存证据联系客服举\n报。经官方核实情况属实。罚款主播并奖励举报者500元现\n金！主播封停3天！\n\n2.如发现主播私下向会员索取现金或存在欺骗行为，请您保\n存证据联系客服举报。经官方核实情况属实，罚款主播1000\n元现金！主播永久封停账号！ 用户与主播的私下资金往来\n属个人行为，平台一概不受理，为确保您的资金安全，请您\n理性娱乐。\n\n3.如发现主播给您推荐其他游戏平台（包括直播，游戏）请\n您保存证据联系客服举报。经官方核实情况属实，罚款主播\n并奖励举报者1000元现金！主播永久封停账号！\n\n4.如发现【带赌主播】添加游客联系方式，请您保存证据联\n系客服举报。经官方核实情况属实，罚款主播并奖励举报者\n1000元现金！主播永久封停账号！\n\n5.【人工充值】只是官方代理充值，只负责充值，不负责其\n他问题的处理，有任何问题请及时联系在线客服！如发现\n【人工充值】人员对您进行骚扰，索取现金，推荐其他游戏\n平台，私自拉群超过3人以上，请您保存证据联系客服举\n报。经官方核实情况属实，罚款代理奖励举报者5000元现\n金！\n6.在直播间请不要添加任何广告形式的联系方式，若因此导\n致受到损失，开心直播不承担任何责任，望大家为了自己的\n资金安全，不要在直播间发送自己的联系方式，以免个人财\n产造成不必要损失。\n\n7.有任何问题请及时联系【在线客服】或客服QQ:\n582577832欢迎各位用户监督与举报，共创一个和谐良好的直\n播环境。如有任何问题或者建议，请您及时联系我们进行反馈。\n我们将不断完善平台与服务，感谢大家的支持与厚爱！最后，祝\n大家游戏愉快，盈利多多。";
    title2.font = SYS_Font(15);
    title2.textAlignment = NSTextAlignmentLeft;
    title2.numberOfLines=50;

     }
 */
@end
