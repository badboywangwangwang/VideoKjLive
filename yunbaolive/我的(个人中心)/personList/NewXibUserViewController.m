//
//  NewXibUserViewController.m
//  yunbaolive
//
//  Created by mac on 2020/6/7.
//  Copyright © 2020 cat. All rights reserved.
//

#import "NewXibUserViewController.h"
#import "YBPersonTableViewModel.h"
#import "setView.h"
#import "common.h"
#import "YBUserInfoListTableViewCell.h"
#import "YBPersonTableViewCell.h"
#import "YBPersonTableViewModel.h"
#import "LiveNodeViewController.h"
#import "fansViewController.h"
#import "attrViewController.h"
#import "setView.h"
#import "myProfitVC.h"
#import "RechargeViewController.h"
#import "AppDelegate.h"
#import "PhoneLoginVC.h"
#import "mineVideoVC.h"
#import "RoomManagementVC.h"
#import "otherUserMsgVC.h"
#import "MessageListVC.h"
#import "shopDetailVC.h"
#import "KongjiangViewController.h"
#import "MineDynamicViewController.h"
#import "XibKFViewController.h"
#import "myInfoEdit.h"
#import "GameConversionViewController.h"
@interface NewXibUserViewController ()<UIScrollViewDelegate>
{
    NSArray *listArr;
    UIView *navi;
}
@property (nonatomic, assign, getter=isOpenPay) BOOL openPay;
@property(nonatomic,strong)NSDictionary *infoArray;//个人信息
@property (nonatomic, strong) YBPersonTableViewModel *model;
@property (nonatomic,strong)NSArray * titleArr;
@property (nonatomic,strong)NSArray * imgArr;
@end

