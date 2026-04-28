//
//  DJSTime.h
//  yunbaolive
//
//  Created by mac on 2020/7/6.
//  Copyright © 2020 cat. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface DJSTime : NSObject
@property (nonatomic,strong)NSString * djsStr;
@property (nonatomic,strong)dispatch_source_t timer;
+ (void)initWithGCD:(int)timeValue beginState:(void (^)(NSInteger time))begin endState:(void (^)(void))end;
+ (instancetype)sharedDJSTime;
- (void)DJSTimeGCD:(int)timeValue beginState:(void (^)(NSInteger time))begin endState:(void (^)(void))end;
-(void)CellDjsTimebeginState:(void (^)(NSInteger time))begin endState:(void (^)(void))end;
-(NSString *)getDjsTimeStr;
-(void)StopDJSTime;
/// 获取当前时间戳
+(NSString *)getNowTimeTimestamp;
/// 获取设备当前网络IP地址
/// @param preferIPv4 （是获取IPv4 还是 IPv6）
+ (NSString *)getIPAddress:(BOOL)preferIPv4;

/// 两个数相加
+(NSString *)calculateByadding:(NSString *)number1 secondNumber:(NSString *)number2;
/// 两个数相减
+(NSString *)calculateBySubtractingMinuend:(NSString *)number1 subtractorNumber:(NSString *)number2;
@end

NS_ASSUME_NONNULL_END
