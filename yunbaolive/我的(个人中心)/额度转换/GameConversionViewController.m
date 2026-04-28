//
//  GameConversionViewController.m
//  yunbaolive
//
//  Created by mac on 2020/7/28.
//  Copyright © 2020 cat. All rights reserved.
//

#import "GameConversionViewController.h"
#import "ConverGameCell.h"
@interface GameConversionViewController ()<UITableViewDelegate,UITableViewDataSource>
@property (nonatomic,strong)UIView *navView;
@property (nonatomic,strong)UIImageView * topBjImageV;
@property (nonatomic,strong)UIButton * moneyconversBtn;
@property (nonatomic,strong)UIButton * recyclingBtn;
@property (nonatomic,strong)UITableView * tableV;
@property (nonatomic,strong)NSMutableArray * dataSout;
@property (nonatomic,strong)UISwitch* Switchbutton;
@property (nonatomic,strong)NSString * balance;//余额
@property (nonatomic,strong)NSString * isautotrans;//自动开关

@end

@implementation GameConversionViewController
-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:YES];
    self.navigationController.navigationBar.hidden = YES;
   
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor groupTableViewBackgroundColor];
    // Do any additional setup after loading the view.
    [self navtion];
    [self createUI];
    [self creageTableview];
     [self loadNewData];
}
-(void)loadNewData{
//    [self.tableV.mj_header beginRefreshing];
    self.dataSout = [[NSMutableArray alloc]init];
    NSDictionary * param = @{@"username":[Config getphoneNubmer],@"uid":[Config getOwnID],@"token":[Config getOwnToken]};
    [YBToolClass postH5NetworkWithUrl:@"api/gamecenter/lineconver" andParameter:param success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        NSLog(@"info == %@",info);
        NSDictionary * infodic = info;
        NSDictionary * dicinfo =[infodic objectForKey:@"info"];
        NSString * balance = [NSString stringWithFormat:@"%@",[dicinfo objectForKey:@"balance"]];//帐户余额
        NSString * isautotrans = [NSString stringWithFormat:@"%@",[dicinfo objectForKey:@"is_auto_trans"]];//自动开关
        NSArray * list = [dicinfo objectForKey:@"list"];
        self.dataSout = [list mutableCopy];
        self.balance = balance;
        [self.moneyconversBtn setTitle:balance forState:UIControlStateNormal];
//        [self.moneyconversBtn setImage:[UIImage imageNamed:@"game转换"] forState:UIControlStateNormal];
        dispatch_async(dispatch_get_main_queue(), ^{
            [self.moneyconversBtn layoutButtonWithImageStyle:ZJButtonImageStyleRight imageTitleToSpace:10];
        });
         
        self.isautotrans = isautotrans;
        if ([isautotrans intValue]==0) {
            self.Switchbutton.on=NO;
        }else{
            self.Switchbutton.on=YES;
        }
        dispatch_async(dispatch_get_main_queue(), ^{
            [self.tableV reloadData];
            [self.tableV.mj_header endRefreshing];
        });
    } fail:^{
        
    }];
}
-(void)createUI{
    UIImageView * topImgV = [[UIImageView alloc]init];
    topImgV.image = [UIImage imageNamed:@"gamechange0"];
    topImgV.userInteractionEnabled = YES;
    [self.view addSubview:topImgV];
    [topImgV mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(self.navView.mas_bottom).offset(10);
        make.left.mas_equalTo(15);
        make.right.mas_equalTo(-15);
        make.height.mas_equalTo(200);
    }];
    self.topBjImageV =  topImgV;
    UILabel * toplab = [[UILabel alloc]init];
    toplab.text = @"帐户余额";
    toplab.textColor = [UIColor whiteColor];
    [topImgV addSubview:toplab];
    [toplab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(35);
        make.left.mas_equalTo(15);
        make.right.mas_equalTo(0);
        make.height.mas_equalTo(22);
    }];
    self.moneyconversBtn = [[UIButton alloc]init];
    self.moneyconversBtn.titleLabel.font = [UIFont boldSystemFontOfSize:30];
    [self.moneyconversBtn setTitle:@"0.0" forState:UIControlStateNormal];
    [self.moneyconversBtn addTarget:self action:@selector(moneyConverClick) forControlEvents:UIControlEventTouchUpInside];
    [self.moneyconversBtn setImage:[UIImage imageNamed:@"game转换"] forState:UIControlStateNormal];
    [self.moneyconversBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    [topImgV addSubview:self.moneyconversBtn];
    self.moneyconversBtn.contentHorizontalAlignment = UIControlContentHorizontalAlignmentLeft;
    [self.moneyconversBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(toplab.mas_bottom).offset(25);
        make.left.mas_equalTo(15);
        make.right.mas_equalTo(0);
        make.height.mas_equalTo(30);
    }];
    [self.moneyconversBtn layoutButtonWithImageStyle:ZJButtonImageStyleRight imageTitleToSpace:10];
    
    UILabel * zidongbtn = [[UILabel alloc]init];
    zidongbtn.text = @"自动余额转换";
    zidongbtn.font = [UIFont systemFontOfSize:13];
    zidongbtn.textColor = [UIColor whiteColor];
    [topImgV addSubview:zidongbtn];
    [zidongbtn mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(15);
        make.height.mas_equalTo(25);
        make.width.mas_equalTo(90);
        make.bottom.mas_equalTo(-20);
    }];
    self.Switchbutton =  [[UISwitch alloc]init];
