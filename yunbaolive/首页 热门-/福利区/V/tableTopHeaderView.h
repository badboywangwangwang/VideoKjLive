//
//  tableTopHeaderView.h
//  yunbaolive
//
//  Created by mac on 2020/8/14.
//  Copyright © 2020 cat. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface tableTopHeaderView : UIView

@property (weak, nonatomic) IBOutlet UILabel *title;
@property (weak, nonatomic) IBOutlet UILabel *info;
@property (weak, nonatomic) IBOutlet UIButton *likebtn;
@property (weak, nonatomic) IBOutlet UIButton *sharebtn;
@property (weak, nonatomic) IBOutlet UILabel *shengyulab;
@property (weak, nonatomic) IBOutlet UIButton *tuiguangbtn;
@property (weak, nonatomic) IBOutlet UIView *tuiguangView;
@property (nonatomic, copy) void(^headTopBlock)();
@property (nonatomic, copy) void(^shareBlock)();

@end

NS_ASSUME_NONNULL_END
