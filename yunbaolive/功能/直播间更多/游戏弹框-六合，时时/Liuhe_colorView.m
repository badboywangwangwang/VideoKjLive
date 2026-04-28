//
//  Liuhe_colorView.m
//  happlylive

#import "Liuhe_colorView.h"
#import "setUp_Chip.h"
#import "select_Chip.h"

@implementation Liuhe_colorView
{
    ///记录按钮
    UIButton *RecordButt;
    ///记录压中按钮
    UIButton *RecordButt1;
    UIButton *btn1;
    UIButton *btn2;
    UIButton *btn3;
    UIView   *btnV1;
    UIView   *btnV2;
    UIView   *btnV3;
    dispatch_source_t _timer;
    UILabel  *minuteLabel;
    UILabel  *secondLabel;
    select_Chip *clickView;
    setUp_Chip *setupView;
    UIButton *btnn;
    NSDictionary *betDic;
    NSString *gamePage;
    NSMutableArray *orderList;
    NSString *orderListStr;
    NSDictionary *LossDic;
    NSMutableArray *dicArr;
    UILabel *labelD;
    int index;
    UIButton *balance;
    NSMutableArray * selecdBtnArr;
    NSMutableArray * OneArr;
    NSMutableArray * TwoArr;
    NSMutableArray * ThreeArr;
    NSString * game_noStr;//游戏期号
    NSString * rule_class;//游戏类别
    UIView * TOpGameNumberView;//上期开奖view
    NSString * liveUId;
}
- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        self.backgroundColor = RGB_COLOR(@"#000000", 0.9);
        orderList = [NSMutableArray array];
        dicArr = [NSMutableArray array];
        self.mask = [[UIView alloc] initWithFrame:CGRectMake(0, 0, _window_width, _window_height)];
        TOpGameNumberView = [[UIView alloc ]init];
        TOpGameNumberView.frame = CGRectMake(0, 70, SCREEN_WIDTH, 22);
//        TOpGameNumberView.backgroundColor = [UIColor redColor];
        self.mask.backgroundColor = [UIColor whiteColor];
        self.mask.alpha = 0.1;
        [self addSubview:self.mask];
        gamePage = @"1";
        [self creatUI];
        [self addSubview:TOpGameNumberView];
    }
    return self;
}

