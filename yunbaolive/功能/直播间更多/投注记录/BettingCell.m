
//
//  BettingCell.m
//  happlylive
//
//  Created by mac on 2020/3/31.
//  Copyright © 2020 cat. All rights reserved.
//

#import "BettingCell.h"

@implementation BettingCell

+(instancetype)cellWithtableView:(UITableView *)tableview addIndexPath:(NSIndexPath *)indexPath {
    
    static NSString *ID = @"myCell";
    
    BettingCell *cell = [tableview cellForRowAtIndexPath:indexPath];
    
    if (!cell) {
        cell = [[BettingCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:ID];
    }
    
    return cell;
}
-(instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    
    if (self) {
        
        self.name = [[UILabel alloc] initWithFrame:CGRectMake(20, 8, _window_width - 30, 20)];
        self.name.textAlignment = NSTextAlignmentLeft;
        self.name.textColor = RGB_COLOR(@"#999999", 1);
        self.name.font = [UIFont systemFontOfSize:13];
        self.infoView = [[UIView alloc]initWithFrame:CGRectMake(20, 25, SCREEN_WIDTH-30, 25)];
        self.infoView.backgroundColor = [UIColor clearColor];
    }
    return self;
}
-(void)setModel:(NSDictionary *)model andCpcode:(NSString *)cpcode ForRowAtIndexPath:(NSIndexPath *)indexPath{
    NSString *str = @"一分六合彩";
    if ([cpcode isEqualToString:@"yflhc"]) {
        str = @"一分六合彩";
    }else if ([cpcode isEqualToString:@"yfk3"]){
        str = @"一分快三";
    }else if ([cpcode isEqualToString:@"yfssc"]){
        str = @"一分时时彩";
    }
    NSString *time = [model objectForKey:@"game_no"];
    self.name.text = [NSString stringWithFormat:@"%@ %@",str,time];
    NSMutableAttributedString *numText=[[NSMutableAttributedString alloc]initWithString:self.name.text attributes:nil];
   [numText addAttribute:NSFontAttributeName value:[UIFont fontWithName:@"Helvetica-Bold" size:15] range:NSMakeRange(0, [str length])];
   [numText addAttribute:NSForegroundColorAttributeName value:RGB_COLOR(@"#333333", 1) range:NSMakeRange(0,5)];
   // 赋值
   self.name.attributedText = numText;
    [self.contentView addSubview:_name];
    [self.contentView addSubview:self.infoView];
    /**
    cpcode = yflhc;
    "end_time" = 1593610391;
    "game_no" = 202007010932;
    id = 745;
    "result_no" = "<null>";// 开奖号码
    */
    NSString *result_no = [model objectForKey:@"result_no"];
    if (SCPNullString(result_no)) {
        return;
    }
    NSArray *resultarray = [result_no componentsSeparatedByString:@","];
    NSArray * shaizi =@[@"骰子1",@"骰子2",@"骰子3",@"骰子4",@"骰子5",@"骰子6"];
    NSInteger coutarr =  resultarray.count;
    if ([cpcode isEqualToString:@"yflhc"]) {
        coutarr+=1;
    }
    
    
    for (int i = 0; i <coutarr ; i ++) {
        if ([cpcode isEqualToString:@"yflhc"]) {
            NSLog(@"一分六合i===%D",i);
           self.number = [[UILabel alloc] initWithFrame:CGRectMake(2+i*(35+5), 8, 30, 30)];
           _number.textColor = [UIColor whiteColor];
           _number.textAlignment = NSTextAlignmentCenter;
           _number.font = [UIFont systemFontOfSize:13.0f];
           if (i < coutarr-2) {
               _number.text = [NSString stringWithFormat:@"%@",resultarray[i]];
               //设置圆角
               _number.layer.cornerRadius = 30/2;
                //将多余的部分切掉
               _number.layer.masksToBounds = YES;
               int luckstrs = [resultarray[i] intValue];
               NSString *luckstr =[NSString stringWithFormat:@"%@",resultarray[i]];
               if ([luckstr intValue]==1 || [luckstr intValue]==2 || [luckstr intValue]==7 || [luckstr intValue] ==8 ||[luckstr intValue]==12 ||[luckstr intValue]==13 ||[luckstr intValue]==18 ||[luckstr intValue]==19 ||[luckstr intValue]==23 ||[luckstr intValue]==24 ||[luckstr intValue]==29 ||[luckstr intValue]==30 ||[luckstr intValue]==34 ||[luckstr intValue]==35 ||[luckstr intValue]==40 ||[luckstr intValue]==45 ||[luckstr intValue]==46) {
                   _number.backgroundColor =GameRedColor;
               }else if ([luckstr intValue]==5 || [luckstr intValue]==6 ||    [luckstr intValue]==11||[luckstr intValue] == 16 ||   [luckstr intValue] == 17 || [luckstr intValue] == 21 || [luckstr intValue] ==22 || [luckstr intValue] == 27 || [luckstr intValue] == 28 || [luckstr intValue] == 32 || [luckstr intValue] == 33 || [luckstr intValue] == 38 || [luckstr intValue] ==39 || [luckstr intValue] == 43 || [luckstr intValue] == 44 || [luckstr intValue] ==49 ) {
                   _number.backgroundColor = GameGrenColor;
               }else {
                   _number.backgroundColor = GameBlueColor;
               }
           }else if (i == coutarr-2){
              _number.text = @"+";
              _number.font = [UIFont fontWithName:@"Helvetica-Bold" size:15];
              _number.textColor = [UIColor blackColor];
           }
           else {
              _number.text = [NSString stringWithFormat:@"%@",[resultarray lastObject]];
              //设置圆角
              _number.layer.cornerRadius = 30/2;
               //将多余的部分切掉
              _number.layer.masksToBounds = YES;
              int luckstrs = [[resultarray lastObject] intValue];
               NSString * luckstr = [NSString stringWithFormat:@"%@",[resultarray lastObject]];
              if ([luckstr intValue]==1 || [luckstr intValue]==2 || [luckstr intValue]==7 || [luckstr intValue] ==8 ||[luckstr intValue]==12 ||[luckstr intValue]==13 ||[luckstr intValue]==18 ||[luckstr intValue]==19 ||[luckstr intValue]==23 ||[luckstr intValue]==24 ||[luckstr intValue]==29 ||[luckstr intValue]==30 ||[luckstr intValue]==34 ||[luckstr intValue]==35 ||[luckstr intValue]==40 ||[luckstr intValue]==45 ||[luckstr intValue]==46) {
                  _number.backgroundColor =GameRedColor;
              }else if ([luckstr intValue]==5 || [luckstr intValue]==6 ||    [luckstr intValue]==11||[luckstr intValue] == 16 ||   [luckstr intValue] == 17 || [luckstr intValue] == 21 || [luckstr intValue] ==22 || [luckstr intValue] == 27 || [luckstr intValue] == 28 || [luckstr intValue] == 32 || [luckstr intValue] == 33 || [luckstr intValue] == 38 || [luckstr intValue] ==39 || [luckstr intValue] == 43 || [luckstr intValue] == 44 || [luckstr intValue] ==49 ) {
                  _number.backgroundColor = GameGrenColor;
              }else {
                  _number.backgroundColor = GameBlueColor;
              }
           }
             [self.infoView addSubview:_number];
        }
        else if ([cpcode isEqualToString:@"yfk3"]){
            NSString * imgestr =[NSString stringWithFormat:@"骰子%@",resultarray[i]];
           UIImageView * imgV = [[UIImageView alloc]init];
           imgV.frame =  CGRectMake(5+(i*40), 8, 30, 30);
           imgV.image =[UIImage imageNamed:imgestr];
            imgV.layer.shadowOpacity = 1;
            imgV.layer.shadowColor = [UIColor lightGrayColor].CGColor;
           [self.infoView addSubview:imgV];
        }
        else if ([cpcode isEqualToString:@"yfssc"]){
            self.number = [[UILabel alloc] initWithFrame:CGRectMake(2+i*(25+5), 0, 25, 25)];
            _number.textColor = [UIColor whiteColor];
            _number.textAlignment = NSTextAlignmentCenter;
            _number.font = [UIFont systemFontOfSize:13.0f];
            _number.backgroundColor = GameRedColor;
            _number.text = [NSString stringWithFormat:@"%@",resultarray[i]];
             [self.infoView addSubview:_number];
        }
    }
    
}




@end
