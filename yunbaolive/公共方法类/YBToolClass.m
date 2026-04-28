//
//  YBToolClass.m
//  yunbaolive
//
//  Created by Boom on 2018/9/19.
//  Copyright © 2018年 cat. All rights reserved.
//

#import "YBToolClass.h"
#import<CommonCrypto/CommonDigest.h>
#import "PhoneLoginVC.h"
#import "AppDelegate.h"
#import <WXApi.h>


@implementation YBToolClass
static YBToolClass* kSingleObject = nil;

/** 单例类方法 */
+ (instancetype)sharedInstance {
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        kSingleObject = [[super allocWithZone:NULL] init];
    });
    
    return kSingleObject;
}

// 重写创建对象空间的方法
+ (instancetype)allocWithZone:(struct _NSZone *)zone {
    // 直接调用单例的创建方法
    return [self sharedInstance];
}
/**
 网络请求
 
 @param url 请求的接口名：例：home.gethot
 @param parameter 参数的字典
 @param successBlock 成功的回调
 @param failBlock 失败的回调
 */
+ (void)postNetworkWithUrl:(NSString *)url andParameter:(id)parameter success:(networkSuccessBlock)successBlock fail:(networkFailBlock)failBlock{
    AFHTTPSessionManager *session = [AFHTTPSessionManager manager];
    session.requestSerializer.cachePolicy = NSURLRequestReloadIgnoringCacheData;
    NSString *requestUrl = [purl stringByAppendingFormat:@"/?service=%@",url];
//    NSString *requestUrl = [purl stringByAppendingFormat:@"/?service=%@&language=",url,[Config canshu]];
    
    requestUrl = [requestUrl stringByAddingPercentEscapesUsingEncoding:NSUTF8StringEncoding];
    NSMutableDictionary *pDic = [[NSMutableDictionary alloc]initWithObjectsAndKeys:minstr([Config getOwnID]),@"uid",minstr([Config getOwnToken]),@"token", nil];
    [pDic addEntriesFromDictionary:parameter];
    //  手动管理cookie
    AFHTTPRequestSerializer *requestSerialization = [AFHTTPRequestSerializer serializer];
    requestSerialization.timeoutInterval = 15;
    // 设置自动管理Cookies
    requestSerialization.HTTPShouldHandleCookies = YES;
    // 如果已有Cookie, 则把你的cookie符上
    NSString *cookie = [[NSUserDefaults standardUserDefaults] objectForKey:@"Set-Cookie"];
    if (cookie != nil) {
        [requestSerialization setValue:cookie forHTTPHeaderField:@"Set-Cookie"];
    }
    NSLog(@"cookie === %@",cookie);
    
    [session POST:requestUrl parameters:pDic
         progress:nil success:^(NSURLSessionDataTask *task, id responseObject) {
             NSNumber *number = [responseObject valueForKey:@"ret"] ;
        
             if([number isEqualToNumber:[NSNumber numberWithInt:200]])
             {
                 NSArray *data = [responseObject valueForKey:@"data"];
                 int code = [minstr([data valueForKey:@"code"]) intValue];
                 id info = [data valueForKey:@"info"];
                 successBlock(code, info,minstr([data valueForKey:@"msg"]));
                 if (code == 700) {
                     [[NSNotificationCenter defaultCenter] postNotificationName:@"denglushixiao" object:nil];
                     [MBProgressHUD showError:minstr([data valueForKey:@"msg"])];
                     dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                         [[YBToolClass sharedInstance] quitLogin];
                     });
                 }
                
             }else{
//                 [LEEAlert alert].config
//                  .LeeTitle(@"接口失败")
//                 .LeeContent(url)
//                 .LeeAction(@"确定", ^{
//
//                 })
//                 .LeeShow();
                 [MBProgressHUD showError:minstr([responseObject valueForKey:@"msg"])];
             }
             
         }
          failure:^(NSURLSessionDataTask *task, NSError *error)
     {
        NSLog(@"requestUrl=%@",requestUrl);
         failBlock();
         [MBProgressHUD hideHUD];
         [MBProgressHUD showError:@"网络请求失败"];

     }];
}
+ (void)postH5NetworkWithUrl:(NSString *)url andParameter:(id)parameter success:(networkSuccessBlock)successBlock fail:(networkFailBlock)failBlock{
    AFHTTPSessionManager *session = [AFHTTPSessionManager manager];
    session.requestSerializer.cachePolicy = NSURLRequestReloadIgnoringCacheData;
    NSString *requestUrl = [h5url stringByAppendingFormat:@"%@",url];
    NSLog(@"=====接口 === %@",requestUrl);
    [session POST:requestUrl parameters:parameter
         progress:nil success:^(NSURLSessionDataTask *task, id responseObject) {
             NSNumber *number = [responseObject valueForKey:@"code"] ;
            [MBProgressHUD hideHUD];
             if([number isEqualToNumber:[NSNumber numberWithInt:0]])
             {
                 NSArray *data = [responseObject valueForKey:@"data"];
                 int code = [minstr([data valueForKey:@"code"]) intValue];
                 successBlock(code, responseObject,minstr([data valueForKey:@"msg"]));
             }else{
                 NSArray *data = [responseObject valueForKey:@"data"];
                 int code = [minstr([data valueForKey:@"code"]) intValue];
                 successBlock(code, responseObject,minstr([data valueForKey:@"msg"]));
                 [MBProgressHUD showError:minstr([responseObject valueForKey:@"msg"])];
             }
             
         }
          failure:^(NSURLSessionDataTask *task, NSError *error)
     {
        NSLog(@"接口失败 === %@",url);
         failBlock(error);
         [MBProgressHUD hideHUD];
         [MBProgressHUD showError:@"网络请求失败"];

     }];
}

