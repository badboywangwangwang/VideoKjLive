//
//  LotteryDetailsViewController.m
//  yunbaolive
//
//  Created by mac on 2020/7/6.
//  Copyright © 2020 cat. All rights reserved.
//

#import "LotteryDetailsViewController.h"

@interface LotteryDetailsViewController ()<UITableViewDelegate,UITableViewDataSource>
@property (nonatomic,strong)UITableView * tableV;
@property (nonatomic,strong)NSMutableArray * dataSout;
@property (nonatomic,strong)NSDictionary * cellDic;
@end

@implementation LotteryDetailsViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    self.titleL.text = @"投注详情";
    [self CreateUI];
    [self getLotteryDatasout];
}
-(void)getLotteryDatasout{
    self.dataSout = [[NSMutableArray alloc]init];
    self.cellDic = [[NSDictionary alloc]init];
    [YBToolClass postH5NetworkWithUrl:@"Api/game/getorderinfo" andParameter:@{@"tradeno":[self.modedic objectForKey:@"tradeno"]} success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        if (code == 0) {
            NSDictionary * infodic = info;
            NSDictionary * dicinfo =[infodic objectForKey:@"info"];
             NSLog(@"投注详情结果 == %@",dicinfo);
            self.cellDic = dicinfo;
            NSString * modey = [dicinfo objectForKey:@"money"];//单注金额
            NSString * multiple = [dicinfo objectForKey:@"multiple"];//单注倍数
            NSString *rule_code = [dicinfo objectForKey:@"rule_code"];//下注内空
            NSArray * ruleCodeArr = [rule_code componentsSeparatedByString:@","];
            NSString * cellmoney = [NSString stringWithFormat:@"%.2f",[modey floatValue]*[multiple floatValue]*ruleCodeArr.count];
            
//            [self.dataSout addObject:[dicinfo objectForKey:@"id"]];
            [self.dataSout addObject:@"1"];
            [self.dataSout addObject:rule_code];
            [self.dataSout addObject:[dicinfo objectForKey:@"odds"]];
            [self.dataSout addObject:cellmoney];
            [self.dataSout addObject:[dicinfo objectForKey:@"status"]];
            [self.dataSout addObject:[dicinfo objectForKey:@"winmoney"]];
            dispatch_async(dispatch_get_main_queue(), ^{
                [self.tableV reloadData];
            });
        }
        
    } fail:^{
        
    }];
}
-(void)CreateUI{
    self. tableV = [[UITableView alloc]initWithFrame:CGRectMake(0, self.naviView.height, SCREEN_WIDTH, QKScreenH-self.naviView.height) style:UITableViewStyleGrouped];
    self.tableV.delegate = self;
    self.tableV.dataSource = self;
    self.tableV.tableFooterView = [[UIView alloc] initWithFrame:CGRectZero];
    self.tableV.tableFooterView = [UIView new];
    [self.view addSubview:self.tableV];
}
#pragma mark - Tableviewdelegate
-(NSInteger) numberOfSectionsInTableView:(UITableView *)tableView
{
    return 2;
}

