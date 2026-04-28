//
//  select_Chip.m
//  happlylive
//
//  Created by mac on 2020/4/20.
//  Copyright © 2020 cat. All rights reserved.
//

#import "select_Chip.h"
#import "begViewCell.h"
#import "TztableCell.h"
@implementation select_Chip

{
    UIButton *deleBtn;
    UIButton *beg1Btn;
     UIButton *beg2Btn;
     UIButton *beg5Btn;
     UIButton *beg10Btn;
     UIButton *beg20Btn;
    UIButton *querenBeg;
    UILabel *numBet;
    UILabel *moneylb;
    UILabel *blanceLb;
    UIButton *selectBeg;
    NSMutableArray *array;
    UITableView *table;
    UIAlertController *alertController;
    UITextField *codetextfield;
    NSString *gamePage;
    NSDictionary *betDic;
    NSMutableArray *listArr;
    NSMutableArray *orderList;
    NSString *orderListStr;
    NSDictionary *perDic;
    NSDictionary *listDic;
    NSDictionary *banlanceDic;
    UILabel * topViewLab;
    NSString * reloadgame_no;//期号
    NSString * reloadDJSTime;//倒计时
    NSString * CellPrice;//cell选中的倍数
    int index;
}

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        self.backgroundColor = [UIColor whiteColor];
        [self creatUI];
        [self CreateTopView];
        [self uitableView];
        [self banlanceLoad];
        listDic=[[NSMutableDictionary alloc]init];
        listArr = [NSMutableArray array];
        orderList = [NSMutableArray array];
    }
    return self;
}

+(instancetype)showOnView:(UIView *)view WithFrame:(CGRect)frame{
    select_Chip *VC = [[select_Chip alloc]initWithFrame:frame];
    VC.mask = [[UIView alloc]initWithFrame:CGRectMake(0, 0, _window_width, _window_height)];
    VC.mask.backgroundColor = [UIColor blackColor];
    VC.mask.alpha = 0.1;
    [view addSubview:VC];
    [view addSubview:VC.mask];
    return VC;
}
-(void)drawRect:(CGRect)rect{
    [self addDanjiTap];
}
-(void)addDanjiTap{
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc]initWithTarget:self action:@selector(removeSelfMaskView)];
    [self.mask addGestureRecognizer:tap];
}
-(void)removeSelfMaskView{
    [self.mask removeFromSuperview];
    [self removeFromSuperview];
}
-(void)uitableView{
    table = [[UITableView alloc]initWithFrame:CGRectMake(0,90, SCREEN_WIDTH, 300-90)style:UITableViewStylePlain];
//    [table registerClass:[begViewCell class] forCellReuseIdentifier:@"TztableCell"];
    table.estimatedRowHeight = 200;
    table.rowHeight = UITableViewAutomaticDimension;
    table.delegate = self;
    table.dataSource = self;
    table.backgroundColor = [UIColor whiteColor];
    table.tableFooterView= [[UIView alloc]init];
    [table registerNib:[UINib nibWithNibName:@"TztableCell" bundle:nil] forCellReuseIdentifier:@"sscell"];
    [self addSubview:table];
    [table mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(0);
        make.right.mas_equalTo(0);
        make.top.mas_equalTo(90);
        make.bottom.mas_equalTo(self->beg1Btn.mas_topMargin).offset(-10);
    }];
}
-(void)CreateTopView{
   topViewLab = [[UILabel alloc]initWithFrame:CGRectMake(0, 50, SCREEN_WIDTH, 40)];
    topViewLab.backgroundColor = [UIColor groupTableViewBackgroundColor];
//    topViewLab.text = [NSString stringWithFormat:@"%@距离200000000期 封盘：45s",self.gameName];
    topViewLab.textAlignment = NSTextAlignmentCenter;
    topViewLab.font = [UIFont systemFontOfSize:12];
    topViewLab.textColor = [UIColor darkTextColor];
    [self addSubview:topViewLab];
}
-(void)setDjsTIme:(NSString *)time{
    reloadDJSTime = time;
    if ([time isEqualToString:@"封盘中"]) {
        topViewLab.text = [NSString stringWithFormat:@"%@距离%@期 封盘：%@",self.gameName,reloadgame_no,reloadDJSTime];
    }else{
        topViewLab.text = [NSString stringWithFormat:@"%@距离%@期 封盘：%@s",self.gameName,reloadgame_no,reloadDJSTime];
    }
}
-(void)setreloadGameNo:(NSString *)gameNo{
    reloadgame_no = gameNo;
}
-(void)setCellBlockPrice:(NSString *)Price{
    CellPrice = Price;
    [beg1Btn setTitleColor:[UIColor blackColor] forState:0];
    beg1Btn.backgroundColor = [UIColor whiteColor];
    [beg2Btn setTitleColor:[UIColor blackColor] forState:0];
    beg2Btn.backgroundColor = [UIColor whiteColor];
    [beg5Btn setTitleColor:[UIColor blackColor] forState:0];
    beg5Btn.backgroundColor = [UIColor whiteColor];
    [beg10Btn setTitleColor:[UIColor blackColor] forState:0];
    beg10Btn.backgroundColor = [UIColor whiteColor];
    [beg20Btn setTitleColor:[UIColor blackColor] forState:0];
    beg20Btn.backgroundColor = [UIColor whiteColor];
    selectBeg =  nil;
    NSUserDefaults * defaults = [NSUserDefaults standardUserDefaults];
    [defaults setObject:Price forKey:@"tjbsNumb"];
    [defaults synchronize];
    if ([Price intValue]==1) {
         [self clickSelectBeg:beg1Btn];//莫认选中一倍
    }else if ([Price intValue]==2){
         [self clickSelectBeg:beg2Btn];//莫认选中一倍
    }else if ([Price intValue]==5){
         [self clickSelectBeg:beg5Btn];//莫认选中一倍
    }else if ([Price intValue]==10){
         [self clickSelectBeg:beg10Btn];//莫认选中一倍
    }else if ([Price intValue]==20){
         [self clickSelectBeg:beg20Btn];//莫认选中一倍
    }
}

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{

    return self.seledArr.count;
}
-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    TztableCell *cell = [tableView dequeueReusableCellWithIdentifier:@"sscell"];
    NSDictionary * dic = self.seledArr[indexPath.row];