+(void)postFLNetworkWithUrl:(NSString *)url andParameter:(id)parameter success:(networkSuccessBlock)successBlock fail:(networkFailBlock)failBlock{
    AFHTTPSessionManager *session = [AFHTTPSessionManager manager];
       session.requestSerializer.cachePolicy = NSURLRequestReloadIgnoringCacheData;
    NSString *requestUrl = [FuliUrl stringByAppendingFormat:@"?service=%@",url];
    requestUrl = [requestUrl stringByAddingPercentEscapesUsingEncoding:NSUTF8StringEncoding];
    NSMutableDictionary *pDic = [[NSMutableDictionary alloc]initWithObjectsAndKeys:minstr([Config getOwnID]),@"uid",minstr([Config getOwnToken]),@"token", nil];
    AFHTTPRequestSerializer *requestSerialization = [AFHTTPRequestSerializer serializer];
    requestSerialization.timeoutInterval = 15;
    // 设置自动管理Cookies
    requestSerialization.HTTPShouldHandleCookies = YES;
    // 如果已有Cookie, 则把你的cookie符上
    NSString *cookie = [[NSUserDefaults standardUserDefaults] objectForKey:@"Set-Cookie"];
    if (cookie != nil) {
        [requestSerialization setValue:cookie forHTTPHeaderField:@"Set-Cookie"];
    }
     [session POST:requestUrl parameters:pDic
             progress:nil success:^(NSURLSessionDataTask *task, id responseObject) {
         NSNumber *number = [responseObject valueForKey:@"ret"] ;
         if([number isEqualToNumber:[NSNumber numberWithInt:200]])
         {
             NSArray *data = [responseObject valueForKey:@"data"];
             int code = [minstr([data valueForKey:@"code"]) intValue];
             id info = [data valueForKey:@"info"];
             successBlock(code, info,minstr([data valueForKey:@"msg"]));
             if (code == 700) {
                 [[NSNotificationCenter defaultCenter] postNotificationName:@"denglushixiao" object:nil];
                 [MBProgressHUD showError:minstr([data valueForKey:@"msg"])];
                 dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                     [[YBToolClass sharedInstance] quitLogin];
                 });
             }
         }else{
             [MBProgressHUD showError:minstr([responseObject valueForKey:@"msg"])];
         }
        }failure:^(NSURLSessionDataTask *task, NSError *error){
            failBlock();
            [MBProgressHUD hideHUD];
            [MBProgressHUD showError:@"网络请求失败"];
         }];
}


