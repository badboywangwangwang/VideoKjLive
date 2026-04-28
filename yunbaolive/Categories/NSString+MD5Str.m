//
//  NSString+MD5Str.m
//  yunbaolive
//
//  Created by mac on 2020/7/23.
//  Copyright © 2020 cat. All rights reserved.
//

#import "NSString+MD5Str.h"

@implementation NSString (MD5Str)

-(NSString *)getMd5_32Bit_String:(NSString *)srcString isUppercase:(BOOL)isUppercase{
// 参数 srcString 传进来的字符串
// 参数 isUppercase 是否需要大小写
    const char *cStr = [srcString UTF8String];// 先转为UTF_8编码的字符串
    unsigned char digest[CC_MD5_DIGEST_LENGTH];//设置一个接受字符数组
    CC_MD5( cStr, (int)strlen(cStr), digest );// 把str字符串转换成为32位的16进制数列，存到了result这个空间中
    NSMutableString *result = [NSMutableString stringWithCapacity:CC_MD5_DIGEST_LENGTH * 2];
    for(int i = 0; i < CC_MD5_DIGEST_LENGTH; i++)
    {
        [result appendFormat:@"%02x", digest[i]];//将16字节的16进制转成32字节的16进制字符串
    }
//    x表示十六进制，%02X  意思是不足两位将用0补齐，如果多余两位则不影响
    if (isUppercase) {
        return   [result uppercaseString];
    }else{
        return result;
    }
    
}
+(NSString *)md5:(NSString *)string {
    const char *cStr = [string UTF8String];
    unsigned char digest[CC_MD5_DIGEST_LENGTH];
    CC_MD5(cStr, (CC_LONG)strlen(cStr), digest);
    NSMutableString *result = [NSMutableString stringWithCapacity:CC_MD5_DIGEST_LENGTH * 2];
    for (int i = 0; i < CC_MD5_DIGEST_LENGTH; i++) {
        [result appendFormat:@"%02X", digest[i]];
    }
    return result;
}
/**
 1    真人娱乐 (Live)    AG、AGS、BBIN、BG、SUNBET、SUNBETS、ALLBET、LEBO、SA、GD、OG、DG、MG、PT、EBET、SEXY、CQ9
 2    老虎机 (Slot)    AG、BBIN、PT、MG、MW、SA、PP、CQ9、SG、GPI、QT、JDB、FG、SW、BNG、DT、PG、GTI、GA、GNS、RT、ISB、PGS
 3    彩票 (Lottery)    BBIN、BG、VR、EG、IG、SGL、MG、FH、TCG
 4    体育 (Sports)    SS、BBIN、NewBB、IBC、GJ、AG、IM、MG
 5    电竞 (eSports)    AVIA、ESB、NewBB
 6    捕鱼 (Fishing)    AG、BBIN、BG、MW、SA、CQ9、JDB、FG、MT、SW、PT、PG、AP、MG
 7    棋牌 (Poker)    KY、MT、VG、FG、LEG、AP、JDB、SGP、MG、NW、RMG
 特色，大型机台，其他，经典 累积彩池 桌牌游戏 桌面游戏 宾果游戏 即使游戏
 */
