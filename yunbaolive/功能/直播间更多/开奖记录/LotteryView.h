//
//  LotteryView.h
//  happlylive
//
//  Created by mac on 2020/3/31.
//  Copyright © 2020 cat. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "LotteryCell.h"

NS_ASSUME_NONNULL_BEGIN

@interface LotteryView : UIView<UITableViewDelegate,UITableViewDataSource,DZNEmptyDataSetSource,DZNEmptyDataSetDelegate>

///遮罩
@property (nonatomic,strong) UIView *mask;
+ (instancetype)showOnView:(UIView *)view WithFrame:(CGRect)frame;
-(void)setDJSTimeStr:(NSString *)djsStr;
-(void)setGameNo:(NSString *)gameNO;
@end

NS_ASSUME_NONNULL_END
