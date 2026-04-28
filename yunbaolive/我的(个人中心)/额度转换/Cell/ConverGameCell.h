//
//  ConverGameCell.h
//  yunbaolive
//
//  Created by mac on 2020/7/29.
//  Copyright © 2020 cat. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface ConverGameCell : UITableViewCell

@property (weak, nonatomic) IBOutlet UIImageView *bjImg;
@property (weak, nonatomic) IBOutlet UIImageView *icon;
@property (weak, nonatomic) IBOutlet UILabel *Name;
@property (weak, nonatomic) IBOutlet UIButton *moneyBtn;
@property (weak, nonatomic) IBOutlet UIButton *zhunchu;
@property (weak, nonatomic) IBOutlet UIButton *zhunru;
@property (nonatomic,strong)NSDictionary * modelDic;
@property (nonatomic,strong)UITextField * textfield;
@property (nonatomic,strong)NSString * usermoney;
@property (nonatomic, copy) void(^zhuanrubtn)(NSDictionary *dic,NSString * money);
@property (nonatomic, copy) void(^zhuanchubtn)(NSDictionary *dic,NSString * money);
@property (nonatomic, copy) void(^reloadModebtn)(NSDictionary *dic);

-(void)setCellModel:(NSDictionary *)Model WithIndexPath:(NSIndexPath *)indexPath WithUserbalance:(NSString *)userbalance andBool:(BOOL)ison;

@end

NS_ASSUME_NONNULL_END
