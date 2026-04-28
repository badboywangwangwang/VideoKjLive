#import "Hotpage.h"
#import "hotModel.h"
#import "LivePlay.h"
#import "AppDelegate.h"
#import <CommonCrypto/CommonCrypto.h>
#import <AssetsLibrary/AssetsLibrary.h>
#import "tuijianwindow.h"
#import "HotCollectionViewCell.h"
#import "classVC.h"
#import "allClassView.h"
#import "YBWebViewController.h"
#import "SDCycleScrollView.h"
#import "SGAdvertScrollView.h"
#import "WebUrlViewController.h"
#import "webH5.h"
#import "otherUserMsgVC.h"
#import "HotTopView.h"
#import "ZYTabBar.h"
#import "GameWebViewController.h"
@interface Hotpage ()<UICollectionViewDelegate,UICollectionViewDataSource,UIAlertViewDelegate,tuijian,UIScrollViewDelegate,SDCycleScrollViewDelegate,SGAdvertScrollViewDelegate>
{
    NSDictionary *selectedDic;
    UIImageView *NoInternetImageV;//直播无网络的时候显示
    UIAlertController *alertController;//邀请码填写
    UITextField *codetextfield;
    NSString *type_val;//
    NSString *livetype;//
    NSString * TypeinfoMsg;
    tuijianwindow *tuijianw;
    CGFloat oldOffset;
    int page;
    UIView *collectionHeaderView;
    UIAlertController *md5AlertController;
    allClassView *allClassV;
    YBNoWordView *noNetwork;
    NSString *_sdkType;//0-金山  1-腾讯

    NSInteger currentPlayIndex;
    NSArray *chooseArr;
    NSString *hidStr;
}
@property(nonatomic,strong)NSMutableArray *zhuboModel;//主播模型
@property(nonatomic,strong)NSMutableArray *infoArray;//获取到的主播列表信息
@property(nonatomic,strong)UICollectionView *collectionView;

@property(nonatomic,strong)NSString *MD5;//加密密码
@property(nonatomic,strong)NSArray *CarouselArray;//轮播图
@property (nonatomic,strong) SDCycleScrollView *cycleScroll;

@property (strong, nonatomic)SGAdvertScrollView *advertScrollViewTop;
@property (nonatomic,strong)NSMutableArray *titlesArray;
@property (nonatomic,strong)NSMutableArray *urlArray;
@property (nonatomic,strong)NSMutableArray *typeArray;
@property (nonatomic,strong)NSMutableArray *ifUidArray;

@property (nonatomic,strong)UIScrollView *HeaderscrollView;;
@property (nonatomic,strong)NSMutableArray * getRecommendArr;
@property (nonatomic,strong)NSString * isair;
@property (nonatomic,strong)UILabel * EmptyLab;//空白lab
@property (nonatomic,strong)NSArray * HotGameList;
@property (nonatomic,strong) HotTopView * hotTOpView;

@end
@implementation Hotpage
-(void)jump{
    tuijianw.hidden = YES;
    [tuijianw removeFromSuperview];
    tuijianw = nil;
    [cityDefault saveisreg:@"0"];

    //邀请码
    NSString *isregs = [[NSUserDefaults standardUserDefaults] objectForKey:@"isagent"];
    if ([isregs isEqual:@"1"]) {
        [self showyaoqingma];
    }

}
-(void)viewDidAppear:(BOOL)animated{
    [super viewDidAppear:animated];
}
- (void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
  if (self.tabBarController.tabBar.hidden == NO)
     {
         return;
     }
     self.tabBarController.tabBar.hidden = NO;
     ZYTabBar *tabbar = (ZYTabBar *)self.tabBarController.tabBar;
     tabbar.plusBtn.hidden = NO;
    DLog(@"%f",_collectionView.contentOffset.y);
}
-(void)gogameListView{
    self.tabBarController.selectedIndex = 2;
}
-(void)initTopView{
    self.hotTOpView = (HotTopView *)[[[NSBundle mainBundle] loadNibNamed:@"HotTopView" owner:nil options:nil] lastObject];
    [self.hotTOpView.gengduoBtn addTarget:self action:@selector(gogameListView) forControlEvents:UIControlEventTouchUpInside];
   
    _cycleScroll = [[SDCycleScrollView alloc]initWithFrame:CGRectMake(8, 6, _window_width-16, RealW(170))];
    _cycleScroll.delegate = self;
    _cycleScroll.pageControlStyle = SDCycleScrollViewPageContolStyleAnimated;
    [self.hotTOpView.topView addSubview:_cycleScroll];
    _cycleScroll.scrollDirection = UICollectionViewScrollDirectionHorizontal;
    _cycleScroll.autoScrollTimeInterval = 3.0;//轮播时间间隔，默认1.0秒，可自定义
    _cycleScroll.currentPageDotColor = [UIColor whiteColor];
    _cycleScroll.pageDotColor = [[UIColor whiteColor] colorWithAlphaComponent:0.4];
    _cycleScroll.pageControlStyle = SDCycleScrollViewPageContolStyleNone;
    _cycleScroll.layer.masksToBounds = YES;
    _cycleScroll.layer.cornerRadius = 8;
    [_cycleScroll mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(6);
        make.left.mas_equalTo(8);
        make.right.mas_equalTo(-8);
        make.bottom.mas_equalTo(0);
    }];
    self.advertScrollViewTop = [[SGAdvertScrollView alloc]initWithFrame:CGRectMake(48, RealW(176), kScreenWidth-80, 40)];
    self.advertScrollViewTop.backgroundColor = [UIColor whiteColor];
    self.advertScrollViewTop.layer.masksToBounds = YES;
    self.advertScrollViewTop.layer.cornerRadius = 10.0;
    [self.hotTOpView.guanggaoView addSubview:self.advertScrollViewTop];
    self.advertScrollViewTop.titleColor = [UIColor grayColor];
    self.advertScrollViewTop.textAlignment = NSTextAlignmentCenter;
    self.advertScrollViewTop.delegate = self;
    [self.advertScrollViewTop mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(0);
        make.left.mas_equalTo(48);
        make.bottom.mas_equalTo(0);
        make.right.mas_equalTo(0);
    }];
}
- (void)viewDidLoad {
    [super viewDidLoad];
    self.HotGameList = [[NSArray alloc]init];
    TypeinfoMsg = [[NSString alloc]init];
    self.getRecommendArr = [[common getLIvepersonc] mutableCopy];
    [self initTopView];
//    [self getTuijianZhubo];//获取推荐主播
   
    self.isair = [[NSString alloc]init];
    oldOffset = 0;
    type_val = @"0";
    livetype = @"0";
    currentPlayIndex = 0;
    page = 1;
    self.infoArray    =  [NSMutableArray array];
    self.zhuboModel    =  [NSMutableArray array];
    self.view.backgroundColor = [UIColor groupTableViewBackgroundColor];
    [self createCollectionView];
    [self nothingview];
    [self yaoqingma];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(homeConfig) name:@"home.getconfig" object:nil];
      [self pullInternet];
    [self getHotGameList];
    [self creatNotice];
    
    
}
#pragma mark -获取热门游戏
-(void)getHotGameList{
    self.HotGameList = [[NSArray alloc]init];
    //api/gamecenter/recommend
    [YBToolClass postH5NetworkWithUrl:@"api/gamecenter/recommend" andParameter:@{} success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        NSLog(@"热门游戏列表 == %@",info);
        NSDictionary * dicinfo = info;
        NSString * codestr = [dicinfo objectForKey:@"code"];
        if ([codestr intValue]==0) {
             NSArray * hotgameLIst = [dicinfo objectForKey:@"info"];
            NSMutableArray * newHotGameList = [self getRandomArrFrome:hotgameLIst];
            self.HotGameList =  [newHotGameList mutableCopy];
//            [self.collectionView reloadData];
            [self createHotGameView:newHotGameList];
        }
    } fail:^{
        
    }];
    
}
-(NSMutableArray*)getRandomArrFrome:(NSArray*)arr
{
    NSMutableArray *newArr = [NSMutableArray new];
    while (newArr.count != arr.count) {
        //生成随机数
        int x =arc4random() % arr.count;
        id obj = arr[x];
        if (![newArr containsObject:obj]) {
            [newArr addObject:obj];
        }
    }
    return newArr;
}

