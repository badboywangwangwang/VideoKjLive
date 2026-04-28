//
//  ZYTabBarController.m
//  tabbar增加弹出bar
//
//  Created by tarena on 16/7/2.
//  Copyright © 2016年 张永强. All rights reserved.
//
#import "ZYTabBarController.h"
#import "ZYTabBar.h"
#import "Livebroadcast.h"
#import "homepageController.h"
#import "YBUserInfoViewController.h"
#import "NearVC.h"
#import "RankVC.h"
#import "myInfoEdit.h"
#import "LivePlay.h"
#import "live&VideoSelectView.h"
#import "TCVideoRecordViewController.h"
#import "MessageListVC.h"
//#import <MHBeautySDK/MHSDK.h>
#import <Lottie/LOTAnimationView.h>
#import "TCVideoPublishController.h"
//#import "sproutCommon.h"
#import "DynamicPageController.h"
#import "NewXibUserViewController.h"
#import "PhoneLoginVC.h"
#import "AppDelegate.h"
#import "TestGameViewController.h"//测试页面
#import "AlbumVideoVC.h"
#import "TZImagePickerController.h"
#import "TCVideoPublishController.h"
#import "GameClassificationViewController.h"//游戏分类
@interface ZYTabBarController ()<ZYTabBarDelegate,UIAlertViewDelegate,liveVideoDelegate>
{
    UIAlertController *alertupdate;
    NSString *type_val;//
    NSString *livetype;//
    UIAlertController *md5AlertController;
    NSDictionary *playDic;
    homepageController *homePage;
    TestGameViewController * textPage;
    DynamicPageController *dynamicPage;
    live_VideoSelectView *selectView;
    NSString *_sdkType;//0-金山  1-腾讯

}
@property(nonatomic,strong)NSString *Build;
@property (nonatomic,strong) NSArray *imgParr;
@property (nonatomic,strong) LOTAnimationView *animation;

@property (nonatomic,assign) NSInteger  indexFlag;　//记录上一次点击tabbar，使用时，记得先在init或viewDidLoad里 初始化 = 0

@end
@implementation ZYTabBarController
-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    self.navigationController.navigationBarHidden = YES;
}
- (void)viewDidLoad {
    [super viewDidLoad];
  
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(aaaa:) name:@"jinruzhibojiantongzhi" object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(bbbb:) name:@"system_notification" object:nil];

    [self buildUpdate];//检查更新
    [self getGameList];//获取游戏列表
    [self getmyVip];
    //设置子视图
    [self setUpAllChildVc];
    [self configureMXtabbar];
#pragma mark - 拓幻美颜
    NSString* key = @"1567b0fc9cb6453f8fc47cc80a17bfdd";
    [TiSDK init:key CallBack:^(InitStatus initStatus) {
        [[NSNotificationCenter defaultCenter] postNotificationName:@"TiSDKInitStatusNotification" object:nil];
    }];
    
}

