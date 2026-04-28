//
//  LiveMoreAlert.m
//  yunbaolive
//
//  Created by mac on 2020/6/29.
//  Copyright © 2020 cat. All rights reserved.
//

#import "LiveMoreAlert.h"

@implementation LiveMoreAlert

/*
// Only override drawRect: if you perform custom drawing.
// An empty implementation adversely affects performance during animation.
- (void)drawRect:(CGRect)rect {
    // Drawing code
}
*/
- (void)awakeFromNib {
    [super awakeFromNib];
    self.backgroundColor = [[UIColor lightGrayColor]colorWithAlphaComponent:0.1];
    //    self.userInteractionEnabled = NO;
    UIToolbar *toolbar = [[UIToolbar alloc] initWithFrame: self.backView.frame];
    toolbar.barStyle = UIBarStyleBlackTranslucent;
    [self.backView addSubview:toolbar];
    UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(handletapPressInAlertViewGesture:)];
    [self addGestureRecognizer:tapGesture];
}

#pragma mark -开奖记录
- (IBAction)kjjlBtn:(id)sender {
    if (self.KaiJiangBlock) {
        self.KaiJiangBlock();
    }
    [self removeFromSuperview];
}
#pragma mark -投注记录
- (IBAction)tzjlBtn:(id)sender {
    if (self.LishiBlock) {
        self.LishiBlock();
    }
    [self removeFromSuperview];
}
#pragma mark - 关闭
- (IBAction)closeBtn:(id)sender {
     [self removeFromSuperview];
}
- (void)handletapPressInAlertViewGesture:(UITapGestureRecognizer *)sender
{
    if (sender.state == UIGestureRecognizerStateEnded){
        CGPoint location = [sender locationInView:nil];
        if (![self.backView pointInside:[self.backView convertPoint:location fromView:self.backView.window] withEvent:nil]){
            [self.backView.window removeGestureRecognizer:sender];
            [self removeFromSuperview];
        }
    }
}

@end
