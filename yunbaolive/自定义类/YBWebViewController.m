//
//  YBWebViewController.m
//  live1v1
//
//  Created by IOS1 on 2019/3/30.
//  Copyright © 2019 IOS1. All rights reserved.
//

#import "YBWebViewController.h"
#import "PhoneLoginVC.h"
#import "ZYTabBarController.h"
#import "AppDelegate.h"
#import "RechargeViewController.h"
#import "fenXiangView.h"
#import "shareImgView.h"
#import "NewShareView.h"
#import <WebKit/WebKit.h>
#import "HGDQQRCodeView.h"
#import <JavaScriptCore/JavaScriptCore.h>
@interface YBWebViewController ()<WKNavigationDelegate,WKUIDelegate,WKNavigationDelegate,WKScriptMessageHandler>{
    NewShareView *shareView;
    UIImage *shareImage;

}
@property (nonatomic,strong) WKWebView *WKWebView;
@property (nonatomic,strong) CALayer *progresslayer;
//@property (nonatomic,strong) WKWebView *wkWebView;  //  WKWebView
//@property (nonatomic,strong) UIRefreshControl *refreshControl;  //刷新
//@property (nonatomic,strong) UIProgressView *progress;  //进度条
//@property (nonatomic,strong) UIButton *reloadBtn;  //重新加载按钮
//
//@property (nonatomic, strong) UIBarButtonItem *backBarButtonItem;   //返回按钮
//@property (nonatomic, strong) UIBarButtonItem *closeBarButtonItem;  //关闭按钮

@end

@implementation YBWebViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    if ([_itemID isEqual:@"8"]) {
        self.rightBtn.hidden = NO;
        [self.rightBtn setImage:[UIImage imageNamed:@"web_share"] forState:0];
    }
    //! 为userContentController添加ScriptMessageHandler，并指明name
    WKUserContentController *userContentController = [[WKUserContentController alloc] init];
    [userContentController addScriptMessageHandler:self name:@"callSendSuc"];
    //! 使用添加了ScriptMessageHandler的userContentController配置configuration
    WKWebViewConfiguration *configuration = [[WKWebViewConfiguration alloc] init];
    configuration.userContentController = userContentController;
    
    self.WKWebView = [[WKWebView alloc] initWithFrame:CGRectMake(0, 64+statusbarHeight, _window_width, _window_height-64-statusbarHeight) configuration:configuration];
    self.WKWebView.navigationDelegate = self;
    [self.view addSubview:self.WKWebView];
    self.progresslayer = [[CALayer alloc]init];
    self.progresslayer.frame = CGRectMake(0, 0, _window_width*0.1, 2);
    self.progresslayer.backgroundColor = normalColors.CGColor;
    [self.WKWebView.layer addSublayer:self.progresslayer];
    self.WKWebView.configuration.allowsInlineMediaPlayback = YES;
    [self.WKWebView addObserver:self forKeyPath:@"estimatedProgress" options:NSKeyValueObservingOptionNew context:nil];
    [self.WKWebView addObserver:self forKeyPath:@"title" options:NSKeyValueObservingOptionNew context:NULL];
// NSString *encodedString = [_urls stringByAddingPercentEscapesUsingEncoding:NSUTF8StringEncoding];
    
   NSString * encodedString = [_urls stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLQueryAllowedCharacterSet]];
    [self.WKWebView loadRequest:[NSURLRequest requestWithURL:[NSURL URLWithString:encodedString]]];

}
#pragma mark - WKNavigationDelegate
#pragma mark - WKScriptMessageHandler