//        moneylb.text = [dic objectForKey:@"money"];//金额
        _betpriceStr = [dic objectForKey:@"money"];//金额
        cell.infoLab.text = [dic objectForKey:@"info"];//内容
//    cell.infoLab.text = reloadDJSTime;//内容
    NSString * desc = [dic objectForKey:@"desc"];
    if (desc.length>0) {
        cell.titleLab.text = desc;
    }else{
         cell.titleLab.text =[NSString stringWithFormat:@"%@ -%@",self.gameName, [dic objectForKey:@"title"]];
    }
        cell.beishuLab.text = [NSString stringWithFormat:@"1注%@倍",selectBeg.titleLabel.text];
        cell.moneyLab.text =  [NSString stringWithFormat:@"%@ X %@倍",[dic objectForKey:@"money"],selectBeg.titleLabel.text];
    
    return cell;
}
-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath{
//    if (indexPath.row ==0) {
//        return 44;
//    }
    return 60;
}
-(void)changeBegView{
    alertController = [UIAlertController alertControllerWithTitle:YZMsg(@"修改单注筹码") message:@""preferredStyle:UIAlertControllerStyleAlert];
      [alertController addTextFieldWithConfigurationHandler:^(UITextField * _Nonnull textField) {
          textField.placeholder = YZMsg(@"请输入要修改的筹码");
          codetextfield = textField;
      }];
      //修改按钮的颜色，同上可以使用同样的方法修改内容，样式
      UIAlertAction *defaultAction = [UIAlertAction actionWithTitle:YZMsg(@"确定")style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
          if (codetextfield.text.length == 0) {
            [MBProgressHUD showError:YZMsg(@"筹码不能为零")];
              return;
          }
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
      dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.49 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
          [codetextfield resignFirstResponder];
      });
}
-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    [table deselectRowAtIndexPath:indexPath animated:YES];
}
-(void) tableView:(UITableView *)tableView willDisplayCell:(UITableViewCell *)cell forRowAtIndexPath:(NSIndexPath *)indexPath{
    if([indexPath row] == ((NSIndexPath*)[[tableView indexPathsForVisibleRows] lastObject]).row){
        dispatch_async(dispatch_get_main_queue(),^{
            NSLog(@"tableview加载完成！！！");
            NSInteger moneynumb = self.seledArr.count * [self->_betpriceStr intValue];
            self->moneylb.text = [NSString stringWithFormat:@"%ld.00",(long)moneynumb];
            self->numBet.text = [NSString stringWithFormat:@"%lu",(unsigned long)self.seledArr.count];
            NSInteger newmoney = [self->_betpriceStr intValue] * selectBeg.tag;
            NSInteger newallMoney = newmoney * self.seledArr.count;
            self->moneylb.text=  [NSString stringWithFormat:@"%ld.00",(long)newallMoney];
        });
    }
}
-(void)creatUI{
    UILabel *titleLb = [[UILabel alloc]initWithFrame:CGRectMake(SCREEN_WIDTH/2-30, 10, 100, 45)];
    titleLb.font = [UIFont fontWithName:@"Helvetica-Bold" size:18.0f];
    titleLb.font = [UIFont systemFontOfSize:18.0f weight:UIFontWeightHeavy];
    titleLb.textColor = [UIColor blackColor];
    titleLb.textAlignment = NSTextAlignmentCenter;
    titleLb.text = @"确认投注";
    [self addSubview:titleLb];
    deleBtn = [[UIButton alloc]init];
    deleBtn.backgroundColor = [UIColor whiteColor];
    deleBtn.frame = CGRectMake(SCREEN_WIDTH-50, 15, 30, 30);
    [self addSubview:deleBtn];
    [deleBtn setImage:[UIImage imageNamed:@"closeBtnImg"]
    forState:0];
    deleBtn.userInteractionEnabled=YES;
    [deleBtn addTarget:self action:@selector(dismissSheet) forControlEvents:UIControlEventTouchUpInside];

//    beg1Btn = [[UIButton alloc]initWithFrame:CGRectMake(20, SCREEN_HEIGHT/2-kHomeAreaHeight-50, 60, 40)];
    beg1Btn = [[UIButton alloc]initWithFrame:CGRectMake(20, (self.y+self.height)-50, 60, 40)];
    [self addSubview:beg1Btn];
    [beg1Btn mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(20);
        make.width.mas_equalTo(60);
        make.height.mas_equalTo(40);
        make.bottom.mas_equalTo(-(60+kHomeAreaHeight));
    }];
    [beg1Btn setTitle:@"1" forState:0];
    [beg1Btn setTitleColor:[UIColor blackColor] forState:0];
    beg1Btn.backgroundColor = [UIColor whiteColor];
    beg1Btn.layer.cornerRadius=5;
    beg1Btn.layer.borderWidth=0.5;
    beg1Btn.layer.borderColor= [UIColor grayColor].CGColor;
    [beg1Btn addTarget:self action:@selector(clickSelectBeg:) forControlEvents:UIControlEventTouchUpInside];
    beg1Btn.tag = 1;
