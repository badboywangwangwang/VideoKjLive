//
//  GameResultsView.m
//  yunbaolive
//
//  Created by mac on 2020/6/30.
//  Copyright © 2020 cat. All rights reserved.
//

#import "GameResultsView.h"

@implementation GameResultsView

- (void)awakeFromNib {
    [super awakeFromNib];
//    self.backgroundColor = [[UIColor lightGrayColor]colorWithAlphaComponent:0.1];
    self.layer.masksToBounds = YES;
    self.layer.cornerRadius =2.0;
    [self createUI];
}
-(void)createUI{
    
}
-(void)setGameLuckNumber:(NSString *)luckNumber andlessueNum:(NSString *)lessueNum andCpcode:(NSString * )cpcode{
    if (luckNumber.length<1) {
        return;
    }
    NSArray * luckNumberArr = [luckNumber componentsSeparatedByString:@","];
    UIView * infogameView = [[UIView alloc]init];
    infogameView.backgroundColor = [UIColor clearColor];
    infogameView.frame = CGRectMake(0, 0, self.width, self.infoView.height);
    [self.infoView addSubview:infogameView];
    if ([cpcode isEqualToString:@"yflhc"]) {
        //六合
       self.TitleLab.text = [NSString stringWithFormat:@"一分六合"];
        self.infolab.text = [NSString stringWithFormat:@"%@期开奖",lessueNum];
        NSInteger coutarr =  luckNumberArr.count;
        coutarr=coutarr+2;
        for (int i =0; i<coutarr; i++) {
            NSString * luckstr = luckNumberArr[i];
            UILabel * numblab =[[UILabel alloc]init];
            numblab.frame = CGRectMake(10+(i*25), 8, 22, 22);
            numblab.layer.masksToBounds = YES;
            numblab.layer.cornerRadius = 22/2;
            numblab.text = luckstr;
            numblab.font =[UIFont systemFontOfSize:11];
            numblab.textColor = [UIColor whiteColor];
            numblab.textAlignment = NSTextAlignmentCenter;
            [infogameView addSubview:numblab];
           if (i < coutarr-3) {
              numblab.text = [NSString stringWithFormat:@"%@",luckNumberArr[i]];
              numblab.layer.cornerRadius = 22/2;
              numblab.layer.masksToBounds = YES;
              NSString *luckstr =[NSString stringWithFormat:@"%@",luckNumberArr[i]];
              if ([luckstr intValue]==1 || [luckstr intValue]==2 || [luckstr intValue]==7 || [luckstr intValue] ==8 ||[luckstr intValue]==12 ||[luckstr intValue]==13 ||[luckstr intValue]==18 ||[luckstr intValue]==19 ||[luckstr intValue]==23 ||[luckstr intValue]==24 ||[luckstr intValue]==29 ||[luckstr intValue]==30 ||[luckstr intValue]==34 ||[luckstr intValue]==35 ||[luckstr intValue]==40 ||[luckstr intValue]==45 ||[luckstr intValue]==46) {
                  numblab.backgroundColor =GameRedColor;
              }else if ([luckstr intValue]==5 || [luckstr intValue]==6 ||    [luckstr intValue]==11||[luckstr intValue] == 16 ||   [luckstr intValue] == 17 || [luckstr intValue] == 21 || [luckstr intValue] ==22 || [luckstr intValue] == 27 || [luckstr intValue] == 28 || [luckstr intValue] == 32 || [luckstr intValue] == 33 || [luckstr intValue] == 38 || [luckstr intValue] ==39 || [luckstr intValue] == 43 || [luckstr intValue] == 44 || [luckstr intValue] ==49 ) {
                  numblab.backgroundColor = GameGrenColor;
              }else {
                  numblab.backgroundColor = GameBlueColor;
              }
          }else if (i == coutarr-3){
             numblab.text = @"+";
             numblab.font = [UIFont fontWithName:@"Helvetica-Bold" size:15];
             numblab.textColor = [UIColor blackColor];
          }
          else if (i == coutarr-2) {
              numblab.text = [NSString stringWithFormat:@"%@",luckNumberArr [luckNumberArr.count -1]];
             //设置圆角
             numblab.layer.cornerRadius = 22/2;
              //将多余的部分切掉
             numblab.layer.masksToBounds = YES;
             int luckstrs = [luckNumberArr [luckNumberArr.count -1] intValue];
              NSString * luckstr = [NSString stringWithFormat:@"%@",luckNumberArr [luckNumberArr.count -1]];
             if ([luckstr intValue]==1 || [luckstr intValue]==2 || [luckstr intValue]==7 || [luckstr intValue] ==8 ||[luckstr intValue]==12 ||[luckstr intValue]==13 ||[luckstr intValue]==18 ||[luckstr intValue]==19 ||[luckstr intValue]==23 ||[luckstr intValue]==24 ||[luckstr intValue]==29 ||[luckstr intValue]==30 ||[luckstr intValue]==34 ||[luckstr intValue]==35 ||[luckstr intValue]==40 ||[luckstr intValue]==45 ||[luckstr intValue]==46) {
                 numblab.backgroundColor =GameRedColor;
             }else if ([luckstr intValue]==5 || [luckstr intValue]==6 ||    [luckstr intValue]==11||[luckstr intValue] == 16 ||   [luckstr intValue] == 17 || [luckstr intValue] == 21 || [luckstr intValue] ==22 || [luckstr intValue] == 27 || [luckstr intValue] == 28 || [luckstr intValue] == 32 || [luckstr intValue] == 33 || [luckstr intValue] == 38 || [luckstr intValue] ==39 || [luckstr intValue] == 43 || [luckstr intValue] == 44 || [luckstr intValue] ==49 ) {
                 numblab.backgroundColor = GameGrenColor;
             }else {
                 numblab.backgroundColor = GameBlueColor;
             }
              
              
          }
          else {
              NSString * lastStr = luckNumberArr[luckNumberArr.count -1];
              int lastSint = [lastStr intValue];
              UIImageView * imgV = [[UIImageView alloc]init];
              imgV.frame = CGRectMake(20+(i*25), 8, 22, 22);
              imgV.layer.masksToBounds = YES;
              imgV.layer.cornerRadius = 22/2;
              [infogameView addSubview:imgV];
              if( lastSint == 1 || lastSint == 13 || lastSint == 25  ||  lastSint == 37 ){
                  imgV.image = [UIImage imageNamed:@"A鼠"];
                 }else if (lastSint == 12 || lastSint == 24  || lastSint == 36  ||  lastSint == 48){
                     imgV.image = [UIImage imageNamed:@"A牛"];
                 }else if (lastSint == 11  || lastSint == 23  || lastSint == 35  ||  lastSint == 47){
                     imgV.image = [UIImage imageNamed:@"A虎"];
                 }else if (lastSint == 10 || lastSint == 22  || lastSint == 34  ||  lastSint == 46){
                     imgV.image = [UIImage imageNamed:@"A兔"];
                 }else if (lastSint == 9 || lastSint == 21  || lastSint == 33 ||  lastSint == 45){
                     imgV.image = [UIImage imageNamed:@"A龙"];
                 }else if (lastSint == 8 || lastSint == 20  || lastSint == 32  ||  lastSint == 44 ){
                     imgV.image = [UIImage imageNamed:@"A蛇"];
                 }else if (lastSint == 7 || lastSint == 19  || lastSint == 31  ||  lastSint == 43){
                     imgV.image = [UIImage imageNamed:@"A马"];
                 }else if (lastSint == 6 || lastSint == 18 || lastSint == 30  || lastSint == 42 ){
                     imgV.image = [UIImage imageNamed:@"A羊"];
                 }else if (lastSint == 5 || lastSint == 17  || lastSint == 29  ||  lastSint == 41){
                     imgV.image = [UIImage imageNamed:@"A猴"];
                 }else if (lastSint == 4 || lastSint == 16  || lastSint == 28  ||  lastSint == 40){
                     imgV.image = [UIImage imageNamed:@"A鸡"];
                 }else if (lastSint == 3 || lastSint == 15  || lastSint == 27  ||  lastSint == 39){
                     imgV.image = [UIImage imageNamed:@"A狗"];
                 }else if (lastSint == 2 || lastSint == 14 || lastSint == 26  ||  lastSint == 38){
                     imgV.image = [UIImage imageNamed:@"A猪"];
                 }
          }
        }
    }else if ([cpcode isEqualToString:@"yfk3"]){
        //快三
        self.TitleLab.text = [NSString stringWithFormat:@"一分快三"];
        self.infolab.text = [NSString stringWithFormat:@"%@期开奖",lessueNum];
//       NSArray * shaizi =@[@"骰子1",@"骰子2",@"骰子3",@"骰子4",@"骰子5",@"骰子6"];
        for (int i =0; i<luckNumberArr.count; i++) {
            NSString * imgName = luckNumberArr[i];
            UIImageView * imgV = [[UIImageView alloc]init];
            imgV.frame =  CGRectMake(15+(i*25), 8, 22, 22);
            imgV.image =[UIImage imageNamed:[NSString stringWithFormat:@"骰子%@",imgName]];
            imgV.layer.shadowOpacity = 1;
            imgV.layer.shadowColor = [UIColor lightGrayColor].CGColor;
            [infogameView addSubview:imgV];
        }
    }else if ([cpcode isEqualToString:@"yfssc"]){
        //时时
        self.TitleLab.text = [NSString stringWithFormat:@"一分时时"];
        self.infolab.text = [NSString stringWithFormat:@"%@期开奖",lessueNum];
        for (int i =0; i<luckNumberArr.count; i++) {
            NSString * luckstr = luckNumberArr[i];
            UILabel * numblab =[[UILabel alloc]init];
            numblab.frame = CGRectMake(10+(i*25), 8, 22, 22);
            numblab.layer.masksToBounds = YES;
            numblab.layer.cornerRadius = 22/2;
            numblab.text = luckstr;
            numblab.font = [UIFont systemFontOfSize:11];
            numblab.textColor = [UIColor whiteColor];
            numblab.textAlignment = NSTextAlignmentCenter;
            numblab.backgroundColor = GameRedColor;
            [infogameView addSubview:numblab];
        }
    }
}



- (IBAction)closeBtnClick:(id)sender {
    [self removeFromSuperview];
}


@end