//遮罩显示菜单页面
+ (instancetype)showOnView:(UIView *)view WithFrame:(CGRect)frame {

    Liuhe_colorView *VC = [[Liuhe_colorView alloc]initWithFrame:frame];

    VC.mask = [[UIView alloc] initWithFrame:CGRectMake(0, 0, _window_width, _window_height)];
    VC.mask.backgroundColor = [UIColor whiteColor];
    VC.mask.alpha = 0.1;

    [view addSubview:VC.mask];
    [view addSubview:VC];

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
-(void)setGametype:(NSString *)gametype{
    self.gametype =gametype;
    self.backgroundColor = RGB_COLOR(@"#000000", 0.9);
       orderList = [NSMutableArray array];
       dicArr = [NSMutableArray array];
       self.mask = [[UIView alloc] initWithFrame:CGRectMake(0, 0, _window_width, _window_height)];
       self.mask.backgroundColor = [UIColor whiteColor];
       self.mask.alpha = 0.1;
       [self addSubview:self.mask];
       gamePage = @"1";
       [self creatUI];
}
-(void)setDjsTime:(NSString *)timestr{
    if (timestr.length<1) {
        [MBProgressHUD showError:@"未获取到游戏剩余时间"];
        return;
    }
    if ([timestr isEqualToString:@"封盘中"]) {
        minuteLabel.text = @"";
    }else{
        minuteLabel.text = @"00：";
    }
    secondLabel.text = timestr;
    [clickView setDjsTIme:timestr];
}
-(void)setgame_no:(NSString *)game_no{
    if (game_no.length<1) {
        [MBProgressHUD showError:@"未获取到游戏期号"];
        return;
    }
    game_noStr = [[NSString alloc]initWithString:game_no];
    [self GetWinningresults];
    [clickView setreloadGameNo:game_no];
}
-(void)setLiveUId:(NSString *)setLiveUId{
    if (setLiveUId.length<1) {
        [MBProgressHUD showError:@"未获取到游戏主播id"];
        return;
    }
    liveUId = [[NSString alloc]initWithString:setLiveUId];
}
-(void)creatUI {
// dicArr = [[LossDic valueForKey:@"data"]valueForKey:@"info"];
    selecdBtnArr = [[NSMutableArray alloc]init];
    OneArr = [[NSMutableArray alloc]init];
    TwoArr = [[NSMutableArray alloc]init];
    ThreeArr = [[NSMutableArray alloc]init];
    NSString * cpCode = @"yflhc";
    NSArray * gameLIst = [Config getGameLIst];
    NSString * GameIcon = [[NSString alloc]init];
    for (NSDictionary * dic in gameLIst) {
        if ([cpCode isEqual:[dic objectForKey:@"cpcode"]]) {
            GameIcon = [dic objectForKey:@"icon"];
        }
    }
    UIImageView *logo = [[UIImageView alloc] initWithFrame:CGRectMake(15, 15, 45, 45)];
    [logo sd_setImageWithURL:[NSURL URLWithString:GameIcon]];
    UILabel *title = [[UILabel alloc] initWithFrame:CGRectMake(CGRectGetMaxX(logo.frame)+10, logo.frame.origin.y, 100, logo.frame.size.height)];
    title.text = @"一分六合彩";
    title.textAlignment = NSTextAlignmentLeft;
    title.textColor = [UIColor whiteColor];
    title.font = [UIFont fontWithName:@"Helvetica-Bold" size:15.0f];
    title.font = [UIFont systemFontOfSize:15.0f weight:UIFontWeightHeavy];
    //游戏规则
    UIButton * gameGZBtn = [[UIButton alloc]init];
    gameGZBtn.frame = CGRectMake(125, 15, 150, 45);
    [gameGZBtn setImage:[UIImage imageNamed:@"youxi帮助的副本"] forState:UIControlStateNormal];
    [gameGZBtn setTitle:@" 玩法规则" forState:UIControlStateNormal];
    gameGZBtn.titleLabel.font = [UIFont boldSystemFontOfSize:13];
    [gameGZBtn setTitleColor:GameGzColor forState:UIControlStateNormal];
    [gameGZBtn addTarget:self action:@selector(gamegzClick) forControlEvents:UIControlEventTouchUpInside];
    
    UIImageView *refreshIV = [[UIImageView alloc]initWithFrame:CGRectMake(CGRectGetMaxX(logo.frame)+100, logo.frame.origin.y+10, 25, 25)];
    refreshIV.userInteractionEnabled=YES;
    refreshIV.image = MTGetImage(@"refresh");
    
    UIButton *before = [UIButton buttonWithType:UIButtonTypeCustom];
    before.frame = CGRectMake(_window_width - 80, logo.frame.origin.y, 70, logo.frame.size.height);
    [before setTitle:@"上期开奖" forState:UIControlStateNormal];
    before.titleLabel.font = [UIFont fontWithName:@"Helvetica-Bold" size:12.0f];
    ///按钮文字居右
    before.contentHorizontalAlignment = UIControlContentHorizontalAlignmentRight;
    [self addSubview:refreshIV];
    [self addSubview:logo];
    [self addSubview:title];
    [self addSubview:before];
    [self addSubview:gameGZBtn];
    
    UILabel *Current = [[UILabel alloc] initWithFrame:CGRectMake(logo.frame.origin.x, CGRectGetMaxY(logo.frame)+10, 100, 30)];
    Current.text = @"本期截止：";
    Current.textAlignment = NSTextAlignmentLeft;
    Current.textColor = [UIColor whiteColor];
    Current.font = [UIFont fontWithName:@"Helvetica-Bold" size:13.0f];
    
    [self addSubview:Current];
    minuteLabel =[[UILabel alloc] initWithFrame:CGRectMake(logo.frame.origin.x+60, CGRectGetMaxY(logo.frame)+10, 100, 30)];
    minuteLabel.text = @"00：";
    minuteLabel.textColor = [UIColor redColor];
    minuteLabel.font = [UIFont fontWithName:@"Helvetica-Bold" size:13.0f];
    [self addSubview:minuteLabel];
    secondLabel = [[UILabel alloc] initWithFrame:CGRectMake(logo.frame.origin.x+80, CGRectGetMaxY(logo.frame)+10, 100, 30)];

    secondLabel.textAlignment = NSTextAlignmentLeft;
    secondLabel.textColor = [UIColor redColor];
    secondLabel.font = [UIFont fontWithName:@"Helvetica-Bold" size:13.0f];
//    [self daojishi];
    [self addSubview:secondLabel];
    
    btnn = [UIButton buttonWithType:UIButtonTypeCustom];
    btnn.frame = CGRectMake(0*(_window_width/3), CGRectGetMaxY(Current.frame)+10, _window_width/3, 35);
    [btnn setTitle:@"特码两面" forState:UIControlStateNormal];
    [btnn addTarget:self action:@selector(clickswitch:) forControlEvents:UIControlEventTouchUpInside];
    btnn.backgroundColor = RGB_COLOR(@"#000000", 0.4);
    btnn.backgroundColor = RGB_COLOR(@"#e9545e", 1);
    btnn.tag = 10000;
    btnn.titleLabel.font = [UIFont fontWithName:@"Helvetica-Bold" size:13.0f];
    RecordButt = btnn;
    UIButton *btn1 = [UIButton buttonWithType:UIButtonTypeCustom];
    btn1.tag = 20000;
    btn1.frame = CGRectMake(1*(_window_width/3), CGRectGetMaxY(Current.frame)+10, _window_width/3, 35);
    [btn1 setTitle:@"特码生肖" forState:UIControlStateNormal];
    [btn1 addTarget:self action:@selector(clickswitch2:) forControlEvents:UIControlEventTouchUpInside];
    btn1.backgroundColor = RGB_COLOR(@"#000000", 0.4);
    btn1.titleLabel.font = [UIFont fontWithName:@"Helvetica-Bold" size:13.0f];
//    RecordButt = btn1;
    UIButton *btn2 = [UIButton buttonWithType:UIButtonTypeCustom];
    btn2.tag = 30000;
    btn2.frame = CGRectMake(2*(_window_width/3), CGRectGetMaxY(Current.frame)+10, _window_width/3, 35);
    [btn2 setTitle:@"特码色波" forState:UIControlStateNormal];
    [btn2 addTarget:self action:@selector(clickswitch3:) forControlEvents:UIControlEventTouchUpInside];
    btn2.backgroundColor = RGB_COLOR(@"#000000", 0.4);
    btn2.titleLabel.font = [UIFont fontWithName:@"Helvetica-Bold" size:13.0f];
//    RecordButt = btn2;
    
    [self addSubview:btnn];
    [self addSubview:btn1];
    [self addSubview:btn2];
    UILabel *labelX = [[UILabel alloc] initWithFrame:CGRectMake(0, self.frame.size.height - 50-kHomeAreaHeight, _window_width, 1)];
    labelX.backgroundColor = RGB_COLOR(@"#333333", 1);
   
    UIButton *Betting = [UIButton buttonWithType:UIButtonTypeCustom];
    Betting.frame = CGRectMake(_window_width -90, labelX.frame.origin.y+5, 80,40);
    [Betting setTitle:@"投注" forState:UIControlStateNormal];
    Betting.backgroundColor = RGB_COLOR(@"#e9545e", 1);
    Betting.titleLabel.font = [UIFont fontWithName:@"Helvetica-Bold" size:15.0f];
    //设置圆角
    Betting.layer.cornerRadius = 20;
     //将多余的部分切掉
    Betting.layer.masksToBounds = YES;
    [Betting addTarget:self action:@selector(bettingClick:) forControlEvents:UIControlEventTouchUpInside];
    
    self.chip = [UIButton buttonWithType:UIButtonTypeCustom];
        self.chip.frame = CGRectMake(Betting.frame.origin.x - 64, Betting.frame.origin.y, 45, 45);
        [self.chip setImage:[UIImage imageNamed:@"筹码2"]
                forState:UIControlStateNormal];
        [self.chip setTitle:@"2.00" forState:0];
        [self.chip addTarget:self action:@selector(setupClick) forControlEvents:UIControlEventTouchUpInside];
       UILabel * chiplabs = [[UILabel alloc]init];
       chiplabs.frame =  CGRectMake(Betting.frame.origin.x-18, Betting.frame.origin.y+20, 10, 20);
       chiplabs.textColor = [UIColor whiteColor];
       chiplabs.text = @"▼";
       chiplabs.font = [UIFont systemFontOfSize:13];
       
        
        UIButton *Recharge = [UIButton buttonWithType:UIButtonTypeCustom];
        Recharge.frame = CGRectMake(self.chip.origin.x - 80, labelX.frame.origin.y+15, 70, 30);
        [Recharge setTitle:@"去充值" forState:UIControlStateNormal];
        Recharge.titleLabel.font = [UIFont systemFontOfSize:13.0f];

    Recharge.layer.cornerRadius = 15;
    //边框宽度
    Recharge.layer.borderWidth = 2;
    Recharge.layer.borderColor = RGB_COLOR(@"#ebbb4c", 1).CGColor;//阴影的颜色
    [Recharge addTarget:self action:@selector(goWallet) forControlEvents:UIControlEventTouchUpInside];
    
    balance = [UIButton buttonWithType:UIButtonTypeCustom];
    balance.frame = CGRectMake(3, labelX.frame.origin.y+10, SCREEN_WIDTH - Recharge.frame.origin.x -50, 40);
    NSString *totalzs =[[[[LossDic valueForKey:@"data"]valueForKey:@"rates"]valueForKey:@"tmlmdan"]valueForKey:@"totalzs"];
    [balance setTitle:totalzs forState:UIControlStateNormal];
    [balance setImage:[UIImage imageNamed:@"icon_live_gift_zsSm"] forState:UIControlStateNormal];
    balance.titleLabel.font = [UIFont fontWithName:@"Helvetica-Bold" size:15.0f];
    balance.titleLabel.textAlignment =  NSTextAlignmentLeft;
    //button图片的偏移量，距上左下右分别(10, 10, 10, 60)像素点
    //    balance.imageEdgeInsets = UIEdgeInsetsMake(10, 0, 10, 80);
    //    //button标题的偏移量，这个偏移量是相对于图片的
    //    balance.titleEdgeInsets = UIEdgeInsetsMake(0, -50, 0, 0);
       
    [self addSubview:labelX];
    [self addSubview:balance];
    [self addSubview:Recharge];
    [self addSubview:Betting];
    [self addSubview:self.chip];
    [self addSubview:chiplabs];
//    [self uiview1];
//    [self getGameGZ];
    [self->balance setTitle:[Config getcoin] forState:UIControlStateNormal];
    self->balance.contentHorizontalAlignment = UIControlContentHorizontalAlignmentLeft;
    self->balance.titleEdgeInsets = UIEdgeInsetsMake(0, 10, 0, 0);
    self->balance.imageEdgeInsets = UIEdgeInsetsMake(0, 10, 0, 0);
    [self getCoin];
//===========判断上次筹码
    NSUserDefaults *userDefaults = [NSUserDefaults standardUserDefaults];
    NSDictionary * choumadic = [userDefaults objectForKey:@"choumaDic"];
    if (choumadic.allValues>0) {
        int choumaimgtag = [[choumadic objectForKey:@"tag"] intValue];
        NSString * choumatitle = [choumadic objectForKey:@"title"];
        if (choumaimgtag==107) {
            [self.chip setImage:nil forState:UIControlStateNormal];
            [self.chip setBackgroundImage:[UIImage imageNamed:@"筹码自定义"]
                    forState:UIControlStateNormal];
            [self.chip setTitle:choumatitle forState:0];
            [self.chip setTitleColor:[UIColor grayColor] forState:UIControlStateNormal];
            self.chip.titleLabel.font = [UIFont systemFontOfSize:5];
        }else{
            NSArray * imgarr=@[@"筹码2",@"筹码5",@"筹码10",@"筹码50",@"筹码100",@"筹码200",@"筹码500",@"筹码自定义"];
            NSArray * numbarr =@[@"2.00",@"5.00",@"10.00",@"50.00",@"100.00",@"200.00",@"500.00",@""];
            [self.chip setImage:[UIImage imageNamed:[NSString stringWithFormat:@"%@",imgarr[choumaimgtag-100]]]
                    forState:UIControlStateNormal];
            [self.chip setTitle:numbarr[choumaimgtag-100] forState:0];
        }
    }
}

#pragma mark - 点击游戏规则
-(void)gamegzClick{
    [self.delegate LiuhePushGameHelp];
}

#pragma mark - GameType 1:一分六合彩 2:一分快三 3：一分时时彩
-(void)uiview1{

    btnV1 = [[UIView alloc]initWithFrame:CGRectMake(2, CGRectGetMaxY(btnn.frame)+2, _window_width-4, balance.y-btnn.y-btnn.height-4)];
    int totalColums = (int)OneArr.count;
    CGFloat margin = (_window_width - totalColums *60+15)/(totalColums+1);
    [self addSubview:btnV1];
//        NSArray *arr1 = @[@"大",@"小",@"单",@"双"];
        for (int i = 0; i < OneArr.count; i ++) {
            int row = i/totalColums;
            int col = i%totalColums;
            CGFloat X = margin + col*(49+margin+10);
//            CGFloat Y = row * (49 + margin+20)+30;
            NSDictionary * dic = OneArr[i];
            NSString * rule_code = [dic objectForKey:@"rule_code"];//内容
            NSString * odds = [dic objectForKey:@"odds"];//赔率
            btn1 = [UIButton buttonWithType:UIButtonTypeCustom];
            btn1.frame = CGRectMake(X, btnV1.height/2-(49/2)-20, 49, 49);
            [btn1 setTitle:rule_code forState:UIControlStateNormal];
            [btn1 setTitleColor:RGB_COLOR(@"#984642", 1) forState:UIControlStateNormal];
            btn1.tag = 101+i;
             //设置圆角
            btn1.layer.cornerRadius = 5;
             //将多余的部分切掉
            btn1.layer.masksToBounds = YES;
            btn1.backgroundColor = [UIColor whiteColor];
            btn1.titleLabel.font = [UIFont systemFontOfSize:21];
            [btn1 addTarget:self action:@selector(clickSelection:) forControlEvents:UIControlEventTouchUpInside];
             labelD = [UILabel new];
            labelD.frame = CGRectMake(X, btnV1.height/2-(49/2)+49+8-20, 49, 15);
             [btnV1 addSubview:labelD];
             labelD.text = odds;
             labelD.textColor=[UIColor whiteColor];
             labelD.textAlignment = NSTextAlignmentCenter;
             labelD.font=[UIFont systemFontOfSize:12];
             [btnV1 addSubview:btn1];
            
        }
}
-(void)uiview2{
    btnV2 = [[UIView alloc]initWithFrame:CGRectMake(2, CGRectGetMaxY(btnn.frame)+2, _window_width-4, balance.y-btnn.y-btnn.height-4)];
    [self addSubview:btnV2];
        int totalColums = 6;
        CGFloat margin = (_window_width - totalColums *60+15)/(totalColums+1);
//        NSArray *arr2 = @[@"鼠",@"牛",@"虎",@"兔",@"龙",@"蛇",@"马",@"羊",@"猴",@"鸡",@"狗",@"猪"];
            for (int i = 0; i < TwoArr.count; i ++) {
                NSDictionary * dic = TwoArr[i];
                NSString * rule_code = [dic objectForKey:@"rule_code"];//内容
                NSString * odds = [dic objectForKey:@"odds"];//赔率
                btn2 = [UIButton buttonWithType:UIButtonTypeCustom];
                [btn2 setTitle:rule_code forState:UIControlStateNormal];
                [btn2 setTitleColor:RGB_COLOR(@"#984642", 1) forState:UIControlStateNormal];
                //设置圆角
                btn2.layer.cornerRadius = 5;
                //将多余的部分切掉
                btn2.layer.masksToBounds = YES;
                btn2.backgroundColor = [UIColor whiteColor];
                btn2.titleLabel.font = [UIFont systemFontOfSize:21];
                [btn2 addTarget:self action:@selector(clickSelection:) forControlEvents:UIControlEventTouchUpInside];
                btn2.tag = 201+i;
                int row = i/totalColums;
                int col = i%totalColums;
                CGFloat X = margin + col*(49+margin+10);
                CGFloat Y = row * (49 + margin+20)+30-10-5;
                btn2.frame = CGRectMake(X,Y,49,49);
                UILabel *labelD = [UILabel new];
                labelD.frame = CGRectMake(X, Y+49+8,49, 15);
                labelD.text=odds;
                labelD.textColor=[UIColor whiteColor];
                labelD.textAlignment = NSTextAlignmentCenter;
                labelD.font=[UIFont systemFontOfSize:12];
                [btnV2 addSubview:labelD];
                [btnV2 addSubview:btn2];
                
            }
    
}
-(void)uiview3{
     btnV3 = [[UIView alloc]initWithFrame:CGRectMake(2, CGRectGetMaxY(btnn.frame)+2, _window_width-4, balance.y-btnn.y-btnn.height-4)];
    int totalColums = (int)ThreeArr.count;
    CGFloat margin = (_window_width - totalColums *60+15)/(totalColums+1);
     [self addSubview:btnV3];
//        NSArray *arr3 = @[@"红",@"绿",@"蓝"];
        for (int i = 0; i < ThreeArr.count; i ++) {
            int col = i%totalColums;
            CGFloat X = margin + col*(49+margin+10);
            NSDictionary * dic = ThreeArr[i];
            NSString * rule_code = [dic objectForKey:@"rule_code"];//内容
            NSString * odds = [dic objectForKey:@"odds"];//赔率
       btn3 = [UIButton buttonWithType:UIButtonTypeCustom];
       [btn3 setTitle:rule_code forState:UIControlStateNormal];
       [btn3 setTitleColor:RGB_COLOR(@"#984642", 1) forState:UIControlStateNormal];
       //设置圆角
       btn3.layer.cornerRadius = 5;
       //将多余的部分切掉
       btn3.layer.masksToBounds = YES;
       btn3.backgroundColor = [UIColor whiteColor];
       btn3.titleLabel.font = [UIFont systemFontOfSize:21];
       [btn3 addTarget:self action:@selector(clickSelection:) forControlEvents:UIControlEventTouchUpInside];
        btn3.frame = CGRectMake(X, btnV3.height/2-25-20, 49,49);
       btn3.tag = 301+i;
       UILabel *labelD = [UILabel new];
       labelD.textAlignment = NSTextAlignmentCenter;
       labelD.frame = CGRectMake(X, btnV3.height/2-25+49+10-20, 49,15);
       labelD.textColor=[UIColor whiteColor];
       labelD.font=SYS_Font(12);
       labelD.text=odds;
       [btnV3 addSubview:labelD];
       [btnV3 addSubview:btn3];
            
      }
}
#pragma mark -切换
-(void)clickswitch:(UIButton *)btn {
    [selecdBtnArr removeAllObjects];
//    [self uiview1];
//    [btnV2 removeFromSuperview];
//    [btnV3 removeFromSuperview];
    btnV1.hidden = NO;
    btnV2.hidden = YES;
    btnV3.hidden = YES;
    btn.backgroundColor = RGB_COLOR(@"#e9545e", 1);
    //设置圆
    RecordButt.layer.cornerRadius = 0;
    RecordButt.layer.masksToBounds = YES;
    RecordButt.backgroundColor = RGB_COLOR(@"#000000", 0.4);
    RecordButt = btn;
    NSDictionary *onedic = [self->OneArr firstObject];
    rule_class = [onedic objectForKey:@"rule_class"];

}
-(void)clickswitch2:(UIButton *)btn {
    [selecdBtnArr removeAllObjects];
//    [self uiview2];
//    [btnV1 removeFromSuperview];
//    [btnV3 removeFromSuperview];
    btnV1.hidden = YES;
    btnV2.hidden = NO;
    btnV3.hidden = YES;
btnn.backgroundColor = RGB_COLOR(@"#000000", 0.4);
    btn.backgroundColor = RGB_COLOR(@"#e9545e", 1);
    //设置圆角
    RecordButt.layer.cornerRadius = 0;
    RecordButt.layer.masksToBounds = YES;
    RecordButt.backgroundColor = RGB_COLOR(@"#000000", 0.4);
    RecordButt = btn;
    NSDictionary *onedic = [self->TwoArr firstObject];
    rule_class = [onedic objectForKey:@"rule_class"];

}
-(void)clickswitch3:(UIButton *)btn {
    [selecdBtnArr removeAllObjects];
//     [self uiview3];
//     [btnV1 removeFromSuperview];
//     [btnV2 removeFromSuperview];
    btnV1.hidden = YES;
    btnV2.hidden = YES;
    btnV3.hidden = NO;
    btn.backgroundColor = RGB_COLOR(@"#e9545e", 1);
  btnn.backgroundColor = RGB_COLOR(@"#000000", 0.4);
    RecordButt.layer.cornerRadius = 0;
    RecordButt.layer.masksToBounds = YES;
    RecordButt.backgroundColor = RGB_COLOR(@"#000000", 0.4);
    RecordButt = btn;
    NSDictionary *onedic = [self->ThreeArr firstObject];
    rule_class = [onedic objectForKey:@"rule_class"];

}
#pragma mark - 去充值
-(void)goWallet{
    NSLog(@"点击去充值!");
    [self.delegate LiuhePushRechargeAmountView];
}
#pragma mark -点击压中
-(void)clickSelection:(UIButton *)btn {
    //RecordButt 顶部 10000 20000 30000
   if (btn.selected) {
           btn.backgroundColor = [UIColor whiteColor];
           [btn setTitleColor:RGB_COLOR(@"#984642", 1) forState:UIControlStateNormal];
           [selecdBtnArr removeObject:[NSString stringWithFormat:@"%@",btn.titleLabel.text]];
       } else {
           btn.backgroundColor = [UIColor redColor];
           [btn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
            [selecdBtnArr addObject:[NSString stringWithFormat:@"%@",btn.titleLabel.text]];
   //        RecordButt1 = btn;
       }
    btn.selected = !btn.selected;
    
//    [selecdBtnArr addObject:[NSString stringWithFormat:@"%@",btn.titleLabel.text]];

}
-(void)setValue:(UIImage *)img{
    [self.chip setImage:img forState:0];
}
-(void)setupClick{
     __block Liuhe_colorView *strongBlock = self;
    setupView = [[setUp_Chip alloc]initWithFrame:CGRectMake(0, 0, _window_width, _window_height)];
    setupView.selecBlock = ^(NSDictionary * _Nonnull dic) {
        NSLog(@"收到选择筹码BLock = %@",dic);
        int imgtag = [[dic objectForKey:@"tag"] intValue];
        NSString * title = [dic objectForKey:@"title"];
        if (imgtag==107) {
            [strongBlock.chip setImage:nil forState:UIControlStateNormal];
            [strongBlock.chip setBackgroundImage:[UIImage imageNamed:@"筹码自定义"]
                    forState:UIControlStateNormal];
            [strongBlock.chip setTitle:title forState:0];
            [strongBlock.chip setTitleColor:[UIColor grayColor] forState:UIControlStateNormal];
            strongBlock.chip.titleLabel.font = [UIFont systemFontOfSize:5];
        }else{
            NSArray * imgarr=@[@"筹码2",@"筹码5",@"筹码10",@"筹码50",@"筹码100",@"筹码200",@"筹码500",@"筹码自定义"];
            NSArray * numbarr =@[@"2.00",@"5.00",@"10.00",@"50.00",@"100.00",@"200.00",@"500.00",@""];
            [strongBlock.chip setImage:[UIImage imageNamed:[NSString stringWithFormat:@"%@",imgarr[imgtag-100]]]
                    forState:UIControlStateNormal];
            [strongBlock.chip setTitle:numbarr[imgtag-100] forState:0];
        }
        
    };
    [self addSubview:setupView];
}
-(void)bettingClick:(UIButton *)btn {
    NSMutableArray *newArray = [NSMutableArray array];
       for (NSString *str in selecdBtnArr) {
           if (![newArray containsObject:str]) {
               [newArray addObject:str];
           }
       }
    
    if (newArray.count>0 ) {
        if ([secondLabel.text isEqualToString:@"封盘中"]) {
            [MBProgressHUD showError:@"封盘中！请等待下一轮！"];
            return;
        }
        NSLog(@"顶部 = %@",RecordButt.titleLabel.text);
        NSMutableArray * bettArr = [[NSMutableArray alloc]init];
        for (int i =0; i<newArray.count; i++) {
            NSDictionary * dic = @{@"title":RecordButt.titleLabel.text,@"info":newArray[i],@"money":self.chip.titleLabel.text,@"price":balance.titleLabel.text};
            [bettArr addObject:dic];
        }
        clickView = [select_Chip new];
        clickView.seledArr = bettArr;
        clickView.gameName =@"一分六合彩";
        clickView.game_no = game_noStr;
        clickView.rule_class = rule_class;
        clickView.liveUID = liveUId;
         [clickView setreloadGameNo:game_noStr];
        //        clickView.betString = RecordButt.titleLabel.text;//顶部3栏
        //        clickView.recordStr = RecordButt1.titleLabel.text;//投注内容
        //        clickView.priceStr = balance.titleLabel.text;
        //        clickView.betpriceStr = self.chip.titleLabel.text;// 金额
        [self addSubview:clickView];
        clickView.backgroundColor = [UIColor whiteColor];
        [clickView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.mas_equalTo(0);
        make.left.mas_equalTo(0);
        make.width.mas_equalTo(SCREEN_WIDTH);
        make.height.mas_equalTo(500);
        }];
        self.backgroundColor = [UIColor blackColor];
         __block Liuhe_colorView *strongBlock = self;
        clickView.SelectBlock = ^(NSDictionary * _Nonnull dic) {
            [strongBlock.delegate LiuheSelect:dic];
            [strongBlock removeSelfMaskView];
            [strongBlock getCoin];
        };
        
    }else{
         [MBProgressHUD showError:@"请选择下注项！"];
    }
}

#pragma mark - 获取游戏规则

-(void)setGameInfo:(NSDictionary *)gameinfoDic{
     NSArray * infoArr = [gameinfoDic objectForKey:@"info"];
    for (NSDictionary  * gamedic in infoArr) {
        NSString * title =[gamedic objectForKey:@"rule_title"];
        if ([title isEqualToString:@"特码两面"]) {
            [self->OneArr addObject:gamedic];
        }else if ([title isEqualToString:@"特码生肖"]){
            [self->TwoArr addObject:gamedic];
        }else if ([title isEqualToString:@"特码波色"]){
            [self->ThreeArr addObject:gamedic];
        }
    }
    [self uiview1];
    [self uiview2];
    [self uiview3];
    btnV1.hidden = NO;
    btnV2.hidden = YES;
    btnV3.hidden = YES;
    NSDictionary *onedic = [self->OneArr firstObject];
    self->rule_class = [onedic objectForKey:@"rule_class"];
}
//上期投注开奖
#pragma mark - 获取开奖结果 发送socket
-(void)GetWinningresults{
    NSString * OldLessueNum = [NSString calculateBySubtractingMinuend:game_noStr subtractorNumber:@"1"];
    //Api/game/getresulinfo  cpcode ---游戏标 Issueno--期号
    [YBToolClass postH5NetworkWithUrl:@"Api/game/getresultinfo" andParameter:@{@"cpcode":@"yflhc",@"issueno":OldLessueNum,@"liveuid":liveUId} success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        NSLog(@"broadcast-获取开奖结果 = %@",info);
        NSDictionary * dicinfo = info;
        NSDictionary * gameinfo = [dicinfo objectForKey:@"info"];
        NSString * luckstr =[gameinfo objectForKey:@"kjresult"];
        NSLog(@"上一期开奖号码：%@",luckstr);
        NSArray * luckNumberArr = [luckstr componentsSeparatedByString:@","];
        [self->TOpGameNumberView removeAllSubViews];
        [self CreateAfterGameLuckNumber:luckNumberArr];
    } fail:^{
        
    }];
}
#pragma mark - 获取账户金额
-(void)getCoin{
    [YBToolClass postNetworkWithUrl:@"Live.getCoin" andParameter:nil success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        if(code == 0 )
        {
            NSDictionary *infoDic = info ;
            LiveUser *user = [Config myProfile];
            NSString * coinstr = [NSString stringWithFormat:@" %@",[infoDic valueForKey:@"coin"]];
            user.coin = [NSString stringWithFormat:@"%@",[infoDic valueForKey:@"coin"]];
            [Config updateProfile:user];
            [self->balance setTitle:coinstr forState:UIControlStateNormal];
            self->balance.contentHorizontalAlignment = UIControlContentHorizontalAlignmentLeft;
            self->balance.titleEdgeInsets = UIEdgeInsetsMake(0, 10, 0, 0);
            self->balance.imageEdgeInsets = UIEdgeInsetsMake(0, 10, 0, 0);
        }

    } fail:^{
        
    }];
}