@implementation NewXibUserViewController
-(void)getPersonInfo{
    [self.scrollView.mj_header state];
    NSDictionary *infoDictionary = [[NSBundle mainBundle] infoDictionary];
    NSNumber *app_build = [infoDictionary objectForKey:@"CFBundleVersion"];//本地 build
    //NSString *appCurVersion = [infoDictionary objectForKey:@"CFBundleShortVersionString"];version
    //DLog(@"当前应用软件版本:%@",appCurVersion);
    NSString *build = [NSString stringWithFormat:@"%@",app_build];
    //这个地方传版本号，做上架隐藏，只有版本号跟后台一致，才会隐藏部分上架限制功能，不会影响其他正常使用客户(后台位置：私密设置-基本设置 -IOS上架版本号)
    NSString *userBaseUrl = [NSString stringWithFormat:@"User.getBaseInfo&uid=%@&token=%@&version_ios=%@",[Config getOwnID],[Config getOwnToken],build];
    [YBToolClass postNetworkWithUrl:userBaseUrl andParameter:nil success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        if(code == 0)
        {
            [self.scrollView.mj_header endRefreshing];
            LiveUser *user = [Config myProfile];
            NSDictionary *infoDic = [info firstObject];
            self.infoArray = infoDic;
            user.user_nicename = minstr([infoDic valueForKey:@"user_nicename"]);
            user.sex = minstr([infoDic valueForKey:@"sex"]);
            user.level =minstr([infoDic valueForKey:@"level"]);
            user.avatar = minstr([infoDic valueForKey:@"avatar"]);
            user.city = minstr([infoDic valueForKey:@"city"]);
            user.level_anchor = minstr([infoDic valueForKey:@"level_anchor"]);
            user.iszb = minstr([infoDic valueForKey:@"iszb"]);
            user.wxcode = minstr([infoDic valueForKey:@"wxcode"]);
            user.isair = minstr([infoDic valueForKey:@"isair"]);
            [Config updateProfile:user];
            //保存靓号和vip信息
            NSDictionary *liang = [infoDic valueForKey:@"liang"];
            NSString *liangnum = minstr([liang valueForKey:@"name"]);
            NSDictionary *vip = [infoDic valueForKey:@"vip"];
            NSString *type = minstr([vip valueForKey:@"type"]);
            NSDictionary *subdic = [NSDictionary dictionaryWithObjects:@[type,liangnum] forKeys:@[@"vip_type",@"liang"]];
            [Config saveVipandliang:subdic];
            self->_model = [YBPersonTableViewModel modelWithDic:infoDic];
            NSArray *list = [infoDic valueForKey:@"list"];
            NSArray * onelist = [list firstObject];
            NSArray * twoList = list[1];
            NSArray * lastList = [list lastObject];
            NSMutableArray * newArr = [[NSMutableArray alloc]init];
            NSDictionary * kjdicss = @{@"id":@"396",@"thumb":@"",@"name":@"装备商城",@"href":@""};
            [newArr addObject:kjdicss];
            for (int i=0; i<onelist.count; i++) {
                [newArr addObject:onelist[i]];
            }
            for (int i=0; i<twoList.count; i++) {
                [newArr addObject:twoList[i]];
            }
            NSString * KFurl = [[NSString alloc]init];
            for (NSDictionary * dic in lastList) {
                NSString * kfName = [dic objectForKey:@"name"];
                if ([kfName rangeOfString:@"客服"].location != NSNotFound) {
                    KFurl = [dic objectForKey:@"href"];
                }
            }
            NSDictionary * kjdic = @{@"id":@"394",@"thumb":@"",@"name":@"空降",@"href":@""};
            [newArr addObject:kjdic];
            NSDictionary * kfDic =@{@"id":@"395",@"thumb":@"",@"name":@"客服",@"href":KFurl};
            [newArr addObject: kfDic];
            self->listArr = [newArr mutableCopy];
            [common savepersoncontroller:self->listArr];//保存在本地，防止没网的时候不显示
//            [self.tableView reloadData];
            [self createBommviewUI];
        }
        else{
            self->listArr = [NSArray arrayWithArray:[common getpersonc]];
            dispatch_async(dispatch_get_main_queue(), ^{
//                [self.tableView reloadData];
                [self createBommviewUI];
            });
        }

    } fail:^{
        self->listArr = [NSArray arrayWithArray:[common getpersonc]];
        dispatch_async(dispatch_get_main_queue(), ^{
//            [self.tableView reloadData];
            [self createBommviewUI];
        });

    }];
}
-(void)viewDidLayoutSubviews{
    self.scrollView.contentSize =  CGSizeMake(0, self.scrBoomView.height);
   self.scrollView.showsVerticalScrollIndicator=FALSE;//垂直滚动条
    self.scrollView.alwaysBounceVertical = FALSE; //垂直方向
   [self.scrollView mas_updateConstraints:^(MASConstraintMaker *make) {
       make.bottom.mas_equalTo(-kHomeAreaHeight-10);
   }];
}
- (void)scrollViewDidScroll:(UIScrollView *)scrollView
{
//    scrollView.bounces = (scrollView.contentOffset.y <= 0) ? NO : YES;
    if (scrollView.contentOffset.x>0) {
      [scrollView setContentOffset:CGPointMake(0, scrollView.contentOffset.y) animated:NO];
    }else if (scrollView.contentOffset.x<0){
        [scrollView setContentOffset:CGPointMake(0, scrollView.contentOffset.y) animated:NO];
    }
}

-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:YES];
   
    self.navigationController.navigationBar.hidden = YES;
    self.navigationController.interactivePopGestureRecognizer.delegate = nil;
    [self getPersonInfo];
    [self getvipstatus];
    self.iconimg.userInteractionEnabled = YES;
    UITapGestureRecognizer *singleTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(handleSingleTap:)];
    [self.iconimg addGestureRecognizer:singleTap];
}
-(void)getvipstatus{
    //video.getvipstatus&uid=37189
    self.shopVIp.hidden = YES;
    self.showVip.hidden = YES;
    [YBToolClass postFLNetworkWithUrl:@"video.getvipstatus" andParameter:@{@"uid":[Config getOwnID]} success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        NSLog(@"info===%@",info);
        NSDictionary * dicinfo = info;
        NSString * isVip = [dicinfo objectForKey:@"is_vip"];
        if ([isVip intValue]==0) {
            self.shopVIp.hidden= NO;
        }else{
            self.showVip.hidden = NO;
        }
        LiveUser *userInfo = [Config myProfile];
        userInfo.isVIp = isVip;
        [Config updateProfile:userInfo];
        //newmine_vip
        [self createBommviewUI];
    } fail:^{
        
    }];
}
#pragma mark - 头像点击
-(void)handleSingleTap:(UIGestureRecognizer *)gestureRecognizer{
myInfoEdit *info = [[myInfoEdit alloc]init];
    [[MXBADelegate sharedAppDelegate] pushViewController:info animated:YES];
}

