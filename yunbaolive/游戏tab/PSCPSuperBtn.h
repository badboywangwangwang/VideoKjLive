//
//  PSCPSuperBtn.h
//  Zhiaijiayuan
//
//  Created by 张明 on 2019/10/23.
//  Copyright © 2019 AllenYang. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN
@class PSCPSuperBtn;
@protocol ScpSuperviewDelegate <NSObject>

-(void)suspensionviewClick:(PSCPSuperBtn *)suspensionView;

@end

@interface PSCPSuperBtn : UIButton

/** 代理 */
@property (nonatomic, weak) id<ScpSuperviewDelegate> delegate;

- (instancetype)initWithFrame:(CGRect)frame color:(UIColor*)color;

/**
 *  显示
 */
- (void)show;

@end

NS_ASSUME_NONNULL_END
