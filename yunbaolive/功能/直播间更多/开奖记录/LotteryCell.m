//
//  LotteryCell.m
//  happlylive
//
//  Created by mac on 2020/3/31.
//  Copyright © 2020 cat. All rights reserved.
//

#import "LotteryCell.h"

@implementation LotteryCell

+(instancetype)cellWithtableView:(UITableView *)tableview addIndexPath:(NSIndexPath *)indexPath {
    
    static NSString *ID = @"myCell";
    
    LotteryCell *cell = [tableview cellForRowAtIndexPath:indexPath];
    
    if (!cell) {
        cell = [[LotteryCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:ID];
    }
    
    return cell;
}
-(instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    
    if (self) {
        
        self.time = [[UILabel alloc] initWithFrame:CGRectMake(10, 4, _window_width/3+15, 20)];
        self.time.textAlignment = NSTextAlignmentLeft;
        self.time.textColor = RGB_COLOR(@"#999999", 1);
        self.time.font = [UIFont systemFontOfSize:13.0f];
        
        self.name = [[UILabel alloc] initWithFrame:CGRectMake(self.time.frame.origin.x, CGRectGetMaxY(self.time.frame)+4, self.time.frame.size.width, 25)];
        self.name.textAlignment = NSTextAlignmentLeft;
        self.name.textColor = RGB_COLOR(@"#333333", 1);
        self.name.font = [UIFont fontWithName:@"Helvetica-Bold" size:15.0f];
        
        self.cellHeight = CGRectGetMaxY(self.name.frame)+10;
        
        UILabel *labelX = [[UILabel alloc] initWithFrame:CGRectMake(CGRectGetMaxX(self.time.frame), 15, 1, self.cellHeight - 30)];
        labelX.backgroundColor = RGB_COLOR(@"#999999", 1);
        
        self.amount = [[UILabel alloc] initWithFrame:CGRectMake(CGRectGetMaxX(labelX.frame)+20, self.time.frame.origin.y, (_window_width/2-40)/2, self.time.frame.size.height)];
        self.amount.textAlignment = NSTextAlignmentCenter;
        self.amount.textColor = RGB_COLOR(@"#999999", 1);
        self.amount.font = [UIFont systemFontOfSize:13.0f];
        
        self.money = [[UILabel alloc] initWithFrame:CGRectMake(self.amount.frame.origin.x, self.name.frame.origin.y, self.amount.frame.size.width, self.name.frame.size.height)];
        self.money.textAlignment = NSTextAlignmentCenter;
        self.money.textColor = RGB_COLOR(@"#e9545e", 1);
        self.money.font = [UIFont systemFontOfSize:17.0f];
        
        UILabel *labelX1 = [[UILabel alloc] initWithFrame:CGRectMake(CGRectGetMaxX(self.amount.frame)+20, 15, 1, self.cellHeight - 30)];
        labelX1.backgroundColor = RGB_COLOR(@"#999999", 1);
        
        self.state = [[UIImageView alloc] initWithFrame:CGRectMake(CGRectGetMaxX(labelX1.frame)+20, self.cellHeight/2-24, 48, 48)];
        self.DjsTime = [[UILabel alloc]initWithFrame:CGRectMake(CGRectGetMaxX(labelX1.frame)+20, self.cellHeight/2-24, 48, 48)];
        self.DjsTime.textAlignment = NSTextAlignmentCenter;
        self.DjsTime.textColor = [UIColor blackColor];
        self.DjsTime.font = [UIFont systemFontOfSize:14];
        
        [self addSubview:labelX];
        [self addSubview:labelX1];
    }
    return self;
}
-(void)setModel:(NSDictionary *)model {
    /**
       {
           cpcode = yflhc;
           id = 215;
           ip = "10.126.215.42";
           issueno = 202007080433;
           mobile = 18611369527;
           money = "2.00";
           multiple = 1;
           oddtime = 1594197213;
           resutnumber = "3,6,16,32,39,10";
           "rule_class" = slm;
           "rule_code" = "\U53cc";
           source = ZBAPP;
           status = 2; //1 中奖 2 没奖  0 没开显示倒计时
           tradeno = 2020070810056511;
           winmoney = "0.00";
       }
    */
    NSString * cpCode = [model objectForKey:@"cpcode"];
    if ([cpCode isEqualToString:@"yflhc"]) {
        self.name.text = @"一分六合彩";
    }else if ([cpCode isEqualToString:@"yfk3"]){
        self.name.text = @"一分快三";
    }else if ([cpCode isEqualToString:@"yfssc"]){
         self.name.text = @"一分时时彩";
    }
    NSString * timestr = [NSString getTimeFromTimestampWithTimeStr:[model objectForKey:@"oddtime"]];
    self.time.text = timestr;
    self.amount.text = @"投注金额";
    NSString * modey = [model objectForKey:@"money"];//单注金额
    NSString * multiple = [model objectForKey:@"multiple"];//单注倍数
    NSString *rule_code = [model objectForKey:@"rule_code"];//下注内空
    NSArray * ruleCodeArr = [rule_code componentsSeparatedByString:@","];
    NSString * cellmoney = [NSString stringWithFormat:@"%.2f",[modey floatValue]*[multiple floatValue]*ruleCodeArr.count];
    self.money.text = cellmoney;
//    self.state.image = [UIImage imageNamed:@"已中奖"];
    NSString * status = [model objectForKey:@"status"];
    if ([status intValue]==1) {
        self.state.image = [UIImage imageNamed:@"game中奖"];
    }else if ([status intValue]==2){
        self.state.image = [UIImage imageNamed:@"game未中奖"];
    }else{
        if (self.cellStateBlock) {
            self.cellStateBlock();
        }
    }
}
- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end
