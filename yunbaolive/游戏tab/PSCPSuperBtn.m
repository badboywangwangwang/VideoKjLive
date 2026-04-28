//
//  PSCPSuperBtn.m
//  Zhiaijiayuan
//
//  Created by 张明 on 2019/10/23.
//  Copyright © 2019 AllenYang. All rights reserved.
//

#import "PSCPSuperBtn.h"
#define kTouchWidth self.frame.size.width
#define kTouchHeight self.frame.size.height
@implementation PSCPSuperBtn

- (instancetype)initWithFrame:(CGRect)frame color:(UIColor *)color
{
    if(self = [super initWithFrame:frame])
    {
        self.userInteractionEnabled = YES;
        self.backgroundColor = color;
        [self setBackgroundImage:[UIImage imageNamed:@"appIcons"] forState:UIControlStateNormal];
        self.alpha = 1.0;
        self.titleLabel.font = [UIFont systemFontOfSize:14];
        self.layer.masksToBounds = YES;
        self.layer.cornerRadius =frame.size.height/2;
        //拖动
        UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc]initWithTarget:self action:@selector(changeLocation:)];
        pan.delaysTouchesBegan = YES;
        [self addGestureRecognizer:pan];
        //点击
        [self addTarget:self action:@selector(click) forControlEvents:UIControlEventTouchUpInside];
    }
    return self;
}

#pragma mark - event response
- (void)changeLocation:(UIPanGestureRecognizer*)p
{
    UIWindow *appWindow = [UIApplication sharedApplication].delegate.window;
    CGPoint panPoint = [p locationInView:appWindow];
    
    //透明度
    if(p.state == UIGestureRecognizerStateBegan)
    {
        self.alpha = 0.5;
    }
    else if (p.state == UIGestureRecognizerStateEnded)
    {
        self.alpha = 1;
    }
    
    //位置
    if(p.state == UIGestureRecognizerStateChanged)
    {
        self.center = CGPointMake(panPoint.x, panPoint.y);
    }else if(p.state == UIGestureRecognizerStateEnded)
    {
        CGFloat left = fabs(panPoint.x);
        CGFloat right = fabs(Screen_width - left);
        //ripper:只停留在左右，需要在上下，将注释打开
        //        CGFloat top = fabs(panPoint.y);
        //        CGFloat bottom = fabs(kScreenHeight - top);
        
        CGFloat minSpace = MIN(left, right);
        //        CGFloat minSpace = MIN(MIN(MIN(top, left), bottom), right);
        CGPoint newCenter;
        CGFloat targetY = 0;
        
        //校正Y
        if (panPoint.y < 15 + kTouchHeight/2.0) {
            targetY = 15 + kTouchHeight/2.0;
        }else if (panPoint.y > (Screen_height - kTouchHeight/2.0 - 15)) {
            targetY = Screen_height - kTouchHeight/2.0 - 15;
        }else{
            targetY = panPoint.y;
        }
        
        if (minSpace == left) {
            newCenter = CGPointMake(kTouchHeight/3 , targetY);
        }else {
            newCenter = CGPointMake(Screen_width-kTouchHeight/3, targetY);
        }
        
        [UIView animateWithDuration:.25 animations:^{
            self.center = newCenter;
        }];
    }
}

- (void)click
{
    if([self.delegate respondsToSelector:@selector(suspensionviewClick:)])
    {
        [self.delegate suspensionviewClick:self];
    }
}
- (void)show
{
    [[UIApplication sharedApplication].keyWindow addSubview:self];

}
@end