//! WKWebView收到ScriptMessage时回调此方法
- (void)userContentController:(WKUserContentController *)userContentController didReceiveScriptMessage:(WKScriptMessage *)message {
    NSLog(@"WKWebView.messagename = %@==%@",message.name,message.body);
    if ([message.name caseInsensitiveCompare:@"callSendSuc"] == NSOrderedSame) {
        NSLog(@"js交互保存图片");
        if ([message.body isEqual:@"saveImg"]) {
            //保存照片
             [self saveRQImg];
        }else if ([message.body isEqualToString:@"backCZ"]){
            //跳转充值页面
            RechargeViewController *VC = [[RechargeViewController alloc]init];
            //    VC.titleStr = name;
            [[MXBADelegate sharedAppDelegate] pushViewController:VC animated:YES];
        }
    }
}
#pragma mark - 保存图片
-(void)saveRQImg{
    UIImage * SeatView = [HGDQQRCodeView screenShotFormView:self.WKWebView];
    [[PHPhotoLibrary sharedPhotoLibrary]performChanges:^{
        [PHAssetChangeRequest creationRequestForAssetFromImage:SeatView];
    } completionHandler:^(BOOL success, NSError * _Nullable error) {
        if (error) {
            DLog(@"%@",@"保存失败");
            dispatch_async(dispatch_get_main_queue(), ^{
                 [EasyTextView showErrorText:@"保存失败！"];
            });
        } else {
            DLog(@"%@",@"保存成功");
            dispatch_async(dispatch_get_main_queue(), ^{
                [EasyTextView showSuccessText:@"已保存到相册！"];
            });
        }
    }];
}
// 页面开始加载时调用
- (void)webView:(WKWebView *)webView didStartProvisionalNavigation:(WKNavigation *)navigation{
    NSLog(@"页面开始加载时调用");
}
// 当内容开始返回时调用
- (void)webView:(WKWebView *)webView didCommitNavigation:(WKNavigation *)navigation{
     NSLog(@"当内容开始返回时调用");
}
// 页面加载完成之后调用
- (void)webView:(WKWebView *)webView didFinishNavigation:(WKNavigation *)navigation{
    NSLog(@"页面加载完成之后调用");
}
// 页面加载失败时调用
- (void)webView:(WKWebView *)webView didFailProvisionalNavigation:(WKNavigation *)navigation{
     NSLog(@"页面加载失败时调用");
}
- (void)webView:(WKWebView *)webView didReceiveAuthenticationChallenge:(NSURLAuthenticationChallenge *)challenge completionHandler:(void (^)(NSURLSessionAuthChallengeDisposition disposition, NSURLCredential *credential))completionHandler {
    if ([challenge.protectionSpace.authenticationMethod isEqualToString:NSURLAuthenticationMethodServerTrust]) {
        
        if ([challenge previousFailureCount] == 0) {
            
            NSURLCredential *credential = [NSURLCredential credentialForTrust:challenge.protectionSpace.serverTrust];
            
            completionHandler(NSURLSessionAuthChallengeUseCredential, credential);
            
        } else {
            
            completionHandler(NSURLSessionAuthChallengeCancelAuthenticationChallenge, nil);
            
        }
        
    } else {
        
        completionHandler(NSURLSessionAuthChallengeCancelAuthenticationChallenge, nil);
        
    }
}

// 观察者
-(void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary<NSKeyValueChangeKey,id> *)change context:(void *)context{
    if ([keyPath isEqualToString:@"estimatedProgress"]) {
        self.progresslayer.opacity = 1;
        float floatNum = [[change objectForKey:@"new"] floatValue];
        self.progresslayer.frame = CGRectMake(0, 0, _window_width*floatNum, 2);
        if (floatNum == 1) {
            __weak __typeof(self)weakSelf = self;
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                weakSelf.progresslayer.opacity = 0;
            });
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.8 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                weakSelf.progresslayer.frame = CGRectMake(0, 0, 0, 3);
            });
        }
    }else if ([keyPath isEqualToString:@"title"]){//网页title
        if (object == self.WKWebView){
            self.titleL.text = self.WKWebView.title;
        }else{
            [super observeValueForKeyPath:keyPath ofObject:object change:change context:context];
        }
    }else{
        [super observeValueForKeyPath:keyPath ofObject:object change:change context:context];
    }
}
- (void)webView:(WKWebView *)webView decidePolicyForNavigationAction:(WKNavigationAction *)navigationAction decisionHandler:(void (^)(WKNavigationActionPolicy))decisionHandler{
    
    NSString *url = navigationAction.request.URL.absoluteString;
    if (navigationAction.targetFrame.isMainFrame) {
        DLog(@"target is main ... %@",url);
        if (navigationAction.sourceFrame.mainFrame) {
            DLog(@"source is main...%@",url);
            //是原始url 放行
            if ([_urls isEqualToString:url]) {
                decisionHandler(WKNavigationActionPolicyAllow);
                DLog(@"放行bbbbbbbbbbbbbbbbb...%@",url);
                return;
            }
            if ([url hasPrefix:@"copy://"]) {
                NSString *results = [url substringFromIndex:7];
                UIPasteboard *paste = [UIPasteboard generalPasteboard];
                paste.string = results;
                [MBProgressHUD showError:YZMsg(@"复制成功")];
                decisionHandler(WKNavigationActionPolicyCancel);
                
                return;
            }
             if ([url containsString:@"phonelive://pay"]) {
                 RechargeViewController *coins = [[RechargeViewController alloc]init];
                 [self.navigationController pushViewController:coins animated:YES];
                 decisionHandler(WKNavigationActionPolicyCancel);
                
                return;
            }
            
        } else {
            DLog(@"source is not main...%@",url);
        }
    } else {
        DLog(@"target is not main ... %@",url);
    }
    decisionHandler(WKNavigationActionPolicyAllow);
    DLog(@"在发送请求之前：%@",navigationAction.request.URL.absoluteString);
}


