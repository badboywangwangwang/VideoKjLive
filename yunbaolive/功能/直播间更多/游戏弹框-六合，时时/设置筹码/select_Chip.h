//
//  select_Chip.h
//  happlylive
//
//  Created by mac on 2020/4/20.
//  Copyright © 2020 cat. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface select_Chip : UIView<UITableViewDataSource,UITableViewDelegate>
@property (nonatomic,strong) UIView *mask;
+ (instancetype)showOnView:(UIView *)view WithFrame:(CGRect)frame;

@property (nonatomic, strong) UIButton *querenBet;

@property (nonatomic,strong) UILabel *numBeg;


@property (nonatomic,strong) NSString *betString;
@property (nonatomic,strong) NSString *recordStr;
@property (nonatomic,strong) NSString *betpriceStr;
@property (nonatomic,strong) NSString *nameStr;
@property (nonatomic,strong) NSString *priceStr;
@property (nonatomic,assign) int _selectIndex;
@property (nonatomic,assign) int _selecindexpath;

#pragma mark ===============6-29 新增

@property (nonatomic,strong) NSMutableArray *seledArr;//投注列表
@property (nonatomic,strong) NSString * gameName;//游戏名
@property (nonatomic,strong) NSString * game_no;//游戏期号
@property (nonatomic,strong) NSString * rule_class;//游戏类别
@property (nonatomic,strong) NSString * liveUID;//主播id
@property (nonatomic,strong) NSString * priceNumb;//cell回调倍数
@property (nonatomic, copy) void(^SelectBlock)(NSDictionary * dic);


-(void)setDjsTIme:(NSString *)time;
-(void)setreloadGameNo:(NSString *)gameNo;
-(void)setCellBlockPrice:(NSString *)Price;
@end

NS_ASSUME_NONNULL_END
