//
//  SexGirlCell.h
//  yunbaolive
//
//  Created by mac on 2020/6/17.
//  Copyright © 2020 cat. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface SexGirlCell : UITableViewCell
@property (nonatomic, strong) void ((^btnClick)());
@property (nonatomic, strong) void ((^imgClick)());
@property (nonatomic, strong) void ((^videoClick)());
@property (nonatomic, strong) void ((^iconClick)());

@property (weak, nonatomic) IBOutlet UIImageView *icon;
@property (weak, nonatomic) IBOutlet UIImageView *showLIve;
@property (weak, nonatomic) IBOutlet UILabel *nameLab;
@property (weak, nonatomic) IBOutlet UILabel *twoLab;
@property (weak, nonatomic) IBOutlet UILabel *threeLab;
@property (weak, nonatomic) IBOutlet UIImageView *bigIMg;
@property (weak, nonatomic) IBOutlet UILabel *qmlab;
//biaoqian
@property (weak, nonatomic) IBOutlet UILabel *b1;
@property (weak, nonatomic) IBOutlet UILabel *b2;
@property (weak, nonatomic) IBOutlet UILabel *b3;
@property (weak, nonatomic) IBOutlet UILabel *b4;
@property (weak, nonatomic) IBOutlet UILabel *b5;
@property (weak, nonatomic) IBOutlet UILabel *b6;

@property (weak, nonatomic) IBOutlet UIImageView *videoimg;
@property (weak, nonatomic) IBOutlet UIButton *playvideo;

@property (weak, nonatomic) IBOutlet UIImageView *playImgv;

@property (weak, nonatomic) IBOutlet UILabel *cityLab;

@property (weak, nonatomic) IBOutlet UIButton *CellBtn;
@property (nonatomic,strong)NSArray * yxArr;
-(void)setdataDic:(NSDictionary *)dic;

@end

NS_ASSUME_NONNULL_END
