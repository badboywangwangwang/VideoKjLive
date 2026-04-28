//
//  LuckAlertView.h
//  yunbaolive
//
//  Created by mac on 2020/6/8.
//  Copyright © 2020 cat. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface LuckAlertView : UIView<UITableViewDelegate,UITableViewDataSource>
@property (weak, nonatomic) IBOutlet UITableView *tabLeV;
@property (nonatomic,strong)NSMutableArray * dataSout;
@end

NS_ASSUME_NONNULL_END
