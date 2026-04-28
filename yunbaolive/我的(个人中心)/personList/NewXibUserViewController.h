//
//  NewXibUserViewController.h
//  yunbaolive
//
//  Created by mac on 2020/6/7.
//  Copyright © 2020 cat. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface NewXibUserViewController : UIViewController


@property (weak, nonatomic) IBOutlet UIScrollView *scrollView;
@property (weak, nonatomic) IBOutlet UIView *scrBoomView;

@property (weak, nonatomic) IBOutlet UIImageView *iconimg;
@property (weak, nonatomic) IBOutlet UIImageView *lvIMg;
@property (weak, nonatomic) IBOutlet UILabel *nameLab;
@property (weak, nonatomic) IBOutlet UILabel *uidLab;
@property (weak, nonatomic) IBOutlet UILabel *guanzhuLab;
@property (weak, nonatomic) IBOutlet UILabel *fensiLab;
@property (weak, nonatomic) IBOutlet UIView *upView;
@property (weak, nonatomic) IBOutlet UIView *bommView;

@property (weak, nonatomic) IBOutlet UIButton *mesbtn;

@property (weak, nonatomic) IBOutlet UIButton *moneybtn;
@property (weak, nonatomic) IBOutlet UIButton *mxBtn;
@property (weak, nonatomic) IBOutlet UIButton *scBtn;


@property (weak, nonatomic) IBOutlet UIButton *shopVIp;
@property (weak, nonatomic) IBOutlet UIButton *showVip;


@end

NS_ASSUME_NONNULL_END
