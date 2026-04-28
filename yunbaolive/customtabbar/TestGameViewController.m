//
//  TestGameViewController.m
//  yunbaolive
//
//  Created by mac on 2020/6/16.
//  Copyright © 2020 cat. All rights reserved.
//

#import "TestGameViewController.h"
#import "BettingView.h"
#import "LotteryView.h"
#import "Liuhe_colorView.h"
#import "setUp_Chip.h"
@interface TestGameViewController ()

@end

@implementation TestGameViewController
- (void)viewDidLoad {
    
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor whiteColor];
    // Do any additional setup after loading the view
    for (int i=0; i<5; i++) {
        UIButton * btn = [[UIButton alloc]init];
        [btn setTitle:[NSString stringWithFormat:@"Btn - %d",i] forState:UIControlStateNormal];
        btn.tag = 970+i;
        [btn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        btn.frame = CGRectMake(50, 70*i+IS_IPHONE_NAV_H, SCREEN_WIDTH-100, 50);
        [btn setBackgroundColor:[UIColor cyanColor]];
        [btn addTarget:self action:@selector(BtnClick:) forControlEvents:UIControlEventTouchUpInside];
        [self.view addSubview:btn];
    }
}

-(void)BtnClick:(UIButton *)btn{
    NSInteger k = btn.tag-970;
    switch (k) {
        case 1:
            [self clickLottery];//投注记录
            break;
        case 2:
            [self clickBetting];//开奖记录
            break;
        case 3:
            [self redBagBtnClick];//g  wv
            break;
        case 4:
            [self Choice_Chip];
            break;
        case 5:
            
            break;
        case 6:
            
            break;
            
        default:
            break;
    }
}
#pragma mark -投注记录
-(void)clickLottery {
//    BettingView *bettingV = [BettingView showOnView:self.view WithFrame:CGRectMake(0, _window_height/2-(_window_height/2/2)-ShowDiff, _window_width, _window_height/2+(_window_height/2/2))];
//    [self.view addSubview:bettingV];
}
#pragma mark -开奖记录
-(void)clickBetting {
    LotteryView *lotteryV = [LotteryView showOnView:self.view WithFrame:CGRectMake(0, _window_height/2-(_window_width/2/2*2)-ShowDiff, _window_width, _window_height/2+(_window_width/2/2*2))];
    [self.view addSubview:lotteryV];
}
#pragma mark -一分六合彩
- (void)redBagBtnClick{
    Liuhe_colorView *liuhe_color = [Liuhe_colorView showOnView:self.view WithFrame:CGRectMake(0, _window_height/2, _window_width, _window_height/2)];
    [liuhe_color.chip addTarget:self action:@selector(Choice_Chip:) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:liuhe_color];
}
#pragma mark -选择筹码
-(void)Choice_Chip {
    setUp_Chip *setUp = [setUp_Chip showOnView:self.view WithFrame:CGRectMake(0, _window_height/2, _window_width, _window_height/2)];
    [self.view addSubview:setUp];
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
