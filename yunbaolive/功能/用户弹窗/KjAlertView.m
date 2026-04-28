//
//  KjAlertView.m
//  yunbaolive
//
//  Created by mac on 2020/6/8.
//  Copyright © 2020 cat. All rights reserved.
//

#import "KjAlertView.h"

@implementation KjAlertView

/*
// Only override drawRect: if you perform custom drawing.
// An empty implementation adversely affects performance during animation.
- (void)drawRect:(CGRect)rect {
    // Drawing code
}
*/
- (void)awakeFromNib {
    [super awakeFromNib];
    self.SeletimerStr = [[NSString alloc]init];
    self.backgroundColor = [[UIColor blackColor]colorWithAlphaComponent:0.05];
    self.shiLab.layer.masksToBounds =  YES;
    self.fenLab.layer.masksToBounds = YES;
    self.miaoLab.layer.masksToBounds = YES;
    self.shiLab.layer.cornerRadius =8;
    self.fenLab.layer.cornerRadius =8;
    self.miaoLab.layer.cornerRadius =8;
    [self.zhuliBtn addTarget:self action:@selector(zhulibtnClick) forControlEvents:UIControlEventTouchUpInside];
    // 点击手势
    UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(handletapPressInAlertViewGesture:)];
    tapGesture.delegate = self;
    [self addGestureRecognizer:tapGesture];
     self.timer = [NSTimer scheduledTimerWithTimeInterval:1.0 target:self selector:@selector(action) userInfo:nil repeats:YES];
    
}
-(void)action{
    NSString * ttstr = [self getCurrentTimes];
    self.nowTimestr = [NSString stringWithFormat:@"- 当前时间：%@ -",ttstr];
    self.NowTimeLab.text =  self.nowTimestr;
    
}

-(void)setLIveUId:(NSString *)LIveUId{
    self.playuid = LIveUId;
    [YBToolClass postNetworkWithUrl:@"luck.getluckinfo" andParameter:@{@"liveuid":LIveUId} success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
           DLog(@"获取获取主播空降任务 = %@",info);
            NSDictionary * dic = info;
        NSArray * ddc = [dic objectForKey:@"0"];
        NSDictionary * ddcdic = [ddc firstObject];
           //airsum = 已获取助理总数  kj_amount = 总数  uhelp =助力数
        NSString *airsum =[dic objectForKey:@"airsum"];
        if (SCPNullString(airsum)) {
            airsum = @"0";
        }
        NSString * kj_amount = [ddcdic objectForKey:@"kj_amount"];
        NSString * uhelp = [ddcdic objectForKey:@"uhelp"];
        NSString * zuanStr = [NSString stringWithFormat:@"- 空降任务还差：%ld钻 -",[kj_amount integerValue]-[airsum integerValue]];
        self.MoneyLab.text =  zuanStr;
        [self.zhuliBtn setTitle:[NSString stringWithFormat:@"助力（%@）",uhelp] forState:UIControlStateNormal];
       } fail:^{
           
       }];
}

-(void)reloadViewDatasout{
    [YBToolClass postNetworkWithUrl:@"luck.getluckinfo" andParameter:@{@"liveuid":self.playuid} success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        DLog(@"获取获取主播空降任务 = %@",info);
         NSDictionary * dic = info;
     NSArray * ddc = [dic objectForKey:@"0"];
     NSDictionary * ddcdic = [ddc firstObject];
        //airsum = 已获取助理总数  kj_amount = 总数  uhelp =助力数
     NSString *airsum =[dic objectForKey:@"airsum"];
     if (SCPNullString(airsum)) {
         airsum = @"0";
     }
     NSString * kj_amount = [ddcdic objectForKey:@"kj_amount"];
     NSString * uhelp = [ddcdic objectForKey:@"uhelp"];
     NSString * zuanStr = [NSString stringWithFormat:@"- 空降任务还差：%ld钻 -",[kj_amount integerValue]-[airsum integerValue]];
     self.MoneyLab.text =  zuanStr;
     [self.zhuliBtn setTitle:[NSString stringWithFormat:@"助力（%@）",uhelp] forState:UIControlStateNormal];
    } fail:^{
        
    }];
}

