//
//  VideoClassVC.h
//  yunbaolive
//
//  Created by ybRRR on 2019/11/9.
//  Copyright © 2019 cat. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN
typedef void (^videoClassClick)(NSDictionary *dic);

@interface VideoClassVC : YBBaseViewController

@property (nonatomic,strong)NSString *classID;

@property (nonatomic,copy) videoClassClick block;

@end

NS_ASSUME_NONNULL_END
