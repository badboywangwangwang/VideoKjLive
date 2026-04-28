//
//  UIView+SCPGradient.m
//  Zhiaijiayuan
//
//  Created by Ldies on 2019/11/5.
//  Copyright © 2019 AllenYang. All rights reserved.
//

#import "UIView+SCPGradient.h"


@implementation UIView (SCPGradient)


/// 设置layer渐变色
/// @param colors 颜色数组 cgcolor类型
/// @param type  0从上至下、1从左至右、2左上至右下、3左下至右上
-(void)hz_SetViewGradientWithColors:(NSArray<UIColor *>*)colors andType:(NSInteger)type{
    
    CAGradientLayer *gradientLayer = [[CAGradientLayer alloc] init];
    gradientLayer.cornerRadius = self.layer.cornerRadius;
    gradientLayer.frame = self.layer.bounds;
    
    NSMutableArray *colorArray = [NSMutableArray array];
    NSMutableArray *locationArray = [NSMutableArray array];
    for (int i = 0; i < colors.count; i++) {
        UIColor *color = colors[i];
        [colorArray addObject:(id)color.CGColor];
        [locationArray addObject:[NSNumber numberWithInt:i]];
    }
    if(type == 0){
        [gradientLayer setStartPoint:CGPointMake(1, 0)];
        [gradientLayer setEndPoint:CGPointMake(1, 1)];
    }else if(type == 1){
        [gradientLayer setStartPoint:CGPointMake(0, 1)];
        [gradientLayer setEndPoint:CGPointMake(1, 1)];
    }else if(type == 2){
        [gradientLayer setStartPoint:CGPointMake(0, 0)];
        [gradientLayer setEndPoint:CGPointMake(1, 1)];
    }else{
        [gradientLayer setStartPoint:CGPointMake(0, 1)];
        [gradientLayer setEndPoint:CGPointMake(1, 0)];
    }
    gradientLayer.colors = colorArray;
    gradientLayer.locations = locationArray;
    
    [self.layer addSublayer:gradientLayer];

   
}

/// 设置layer渐变色
/// @param colors 颜色数组 cgcolor类型
/// @param type  0从上至下、1从左至右、2左上至右下、3左下至右上
-(CAGradientLayer *)createGradientWithColors:(NSArray<UIColor *>*)colors andType:(NSInteger)type{
    CAGradientLayer *gradientLayer = [[CAGradientLayer alloc] init];
    gradientLayer.cornerRadius = self.layer.cornerRadius;
    gradientLayer.frame = self.layer.bounds;
    NSMutableArray *colorArray = [NSMutableArray array];
    NSMutableArray *locationArray = [NSMutableArray array];
    for (int i = 0; i < colors.count; i++) {
        UIColor *color = colors[i];
        [colorArray addObject:(id)color.CGColor];
        [locationArray addObject:[NSNumber numberWithInt:i]];
    }
    if(type == 0){
        [gradientLayer setStartPoint:CGPointMake(1, 0)];
        [gradientLayer setEndPoint:CGPointMake(1, 1)];
    }else if(type == 1){
        [gradientLayer setStartPoint:CGPointMake(0, 1)];
        [gradientLayer setEndPoint:CGPointMake(1, 1)];
    }else if(type == 2){
        [gradientLayer setStartPoint:CGPointMake(0, 0)];
        [gradientLayer setEndPoint:CGPointMake(1, 1)];
    }else{
        [gradientLayer setStartPoint:CGPointMake(0, 1)];
        [gradientLayer setEndPoint:CGPointMake(1, 0)];
    }
    gradientLayer.colors = colorArray;
    gradientLayer.locations = locationArray;
    
    return gradientLayer;
}

@end
