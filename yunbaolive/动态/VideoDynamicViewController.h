//
//  VideoDynamicViewController.h
//  YBPlaying
//
//  Created by IOS1 on 2019/11/2.
//  Copyright © 2019 IOS1. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "userCenterDTModel.h"

NS_ASSUME_NONNULL_BEGIN
typedef void(^videodetaileBlock)(BOOL isdel);

@interface VideoDynamicViewController : UIViewController
@property (nonatomic,strong) userCenterDTModel *model;
@property (nonatomic,strong) UIImage *thumbImage;
@property (nonatomic,copy) videodetaileBlock block;

@end

NS_ASSUME_NONNULL_END
