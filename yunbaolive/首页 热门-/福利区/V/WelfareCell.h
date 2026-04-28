//
//  WelfareCell.h
//  yunbaolive
//
//  Created by mac on 2020/8/14.
//  Copyright © 2020 cat. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface WelfareCell : UICollectionViewCell
@property (weak, nonatomic) IBOutlet UIImageView *iconImg;
@property (weak, nonatomic) IBOutlet UILabel *quanxianLab;
@property (weak, nonatomic) IBOutlet UILabel *nameLab;
@property (weak, nonatomic) IBOutlet UILabel *timeLable;
@property (weak, nonatomic) IBOutlet UIButton *isVip;


-(void)setCellModeDIc:(NSDictionary *)Modedic;
@end

NS_ASSUME_NONNULL_END
