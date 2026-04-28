//
//  goodsShowCell.h
//  yunbaolive
//
//  Created by IOS1 on 2019/8/30.
//  Copyright © 2019 cat. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "RelationGoodsModel.h"

NS_ASSUME_NONNULL_BEGIN
@protocol goodsShowCellDelegate <NSObject>

- (void)removeThisGoods:(RelationGoodsModel *)model;

@end
@interface goodsShowCell : UITableViewCell
@property (weak, nonatomic) IBOutlet UIImageView *thumbImgV;
@property (weak, nonatomic) IBOutlet UILabel *nameL;
@property (weak, nonatomic) IBOutlet UILabel *priceL;
@property (weak, nonatomic) IBOutlet UILabel *priceOldL;
@property (weak, nonatomic) IBOutlet UIButton *setBtn;
@property (weak, nonatomic) IBOutlet UIImageView *stateImgV;
@property (nonatomic,strong) RelationGoodsModel *model;
@property (nonatomic,weak) id<goodsShowCellDelegate> delegate;

@end

NS_ASSUME_NONNULL_END