//    selectBeg =  beg1Btn;
//    [self clickSelectBeg:beg1Btn];//莫认选中一倍
    beg2Btn = [UIButton new];
    [self addSubview:beg2Btn];
    [beg2Btn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.mas_equalTo(60);
        make.height.mas_equalTo(40);
        make.left.mas_equalTo(beg1Btn.mas_right).with.offset(10);
        make.bottom.mas_equalTo(beg1Btn);
    }];
    [beg2Btn setTitle:@"2" forState:0];
    [beg2Btn setTitleColor:[UIColor blackColor] forState:0];
    beg2Btn.backgroundColor = [UIColor whiteColor];
    beg2Btn.layer.cornerRadius=5;
    beg2Btn.layer.borderWidth=0.5;
    beg2Btn.tag=2;
    beg2Btn.layer.borderColor= [UIColor grayColor].CGColor;
    [beg2Btn addTarget:self action:@selector(clickSelectBeg:) forControlEvents:UIControlEventTouchUpInside];

    beg5Btn = [UIButton new];
    [self addSubview:beg5Btn];
    [beg5Btn mas_makeConstraints:^(MASConstraintMaker *make) {
       make.width.mas_equalTo(60);
        make.height.mas_equalTo(40);
        make.left.mas_equalTo(beg2Btn.mas_right).with.offset(10);
        make.bottom.mas_equalTo(beg2Btn);
    }];
    [beg5Btn setTitle:@"5" forState:0];
    [beg5Btn setTitleColor:[UIColor blackColor] forState:0];
    beg5Btn.backgroundColor = [UIColor whiteColor];
    beg5Btn.layer.cornerRadius=5;
    beg5Btn.layer.borderWidth=0.5;
    beg5Btn.tag = 5;
    beg5Btn.layer.borderColor= [UIColor grayColor].CGColor;
    [beg5Btn addTarget:self action:@selector(clickSelectBeg:) forControlEvents:UIControlEventTouchUpInside];

    beg10Btn = [UIButton new];
    [self addSubview:beg10Btn];
    [beg10Btn mas_makeConstraints:^(MASConstraintMaker *make) {
       make.width.mas_equalTo(60);
        make.height.mas_equalTo(40);
        make.left.mas_equalTo(beg5Btn.mas_right).with.offset(10);
        make.bottom.mas_equalTo(beg5Btn);
    }];
    [beg10Btn setTitle:@"10" forState:0];
    [beg10Btn setTitleColor:[UIColor blackColor] forState:0];
    beg10Btn.backgroundColor = [UIColor whiteColor];
    beg10Btn.layer.cornerRadius=5;
    beg10Btn.layer.borderWidth=0.5;
    beg10Btn.tag=10;
    beg10Btn.layer.borderColor= [UIColor grayColor].CGColor;
    [beg10Btn addTarget:self action:@selector(clickSelectBeg:) forControlEvents:UIControlEventTouchUpInside];

    beg20Btn = [UIButton new];
    [self addSubview:beg20Btn];
    [beg20Btn mas_makeConstraints:^(MASConstraintMaker *make) {
       make.width.mas_equalTo(60);
        make.height.mas_equalTo(40);
        make.left.mas_equalTo(beg10Btn.mas_right).with.offset(10);
        make.bottom.mas_equalTo(beg10Btn);
    }];
    [beg20Btn setTitle:@"20" forState:0];
    [beg20Btn setTitleColor:[UIColor blackColor] forState:0];
    beg20Btn.backgroundColor = [UIColor whiteColor];
    beg20Btn.layer.cornerRadius=10;
    beg20Btn.layer.borderWidth=0.5;
    beg20Btn.tag = 20;
    beg20Btn.layer.borderColor= [UIColor grayColor].CGColor;
    [beg20Btn addTarget:self action:@selector(clickSelectBeg:) forControlEvents:UIControlEventTouchUpInside];

    numBet = [UILabel new];
    [self addSubview:numBet];
    numBet.sd_layout
    .topSpaceToView(beg1Btn, 10)
    .leftSpaceToView(self, 15)
    .widthIs(15)
    .heightIs(15);
