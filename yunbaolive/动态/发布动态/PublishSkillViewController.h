//
//  PublishSkillViewController.h
//  YBPlaying
//
//  Created by IOS1 on 2019/10/30.
//  Copyright © 2019 IOS1. All rights reserved.
//

#import "YBBaseViewController.h"

NS_ASSUME_NONNULL_BEGIN
typedef void(^skillSelectBlock)(NSDictionary *dic);

@interface PublishSkillViewController : YBBaseViewController
@property (nonatomic,copy) skillSelectBlock block;

@end

NS_ASSUME_NONNULL_END
