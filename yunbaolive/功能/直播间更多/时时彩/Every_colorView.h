//
//  Every_colorView.h
//  happlylive
//
//  Created by mac on 2020/5/6.
//  Copyright © 2020 cat. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface Every_colorView : UIView
///遮罩
@property (nonatomic,strong) UIView *mask;
+ (instancetype)showOnView:(UIView *)view WithFrame:(CGRect)frame;
@property (nonatomic, strong) UIButton *chip;
@property (nonatomic,strong)  UIImage *selectimg;

@end

NS_ASSUME_NONNULL_END
