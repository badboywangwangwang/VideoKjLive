//
//  RankingView.h
//  happlylive
//
//  Created by mac on 2020/3/30.
//  Copyright © 2020 cat. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface RankingView : UIView<UIScrollViewDelegate>

///遮罩
@property (nonatomic,strong) UIView *mask;
+ (instancetype)showOnView:(UIView *)view WithFrame:(CGRect)frame;

@end

NS_ASSUME_NONNULL_END
