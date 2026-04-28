//
//  YBAlertView.h
//  yunbaolive
//
//  Created by ybRRR on 2019/12/9.
//  Copyright © 2019 cat. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN
typedef enum _YBAlertStyle{
    
    YBAlertNormal= 0,
    YBAlertPassWord
    
} YBAlertStyle;

typedef void(^YBAlertEvent)(NSString *type,NSString* tipstr);
@interface YBAlertView : UIView{
    
}
@property (weak, nonatomic) IBOutlet UILabel *contentLb;
@property (weak, nonatomic) IBOutlet UILabel *titleLb;
@property (weak, nonatomic) IBOutlet UIButton *sureBtn;
@property (weak, nonatomic) IBOutlet UIButton *cancleBtn;
@property (weak, nonatomic) IBOutlet UIButton *closeBtn;
@property (weak, nonatomic) IBOutlet UITextField *passwordFeild;

@property (nonatomic, copy)YBAlertEvent actionEvent;
-(instancetype)initWithTitle:(NSString *)title Msg:(NSString *)msg PlaceHodler:(NSString *)text Style:(YBAlertStyle)Style;
@end

NS_ASSUME_NONNULL_END
