//
//  setUp_Chip.h
//  happlylive
//
//  Created by mac on 2020/3/31.
//  Copyright © 2020 cat. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "Every_colorView.h"

NS_ASSUME_NONNULL_BEGIN
//typedef void(^BlockValue)(NSDictionary * dic);
@interface setUp_Chip : UIView

///遮罩
@property (nonatomic,strong) UIView *mask;
@property (nonatomic,strong) UIButton *selectChip;
@property (nonatomic,strong) UIButton *chip;
@property (nonatomic, strong) UILabel *chipLb;
@property (nonatomic, strong) UILabel *current;
@property (nonatomic, retain) UIImage *betimg;
//@property (nonatomic, copy) BlockValue blockValue;
@property (nonatomic, copy) void(^selecBlock)(NSDictionary * dic);
@property (nonatomic, strong)NSArray * ValueArr;

//@property (nonatomic ,copy) void (^BlockVlaueCallBack) (NSString *imagetag, NSString *title);

+ (instancetype)showOnView:(UIView *)view WithFrame:(CGRect)frame;
//- (void)getValue:(BlockValue)aBlock;

@end

NS_ASSUME_NONNULL_END
