//
//  PicDynamicDeatileViewController.h
//  YBPlaying
//
//  Created by IOS1 on 2019/11/1.
//  Copyright © 2019 IOS1. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "userCenterDTModel.h"

NS_ASSUME_NONNULL_BEGIN
typedef void(^detaileBlock)(BOOL isdel);
@interface PicDynamicDeatileViewController : UIViewController
@property (nonatomic,strong) userCenterDTModel *model;
@property (nonatomic,copy) detaileBlock block;

@end

NS_ASSUME_NONNULL_END
