//
//  reportView.h
//  happlylive
//
//  Created by mac on 2020/4/23.
//  Copyright © 2020 cat. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface reportView : UIView<UIScrollViewDelegate>
@property (nonatomic,strong) UIView *mask;
+ (instancetype)showOnView:(UIView *)view WithFrame:(CGRect)frame andUrl:(NSString *)url;
@end

NS_ASSUME_NONNULL_END
