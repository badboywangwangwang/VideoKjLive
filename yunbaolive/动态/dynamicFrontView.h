//
//  dynamicFrontView.h
//  YBPlaying
//
//  Created by IOS1 on 2019/11/2.
//  Copyright © 2019 IOS1. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "userCenterDTModel.h"

NS_ASSUME_NONNULL_BEGIN
@interface dynamicFrontView : UIView
-(instancetype)initWithFrame:(CGRect)frame andDynamicModel:(userCenterDTModel *)model;

@end

NS_ASSUME_NONNULL_END
