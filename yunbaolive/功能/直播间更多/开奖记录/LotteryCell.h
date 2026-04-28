//
//  LotteryCell.h
//  happlylive
//
//  Created by mac on 2020/3/31.
//  Copyright © 2020 cat. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface LotteryCell : UITableViewCell

+(instancetype)cellWithtableView:(UITableView *)tableview addIndexPath:(NSIndexPath *)indexPath;
@property (nonatomic, copy) void(^cellStateBlock)();

///时间
@property (nonatomic, strong) UILabel *time;
///名称
@property (nonatomic, strong) UILabel *name;
///金额
@property (nonatomic, strong) UILabel *amount;
///钱
@property (nonatomic, strong) UILabel *money;
//状态
@property (nonatomic, strong) UIImageView *state;
@property (nonatomic, strong) UILabel *DjsTime;


///数据
@property (nonatomic, strong) NSDictionary *model;
///记录cell的高
@property (nonatomic,assign) CGFloat cellHeight;

@end

NS_ASSUME_NONNULL_END
