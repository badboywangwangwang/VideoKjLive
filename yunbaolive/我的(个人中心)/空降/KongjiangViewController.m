//
//  KongjiangViewController.m
//  yunbaolive
//
//  Created by mac on 2020/6/8.
//  Copyright © 2020 cat. All rights reserved.
//

#import "KongjiangViewController.h"
#import "UserKJCell.h"
#import "KjZBCell.h"
#import "EditWxCodeController.h"
@interface KongjiangViewController ()<UITableViewDelegate,UITableViewDataSource>
@property (nonatomic,strong)UITableView *tableView;
@property (nonatomic,strong)NSMutableArray * dataSout;
@property (nonatomic,strong)UIView * topview;
@property (nonatomic,strong)UIButton * topBtn;
@end

@implementation KongjiangViewController
-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:YES];
    [self getHttpDatasout];
}
- (void)viewDidLoad {
    [super viewDidLoad];
    //luck.getairhistory 主播  luck.getairhelp {uid}
    // Do any additional setup after loading the view.
    self.titleL.text = @"空降";
    [self CreatetopView];
    [self createUI];
}
-(void)getHttpDatasout{
    
    NSString * urlstr = [[NSString alloc]init];
    NSDictionary * paraDic = [[NSDictionary alloc]init];
    NSString * iszb = [Config geiszb];
      if ([iszb intValue]<1) {
          //用户
          urlstr =@"luck.getairhelp";
          paraDic = @{@"uid":[Config getOwnID]};
      }else{
          //主播
          urlstr = @"luck.getairhistory";
          paraDic = @{@"liveuid":[Config getOwnID]};
      }
    
     __weak typeof(self)  weakSelf = self;
    [YBToolClass postNetworkWithUrl:urlstr andParameter:paraDic success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        DLog(@"空降列表获取结果 = %@",info);
        NSArray * infoarr = info;
        NSArray *  fistarr = [infoarr firstObject];
        self.dataSout = [fistarr mutableCopy];
        dispatch_async(dispatch_get_main_queue(), ^{
            [self.tableView reloadData];
            [weakSelf.tableView.mj_header endRefreshing];
        });
    } fail:^{
        
    }];
}
-(void)CreatetopView{
    self.topview = [[UIView alloc]init];
    self.topview.backgroundColor = [UIColor whiteColor];
    NSString * iszb = [Config geiszb];
       if ([iszb intValue]<1) {
            self.topview.frame = CGRectMake(0, self.naviView.height, SCREEN_WIDTH, 64 );
       }else{
           self.topview.frame = CGRectMake(0, self.naviView.height, SCREEN_WIDTH, (64*2) +30);
       }
    [self.view addSubview:self.topview];
    if ([iszb intValue]<1) {
        UIView * toptitlView = [[UIView alloc]init];
        toptitlView.backgroundColor = [UIColor whiteColor];
        [self.topview addSubview:toptitlView];
        NSArray * titlearr = @[@"期号",@"我的号码",@"幸运号码",@"是否中奖"];
        for (int i=0; i<4; i++) {
            UILabel * lab = [[UILabel alloc]init];
            lab.frame = CGRectMake(i*SCREEN_WIDTH/4, 0, SCREEN_WIDTH/4, 64);
            lab.textAlignment = NSTextAlignmentCenter;
            lab.text = titlearr[i];
            lab.textColor = [UIColor lightGrayColor];
            lab.font = [UIFont systemFontOfSize:14];
            [self.topview addSubview:lab];
        }
    }else{
        UIView * toptView = [[UIView alloc]init];
        toptView.backgroundColor = [UIColor whiteColor];
        toptView.frame = CGRectMake(0, 0, SCREEN_WIDTH, (64*2)+30);
        [self.topview addSubview:toptView];
        UIView * upView = [[UIView alloc]init];
        upView.backgroundColor = [UIColor groupTableViewBackgroundColor];
        upView.frame = CGRectMake(0, 0, SCREEN_WIDTH, 15);
        [toptView addSubview:upView];
        UIView * infoview = [[UIView alloc]init];
        infoview.backgroundColor = [UIColor whiteColor];
        infoview.frame = CGRectMake(0, 15, SCREEN_WIDTH, 64);
        [toptView addSubview:infoview];
        UILabel * lab = [[UILabel alloc]init];
        lab.frame =  CGRectMake(16, 0, SCREEN_WIDTH-16, 64);
        [infoview addSubview:lab];
        lab.font = [UIFont boldSystemFontOfSize:15];
        lab.text = @"是否开启空降";
        self.topBtn = [[UIButton alloc]init];
        self.topBtn.frame = CGRectMake(SCREEN_WIDTH-63-15, (64/2)-22, 63, 44);
//        NSUserDefaults * defaults =  [NSUserDefaults standardUserDefaults];
//        BOOL isair = [defaults objectForKey:@"TicketsSwitch"];
        NSString * isairstr = [Config getIsair];
        if ([isairstr intValue]>=1) {
            [self.topBtn setImage:[UIImage imageNamed:@"空降_开"] forState:UIControlStateNormal];
        }else{
            [self.topBtn setImage:[UIImage imageNamed:@"空降_关"] forState:UIControlStateNormal];
            [self.topBtn addTarget:self action:@selector(topBtnClick) forControlEvents:UIControlEventTouchUpInside];
        }
        [infoview addSubview:self.topBtn];
        UIView * bommView = [[UIView alloc]init];
        bommView.frame = CGRectMake(0, 64+15, SCREEN_WIDTH, 15);
        bommView.backgroundColor= [UIColor groupTableViewBackgroundColor];
        [toptView addSubview:bommView];
        
        UIView * titleView = [[UIView alloc]init];
        titleView.frame =  CGRectMake(0, 64+30, SCREEN_WIDTH, 64);
        titleView.backgroundColor = [UIColor whiteColor];
        [toptView addSubview:titleView];
        NSArray * titleArr = @[@"任务期号",@"幸运号",@"是否完成"];
        for (int i=0; i<3; i++) {
            UILabel * lab = [[UILabel alloc]init];
            lab.frame = CGRectMake(i*SCREEN_WIDTH/3, 0, SCREEN_WIDTH/3, 64);
            lab.text = titleArr[i];
            lab.textAlignment =  NSTextAlignmentCenter;
            lab.font = [UIFont systemFontOfSize:14];
            lab.textColor =[UIColor grayColor];
            [titleView addSubview:lab];
        }
        
    }
    
}
-(void)topBtnClick{
    //开启空降  http://zb.brdfqs.cn/appapi/?service=luck.startair&liveuid=36960
    [YBToolClass postNetworkWithUrl:@"luck.startair" andParameter:@{@"liveuid":[Config getOwnID]} success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        DLog(@"开启空降返回==%@",info);
        if (code ==0) {
            [self.topBtn setImage:[UIImage imageNamed:@"空降_开"] forState:UIControlStateNormal];
            [self.topBtn setUserInteractionEnabled:NO];
        }else if (code == 10055){
            [LEEAlert alert].config
           .LeeMaxWidth(Screen_width-100)
           .LeeTitle(@"提示")
           .LeeContent(msg)
           .LeeCancelAction(@"取消", ^{
           })
           .LeeAction(@"去绑定", ^{
               EditWxCodeController * edwxcodeVC = [[EditWxCodeController alloc]init];
               [[MXBADelegate sharedAppDelegate] pushViewController:edwxcodeVC animated:YES];
           })
           .LeeShow();
        }else if (code ==10044){
             [MBProgressHUD showError:msg];
        }
        
    } fail:^{
        
    }];
}
-(void)createUI{
    self.tableView = [[UITableView alloc]init];
//    self.tableView.backgroundColor = [UIColor blueColor];
    self.tableView.frame =  CGRectMake(0, self.topview.height+self.naviView.height, SCREEN_WIDTH, SCREEN_HEIGHT-self.topview.height-self.naviView.height);
    self.tableView.delegate = self;
    self.tableView.dataSource = self;
    self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.tableView.separatorColor = [UIColor clearColor];
    self.tableView.tableFooterView = [[UIView alloc] initWithFrame:CGRectZero];
    self.tableView.tableFooterView = [UIView new];
    [self.view addSubview:self.tableView];
    // 3.添加刷新控件
       // 下拉刷新
       __weak typeof(self)  weakSelf = self;
       self.tableView.mj_header = [MJRefreshNormalHeader headerWithRefreshingBlock:^{
               // 结束刷新
               [self getHttpDatasout];
               [weakSelf.tableView.mj_header endRefreshing];
       }];
       
//       // 上拉刷新
//       self.tableView.mj_footer = [MJRefreshBackNormalFooter footerWithRefreshingBlock:^{
//           // 模拟延迟加载数据，因此2秒后才调用（真实开发中，可以移除这段gcd代码）
//           dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
//               // 结束刷新
//               [weakSelf.tableView.mj_footer endRefreshing];
//           });
//       }];
}
#pragma mark - Tableviewdelegate
-(NSInteger) numberOfSectionsInTableView:(UITableView *)tableView
{
//    NSString * iszb = [Config geiszb];
//    if ([iszb intValue]<1) {
//         return 1;
//    }else{
//         return 2;
//    }
    
    return 1;
}