+(NSString *)gameType:(NSString *)gamename{
    NSString * gametype = [[NSString alloc]init];
    if ( [gamename intValue]==203|| [gamename intValue]==219 || [gamename intValue]==64|| [gamename intValue]==227  || [gamename intValue]==191 || [gamename intValue]==167  || [gamename intValue]==230|| [gamename intValue]==81 || [gamename intValue]==223|| [gamename intValue]==72 || [gamename intValue]==201) {
        gametype =@"1";//真人娱乐
    }else if ([gamename intValue]==62 || [gamename intValue]==123|| [gamename intValue]==126|| [gamename intValue]==202 || [gamename intValue]==35 || [gamename intValue]==63|| [gamename intValue]==17|| [gamename intValue]==18 || [gamename intValue]==226 || [gamename intValue]==147 || [gamename intValue]==1 || [gamename intValue]==2 || [gamename intValue]==3 || [gamename intValue]==190 || [gamename intValue]==217 || [gamename intValue]==106|| [gamename intValue]==141|| [gamename intValue]==12 || [gamename intValue]==100 || [gamename intValue]==80 || [gamename intValue]==92 || [gamename intValue]==133|| [gamename intValue]==232|| [gamename intValue]==171|| [gamename intValue]==47|| [gamename intValue]==48|| [gamename intValue]==213 || [gamename intValue]==183 || [gamename intValue]==113|| [gamename intValue]==175|| [gamename intValue]==163|| [gamename intValue]==159 || [gamename intValue]==160){
        gametype =@"2";//老虎机
    }else if ([gamename intValue]==62 ||[gamename intValue]==218 || [gamename intValue]==79|| [gamename intValue]==162 || [gamename intValue]==168 || [gamename intValue]==91||  [gamename intValue]==216 || [gamename intValue]==182 ||  [gamename intValue]==161 ){
        gametype =@"3";//彩票
    }else if ( [gamename intValue]==164 ){
        gametype =@"4";//体育
    }else if ( [gamename intValue]==134 ){
        gametype =@"5";//电竞
    }
    else if ( [gamename intValue]==119|| [gamename intValue]==124|| [gamename intValue]==34 || [gamename intValue]==16 || [gamename intValue]==78 || [gamename intValue]==14 || [gamename intValue]==166 || [gamename intValue]==165 || [gamename intValue]==222 || [gamename intValue]==132|| [gamename intValue]==233|| [gamename intValue]==46 || [gamename intValue]==76 || [gamename intValue]==112 || [gamename intValue]==209 || [gamename intValue]==4){
        gametype =@"6";//捕鱼
    }else if ([gamename intValue]==120||[gamename intValue]==234 || [gamename intValue]==121|| [gamename intValue]==125 || [gamename intValue]==211  || [gamename intValue]==15 || [gamename intValue]==140|| [gamename intValue]==231|| [gamename intValue]==170|| [gamename intValue]==236|| [gamename intValue]==225 || [gamename intValue]==122 ){
        gametype =@"7";//棋牌
    }
    return gametype;
}