+ (void)postNetworkWithscreen{
    
   NSURL *ipURL = [NSURL URLWithString:@"http://pv.sohu.com/cityjson?ie=utf-8"];
   NSMutableString *ip = [NSMutableString stringWithContentsOfURL:ipURL encoding:NSUTF8StringEncoding error:nil];
   //判断返回字符串是否为所需数据
   if ([ip hasPrefix:@"var returnCitySN = "]) {
       //对字符串进行处理，然后进行json解析
       NSRange range = NSMakeRange(0, 19);
       [ip deleteCharactersInRange:range];
       NSString * nowIp =[ip substringToIndex:ip.length-1];
       //将字符串转换成二进制进行Json解析
       NSData * data = [nowIp dataUsingEncoding:NSUTF8StringEncoding];
       NSDictionary * dict = [NSJSONSerialization JSONObjectWithData:data options:NSJSONReadingMutableContainers error:nil];
       DLog(@"%@",dict);
    
       NSDictionary * parameter = @{@"uid":[Config getOwnID],@"pid":[dict objectForKey:@"cip"]};
    AFHTTPSessionManager *session = [AFHTTPSessionManager manager];
       session.requestSerializer.cachePolicy = NSURLRequestReloadIgnoringCacheData;
    NSString *requestUrl = [purl stringByAppendingFormat:@"/?service=%@",@"live.screen"];

    requestUrl = [requestUrl stringByAddingPercentEscapesUsingEncoding:NSUTF8StringEncoding];
    NSMutableDictionary *pDic = [[NSMutableDictionary alloc]initWithObjectsAndKeys:minstr([Config getOwnID]),@"uid",minstr([Config getOwnToken]),@"token", nil];
    [pDic addEntriesFromDictionary:parameter];
    

    [session POST:requestUrl parameters:pDic progress:nil success:^(NSURLSessionDataTask * _Nonnull task, id  _Nullable responseObject) {
        
    } failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {
        
    }];
   }
    
}



/**
 计算字符串宽度
 
 @param str 字符串
 @param font 字体
 @param height 高度
 @return 宽度
 */
- (CGFloat)widthOfString:(NSString *)str andFont:(UIFont *)font andHeight:(CGFloat)height{
    return [str boundingRectWithSize:CGSizeMake(CGFLOAT_MAX, height) options:NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading attributes:@{NSFontAttributeName:font} context:nil].size.width;
}

+ (CGFloat)widthOfString:(NSString *)str andFont:(UIFont *)font andHeight:(CGFloat)height{
    return [str boundingRectWithSize:CGSizeMake(CGFLOAT_MAX, height) options:NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading attributes:@{NSFontAttributeName:font} context:nil].size.width;
}
/**
 计算字符串的高度
 
 @param str 字符串
 @param font 字体
 @param width 宽度
 @return 高度
 */
- (CGFloat)heightOfString:(NSString *)str andFont:(UIFont *)font andWidth:(CGFloat)width{
    return [str boundingRectWithSize:CGSizeMake(width, CGFLOAT_MAX) options:NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading attributes:@{NSFontAttributeName:font} context:nil].size.height;
}

/**
 画一条线

 @param frame 线frame
 @param color 线的颜色
 @param view 父View
 */
- (void)lineViewWithFrame:(CGRect)frame andColor:(UIColor *)color andView:(UIView *)view{
    UIView *lineView = [[UIView alloc]initWithFrame:frame];
    lineView.backgroundColor = color;
    [view addSubview:lineView];
}
/**
 MD5加密
 
 @param input 要加密的字符串
 @return 加密好的字符串
 */