//    [self.Switchbutton setOnTintColor:[UIColor orangeColor]];
    self.Switchbutton.on=NO;
    // 添加事件
    [self.Switchbutton addTarget:self action:@selector(switchChange:) forControlEvents:UIControlEventValueChanged];   // 开关事件切换通知
    [self.topBjImageV addSubview:self.Switchbutton];
    [self.Switchbutton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(zidongbtn.mas_right).offset(10);
        make.centerY.mas_equalTo(zidongbtn.mas_centerY);
        make.height.mas_equalTo(25);
        make.width.mas_equalTo(120);
    }];
    
    self.recyclingBtn = [[UIButton alloc]init];
    self.recyclingBtn.layer.masksToBounds = YES;
    self.recyclingBtn.layer.cornerRadius = 20;
    self.recyclingBtn.backgroundColor = [UIColor whiteColor];
    [self.recyclingBtn setTitle:@"一键回收" forState:UIControlStateNormal];
    [self.recyclingBtn addTarget:self action:@selector(recyClingBtnClick) forControlEvents:UIControlEventTouchUpInside];
    self.recyclingBtn.titleLabel.font = [UIFont systemFontOfSize:14];
    [self.recyclingBtn setTitleColor:[UIColor redColor] forState:UIControlStateNormal];
    [topImgV addSubview:self.recyclingBtn];
    [self.recyclingBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.mas_equalTo(-30);
        make.right.mas_equalTo(-15);
        make.width.mas_equalTo(90);
        make.height.mas_equalTo(40);
    }];
    
    
}
-(void)creageTableview{
    self.tableV = [[UITableView alloc]init];
    self.tableV.delegate = self;
    self.tableV.dataSource = self;
    self.tableV.backgroundColor = [UIColor clearColor];
    self.tableV.separatorStyle = UITableViewCellSeparatorStyleNone;
    [self.tableV registerNib:[UINib nibWithNibName:@"ConverGameCell" bundle:nil] forCellReuseIdentifier:@"ConverGameCell"];
    [self.view addSubview:self.tableV];
    [self.tableV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(self.topBjImageV.mas_bottom).offset(10);
        make.left.mas_equalTo(0);
        make.right.mas_equalTo(0);
        make.bottom.mas_equalTo(0);
    }];
   self.tableV.mj_header = [MJRefreshNormalHeader headerWithRefreshingBlock:^{
        //进行数据刷新操作
       [self loadNewData];
       
    }];
    
   
}