-(void)CreateAfterGameLuckNumber:(NSArray *)numbarr{
    NSInteger coutarr =  numbarr.count;
    coutarr+=1;
    for (int i = 0; i < coutarr; i ++) {
        NSString * luckstr = [NSString stringWithFormat:@"%@",numbarr[i]];
        UILabel *Number = [[UILabel alloc] initWithFrame:CGRectMake((_window_width-20-8*25)+i*(22+3), 0, 22, 22)];
        //设置圆角
        Number.layer.cornerRadius = 5;
        Number.text = luckstr;
         //将多余的部分切掉
        Number.layer.masksToBounds = YES;
        Number.textColor = [UIColor whiteColor];
        Number.textAlignment = NSTextAlignmentCenter;
        Number.font = [UIFont systemFontOfSize:13.0f];
        if (i < coutarr-2) {
            Number.text = [NSString stringWithFormat:@"%@",numbarr[i]];
            int numbkk = [numbarr[i] intValue];
    
            if (numbkk==1 || numbkk==2 || numbkk==7 || numbkk ==8 ||numbkk==12 ||numbkk==13 ||numbkk==18 || numbkk==19 || numbkk==23 || numbkk==24 ||numbkk==29 || numbkk==30 ||numbkk==34 || numbkk==35 || numbkk==40 || numbkk==45 ||numbkk ==46) {
                Number.backgroundColor =GameRedColor;
            }else if (numbkk  == 5 || numbkk ==6 || numbkk == 11 ||numbkk == 16 || numbkk == 17 || numbkk == 21 || numbkk ==22 || numbkk == 27 || numbkk == 28 || numbkk== 32 || numbkk == 33 || numbkk == 38 || numbkk ==39 || numbkk == 43 || numbkk == 44 || numbkk ==49 ) {
                Number.backgroundColor = GameGrenColor;
            }else {
                Number.backgroundColor = GameBlueColor;
            }
            
        }else if (i == coutarr-2){
           Number.text = @"+";
           Number.font = [UIFont fontWithName:@"Helvetica-Bold" size:15];
           Number.textColor = [UIColor whiteColor];
        }
        else {
           Number.text = [NSString stringWithFormat:@"%@",[numbarr lastObject]];
           int numbkk = [[numbarr lastObject] intValue];
           if (numbkk==1 || numbkk==2 || numbkk==7 || numbkk ==8 ||numbkk==12 ||numbkk==13 ||numbkk==18 || numbkk==19 || numbkk==23 || numbkk==24 ||numbkk==29 || numbkk==30 ||numbkk==34 || numbkk==35 || numbkk==40 || numbkk==45 ||numbkk ==46) {
               Number.backgroundColor =GameRedColor;
           }else if (numbkk  == 5 || numbkk ==6 || numbkk == 11 ||numbkk == 16 || numbkk == 17 || numbkk == 21 || numbkk ==22 || numbkk == 27 || numbkk == 28 || numbkk== 32 || numbkk == 33 || numbkk == 38 || numbkk ==39 || numbkk == 43 || numbkk == 44 || numbkk ==49 ) {
               Number.backgroundColor = GameGrenColor;
           }else {
               Number.backgroundColor = GameBlueColor;
           }
        }
        
        [TOpGameNumberView addSubview:Number];
    }
}
@end


