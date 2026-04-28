#import "fenXiangView.h"
#import "UIView+SDAutoLayout.h"
@implementation fenXiangView
{
    NSMutableArray *picNameArray;
    NSMutableArray *buttonArray;

    UIView *whiteView;
}
- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        self.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:0.3];
        buttonArray = [NSMutableArray array];
        picNameArray = [[common share_type] mutableCopy];
        [picNameArray addObject:@"copy"];
        int page;
        if (picNameArray.count % 4 == 0) {
            page = (int)picNameArray.count/4;
        }else{
            page = (int)picNameArray.count/4+1;
        }
        CGFloat btnWidth = _window_width*14/75;
        whiteView = [[UIView alloc]initWithFrame:CGRectMake(50, 150, _window_width-100, 400)];
        whiteView.layer.cornerRadius = 10;
        whiteView.backgroundColor = [UIColor whiteColor];
        [self addSubview:whiteView];
        
        UIButton *hidBtn = [UIButton buttonWithType:0];
        hidBtn.frame = CGRectMake(0, 0, _window_width, _window_height-(whiteView.height));
        [hidBtn addTarget:self action:@selector(doHide) forControlEvents:UIControlEventTouchUpInside];
        [self addSubview:hidBtn];
        
        CGFloat speace = _window_width/75*19/5;
        UILabel *label = [[UILabel alloc]initWithFrame:CGRectMake(90, 0, 100, 40)];
        label.text = YZMsg(@"分享");
        label.font = [UIFont systemFontOfSize:18];
        label.textAlignment = NSTextAlignmentCenter;
        label.textColor = [UIColor blackColor];
        
        [whiteView addSubview:label];
        UIButton *closeBtn = [UIButton new];
               [whiteView addSubview:closeBtn];
               closeBtn.sd_layout
               .topSpaceToView(whiteView, 0)
               .rightSpaceToView(whiteView, 10)
               .heightIs(40)
               .widthIs(40);
               closeBtn.userInteractionEnabled=YES;
        [closeBtn setImage:MTGetImage(@"close") forState:0];
        [closeBtn addTarget:self action:@selector(close) forControlEvents:UIControlEventTouchUpInside];
        UIButton *copyBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        copyBtn.frame = CGRectMake(20, 40, _window_width-145, 280);

        copyBtn.userInteractionEnabled=YES;
        [copyBtn setImage:MTGetImage(@"girl") forState:0];
       
            UIButton *button = [UIButton buttonWithType:UIButtonTypeCustom];
            button.frame = CGRectMake(20,330,70,70);
            [button setImage:[UIImage imageNamed:[NSString stringWithFormat:@"girl"]] forState:0];
        button.userInteractionEnabled=YES;
        
            [button addTarget:self action:@selector(doSomething:) forControlEvents:UIControlEventTouchUpInside];
          [whiteView addSubview:copyBtn];
            [whiteView addSubview:button];

            [buttonArray addObject:button];
        UILabel *lb = [UILabel new];
      
        lb.frame = CGRectMake(100, 280, 200, 170);
        lb.text = @"邀请码BR7S7 \n若扫码无法打开请在浏览器输入一下网址\nhttp://kaixin-show";
        lb.font = SYS_Font(14);
        lb.textColor = [UIColor blackColor];
        UIButton *sureBtn = [[UIButton alloc]init];
        sureBtn.frame = CGRectMake(50, 420, 200, 40);
        [sureBtn setTitle:@"保存" forState:0];
        [sureBtn setTitleColor:[UIColor whiteColor] forState:0];
        sureBtn.titleLabel.font = SYS_Font(17);
        sureBtn.layer.cornerRadius=20;
        [whiteView addSubview:sureBtn];
        sureBtn.backgroundColor = [UIColor redColor];
        [whiteView addSubview:lb];
           
        [UIView animateWithDuration:0.3 animations:^{
            whiteView.y = _window_height-(whiteView.height+200);
        }];
    }
    return self;
}
-(void)doSomething:(UIButton *)sender{
    DLog(@"分享到%@",picNameArray[sender.tag-3000]);
    NSDictionary *dic = [NSDictionary dictionaryWithObject:picNameArray[sender.tag-3000] forKey:@"fenxiang"];
    [self FenXiang:dic];
    sender.userInteractionEnabled = NO;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(3.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        sender.userInteractionEnabled = YES;
    });
}
-(void)FenXiang:(NSDictionary *)dic{
    NSString *fenxiang = [dic valueForKey:@"fenxiang"];
    if ([fenxiang isEqual:@"qzone"]) {
        [self simplyShare:SSDKPlatformSubTypeQZone];
    }
    else if([fenxiang isEqual:@"qq"])
    {
        [self simplyShare:SSDKPlatformSubTypeQQFriend];
    }
    else if([fenxiang isEqual:@"wx"])
    {
        [self simplyShare:SSDKPlatformSubTypeWechatSession];
    }
    else if([fenxiang isEqual:@"wchat"])
    {
        [self simplyShare:SSDKPlatformSubTypeWechatTimeline];
    }
    else if([fenxiang isEqual:@"facebook"])
    {
        [self simplyShare:SSDKPlatformTypeFacebook];
    }
    else if([fenxiang isEqual:@"twitter"])
    {
        [self simplyShare:SSDKPlatformTypeTwitter];
    }else if([fenxiang isEqual:@"copy"])
    {
        NSString *copyStr;
        if ([_zhuboDic valueForKey:@"fans"]) {
            copyStr = [NSString stringWithFormat:@"%@/Appapi/home/index?touid=%@",h5url,[self.zhuboDic valueForKey:@"id"]];
        }else{
            copyStr = [[common wx_siteurl] stringByAppendingFormat:@"%@",[self.zhuboDic valueForKey:@"uid"]];
        }
        UIPasteboard *paste = [UIPasteboard generalPasteboard];
        paste.string = copyStr;
        [MBProgressHUD showError:YZMsg(@"复制成功")];

    }
}
- (void)simplyShare:(int)SSDKPlatformType
{
    /**
     * 在简单分享中，只要设置共有分享参数即可分享到任意的社交平台
     **/
    int SSDKContentType = SSDKContentTypeAuto;
    NSURL *ParamsURL;
    if(SSDKPlatformType == SSDKPlatformTypeSinaWeibo)
    {
        SSDKContentType = SSDKContentTypeImage;
    }
    else if((SSDKPlatformType == SSDKPlatformSubTypeWechatSession || SSDKPlatformType == SSDKPlatformSubTypeWechatTimeline))
    {
        //拼装分享地址
        NSString *strFullUrl = [[common wx_siteurl] stringByAppendingFormat:@"%@",[self.zhuboDic valueForKey:@"uid"]];
        ParamsURL = [NSURL URLWithString:strFullUrl];
    }
    else{//app_ios
        ParamsURL = [NSURL URLWithString:[common app_ios]];
    }
    NSMutableDictionary *shareParams = [NSMutableDictionary dictionary];

    if ([_zhuboDic valueForKey:@"fans"]) {
        NSDictionary *infoDictionary = [[NSBundle mainBundle] infoDictionary];
        ParamsURL = [NSURL URLWithString:[NSString stringWithFormat:@"%@/Appapi/home/index?touid=%@",h5url,[self.zhuboDic valueForKey:@"id"]]];

        //创建分享参数
        [shareParams SSDKSetupShareParamsByText:[NSString stringWithFormat:@"TA%@%@%@",YZMsg(@"有"),minstr([_zhuboDic valueForKey:@"fans"]),YZMsg(@"粉丝，快来围观呀!")]
                                         images:[self.zhuboDic valueForKey:@"avatar_thumb"]
                                            url:ParamsURL
                                          title:[NSString stringWithFormat:@"“%@“%@%@～%@～",minstr([_zhuboDic valueForKey:@"user_nicename"]),YZMsg(@"也在"),[infoDictionary objectForKey:@"CFBundleDisplayName"],YZMsg(@"点击查看TA的故事")]
                                           type:SSDKContentType];
        
    }else if ([minstr([_zhuboDic valueForKey:@"id"]) isEqual:@"fenxiao"]) {
        [shareParams SSDKSetupShareParamsByText:nil
                                         images:[_zhuboDic valueForKey:@"image"]
                                            url:nil
                                          title:nil
                                           type:SSDKContentTypeImage];
        

    }
    else{
        //创建分享参数
        [shareParams SSDKSetupShareParamsByText:[NSString stringWithFormat:@"%@%@",[self.zhuboDic valueForKey:@"user_nicename"],[common share_des]]
                                         images:[self.zhuboDic valueForKey:@"avatar_thumb"]
                                            url:ParamsURL
                                          title:[common share_title]
                                           type:SSDKContentType];
        

    }
    //进行分享
    [ShareSDK share:SSDKPlatformType
         parameters:shareParams
     onStateChanged:^(SSDKResponseState state, NSDictionary *userData, SSDKContentEntity *contentEntity, NSError *error) {
         switch (state) {
             case SSDKResponseStateSuccess:
             {
                 [MBProgressHUD showError:YZMsg(@"分享成功")];
                 break;
             }
             case SSDKResponseStateFail:
             {
                 [MBProgressHUD showError:YZMsg(@"分享失败")];
                 break;
             }
             case SSDKResponseStateCancel:
             {
                 break;
             }
             default:
                 break;
         }
     }];
}
-(void)GetDIc:(NSDictionary *)dic{
    self.zhuboDic = dic;
    if ([minstr([_zhuboDic valueForKey:@"id"]) isEqual:@"fenxiao"]) {
        if (buttonArray.count > 0) {
            UIButton *btn = [buttonArray lastObject];
            btn.hidden = YES;
        }
    }
}
- (void)doHide{
    [UIView animateWithDuration:0.3 animations:^{
        whiteView.y = _window_height;
        
    } completion:^(BOOL finished) {
        self.hidden = YES;
    }];
}
- (void)show{
    self.hidden = NO;
    [UIView animateWithDuration:0.3 animations:^{
//        whiteView.y = _window_height-(whiteView.height);
         whiteView.y = _window_height/2-(whiteView.height/2);
    }];
}

@end