-(void)creatNavi {
    navi = [[UIView alloc]initWithFrame:CGRectMake(0, 0, _window_width, 64+statusbarHeight)];
//    navi.backgroundColor = normalColors;
    UIImageView  * imgv = [[UIImageView alloc]init];
    imgv.frame = navi.frame;
    imgv.image =[UIImage imageNamed:@"zn我的_01"];
    imgv.contentMode =  UIViewContentModeScaleAspectFit;
    [navi addSubview:imgv];
    [self.view addSubview:navi];
    //标题
    UILabel *midLabel = [[UILabel alloc]initWithFrame:CGRectMake(60, 20+statusbarHeight, _window_width-120, 44)];
    midLabel.backgroundColor = [UIColor clearColor];
    midLabel.font = [UIFont boldSystemFontOfSize:18];
    midLabel.text = [Config getOwnNicename];
    midLabel.textAlignment = NSTextAlignmentCenter;
    midLabel.textColor = [UIColor whiteColor];
    [navi addSubview:midLabel];
    navi.alpha = 0;
    
}

- (void)viewDidLoad {
    [super viewDidLoad];
    if (iPhoneX) {
        
    }else{
        self.scrollView.contentInset = UIEdgeInsetsMake(-IS_IPHONE_SB_H, 0, 0, 0);
    }
     listArr = [NSArray arrayWithArray:[common getpersonc]];
     [self creatNavi];
     [self getPersonInfo];
    self.scrollView.mj_header = [MJRefreshNormalHeader headerWithRefreshingTarget:self refreshingAction:@selector(getPersonInfo)];
//    self.view.backgroundColor = [UIColor redColor];
    UIImageView  *imagev = [[UIImageView alloc]initWithFrame:CGRectMake(0, 0, SCREEN_WIDTH, 200)];
    imagev.image = [UIImage imageNamed:@"zn我的_01"];
    [self.scrollView addSubview:imagev];
    [self.scrollView sendSubviewToBack:imagev];
    self.scrollView.delegate = self;
    // Do any additional setup after loading the view from its nib.
    self.upView.layer.masksToBounds = YES;
    self.upView.layer.cornerRadius =8;
    self.bommView.layer.masksToBounds = YES;
    self.bommView.layer.cornerRadius = 5;
    self.iconimg.layer.masksToBounds = YES;
    self.iconimg.layer.cornerRadius = self.iconimg.height/2;
    self.fensiLab.userInteractionEnabled=YES;
    
    [self.mesbtn layoutButtonWithImageStyle:ZJButtonImageStyleTop imageTitleToSpace:10];
    [self.moneybtn layoutButtonWithImageStyle:ZJButtonImageStyleTop imageTitleToSpace:10];
    [self.mxBtn layoutButtonWithImageStyle:ZJButtonImageStyleTop imageTitleToSpace:10];
    [self.scBtn layoutButtonWithImageStyle:ZJButtonImageStyleTop imageTitleToSpace:10];
    self.mesbtn.contentHorizontalAlignment = UIControlContentHorizontalAlignmentCenter;
    self.moneybtn.contentHorizontalAlignment = UIControlContentHorizontalAlignmentCenter;
    self.mxBtn.contentHorizontalAlignment = UIControlContentHorizontalAlignmentCenter;
    self.scBtn.contentHorizontalAlignment = UIControlContentHorizontalAlignmentCenter;
    UITapGestureRecognizer *labelTapGestureRecognizer = [[UITapGestureRecognizer alloc]initWithTarget:self action:@selector(fensiTouchUpInside)];
    [self.fensiLab addGestureRecognizer:labelTapGestureRecognizer];
    self.guanzhuLab.userInteractionEnabled=YES;
       UITapGestureRecognizer *labelTapGestureRecognizer1 = [[UITapGestureRecognizer alloc]initWithTarget:self action:@selector(guanzhuTouchUpInside)];
       [self.guanzhuLab addGestureRecognizer:labelTapGestureRecognizer1];
    self.titleArr = @[@"额度转换",@"我的视频",@"我的动态",@"我的收益",@"我的等级",@"我的认证",@"我的小店",@"房间管理",@"装备中心",@"家族中心",@"家族驻地",@"邀请奖励"];
//    [self createBommviewUI];
}
-(void)createBommviewUI{
    
    [self.iconimg sd_setImageWithURL:[NSURL URLWithString:self.model.avatar]];
    NSDictionary *levelDic = [common getUserLevelMessage:[Config getLevel]];
    [self.lvIMg sd_setImageWithURL:[NSURL URLWithString:minstr([levelDic valueForKey:@"thumb"])]];
    //2.初始化富文本对象
    NSMutableAttributedString *attributedString = [[NSMutableAttributedString alloc] initWithString:[NSString stringWithFormat:@"%@ ",self.model.user_nicename]?:@""];
    //3.初始化NSTextAttachment对象
    NSTextAttachment *attchment = [[NSTextAttachment alloc]init];
    attchment.bounds = CGRectMake(0, 2, 13, 13);//设置frame
    attchment.image = [UIImage imageNamed:@"release_homework"];//设置图片
    if ([[Config getSex] isEqual:@"1"]) {
        attchment.image=[UIImage imageNamed:@"sex_man"];
    }
    else{
        attchment.image=[UIImage imageNamed:@"sex_woman"];
    }
    NSAttributedString *string = [NSAttributedString attributedStringWithAttachment:(NSTextAttachment *)(attchment)];
      [attributedString appendAttributedString:string];   //添加到尾部
     
    NSTextAttachment *attchment2 = [[NSTextAttachment alloc]init];
    attchment2.bounds = CGRectMake(4, 2, 13, 13);//设置frame
//    attchment2.image = [UIImage imageNamed:@"release_homework"];//设置图片
    LiveUser *userInfo = [Config myProfile];
    //newmine_vip
    if ([userInfo.isVIp intValue]==1) {
        attchment2.image=[UIImage imageNamed:@"newmine_vip"];
        NSAttributedString *vipstring = [NSAttributedString attributedStringWithAttachment:(NSTextAttachment *)(attchment2)];
        [attributedString appendAttributedString:vipstring];
    }else{ }
    //4.创建带有图片的富文本
  
     self.nameLab.attributedText = attributedString;
    
    NSMutableAttributedString *idattributedString = [[NSMutableAttributedString alloc] initWithString:[NSString stringWithFormat:@"ID:%@",self.model.ID]];
   NSTextAttachment *idattchment = [[NSTextAttachment alloc]init];
      idattchment.bounds = CGRectMake(10, 0, 11, 11);//设置frame
      idattchment.image = [UIImage imageNamed:@"个人复制"];//设置图片
    NSAttributedString *idstring = [NSAttributedString attributedStringWithAttachment:(NSTextAttachment *)(idattchment)];
    [idattributedString appendAttributedString:idstring];   //添加到尾部
    
//    self.uidLab.text = [NSString stringWithFormat:@"ID:%@",self.model.ID];
    self.uidLab.attributedText = idattributedString;
    UITapGestureRecognizer *labelTapGestureRecognizer = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(labelClick)];
    [self.uidLab addGestureRecognizer:labelTapGestureRecognizer];
    self.uidLab.userInteractionEnabled = YES;

    self.fensiLab.text = [NSString stringWithFormat:@"粉丝：%@",self.model.fans];
    self.guanzhuLab.text = [NSString stringWithFormat:@"关注：%@",self.model.follows];
    [self.bommView removeAllSubViews];
    for (NSInteger i = 0; i<listArr.count; i++) {
        [self showImageView:self.bommView withImageIndex:i];
    }
    
    float testNumber1 = listArr.count/4;
    int result = (int)ceilf(testNumber1);
    if (result<4) {
        [self.bommView mas_updateConstraints:^(MASConstraintMaker *make) {
            make.height.offset((80 *result)+(result*10));
        }];
//        [self.scrBoomView mas_updateConstraints:^(MASConstraintMaker *make) {
//            make.height.offset(self.scrBoomView.height-100);
//            make.width.mas_equalTo(self.view.mas_width);
//        }];
    }