- (NSString *) md5:(NSString *) input {
    
    const char *cStr = [input UTF8String];
    
    unsigned char digest[CC_MD5_DIGEST_LENGTH];
    
    CC_MD5(cStr,strlen(cStr),digest); // This is the md5 call
    
    
    NSMutableString *output = [NSMutableString stringWithCapacity:CC_MD5_DIGEST_LENGTH * 2];
    
    
    for(int i = 0; i < CC_MD5_DIGEST_LENGTH; i++)
        
    [output appendFormat:@"%02x", digest[i]];
    
    
    return output;
    
}

-(int)compareDate:(NSString*)date01 withDate:(NSString*)date02{
    
    int ci;

    NSDateFormatter *df = [[NSDateFormatter alloc]init];

    [df setDateFormat:@"yyyy-MM-dd HH:mm"];

    NSDate *dt1 = [[NSDate alloc]init];

    NSDate *dt2 = [[NSDate alloc]init];

    dt1 = [df dateFromString:date01];

    dt2 = [df dateFromString:date02];

    NSComparisonResult result = [dt1 compare:dt2];

    switch (result)

    {

        //date02比date01大
        case NSOrderedAscending:
            ci = 1;
            break;
        //date02比date01小
        case NSOrderedDescending:
            ci = -1;
            break;
        //date02=date01
        case NSOrderedSame:
            ci = 0;
            break;
        default:
            DLog(@"erorr dates %@, %@", dt2, dt1);
            break;
     }

    return ci;

}

- (NSArray <NSTextCheckingResult *> *)machesWithPattern:(NSString *)pattern  andStr:(NSString *)str
{
    NSError *error = nil;
    NSRegularExpression *expression = [NSRegularExpression regularExpressionWithPattern:pattern options:0 error:&error];
    if (error)
    {
        DLog(@"正则表达式创建失败");
        return nil;
    }
    return [expression matchesInString:str options:0 range:NSMakeRange(0, str.length)];
}
/**
 设置视图左上圆角
 
 @param leftC 左上半径
 @param rightC 又上半径
 @param view 父视图
 @return layer
 */
- (CAShapeLayer *)setViewLeftTop:(CGFloat)leftC andRightTop:(CGFloat)rightC andView:(UIView *)view{
    UIBezierPath *maskPath = [UIBezierPath bezierPathWithRoundedRect:view.bounds byRoundingCorners:UIRectCornerTopLeft | UIRectCornerTopRight cornerRadii:CGSizeMake(leftC, rightC)];
    CAShapeLayer *maskLayer = [[CAShapeLayer alloc] init];
    maskLayer.frame = view.bounds;
    maskLayer.path = maskPath.CGPath;
    return maskLayer;
}

/**
 添加渐变色

 @param formColor 开始颜色
 @param endColor 结束颜色
 @param view 需要添加渐变色的view
 */
