//
//  DynamicDetailHeaderView.h
//  yunbaolive
//
//  Created by ybRRR on 2019/11/15.
//  Copyright © 2019 cat. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "userCenterDTCell.h"

NS_ASSUME_NONNULL_BEGIN
typedef void(^delMyselfDt)(NSString *dtId);
@protocol dtHeaderDelegate <NSObject>

-(void)dtHeaderReloadData:(BOOL)isreload;

@end
@interface DynamicDetailHeaderView : UIView<userDtDelegate>
{
    userCenterDTCell *dtcell;
}
@property(nonatomic, strong)userCenterDTModel *dtmodel;
@property(nonatomic, copy)delMyselfDt delDtEvent;
@property(nonatomic, assign)id<dtHeaderDelegate>delegate;
-(void)setModelData:(userCenterDTModel *)model;
-(void)updataComments:(NSString *)comments ;


@end

NS_ASSUME_NONNULL_END