-(NSString*)getCurrentTimes{
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    // ----------设置你想要的格式,hh与HH的区别:分别表示12小时制,24小时制 YYYY-MM-dd
    [formatter setDateFormat:@"HH:mm:ss "];
    //现在时间,你可以输出来看下是什么格式
    NSDate *datenow = [NSDate date];
    //----------将nsdate按formatter格式转成nsstring
    NSString *currentTimeString = [formatter stringFromDate:datenow];
    DLog(@"currentTimeString =  %@",currentTimeString);
    return currentTimeString;

}
- (IBAction)HSMBtn:(id)sender {
//    self.currenttag=0;

    SPDateTimePickerView *pickerView = [[SPDateTimePickerView alloc]initWithFrame:CGRectMake(0, 0, [UIScreen mainScreen].bounds.size.width,  [UIScreen mainScreen].bounds.size.height)];
    pickerView.pickerViewMode = SPDatePickerModeTimeAndSecond;
    pickerView.delegate = self;
    pickerView.title = @"预测剩余时间";
//    [self addSubview:pickerView];
      [[UIApplication sharedApplication].keyWindow addSubview:pickerView];
    [pickerView showDateTimePickerView];
}
//选择时间后的回调

#pragma mark - SPDateTimePickerViewDelegate

- (void)didClickFinishDateTimePickerView:(NSString *)date {
    DLog(@"SPDateTime-%@",date);
    self.SeletimerStr =  date;
    NSArray * timearr = [date componentsSeparatedByString:@":"];
    self.shiLab.text = [NSString stringWithFormat:@"%@时",timearr[0]];
    self.fenLab.text = [NSString stringWithFormat:@"%@分",timearr[1]];
    self.miaoLab.text = [NSString stringWithFormat:@"%@秒",timearr[2]];
}

#pragma mark - 点击助力
-(void)zhulibtnClick{
    if (self.SeletimerStr.length<1) {
        return;
    }
//    live.makeluck   "YYYY-MM-dd hh:mm:ss:SSS
    //获取年月日
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    [formatter setDateFormat:@"YYYY-MM-dd"];
    NSDate *datenow = [NSDate date];
    NSString *currentTimeString = [formatter stringFromDate:datenow];
    //获取毫秒
    NSDateFormatter * formatter1 = [[NSDateFormatter alloc ] init];
    [formatter1 setDateFormat:@"YYYY-MM-dd HH:mm:ss:SSS"];
    NSString *date =  [formatter1 stringFromDate:[NSDate date]];
    NSString *timeLocal = [[NSString alloc] initWithFormat:@"%@", date];
    NSArray * SSSarr = [timeLocal componentsSeparatedByString:@":"];
    
    NSString * newtimeStr = [NSString stringWithFormat:@"%@ %@:%@",currentTimeString,self.SeletimerStr,[SSSarr lastObject]];
    DLog(@"确定助力的时间为-%@",newtimeStr);
    //转时间戳
    NSDateFormatter *pFormatter= [[NSDateFormatter alloc]init];
    [pFormatter setDateFormat:@"YYYY-MM-dd HH:mm:ss:SSS"];
    NSDate *pCurrentDate = [pFormatter dateFromString:newtimeStr];
    NSString *timeSp = [NSString stringWithFormat:@"%ld", (long)[pCurrentDate timeIntervalSince1970]*1000];
    DLog(@"转换时间戳 = %@",timeSp);
    NSDictionary * para = @{@"uid":[Config getOwnID],@"liveuid":self.playuid,@"lesstime":timeSp};
    [YBToolClass postNetworkWithUrl:@"luck.makeluck" andParameter:para success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        DLog(@"助力生成订单 = %@",info);
        if (code ==0) {
            NSDictionary * Dic = [info objectForKey:@"0"];
            NSString * numberStr = [NSString stringWithFormat:@"%@",[Dic objectForKey:@"code"]];
            [LEEAlert alert].config
            .LeeTitle(@"您的幸运号码")
            .LeeContent(numberStr)
            .LeeAction(@"确定", ^{
                [self reloadViewDatasout];
            })
            .LeeShow();
        }else{
             [MBProgressHUD showError:minstr(msg)];
        }
        
    } fail:^{

    }];
}



// 点击其他区域关闭弹窗
- (void)handletapPressInAlertViewGesture:(UITapGestureRecognizer *)sender
{
    [self.timer invalidate];
    [self removeFromSuperview];
    
}


- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldReceiveTouch:(UITouch *)touch
{
    CGPoint location = [touch locationInView:self];
    if(CGRectContainsPoint(self.bjimg.frame, location))
    {
        return NO;
    }
 
    return YES;
 
}

- (IBAction)guanbiBtn:(id)sender {
    [self.timer invalidate];
       [self removeFromSuperview];
}


@end