-(NSInteger) tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    return self.dataSout.count;
}

-(UITableViewCell*) tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    static NSString *CellTableIndentifier = @"CellTableIdentifier";
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:CellTableIndentifier];
    if(cell == nil)
    {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:CellTableIndentifier];
    }
    NSString * iszb = [Config geiszb];
    if ([iszb intValue]<1) {
        //用户
        UserKJCell *cell = [tableView dequeueReusableCellWithIdentifier:@"UserKJCell"];
        if (!cell) {
            cell = [[[NSBundle mainBundle] loadNibNamed:@"UserKJCell" owner:nil options:nil] lastObject];
        }
        if (indexPath.row%2==0) {
           cell.backgroundColor = [UIColor groupTableViewBackgroundColor];
        }else{
           cell.backgroundColor = [UIColor whiteColor];
        }
        /**
         amount = 1000;
            code = 3183241674504;
            id = 54;
            isluck = 0;
            kjno = 20200608;
            liveuid = 37060;
            luckno = "<null>";
            status = 0;
            uid = 37060;
         */
         NSDictionary * dic =  self.dataSout[indexPath.row];
        cell.one.text = [NSString stringWithFormat:@"%@",[dic objectForKey:@"kjno"]];
        cell.two.text = [NSString stringWithFormat:@"%@",[dic objectForKey:@"code"]];
        NSString * luckno = [dic objectForKey:@"luckno"];
        if (SCPNullString(luckno)) {
            luckno =@"-";
        }
        cell.three.text = luckno;
        NSString * isluck = [NSString stringWithFormat:@"%@",[dic objectForKey:@"isluck"]];
        if ([isluck intValue]<1) {
            cell.four.text = @"是";
        }else{
            cell.four.text = @"否";
        }
        
        return cell;
    }else{
        //主播
        KjZBCell *cell = [tableView dequeueReusableCellWithIdentifier:@"KjZBCell"];
        if (!cell) {
            cell = [[[NSBundle mainBundle] loadNibNamed:@"KjZBCell" owner:nil options:nil] lastObject];
        }
        NSDictionary * dic =  self.dataSout[indexPath.row];
        cell.onelab.text = [NSString stringWithFormat:@"%@",[dic objectForKey:@"kjno"]];
        cell.twolab.text = [NSString stringWithFormat:@"%@",[dic objectForKey:@"code"]];
        NSString * isluck = [NSString stringWithFormat:@"%@",[dic objectForKey:@"isluck"]];
        if ([isluck intValue]<1) {
            cell.threelab.text = @"是";
        }else{
            cell.threelab.text = @"否";
        }
        if (indexPath.row%2==0) {
            cell.backgroundColor = [UIColor groupTableViewBackgroundColor];
        }else{
            cell.backgroundColor = [UIColor whiteColor];
        }
        
        return cell;
    }
    
    return cell;
}


-(void) tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    DLog(@"tablview 点击时间");
}
- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 45;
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
