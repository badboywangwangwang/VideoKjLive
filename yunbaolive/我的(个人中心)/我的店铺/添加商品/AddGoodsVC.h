//
//  videoAddGoodsVC.h
//  iphoneLive
//
//  Created by IOS1 on 2019/7/3.
//  Copyright © 2019 cat. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN
typedef void(^goodsBlock)(NSDictionary *dic);
@interface AddGoodsVC : YBBaseViewController
@property (nonatomic,copy) goodsBlock block;
@property (nonatomic,strong) NSDictionary *goodsInfo;

@end

NS_ASSUME_NONNULL_END
