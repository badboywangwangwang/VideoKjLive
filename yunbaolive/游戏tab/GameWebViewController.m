//
//  GameWebViewController.m
//  yunbaolive
//
//  Created by mac on 2020/7/24.
//  Copyright © 2020 cat. All rights reserved.
//

#import "GameWebViewController.h"
#import <WebKit/WebKit.h>
#import "PSCPSuperBtn.h"
#import "ZYTabBar.h"
#import "AppDelegate.h"
#import "myProfitVC.h"
#import "GameConversionViewController.h"
@interface GameWebViewController ()<ScpSuperviewDelegate,WKNavigationDelegate,GBMenuButtonDelegate>
@property (nonatomic, strong) WKWebView *webView;
//悬浮按钮
@property(strong,nonatomic) PSCPSuperBtn *superBtn;
@property(nonatomic,strong) YYAnimatedImageView *imageView;
@property (nonatomic,assign)BOOL didWebViewLoadOK;
@property (nonatomic,strong)UITextField * textFiled;
@end

@implementation GameWebViewController

-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:YES];
//    在视图出现的时候，将allowRotate改为1，
     AppDelegate * delegate = (AppDelegate *)[UIApplication sharedApplication].delegate;
    delegate.allowRotate = YES;
}
- (UIInterfaceOrientationMask)supportedInterfaceOrientations {
    return UIInterfaceOrientationMaskLandscape;
}

- (UIInterfaceOrientation)preferredInterfaceOrientationForPresentation {
    return UIInterfaceOrientationLandscapeRight;
}

