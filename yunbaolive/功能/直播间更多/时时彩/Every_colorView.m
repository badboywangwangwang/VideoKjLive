//
//  Every_colorView.m
//  happlylive
//
//  Created by mac on 2020/5/6.
//  Copyright © 2020 cat. All rights reserved.
//

#import "Every_colorView.h"
#import "setUp_Chip.h"
#import "select_Chip.h"

@implementation Every_colorView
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
}
- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        
        self.backgroundColor = RGB_COLOR(@"#000000", 1);
          orderList = [NSMutableArray array];
              dicArr = [NSMutableArray array];

        [self daojishi];
        [self everyColorLoad];
        [self uiview1];
        [self creatUI];
    }
    return self;
}
//遮罩显示菜单页面
+ (instancetype)showOnView:(UIView *)view WithFrame:(CGRect)frame {
    
    Every_colorView *VC = [[Every_colorView alloc]initWithFrame:frame];
    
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
-(void)daojishi{
     NSDateFormatter *dateFormatter=[[NSDateFormatter alloc] init];
        [dateFormatter setDateFormat:@"yyyy-MM-dd"];
      
        NSDate *endDate = [dateFormatter dateFromString:[self getyyyymmdd]];
        NSDate *endDate_tomorrow = [[NSDate alloc] initWithTimeIntervalSinceReferenceDate:([endDate timeIntervalSinceReferenceDate] + 24*3600)];
        NSDate *startDate = [NSDate date];
        NSTimeInterval timeInterval =[endDate_tomorrow timeIntervalSinceDate:startDate];
        if (_timer==nil) {
            __block int timeout = timeInterval; //倒计时时间
            if (timeout!=0) {
                dispatch_queue_t queue = dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0);
                _timer = dispatch_source_create(DISPATCH_SOURCE_TYPE_TIMER, 0, 0,queue);
                dispatch_source_set_timer(_timer,dispatch_walltime(NULL, 0),1.0*NSEC_PER_SEC, 0); //每秒执行
                dispatch_source_set_event_handler(_timer, ^{
                    if(timeout<=0){ //倒计时结束，关闭
                        dispatch_source_cancel(_timer);
                        _timer = nil;
                        dispatch_async(dispatch_get_main_queue(), ^{
                            minuteLabel.text = @"00";
                            secondLabel.text = @"00";
                        });
                    }else{
                        int days = (int)(timeout/(3600*24));
                        int hours = (int)((timeout-days*24*3600)/3600);
                        int minute = (int)(timeout-days*24*3600-hours*3600)/60;
                        int second = timeout-days*24*3600-hours*3600-minute*60;
                        dispatch_async(dispatch_get_main_queue(), ^{
    //
    //                        if (minute<10) {
    //                            self.minuteLabel.text = [NSString stringWithFormat:@"0%d",minute];
    //                        }else{
    //                            self.minuteLabel.text = [NSString stringWithFormat:@"%d",minute];
    //                        }
                            if (second<10) {
                                secondLabel.text = [NSString stringWithFormat:@"0%d",second];
                            }else{
                                secondLabel.text = [NSString stringWithFormat:@"%d",second];
                            }
                            
                        });
                        timeout--;
                    }
                });
                dispatch_resume(_timer);
            }
        }
        
}
-(NSString *)getyyyymmdd{
    NSDate *now = [NSDate date];
    NSDateFormatter *formatDay = [[NSDateFormatter alloc] init];
    formatDay.dateFormat = @"yyyy-MM-dd";
    NSString *dayStr = [formatDay stringFromDate:now];
    return dayStr;
}
-(void)creatUI {
 
    UIImageView *logo = [[UIImageView alloc] initWithFrame:CGRectMake(15, 15, 45, 45)];
    logo.image = [UIImage imageNamed:@"一分时时彩"];
    
    UILabel *title = [[UILabel alloc] initWithFrame:CGRectMake(CGRectGetMaxX(logo.frame)+10, logo.frame.origin.y, 100, logo.frame.size.height)];
    title.text = @"一分时时彩";
//    title.text = [gameArray valueForKey:@"game_title"];
    title.textAlignment = NSTextAlignmentLeft;
    title.textColor = [UIColor whiteColor];
    title.font = [UIFont fontWithName:@"Helvetica-Bold" size:15.0f];
    title.font = [UIFont systemFontOfSize:15.0f weight:UIFontWeightHeavy];
    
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
       //    secondLabel.text = @"00：27";
           secondLabel.textAlignment = NSTextAlignmentLeft;
           secondLabel.textColor = [UIColor redColor];
           secondLabel.font = [UIFont fontWithName:@"Helvetica-Bold" size:13.0f];
           
           [self addSubview:secondLabel];
    
    for (int i = 0; i < 8; i ++) {
        
        UILabel *Number = [[UILabel alloc] initWithFrame:CGRectMake((_window_width-10-8*23)+i*(20+3), Current.frame.origin.y+5, 20, 20)];
        if (i != 6) {
            
            Number.text = [NSString stringWithFormat:@"%d",5*i];
            //设置圆角
            Number.layer.cornerRadius = 5;
             //将多余的部分切掉
            Number.layer.masksToBounds = YES;
            
            if (i == 0 || i == 3 || i == 7) {
                
                Number.backgroundColor = RGB_COLOR(@"#5797dc", 1);
            }else if (i == 1 || i == 4) {
                
                Number.backgroundColor = RGB_COLOR(@"#eb716f", 1);
            }else if (i == 2 || i == 5) {
                
                Number.backgroundColor = RGB_COLOR(@"#72af4d", 1);
            }
        }else {
            
            Number.text = @"+";
        }
        Number.textColor = [UIColor whiteColor];
        Number.textAlignment = NSTextAlignmentCenter;
        Number.font = [UIFont systemFontOfSize:13.0f];
        
        [self addSubview:Number];
    }
btnn = [UIButton buttonWithType:UIButtonTypeCustom];
           btnn.frame = CGRectMake(0*(_window_width/3), CGRectGetMaxY(Current.frame)+10, _window_width/3, 35);
           [btnn setTitle:@"第一球两面" forState:UIControlStateNormal];
           [btnn addTarget:self action:@selector(clickswitch:) forControlEvents:UIControlEventTouchUpInside];
               btnn.backgroundColor = RGB_COLOR(@"#000000", 0.4);
           btnn.backgroundColor = RGB_COLOR(@"#e9545e", 1);
           btnn.titleLabel.font = [UIFont fontWithName:@"Helvetica-Bold" size:13.0f];

                     RecordButt = btnn;
           UIButton *btn1 = [UIButton buttonWithType:UIButtonTypeCustom];
                  btn1.frame = CGRectMake(1*(_window_width/3), CGRectGetMaxY(Current.frame)+10, _window_width/3, 35);
                  [btn1 setTitle:@"第一球VS第五球" forState:UIControlStateNormal];
           [btn1 addTarget:self action:@selector(clickswitch2:) forControlEvents:UIControlEventTouchUpInside];
                 btn1.backgroundColor = RGB_COLOR(@"#000000", 0.4);
    btn1.titleLabel.font = [UIFont fontWithName:@"Helvetica-Bold" size:13.0f];

                      RecordButt = btn1;
           UIButton *btn2 = [UIButton buttonWithType:UIButtonTypeCustom];
                  btn2.frame = CGRectMake(2*(_window_width/3), CGRectGetMaxY(Current.frame)+10, _window_width/3, 35);
                  [btn2 setTitle:@"全5中1" forState:UIControlStateNormal];
           [btn2 addTarget:self action:@selector(clickswitch3:) forControlEvents:UIControlEventTouchUpInside];
                 btn2.backgroundColor = RGB_COLOR(@"#000000", 0.4);
             btn2.titleLabel.font = [UIFont fontWithName:@"Helvetica-Bold" size:13.0f];

                       RecordButt = btn2;
        [self addSubview:btnn];
    [self addSubview:btn1];

    [self addSubview:btn2];


   // }
    
    UILabel *labelX = [[UILabel alloc] initWithFrame:CGRectMake(0, self.frame.size.height - 50, _window_width, 1)];
    labelX.backgroundColor = RGB_COLOR(@"#333333", 1);
    
    UIButton *balance = [UIButton buttonWithType:UIButtonTypeCustom];
    balance.frame = CGRectMake(10, labelX.frame.origin.y+5, 100, 40);
    [balance setTitle:@"312.12" forState:UIControlStateNormal];
    [balance setImage:[UIImage imageNamed:@"live_hundred_bull_bet_win_icon"] forState:UIControlStateNormal];
    balance.titleLabel.font = [UIFont fontWithName:@"Helvetica-Bold" size:15.0f];
    //button图片的偏移量，距上左下右分别(10, 10, 10, 60)像素点
    balance.imageEdgeInsets = UIEdgeInsetsMake(10, 0, 10, 80);
    //button标题的偏移量，这个偏移量是相对于图片的
    balance.titleEdgeInsets = UIEdgeInsetsMake(0, -50, 0, 0);
    
    
    UIButton *Recharge = [UIButton buttonWithType:UIButtonTypeCustom];
    Recharge.frame = CGRectMake(CGRectGetMaxX(balance.frame), balance.frame.origin.y+5, 70, 30);
    [Recharge setTitle:@"去充值" forState:UIControlStateNormal];
    Recharge.titleLabel.font = [UIFont systemFontOfSize:13.0f];
    
    Recharge.layer.cornerRadius = 15;
    //边框宽度
    Recharge.layer.borderWidth = 2;
    Recharge.layer.borderColor = RGB_COLOR(@"#ebbb4c", 1).CGColor;//阴影的颜色
    
    
    UIButton *Betting = [UIButton buttonWithType:UIButtonTypeCustom];
    Betting.frame = CGRectMake(_window_width - 90, balance.frame.origin.y, 80, balance.frame.size.height);
    [Betting setTitle:@"投注" forState:UIControlStateNormal];
    Betting.backgroundColor = RGB_COLOR(@"#e9545e", 1);
    Betting.titleLabel.font = [UIFont fontWithName:@"Helvetica-Bold" size:15.0f];
    //设置圆角
    Betting.layer.cornerRadius = 20;
     //将多余的部分切掉
    Betting.layer.masksToBounds = YES;
    [Betting addTarget:self action:@selector(bettingClick:) forControlEvents:UIControlEventTouchUpInside];
    self.chip = [UIButton buttonWithType:UIButtonTypeCustom];
    self.chip.frame = CGRectMake(Betting.frame.origin.x - 60, Betting.frame.origin.y, 45, 45);
    [self.chip setImage:[UIImage imageNamed:@"筹码50"] forState:UIControlStateNormal];
    [self.chip addTarget:self action:@selector(setupClick) forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:labelX];
    [self addSubview:balance];
    [self addSubview:Recharge];
    [self addSubview:Betting];
    [self addSubview:self.chip];
}
-(void)uiview1{
    btnV1 = [[UIView alloc]initWithFrame:CGRectMake(2, _window_height/4-20, _window_width-4, 130)];
             btnV1.backgroundColor = RGB_COLOR(@"#333333", 1);
    [self addSubview:btnV1];

     NSArray *arr1 = @[@"单",@"双",@"大",@"小"];
       for (int i = 0; i < arr1.count; i ++) {
           btn1 = [UIButton buttonWithType:UIButtonTypeCustom];
           btn1.frame = CGRectMake((49+30)*i+30, 30, 49, 49);
           [btn1 setTitle:arr1[i] forState:UIControlStateNormal];
           [btn1 setTitleColor:RGB_COLOR(@"#984642", 1) forState:UIControlStateNormal];
           //设置圆角
           btn1.layer.cornerRadius = 5;
           //将多余的部分切掉
           btn1.layer.masksToBounds = YES;
           btn1.backgroundColor = [UIColor whiteColor];
           btn1.titleLabel.font = [UIFont systemFontOfSize:21];
           [btn1 addTarget:self action:@selector(clickSelection:) forControlEvents:UIControlEventTouchUpInside];

           UILabel *labelD = [UILabel new];
            [btnV1 addSubview:labelD];
      labelD.sd_layout
           .leftSpaceToView(btnV1, 18+i*83+20)
           .topSpaceToView(btn1, 20)
           .heightIs(15)
           .widthIs(40);


           labelD.text=@"1.97";labelD.textColor=[UIColor whiteColor];
           labelD.font=[UIFont systemFontOfSize:12];
          
           [btnV1 addSubview:btn1];
            [self addSubview:btnV1];
       }
}
-(void)uiview2{
btnV2 = [[UIView alloc]initWithFrame:CGRectMake(2, _window_height/4-20, _window_width-4, 140)];
     NSArray *arr1 = @[@"单",@"双",@"大",@"小"];
           for (int i = 0; i < arr1.count; i ++) {
               btn2 = [UIButton buttonWithType:UIButtonTypeCustom];
               btn2.frame = CGRectMake((49+30)*i+30, 30, 49, 49);
               [btn2 setTitle:arr1[i] forState:UIControlStateNormal];
               [btn2 setTitleColor:RGB_COLOR(@"#984642", 1) forState:UIControlStateNormal];
               //设置圆角
               btn2.layer.cornerRadius = 5;
               //将多余的部分切掉
               btn2.layer.masksToBounds = YES;
               btn2.backgroundColor = [UIColor whiteColor];
               btn2.titleLabel.font = [UIFont systemFontOfSize:21];
               [btn2 addTarget:self action:@selector(clickSelection:) forControlEvents:UIControlEventTouchUpInside];


               UILabel *labelD = [UILabel new];
                [btnV2 addSubview:labelD];
          labelD.sd_layout
               .leftSpaceToView(btnV2, 18+i*83+20)
               .topSpaceToView(btn2, 20)
               .heightIs(15)
               .widthIs(40);


               labelD.text=@"1.97";labelD.textColor=[UIColor whiteColor];
               labelD.font=[UIFont systemFontOfSize:12];
              
               [btnV2 addSubview:btn2];
                [self addSubview:btnV2];
           }
}
-(void)uiview3{
     btnV3 = [[UIView alloc]initWithFrame:CGRectMake(2, _window_height/4-20, _window_width-4, 140)];
              btnV3.backgroundColor = RGB_COLOR(@"#333333", 1);
           int totalColums = 5;
           CGFloat margin = (_window_width - totalColums *60+15)/(totalColums+1);
              NSArray *arr2 = @[@"0",@"1",@"2",@"3",@"4",@"5",@"6",@"7",@"8",@"9"];
              for (int i = 0; i < arr2.count; i ++) {

                  btn3 = [UIButton buttonWithType:UIButtonTypeCustom];
                  [btn3 setTitle:arr2[i] forState:UIControlStateNormal];
                  [btn3 setTitleColor:RGB_COLOR(@"#984642", 1) forState:UIControlStateNormal];
                  //设置圆角
                  btn3.layer.cornerRadius = 5;
                  //将多余的部分切掉
                  btn3.layer.masksToBounds = YES;
                  btn3.backgroundColor = [UIColor whiteColor];
                  btn3.titleLabel.font = [UIFont systemFontOfSize:21];
                  [btn3 addTarget:self action:@selector(clickSelection:) forControlEvents:UIControlEventTouchUpInside];
                  int row = i/totalColums;
                            int col = i%totalColums;
                  CGFloat X = margin + col*(49+margin);
                  CGFloat Y = row * (35 + margin+20)+10;
                  btn3.frame = CGRectMake(X,Y,49,49);
     
                  UILabel *labelD = [UILabel new];
                  labelD.frame = CGRectMake(30+i*(70), CGRectGetMaxY(RecordButt.frame)-18,40, 15);
                  labelD.text=@"2.24";
                  labelD.textColor=[UIColor whiteColor];
                   labelD.font=[UIFont systemFontOfSize:12];
                  [btnV3 addSubview:labelD];
                  
                  UILabel *labelD2 = [UILabel new];
                  [btnV3 addSubview:labelD2];
       labelD2.sd_layout
       .leftSpaceToView(btnV3, 30+i*70)
       .topSpaceToView(btn3, 5)
       .heightIs(15)
       .widthIs(40);
       labelD2.text=@"2.24";
       labelD2.textColor=[UIColor whiteColor];
        labelD2.font=[UIFont systemFontOfSize:12];
                  [btnV3 addSubview:btn3];
                  [self addSubview:btnV3];

              }

}