//     self.scrollView.contentSize =  CGSizeMake(0, self.scrBoomView.height);
}
-(void)labelClick{
    UIPasteboard *paste = [UIPasteboard generalPasteboard];
    paste.string = self.model.ID;
    [MBProgressHUD showSuccess:YZMsg(@"复制成功")];
}
- (void)showImageView:(UIView *)bgView withImageIndex:(NSInteger)index{
    
    int numb = ceil(listArr.count /4.0);

    //一行的列数
    NSInteger cols = 4;
    //图片大小
    NSInteger imageW = (SCREEN_WIDTH-30)/4-5;
//    NSInteger imageH = (bgView.height/4)-5;
NSInteger imageH = 80;
    //每一列的间距
    CGFloat colMargin = 5;
    //图片所在列
    NSInteger col = index % cols;
    //图片所在行
    NSInteger row = index / cols;
    CGFloat shopX = col * (imageW +colMargin);
    CGFloat shopY = row * (imageH + colMargin)+5;
    NSDictionary * ddic = listArr[index];
    NSString * namestr = [ddic objectForKey:@"name"];
    UIButton * btn = [[UIButton alloc]init];
    btn.frame = CGRectMake(shopX, shopY, imageW, imageH);
    NSArray * namestrArr = [namestr componentsSeparatedByString:@"（"];
    if (namestrArr.count>=1) {
        namestr = [namestrArr firstObject];
    }
    [btn setTitle:[NSString stringWithFormat:@"%@",namestr] forState:UIControlStateNormal];
    btn.titleLabel.textAlignment = NSTextAlignmentCenter;
    btn.titleLabel.font = [UIFont systemFontOfSize:13];
    [btn setTitleColor:[UIColor lightGrayColor] forState:UIControlStateNormal];
    [btn setImage:[UIImage imageNamed:[NSString stringWithFormat:@"%@",namestr]] forState:UIControlStateNormal];
    btn.tag =  970+index;
    [self changeButtonType:btn];
//    [btn layoutButtonWithImageStyle:ZJButtonImageStyleTop imageTitleToSpace:10];
    [btn addTarget:self action:@selector(boomBtnClick:) forControlEvents:UIControlEventTouchUpInside];
    [bgView addSubview:btn];
    
    
}
//图片在上，文字在下
- (void)changeButtonType:(UIButton *)button {
 //使图片和文字水平居中显示
    button.contentHorizontalAlignment = UIControlContentHorizontalAlignmentCenter;
    
    //文字距离上边框的距离增加imageView的高度，距离左边框减少imageView的宽度，距离下边框和右边框距离不变
    [button setTitleEdgeInsets:UIEdgeInsetsMake(button.imageView.frame.size.height + 20 ,-button.imageView.frame.size.width, 0.0,0.0)];
    
    //图片距离右边框距离减少图片的宽度，其它不边
    [button setImageEdgeInsets:UIEdgeInsetsMake(-button.titleLabel.bounds.size.height,(button.frame.size.width-button.imageView.bounds.size.width)/2.0,0.0,(button.frame.size.width-button.imageView.bounds.size.width)/2.0)];
    
}