-(void)createHotGameView:(NSArray *)gamelist{
    [self.hotTOpView.gameView removeAllSubviews];
    int SPNum = 4;//水平一行放几个
    CGFloat JGGMinX = 20;//起始x值
    CGFloat JGGMinY = 5;//起始y值
    CGFloat SPspace = 15;//水平距离
    CGFloat CXspace = 40;//垂直距离
    CGFloat widthJGG = (SCREEN_WIDTH- JGGMinX * 2 -SPspace * (SPNum-1)) / SPNum ;//九宫格宽
//    CGFloat heightJGG = 80;//九宫格高
    
    CGFloat heightJGG = widthJGG;//九宫格高
    for ( int  i = 0; i < 8 ; i++) {
        NSDictionary * gamedic = gamelist[i];
        NSString * gamename = [gamedic objectForKey:@"name"];
        NSString * gameimage = [gamedic objectForKey:@"image"];
        NSString *imageUrl =[NSString stringWithFormat:@"%@%@",h5url,gameimage];
        UIImageView * gameImageV = [[UIImageView alloc]init];
//        gameImageV.layer.masksToBounds =  YES;
//        gameImageV.layer.cornerRadius = 40;
        [gameImageV setYy_imageURL:[NSURL URLWithString:imageUrl]];
        gameImageV.contentMode = UIViewContentModeScaleAspectFill;
        gameImageV.clipsToBounds = YES;
        [self.hotTOpView.gameView addSubview:gameImageV];
        [gameImageV mas_makeConstraints:^(MASConstraintMaker *make){
            make.left.mas_equalTo(JGGMinX + i % SPNum * (widthJGG + SPspace));
            make.top.mas_equalTo(JGGMinY + i / SPNum * (heightJGG + CXspace));
            make.width.mas_equalTo(widthJGG);
            make.height.mas_equalTo(heightJGG);
            //不能再这里跟新约束，否则会警告,控件错位
        }];
        UIImageView * upimagev = [[UIImageView alloc]init];
        upimagev.image = [UIImage imageNamed:@"gameBack280"];
        upimagev.contentMode = UIViewContentModeScaleToFill;
        [gameImageV addSubview:upimagev];
        [upimagev mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(0);
            make.right.mas_equalTo(0);
            make.top.mas_equalTo(0);
            make.bottom.mas_equalTo(0);
        }];
        
       [XLSingleClickButton singleClickButtonWithTimeInterval:2.0f];
        XLSingleClickButton * buttonBig = [XLSingleClickButton buttonWithType:UIButtonTypeCustom];
//        buttonBig.imageView.contentMode = UIViewContentModeScaleAspectFill;
//        [buttonBig setImage:gameImageV.image forState:UIControlStateNormal];
        [buttonBig setTitle:gamename forState:UIControlStateNormal];
        [buttonBig setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
        buttonBig.titleLabel.font = [UIFont systemFontOfSize:14];
        [buttonBig addTarget:self action:@selector(ActionButtonBig:) forControlEvents:UIControlEventTouchUpInside];
        buttonBig.tag = 1001+i;
        [self.hotTOpView.gameView addSubview:buttonBig];
        [buttonBig mas_makeConstraints:^(MASConstraintMaker *make){
            make.left.mas_equalTo(JGGMinX + i % SPNum * (widthJGG + SPspace));
            make.top.mas_equalTo(JGGMinY + i / SPNum * (heightJGG + CXspace));
            make.width.mas_equalTo(widthJGG);
            make.height.mas_equalTo(heightJGG);
            //不能再这里跟新约束，否则会警告,控件错位
        }];
        buttonBig.titleEdgeInsets = UIEdgeInsetsMake(105, 0, 0, 0);
    }
}
#pragma mark - 热门游戏点击
-(void)ActionButtonBig:(UIButton * )btn {

    int tag =  (int)btn.tag -1001;
    NSDictionary * gamedic = self.HotGameList[tag];
     NSString * plat_type = [gamedic objectForKey:@"plat_type"];
    //    NSString * category_id = [dic objectForKey:@"category_id"];
        NSString * category_id = [gamedic objectForKey:@"category_id"];
        NSString * ng_game_code = [gamedic objectForKey:@"ng_game_code"];
//        NSString * category_name = [gamedic objectForKey:@"category_name"];
        NSString * gameType = [NSString gameType:category_id];
        [self createGameuserWith:plat_type.lowercaseString andCateGoryid:gameType andgamecode:ng_game_code];
}
#pragma mark - 创建游戏账户
-(void)createGameuserWith:(NSString *)plat_type andCateGoryid:(NSString *)cateGoryid andgamecode:(NSString *)gameCode{
    NSString * userName = [NSString stringWithFormat:@"%@",[Config getphoneNubmer]];
    NSDictionary * param = @{@"username":userName,@"plat_type":plat_type};
    [YBToolClass postH5NetworkWithUrl:@"api/gamecenter/get_username" andParameter:param success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
       
        NSDictionary * infodic = info;
        id  ddcinfo = [infodic objectForKey:@"info"];
        if ([ddcinfo isKindOfClass:[NSArray class]]) {
            NSDictionary * arrdic = [ddcinfo firstObject];
            NSString * dataStr = [arrdic objectForKey:@"data"];
            NSString * auto_trans = [arrdic objectForKey:@"auto_trans"];
             NSString * playtype = [arrdic objectForKey:@"plat_type"];
             NSString * balance = [arrdic objectForKey:@"balance"];
            if ([auto_trans intValue]==1) {
                [self gamecentertrans_balanceusername:playtype];
            }
             NSLog(@"创建游戏账户=%@",info);
            if (!SCPNullString(dataStr)) {
                [self getGameUrlWithName:dataStr andplat_type:plat_type andgame_type:cateGoryid andgameCode:gameCode andbalance:balance andauto_trans:auto_trans];
            }
        }else if ([ddcinfo isKindOfClass:[NSDictionary class]]){
            NSString * dataStr = [ddcinfo objectForKey:@"username"];
            NSString * auto_trans = [ddcinfo objectForKey:@"auto_trans"];
            NSString * playtype = [ddcinfo objectForKey:@"plat_type"];
             NSString * balance = [ddcinfo objectForKey:@"balance"];
            if ([auto_trans intValue]==1) {
                [self gamecentertrans_balanceusername:playtype];
            }
             NSLog(@"创建游戏账户=%@",info);
            if (!SCPNullString(dataStr)) {
                [self getGameUrlWithName:dataStr andplat_type:plat_type andgame_type:cateGoryid andgameCode:gameCode andbalance:balance andauto_trans:auto_trans];
            }
        }
    } fail:^{
        
    }];
     
}
-(void)gamecentertrans_balanceusername:(NSString *)plat_type{
    NSLog(@"username=%@  plat_type=%@",[Config getphoneNubmer],plat_type);
    [YBToolClass postH5NetworkWithUrl:@"api/gamecenter/trans_balance?username" andParameter:@{@"plat_type":plat_type,@"username":[Config getphoneNubmer],@"uid":[Config getOwnID],@"token":[Config getOwnToken]} success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        NSLog(@"全部转入 = %@",info);
        NSDictionary * infodic = info;
        NSString * codestr = [infodic objectForKey:@"code"];
        NSString * msgstr = [infodic objectForKey:@"msg"];
        if ([codestr intValue]==0) {
            [MBProgressHUD showSuccess:msgstr];
        }else{
            [MBProgressHUD showError:msgstr];
        }
    } fail:^{
        
    }];
}
#pragma mark - 获取游戏地址
-(void)getGameUrlWithName:(NSString *)name andplat_type:(NSString *)plat_type andgame_type:(NSString *)game_type andgameCode:(NSString *)gamecode andbalance:(NSString *)balance andauto_trans:(NSString *)auto_trans{
    //game_login
    NSDictionary * param = @{@"username":name,@"plat_type":plat_type,@"game_type":game_type,@"is_mobile_url":@"1",@"game_code":gamecode};
    [YBToolClass postH5NetworkWithUrl:@"api/gamecenter/game_login" andParameter:param success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        NSLog(@"获取游戏地址 == %@",info);
        NSDictionary * dic = info;
         NSDictionary * infodic  = [dic objectForKey:@"info"];
        NSString * gameUrl = [infodic objectForKey:@"data"];
        NSLog(@"获取游戏地址 == %@",gameUrl);
        if ([gameUrl isKindOfClass:[NSString class]]) {
            GameWebViewController * gameWerb = [[GameWebViewController alloc]init];
            gameWerb.gameUr = gameUrl;
            gameWerb.balance = balance;
            gameWerb.andauto_trans = auto_trans;
            gameWerb.playtype = plat_type;
            [self.navigationController pushViewController:gameWerb animated:YES];
        }
    } fail:^{
        
    }];
    [MBProgressHUD hideHUD];
    
}
#pragma mark -获取推荐主播
-(void)getTuijianZhubo{
    [YBToolClass postNetworkWithUrl:@"Home.getRecommend" andParameter:nil success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
          if (code == 0) {
              self.getRecommendArr = [NSMutableArray arrayWithArray:info];
              [common saveLivepersoncontroller:[self.getRecommendArr mutableCopy]];
                  [self.collectionView reloadData];
          }
      } fail:^{
          
      }];
}


