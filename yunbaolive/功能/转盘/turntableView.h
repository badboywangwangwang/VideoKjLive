//
//  turntableView.h
//  yunbaolive
//
//  Created by IOS1 on 2019/6/5.
//  Copyright © 2019 cat. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN
@interface turntableView : UIView<CAAnimationDelegate>
- (void)show;
@property (nonatomic,strong) NSDictionary *zhuboMsg;

@end

NS_ASSUME_NONNULL_END