#pragma mark - 余额刷新
-(void)moneyConverClick{
    
}
#pragma mark -一键回收
-(void)recyClingBtnClick{
    [LEEAlert alert].config
    .LeeTitle(@"是否一键回收所有的第三方余额？")
    .LeeCancelAction(@"取消", ^{
    })
     .LeeAction(@"确认", ^{
         [self akeyrecovery];
           
       })
    .LeeShow();
}
-(void)akeyrecovery{
    //api/gamecenter/akeyrecovery
     [MBProgressHUD showMessage:@""];
    [YBToolClass postH5NetworkWithUrl:@"api/gamecenter/akeyrecovery" andParameter:@{@"username":[Config getphoneNubmer]} success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        NSDictionary * dicinfo = info;
        NSString * codestr = [dicinfo objectForKey:@"code"];
        NSString * msgstr = [dicinfo objectForKey:@"msg"];
        if ([codestr intValue] == 0) {
            [MBProgressHUD showSuccess:msgstr];
        }else{
            [MBProgressHUD showError:msgstr];
        }
        [self loadNewData];
    } fail:^{
        [MBProgressHUD hideHUD];
    }];
}
#pragma mark - 转换开关
-(void)switchChange:(id)sender{
   UISwitch* openbutton = (UISwitch*)sender;
   Boolean ison = openbutton.isOn;
    if(ison){
        NSLog(@"打开了");
        [self Changegamecenterautotransn:@"on"];
    }else{
        NSLog(@"关闭了");
        [self Changegamecenterautotransn:@"off"];
    }
}
-(void)Changegamecenterautotransn:(NSString *)onoroff{
    [MBProgressHUD showMessage:@""];
    [YBToolClass postH5NetworkWithUrl:@"api/gamecenter/autotransnf" andParameter:@{@"username":[Config getphoneNubmer],@"auto_trans":onoroff} success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        NSLog(@"info===%@",info);
        NSDictionary * dicinfo = info;
        NSString * codestr = [dicinfo objectForKey:@"code"];
        NSString * msgstr = [dicinfo objectForKey:@"msg"];
        
        if ([codestr intValue]==0) {
            [MBProgressHUD showSuccess:msgstr];
            [self loadNewData];
        }else{
            [MBProgressHUD showError:msgstr];
            if (self.Switchbutton.isOn == YES) {
                 self.Switchbutton.on=NO;
            }else{
                 self.Switchbutton.on=YES;
            }
        }
//        [MBProgressHUD hideHUD];
    } fail:^{
        [MBProgressHUD hideHUD];
    }];
}
#pragma mark - 平台金额转入转出 api/gamecenter/game_trans
-(void)gameTranswithDic:(NSDictionary * )dic andMoney:(NSString *)money andgt_type:(NSString *)gt_type{
    /**
     username    是    string    用户名
     money    是    int    转账金额 （必须是整数）
     plat_type    否    string    平台类型 eg :ag
     gt_type    否    string    转账类型 roll_in=转入 roll_out=转出
     */
     [MBProgressHUD showMessage:@""];
    NSString * plat_type = [dic objectForKey:@"plat_type"];
    NSDictionary * param = @{@"username":[Config getphoneNubmer],@"money":money,@"plat_type":plat_type,@"gt_type":gt_type,@"uid":[Config getOwnID],@"token":[Config getOwnToken]};
    [YBToolClass postH5NetworkWithUrl:@"api/gamecenter/game_trans" andParameter:param success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        NSLog(@"平台金额转入转出%@",info);
        NSDictionary * dicinfo = info;
        NSString * codestr = [dicinfo objectForKey:@"code"];
        NSString * msgstr = [dicinfo objectForKey:@"msg"];
        if ([codestr intValue] == 0) {
            [MBProgressHUD showSuccess:msgstr];
        }else{
             [MBProgressHUD showError:msgstr];
        }
        [self loadNewData];
    } fail:^{
        [MBProgressHUD hideHUD];
    }];
    
}
#pragma mark - Tableviewdelegate
-(NSInteger) numberOfSectionsInTableView:(UITableView *)tableView
{
    return 1;
}

-(NSInteger) tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    return self.dataSout.count;
}