- (void)homeConfig{
//    [self createCollectionHeaderView];
}
- (void)createCollectionHeaderView{
    if (collectionHeaderView) {
        [collectionHeaderView removeFromSuperview];
        collectionHeaderView = nil;
    }
    
    collectionHeaderView = [[UIView alloc]initWithFrame:CGRectMake(0, 0, _window_width, _window_width*0.3+_window_width/2+20)];
    collectionHeaderView.backgroundColor = [UIColor whiteColor];
    collectionHeaderView.clipsToBounds = YES;
    
    /*
//    NSArray *liveClass = [common liveclass];
//    NSInteger count;
//    if (liveClass.count>6) {
//        count = 5;
//        UIButton *allButton = [UIButton buttonWithType:0];
//        allButton.frame = CGRectMake(_window_width/6*5, 0, _window_width/6, _window_width/6);
//        allButton.tag = 10086;
//        [allButton addTarget:self action:@selector(liveClassBtnClick:) forControlEvents:UIControlEventTouchUpInside];
//        [collectionHeaderView addSubview:allButton];
//        UIImageView *imgView = [[UIImageView alloc]initWithFrame:CGRectMake(allButton.width*0.2, allButton.width*0.05, allButton.width*0.6, allButton.width*0.6)];
//        imgView.contentMode = UIViewContentModeScaleAspectFit;
//        [imgView setImage:[UIImage imageNamed:@"live_all"]];
//        [allButton addSubview:imgView];
//        UILabel *label = [[UILabel alloc]initWithFrame:CGRectMake(0, imgView.bottom, allButton.width, allButton.height - (imgView.bottom))];
//        label.textColor = RGB(99, 99, 99);
//        label.textAlignment = NSTextAlignmentCenter;
//        label.font = [UIFont systemFontOfSize:10];
//        [label setText:YZMsg(@"全部")];
//        [allButton addSubview:label];
//    }else{
//        count = liveClass.count;
//    }
//    for (int i = 0; i < count; i++) {
//        UIButton *button = [UIButton buttonWithType:0];
//        button.frame = CGRectMake(i*(_window_width/6), 0, _window_width/6, _window_width/6);
//        button.tag = i + 20180922;
//        [button addTarget:self action:@selector(liveClassBtnClick:) forControlEvents:UIControlEventTouchUpInside];
//        [collectionHeaderView addSubview:button];
//        UIImageView *imgView = [[UIImageView alloc]initWithFrame:CGRectMake(button.width*0.2, button.width*0.05, button.width*0.6, button.width*0.6)];
//        imgView.contentMode = UIViewContentModeScaleAspectFit;
//        [imgView sd_setImageWithURL:[NSURL URLWithString:minstr([liveClass[i] valueForKey:@"thumb"])] placeholderImage:[UIImage imageNamed:@"live_all"]];
//        [button addSubview:imgView];
//        UILabel *label = [[UILabel alloc]initWithFrame:CGRectMake(0, imgView.bottom, button.width, button.height-(imgView.bottom))];
//        label.textColor = RGB(99, 99, 99);
//        label.textAlignment = NSTextAlignmentCenter;
//        label.font = [UIFont systemFontOfSize:10];
//        [label setText:minstr([liveClass[i] valueForKey:@"name"])];
//        [button addSubview:label];
//
//    }
    */
    
    if (_CarouselArray.count > 0) {
        collectionHeaderView.height = _window_width*0.3+20;
        _cycleScroll = [[SDCycleScrollView alloc]initWithFrame:CGRectMake(8, 6, _window_width-16, RealW(170))];
        _cycleScroll.delegate = self;
        _cycleScroll.pageControlStyle = SDCycleScrollViewPageContolStyleAnimated;
        [collectionHeaderView addSubview:_cycleScroll];
        _cycleScroll.scrollDirection = UICollectionViewScrollDirectionHorizontal;
        _cycleScroll.autoScrollTimeInterval = 3.0;//轮播时间间隔，默认1.0秒，可自定义
        _cycleScroll.currentPageDotColor = [UIColor whiteColor];
        _cycleScroll.pageDotColor = [[UIColor whiteColor] colorWithAlphaComponent:0.4];
        _cycleScroll.pageControlStyle = SDCycleScrollViewPageContolStyleNone;
        _cycleScroll.layer.masksToBounds = YES;
        _cycleScroll.layer.cornerRadius = 8;
    }
    
    
    UIImageView *noticImg = [[UIImageView alloc]initWithFrame:CGRectMake(18, RealW(176)+9.5, 21, 21)];
    noticImg.image = [UIImage imageNamed:@"zn_indexLaba"];
    [collectionHeaderView addSubview:noticImg];

    self->_advertScrollViewTop = [[SGAdvertScrollView alloc]initWithFrame:CGRectMake(48, RealW(176), kScreenWidth-80, 40)];
    self->_advertScrollViewTop.backgroundColor = [UIColor whiteColor];
    self->_advertScrollViewTop.layer.masksToBounds = YES;
    self->_advertScrollViewTop.layer.cornerRadius = 10.0;
    [self->collectionHeaderView addSubview:self->_advertScrollViewTop];
    
    self->_advertScrollViewTop.titleColor = [UIColor grayColor];
    self->_advertScrollViewTop.textAlignment = NSTextAlignmentCenter;
    self->_advertScrollViewTop.delegate = self;
    
    collectionHeaderView.height = RealW(176)+35+225;
    UIView * topView = [[UIView alloc]init];
    topView.backgroundColor = [UIColor whiteColor];
    topView.frame = CGRectMake(0, RealW(176)+35, SCREEN_WIDTH, 225);
    [collectionHeaderView addSubview:topView];
    UILabel  * topline = [[UILabel alloc]init];
    topline.backgroundColor = [UIColor groupTableViewBackgroundColor];
    topline.frame = CGRectMake(0, 10, SCREEN_WIDTH, 10);
    [topView addSubview:topline];
    
    UILabel * onelab = [[UILabel alloc]init];
    onelab.frame = CGRectMake(10, 25, SCREEN_WIDTH-20, 25);
   NSMutableAttributedString * attriStr = [[NSMutableAttributedString alloc] initWithString:@"主播推荐"];
   NSTextAttachment *attchImage = [[NSTextAttachment alloc] init];
   attchImage.image = [UIImage imageNamed:@"竖线"];
   attchImage.bounds = CGRectMake(0, 0, 15, 15);
   NSAttributedString *stringImage = [NSAttributedString attributedStringWithAttachment:attchImage];
   [attriStr insertAttributedString:stringImage atIndex:0];
   onelab.attributedText = attriStr;
    [topView addSubview:onelab];
    UILabel * bomLine = [[UILabel alloc]init];
    bomLine.backgroundColor = [UIColor groupTableViewBackgroundColor];;
    bomLine.frame =CGRectMake(0, topView.height -45, SCREEN_WIDTH, 10);
    [topView addSubview:bomLine];
    
    
    
    
    
    
    UILabel* twolab = [[UILabel alloc]init];
    twolab.frame = CGRectMake(10, topView.height -25, SCREEN_WIDTH-20, 25);
    NSMutableAttributedString * attriStr1 = [[NSMutableAttributedString alloc] initWithString:@"热门直播"];
    NSTextAttachment *attchImage1 = [[NSTextAttachment alloc] init];
    attchImage1.image = [UIImage imageNamed:@"竖线"];
    attchImage1.bounds = CGRectMake(0, 0, 15, 15);
    NSAttributedString *stringImage1 = [NSAttributedString attributedStringWithAttachment:attchImage1];
    [attriStr1 insertAttributedString:stringImage1 atIndex:0];
    twolab.attributedText = attriStr1;
    [topView addSubview:twolab];
    
    NSInteger TJarrCount = self.getRecommendArr.count;
    if (TJarrCount>10) {
        TJarrCount =10;
    }
    UIView * hotGameView = [[UIView alloc]init];
    hotGameView.frame = CGRectMake(0, 65, SCREEN_WIDTH, topView.height-110);
    hotGameView.backgroundColor = [UIColor redColor];
    [topView addSubview:hotGameView];
    
//    self.HeaderscrollView = [[UIScrollView alloc] initWithFrame:CGRectMake(0, 65, SCREEN_WIDTH , topView.height -110)];
//    [topView addSubview:self.HeaderscrollView];
//    self.HeaderscrollView.backgroundColor = [UIColor whiteColor];
//    self.HeaderscrollView.contentSize =  CGSizeMake(TJarrCount*(topView.height-110), 0);
//    self.HeaderscrollView.showsVerticalScrollIndicator = FALSE;
//    self.HeaderscrollView.showsHorizontalScrollIndicator = FALSE;
//    UIView * btnview = [[UIView alloc]init];
//    btnview.frame = CGRectMake(10, 0, TJarrCount*topView.height+100, self.HeaderscrollView.height);
#pragma mark - 推荐主播
    /*
      for (int i=0; i<TJarrCount; i++) {
            NSDictionary * recommedDic =  self.getRecommendArr[i];
             NSString *imgpath = [NSString stringWithFormat:@"%@",[recommedDic valueForKey:@"avatar"]];
            NSString * namestr = [NSString stringWithFormat:@"%@",[recommedDic valueForKey:@"user_nicename"]];
            UIView *vvc = [[UIView alloc]init];
            vvc.frame =CGRectMake((i* btnview.height-10)+8, 0, btnview.height-10,btnview.height-10);
            vvc.backgroundColor =[UIColor whiteColor];
            vvc.layer.masksToBounds = YES;
            vvc.layer.cornerRadius = 5;
            [btnview addSubview:vvc];
            UIImageView * imagev = [[UIImageView alloc]init];
           imagev.frame = CGRectMake(0, 0, vvc.width, vvc.height);
            [vvc addSubview:imagev];
            imagev.layer.masksToBounds = YES;
            imagev.layer.cornerRadius = 10;
            UIImageView * simagev = [[UIImageView alloc]init];
            simagev.frame = CGRectMake(5, vvc.height - 25, 20, 20);
            simagev.layer.masksToBounds = YES;
            simagev.layer.cornerRadius =  20/2;
            [vvc addSubview:simagev];
            UILabel * namelb = [[UILabel alloc]init];
            namelb.frame = CGRectMake(30, vvc.height -25, vvc.width-5, 20);
            namelb.font = [UIFont systemFontOfSize:13];
            [vvc addSubview:namelb];
            namelb.text =  namestr;
            namelb.textColor = [UIColor whiteColor];
            [imagev sd_setImageWithURL:[NSURL URLWithString:imgpath]];
            [simagev sd_setImageWithURL:[NSURL URLWithString:imgpath]];
          
          UIButton * tjbtn = [[UIButton alloc]init];
          tjbtn.tag =  9808+i;
          tjbtn.frame = CGRectMake(0, 0, vvc.width, vvc.height);
          [tjbtn addTarget:self action:@selector(tjbtnclick:) forControlEvents:UIControlEventTouchUpInside];
          [vvc addSubview:tjbtn];
        }
     */
    
    
    

//    [self.HeaderscrollView addSubview:btnview];
//    [self creatNotice];
//    [self gameBtnCreat];
}
#pragma mark - 点击推荐主播进入主页

