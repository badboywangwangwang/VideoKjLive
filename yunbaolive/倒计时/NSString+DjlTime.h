//
//  NSString+DjlTime.h
//  yunbaolive
//
//  Created by mac on 2020/7/6.
//  Copyright © 2020 cat. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface NSString (DjlTime)
+(NSString *)GetDjsTime;
+(NSString *)countdownStartTime:(NSString *)startTime;

/// 将时间转换成时间戳
- (NSString *)getTimestampFromTime;

+ (NSString *)getTimeFromTimestamp:(NSString *)timestr;
/// 将时间戳转换成时间
+(NSString *)getTimeFromTimestampWithTimeStr:(NSString *)timestr;

/// 两个数相加
+(NSString *)calculateByadding:(NSString *)number1 secondNumber:(NSString *)number2;
/// 两个数相减
+(NSString *)calculateBySubtractingMinuend:(NSString *)number1 subtractorNumber:(NSString *)number2;

@end

NS_ASSUME_NONNULL_END
