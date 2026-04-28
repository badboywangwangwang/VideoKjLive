//
//  DynamicPageController.h
//  yunbaolive
//
//  Created by ybRRR on 2019/11/11.
//  Copyright © 2019 cat. All rights reserved.
//

#import "MXTabBtnPagC.h"

NS_ASSUME_NONNULL_BEGIN

@interface DynamicPageController : MXTabBtnPagC
{
      int unRead;//未读消息
      int sendMessage;
    //  EMConversation *em;//会话id;
      UILabel *label;

}
@property(nonatomic,strong)NSArray *conversations;//获取会话列表

@property (nonatomic, assign) BOOL showNavBar;

@end

NS_ASSUME_NONNULL_END