#pragma mark -切换
-(void)clickswitch:(UIButton *)btn {
 
    [self uiview1];
    [btnV2 removeFromSuperview];
       [btnV3 removeFromSuperview];
    btn.backgroundColor = RGB_COLOR(@"#e9545e", 1);
   
    
    RecordButt.layer.cornerRadius = 0;
    RecordButt.layer.masksToBounds = YES;
    RecordButt.backgroundColor = RGB_COLOR(@"#000000", 0.4);
    
    RecordButt = btn;
}
-(void)clickswitch2:(UIButton *)btn {

     [self uiview2];
    [btnV1 removeFromSuperview];
    [btnV3 removeFromSuperview];

    btn.backgroundColor = RGB_COLOR(@"#e9545e", 1);

    btnn.backgroundColor = RGB_COLOR(@"#000000", 0.4);

    RecordButt.layer.cornerRadius = 0;
    RecordButt.layer.masksToBounds = YES;
    RecordButt.backgroundColor = RGB_COLOR(@"#000000", 0.4);
    RecordButt = btn;
}
-(void)clickswitch3:(UIButton *)btn {
     [self uiview3];
     [btnV1 removeFromSuperview];
     [btnV2 removeFromSuperview];
    btn.backgroundColor = RGB_COLOR(@"#e9545e", 1);
btnn.backgroundColor = RGB_COLOR(@"#000000", 0.4);
    RecordButt.layer.cornerRadius = 0;
    RecordButt.layer.masksToBounds = YES;
    RecordButt.backgroundColor = RGB_COLOR(@"#000000", 0.4);
    RecordButt = btn;
}
-(void)setValue:(UIImage *)img{
    [self.chip setImage:img forState:0];
}
#pragma mark -点击压中
-(void)clickSelection:(UIButton *)btn {
 
    if (!btn.selected) {
              btn.backgroundColor = [UIColor whiteColor];

    } else {
         btn.backgroundColor = RGB_COLOR(@"#e9545e", 1);
                   RecordButt1 = btn;
    }
    btn.selected = !btn.selected;

}
-(void)setupClick{
    setupView = [setUp_Chip new];
    setupView.frame = CGRectMake(0, 0, _window_width, _window_height);
//    [setupView getValue:^(UIImage * _Nonnull stringValue) {
//        [self.chip setImage:stringValue forState:0];
//    }];
    [self.chip setImage:_selectimg forState:0];
    [self addSubview:setupView];

}
-(void)bettingClick:(UIButton *)btn {
clickView = [select_Chip new];
    clickView.betString = RecordButt.titleLabel.text;
       clickView.recordStr = RecordButt1.titleLabel.text;
       clickView.priceStr = balance.titleLabel.text;
       clickView.betpriceStr = self.chip.titleLabel.text;
[self addSubview:clickView];
clickView.backgroundColor = [UIColor whiteColor];
 clickView.sd_layout
   .bottomEqualToView(self)
   .leftSpaceToView(self, 0)
   .heightIs(500)
   .widthIs(Screen_width);
self.backgroundColor = [UIColor blackColor];

}
-(void)everyColorLoad{
    AFHTTPSessionManager *manager = [AFHTTPSessionManager manager];
              manager.responseSerializer.acceptableContentTypes = [NSSet setWithObjects:@"text/plain",@"text/json",@"application/json",@"text/javascript",@"text/html",nil];
             manager.requestSerializer = [AFHTTPRequestSerializer serializer];
             manager.responseSerializer = [AFHTTPResponseSerializer serializer];
    NSString *url = [h5url stringByAppendingFormat:@"/server.php/Game.ssc?code=cqssc"];
        [manager POST:url parameters:@{} progress:^(NSProgress * _Nonnull uploadProgress) {
              
          } success:^(NSURLSessionDataTask * _Nonnull task, id  _Nullable responseObject) {
              
              LossDic=[NSJSONSerialization JSONObjectWithData:responseObject options:NSJSONReadingMutableContainers error:nil];
              NSString *Code = [NSString stringWithFormat:@"%@",[LossDic objectForKey:@"code"]];
              DLog(@"______Dic  %@",LossDic);
              if ([Code isEqualToString:@"0"]) {
                  [MBProgressHUD hideHUD];
              }
              
          } failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {
            
              [MBProgressHUD hideHUD];
          }];
}

@end