-(void)willRotateToInterfaceOrientation:(UIInterfaceOrientation)toInterfaceOrientation duration:(NSTimeInterval)duration
{
  if (toInterfaceOrientation == UIInterfaceOrientationLandscapeLeft || toInterfaceOrientation == UIInterfaceOrientationLandscapeRight) {
        //屏幕从竖屏变为横屏时执行
      [_webView mas_remakeConstraints:^(MASConstraintMaker *make) {
             make.top.mas_offset(0);
             make.bottom.mas_offset(0);
             make.left.mas_offset(0);
             make.right.mas_equalTo(0);
         }];
      [self.upBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
             make.top.mas_equalTo(80);
             make.right.mas_equalTo(20);
             make.width.mas_equalTo(35);
             make.height.mas_equalTo(35);
         }];
    }else{
        //屏幕从横屏变为竖屏时执行
        [_webView mas_remakeConstraints:^(MASConstraintMaker *make) {
                    make.top.mas_offset(0);
                    make.bottom.mas_offset(0);
                    make.left.mas_offset(0);
                    make.right.mas_equalTo(0);
        }];
        [self.upBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
               make.top.mas_equalTo(80);
               make.right.mas_equalTo(20);
               make.width.mas_equalTo(35);
               make.height.mas_equalTo(35);
           }];
  }
}
#pragma mark - 转入弹框
-(void)ZhuanruAlert{
    [LEEAlert alert].config
        .LeeMaxWidth(Screen_width-100)
        .LeeTitle(@"提示")
        .LeeContent(@"当前平台余额不足,请先转入!")
        .LeeAddCustomView(^(LEECustomView *custom) {
            // 设置视图对象
           UIView * contentView = [[UIView alloc]init];
           contentView.frame = CGRectMake(0, 0, Screen_width-100, 50);
            self.textFiled = [[UITextField alloc]init];
           self.textFiled.frame = CGRectMake(10, 0, contentView.width, 50);
           self.textFiled.placeholder =@"请输入转入金额";
           self.textFiled.keyboardType = UIKeyboardTypeNumberPad;
           [contentView addSubview:self.textFiled];
            custom.view = contentView;
            custom.positionType = LEECustomViewPositionTypeLeft;
            custom.isAutoWidth = YES;
        })
        .LeeCancelAction(@"取消", ^{
        })
        .LeeAction(@"转入", ^{
            if (self.textFiled.text.length>0) {
                [self getGamePlatyMoney];
            }else{
                [LEEAlert alert].config
                 .LeeTitle(@"请输入转入金额")
                .LeeAction(@"确定", ^{

                })
                .LeeShow();
            }
        })
        .LeeShow();
}
#pragma mark - 转入平台
-(void)getGamePlatyMoney{
    [MBProgressHUD showMessage:@""];
    NSString * plat_type = self.playtype;
    NSDictionary * param = @{@"username":[Config getphoneNubmer],@"money":self.textFiled.text,@"plat_type":plat_type,@"gt_type":@"roll_in",@"uid":[Config getOwnID],@"token":[Config getOwnToken]};
    [YBToolClass postH5NetworkWithUrl:@"api/gamecenter/game_trans" andParameter:param success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        [MBProgressHUD hideHUD];
        NSLog(@"平台金额转入转出%@",info);
        NSDictionary * dicinfo = info;
        NSString * codestr = [dicinfo objectForKey:@"code"];
        NSString * msgstr = [dicinfo objectForKey:@"msg"];
        if ([codestr intValue] == 0) {
            [MBProgressHUD showSuccess:msgstr];
        }else{
             [MBProgressHUD showError:msgstr];
        }
        
    } fail:^{
        [MBProgressHUD hideHUD];
    }];
}
#pragma -mark 是否回收当前平台余额
-(void)zhuanchuAlert{
    [LEEAlert alert].config
    .LeeMaxWidth(Screen_width-100)
    .LeeTitle(@"提示")
    .LeeContent(@"是否回收当前平台余额？")
    .LeeCancelAction(@"取消", ^{
         [self gobackOnView];
    })
    .LeeAction(@"确认", ^{
        [self reloadGamePlatTypeMoney];
    })
       
    .LeeShow();
}
#pragma mark - 刷新平台余额
-(void)reloadGamePlatTypeMoney{
    [MBProgressHUD showMessage:@""];
    NSString * plat_type = self.playtype;
    [YBToolClass postH5NetworkWithUrl:@"api/gamecenter/game_balance" andParameter:@{@"username":[Config getphoneNubmer],@"plat_type":plat_type} success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
           NSLog(@"单独刷新===%@",info);
           NSDictionary * dicinfo = info;
           NSDictionary * ddc = [dicinfo objectForKey:@"info"];
           NSString * data = [ddc objectForKey:@"data"];//金额
        if ([data floatValue]>=1) {
             [self RecoveryoftheBalance:data];
        }else{
            [self gobackOnView];
        }
//           [MBProgressHUD hideHUD];
    } fail:^{
           [MBProgressHUD hideHUD];
    }];
}
#pragma mark - 回收平台余额
-(void)RecoveryoftheBalance:(NSString *)money{
//    [MBProgressHUD showMessage:@""];
    NSString * plat_type = self.playtype;
       NSDictionary * param = @{@"username":[Config getphoneNubmer],@"money":money,@"plat_type":plat_type,@"gt_type":@"roll_out",@"uid":[Config getOwnID],@"token":[Config getOwnToken]};
       [YBToolClass postH5NetworkWithUrl:@"api/gamecenter/game_trans" andParameter:param success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
           [MBProgressHUD hideHUD];
           NSLog(@"平台金额转入转出%@",info);
           NSDictionary * dicinfo = info;
           NSString * codestr = [dicinfo objectForKey:@"code"];
           NSString * msgstr = [dicinfo objectForKey:@"msg"];
           if ([codestr intValue] == 0) {
               [MBProgressHUD showSuccess:msgstr];
               
           }else{
                [MBProgressHUD showError:msgstr];
           }
            [self gobackOnView];
       } fail:^{
           [MBProgressHUD hideHUD];
            [self gobackOnView];
       }];
}
-(BOOL)isBlankString:(NSString *)aStr {
    if (!aStr) {
        return YES;
    }
    if ([aStr isKindOfClass:[NSNull class]]) {
        return YES;
    }
    NSCharacterSet *set = [NSCharacterSet whitespaceAndNewlineCharacterSet];
    NSString *trimmedStr = [aStr stringByTrimmingCharactersInSet:set];
    if (!trimmedStr.length) {
        return YES;
    }
    return NO;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor whiteColor];
    if ([self isBlankString:self.balance]) {
        self.balance = @"0";
    }
    
    if ([self.balance floatValue]>0) {
       
    }else{
        if ([self.andauto_trans intValue]==0) {
            [self ZhuanruAlert];
        }
    }

    self.imageView = [[YYAnimatedImageView alloc] initWithFrame:CGRectMake(SCREEN_WIDTH/4, Screen_height/2 - 25, SCREEN_WIDTH/2, 50)];
    self.imageView.backgroundColor = [UIColor clearColor];