-(void)dealloc{
    DLog(@"WKWebView dealloc------------");
    [self.WKWebView removeObserver:self forKeyPath:@"estimatedProgress"];
    [self.WKWebView removeObserver:self forKeyPath:@"title"];

}
- (void)doReturn{
    if (_isGuide) {
        UIApplication *app =[UIApplication sharedApplication];
        AppDelegate *app2 = (AppDelegate *)app.delegate;
        UINavigationController *nav;
        if ([Config getOwnID]) {
            nav = [[UINavigationController alloc]initWithRootViewController:[[ZYTabBarController alloc]init]];
        }else{
            nav = [[UINavigationController alloc]initWithRootViewController:[[PhoneLoginVC alloc]init]];
        }
        app2.window.rootViewController = nav;

    }else{
        if ([_WKWebView canGoBack]) {
            [_WKWebView goBack];
        }else{
            if ([self.isvip isEqualToString:@"9988"]) {
                [YBToolClass postFLNetworkWithUrl:@"video.getvipstatus" andParameter:@{@"uid":[Config getOwnID]} success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
                    NSLog(@"info===%@",info);
                    NSDictionary * dicinfo = info;
                    NSString * isVip = [dicinfo objectForKey:@"is_vip"];
                    LiveUser *userInfo = [Config myProfile];
                    userInfo.isVIp = isVip;
                    [Config updateProfile:userInfo];
                    [self.navigationController popViewControllerAnimated:YES];
                    [self dismissViewControllerAnimated:YES completion:nil];
                      if (self.wkwebBlock) {
                          self.wkwebBlock();
                      }
                } fail:^{
                    
                }];
            }else{
               [self.navigationController popViewControllerAnimated:YES];
               [self dismissViewControllerAnimated:YES completion:nil];

            }
           
        }
    }
}
//分享
- (void)rightBtnClick{
//    if (!shareImage) {
//        [MBProgressHUD showMessage:@""];
//        [YBToolClass postNetworkWithUrl:@"Agent.getCode" andParameter:nil success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
//            if (code == 0) {
//
//                /*
//                 (
//                 {
//                     code = KWUMC2;
//                     href = "http://zb.brdfqs.cn/Portal/index/scanqr";
//                     qr = "http://zb.brdfqs.cn/upload/qr/4390df0e83797d9098728537419a7d79.png";
//                 }
//                 **/
//                NSDictionary *infoDic = [info firstObject];
//                shareImgView *shareV = [[NSBundle mainBundle] loadNibNamed:@"shareImgView" owner:nil options:nil].lastObject;
//                shareV.iconImgV.image = [PublicObj getAppIcon];
//                shareV.appNameL.text = [[[NSBundle mainBundle] infoDictionary] valueForKey:@"CFBundleDisplayName"];
//                UIImage *img = [UIImage imageWithData:[NSData dataWithContentsOfURL:[NSURL URLWithString:[Config getavatarThumb]]]];
//                shareV.userIcon.image = img;
//                shareV.userIconSmall.image = img;
//                shareV.userNameL.text = [Config getOwnNicename];
//                shareV.userIDL.text = [NSString stringWithFormat:@"ID:%@",[Config getOwnID]];
//                shareV.codeImgV.image = [self creatCodeImage:minstr([infoDic valueForKey:@"href"])];
//                shareV.invitationL.text = minstr([infoDic valueForKey:@"code"]);
//                [shareV layoutIfNeeded];
//                shareImage = [self getImage:shareV];
//                [self showShareView];
//            }else{
//                [MBProgressHUD hideHUD];
//                [MBProgressHUD showError:msg];
//            }
//        } fail:^{
//            [MBProgressHUD hideHUD];
//        }];
//    }else{
        [self showShareView];
//    }
}
- (void)showShareView{
    [MBProgressHUD hideHUD];
    shareView  = (NewShareView *)[[[NSBundle mainBundle] loadNibNamed:@"NewShareView" owner:nil options:nil] lastObject];
    shareView.frame = CGRectMake(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT);
    shareView.otherView.hidden = NO;
    [[UIApplication sharedApplication].keyWindow addSubview:shareView];
   
    
}
- (UIImage *)creatCodeImage:(NSString *)url{
    //创建过滤器
    CIFilter *filter = [CIFilter filterWithName:@"CIQRCodeGenerator"];
    //过滤器恢复默认
    [filter setDefaults];
    //将NSString格式转化成NSData格式
    NSData *data = [url dataUsingEncoding:NSUTF8StringEncoding allowLossyConversion:YES];
    [filter setValue:data forKeyPath:@"inputMessage"];
    //获取二维码过滤器生成的二维码
    CIImage *image = [filter outputImage];
    return [self createNonInterpolatedUIImageFormCIImage:image withSize:190];//重绘二维码,使其显示清晰
    
}

