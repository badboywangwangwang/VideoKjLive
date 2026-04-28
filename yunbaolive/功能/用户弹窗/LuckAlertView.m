//
//  LuckAlertView.m
//  yunbaolive
//
//  Created by mac on 2020/6/8.
//  Copyright © 2020 cat. All rights reserved.
//

#import "LuckAlertView.h"
#import "LuckAlertCell.h"
@implementation LuckAlertView
- (IBAction)CloseBtnClick:(id)sender {
    [self removeFromSuperview];
}
- (void)awakeFromNib {
    [super awakeFromNib];
    self.backgroundColor = [[UIColor blackColor]colorWithAlphaComponent:0.05];
    self.dataSout = [[NSMutableArray alloc]init];
    [self getairhelp];
    self.tabLeV.delegate = self;
    self.tabLeV.dataSource = self;
    self.tabLeV.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.tabLeV.separatorColor = [UIColor clearColor];
    self.tabLeV.tableFooterView = [[UIView alloc] initWithFrame:CGRectZero];
    self.tabLeV.tableFooterView = [UIView new];

   
}
-(void)getairhelp{
    //luck.getairhelp
    [YBToolClass postNetworkWithUrl:@"luck.getairhelp" andParameter:@{} success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        NSArray * arr = info;
        self.dataSout =  [arr firstObject];
        dispatch_async(dispatch_get_main_queue(), ^{
            [self.tabLeV reloadData];
        });
    } fail:^{
        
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
    LuckAlertCell *cell = [tableView dequeueReusableCellWithIdentifier:@"LuckAlertCell"];
    if (!cell) {
        cell = [[[NSBundle mainBundle] loadNibNamed:@"LuckAlertCell" owner:nil options:nil] lastObject];
    }
    cell.backgroundColor = [UIColor clearColor];
    NSDictionary * dic = self.dataSout[indexPath.row];
    /**
        {
            "id": "46",
            "uid": "36960",
            "liveuid": "36960"---主播id,
            "code": "1591587197788",幸运号码
            "kjno": "20200608",期号
            "isluck": "0",是否中奖
            "status": "1",是否已经结束
            "amount": "1000",助力金额
            "luckno": "1591587356920"开奖号码
        }
     */
    if (indexPath.row%2==0) {
        cell.backgroundColor = [UIColor groupTableViewBackgroundColor];
    }else{
        cell.backgroundColor = [UIColor whiteColor];
    }
    NSString * kjno = [NSString stringWithFormat:@"%@",[dic objectForKey:@"kjno"]];
    NSString * luckno = [NSString stringWithFormat:@"%@",[dic objectForKey:@"luckno"]];
    NSString *isluck = [NSString stringWithFormat:@"%@",[dic objectForKey:@"isluck"]];
    NSString *amount = [NSString stringWithFormat:@"%@",[dic objectForKey:@"amount"]];
    NSString *code = [NSString stringWithFormat:@"%@",[dic objectForKey:@"code"]];
    if (luckno.length<1) {
        luckno = @"-";
    }
    cell.qihaolab.text = kjno;
    cell.mynumbLab.text = code;
    cell.lucknumbLab.text = luckno;
    cell.moneyLab.text = amount;
    if ([isluck intValue]<1) {
        //没中
//        cell.lcIMg.image = [UIImage imageNamed:@"zn哭脸"];
        cell.islucklab.text = @"否";
    }else{
        //中啦
//        cell.lcIMg.image = [UIImage imageNamed:@"zn笑脸"];
        cell.islucklab.text = @"是";
    }
    
    
    return cell;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 45;
}
-(void) tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    DLog(@"tablview 点击时间");
}

/*
// Only override drawRect: if you perform custom drawing.
// An empty implementation adversely affects performance during animation.
- (void)drawRect:(CGRect)rect {
    // Drawing code
}
*/

@end