-(void)logoutUser{
    [YBToolClass postNetworkWithUrl:@"Login.logout" andParameter:nil success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
           if (code == 0) {
               [JMSGUser logout:^(id resultObject, NSError *error) {
                   if (!error) {
                       DLog(@"极光IM退出登录成功");
                   } else {
                       DLog(@"极光IM退出登录失败");
                   }
               }];
               
               [Config clearProfile];
               UIApplication *app =[UIApplication sharedApplication];
               AppDelegate *app2 = (AppDelegate*)app.delegate;
               PhoneLoginVC *login = [[PhoneLoginVC alloc]init];
               UINavigationController *nav = [[UINavigationController alloc]initWithRootViewController:login];
               app2.window.rootViewController = nav;

           }else{
               [MBProgressHUD showError:msg];
           }
       } fail:^{
           
       }];
}
- (void)configureMXtabbar {
    ZYTabBar *zytabbar = [ZYTabBar new];
    zytabbar.delegate = self;
    zytabbar.backgroundColor = [UIColor whiteColor];
     if (@available(iOS 10.0, *)) {
         [zytabbar setTintColor:[UIColor blackColor]];
         zytabbar.unselectedItemTintColor = [UIColor blackColor];
     }else{
         NSMutableDictionary *textAttrs = [NSMutableDictionary dictionary];
         textAttrs[NSFontAttributeName] = [UIFont systemFontOfSize:11];
         textAttrs[NSForegroundColorAttributeName] = [UIColor blackColor];
         
         // 选中时字体颜色和选中图片颜色一致
         NSMutableDictionary *selectedTextAttrs = [NSMutableDictionary dictionary];
         selectedTextAttrs[NSFontAttributeName] = textAttrs[NSFontAttributeName];
         selectedTextAttrs[NSForegroundColorAttributeName] = [UIColor blackColor];
         
         // 通过appearance统一设置所有UITabBarItem的文字属性样式
         UITabBarItem *item = [UITabBarItem appearance];
         [item setTitleTextAttributes:textAttrs forState:UIControlStateNormal];
         [item setTitleTextAttributes:selectedTextAttrs forState:UIControlStateSelected];
    }
    [self setValue:zytabbar forKeyPath:@"tabBar"];
    self.view.backgroundColor = [UIColor groupTableViewBackgroundColor];
}
#pragma mark  在这里更换 左右tabbar的image
- (void)setUpAllChildVc {
    //首页
    if (!homePage) {
        homePage = [[homepageController alloc]init];
    }
    //测试
    if (!textPage) {
        textPage = [[TestGameViewController alloc]init];
    }
    //附近
    if (!dynamicPage) {
        dynamicPage = [[DynamicPageController alloc]init];
    }
//    NearVC *nVC = [[NearVC alloc]init];
    //排行
//    RankVC *rVC = [[RankVC alloc]init];
    GameClassificationViewController * GameV= [[GameClassificationViewController alloc]init];
    
    //我的
    NewXibUserViewController *userInfo = [[NewXibUserViewController alloc]initWithNibName:@"NewXibUserViewController" bundle:nil];
    
    [self setUpOneChildVcWithVc:homePage Image:@"zn_home1" selectedImage:@"zn_home" title:YZMsg(@"首页")];
//     [self setUpOneChildVcWithVc:textPage Image:@"zn_home1" selectedImage:@"zn_home" title:YZMsg(@"首页")];
    [self setUpOneChildVcWithVc:dynamicPage Image:@"zn_dongtai1" selectedImage:@"zn_dongtai" title:YZMsg(@"约炮")];
    [self setUpOneChildVcWithVc:GameV Image:@"gameclass1" selectedImage:@"gameclass" title:YZMsg(@"游戏")];
    [self setUpOneChildVcWithVc:userInfo Image:@"zn_wode1" selectedImage:@"zn_wode" title:YZMsg(YZMsg(@"我的"))];
}
#pragma mark - 初始化设置tabBar上面单个按钮的方法
/**
 *  @author li bo, 16/05/10
 *
 *  设置单个tabBarButton
 *
 *  @param Vc            每一个按钮对应的控制器
 *  @param image         每一个按钮对应的普通状态下图片
 *  @param selectedImage 每一个按钮对应的选中状态下的图片
 *  @param title         每一个按钮对应的标题
 */