- (void)changeButtonTypeONe:(UIButton *)button {
    CGSize titltSize = button.titleLabel.intrinsicContentSize;
    CGSize imageSize = button.imageView.bounds.size;
    CGFloat interVal = 5.0;
    button.imageEdgeInsets = UIEdgeInsetsMake(0, titltSize.width/2, titltSize.height+interVal, -titltSize.width/2);
    button.titleEdgeInsets = UIEdgeInsetsMake(imageSize.height+interVal, -imageSize.width, 0, 0);
}
- (void)changeButtonTypeZH:(UIButton *)button {
    CGSize titltSize = button.titleLabel.intrinsicContentSize;
    CGSize imageSize = button.imageView.bounds.size;
    CGFloat interVal = 5.0;
     [button setImageEdgeInsets:UIEdgeInsetsMake(-button.titleLabel.bounds.size.height,(button.frame.size.width-button.imageView.bounds.size.width)/2.0,0.0,(button.frame.size.width-button.imageView.bounds.size.width)/2.0)];
    button.titleEdgeInsets = UIEdgeInsetsMake(imageSize.height+interVal, -imageSize.width, 0, 0);
}
- (IBAction)seetBtnClick:(id)sender {
     [self SetUp:@"设置"];//设置
}
- (IBAction)buyVip:(id)sender {
    // 购买VIP
    NSString * webUrl = [NSString stringWithFormat:@"%@wap/funpay/buyvips?uid=%@&token=%@&mobile=%@",h5url,[Config getOwnID],[Config getOwnToken],[Config getphoneNubmer]];
    YBWebViewController *VC = [[YBWebViewController alloc]init];
    VC.titles =@"充值";
    VC.urls = webUrl;
    VC.itemID = @"1000";
    VC.isvip =@"9988";
    [[MXBADelegate sharedAppDelegate] pushViewController:VC animated:YES];
}

