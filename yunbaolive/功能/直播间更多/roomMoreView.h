//
//  roomMoreView.h
//  happlylive
//
//  Created by mac on 2020/3/31.
//  Copyright © 2020 cat. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface roomMoreView : UIView

///遮罩
@property (nonatomic,strong) UIView *mask;
+ (instancetype)showOnView:(UIView *)view WithFrame:(CGRect)frame;

@property (nonatomic, strong) UIButton *Lottery;
@property (nonatomic, strong) UIButton *Betting;
@end

NS_ASSUME_NONNULL_END
