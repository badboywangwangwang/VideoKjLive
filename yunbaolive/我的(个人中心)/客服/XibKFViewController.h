//
//  XibKFViewController.h
//  yunbaolive
//
//  Created by mac on 2020/6/10.
//  Copyright © 2020 cat. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface XibKFViewController : UIViewController
@property (weak, nonatomic) IBOutlet UIImageView *qrImg;
@property (weak, nonatomic) IBOutlet UILabel *lab;
@property (weak, nonatomic) IBOutlet UIView *bjView;
@property (nonatomic,strong)NSString * hrefUrl;

@end

NS_ASSUME_NONNULL_END
