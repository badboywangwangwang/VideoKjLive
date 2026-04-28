//
//  NewShareView.h
//  yunbaolive
//
//  Created by mac on 2020/5/30.
//  Copyright © 2020 cat. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface NewShareView : UIView
@property (weak, nonatomic) IBOutlet UIView *BView;
@property (weak, nonatomic) IBOutlet UILabel *titleLab;
@property (weak, nonatomic) IBOutlet UIImageView *iconIMg;
@property (weak, nonatomic) IBOutlet UIImageView *qrImg;
@property (weak, nonatomic) IBOutlet UILabel *yaoqingmaLab;
@property (weak, nonatomic) IBOutlet UILabel *downLabone;
@property (weak, nonatomic) IBOutlet UILabel *webLab;
@property (weak, nonatomic) IBOutlet UIButton *saveBtn;
@property (nonatomic,strong) NSDictionary * getCodeDic;
@property (nonatomic,strong) NSDictionary * getConfigDic;
@property (nonatomic,strong)NSString * qrCode;
@property (weak, nonatomic) IBOutlet UIView *otherView;

@property (weak, nonatomic) IBOutlet UIImageView *otherViewImg;

@property (weak, nonatomic) IBOutlet UILabel *otherViewLab;

@end

NS_ASSUME_NONNULL_END
