//
//  YBAlertView.m
//  yunbaolive
//
//  Created by ybRRR on 2019/12/9.
//  Copyright © 2019 cat. All rights reserved.
//

#import "YBAlertView.h"


@implementation YBAlertView

-(instancetype)initWithTitle:(NSString *)title Msg:(NSString *)msg PlaceHodler:(NSString *)text Style:(YBAlertStyle)Style{
    self = [super init];
    if (self) {
        self = [[NSBundle mainBundle]loadNibNamed:@"YBAlertView" owner:self options:nil].lastObject;
        self.frame = CGRectMake(0, 0, _window_width, _window_height);

        if (Style == YBAlertPassWord) {
            self.titleLb.text = title;
            self.passwordFeild.hidden = NO;
            self.contentLb.hidden = YES;
            self.passwordFeild.placeholder =text;
        }else{
            self.titleLb.text = title;
            self.passwordFeild.hidden = YES;
            self.contentLb.hidden = NO;
            self.contentLb.text = msg;
        }
    }
    return self;
}
- (IBAction)nextBtnClick:(UIButton *)sender {
    if (self.actionEvent) {
        self.actionEvent(@"0",@"0");
    }
}
- (IBAction)sureBtnClick:(id)sender {
    if (!self.passwordFeild.hidden) {
        if (self.actionEvent) {
            self.actionEvent(@"3",self.passwordFeild.text);
        }
    }else{
        if (self.actionEvent) {
            self.actionEvent(@"1",@"0");
        }

    }
}
- (IBAction)closeBtnClick:(UIButton *)sender {
    if (self.actionEvent) {
        self.actionEvent(@"2",@"");
    }
}
@end
