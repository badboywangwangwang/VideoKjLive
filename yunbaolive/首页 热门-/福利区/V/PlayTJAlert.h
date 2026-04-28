//
//  PlayTJAlert.h
//  yunbaolive
//
//  Created by mac on 2020/8/16.
//  Copyright © 2020 cat. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface PlayTJAlert : UIView
@property (weak, nonatomic) IBOutlet UIView *upView;

@property (weak, nonatomic) IBOutlet UILabel *infolab;
@property (weak, nonatomic) IBOutlet UIImageView *shareimg;
@property (weak, nonatomic) IBOutlet UILabel *sharetoplab;
@property (weak, nonatomic) IBOutlet UILabel *shareBomlab;
@property (weak, nonatomic) IBOutlet UIButton *shareBtn;

// type ==1 分享改为取消
@property (nonatomic,assign)NSInteger type;


@property (weak, nonatomic) IBOutlet UILabel *cishulab;
@property (nonatomic, copy) void(^ShareBlock)();
@property (nonatomic, copy) void(^vipBlock)();
@property (nonatomic, copy) void(^closeBlock)();


@end

NS_ASSUME_NONNULL_END
