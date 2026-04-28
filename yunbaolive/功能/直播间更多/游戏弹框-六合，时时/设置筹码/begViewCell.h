//
//  begViewCell.h
//  happlylive
//
//  Created by mac on 2020/4/28.
//  Copyright © 2020 cat. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface begViewCell : UITableViewCell
//@property (weak, nonatomic) IBOutlet UILabel *begLb;
//@property (weak, nonatomic) IBOutlet UIImageView *deletimg;
//@property (weak, nonatomic) IBOutlet UILabel *begmoneyLb;
//@property (weak, nonatomic) IBOutlet UILabel *numBeg;
//@property (weak, nonatomic) IBOutlet UILabel *typeBeg;
@property (nonatomic,strong) UILabel *cellLb;
@property (nonatomic,strong) UILabel *begLb;
@property (nonatomic,strong) UILabel *numBeg;
@property (nonatomic,strong) UILabel *begmoneyLb;
@property (nonatomic,strong) UIButton *deletimg;
@property (nonatomic,strong) UILabel *typeBeg;
@property (nonatomic, strong) NSDictionary *model;


@end

NS_ASSUME_NONNULL_END
