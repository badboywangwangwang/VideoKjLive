//
//  OneTimeThreedGameView.h
//  yunbaolive
//
//  Created by mac on 2020/6/29.
//  Copyright © 2020 cat. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@protocol OneTimeDalegate <NSObject>

-(void)OneTimeSelect:(NSDictionary *)SelectDic;
-(void)OneTimePushRechargeAmountView;
-(void)OneTimePushGameHelp;
@optional
@end

@interface OneTimeThreedGameView : UIView

///遮罩
@property (nonatomic,strong) UIView *mask;
+ (instancetype)showOnView:(UIView *)view WithFrame:(CGRect)frame;
@property (nonatomic,weak)id<OneTimeDalegate>delegate;
@property (nonatomic, strong) UIButton *chip;
@property (nonatomic,strong)  UIImage *selectimg;
-(void)setDjsTime:(NSString *)timestr;
-(void)setgame_no:(NSString * )game_no;
-(void)setLiveUId:(NSString *)setLiveUId;
-(void)setGameInfo:(NSDictionary *)gameinfoDic;
@end

NS_ASSUME_NONNULL_END
