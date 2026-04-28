//
//  Config.m
//  yunbaolive
//
//  Created by cat on 16/3/9.
//  Copyright © 2016年 cat. All rights reserved.
//

#import "Config.h"

NSString * const KAvatar = @"avatar";
NSString * const KBirthday = @"birthday";
NSString * const KCoin = @"coin";
NSString * const KID = @"ID";
NSString * const KSex = @"sex";
NSString * const KToken = @"token";
NSString * const KUser_nicename = @"user_nicename";
NSString * const KSignature = @"signature";
NSString * const Kcity = @"city";
NSString * const Klevel = @"level";
NSString * const kavatar_thumb = @"avatar_thumb";
NSString * const Klogin_type = @"login_type";
NSString * const Klevel_anchor = @"level_anchor";


NSString * const vip_type = @"vip_type";
NSString * const liang = @"liang";
NSString * const Klocation = @"location";
NSString * const Kiszb =@"iszb";
NSString * const Kwxcode = @"wxcode";
NSString * const Kisair =@"isair";
NSString * const KphoneNumb =@"phoneNumber";
@implementation Config

#pragma mark - user profile

//保存靓号和vip
+(void)saveVipandliang:(NSDictionary *)subdic{
     NSUserDefaults *userDefaults = [NSUserDefaults standardUserDefaults];
     [userDefaults setObject:minstr([subdic valueForKey:@"vip_type"]) forKey:@"vip_type"];
     [userDefaults setObject:minstr([subdic valueForKey:@"liang"]) forKey:@"liang"];
     [userDefaults synchronize];
}

//保存游戏列表
+(void)saveGameList:(NSDictionary * )gameListDic{
    NSUserDefaults * userD = [NSUserDefaults standardUserDefaults];
    [userD setObject:[gameListDic valueForKey:@"info"] forKey:@"gameList"];
    [userD synchronize];
}
//获取游戏列表
+(NSArray *)getGameLIst{
    NSUserDefaults *userDefults = [NSUserDefaults standardUserDefaults];
    NSArray *viptype = [userDefults objectForKey:@"gameList"];
    return viptype;
}
+(NSString *)getVip_type{
    
    NSUserDefaults *userDefults = [NSUserDefaults standardUserDefaults];
    NSString *viptype = minstr([userDefults objectForKey:vip_type]);
    return viptype;
    
}
+(NSString *)getliang{
    
    NSUserDefaults *userDefults = [NSUserDefaults standardUserDefaults];
    NSString *liangnum = minstr( [userDefults objectForKey:liang]);
    return liangnum;
    
}
+ (void)saveProfile:(LiveUser *)user
{
    NSUserDefaults *userDefaults = [NSUserDefaults standardUserDefaults];
    [userDefaults setObject:user.phoneNumber forKey:KphoneNumb];
    [userDefaults setObject:user.avatar forKey:KAvatar];
    [userDefaults setObject:user.level_anchor forKey:Klevel_anchor];
    [userDefaults setObject:user.avatar_thumb forKey:kavatar_thumb];
    [userDefaults setObject:user.coin forKey:KCoin];
    [userDefaults setObject:user.sex forKey:KSex];
    [userDefaults setObject:user.ID forKey:KID];
    [userDefaults setObject:user.token forKey:KToken];
    [userDefaults setObject:user.user_nicename forKey:KUser_nicename];
    [userDefaults setObject:user.signature forKey:KSignature];
    [userDefaults setObject:user.login_type forKey:Klogin_type];
    
    [userDefaults setObject:user.birthday forKey:KBirthday];
    [userDefaults setObject:user.city forKey:Kcity];
    [userDefaults setObject:user.level forKey:Klevel];
    [userDefaults setObject:user.location forKey:Klocation];
    [userDefaults setObject:user.wxcode forKey:Kwxcode];
    [userDefaults setObject:user.iszb forKey:Kiszb];
    [userDefaults setObject:user.isair forKey:Kisair];
    
    [userDefaults setObject:user.isVIp forKey:@"kisvip"];
    
    [userDefaults synchronize];
    
}
+ (void)updateProfile:(LiveUser *)user
{
    NSUserDefaults *userDefaults = [NSUserDefaults standardUserDefaults];
    if(user.phoneNumber != nil) [userDefaults setObject:user.phoneNumber forKey:KphoneNumb];
    if(user.user_nicename != nil) [userDefaults setObject:user.user_nicename forKey:KUser_nicename];
    if(user.level_anchor != nil) [userDefaults setObject:user.level_anchor forKey:Klevel_anchor];
    if(user.signature!=nil) [userDefaults setObject:user.signature forKey:KSignature];
    if(user.avatar!=nil) [userDefaults setObject:user.avatar forKey:KAvatar];
    if(user.avatar_thumb!=nil) [userDefaults setObject:user.avatar_thumb forKey:kavatar_thumb];
    if(user.coin!=nil) [userDefaults setObject:user.coin forKey:KCoin];
    if(user.birthday!=nil) [userDefaults setObject:user.birthday forKey:KBirthday];
    if(user.login_type!=nil) [userDefaults setObject:user.login_type forKey:Klogin_type];
    if(user.city!=nil) [userDefaults setObject:user.city forKey:Kcity];
    if(user.sex!=nil) [userDefaults setObject:user.sex forKey:KSex];
    if(user.level!=nil) [userDefaults setObject:user.level forKey:Klevel];
    if(user.location!=nil) [userDefaults setObject:user.location forKey:Klocation];
    if (user.iszb !=nil) [userDefaults setObject:user.iszb forKey:Kiszb];
    if (user.wxcode !=nil) [userDefaults setObject:user.wxcode forKey:Kwxcode];
    if (user.isair !=nil) [userDefaults setObject:user.isair forKey:Kisair];
    if (user.isVIp !=nil) [userDefaults setObject:user.isVIp forKey:@"kisvip"];
    [userDefaults synchronize];
}