- (void)setUpOneChildVcWithVc:(UIViewController *)Vc Image:(NSString *)image selectedImage:(NSString *)selectedImage title:(NSString *)title
{
    UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:Vc];
    UIImage *myImage = [UIImage imageNamed:image];
    myImage = [myImage imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal];
    //tabBarItem，是系统提供模型，专门负责tabbar上按钮的文字以及图片展示
    Vc.tabBarItem.image = myImage;
    UIImage *mySelectedImage = [UIImage imageNamed:selectedImage];
    mySelectedImage = [mySelectedImage imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal];
    Vc.tabBarItem.selectedImage = mySelectedImage;
    Vc.tabBarItem.title = title;
    [Vc.tabBarItem setTitlePositionAdjustment:UIOffsetMake(0, -7)];
    [Vc.tabBarItem setImageInsets:UIEdgeInsetsMake(-5, 0, 5, 0)];
    [Vc.tabBarItem setTitleTextAttributes:[NSDictionary dictionaryWithObjectsAndKeys:
    [UIFont systemFontOfSize:11], NSFontAttributeName,RGB(41, 41, 41),NSForegroundColorAttributeName, nil]
                        forState:UIControlStateNormal];
    [Vc.tabBarItem setTitleTextAttributes:[NSDictionary dictionaryWithObjectsAndKeys:
    [UIFont systemFontOfSize:11], NSFontAttributeName,normalColors,NSForegroundColorAttributeName, nil]
                        forState:UIControlStateSelected];
    [self addChildViewController:nav];
}
#pragma mark -点击开始直播
- (void)pathButton:(MXtabbar *)MXtabbar clickItemButtonAtIndex:(NSUInteger)itemButtonIndex {
    if (selectView) {
        [selectView removeFromSuperview];
        selectView = nil;
    }
    /*
    selectView = [[live_VideoSelectView alloc]init];
    selectView.delegate = self;
    [self.view addSubview:selectView];
//    TCVideoPublishController *start = [[TCVideoPublishController alloc]init];
//    [[MXBADelegate sharedAppDelegate] pushViewController:start animated:YES];
     */
    
    
    NSString * str = [NSString stringWithFormat:@"%@", [Config myProfile].iszb];
    if ([str intValue]==1) {
        selectView = [[live_VideoSelectView alloc]init];
        selectView.delegate = self;
        [self.view addSubview:selectView];
    }else{
      //没有开播权限
      [self clickLive:NO];
    }

}
-(void)buildUpdate{
    AFHTTPSessionManager *session = [AFHTTPSessionManager manager];
    [session POST:[NSString stringWithFormat:@"%@?service=Home.getConfig",purl] parameters:nil progress:^(NSProgress * _Nonnull uploadProgress) {
        
    } success:^(NSURLSessionDataTask * _Nonnull task, id  _Nullable responseObject) {
        NSNumber *number = [responseObject valueForKey:@"ret"] ;
        if([number isEqualToNumber:[NSNumber numberWithInt:200]])
        {
            NSArray *data = [responseObject valueForKey:@"data"];
            int code = [minstr([data valueForKey:@"code"]) intValue];
            NSArray *info = [data valueForKey:@"info"];
            if (code == 0) {
                NSDictionary *subdic = [info firstObject];
                NSString * wx_siteurl = [subdic objectForKey:@"wx_siteurl"];
                NSUserDefaults *userDefaults = [NSUserDefaults standardUserDefaults];
                [userDefaults setObject:wx_siteurl forKey:@"wx_siteurl"];
                [userDefaults synchronize];
                if (![subdic isEqual:[NSNull null]]) {
                    //梦颜参数不为空有梦颜
                    if (![PublicObj checkNull:minstr([subdic valueForKey:@"sprout_key_ios"])]) {
                        [common saveIsTXfiter:@"0"];
                        DLog(@"ssssssss:%@",[YBToolClass decrypt:minstr([subdic valueForKey:@"sprout_key_ios"])]);
                    }else {
                        [common saveIsTXfiter:@"1"];
                    }
                    NSDictionary *infoDictionary = [[NSBundle mainBundle] infoDictionary];
                    NSString *ios_shelves = [NSString stringWithFormat:@"%@",[subdic valueForKey:@"ios_shelves"]];
                    //ios_shelves 为上架版本号，与本地一致则为上架版本,需要隐藏一些东西
                    NSNumber *app_build = [infoDictionary objectForKey:@"CFBundleVersion"];//本地 build
                    NSString *build = [NSString stringWithFormat:@"%@",app_build];
                    if (![ios_shelves isEqual:build]) {
                        NSString *ipa_des = [NSString stringWithFormat:@"%@",[subdic valueForKey:@"ipa_des"]];
                        NSNumber *build = [subdic valueForKey:@"ipa_ver"];//远程
                        NSComparisonResult r = [app_build compare:build];
                        _Build =[NSString stringWithFormat:@"%@",[subdic valueForKey:@"ipa_url"]];
                        BOOL isqiangzhi = [minstr([subdic valueForKey:@"isup"]) intValue];
                        if (r == NSOrderedAscending || r == NSOrderedDescending) {//可改为if(r == -1L)
                            alertupdate = [UIAlertController alertControllerWithTitle:YZMsg(@"提示") message:minstr(ipa_des) preferredStyle:UIAlertControllerStyleAlert];
                            UIAlertAction *cancleAction = [UIAlertAction actionWithTitle:YZMsg(@"使用旧版") style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
                                
                            }];
                            if (!isqiangzhi) {
                                [alertupdate addAction:cancleAction];
                            }
                            UIAlertAction *sureAction = [UIAlertAction actionWithTitle:YZMsg(@"前往更新") style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
                                [[UIApplication sharedApplication] openURL:[NSURL URLWithString:_Build]];
                                if (isqiangzhi) {
                                    [self presentViewController:alertupdate animated:YES completion:nil];
                                }
                            }];
                            [sureAction setValue:normalColors forKey:@"_titleTextColor"];
                            [alertupdate addAction:sureAction];
                            [self presentViewController:alertupdate animated:YES completion:nil];

                        }
                    }
                    else{
                        
                        
                    }
                    NSString *maintain_switch = [NSString stringWithFormat:@"%@",[subdic valueForKey:@"maintain_switch"]];
                    NSString *maintain_tips = [NSString stringWithFormat:@"%@",[subdic valueForKey:@"maintain_tips"]];
                    if ([maintain_switch isEqual:@"1"]) {
                        UIAlertView *alertMaintain = [[UIAlertView alloc]initWithTitle:YZMsg(@"维护信息") message:maintain_tips delegate:self cancelButtonTitle:@"确认" otherButtonTitles:nil, nil];
                        [alertMaintain show];
                    }
                    liveCommon *commons = [[liveCommon alloc]initWithDic:subdic];
                    [common saveProfile:commons];
                    dispatch_queue_t queue =  dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0);
                    dispatch_async(queue, ^{
                        [self downloadAllLevelImage:[subdic valueForKey:@"level"]];
                    });

                    //接口请求完成发送通知
                    [[NSNotificationCenter defaultCenter] postNotificationName:@"home.getconfig" object:nil];
                }

            }

        }
    } failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {
        
    }];
}
-(void)getmyVip{
    [YBToolClass postFLNetworkWithUrl:@"video.getvipstatus" andParameter:@{@"uid":[Config getOwnID]} success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        NSLog(@"info===%@",info);
        NSDictionary * dicinfo = info;
        NSString * isVip = [dicinfo objectForKey:@"is_vip"];
        LiveUser *userInfo = [Config myProfile];
        userInfo.isVIp = isVip;
        [Config updateProfile:userInfo];
    } fail:^{
        
    }];
}

