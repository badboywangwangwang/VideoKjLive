//
//  BettingCell.h
//  happlylive
//
//  Created by mac on 2020/3/31.
//  Copyright © 2020 cat. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface BettingCell : UITableViewCell

+(instancetype)cellWithtableView:(UITableView *)tableview addIndexPath:(NSIndexPath *)indexPath;

///名称
@property (nonatomic, strong) UILabel *name;
///时间
@property (nonatomic, strong) UILabel *number;
//内容
@property (nonatomic,strong)UIView * infoView;
///数据
@property (nonatomic, strong) NSDictionary *model;
///记录cell的高
@property (nonatomic,assign) CGFloat cellHeight;
-(void)setModel:(NSDictionary *)model andCpcode:(NSString *)cpcode ForRowAtIndexPath:(NSIndexPath *)indexPath;



@end

NS_ASSUME_NONNULL_END
