//
//  DynamicDetailVC.h
//  yunbaolive
//
//  Created by ybRRR on 2019/11/15.
//  Copyright © 2019 cat. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "userCenterDTCell.h"
NS_ASSUME_NONNULL_BEGIN

typedef void(^reloadDataEvent)(BOOL isdel);
@interface DynamicDetailVC : YBBaseViewController
@property(nonatomic, strong)userCenterDTModel *dtmodel;
@property(nonatomic,copy)reloadDataEvent reloadEvent;
@end

NS_ASSUME_NONNULL_END