- (void)addGradientWithFromColor:(UIColor *)formColor andEndColor:(UIColor *)endColor andView:(UIView *)view{
    CAGradientLayer *gradient = [CAGradientLayer layer];
    //设置开始和结束位置(设置渐变的方向)
    gradient.startPoint = CGPointMake(0, 0);
    gradient.endPoint = CGPointMake(1, 0);
    gradient.frame =CGRectMake(0,0,view.width,view.height);
    gradient.colors = [NSArray arrayWithObjects:(id)formColor.CGColor,(id)endColor.CGColor,nil];
    [view.layer insertSublayer:gradient atIndex:0];
}
- (UIImage *)getLaunchImage{
    CGSize viewSize = [UIScreen mainScreen].bounds.size;
    
    //横屏请设置成 @"Landscape"
    
    NSString *viewOrientation = @"Portrait";
    
    NSString *launchImageName = nil;
    
    NSArray* imagesDict = [[[NSBundle mainBundle] infoDictionary] valueForKey:@"UILaunchImages"];
    
    for (NSDictionary* dict in imagesDict)
        
    {
            
    CGSize imageSize = CGSizeFromString(dict[@"UILaunchImageSize"]);
            
        if (CGSizeEqualToSize(imageSize, viewSize) && [viewOrientation isEqualToString:dict[@"UILaunchImageOrientation"]])
                
        {
                    
            launchImageName = dict[@"UILaunchImageName"];
                    
        }
            
    }
    
    UIImage * launchImage = [UIImage imageNamed:launchImageName];
    
    return launchImage;
}
//退出登录函数
-(void)quitLogin
{
    NSString *aliasStr = [NSString stringWithFormat:@"youke"];
    [JPUSHService setAlias:aliasStr callbackSelector:nil object:nil];
    [Config clearProfile];
    [JMSGUser logout:^(id resultObject, NSError *error) {
        if (!error) {
            //退出登录成功
        } else {
            //退出登录失败
        }
    }];
    UIApplication *app =[UIApplication sharedApplication];
    AppDelegate *app2 = (AppDelegate *)app.delegate;
    PhoneLoginVC *login = [[PhoneLoginVC alloc]init];
    UINavigationController *nav = [[UINavigationController alloc]initWithRootViewController:login];
    app2.window.rootViewController = nav;
}

+ (BOOL)isUrlString:(NSString *)string {

  NSString *emailRegex = @"[a-zA-z]+://.*";
  NSPredicate *emailTest = [NSPredicate predicateWithFormat:@"SELF MATCHES %@", emailRegex];
  return [emailTest evaluateWithObject:string];
}

+ (void)openWXMiniProgram:(NSString *)path{
    /*! @brief WXApi的成员函数，向微信终端程序注册第三方应用。
    *
    * 需要在每次启动第三方应用程序时调用。
    * @attention 请保证在主线程中调用此函数
    * @param appid 微信开发者ID
    * @param universalLink 微信开发者Universal Link
    * @return 成功返回YES，失败返回NO。
    */
    [WXApi registerApp:WechatAppId universalLink:WechatUniversalLink];
    
    /*! @brief WXLaunchMiniProgramReq对象, 可实现通过sdk拉起微信小程序
    *
    * @note 返回的WXLaunchMiniProgramReq对象是自动释放的
    */
    WXLaunchMiniProgramReq *launchMiniProgramReq = [WXLaunchMiniProgramReq object];
    //拉起的小程序的username（小程序的原始ID）
    launchMiniProgramReq.userName = WechatUsername;
    //拉起小程序页面的可带参路径，不填默认拉起小程序首页，对于小游戏，可以只传入 query 部分，来实现传参效果，如：传入 "?foo=bar"。
    launchMiniProgramReq.path = path;
    //拉起小程序的类型
    launchMiniProgramReq.miniProgramType = WXMiniProgramTypeRelease;
    [WXApi sendReq:launchMiniProgramReq completion:^(BOOL success) {
        DLog(@"拉起小程序结果=%d",success);
    }];
}
+ (NSString *)decrypt:(NSString *)code{
    NSString* str = @"3:1JiIk.G6D?j-XHs4z0EQaO/NLfbPMCweptBdg2T_9S7moFRyWv5AKZUhc=lxY8quVrn";
    NSInteger strl = str.length;
    
    NSInteger len = code.length;
    
    NSString* newCode = @"";
    for(int i = 0;i < len; i++){
        NSString *codeIteam = [code substringWithRange:NSMakeRange(i, 1)];
        
        for(int j = 0; j < strl; j++){
            NSString *strIteam = [str substringWithRange:NSMakeRange(j, 1)];
            if([strIteam isEqual:codeIteam]){
                if(j == 0){
                    newCode = [NSString stringWithFormat:@"%@%@",newCode,[str substringWithRange:NSMakeRange(strl - 1, 1)]];
                }else{
                    newCode = [NSString stringWithFormat:@"%@%@",newCode,[str substringWithRange:NSMakeRange(j-1, 1)]];
                }
            }
        }
    }
    return newCode;
}
+ (NSString *)sortString:(NSDictionary *)dic{
    
    //  2. 非数字型字符串（注意用compare比较要剔除空数据（nil））
    NSString *returnStr = @"";
    NSArray *charArray = [dic allKeys];
    
    NSStringCompareOptions comparisonOptions = NSCaseInsensitiveSearch;
    
    NSComparator sort = ^(NSString *obj1,NSString *obj2){
        
        NSRange range = NSMakeRange(0,obj1.length);
        
        return [obj1 compare:obj2 options:comparisonOptions range:range];
        
    };
    
    NSArray *resultArray2 = [charArray sortedArrayUsingComparator:sort];
    
    for (int i = 0; i < resultArray2.count; i++) {
        NSString *str = resultArray2[i];
        if (i != resultArray2.count - 1) {
            returnStr = [NSString stringWithFormat:@"%@%@=%@&",returnStr,str,minstr([dic valueForKey:str])];
        }else{
            returnStr = [NSString stringWithFormat:@"%@%@=%@&400d069a791d51ada8af3e6c2979bcd7",returnStr,str,minstr([dic valueForKey:str])];
        }
    }
    return [[self sharedInstance] md5:returnStr];
}

