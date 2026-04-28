//
//  UserBulletWindow.h
//  yunbaolive
//
//  Created by IOS1 on 2019/6/20.
//  Copyright © 2019 cat. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN
@protocol UserBulletWindowDelegate <NSObject>

- (void)removeButtleView;
-(void)socketShutUp:(NSString *)name andID:(NSString *)ID andType:(NSString *)type;
-(void)socketkickuser:(NSString *)name andID:(NSString *)ID;
-(void)pushZhuYe:(NSString *)IDS;
-(void)sendAtMsgClick:(NSString *)nameStr;
-(void)doUpMessageGuanZhu;
-(void)siXin:(NSString *)icon andName:(NSString *)name andID:(NSString *)ID andIsatt:(NSString *)isatt;
-(void)siXinforwxcode:(NSString *)icon andName:(NSString *)name andID:(NSString *)ID andIsatt:(NSString *)isatt andtouid:(NSString *)touid;
-(void)doupCancle;
-(void)setAdminSuccess:(NSString *)isadmin andName:(NSString *)name andID:(NSString *)ID;
-(void)setUsergetLiverPlayer:(NSString *)ID andName:(NSString *)name andCt:(NSString *)ct;
-(void)adminList;
-(void)superAdmin:(NSString *)state;
-(void)setLabel:(NSString *)touid;
-(void)doReportAnchor:(NSString *)touid;

-(void)sendVChatMsg:(NSString *)touid;

@end
@interface UserBulletWindow : UIView
- (instancetype)initWithUserID:(NSString *)touid andIsAnchor:(BOOL)isanchor andAnchorID:(NSString *)liveid andLiveUserDic:(NSDictionary *)LiveUserdic;
@property (nonatomic,weak) id<UserBulletWindowDelegate> delegate;
@property (nonatomic,strong) NSString *stream;
@property (nonatomic,assign) BOOL isshowwx;
@end

NS_ASSUME_NONNULL_END
