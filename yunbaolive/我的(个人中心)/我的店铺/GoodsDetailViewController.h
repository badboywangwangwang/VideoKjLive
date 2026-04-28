//
//  GoodsDetailViewController.h
//  yunbaolive
//
//  Created by IOS1 on 2019/8/28.
//  Copyright © 2019 cat. All rights reserved.
//

#import "YBBaseViewController.h"

NS_ASSUME_NONNULL_BEGIN
typedef void(^detailDelateGoodsBlock)();
@interface GoodsDetailViewController : YBBaseViewController
@property (nonatomic,strong) NSDictionary *goosDic;
@property (nonatomic,strong) NSDictionary *shopDic;
@property (nonatomic,strong) NSString *goodsNums;
@property (nonatomic,copy) detailDelateGoodsBlock block;
@property (nonatomic,assign) BOOL isFromGoods;

@end

NS_ASSUME_NONNULL_END
