//
//  XibKFViewController.m
//  yunbaolive
//
//  Created by mac on 2020/6/10.
//  Copyright © 2020 cat. All rights reserved.
//

#import "XibKFViewController.h"

@interface XibKFViewController ()

@end

@implementation XibKFViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
//    self.titleL.text = @"在线客服";
//    self.lab.layer.masksToBounds= YES;
//    self.lab.layer.cornerRadius =  self.lab.height/2;
//    self.bjView.layer.cornerRadius = 8;
//    self.bjView.layer.masksToBounds = YES;
}
- (IBAction)navbackbtn:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}

//充值提现
- (IBAction)tztx:(id)sender {
    NSString *NewWburl = [NSString stringWithFormat:@"%@?visiter_id=%@&visiter_name=%@&avatar=%@&business_id=1&groupid=0&special=1",self.hrefUrl,[Config getOwnID],[Config getOwnNicename],[Config getavatar]];
           YBWebViewController *VC = [[YBWebViewController alloc]init];
           VC.titles = @"在线客服";
           VC.urls =NewWburl;
            VC.itemID = @"1000";
           [[MXBADelegate sharedAppDelegate] pushViewController:VC animated:YES];
}
//平台业务
- (IBAction)ptyw:(id)sender {
     NSString *NewWburl = [NSString stringWithFormat:@"%@?visiter_id=%@&visiter_name=%@&avatar=%@&business_id=1&groupid=0&special=2",self.hrefUrl,[Config getOwnID],[Config getOwnNicename],[Config getavatar]];
           YBWebViewController *VC = [[YBWebViewController alloc]init];
           VC.titles =  @"在线客服";
           VC.urls =NewWburl;
            VC.itemID = @"1000";
           [[MXBADelegate sharedAppDelegate] pushViewController:VC animated:YES];
}
//空降业务
- (IBAction)kjyw:(id)sender {
    NSString *NewWburl = [NSString stringWithFormat:@"%@?visiter_id=%@&visiter_name=%@&avatar=%@&business_id=1&groupid=0&special=3",self.hrefUrl,[Config getOwnID],[Config getOwnNicename],[Config getavatar]];
//                        LiveUser *userInfo = [Config myProfile];
       YBWebViewController *VC = [[YBWebViewController alloc]init];
       VC.titles =  @"在线客服";
       VC.urls =NewWburl;
        VC.itemID = @"1000";
       [[MXBADelegate sharedAppDelegate] pushViewController:VC animated:YES];
}
//平台合作
- (IBAction)pthz:(id)sender {
     NSString *NewWburl = [NSString stringWithFormat:@"%@?visiter_id=%@&visiter_name=%@&avatar=%@&business_id=1&groupid=0&special=4",self.hrefUrl,[Config getOwnID],[Config getOwnNicename],[Config getavatar]];
    //                        LiveUser *userInfo = [Config myProfile];
           YBWebViewController *VC = [[YBWebViewController alloc]init];
           VC.titles =  @"在线客服";
           VC.urls =NewWburl;
            VC.itemID = @"1000";
           [[MXBADelegate sharedAppDelegate] pushViewController:VC animated:YES];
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
