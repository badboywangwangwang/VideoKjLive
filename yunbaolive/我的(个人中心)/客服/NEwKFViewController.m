//
//  NEwKFViewController.m
//  yunbaolive
//
//  Created by mac on 2020/6/10.
//  Copyright © 2020 cat. All rights reserved.
//

#import "NEwKFViewController.h"

@interface NEwKFViewController ()

@end

@implementation NEwKFViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor whiteColor];
    // Do any additional setup after loading the view. 客服二维码
     self.titleL.text = @"在线客服";
    [self createUI];
}
-(void)createUI{
    UILabel * toplab = [[UILabel alloc]init];
    CGRectMake(0, IS_IPHONE_NAV_H, Screen_width,70);
    toplab.text = @"  询前表单";
    [self.view addSubview:toplab];
}
/*
#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue idestinationViewController].
    // Pass the selected object to the new view controller.
}
*/

@end