//粉丝
-(void)fensiTouchUpInside{
    [self pushFansList];
}
-(void)guanzhuTouchUpInside{
    [self pushAttentionList];
}

- (IBAction)messageClick:(id)sender {
//    [self pushViewControllerWithTitle:@"消息"];
    /*8-25 注释
    NSUserDefaults *userDefaults = [NSUserDefaults standardUserDefaults];
       NSString * wxsiteurl = [userDefaults objectForKey:@"wx_siteurl"];
       NSString * webUrl = [NSString stringWithFormat:@"%@wap/index/recharge?mobile=%@",wxsiteurl,[Config getphoneNubmer]];
       YBWebViewController *VC = [[YBWebViewController alloc]init];
       VC.titles =@"充值";
       VC.urls = webUrl;
       VC.itemID = @"1000";
       [[MXBADelegate sharedAppDelegate] pushViewController:VC animated:YES];
     */
    [self pushViewControllerWithTitle:@"充值"];
}

- (IBAction)mondyClick:(id)sender {
//    [self pushViewControllerWithTitle:@"钱包"];
    //http://kongjiang.yimingk11.cn/wap/index/recharge?mobile=18611369529
     [self Myearnings:@"钱包"];
   
}
- (IBAction)moneyListClick:(id)sender {
    [self pushViewControllerWithTitle:@"明细"];
    
}
- (IBAction)shoppingClick:(id)sender {
//    [self pushViewControllerWithTitle:@"商城"];
    //额度转换
    GameConversionViewController *gameConverView  = [[GameConversionViewController alloc]init];
    [[MXBADelegate sharedAppDelegate] pushViewController:gameConverView animated:YES];
}
//游戏报表
- (IBAction)gameList:(id)sender {
    //http://kongjiang.yimingk11.cn/wap/game/gamereport?mobile=15902908182    游戏报表
    YBWebViewController *VC = [[YBWebViewController alloc]init];
       VC.titles = @"游戏报表";
       VC.urls = [NSString stringWithFormat:@"%@wap/game/gamereport?mobile=%@",h5url,[Config getphoneNubmer]];
       VC.itemID = @"1000";
       [[MXBADelegate sharedAppDelegate] pushViewController:VC animated:YES];
}
//开将历史
- (IBAction)kaijianglishi:(id)sender {
    //http://kongjiang.yimingk11.cn/wap/game/gameliverecord    开奖历史
    YBWebViewController *VC = [[YBWebViewController alloc]init];
    VC.titles = @"开将历史";
    VC.urls = [NSString stringWithFormat:@"%@wap/game/gameliverecord",h5url];
    VC.itemID = @"1000";
    [[MXBADelegate sharedAppDelegate] pushViewController:VC animated:YES];
}