#pragma mark - 获取游戏
-(void)getGameList{
    [YBToolClass postH5NetworkWithUrl:@"Api/game/livegame" andParameter:@{} success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        NSDictionary * dataSoutDic =  info;
        NSLog(@"dataSout = %@",dataSoutDic);
        NSArray * GameList = [dataSoutDic objectForKey:@"info"];
        [Config saveGameList:dataSoutDic];
    } fail:^(NSError * _Nonnull err){
        
    }];
}
-(void)alertView:(UIAlertView *)alertView clickedButtonAtIndex:(NSInteger)buttonIndex{
        if (buttonIndex == 0) {
            
            return;
        }
        else{
            
            
        }
}
- (void)aaaa:(NSNotification *)noti{
    [self.navigationController popToRootViewControllerAnimated:YES];
    [self setSelectedIndex:0];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [homePage moveToControllerAtIndex:0 animated:YES];
    });
    
//    playDic = [noti object];
//    [self checklive:minstr([playDic valueForKey:@"stream"]) andliveuid:minstr([playDic valueForKey:@"uid"])];
}
- (void)bbbb:(NSNotification *)noti{
    for (UIViewController *tempVc in self.navigationController.viewControllers) {
        if ([tempVc isKindOfClass:[MessageListVC class]]) {
            return;
        }
    }
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        MessageListVC *vc = [[MessageListVC alloc]init];
        UINavigationController *navi = [[UINavigationController alloc]initWithRootViewController:vc];
        [self presentViewController:navi animated:YES completion:nil];
    });

}
#pragma mark ================ 检查房间类型 ===============
-(void)checklive:(NSString *)stream andliveuid:(NSString *)liveuid{
    
    NSString *url = [purl stringByAppendingFormat:@"?service=Live.checkLive"];
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:[NSURL URLWithString:url]];
    request.timeoutInterval = 5.0;
    request.HTTPMethod = @"post";
    NSString *param = [NSString stringWithFormat:@"uid=%@&token=%@&liveuid=%@&stream=%@",[Config getOwnID],[Config getOwnToken],liveuid,stream];
    request.HTTPBody = [param dataUsingEncoding:NSUTF8StringEncoding];
    NSURLResponse *response;
    NSError *error;
    NSData *backData = [NSURLConnection sendSynchronousRequest:request returningResponse:&response error:&error];
    if (error) {
        [MBProgressHUD showError:@"无网络"];
    }
    else{
        
        
        NSDictionary *dic = [NSJSONSerialization JSONObjectWithData:backData options:NSJSONReadingMutableContainers error:nil];
        NSNumber *number = [dic valueForKey:@"ret"];
        
        if([number isEqualToNumber:[NSNumber numberWithInt:200]])
        {
            NSArray *data = [dic valueForKey:@"data"];
            NSString *code = [NSString stringWithFormat:@"%@",[data valueForKey:@"code"]];
            if([code isEqual:@"0"])
            {
                NSDictionary *info = [[data valueForKey:@"info"] firstObject];
                NSString *type = [NSString stringWithFormat:@"%@",[info valueForKey:@"type"]];
                
                type_val =  [NSString stringWithFormat:@"%@",[info valueForKey:@"type_val"]];
                livetype =  [NSString stringWithFormat:@"%@",[info valueForKey:@"type"]];
                _sdkType = minstr([info valueForKey:@"live_sdk"]);
                if ([type isEqual:@"0"]) {
                    [self pushMovieVC];
                }
                else if ([type isEqual:@"1"]){
                    NSString *_MD5 = [NSString stringWithFormat:@"%@",[info valueForKey:@"type_msg"]];
                    //密码
                    md5AlertController = [UIAlertController alertControllerWithTitle:YZMsg(@"提示") message:YZMsg(@"该房间为密码房间") preferredStyle:UIAlertControllerStyleAlert];
                    //添加一个取消按钮
                    [md5AlertController addAction:[UIAlertAction actionWithTitle:YZMsg(@"取消") style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
                        [self.navigationController popViewControllerAnimated:YES];
                        [self dismissViewControllerAnimated:NO completion:nil];
                    }]];
                    
                    //在AlertView中添加一个输入框
                    [md5AlertController addTextFieldWithConfigurationHandler:^(UITextField * _Nonnull textField) {
                        
                        textField.placeholder = @"请输入密码";
                    }];
                    
                    //添加一个确定按钮 并获取AlertView中的第一个输入框 将其文本赋值给BUTTON的title
                    [md5AlertController addAction:[UIAlertAction actionWithTitle:YZMsg(@"确定") style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
                        UITextField *alertTextField = md5AlertController.textFields.firstObject;
                        //                        [self checkMD5WithText:envirnmentNameTextField.text andMD5:_MD5];
                        //输出 检查是否正确无误
                        DLog(@"你输入的文本%@",alertTextField.text);
                        if ([_MD5 isEqualToString:[self stringToMD5:alertTextField.text]]) {
                            [self pushMovieVC];
                        }else{
                            alertTextField.text = @"";
                            [MBProgressHUD showError:YZMsg(@"密码错误")];
                            [self presentViewController:md5AlertController animated:true completion:nil];
                            return ;
                        }
                        
                    }]];
                    
                    
                    //present出AlertView
                    [self presentViewController:md5AlertController animated:true completion:nil];
                    
                    
                }
                else if ([type isEqual:@"2"] || [type isEqual:@"3"]){
                    //收费
                    UIAlertController *alertContro = [UIAlertController alertControllerWithTitle:YZMsg(@"提示") message:minstr([info valueForKey:@"type_msg"]) preferredStyle:UIAlertControllerStyleAlert];
                    UIAlertAction *cancleAction = [UIAlertAction actionWithTitle:YZMsg(@"取消") style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
                        [self.navigationController popViewControllerAnimated:YES];
                        [self dismissViewControllerAnimated:NO completion:nil];
                        
                    }];
                    [alertContro addAction:cancleAction];
                    UIAlertAction *sureAction = [UIAlertAction actionWithTitle:YZMsg(@"确定") style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
                        [self doCoastRoomCharge];
                    }];
                    [alertContro addAction:sureAction];
                        [self presentViewController:alertContro animated:YES completion:nil];
                }
                
            }
            else{
                NSString *msg = [NSString stringWithFormat:@"%@",[data valueForKey:@"msg"]];
                [MBProgressHUD showError:msg];
            }
        }
        
    }
    
}
- (NSString *)stringToMD5:(NSString *)str
{
    
    //1.首先将字符串转换成UTF-8编码, 因为MD5加密是基于C语言的,所以要先把字符串转化成C语言的字符串
    const char *fooData = [str UTF8String];
    
    //2.然后创建一个字符串数组,接收MD5的值
    unsigned char result[CC_MD5_DIGEST_LENGTH];
    
    //3.计算MD5的值, 这是官方封装好的加密方法:把我们输入的字符串转换成16进制的32位数,然后存储到result中
    CC_MD5(fooData, (CC_LONG)strlen(fooData), result);
    /**
     第一个参数:要加密的字符串
     第二个参数: 获取要加密字符串的长度
     第三个参数: 接收结果的数组
     */
    
    //4.创建一个字符串保存加密结果
    NSMutableString *saveResult = [NSMutableString string];
    
    //5.从result 数组中获取加密结果并放到 saveResult中
    for (int i = 0; i < CC_MD5_DIGEST_LENGTH; i++) {
        [saveResult appendFormat:@"%02x", result[i]];
    }
    /*
     x表示十六进制，%02X  意思是不足两位将用0补齐，如果多余两位则不影响
     DLog("%02X", 0x888);  //888
     DLog("%02X", 0x4); //04
     */
    return saveResult;
}
//执行扣费
-(void)doCoastRoomCharge{
    [YBToolClass postNetworkWithUrl:@"Live.roomCharge" andParameter:@{@"liveuid":minstr([playDic valueForKey:@"uid"]),@"stream":minstr([playDic valueForKey:@"stream"])} success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        if(code == 0)
        {
            [self pushMovieVC];
            //计时扣费
            
        }
        else{
            [self.navigationController popViewControllerAnimated:YES];
            [self dismissViewControllerAnimated:NO completion:nil];
        }

    } fail:^{
        
    }];
   
}
-(void)pushMovieVC{
    
    moviePlay *player = [[moviePlay alloc]init];
    player.playDoc = playDic;
    player.type_val = type_val;
    player.livetype = livetype;
    player.sdkType = _sdkType;
    [[MXBADelegate sharedAppDelegate] pushViewController:player animated:YES];
}
-(void)tabBar:(UITabBar *)tabBar didSelectItem:(UITabBarItem *)item{
//    NSInteger index = [self.tabBar.items indexOfObject:item];
//    if (index != self.indexFlag) {
//        //执行动画
//        NSMutableArray *arry = [NSMutableArray array];
//        for (UIView *btn in self.tabBar.subviews) {
//            if ([btn isKindOfClass:NSClassFromString(@"UITabBarButton")]) {
//                [arry addObject:btn];
//            }
//        }
//
//        [self.animation removeFromSuperview];
//        UIView *tabbarbutton = arry[index];
//        for (UIView *view in tabbarbutton.subviews) {
//
//            if ([view isKindOfClass:NSClassFromString(@"UITabBarSwappableImageView")]) {
//
//                NSString * name = self.imgParr[index];
//                CGFloat scale = [[UIScreen mainScreen] scale];
//                name = 3.0 == scale ? [NSString stringWithFormat:@"%@@3x", name] : [NSString stringWithFormat:@"%@@2x", name];
//                LOTAnimationView *animation = [LOTAnimationView animationNamed:name];
//                animation.animationSpeed = 4;
//                [view addSubview:animation];
//                animation.bounds = CGRectMake(0, 0,view.bounds.size.width,view.bounds.size.width);
//                animation.center = CGPointMake(view.bounds.size.width/2, view.bounds.size.height/2);
//                [animation playWithCompletion:^(BOOL animationFinished) {
//                    // Do Something
//                }];
//                self.animation = animation;
//            }
//        }
    
        //添加动画
        //放大效果，并回到原位
//        CABasicAnimation *animation = [CABasicAnimation animationWithKeyPath:@"transform.scale"];
//        //速度控制函数，控制动画运行的节奏
//        animation.timingFunction = [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionEaseInEaseOut];
//        animation.duration = 0.2;       //执行时间
//        animation.repeatCount = 1;      //执行次数
//        animation.autoreverses = YES;    //完成动画后会回到执行动画之前的状态
//        animation.fromValue = [NSNumber numberWithFloat:0.9];   //初始伸缩倍数
//        animation.toValue = [NSNumber numberWithFloat:1.1];     //结束伸缩倍数
//
//        [[arry[index] layer] addAnimation:animation forKey:nil];
//        self.indexFlag = index;
//    }
}
- (void)downloadAllLevelImage:(NSArray *)arr{
    for (NSDictionary *dic in arr) {
        
        [[SDWebImageManager sharedManager] downloadImageWithURL:[NSURL URLWithString:minstr([dic valueForKey:@"thumb"])] options:0 progress:nil completed:^(UIImage *image, NSError *error, SDImageCacheType cacheType, BOOL finished, NSURL *imageURL) {
            
        }];
        
    }
}
#pragma mark ================ 视频直播选择视图代理 ===============
-(void)clickLive:(BOOL)islive{
    if (islive) {
        [YBToolClass postNetworkWithUrl:@"Live.getSDK" andParameter:nil success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
            if (code == 0) {
                NSDictionary *infoDic = [info firstObject];
                //0-金山 1-腾讯
                NSString *sdkType = minstr([infoDic valueForKey:@"live_sdk"]);
                NSString *isshop = minstr([infoDic valueForKey:@"isshop"]);
                
                Livebroadcast *start = [[Livebroadcast alloc]init];
                start.sdkType = sdkType;
                start.pushSettings = [infoDic valueForKey:@"ios"];
                start.isshop = isshop;
                [[MXBADelegate sharedAppDelegate] pushViewController:start animated:YES];
            }else{
                [MBProgressHUD showError:msg];
            }

        } fail:^{
            
        }];
        
    }else{
        LiveUser *userInfo = [Config myProfile];
        if ([userInfo.isVIp intValue]==1) {
            [YBToolClass postNetworkWithUrl:@"Video.getCon" andParameter:nil success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
                        if (code == 0) {
                            NSDictionary *infoDic = [info firstObject];
                            NSString *isshop = minstr([infoDic valueForKey:@"isshop"]);
                            [Config saveIsshop:isshop];
                            //拍摄视频
                            //相册选择视频
                            TZImagePickerController * imagePickerVc = [[TZImagePickerController alloc]initWithMaxImagesCount:1 columnNumber:4 delegate:nil];
                            __block TZImagePickerController *imagePickerVcBlock = imagePickerVc;
                                // 是否显示可选原图按钮
                                imagePickerVc.allowPickingOriginalPhoto = NO;
                                // 是否允许显示视频
                                imagePickerVc.allowPickingVideo = YES;
                                // 是否允许显示图片
                                imagePickerVc.allowPickingImage = NO;
                                // 是否允许预览视频
                                imagePickerVc.allowPreview = NO;
                                // 禁止自己dismiss
                                imagePickerVc.autoDismiss = NO;
                                //拍摄视频最大限制
                                imagePickerVc.videoMaximumDuration = 300;
                      
                                
                            imagePickerVc.showSelectBtn = YES;
                                [imagePickerVc setDidFinishPickingVideoHandle:^(UIImage *coverImage, id asset) {
                                    [MBProgressHUD showMessage:@"处理中……"];
                                   [[TZImageManager manager] getVideoOutputPathWithAsset:asset presetName:AVAssetExportPreset640x480 success:^(NSString *outputPath) {
                                       PHAsset * asse =  asset;
                                       NSLog(@"视频导出到本地完成,沙盒路径为:%@",outputPath);
                                       NSURL*videoUrl = [NSURL URLWithString:outputPath];
                                       AVURLAsset *avUrl = [AVURLAsset assetWithURL:videoUrl];
                                       CMTime time = [avUrl duration];
                                       int seconds = ceil(time.value/time.timescale);
                                       CGFloat videotime = asse.duration;
                                       NSLog(@"视频长度 === %f",asse.duration);
                                       [MBProgressHUD hideHUD];
                                       if (videotime>300) {
                                            [MBProgressHUD showError:@"视频长度不得超过5分钟！"];
                                            [imagePickerVcBlock dismissViewControllerAnimated:YES completion:nil];
            //                               //视频长度超过5分钟
            //                               [LEEAlert alert].config
            //                               .LeeTitle(@"提示")
            //                               .LeeContent(@"视频长度不得超过5分钟！")
            //                               .LeeAction(@"确定", ^{
            //
            //                               })
            //                               .LeeShow();
                                       }else{
                                           [imagePickerVcBlock dismissViewControllerAnimated:YES completion:nil];
                                              
                                            TCVideoPublishController* vc = [[TCVideoPublishController alloc] initWithPaths:outputPath videoCoverImage:coverImage videoWmkPath:outputPath videoWmkCoverImage:coverImage];
                                            vc.musicID = nil;
                                           [[MXBADelegate sharedAppDelegate] pushViewController:vc animated:YES];
                                       }
                                    
                                   } failure:^(NSString *errorMessage, NSError *error) {
                                       NSLog(@"视频导出失败:%@,error:%@",errorMessage, error);
                                   }];
                                   }];
                                imagePickerVc.modalPresentationStyle = UIModalPresentationFullScreen;
                                [self presentViewController:imagePickerVc animated:YES completion:nil];
                        }else{
                            [MBProgressHUD showError:msg];
                        }
                        
                    } fail:^{
                        
                    }];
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
    [self hideSelctView];
}


-(void)hideSelctView{
    [selectView removeFromSuperview];
    selectView = nil;
}
- (BOOL)prefersStatusBarHidden
{
    return NO;
}
-(NSArray *)imgParr
{
if (!_imgParr) {
    _imgParr =@[@"shouye",@"dongtai",@"paihang",@"wode"];
}
return _imgParr;
}

@end