-(void)tjbtnclick:(UIButton *)btn{
    NSInteger btntag = btn.tag -9808;
    NSDictionary * recommedDic =  self.getRecommendArr[btntag];
    otherUserMsgVC  *person = [[otherUserMsgVC alloc]init];
    person.userID = [NSString stringWithFormat:@"%@",[recommedDic objectForKey:@"id"]];
//    [self.navigationController pushViewController:person animated:YES];
    [[MXBADelegate sharedAppDelegate] pushViewController:person animated:YES];
}


-(void)createCollectionView{

    UICollectionViewFlowLayout *flow = [[UICollectionViewFlowLayout alloc]init];
    flow.scrollDirection = UICollectionViewScrollDirectionVertical;
    flow.itemSize = CGSizeMake(_window_width/2-4.5, (_window_width/2-4.5));
    flow.minimumLineSpacing = 3;
    flow.minimumInteritemSpacing = 3;
    flow.sectionInset = UIEdgeInsetsMake(3, 3,3, 3);
//    flow.headerReferenceSize = CGSizeMake(_window_width, 65+_window_width*0.3);

    _collectionView = [[UICollectionView alloc]initWithFrame:CGRectMake(0,0, _window_width, _window_height-kTabBarHeight-kHomeAreaHeight) collectionViewLayout:flow];
    _collectionView.delegate   = self;
    _collectionView.dataSource = self;
    [self.view addSubview:_collectionView];
    [self.collectionView registerNib:[UINib nibWithNibName:@"HotCollectionViewCell" bundle:nil] forCellWithReuseIdentifier:@"HotCollectionViewCELL"];
    [self.collectionView registerClass:[UICollectionReusableView class] forSupplementaryViewOfKind:UICollectionElementKindSectionHeader withReuseIdentifier:@"hotHeaderV"];

    if (@available(iOS 11.0, *)) {
        _collectionView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    } else {
        // Fallback on earlier versions
        self.automaticallyAdjustsScrollViewInsets = NO;
    }
    
    _collectionView.mj_header = [MJRefreshNormalHeader headerWithRefreshingBlock:^{
        self->page = 1;
        [self->_collectionView.mj_header beginRefreshing];
        [self pullInternet];
       [self getHotGameList];
          [self creatNotice];
    }];
    _collectionView.mj_footer = [MJRefreshBackNormalFooter footerWithRefreshingBlock:^{
        self->page ++;
        [self pullInternet];
    }];
    
    _collectionView.backgroundColor = [UIColor whiteColor];
    self.view.backgroundColor = [UIColor whiteColor];
    _collectionView.contentInset = UIEdgeInsetsMake(64+statusbarHeight, 0, 0, 0);
    [self pullInternet];

}
-(void)nothingview{
//    NoInternetImageV = [[UIImageView alloc] initWithFrame:CGRectMake(0.3 * _window_width, 0.2 * _window_height, 0.4 * _window_width, 0.4 * _window_width)];
//    NoInternetImageV.contentMode = UIViewContentModeScaleAspectFit;
//    NoInternetImageV.image = [UIImage imageNamed:@"shibai"];
//    [self.view addSubview:NoInternetImageV];
//    NoInternetImageV.hidden = YES;
    noNetwork = [[YBNoWordView alloc]initWithBlock:^(id msg) {
        [self pullInternet];
    }];
    noNetwork.hidden = YES;
    [self.view addSubview:noNetwork];

}
-(void)yaoqingma{
    //主播推荐
    NSString *isregs = minstr([cityDefault getreg]);
    if ([isregs isEqual:@"1"]) {
        if (!tuijianw) {
            tuijianw = [[tuijianwindow alloc]initWithFrame:CGRectMake(0,0,_window_width,_window_height)];
            tuijianw.delegate = self;
            [tuijianw makeKeyAndVisible];
        }
    }else{
        [self jump];
    }
}
-(void)showyaoqingma{
    [cityDefault saveisreg:@"0"];
    [[NSUserDefaults standardUserDefaults] setObject:@"0" forKey:@"isagent"];
    alertController = [UIAlertController alertControllerWithTitle:YZMsg(@"请输入邀请码") message:@""preferredStyle:UIAlertControllerStyleAlert];
    [alertController addTextFieldWithConfigurationHandler:^(UITextField * _Nonnull textField) {
        textField.placeholder = YZMsg(@"请输入邀请码");
        codetextfield = textField;
    }];
    //修改按钮的颜色，同上可以使用同样的方法修改内容，样式
    UIAlertAction *defaultAction = [UIAlertAction actionWithTitle:YZMsg(@"确定")style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        if (codetextfield.text.length == 0) {
            [self presentViewController:alertController animated:YES completion:nil];
            [MBProgressHUD showError:YZMsg(@"邀请码不能为空")];
            return;
        }
        [self uploadInvitationV];
    }];
    UIAlertAction *cancelAction = [UIAlertAction actionWithTitle:YZMsg(@"取消")style:UIAlertActionStyleCancel handler:^(UIAlertAction * _Nonnull action) {
        
    }];
    NSString *version = [UIDevice currentDevice].systemVersion;
    
    if (version.doubleValue < 9.0) {
        
    }
    else{
        [defaultAction setValue:normalColors forKey:@"_titleTextColor"];
        [cancelAction setValue:normalColors forKey:@"_titleTextColor"];
    }
    [alertController addAction:defaultAction];
    [alertController addAction:cancelAction];
    [self presentViewController:alertController animated:YES completion:nil];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.3 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [codetextfield resignFirstResponder];
    });
}
//获取网络数据
-(void)pullInternet{
    [YBToolClass postNetworkWithUrl:@"Home.getHot" andParameter:@{@"p":@(page)} success:^(int code,id info,NSString *msg) {
        [_collectionView.mj_header endRefreshing];
        [_collectionView.mj_footer endRefreshing];
        noNetwork.hidden = YES;

        if (code == 0) {
            [self->_collectionView.mj_header endRefreshing];
            dispatch_async(dispatch_get_main_queue(), ^{
                    NSArray *infoA = [info objectAtIndex:0];
                    NSArray *list = [infoA valueForKey:@"list"];
                    if (page == 1) {
                        [_infoArray removeAllObjects];
                        [_zhuboModel removeAllObjects];
                        NSMutableArray *sliderMuArr = [NSMutableArray array];
                        self.CarouselArray = [infoA valueForKey:@"slide"];
//                        [self createCollectionHeaderView];

                        for (NSDictionary *dic in _CarouselArray) {
                            [sliderMuArr addObject:minstr([dic valueForKey:@"slide_pic"])];
                        }
                        _cycleScroll.imageURLStringsGroup = sliderMuArr;
                    }
                    [_infoArray addObjectsFromArray:list];
                    for (NSDictionary *dic in list) {
                        hotModel *model = [[hotModel alloc]initWithDic:dic];
                        [_zhuboModel addObject:model];
                    }
                    
                
                if (list.count == 0) {
                    [_collectionView.mj_footer endRefreshingWithNoMoreData];
                }
                [self showEmptyView];
                [_collectionView reloadData];
            });
        }
        
    } fail:^{
        [_collectionView.mj_header endRefreshing];
        [_collectionView.mj_footer endRefreshing];
        if (_infoArray.count == 0) {
            noNetwork.hidden = NO;
        }
    }];
}
-(NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section{
    return _zhuboModel.count;
}
-(void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath{
    [collectionView deselectItemAtIndexPath:indexPath animated:YES];
    currentPlayIndex = indexPath.row;
    selectedDic = _infoArray[indexPath.row];
    [self checklive:[selectedDic valueForKey:@"stream"] andliveuid:[selectedDic valueForKey:@"uid"]];

}
-(UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath{
    HotCollectionViewCell *cell = (HotCollectionViewCell *)[collectionView dequeueReusableCellWithReuseIdentifier:@"HotCollectionViewCELL" forIndexPath:indexPath];
    cell.model = _zhuboModel[indexPath.row];
    
    return cell;
}

#pragma mark ================ collectionview头视图 ===============
- (UICollectionReusableView *)collectionView:(UICollectionView *)collectionView viewForSupplementaryElementOfKind:(NSString *)kind atIndexPath:(NSIndexPath *)indexPath{
//    if ([kind isEqualToString:UICollectionElementKindSectionHeader]) {
//
        UICollectionReusableView *header = [collectionView dequeueReusableSupplementaryViewOfKind:UICollectionElementKindSectionHeader withReuseIdentifier:@"hotHeaderV" forIndexPath:indexPath];
//
//        header.backgroundColor = [UIColor whiteColor];
//        [header addSubview:collectionHeaderView];
//        return header;
//    }else{
//        return nil;
//    }
   
    [header addSubview:self.hotTOpView];
    [self.hotTOpView mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(0);
        make.left.mas_equalTo(0);
        make.right.mas_equalTo(0);
        make.bottom.mas_equalTo(0);
    }];

    return header;
}
#pragma mark -头部高度
- (CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout*)collectionViewLayout referenceSizeForHeaderInSection:(NSInteger)section{
//    if (_CarouselArray.count == 0) {
//        return CGSizeMake(_window_width, _window_width/6);
//    }
//    DLog(@"%@",hidStr);
//    if ([hidStr isEqualToString:@"1001"]) {
//        return CGSizeMake(_window_width, _window_width*0.3+20);
//    }
//    return CGSizeMake(_window_width, collectionHeaderView.height);
    return CGSizeMake(Screen_width, 531);
}
//进入房间
-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    selectedDic = _infoArray[indexPath.row];
    [self checklive:[selectedDic valueForKey:@"stream"] andliveuid:[selectedDic valueForKey:@"uid"]];
}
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
         [MBProgressHUD hideHUD];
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
                self.isair = [NSString stringWithFormat:@"%@",[info valueForKey:@"isair"]];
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
                    dispatch_async(dispatch_get_main_queue(), ^{
                        [self presentViewController:md5AlertController animated:true completion:nil];
                    });
                }
                else if ([type isEqual:@"3"] ){
                   //3 计时房间
                    UIAlertController *alertContro = [UIAlertController alertControllerWithTitle:YZMsg(@"提示") message:minstr([info valueForKey:@"type_msg"]) preferredStyle:UIAlertControllerStyleAlert];
                    UIAlertAction *cancleAction = [UIAlertAction actionWithTitle:YZMsg(@"取消") style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
                        [self.navigationController popViewControllerAnimated:YES];
                        [self dismissViewControllerAnimated:NO completion:nil];

                    }];
                    [alertContro addAction:cancleAction];
                    UIAlertAction *sureAction = [UIAlertAction actionWithTitle:YZMsg(@"确定") style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
                        [self doCoast];
                    }];
                    [alertContro addAction:sureAction];
                    dispatch_async(dispatch_get_main_queue(), ^{
                        [self presentViewController:alertContro animated:YES completion:nil];
                    });

                }else if ( [type isEqual:@"2"]){
                     //type 2  门票房间
                    NSString * typeMst = [info valueForKey:@"type_msg"];
                    TypeinfoMsg =  typeMst;
                    [self pushMovieVC];
                }
                
            }
            else{
                NSString *msg = [NSString stringWithFormat:@"%@",[data valueForKey:@"msg"]];
                [MBProgressHUD showError:msg];
            }
        }
        
    }
    
}
#pragma mark - 跳转直播页面
-(void)pushMovieVC{
    moviePlay *player = [[moviePlay alloc]init];
    player.scrollarray = _infoArray;
    player.scrollindex = currentPlayIndex;
    player.playDoc = selectedDic;
    player.type_val = type_val;
    player.livetype = livetype;
    player.sdkType = _sdkType;
    player.isair = self.isair;
    player.typeinfoMsg = TypeinfoMsg;
    [[MXBADelegate sharedAppDelegate] pushViewController:player animated:YES];
    player.LiveBackBlock = ^(NSString *liveUid) {
        NSLog(@"收到回调，进入行直播间=%@",liveUid);
        [self blockGoOtherLive:liveUid];
    };
    AppDelegate * delegate = (AppDelegate *)[UIApplication sharedApplication].delegate;
    [delegate hiddenMaskView];
}
-(void)blockGoOtherLive:(NSString *)otherliveUid{
    [YBToolClass postNetworkWithUrl:@"Live.getLiveInfo" andParameter:@{@"liveuid":otherliveUid} success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
         [MBProgressHUD hideHUD];
           if (code == 0) {
               self->selectedDic = [info firstObject];
               [self checklive:[self->selectedDic valueForKey:@"stream"] andliveuid:[self->selectedDic valueForKey:@"uid"]];
           }else{
               [MBProgressHUD showError:msg];
           }
           
       } fail:^{
           
       }];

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
-(void)doCoast{
    [YBToolClass postNetworkWithUrl:@"Live.roomCharge" andParameter:@{@"liveuid":minstr([selectedDic valueForKey:@"uid"]),@"stream":minstr([selectedDic valueForKey:@"stream"])} success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        if(code == 0)
        {
            [self pushMovieVC];
            //计时扣费
            
        }
        
    } fail:^{
        [self.collectionView.mj_header endRefreshing];
    }];

}
-(void)uploadInvitationV{
    [YBToolClass postNetworkWithUrl:@"User.setDistribut" andParameter:@{@"code":minstr(codetextfield.text)} success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        if (code == 0) {
            NSDictionary *subdic = [info firstObject];
            [MBProgressHUD showError:minstr([subdic valueForKey:@"msg"])];
        }else{
            [MBProgressHUD showError:msg];
            [self presentViewController:alertController animated:YES completion:nil];
        }
    } fail:^{
        [self presentViewController:alertController animated:YES completion:nil];
    }];
    
}
- (void)scrollViewWillBeginDragging:(UIScrollView *)scrollView {
    oldOffset = scrollView.contentOffset.y;
}
- (void)scrollViewDidScroll:(UIScrollView *)scrollView{
    if (scrollView.contentOffset.y > oldOffset) {
        if (scrollView.contentOffset.y > 0) {
            _pageView.hidden = YES;
            [self hideTabBar];
            [_collectionView setFrame :CGRectMake(0,0, _window_width, _window_height-kHomeAreaHeight)];
        }
    }else{
        _pageView.hidden = NO;
        [self showTabBar];
        [_collectionView setFrame :CGRectMake(0,0, _window_width, _window_height-kTabBarHeight-kHomeAreaHeight)];
    }
}
- (void)scrollViewDidEndDecelerating:(UIScrollView *)scrollView {
    DLog(@"%f",oldOffset);
}
#pragma mark ================ 分类按钮点击事件 ===============
- (void)liveClassBtnClick:(UIButton *)sender{
    if (sender.tag == 10086) {
        if (!allClassV) {
            allClassV = [[allClassView alloc]initWithFrame:CGRectMake(0, 64+statusbarHeight, _window_width, _window_height)];
            [self.view addSubview:allClassV];
        }else{
            allClassV.hidden = NO;
        }
        __weak Hotpage *weakSelf = self;
        allClassV.block = ^(NSDictionary * _Nonnull dic) {
            [weakSelf pushLiveClassVC:dic];
        };
        [allClassV showWhiteView];
    }else{
        NSDictionary *dic = [common liveclass][sender.tag - 20180922];
        [self pushLiveClassVC:dic];
    }
}
- (void)pushLiveClassVC:(NSDictionary *)dic{
    classVC *class = [[classVC alloc]init];
    class.titleStr = minstr([dic valueForKey:@"name"]);
    class.classID = minstr([dic valueForKey:@"id"]);
    [[MXBADelegate sharedAppDelegate] pushViewController:class animated:YES];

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
#pragma mark ============轮播图点击=============
-(void)cycleScrollView:(SDCycleScrollView *)cycleScrollView didSelectItemAtIndex:(NSInteger)index{
    NSString *uuuuuuu = minstr([_CarouselArray[index] valueForKey:@"slide_url"]);
    if ([YBToolClass isUrlString:uuuuuuu]) {
        YBWebViewController *web = [[YBWebViewController alloc]init];
        web.urls = uuuuuuu;
        [[MXBADelegate sharedAppDelegate] pushViewController:web animated:YES];
    }
}


-(void)creatNotice{
    _titlesArray = [[NSMutableArray alloc] init];
    _urlArray = [[NSMutableArray alloc] init];
    _typeArray = [[NSMutableArray alloc]init];
    _ifUidArray = [[NSMutableArray alloc]init];
    //http://zb.brdfqs.cn/appapi/?service=Mibai.getnotice
    NSString *url = [NSString stringWithFormat:@"%@/appapi/?service=Mibai.getnotice",WebUrl];
    [YBNetworking getWithUrl:url suc:^(NSDictionary *data, NSString *code, NSString *msg) {
        DLog(@"%@",data);

        
        NSArray *arr = data[@"info"];
        for (NSDictionary *dic in arr) {
            [self->_titlesArray addObject:dic[@"txt"]];
            [self->_urlArray addObject:dic[@"url"]];
            [self->_typeArray addObject:dic[@"type"]];
            [self->_ifUidArray addObject:dic[@"if_uid"]];
        }
        self->_advertScrollViewTop.titles = self->_titlesArray;

    } Fail:^(id fail) {
        
    }];
}


//代理方法
- (void)advertScrollView:(SGAdvertScrollView *)advertScrollView didSelectedItemAtIndex:(NSInteger)index {
    DLog(@"%ld",(long)index);
    NSString *type = _typeArray[index];
    NSString *ifUid = _ifUidArray[index];
    NSString *url = _urlArray[index];
    
    if ([ifUid isEqualToString:@"0"]) {
        url = [NSString stringWithFormat:@"url&uid=%@&token=%@",[Config getOwnID],[Config getOwnToken]];
    }
    
    if ([type isEqualToString:@"1"]) {
#pragma mark - 轮播图底部系统通知
//        webH5 *webVC = [[webH5 alloc]init];
//        webVC.urls = url;
//        [[MXBADelegate sharedAppDelegate] pushViewController:webVC animated:YES];

    }else{
           NSURL *URL = [NSURL URLWithString:url];
           [[UIApplication sharedApplication]openURL:URL options:@{} completionHandler:^(BOOL success) {
               
           }];
    }
}

-(void)gameBtnCreat{
    NSString *url = [NSString stringWithFormat:@"%@/appapi/?service=Mibai.getgameclass",h5url];
    [YBNetworking getWithUrl:url suc:^(NSDictionary *data, NSString *code, NSString *msg) {
        DLog(@"%@",data);
        self->hidStr = data[@"code"];
        if ([self->hidStr isEqualToString:@"1001"]) {
            self->collectionHeaderView.frame = CGRectMake(0, 0, _window_width, _window_width*0.3+20);
            [self->_collectionView reloadData];
        }else{
        self->chooseArr = data[@"info"];
        for (int i =0; i<4; i++) {
            for (int j =0;j<2 ; j++) {
                NSDictionary *dic = self->chooseArr[i * 2 + j];
                DLog(@"=====%d",i * 2 + j);
                CGFloat btnW = _window_width/4;
                CGFloat btnH = self->collectionHeaderView.frame.size.height-self->collectionHeaderView.frame.size.height*0.3-20;
                
                UIView *btmView = [[UIView alloc]initWithFrame:CGRectMake(btnW*i, (_window_width*0.3+20)+j*btnW, btnW,btnW)];
                [self->collectionHeaderView addSubview:btmView];
                
                UIButton *gameBtn = [[UIButton alloc]initWithFrame:CGRectMake(btnW/2-btnW/4, btnW/2-btnW/4, btnW/2,btnW/2)];
                [gameBtn sd_setImageWithURL:[NSURL URLWithString:dic[@"thumb"]] forState:UIControlStateNormal];
                gameBtn.tag = 1200+(i * 2 + j);
                [gameBtn addTarget:self action:@selector(gameClick:) forControlEvents:UIControlEventTouchUpInside];
                [btmView addSubview:gameBtn];
                
                UILabel *titLab = [[UILabel alloc]initWithFrame:CGRectMake(0, btnW-20, btnW, 20)];
                titLab.text = dic[@"name"];
                titLab.textColor = [UIColor grayColor];
                titLab.textAlignment = NSTextAlignmentCenter;
                titLab.font = [UIFont systemFontOfSize:12.0];
                [btmView addSubview:titLab];
            }
        }
        }
    } Fail:^(id fail) {
        
    }];
    
}

-(void)gameClick:(UIButton *)sender{
    NSDictionary *dic = self->chooseArr[sender.tag-1200];
    
    DLog(@"%ld",(long)index);
      NSString *type = dic[@"type"];
      NSString *ifUid = dic[@"if_uid"];
      NSString *url = dic[@"url"];
      
      if ([ifUid isEqualToString:@"0"]) {
          url = [NSString stringWithFormat:@"url&uid=%@&token=%@",[Config getOwnID],[Config getOwnToken]];
      }
      
      if ([type isEqualToString:@"1"]) {
          webH5 *webVC = [[webH5 alloc]init];
          webVC.urls = url;
          [[MXBADelegate sharedAppDelegate] pushViewController:webVC animated:YES];

      }else{
             NSURL *URL = [NSURL URLWithString:url];
             [[UIApplication sharedApplication]openURL:URL options:@{} completionHandler:^(BOOL success) {
                 
             }];
      }
}
/// 展示空view
#pragma mark -展示空view(没数据)
-(void)showEmptyView
{

    if (!self.EmptyLab) {
        self.EmptyLab = [[UILabel alloc]init];
        self.EmptyLab.backgroundColor = [UIColor clearColor];
        self.EmptyLab.textAlignment =  NSTextAlignmentCenter;
        self.EmptyLab.font = [UIFont systemFontOfSize:18];
        self.EmptyLab.textColor = [UIColor lightGrayColor];
        self.EmptyLab.text = @"当前没有主播在直播~";
    }
    self.EmptyLab.frame = CGRectMake(0,collectionHeaderView.height, SCREEN_WIDTH, 150);
    
    
    if (_zhuboModel.count > 0) {
        [self.EmptyLab removeFromSuperview];
    }else{
        [self.collectionView addSubview:self.EmptyLab];
    }
    
}


@end