+ (void)clearProfile
{
    NSUserDefaults *userDefaults = [NSUserDefaults standardUserDefaults];
    [userDefaults setObject:nil forKey:KphoneNumb];
    [userDefaults setObject:nil forKey:Klevel_anchor];
    [userDefaults setObject:nil forKey:KAvatar];
    [userDefaults setObject:nil forKey:KBirthday];
    [userDefaults setObject:nil forKey:KCoin];
    [userDefaults setObject:nil forKey:KID];
    [userDefaults setObject:nil forKey:KSex];
    [userDefaults setObject:nil forKey:KToken];
    [userDefaults setObject:nil forKey:KUser_nicename];
    [userDefaults setObject:nil forKey:Klogin_type];
    [userDefaults setObject:nil forKey:KSignature];
    [userDefaults setObject:nil forKey:Kcity];
    [userDefaults setObject:nil forKey:Klevel];
    [userDefaults setObject:nil forKey:kavatar_thumb];
    [userDefaults setObject:nil forKey:vip_type];
    [userDefaults setObject:nil forKey:liang];
    [userDefaults setObject:nil forKey:@"notifacationOldTime"];
    [userDefaults setObject:nil forKey:Klocation];
    [userDefaults setObject:nil forKey:Kwxcode];
    [userDefaults setObject:nil forKey:Kiszb];
    [userDefaults setObject:nil forKey:Kisair];
    [userDefaults setObject:nil forKey:@"kisvip"];
    [userDefaults synchronize];
}

+ (LiveUser *)myProfile
{
    
    NSUserDefaults *userDefaults = [NSUserDefaults standardUserDefaults];
    LiveUser *user = [[LiveUser alloc] init];
    user.avatar = [userDefaults objectForKey: KAvatar];
    user.birthday = [userDefaults objectForKey: KBirthday];
    user.coin = [userDefaults objectForKey: KCoin];
    user.level_anchor = [userDefaults objectForKey: Klevel_anchor];
    user.ID = [userDefaults objectForKey: KID];
    user.sex = [userDefaults objectForKey: KSex];
    user.token = [userDefaults objectForKey: KToken];
    user.user_nicename = [userDefaults objectForKey: KUser_nicename];
    user.signature = [userDefaults objectForKey:KSignature];
    user.level = [userDefaults objectForKey:Klevel];
    user.city = [userDefaults objectForKey:Kcity];
    user.avatar_thumb = [userDefaults objectForKey:kavatar_thumb];
    user.login_type = [userDefaults objectForKey:Klogin_type];
    user.location = [userDefaults objectForKey:Klocation];
    user.iszb = [userDefaults objectForKey:Kiszb];
    user.wxcode = [userDefaults objectForKey:Kwxcode];
    user.isair = [userDefaults objectForKey:Kisair];
    user.phoneNumber = [userDefaults objectForKey:KphoneNumb];
    user.isVIp = [userDefaults objectForKey:@"kisvip"];
    return user;
}
+(NSString *)getphoneNubmer{
    NSUserDefaults *userDefaults = [NSUserDefaults standardUserDefaults];
    NSString* phonenumber = [userDefaults objectForKey: KphoneNumb];
    return phonenumber;
}
+(NSString *)getOwnID
{
    NSUserDefaults *userDefaults = [NSUserDefaults standardUserDefaults];
    NSString* ID = [userDefaults objectForKey: KID];
    return ID;
}
+(NSString *)getIsair{
    NSUserDefaults * userdef = [NSUserDefaults standardUserDefaults];
    NSString * isairs = [userdef objectForKey:Kisair];
    return isairs;
}

