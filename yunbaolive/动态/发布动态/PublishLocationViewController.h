//
//  PublishLocationViewController.h
//  YBPlaying
//
//  Created by IOS1 on 2019/10/30.
//  Copyright © 2019 IOS1. All rights reserved.
//

#import "YBBaseViewController.h"

NS_ASSUME_NONNULL_BEGIN
typedef void(^loactionSelectBlock)(NSDictionary *dic);
@interface PublishLocationViewController : YBBaseViewController
@property (nonatomic,copy) loactionSelectBlock block;

@end

NS_ASSUME_NONNULL_END
