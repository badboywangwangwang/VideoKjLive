//
//  LiveMoreAlert.h
//  yunbaolive
//
//  Created by mac on 2020/6/29.
//  Copyright © 2020 cat. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface LiveMoreAlert : UIView
@property (weak, nonatomic) IBOutlet UIView *backView;
@property (nonatomic, copy) void(^LishiBlock)(void);
@property (nonatomic, copy) void(^KaiJiangBlock)(void);

@end

NS_ASSUME_NONNULL_END