-(NSInteger) tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    if (section ==0) {
        return 7;
    }else{
        return 2;
    }
    return 1;
}
-(UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section{
    if (section ==0) {
        UIView * view = [[UIView alloc]initWithFrame:CGRectMake(0, 0, SCREEN_WIDTH, 0.01)];
        view.backgroundColor = [UIColor clearColor];
        return view;
    }else{
        UIView * view = [[UIView alloc]initWithFrame:CGRectMake(0, 0, SCREEN_WIDTH, 4)];
        view.backgroundColor = [UIColor clearColor];
        return view;
    }
}
-(UIView *)tableView:(UITableView *)tableView viewForFooterInSection:(NSInteger)section{
    UIView * view = [[UIView alloc]initWithFrame:CGRectMake(0, 0, SCREEN_WIDTH, 0.01)];
    view.backgroundColor = [UIColor clearColor];
    return view;
}

-(UITableViewCell*) tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    static NSString *CellIdentifier = @"Cell";
          UITableViewCell *cell = [tableView cellForRowAtIndexPath:indexPath];
          if (!cell) {
             cell = [[UITableViewCell alloc]initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:CellIdentifier];
         }
  
    /**
       {
          cpcode = yflhc;
           id = 206;
           ip = "10.83.114.63";
           issueno = 202007120355;
           mobile = 18611369527;
           money = "4.00";
           multiple = 1;
           odds = "1.97";
           oddtime = 1594540551;
           resutnumber = "14,19,25,29,33,7";
           "rule_class" = slm;
           "rule_code" = "\U5927,\U5c0f";
           "rule_title" = "\U7279\U7801\U4e24\U9762";
           source = ZBAPP;
           status = 1;
           tradeno = 2020071256505752;
           winmoney = "3.94";
       }
    */
   
    NSArray * arr = @[@"第xxx期",@"玩法",@"投注时间",@"投注总金额",@"中奖金额",@"开奖号码",@"投注单号"];
    if (indexPath.section == 0) {
        UILabel * leftlab = [[UILabel alloc]initWithFrame:CGRectMake(15, 0, SCREEN_WIDTH-30, 50)];
        UILabel * rightlab =[[UILabel alloc]initWithFrame:CGRectMake(15, 0, SCREEN_WIDTH-30, 50)];
        leftlab.textAlignment = NSTextAlignmentLeft;
        rightlab.textAlignment = NSTextAlignmentRight;
        leftlab.textColor = [UIColor lightGrayColor];
        rightlab.textColor = [UIColor blackColor];
        leftlab.font =  [UIFont systemFontOfSize:13];
        rightlab.font = [UIFont systemFontOfSize:13];
        [cell addSubview:leftlab];
        [cell addSubview:rightlab];
        leftlab.text = arr[indexPath.row];
        if (indexPath.row == 0) {
            NSString * cpcode = [self.cellDic objectForKey:@"cpcode"];
            if ([cpcode isEqualToString:@"yflhc"]) {
//                   rightlab.text = @"一分六合彩";
                leftlab.text = [NSString stringWithFormat:@"一分六合彩第%@期",[self.cellDic objectForKey:@"issueno"]];
               }else if ([cpcode isEqualToString:@"yfk3"]){
//                   rightlab.text = @"一分快三";
                   leftlab.text = [NSString stringWithFormat:@"一分快三第%@期",[self.cellDic objectForKey:@"issueno"]];
               }else if ([cpcode isEqualToString:@"yfssc"]){
//                   rightlab.text = @"一分时时彩";
                   leftlab.text = [NSString stringWithFormat:@"一分时时彩第%@期",[self.cellDic objectForKey:@"issueno"]];
               }
             NSString * infostr = self.dataSout[4];
            if ([infostr intValue]==1) {
                 rightlab.text =@"中奖";
                rightlab.textColor= [UIColor redColor];
            }else if ([infostr intValue]==2){
                 rightlab.text = @"未中奖";
                 rightlab.textColor= [UIColor blackColor];
            }else if ([infostr intValue]==0){
                 rightlab.text = @"未开奖";
                 rightlab.textColor= [UIColor blackColor];
            }
        }
        else if (indexPath.row ==1){
            rightlab.text = minstr([self.cellDic objectForKey:@"rule_title"]);
           
        }
        else if (indexPath.row ==2){
            NSString * time = [NSString getTimeFromTimestampWithTimeStr:[self.cellDic objectForKey:@"oddtime"]];
            rightlab.text = time;
        }
        else if (indexPath.row ==3){
            NSString * modey = [self.cellDic objectForKey:@"money"];//单注金额
               NSString * multiple = [self.cellDic objectForKey:@"multiple"];//单注倍数
               NSString *rule_code = [self.cellDic objectForKey:@"rule_code"];//下注内空
               NSArray * ruleCodeArr = [rule_code componentsSeparatedByString:@","];
               NSString * cellmoney = [NSString stringWithFormat:@"%.2f",[modey floatValue]*[multiple floatValue]*ruleCodeArr.count];
            rightlab.text = [NSString stringWithFormat:@"￥%@",cellmoney];
        }
        else if (indexPath.row ==4){
            NSString * winmoney = [self.cellDic objectForKey:@"winmoney"];
            rightlab.text =  [NSString stringWithFormat:@"￥%@",[self.cellDic objectForKey:@"winmoney"]];
        }
        else if (indexPath.row ==5){
            UIView * view = [[UIView alloc]initWithFrame:CGRectMake(0, 10, SCREEN_WIDTH, 30)];
            [cell addSubview:view];
            NSString * lucknumber =[self.cellDic objectForKey:@"resutnumber"];
            if (SCPNullString(lucknumber)) {
                rightlab.text =  [NSString stringWithFormat:@"未开奖"];
            }else{
                NSArray * luckNumberArr = [lucknumber componentsSeparatedByString:@","];
                NSString * cpcode = [self.cellDic objectForKey:@"cpcode"];
                if ([cpcode isEqualToString:@"yflhc"]) {
                    NSInteger coutarr =  luckNumberArr.count;
                    if ([cpcode isEqualToString:@"yflhc"]) {
                        coutarr+=1;
                    }
                    //六合
                    for (int i =0; i<coutarr; i++) {
                        NSString * luckstr = luckNumberArr[i];
                        UILabel * numblab =[[UILabel alloc]init];
                        numblab.frame = CGRectMake(SCREEN_WIDTH-260+(i*30), 2.5, 25, 25);
                        numblab.layer.masksToBounds = YES;
                        numblab.layer.cornerRadius = 25/2;
                        numblab.text = luckstr;
                        numblab.textColor = [UIColor whiteColor];
                        numblab.textAlignment = NSTextAlignmentCenter;
                        [view addSubview:numblab];
                        if (i < coutarr-2) {
                            numblab.text = [NSString stringWithFormat:@"%@",luckNumberArr[i]];
                            //设置圆角
                            int numbkk = [luckNumberArr[i] intValue];
                            if (numbkk==1 || numbkk==2 || numbkk==7 || numbkk ==8 ||numbkk==12 ||numbkk==13 ||numbkk==18 || numbkk==19 || numbkk==23 || numbkk==24 ||numbkk==29 || numbkk==30 ||numbkk==34 || numbkk==35 || numbkk==40 || numbkk==45 ||numbkk ==46) {
                                numblab.backgroundColor =GameRedColor;
                            }else if (numbkk  == 5 || numbkk ==6 || numbkk == 11 ||numbkk == 16 || numbkk == 17 || numbkk == 21 || numbkk ==22 || numbkk == 27 || numbkk == 28 || numbkk== 32 || numbkk == 33 || numbkk == 38 || numbkk ==39 || numbkk == 43 || numbkk == 44 || numbkk ==49 ) {
                                numblab.backgroundColor = GameGrenColor;
                            }else {
                                numblab.backgroundColor = GameBlueColor;
                            }
                        }else if (i == coutarr-2){
                           numblab.text = @"+";
                           numblab.font = [UIFont fontWithName:@"Helvetica-Bold" size:15];
                           numblab.textColor = [UIColor blackColor];
                        }
                        else {
                           numblab.text = [NSString stringWithFormat:@"%@",[luckNumberArr lastObject]];
                           NSString * nnsstt= [NSString stringWithFormat:@"%@",[luckNumberArr lastObject]];
                            int numbkk = [nnsstt intValue];
                           if (numbkk==1 || numbkk==2 || numbkk==7 || numbkk ==8 ||numbkk==12 ||numbkk==13 ||numbkk==18 || numbkk==19 || numbkk==23 || numbkk==24 ||numbkk==29 || numbkk==30 ||numbkk==34 || numbkk==35 || numbkk==40 || numbkk==45 ||numbkk ==46) {
                               numblab.backgroundColor =GameRedColor;
                           }else if (numbkk  == 5 || numbkk ==6 || numbkk == 11 ||numbkk == 16 || numbkk == 17 || numbkk == 21 || numbkk ==22 || numbkk == 27 || numbkk == 28 || numbkk== 32 || numbkk == 33 || numbkk == 38 || numbkk ==39 || numbkk == 43 || numbkk == 44 || numbkk ==49 ) {
                               numblab.backgroundColor = GameGrenColor;
                           }else {
                               numblab.backgroundColor = GameBlueColor;
                           }
                        }
                    }
                    
                }else if ([cpcode isEqualToString:@"yfk3"]){
                    //快三
                    for (int i =0; i<luckNumberArr.count; i++) {
                        NSString * imgName = luckNumberArr[i];
                        UIImageView * imgV = [[UIImageView alloc]init];
                        imgV.frame =  CGRectMake((SCREEN_WIDTH-130)+(i*40), 0, 30, 30);
                        imgV.image =[UIImage imageNamed:[NSString stringWithFormat:@"骰子%@",imgName]];
                        [view addSubview:imgV];
                    }
                }else if ([cpcode isEqualToString:@"yfssc"]){
                    //时时
                    for (int i =0; i<luckNumberArr.count; i++) {
                        NSString * luckstr = luckNumberArr[i];
                        UILabel * numblab =[[UILabel alloc]init];
                        numblab.frame = CGRectMake((SCREEN_WIDTH-130)+(i*40), 0, 30, 30);
                        numblab.layer.masksToBounds = YES;
                        numblab.layer.cornerRadius = 30/2;
                        numblab.text = luckstr;
                        numblab.textColor = [UIColor whiteColor];
                        numblab.textAlignment = NSTextAlignmentCenter;
                        numblab.backgroundColor = RGB_COLOR(@"eb716f", 1);
                        [view addSubview:numblab];
                    }
                }
            }
            
        }
        else if (indexPath.row ==6){
            rightlab.frame = CGRectMake(15, 0, SCREEN_WIDTH-100, 50);
            rightlab.text = [NSString stringWithFormat:@"%@",[self.cellDic objectForKey:@"tradeno"]];
            UIButton * btn = [[UIButton alloc]initWithFrame:CGRectMake(SCREEN_WIDTH-65, 10, 55, 30)];
            [cell addSubview:btn];
            [btn setTitle:@"复制" forState:UIControlStateNormal];
            [btn setTitleColor:[UIColor grayColor] forState:UIControlStateNormal];
            btn.layer.cornerRadius = 3;
            btn.layer.masksToBounds = YES;
            [btn.layer setBorderColor:[UIColor grayColor].CGColor];
            [btn.layer setBorderWidth:1];
            [btn addTarget:self action:@selector(cellBtnClick) forControlEvents:UIControlEventTouchUpInside];
        }
        else if (indexPath.row == 7){
            rightlab.text = @"cell7777";
        }
        
    }else{
        if (indexPath.row == 0) {
            NSArray * titarr = @[@"序列",@"投注内容",@"赔率",@"金额",@"状态",@"中奖金额"];
            for (int i=0; i<6; i++) {
                UILabel * titlab = [[UILabel alloc]init];
                titlab.frame =  CGRectMake(SCREEN_WIDTH/6*i, 0, SCREEN_WIDTH/6, 49);
                titlab.text =  titarr[i];
                titlab.textColor =  [UIColor redColor];
                titlab.font = [UIFont systemFontOfSize:13];
                titlab.textAlignment = NSTextAlignmentCenter;
                [cell addSubview:titlab];
            }
            UILabel * linelab = [[UILabel alloc]initWithFrame:CGRectMake(0, 49, SCREEN_WIDTH, 1)];
            linelab.backgroundColor = [UIColor groupTableViewBackgroundColor];
            [cell addSubview:linelab];
        }
        else{
            for (int i=0; i<6; i++) {
                NSString * infostr = self.dataSout[i];
                UILabel * titlab = [[UILabel alloc]init];
                titlab.frame =  CGRectMake(SCREEN_WIDTH/6*i, 0, SCREEN_WIDTH/6, 45);
                titlab.textColor =  [UIColor blackColor];
                titlab.font = [UIFont systemFontOfSize:13];
                titlab.textAlignment = NSTextAlignmentCenter;
                [cell addSubview:titlab];
                titlab.text = [NSString stringWithFormat:@"%@",infostr];
                if (i==1) {
                    titlab.numberOfLines = 0;
                    NSArray * infoarr =[infostr componentsSeparatedByString:@","];
                    if (infoarr.count>=6) {
                        titlab.font = [UIFont systemFontOfSize:10];
                    }
                }
                if (i==4) {
                    if ([infostr intValue]==1) {
                       titlab.text =@"中奖";
                        titlab.textColor = [UIColor redColor];
                   }else if ([infostr intValue]==2){
                       titlab.text = @"未中奖";
                       titlab.textColor = [UIColor blackColor];
                   }else if ([infostr intValue]==0){
                       titlab.text = @"未开奖";
                       titlab.textColor = [UIColor blackColor];
                   }
                }
            }
        }
    }
    
    return cell;
}

#pragma mark - cell 点击复制
-(void)cellBtnClick{
    UIPasteboard *paste = [UIPasteboard generalPasteboard];
    paste.string = [NSString stringWithFormat:@"%@",[self.cellDic valueForKey:@"tradeno"]];
    [MBProgressHUD showSuccess:YZMsg(@"复制成功")];
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath{
    return 50;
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

@end