//    numBet.text = @"1";
    numBet.text = [NSString stringWithFormat:@"%lu",(unsigned long)self.seledArr.count];
    numBet.textColor = [UIColor redColor];
    numBet.font=SYS_Font(14);
    UILabel *banlance=[UILabel new];
    [self addSubview:banlance];
    banlance.sd_layout
    .topSpaceToView(numBet, 15)
    .leftSpaceToView(self, 15)
    .widthIs(50)
    .heightIs(15);
    banlance.text = @"余额:";
    banlance.textColor = [UIColor blackColor];
    banlance.font=SYS_Font(12);
    blanceLb = [UILabel new];
    [self addSubview:blanceLb];
    
    blanceLb.sd_layout
    .topSpaceToView(numBet, 15)
    .leftSpaceToView(self, 50)
    .widthIs(160)
    .heightIs(15);
    blanceLb.text = [Config getcoin];
    blanceLb.textColor = [UIColor redColor];
    blanceLb.font=SYS_Font(12);
    UILabel *beg = [UILabel new];
    [self addSubview:beg];
    beg.sd_layout
    .topSpaceToView(beg1Btn, 10)
    .leftSpaceToView(numBet, 2)
    .widthIs(15)
    .heightIs(15);
    beg.text = @"注";
    beg.textColor = [UIColor blackColor];
    beg.font=SYS_Font(14);
    UILabel *total = [UILabel new];
    [self addSubview:total];
    total.sd_layout
    .topSpaceToView(beg1Btn, 10)
    .leftSpaceToView(beg, 10)
    .widthIs(15)
    .heightIs(15);
    total.text = @"共";
    total.textColor = [UIColor blackColor];
    total.font=SYS_Font(14);
    moneylb = [[UILabel alloc]init];
    [self addSubview:moneylb];
    moneylb.sd_layout
    .topSpaceToView(beg1Btn, 10)
    .leftSpaceToView(total, 1)
    .widthIs(80)
    .heightIs(15);
    moneylb.textColor = [UIColor redColor];
    NSInteger moneynumb = self.seledArr.count * [_betpriceStr intValue];
    moneylb.text = [NSString stringWithFormat:@"%ld.00",(long)moneynumb];
    moneylb.font=SYS_Font(14);
    UILabel *yuan = [UILabel new];
    [self addSubview:yuan];
    yuan.sd_layout
    .topSpaceToView(beg1Btn, 10)
    .leftSpaceToView(moneylb, 1)
    .widthIs(15)
    .heightIs(15);
