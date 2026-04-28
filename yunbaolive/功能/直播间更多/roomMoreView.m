//
//  roomMoreView.m
//  happlylive
//
//  Created by mac on 2020/3/31.
//  Copyright © 2020 cat. All rights reserved.
//

#import "roomMoreView.h"

@implementation roomMoreView

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        
        self.backgroundColor = RGB_COLOR(@"#000000", 0.6);
        
        
        [self creatUI];
    }
    return self;
}
//遮罩显示菜单页面
+ (instancetype)showOnView:(UIView *)view WithFrame:(CGRect)frame {
    
    roomMoreView *VC = [[roomMoreView alloc]initWithFrame:frame];
    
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
-(void)creatUI {
 
    //添加底部按钮
    UIButton *_returnCancle = [UIButton buttonWithType:UIButtonTypeCustom];
    _returnCancle.frame = CGRectMake(_window_width - 70, 10, 70, 40);
    [_returnCancle setImage:[UIImage imageNamed:@"live_关闭"] forState:UIControlStateNormal];//直播间观众—关闭
    _returnCancle.backgroundColor = [UIColor clearColor];
    [_returnCancle addTarget:self action:@selector(removeSelfMaskView) forControlEvents:UIControlEventTouchUpInside];
    
    self.Lottery = [UIButton buttonWithType:UIButtonTypeCustom];
    self.Lottery.frame = CGRectMake(_window_width/2-(_window_width/2/2)-20, self.frame.size.height/2-20, _window_width/2/2, 40);
    [self.Lottery setTitle:@"开奖记录" forState:UIControlStateNormal];
    self.Lottery.titleLabel.font = [UIFont systemFontOfSize:15.0f];
    self.Lottery.layer.cornerRadius = 20;
    //边框宽度
    self.Lottery.layer.borderWidth = 1;
    self.Lottery.layer.borderColor = [UIColor whiteColor].CGColor;//阴影的颜色
    
    self.Betting = [UIButton buttonWithType:UIButtonTypeCustom];
    self.Betting.frame = CGRectMake(_window_width/2+20, self.Lottery.frame.origin.y, self.Lottery.frame.size.width, self.Lottery.frame.size.height);
    [self.Betting setTitle:@"投注记录" forState:UIControlStateNormal];
    self.Betting.titleLabel.font = [UIFont systemFontOfSize:15.0f];
    self.Betting.layer.cornerRadius = 20;
    //边框宽度
    self.Betting.layer.borderWidth = 1;
    self.Betting.layer.borderColor = [UIColor whiteColor].CGColor;//阴影的颜色
    
    [self addSubview:_returnCancle];
    [self addSubview:self.Lottery];
    [self addSubview:self.Betting];
}


@end