+(NSString *)getOwnNicename
{
    NSUserDefaults *userDefaults = [NSUserDefaults standardUserDefaults];
    NSString* nicename = [userDefaults objectForKey: KUser_nicename];
    return nicename;
}

+(NSString *)getOwnToken
{

    NSUserDefaults *userDefults = [NSUserDefaults standardUserDefaults];
    NSString *token = [userDefults objectForKey:KToken];
    return token;
}

+(NSString *)getOwnSignature
{
    NSUserDefaults *userDefults = [NSUserDefaults standardUserDefaults];
    NSString *signature = [userDefults objectForKey:KSignature];
    return signature;
}
+(NSString *)getavatar
{
    NSUserDefaults *userDefults = [NSUserDefaults standardUserDefaults];
    NSString *avatar = [NSString stringWithFormat:@"%@",[userDefults objectForKey:KAvatar]];
    return avatar;
}
+(NSString *)getavatarThumb
{
    NSUserDefaults *userDefults = [NSUserDefaults standardUserDefaults];
    NSString *signature = [userDefults objectForKey:kavatar_thumb];
    return signature;
}
+(NSString *)getLevel
{
    NSUserDefaults *userDefults = [NSUserDefaults standardUserDefaults];
    NSString *level = [userDefults objectForKey:Klevel];
    return level;
}
+(NSString *)getSex
{
    NSUserDefaults *userDefults = [NSUserDefaults standardUserDefaults];
    NSString *sex = [userDefults objectForKey:KSex];
    return sex;
}
+(NSString *)getcoin
{
    NSUserDefaults *userDefults = [NSUserDefaults standardUserDefaults];
    NSString *coin = [userDefults objectForKey:KCoin];
    return coin;
}
+(NSString *)level_anchor
{
    NSUserDefaults *userDefults = [NSUserDefaults standardUserDefaults];
    NSString *level_anchors = [userDefults objectForKey:Klevel_anchor];
    return level_anchors;
}
+(NSString *)location
{
    NSUserDefaults *userDefults = [NSUserDefaults standardUserDefaults];
    NSString *location = [userDefults objectForKey:Klocation];
    return location;
}
+(NSString *)geiszb{
    NSUserDefaults *userDefults = [NSUserDefaults standardUserDefaults];
    NSString *iszb = [userDefults objectForKey:Kiszb];
    return iszb;
}
+(NSString *)getwxCode{
    NSUserDefaults *userDefults = [NSUserDefaults standardUserDefaults];
    NSString *wxcode = [userDefults objectForKey:Kwxcode];
    return wxcode;
}

+(NSString *)canshu{
    return @"zh_cn";

//    if ([lagType isEqual:ZH_CN]) {
//
//    }
}
+(void )saveIsshop:(NSString *)isshop{
    NSUserDefaults *userDefults = [NSUserDefaults standardUserDefaults];
    [userDefults setObject:isshop forKey:@"yunbaoisshop"];
    [userDefults synchronize];

}
+(NSString *)getIsshop{
    NSUserDefaults *userDefults = [NSUserDefaults standardUserDefaults];
    NSString *isshop = [userDefults objectForKey:@"yunbaoisshop"];
    return isshop;
}

@end