-(UITableViewCell*) tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    static NSString *CellTableIndentifier = @"ConverGameCell";
    ConverGameCell * cell = [tableView dequeueReusableCellWithIdentifier:CellTableIndentifier];
    if(cell == nil)
    {
        cell = [[ConverGameCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"ConverGameCell"];
    }
    if (self.dataSout.count>0) {
        NSDictionary * dicmode = self.dataSout[indexPath.row];
           cell.backgroundColor = [UIColor clearColor];
        [cell setCellModel:dicmode WithIndexPath:indexPath WithUserbalance:self.balance andBool:self.Switchbutton.isOn];
           [cell setSelectionStyle:UITableViewCellSelectionStyleNone];
           cell.zhuanrubtn = ^(NSDictionary * _Nonnull dic, NSString * _Nonnull money) {
               NSLog(@"转入dic == %@  %@",dic,money);//roll_in
               [self gameTranswithDic:dic andMoney:money andgt_type:@"roll_in"];
           };
           cell.zhuanchubtn = ^(NSDictionary * _Nonnull dic, NSString * _Nonnull money) {
             //转出
               NSLog(@"转出dic == %@  %@",dic,money);//roll_out
                [self gameTranswithDic:dic andMoney:money andgt_type:@"roll_out"];
           };
        cell.reloadModebtn = ^(NSDictionary * _Nonnull dic) {
            [self ReloadCellModel:dic andCell:cell];
        };
    }
   
    return cell;
}
-(void)ReloadCellModel:(NSDictionary *)dic andCell:(ConverGameCell *)cell{
    //api/gamecenter/game_balance    === username        text    无 plat_type        text    无
    [MBProgressHUD showMessage:@""];
    NSString * plat_type = [dic objectForKey:@"plat_type"];
    [YBToolClass postH5NetworkWithUrl:@"api/gamecenter/game_balance" andParameter:@{@"username":[Config getphoneNubmer],@"plat_type":plat_type} success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        NSLog(@"单独刷新===%@",info);
        NSDictionary * dicinfo = info;
        NSDictionary * ddc = [dicinfo objectForKey:@"info"];
        NSString * data = [ddc objectForKey:@"data"];
        [cell.moneyBtn setTitle:data forState:UIControlStateNormal];
        [MBProgressHUD hideHUD];
    } fail:^{
        [MBProgressHUD hideHUD];
    }];
    
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath{
    return 160;
}
-(void) tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    NSLog(@"tablview 点击时间");
}

/*
#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
*/
-(void)navtion{
    self.navView = [[UIView alloc]initWithFrame:CGRectMake(0, 0, _window_width, 64 + statusbarHeight)];
    self.navView.backgroundColor =navigationBGColor;
    UILabel *label = [[UILabel alloc]init];
    label.text = @"额度转换";
    [label setFont:navtionTitleFont];
    label.textColor = navtionTitleColor;
    label.frame = CGRectMake(0, statusbarHeight,_window_width,84);
    label.textAlignment = NSTextAlignmentCenter;
    [self.navView addSubview:label];
    UIButton *returnBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    returnBtn.frame = CGRectMake(8,24 + statusbarHeight,40,40);
    returnBtn.imageEdgeInsets = UIEdgeInsetsMake(12.5, 0, 12.5, 25);
    [returnBtn setImage:[UIImage imageNamed:@"icon_arrow_leftsssa.png"] forState:UIControlStateNormal];
    [returnBtn addTarget:self action:@selector(gameVdoReturn) forControlEvents:UIControlEventTouchUpInside];
    [self.navView addSubview:returnBtn];

    UIButton *historyBtn = [[UIButton alloc]init];
    historyBtn.frame = CGRectMake(_window_width-75, 24+statusbarHeight, 65, 40);
    [historyBtn setImage:[UIImage imageNamed:@"game叹号"] forState:UIControlStateNormal];
    [historyBtn addTarget:self action:@selector(THBtnClick) forControlEvents:UIControlEventTouchUpInside];
    [self.navView addSubview:historyBtn];

    [[YBToolClass sharedInstance] lineViewWithFrame:CGRectMake(0, self.navView.height-1, _window_width, 1) andColor:RGB(244, 245, 246) andView:self.navView];
    [self.view addSubview:self.navView];
}
-(void)gameVdoReturn{
    [self.navigationController popViewControllerAnimated:YES];
}
-(void)THBtnClick{
    [LEEAlert alert].config
    .LeeTitle(@"说明")
    .LeeContent(@"切换至自动额度转换前，请先通过手动转换将额度转换为帐户余额。")
    .LeeAddAction(^(LEEAction *action) {
        action.title = @"确认";
        action.titleColor = [UIColor blackColor];
    })
    .LeeShow();
}

-(void)touchesBegan:(NSSet *)touches withEvent:(UIEvent *)event{
    [self.view endEditing:YES];
}
@end
