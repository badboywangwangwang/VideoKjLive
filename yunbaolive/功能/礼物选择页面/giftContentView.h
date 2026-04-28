//
//  giftContentView.h
//  yunbaolive
//
//  Created by IOS1 on 2019/8/27.
//  Copyright © 2019 cat. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN
@protocol giftContentViewDelegate <NSObject>
-(void)sendGift:(NSMutableArray *)myDic andPlayDic:(NSDictionary *)playDic andData:(NSArray *)datas andLianFa:(NSString *)lianfa andName:(NSString *)name;
-(void)pushCoinV;
-(void)zhezhaoBTNdelegate;
@end

@interface giftContentView : UIView
@property (nonatomic,weak) id<giftContentViewDelegate> delegate;
- (instancetype)initWithFrame:(CGRect)frame andZhuboMsg:(NSDictionary *)dic andIsbag:(BOOL)bag andTag:(NSString *)classtr;
//重置礼物列表下方的机票数量
-(void)chongzhiV:(NSString *)coins;
@property (nonatomic,strong)NSString *guradType;

@end

NS_ASSUME_NONNULL_END