//    self.imageView.contentMode = UIViewContentModeCenter;
    self.imageView.image = [YYImage imageNamed:@"编号2759.gif"];
    self.tabBarController.tabBar.hidden = YES;
    ZYTabBar *tabbar = (ZYTabBar *)self.tabBarController.tabBar;
    tabbar.plusBtn.hidden = YES;
    //以下代码适配大小
   WKWebViewConfiguration *wkWebConfig = [[WKWebViewConfiguration alloc] init];
   WKUserContentController *wkUController = [[WKUserContentController alloc] init];
   wkWebConfig.userContentController = wkUController;
   //自适应屏幕的宽度js
   NSString *jSString = @"var meta = document.createElement('meta'); meta.setAttribute('name', 'viewport'); meta.setAttribute('content', 'width=device-width'); document.getElementsByTagName('head')[0].appendChild(meta);";

   WKUserScript *wkUserScript = [[WKUserScript alloc] initWithSource:jSString injectionTime:WKUserScriptInjectionTimeAtDocumentEnd forMainFrameOnly:YES];
   //添加js调用
   [wkUController addUserScript:wkUserScript];

    
    _webView = [[WKWebView alloc] initWithFrame:self.view.frame configuration:wkWebConfig];
    _webView.navigationDelegate = self;
    _webView.backgroundColor = [UIColor whiteColor];
    NSString * encodedString = [self.gameUr stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLQueryAllowedCharacterSet]];
     NSURL *ggurl = [NSURL URLWithString:encodedString];
    NSURLRequest *request = [[NSURLRequest alloc] initWithURL:ggurl];
    [_webView loadRequest:request];
    [self.view addSubview:_webView];
    [_webView mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_offset(0);
        make.bottom.mas_offset(0);
        make.left.mas_offset(0);
        make.right.mas_equalTo(0);
    }];
    NSLog(@"wk网页加载地址 = %@",ggurl);
    [self.view addSubview:self.imageView];
   

    self.upBtn = [[GBPopMenuButtonView alloc] initWithItems:@[@"btnhome",@"btnzhuanhuan",@"btnqianbao"] size:CGSizeMake(40, 40) type:GBMenuButtonTypeLineLeft isMove:YES];
    [self.view addSubview:self.upBtn];
    __block GameWebViewController *blockSelf = self;
    self.upBtn.ButtonBlock = ^(int tag) {
        NSLog(@"点击的按钮 == %d",tag);
        //0 大厅 1 刷新 2 钱包
        if (tag==0) {
           
            if ([self.andauto_trans intValue]==0) {
                //弹框
                [blockSelf zhuanchuAlert];
            }else{
                [blockSelf gobackOnView];
            }
        }else if (tag==1){
            [blockSelf.webView reload];
        }else if (tag==2){
            GameConversionViewController * gameConVerView = [[GameConversionViewController alloc]init];
            [[MXBADelegate sharedAppDelegate] pushViewController:gameConVerView animated:YES];
        }
        
    };
    
    [self.upBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(180);
        make.right.mas_equalTo(0);
        make.width.mas_equalTo(40);
        make.height.mas_equalTo(40);
    }];
     if (@available(iOS 11.0,*)) {
     _webView.scrollView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    }
      
}
-(void)suspensionviewClick:(PSCPSuperBtn *)suspensionView{
    [_superBtn removeFromSuperview];
}
-(void)gobackOnView{
     [self.navigationController popViewControllerAnimated:YES];
    AppDelegate * delegate = (AppDelegate *)[UIApplication sharedApplication].delegate;
    delegate.allowRotate = NO;
    //强制归正：
    if ([[UIDevice currentDevice] respondsToSelector:@selector(setOrientation:)]) {
    SEL selector = NSSelectorFromString(@"setOrientation:");
    NSInvocation *invocation = [NSInvocation invocationWithMethodSignature:[UIDevice instanceMethodSignatureForSelector:selector]];
    [invocation setSelector:selector];
    [invocation setTarget:[UIDevice currentDevice]];
    int val =UIInterfaceOrientationPortrait;
    [invocation setArgument:&val atIndex:2];
    [invocation invoke];
    }

}
#pragma mark - WKNavigationDelegate
// 页面开始加载时调用
- (void)webView:(WKWebView *)webView didStartProvisionalNavigation:(WKNavigation *)navigation{
    NSLog(@"游戏页面开始加载时调用");
     self.imageView.hidden = NO;
    self.didWebViewLoadOK = NO;
}
// 当内容开始返回时调用
- (void)webView:(WKWebView *)webView didCommitNavigation:(WKNavigation *)navigation{
     NSLog(@"游戏当内容开始返回时调用");
}
// 页面加载完成之后调用
- (void)webView:(WKWebView *)webView didFinishNavigation:(WKNavigation *)navigation{
    NSLog(@"游戏页面加载完成之后调用");
    self.imageView.hidden = YES;
    self.didWebViewLoadOK = YES;
}
// 页面加载失败时调用
- (void)webView:(WKWebView *)webView didFailProvisionalNavigation:(WKNavigation *)navigation{
     NSLog(@"游戏页面加载失败时调用");
}
- (void)webView:(WKWebView *)webView decidePolicyForNavigationAction:(WKNavigationAction *)navigationAction decisionHandler:(void(^)(WKNavigationActionPolicy))decisionHandler {
// 允许链接跳转
decisionHandler(WKNavigationActionPolicyAllow);
// 获取新页面的URL
NSString *url = navigationAction.request.URL.absoluteString;
    NSLog(@"新页面的URL=%@",url);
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
