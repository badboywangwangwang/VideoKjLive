//
//  Liuhe_colorView.h
//  happlylive
//
//  Created by mac on 2020/3/31.
//  Copyright © 2020 cat. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN
@protocol betDelegete <NSObject>
-(void)setValue:(UIImage *)img;
@end

@protocol LiuheDalegate <NSObject>

-(void)LiuheSelect:(NSDictionary *)SelectDic;
-(void)LiuhePushRechargeAmountView;
-(void)LiuhePushGameHelp;
@optional
@end

@interface Liuhe_colorView : UIView
@property (nonatomic,weak)id<LiuheDalegate>delegate;
///遮罩
@property (nonatomic,strong) UIView *mask;
+ (instancetype)showOnView:(UIView *)view WithFrame:(CGRect)frame;

@property (nonatomic, strong) UIButton *chip;
@property (nonatomic,strong)  UIImage *selectimg;
@property (nonatomic, copy) void(^TzSelecBlock)(NSDictionary * dic);

-(void)setDjsTime:(NSString *)timestr;
-(void)setgame_no:(NSString * )game_no;
-(void)setLiveUId:(NSString *)setLiveUId;
-(void)setGameInfo:(NSDictionary * )gameinfoDic;
@end

NS_ASSUME_NONNULL_END
