//
//  VideoBigViewController.h
//  YBPlaying
//
//  Created by IOS1 on 2019/10/30.
//  Copyright © 2019 IOS1. All rights reserved.
//

#import "YBBaseViewController.h"

NS_ASSUME_NONNULL_BEGIN
typedef void(^videoDeleteBlock)();
@interface VideoBigViewController : UIViewController
@property (nonatomic,strong) NSString *videoPath;
@property (nonatomic,copy) videoDeleteBlock block;
@property (nonatomic,strong) UIImage *coverImage;

@end

NS_ASSUME_NONNULL_END