//    yuan.text = @"元";
    yuan.text = @"";
    yuan.textColor = [UIColor blackColor];
    yuan.font=SYS_Font(14);


    querenBeg = [[UIButton alloc]initWithFrame:CGRectMake(SCREEN_WIDTH-110, SCREEN_HEIGHT/2+80, 100, 45)];
    querenBeg.backgroundColor = [UIColor redColor];
    querenBeg.layer.cornerRadius=10;
    [querenBeg setTitleColor:[UIColor whiteColor] forState:0];
    [querenBeg addTarget:self action:@selector(ensureBet) forControlEvents:UIControlEventTouchUpInside];
    [querenBeg setTitle:@" 确认投注" forState:0];
    querenBeg.titleLabel.font = SYS_Font(17);
    [self addSubview:querenBeg];
    [querenBeg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.mas_offset(-15);
        make.height.mas_offset(45);
        make.width.mas_offset(100);
        make.top.mas_equalTo(self->beg20Btn.mas_bottom).offset(10);
    }];
    
#pragma mark - 设置莫认选中倍数
    if ([self.priceNumb intValue]>0) {
        if ([self.priceNumb intValue]==1) {
             [self clickSelectBeg:beg1Btn];//莫认选中一倍
        }else if ([self.priceNumb intValue]==2){
             [self clickSelectBeg:beg2Btn];//莫认选中一倍
        }else if ([self.priceNumb intValue]==5){
             [self clickSelectBeg:beg5Btn];//莫认选中一倍
        }else if ([self.priceNumb intValue]==10){
             [self clickSelectBeg:beg10Btn];//莫认选中一倍
        }else if ([self.priceNumb intValue]==20){
             [self clickSelectBeg:beg20Btn];//莫认选中一倍
        }else{
             [self clickSelectBeg:beg1Btn];//莫认选中一倍
        }
    }else{
        NSUserDefaults * defaults = [NSUserDefaults standardUserDefaults];
        NSString * tzbsStr = [defaults objectForKey:@"tjbsNumb"];
        if ([tzbsStr intValue]==1) {
             [self clickSelectBeg:beg1Btn];//莫认选中一倍
        }else if ([tzbsStr intValue]==2){
             [self clickSelectBeg:beg2Btn];//莫认选中一倍
        }else if ([tzbsStr intValue]==5){
             [self clickSelectBeg:beg5Btn];//莫认选中一倍
        }else if ([tzbsStr intValue]==10){
             [self clickSelectBeg:beg10Btn];//莫认选中一倍
        }else if ([tzbsStr intValue]==20){
             [self clickSelectBeg:beg20Btn];//莫认选中一倍
        }else{
             [self clickSelectBeg:beg1Btn];//莫认选中一倍
        }
    }
    
}
-(void)dismissSheet{
    [self removeFromSuperview];
}
-(void)clickSelectBeg:(UIButton*)btn{
    btn.backgroundColor = [UIColor redColor];
    [btn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    selectBeg.backgroundColor = [UIColor whiteColor];
    [selectBeg setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
    _numBeg.text = [NSString stringWithFormat:@"1注%@倍",btn.titleLabel.text];
    selectBeg = btn;
    NSUserDefaults * defaults = [NSUserDefaults standardUserDefaults];
    [defaults setObject:btn.titleLabel.text forKey:@"tjbsNumb"];
    [defaults synchronize];
    //moneylb
    [table reloadData];
}
-(void)ensureBet{
//    [self GameBet];
    [self getcheckcoin];
    querenBeg.enabled = NO;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        self->querenBeg.enabled = YES;
    });
    
}
#pragma mark - 下注前去判断余额够不够
-(void)getcheckcoin{
    //uid money
    NSDictionary * para = @{@"uid":[Config getOwnID],@"money":self->moneylb.text};
    [YBToolClass postNetworkWithUrl:@"user.checkcoin" andParameter:para success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        NSLog(@"下注前去判断余额够不够===%@",info);
        if (code ==0) {
            [self GameBet];
        }else{
          [MBProgressHUD showError:msg];
        }
    } fail:^{
        
    }];
}
//下注订单
-(void)GameBet{
    if ([reloadDJSTime isEqualToString:@"封盘中"]) {
        [MBProgressHUD showError:@"封盘中！请等待下一轮！"];
        return;
    }
    //Api/game/makeorder
    /*
    - cpcode---游戏标识别
    - rule_class:游戏规则代码 类弄 ssx
     rule_code 玩法字符串 如 ‘单,小’
     money 下注时选的基础筹码
    - issueno：期号
    - mobile：手机号
    - source 来源 默认值ZBAPP
          - Ip 用户ip地址
          - oddtime 下单时间
     - multiple - 倍数
     */
    NSMutableString * rulecode = [[NSMutableString alloc]init];
    for (int i=0; i<_seledArr.count; i++) {
        NSDictionary *dic = _seledArr[i];
        [rulecode insertString:[NSString stringWithFormat:@"%@,",[dic objectForKey:@"info"]] atIndex:rulecode.length];
    }
    NSString * cpcode;
    if ([self.gameName isEqualToString:@"一分六合彩"]) {
        //六合
        cpcode = @"yflhc";
    }else if ([self.gameName isEqualToString:@"一分快三"]){
        //快三
         cpcode = @"yfk3";
    }else if ([self.gameName isEqualToString:@"一分时时彩"]){
        //时时
        cpcode = @"yfssc";
    }
    NSString * beishu =selectBeg.titleLabel.text;
    NSString * beiStr=[beishu substringToIndex:([beishu length]-1)];
    NSString * newRule_code = [rulecode substringToIndex:([rulecode length]-1)];
    NSDictionary * param=@{@"cpcode":cpcode,
                           @"issueno":self.game_no?:reloadgame_no,
                           @"mobile":[Config getphoneNubmer],
                           @"source":@"ZBAPP",
                           @"rule_class":self.rule_class,
                           @"oddtime":[DJSTime getNowTimeTimestamp],
                           @"ip":[DJSTime getIPAddress:YES],
                           @"rule_code":newRule_code,
//                           @"money":self->moneylb.text,//筹码数值
                           @"money":[NSString stringWithFormat:@"%d",[_betpriceStr intValue]],//筹码数值
                           @"multiple":beishu,
                           @"liveuid":self.liveUID,
                           @"nick_name":[Config getOwnNicename]
    };
     [MBProgressHUD showMessage:@""];
    [YBToolClass postH5NetworkWithUrl:@"Api/game/makeorder" andParameter:param success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        NSLog(@"投注下单接口返回 == %@",info);
        [MBProgressHUD hideHUD];
        NSDictionary * infodic = info;
        NSString * codestrr = [NSString stringWithFormat:@"%@",[infodic objectForKey:@"code"]];
        NSString * msgstr = [NSString stringWithFormat:@"%@",[infodic objectForKey:@"msg"]];
        if ([codestrr intValue] == 0  && [msgstr isEqualToString:@"下注成功"] ) {
             [MBProgressHUD showSuccess:minstr([infodic valueForKey:@"msg"])];
            NSString * ctstr = [NSString stringWithFormat:@"%@在%@中下注了%@",[Config getOwnNicename],self.gameName,self->moneylb.text];
                    NSDictionary * sdic = [self.seledArr firstObject];
                   NSString * descstr = [NSString stringWithFormat:@"%@-%@",self.gameName,[sdic objectForKey:@"title"]];
                   NSDictionary * dic=@{@"selectmap":newRule_code,@"ct":ctstr,@"desc":descstr,@"multiple":[NSString stringWithFormat:@"%ld",(long)self->selectBeg.tag],@"chipnum":self->_betpriceStr,@"rule_class":self.rule_class};
                   
                   if (self.SelectBlock) {
                       self.SelectBlock(dic);
                   }
                   [self dismissSheet];
        }else{
            [MBProgressHUD showError:minstr(msgstr)];
        }
        
       
    } fail:^{
        [MBProgressHUD hideHUD];
    }];
}
  //余额
-(void)banlanceLoad{
   NSDictionary *infoDictionary = [[NSBundle mainBundle] infoDictionary];
     NSNumber *app_build = [infoDictionary objectForKey:@"CFBundleVersion"];//本地 build
     NSString *build = [NSString stringWithFormat:@"%@",app_build];
     [YBToolClass postNetworkWithUrl:@"User.getBalance" andParameter:@{@"type":@"1",@"version_ios":build} success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
         if (code == 0) {
             NSDictionary *infoDic = [info firstObject];
             LiveUser *user = [Config myProfile];
             user.coin = minstr([infoDic valueForKey:@"coin"]);
             [Config saveProfile:user];
             self->blanceLb.text = minstr([infoDic valueForKey:@"coin"]);
         }
     } fail:^{
        
     }];
}

                            

//期数

                         
                         
@end
