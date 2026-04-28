//
//  YBWebViewController.h
//  live1v1
//
//  Created by IOS1 on 2019/3/30.
//  Copyright © 2019 IOS1. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "YBBaseViewController.h"

NS_ASSUME_NONNULL_BEGIN

@interface YBWebViewController : YBBaseViewController
@property (nonatomic,strong) NSString *urls;
@property (nonatomic,assign) BOOL isGuide;
@property(nonatomic,strong)NSString *titles;
@property (nonatomic,strong) NSString *itemID;
@property (nonatomic,strong) NSString * isvip;
@property (nonatomic, copy) void(^wkwebBlock)();

/**
 要注入的js方法
 */
@property (nonatomic,copy) NSString *jsString;

/**
 进度条颜色
 */
@property (nonatomic,strong) UIColor *loadingProgressColor;

/**
 是否下拉重新加载
 */
@property (nonatomic, assign) BOOL canDownRefresh;

@end

NS_ASSUME_NONNULL_END