+(NSString *)stickerSortString:(NSDictionary *)dic{
    //  2. 非数字型字符串（注意用compare比较要剔除空数据（nil））
    NSString *returnStr = @"";
    NSArray *charArray = [dic allKeys];
    
    NSStringCompareOptions comparisonOptions = NSCaseInsensitiveSearch;
    
    NSComparator sort = ^(NSString *obj1,NSString *obj2){
        
        NSRange range = NSMakeRange(0,obj1.length);
        
        return [obj1 compare:obj2 options:comparisonOptions range:range];
        
    };
    
    NSArray *resultArray2 = [charArray sortedArrayUsingComparator:sort];
    
    for (int i = 0; i < resultArray2.count; i++) {
        NSString *str = resultArray2[i];
        if (i != resultArray2.count - 1) {
            returnStr = [NSString stringWithFormat:@"%@%@=%@&",returnStr,str,minstr([dic valueForKey:str])];
        }else{
//            returnStr = [NSString stringWithFormat:@"%@%@=%@&e42fda4353e962aebcf477c7def83c5b",returnStr,str,minstr([dic valueForKey:str])];  //[YBToolClass decrypt:minstr([subdic valueForKey:@"sprout_key_ios"])]
            returnStr = [NSString stringWithFormat:@"%@%@=%@&%@",returnStr,str,minstr([dic valueForKey:str]),[YBToolClass decrypt:[common sprout_key_ios]]];
        }
    }
    return [[self sharedInstance] md5:returnStr];

}

+ (NSString *)dynamicSortString:(NSDictionary *)dic{
    
    //  2. 非数字型字符串（注意用compare比较要剔除空数据（nil））
    NSString *returnStr = @"";
    NSArray *charArray = [dic allKeys];
    
    NSStringCompareOptions comparisonOptions = NSCaseInsensitiveSearch;
    
    NSComparator sort = ^(NSString *obj1,NSString *obj2){
        
        NSRange range = NSMakeRange(0,obj1.length);
        
        return [obj1 compare:obj2 options:comparisonOptions range:range];
        
    };
    
    NSArray *resultArray2 = [charArray sortedArrayUsingComparator:sort];
    
    for (int i = 0; i < resultArray2.count; i++) {
        NSString *str = resultArray2[i];
        if (i != resultArray2.count - 1) {
            returnStr = [NSString stringWithFormat:@"%@%@=%@&",returnStr,str,minstr([dic valueForKey:str])];
        }else{
            returnStr = [NSString stringWithFormat:@"%@%@=%@&76576076c1f5f657b634e966c8836a06",returnStr,str,minstr([dic valueForKey:str])];
        }
    }
    return [[self sharedInstance] md5:returnStr];
}

@end
