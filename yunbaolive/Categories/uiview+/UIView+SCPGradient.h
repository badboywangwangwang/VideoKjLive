//
//  UIView+SCPGradient.h
//  Zhiaijiayuan
//
//  Created by Ldies on 2019/11/5.
//  Copyright © 2019 AllenYang. All rights reserved.
//


#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface UIView (SCPGradient)

/// 使用前调用 layoutIfNeed
/// 设置layer渐变色 添加后切记将其他子视图 bringSubviewToFront
/// @param colors 颜色数组 cgcolor类型
/// @param type  0从上至下、1从左至右、2左上至右下、3左下至右上
-(void)hz_SetViewGradientWithColors:(NSArray<UIColor *>*)colors andType:(NSInteger)type;

/// 使用前调用 layoutIfNeed
/// 设置layer渐变色 添加后切记将其他子视图 bringSubviewToFront
/// @param colors 颜色数组 cgcolor类型
/// @param type  0从上至下、1从左至右、2左上至右下、3左下至右上
-(CAGradientLayer *)createGradientWithColors:(NSArray<UIColor *>*)colors andType:(NSInteger)type;
@end

NS_ASSUME_NONNULL_END
