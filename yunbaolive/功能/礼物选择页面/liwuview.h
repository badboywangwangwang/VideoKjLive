//
//  liwuview.h
//  yunbaolive
//
//  Created by 王敏欣 on 2016/11/4.
//  Copyright © 2016年 cat. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "liwuModel.h"
@protocol sendGiftDelegate <NSObject>
-(void)sendGift:(NSMutableArray *)myDic andPlayDic:(NSDictionary *)playDic andData:(NSArray *)datas andLianFa:(NSString *)lianfa andName:(NSString *)gifname;
-(void)pushCoinV;
-(void)zhezhaoBTNdelegate;
-(void)luckyBtnClickdelegate:(BOOL)isLuckGift;
@end


@interface liwuview : UIView

@property(nonatomic,weak)id<sendGiftDelegate>giftDelegate;
@property (nonatomic,strong) NSString *guradType;

//重置礼物列表下方的机票数量
-(void)chongzhiV:(NSString *)coins;
-(instancetype)initWithDic:(NSDictionary *)playdic andMyDic:(NSMutableArray *)myDic;
-(void)reloadPushState;
-(void)setBottomAdd;//如果是iohoneX底部空白补全
- (void)hideGiftCountView;
@end
