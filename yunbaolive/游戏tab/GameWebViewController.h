//
//  GameWebViewController.h
//  yunbaolive
//
//  Created by mac on 2020/7/24.
//  Copyright © 2020 cat. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface GameWebViewController : UIViewController
@property (nonatomic,strong)NSString * gameUr;//地址
@property (nonatomic,strong)NSString * balance;//余额
@property (nonatomic,strong)GBPopMenuButtonView * upBtn;
@property (nonatomic,strong)NSString * andauto_trans;//是否开启一建转换
@property (nonatomic,strong)NSString * playtype;//平台
@end

NS_ASSUME_NONNULL_END