+(NSString *)gameNameChange:(NSString *)string{
    NSString * retStr = [[NSString alloc]init];
    if ([string isEqualToString:@"AG"]) {
        retStr = @"AG电子";
    }else if ([string isEqualToString:@"CP"]){
        retStr = @"彩票游戏";
    }
    else if ([string isEqualToString:@"AGS"]){
        retStr =@"AGS电子";
    }else if ([string isEqualToString:@"BBIN"]){
        retStr =@"BBIN电子";
    }else if ([string isEqualToString:@"BG"]){
        retStr =@"BG电子";
    }else if ([string isEqualToString:@"MG"]){
        retStr =@"MG电子";
    }else if ([string isEqualToString:@"PT"]){
        retStr =@"PT电子";
    }else if ([string isEqualToString:@"DG"]){
        retStr =@"DG电子";
    }else if ([string isEqualToString:@"GPI"]){
        retStr =@"GPI电子";
    }else if ([string isEqualToString:@"GD"]){
        retStr =@"GD电子";
    }else if ([string isEqualToString:@"LEBO"]){
        retStr =@"LEBO电子";
    }else if ([string isEqualToString:@"OG"]){
        retStr =@"OG电子";
    }else if ([string isEqualToString:@"PP"]){
        retStr =@"PP电子";
    }else if ([string isEqualToString:@"QT"]){
        retStr =@"QT电子";
    }else if ([string isEqualToString:@"SUNBET"]){
        retStr =@"申博";
    }else if ([string isEqualToString:@"SUNBETS"]){
        retStr =@"申博";
    }else if ([string isEqualToString:@"SEXY"]){
        retStr =@"SEXY电子";
    }else if ([string isEqualToString:@"SA"]){
        retStr =@"沙龙";
    }else if ([string isEqualToString:@"TTG"]){
        retStr =@"TTG电子";
    }else if ([string isEqualToString:@"CQ9"]){
        retStr =@"CQ9电子";
    }else if ([string isEqualToString:@"KY"]){
        retStr =@"开元";
    }else if ([string isEqualToString:@"SG"]){
        retStr =@"开元棋牌";
    }else if ([string isEqualToString:@"MW"]){
        retStr =@"大满贯";
    }else if ([string isEqualToString:@"SS"]){
        retStr =@"三昇体育";
    }else if ([string isEqualToString:@"IBC"]){
        retStr =@"沙巴体育";
    }else if ([string isEqualToString:@"VR"]){
        retStr =@"VR彩票";
    }else if ([string isEqualToString:@"EG"]){
        retStr =@"EG彩票";
    }else if ([string isEqualToString:@"MT"]){
        retStr =@"美天棋牌";
    }else if ([string isEqualToString:@"ALLBET"]){
        retStr =@"欧博";
    }else if ([string isEqualToString:@"GJ"]){
        retStr =@"冠捷体育";
    }else if ([string isEqualToString:@"IG"]){
        retStr =@"IG彩票";
    }else if ([string isEqualToString:@"JDB"]){
        retStr =@"JDB电子";
    }else if ([string isEqualToString:@"ESB"]){
        retStr =@"ESB电竞";
    }else if ([string isEqualToString:@"AVIA"]){
        retStr =@"泛亚电竞";
    }else if ([string isEqualToString:@"NewBB"]){
        retStr =@"NewBB";
    }else if ([string isEqualToString:@"VG"]){
        retStr =@"VG棋牌";
    }else if ([string isEqualToString:@"LEG"]){
        retStr =@"乐游棋牌";
    }else if ([string isEqualToString:@"BNG"]){
        retStr =@"BNG老虎机";
    }else if ([string isEqualToString:@"PNG"]){
        retStr =@"PNG老虎机";
    }else if ([string isEqualToString:@"DT"]){
        retStr =@"DT老虎机";
    }else if ([string isEqualToString:@"FG"]){
        retStr =@"FG棋牌";
    }else if ([string isEqualToString:@"SW"]){
        retStr =@"SW电子";
    }else if ([string isEqualToString:@"GA"]){
        retStr =@"GA电子";
    }else if ([string isEqualToString:@"EBET"]){
        retStr =@"易博";
    }else if ([string isEqualToString:@"GNS"]){
        retStr =@"GNS电子";
    }else if ([string isEqualToString:@"ISB"]){
        retStr =@"ISB老虎机";
    }else if ([string isEqualToString:@"HB"]){
        retStr =@"HB老虎机";
    }else if ([string isEqualToString:@"PG"]){
        retStr =@"PG电子";
    }else if ([string isEqualToString:@"GTI"]){
        retStr =@"GTI老虎机";
    }else if ([string isEqualToString:@"NE"]){
        retStr =@"NE老虎机";
    }else if ([string isEqualToString:@"RT"]){
        retStr =@"RT老虎机";
    }else if ([string isEqualToString:@"PGS"]){
        retStr =@"PGS老虎机";
    }else if ([string isEqualToString:@"GG"]){
        retStr =@"GG捕鱼";
    }else if ([string isEqualToString:@"PS"]){
        retStr =@"PS老虎机";
    }else if ([string isEqualToString:@"AP"]){
        retStr =@"爱棋牌";
    }else if ([string isEqualToString:@"NW"]){
        retStr =@"新世界棋牌";
    }else if ([string isEqualToString:@"RMG"]){
        retStr =@"大富翁棋牌";
    }else if ([string isEqualToString:@"KA"]){
        retStr =@"KA老虎机";
    }else if ([string isEqualToString:@"BL"]){
        retStr =@"BL新皇冠";
    }else if ([string isEqualToString:@"IM"]){
        retStr =@"IM体育";
    }else if ([string isEqualToString:@"SGP"]){
        retStr =@"SG双赢棋牌";
    }else if ([string isEqualToString:@"FH"]){
        retStr =@"乐利凤凰彩票";
    }else if ([string isEqualToString:@"TCG"]){
        retStr =@"TCG天成凤凰彩票";
    }
    return retStr;
}
/**
 *  字典转 json字符串
 *
 *  @return json字符串
 */
-(NSString *)dictionaryToJsonString
{
    NSError *error = nil;
    
    NSData *jsonData = [NSJSONSerialization dataWithJSONObject:self options:NSJSONWritingPrettyPrinted error:&error];
    
    if (error) {
        return nil;
    }
    
    return [[NSString alloc] initWithData:jsonData encoding:NSUTF8StringEncoding];
}


@end
