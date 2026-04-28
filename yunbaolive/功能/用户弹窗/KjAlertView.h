//
//  KjAlertView.h
//  yunbaolive
//
//  Created by mac on 2020/6/8.
//  Copyright © 2020 cat. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "SPDateTimePickerView.h"
NS_ASSUME_NONNULL_BEGIN

@interface KjAlertView : UIView<UIGestureRecognizerDelegate,SPDateTimePickerViewDelegate>

@property (nonatomic,strong)NSString * LIveUId;

@property (weak, nonatomic) IBOutlet UILabel *NowTimeLab;

@property (weak, nonatomic) IBOutlet UILabel *MoneyLab;

@property (weak, nonatomic) IBOutlet UILabel *shiLab;

@property (weak, nonatomic) IBOutlet UILabel *fenLab;
@property (weak, nonatomic) IBOutlet UILabel *miaoLab;

@property (weak, nonatomic) IBOutlet UIButton *zhuliBtn;

@property (weak, nonatomic) IBOutlet UILabel *infoLab;
@property (weak, nonatomic) IBOutlet UIButton *xiangqingBtn;
@property (weak, nonatomic) IBOutlet UIImageView *bjimg;
@property (nonatomic,strong)NSString * nowTimestr;
@property (nonatomic,strong)NSTimer *timer;
@property (nonatomic,strong)NSString *SeletimerStr;
@property (nonatomic,strong)NSString *playuid;
@end

NS_ASSUME_NONNULL_END