-(void)pushH5Webviewinfo:(NSDictionary *)subdic{
    NSString *url = minstr([subdic valueForKey:@"href"]);
    if (url.length >9) {
        YBWebViewController *VC = [[YBWebViewController alloc]init];
        VC.titles = minstr([subdic valueForKey:@"name"]);
        VC.urls = [self addurl:url];
        VC.itemID = minstr([subdic valueForKey:@"id"]);
        [[MXBADelegate sharedAppDelegate] pushViewController:VC animated:YES];
     }
}
//所有h5需要拼接uid和token
-(NSString *)addurl:(NSString *)url{
    return [url stringByAppendingFormat:@"&uid=%@&token=%@",[Config getOwnID],[Config getOwnToken]];
}
//我的收益
-(void)Myearnings:(NSString *)name{
    myProfitVC *VC = [[myProfitVC alloc]init];
    VC.titleStr = name;
    [[MXBADelegate sharedAppDelegate] pushViewController:VC animated:YES];
}
//我的机票
-(void)MyDiamonds:(NSString *)name{
    RechargeViewController *VC = [[RechargeViewController alloc]init];
//    VC.titleStr = name;
    [[MXBADelegate sharedAppDelegate] pushViewController:VC animated:YES];
}
////商城
//-(void)ShoppingMall{
//    market *VC = [[market alloc]init];
//    [[MXBADelegate sharedAppDelegate] pushViewController:VC animated:YES];
//}
////装备中心
//-(void)Myequipment{
//    equipment *VC = [[equipment alloc]init];
//    [[MXBADelegate sharedAppDelegate] pushViewController:VC animated:YES];
//}
//设置
-(void)SetUp:(NSString *)name{
    setView *VC = [[setView alloc]init];
    VC.titleStr = name;
    [[MXBADelegate sharedAppDelegate] pushViewController:VC animated:YES];
}
//我的视频
-(void)mineVideo:(NSString *)name{
    mineVideoVC *VC = [[mineVideoVC alloc]init];
    VC.titleStr = name;
    [[MXBADelegate sharedAppDelegate] pushViewController:VC animated:YES];
}
//房间管理
- (void)MineRoom{
    RoomManagementVC *VC = [[RoomManagementVC alloc]init];
    [[MXBADelegate sharedAppDelegate] pushViewController:VC animated:YES];
}
-(void)boomBtnClick:(UIButton * )btn {
     #warning 根据ID判断 进入 哪个页面（ID 不可随意更改（服务端，客户端））我的机票 商城 明细 不是服务端返回了
    NSInteger index = btn.tag-970;
//         if (indexPath.section > 0) {
            NSDictionary *subdic = listArr[index];
            int selectedid = [subdic[@"id"] intValue];//选项ID
            NSString *url = [NSString stringWithFormat:@"%@",[subdic valueForKey:@"href"]];
            NSString *name = minstr([subdic valueForKey:@"name"]);
            if (selectedid != 395 && selectedid !=8) {
                 if (url.length >9) {
                   
                   [self pushH5Webviewinfo:subdic];
               }
            }
           
//            else{
                /*
                 1我的收益  2 我的机票  4 在线商城 5 装备中心 13 个性设置  19 我的视频
                 其他页面 都是H5
                 */
                switch (selectedid) {
                    //原生页面无法动态添加
                    case 1:
                        [self Myearnings:name];//我的收益
                        break;
                    case 2:
                        [self MyDiamonds:name];//我的机票
                        break;
                    case 8:
                        [self pushYaoqingjiangliView];//邀请奖励
                        break;
    //                case 4:
    //                    [self ShoppingMall];//在线商城
    //                    break;
    //                case 5:
    //                    [self Myequipment];//装备中心
    //                    break;
                    case 13:
                        [self SetUp:name];//设置
                        break;
                    case 19:
                        [self mineVideo:name];//我的视频
                        break;
                    case 20:
                        [self MineRoom];//我的视频
                        break;
                    case 22:
                        [self doMineShop];//我的店铺
                        break;
                    case 23:
                        [self doMineDynamic:name];//我的动态
                        break;
                    case 394:
                        //空降
                        [self PushKongjiangList];
                        break;
                    case 396:
                        //装备商城
                        [self pushshangchengView];
                        break;
                    case 395:
                    {
                        
                        //客服
                        NSString * hrefUrul = [subdic objectForKey:@"href"];
                        [self pushKeFuViewContreor:hrefUrul];
//                        NSString * KFnumb = [self noRepeatRandomArrayWithMinNum:1 maxNum:5 count:1];
//                        NSString *NewWburl = [NSString stringWithFormat:@"%@?visiter_id=%@&visiter_name=%@&avatar=%@&business_id=1&groupid=0&special=3",[subdic objectForKey:@"href"],[Config getOwnID],[Config getOwnNicename],[Config getavatar]];
////                        LiveUser *userInfo = [Config myProfile];
//                       YBWebViewController *VC = [[YBWebViewController alloc]init];
//                       VC.titles = minstr([subdic valueForKey:@"name"]);
//                       VC.urls =NewWburl;
////                       VC.itemID = minstr([subdic valueForKey:@"id"]);
//                        VC.itemID = @"1000";
//                       [[MXBADelegate sharedAppDelegate] pushViewController:VC animated:YES];
                    }
                        break;
                        
                    default:
                        break;
                }
//            }

//        }
}
#pragma mark - 获取随机
- (NSString *)noRepeatRandomArrayWithMinNum:(NSInteger)min maxNum:(NSInteger )max count:(NSInteger)count{
    
    NSMutableSet *set = [NSMutableSet setWithCapacity:count];
    while (set.count < count) {
        NSInteger value = arc4random() % (max-min+1) + min;
        [set addObject:[NSNumber numberWithInteger:value]];
    }
    NSArray * arr = set.allObjects;
    NSString * str = [NSString stringWithFormat:@"%@",[arr firstObject]];
    return str;
}
-(void)PushKongjiangList{
    //空降页面
    KongjiangViewController * kjV = [[KongjiangViewController alloc]init];
    [[MXBADelegate sharedAppDelegate]pushViewController:kjV animated:YES];
    
}
#pragma mark - 客服页面
-(void)pushKeFuViewContreor:(NSString *)urlher{
    XibKFViewController * kVCV = [[XibKFViewController alloc]init];
    kVCV.hrefUrl = urlher;
     [[MXBADelegate sharedAppDelegate]pushViewController:kVCV animated:YES];
}
-(void)pushshangchengView{
    YBWebViewController *VC = [[YBWebViewController alloc]init];
    VC.titles = @"装备商城";
    VC.urls = [self addurl:[NSString stringWithFormat:@"%@/Appapi/Mall/index?",WebUrl]];
    VC.itemID = @"1000";
    [[MXBADelegate sharedAppDelegate] pushViewController:VC animated:YES];
}
-(void)pushYaoqingjiangliView{
    NSUserDefaults *userDefaults = [NSUserDefaults standardUserDefaults];
    NSString * weburl = [NSString stringWithFormat:@"%@/wap/agency/team_statistics?mobile=%@",[userDefaults objectForKey:@"wx_siteurl"],[Config getphoneNubmer]];
    YBWebViewController *VC = [[YBWebViewController alloc]init];
    VC.titles = @"邀请奖励";
    VC.urls = weburl;
    VC.itemID = @"1000";
    [[MXBADelegate sharedAppDelegate] pushViewController:VC animated:YES];
}
-(void)pushLiveNodeList{
    LiveNodeViewController *list = [[LiveNodeViewController alloc]init];
    [[MXBADelegate sharedAppDelegate] pushViewController:list animated:YES];
}
-(void)pushFansList{
    fansViewController *fans = [[fansViewController alloc]init];
    fans.fensiUid = [Config getOwnID];
    [[MXBADelegate sharedAppDelegate] pushViewController:fans animated:YES];
}
-(void)pushAttentionList{
    attrViewController *attention = [[attrViewController alloc]init];
    attention.guanzhuUID = [Config getOwnID];
    [[MXBADelegate sharedAppDelegate] pushViewController:attention animated:YES];
}
-(void)pushEditView{
    otherUserMsgVC *vc = [[otherUserMsgVC alloc] init];
    vc.userID = [Config getOwnID];
    [[MXBADelegate sharedAppDelegate] pushViewController:vc animated:YES];

}
- (void)doMineShop{
    shopDetailVC *vc = [[shopDetailVC alloc] init];
    vc.toUserID = [Config getOwnID];
    [[MXBADelegate sharedAppDelegate] pushViewController:vc animated:YES];

}
-(void)doMineDynamic:(NSString *)name{
    MineDynamicViewController *dynamic = [[MineDynamicViewController alloc]init];
    dynamic.titleStr = name;
    [[MXBADelegate sharedAppDelegate] pushViewController:dynamic animated:YES];

}
-(void)pushViewControllerWithTitle:(NSString *)title{
    if ([title isEqual:@"消息"]) {
        MessageListVC *msgVC = [[MessageListVC alloc]init];
        [[MXBADelegate sharedAppDelegate]pushViewController:msgVC animated:YES];

    }else if ([title isEqual:@"充值"]) {
        [self MyDiamonds:[NSString stringWithFormat:@"我的%@",[common name_votes]]];
    }else if ([title isEqual:@"明细"]) {
        YBWebViewController *VC = [[YBWebViewController alloc]init];
        VC.titles = @"我的明细";
        VC.urls = [self addurl:[NSString stringWithFormat:@"%@/Appapi/Detail/index?",WebUrl]];
        VC.itemID = @"1000";
        [[MXBADelegate sharedAppDelegate] pushViewController:VC animated:YES];

    }else if ([title isEqual:@"钱包"]) {
        
        YBWebViewController *VC = [[YBWebViewController alloc]init];
        VC.titles = @"在线商城";
        VC.urls = [self addurl:[NSString stringWithFormat:@"%@/Appapi/Mall/index?",WebUrl]];
        VC.itemID = @"1000";
        [[MXBADelegate sharedAppDelegate] pushViewController:VC animated:YES];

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