- (UIImage *)createNonInterpolatedUIImageFormCIImage:(CIImage *)image withSize:(CGFloat) size
{
    CGRect extent = CGRectIntegral(image.extent);
    CGFloat scale = MIN(size/CGRectGetWidth(extent), size/CGRectGetHeight(extent));
    // 1.创建bitmap;
    size_t width = CGRectGetWidth(extent) * scale;
    size_t height = CGRectGetHeight(extent) * scale;
    CGColorSpaceRef cs = CGColorSpaceCreateDeviceGray();
    CGContextRef bitmapRef = CGBitmapContextCreate(nil, width, height, 8, 0, cs, (CGBitmapInfo)kCGImageAlphaNone);
    CIContext *context = [CIContext contextWithOptions:nil];
    CGImageRef bitmapImage = [context createCGImage:image fromRect:extent];
    CGContextSetInterpolationQuality(bitmapRef, kCGInterpolationNone);
    CGContextScaleCTM(bitmapRef, scale, scale);
    CGContextDrawImage(bitmapRef, extent, bitmapImage);
    // 2.保存bitmap到图片
    CGImageRef scaledImage = CGBitmapContextCreateImage(bitmapRef);
    CGContextRelease(bitmapRef);
    CGImageRelease(bitmapImage);
    return [UIImage imageWithCGImage:scaledImage];
}
- (UIImage *)getImage:(UIView *)shareView

{
    
    UIGraphicsBeginImageContextWithOptions(CGSizeMake(shareView.frame.size.width,shareView.frame.size.height ), NO, 0.0); //currentView 当前的view  创建一个基于位图的图形上下文并指定大小为
    
    [shareView.layer renderInContext:UIGraphicsGetCurrentContext()];
    //      renderInContext呈现接受者及其子范围到指定的上下文
    
    UIImage *viewImage = UIGraphicsGetImageFromCurrentImageContext();//返回一个基于当前图形上下文的图片
    
    UIGraphicsEndImageContext();//移除栈顶的基于当前位图的图形上下文
    
    //     UIImageWriteToSavedPhotosAlbum(viewImage, nil, nil, nil);//然后将该图片保存到图片图
    
    return viewImage;
    
}

@end
