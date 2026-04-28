

#import <Foundation/Foundation.h>
#import "LiveUser.h"

@interface Config : NSObject
+ (void)saveProfile:(LiveUser *)user;
+ (void)updateProfile:(LiveUser *)user;
+ (void)clearProfile;
+ (LiveUser *)myProfile;
+(NSString *)getOwnID;
+(NSString *)getOwnNicename;
+(NSString *)getOwnToken;
+(NSString *)getOwnSignature;
+(NSString *)getavatar;
+(NSString *)getavatarThumb;
+(NSString *)getLevel;
+(NSString *)getSex;
+(NSString *)getcoin;
+(NSString *)level_anchor;//主播等级
+(NSString *)geiszb;//是否主播
+(NSString *)getwxCode;//获取微信号
+(NSString *)getIsair;//是否接受空降


+(void)saveVipandliang:(NSDictionary *)subdic;//保存靓号和vip
+(NSString *)getVip_type;
+(NSString *)getliang;

+(NSString *)canshu;
+(NSString *)location;
+(void )saveIsshop:(NSString *)isshop;
+(NSString *)getIsshop;
//保存游戏列表
+(void)saveGameList:(NSDictionary * )gameListDic;
//获取游戏列表
+(NSArray *)getGameLIst;
//获取手机号
+(NSString *)getphoneNubmer;
@end
