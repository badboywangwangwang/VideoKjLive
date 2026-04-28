//
//  goOtherLiveAlert.h
//  yunbaolive
//
//  Created by mac on 2020/8/8.
//  Copyright © 2020 cat. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface goOtherLiveAlert : UIView
@property (weak, nonatomic) IBOutlet UILabel *infolab;
@property (weak, nonatomic) IBOutlet UIView *bjView;
@property (weak, nonatomic) IBOutlet UIButton *gobtn;
@property (nonatomic,assign) BOOL  isChange;
@property (nonatomic, copy) void(^goOtherBlock)();

-(void)ChangeBJColor;
@end

NS_ASSUME_NONNULL_END
