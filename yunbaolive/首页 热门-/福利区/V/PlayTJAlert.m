//
//  PlayTJAlert.m
//  yunbaolive
//
//  Created by mac on 2020/8/16.
//  Copyright © 2020 cat. All rights reserved.
//

#import "PlayTJAlert.h"

@implementation PlayTJAlert

/*
// Only override drawRect: if you perform custom drawing.
// An empty implementation adversely affects performance during animation.
- (void)drawRect:(CGRect)rect {
    // Drawing code
}
*/
- (void)awakeFromNib {
    [super awakeFromNib];
    self.backgroundColor = [[UIColor blackColor]colorWithAlphaComponent:0.25];
//    self.userInteractionEnabled = NO;
    self.upView.layer.masksToBounds = YES;
    self.upView.layer.cornerRadius = 5;
    self.upView.layer.masksToBounds = NO;
    // 阴影颜色
    self.upView.layer.shadowColor = UIColor.grayColor.CGColor;
    // 阴影偏移，默认(0, -3)
    self.upView.layer.shadowOffset = CGSizeMake(0,0);
    // 阴影透明度，默认0
    self.upView.layer.shadowOpacity = 0.5;
    // 阴影半径，默认3
    self.upView.layer.shadowRadius = 5;
}

- (IBAction)shareBtn:(id)sender {
    //分享btn
    if (self.ShareBlock) {
        self.ShareBlock();
    }
    [self remoView];
}
- (IBAction)closeBtn:(id)sender {
    if (self.closeBlock) {
        self.closeBlock();
    }
}

- (IBAction)vipBtn:(id)sender {
    //vipbtn
    if (self.vipBlock) {
        self.vipBlock();
    }
    [self remoView];
}
-(void)remoView{
    [self removeFromSuperview];
}

@end
