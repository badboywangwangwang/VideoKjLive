//
//  LuckAlertCell.h
//  yunbaolive
//
//  Created by mac on 2020/6/8.
//  Copyright © 2020 cat. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface LuckAlertCell : UITableViewCell

@property (weak, nonatomic) IBOutlet UILabel *qihaolab;

@property (weak, nonatomic) IBOutlet UILabel *mynumbLab;
@property (weak, nonatomic) IBOutlet UILabel *lucknumbLab;
@property (weak, nonatomic) IBOutlet UILabel *moneyLab;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *luckImg;
@property (weak, nonatomic) IBOutlet UIImageView *lcIMg;

@property (weak, nonatomic) IBOutlet UILabel *islucklab;

@end

NS_ASSUME_NONNULL_END
