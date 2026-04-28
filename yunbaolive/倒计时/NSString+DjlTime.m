//
//  NSString+DjlTime.m
//  yunbaolive
//
//  Created by mac on 2020/7/6.
//  Copyright © 2020 cat. All rights reserved.
//

#import "NSString+DjlTime.h"

@implementation NSString (DjlTime)
+(NSString *)GetDjsTime{
    __block int timeout=59; //倒计时时间
    dispatch_queue_t queue = dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0);
    dispatch_source_t _timer = dispatch_source_create(DISPATCH_SOURCE_TYPE_TIMER, 0, 0,queue);
    dispatch_source_set_timer(_timer,dispatch_walltime(NULL, 0),1.0*NSEC_PER_SEC, 0); //每秒执行
    dispatch_source_set_event_handler(_timer, ^{
        if(timeout<=0){ //倒计时结束，关闭
            dispatch_source_cancel(_timer);
            dispatch_async(dispatch_get_main_queue(), ^{
                //设置界面的按钮显示 根据自己需求设置
                timeout =59;
            });
        }else{
//            int seconds = timeout % 60;
            timeout--;
            NSLog(@"倒计时 == %d",timeout);
        }
    });
    dispatch_resume(_timer);
    return [NSString stringWithFormat:@"%d",timeout];
}
+(NSString *)countdownStartTime:(NSString *)startTime{
    
    NSString *TIME = [startTime substringToIndex:10];
    NSTimeInterval time = [TIME floatValue];
    NSDate *oldDate = [NSDate dateWithTimeIntervalSince1970:time];
    //    NSDate *oldDate = [NSDate date];
    NSDate *currentDate = [NSDate date];
    NSLog(@"lastDate == %@",currentDate);
    
    NSCalendar *cal = [NSCalendar currentCalendar];
    unsigned int unitFlags = NSCalendarUnitYear | NSCalendarUnitMonth | NSCalendarUnitDay | NSCalendarUnitHour | NSCalendarUnitMinute | NSCalendarUnitSecond;
    NSDateComponents *dateComponents = [cal components:unitFlags fromDate:oldDate toDate:currentDate options:0];
    
    float sec = [dateComponents hour]*3600 + [dateComponents minute]*60+ [dateComponents second];
    
    float surplusMin = (30*60 - sec)/60;
    
    if (surplusMin == 00) {
        return @"订单关闭";
    }else{
        return [NSString stringWithFormat:@"剩余：%ld分%d秒", (long)[dateComponents minute],[dateComponents second]];
    }
}
- (NSString *)getTimestampFromTime{

    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];

    [formatter setDateStyle:NSDateFormatterMediumStyle];

    [formatter setTimeStyle:NSDateFormatterShortStyle];

    [formatter setDateFormat:@"YYYY-MM-dd HH:mm:ss"];

    NSTimeZone* timeZone = [NSTimeZone timeZoneWithName:@"Asia/Shanghai"];
   
    [formatter setTimeZone:timeZone];

    NSDate *datenow = [NSDate date];//现在时间,你可以输出来看下是什么格式

    NSString *nowtimeStr = [formatter stringFromDate:datenow];//----------将nsdate按formatter格式转成nsstring

    NSLog(@"%@", nowtimeStr);

    // 时间转时间戳的方法:

    NSString *timeSp = [NSString stringWithFormat:@"%ld", (long)[datenow timeIntervalSince1970]];

    NSLog(@"timeSp:%@",timeSp);//时间戳的值

    return timeSp;

}

+ (NSString *)getTimeFromTimestamp:(NSString *)timestr{

    //将对象类型的时间转换为NSDate类型

    double time =[timestr doubleValue];

    NSDate * myDate=[NSDate dateWithTimeIntervalSince1970:time];

    //设置时间格式

    NSDateFormatter * formatter=[[NSDateFormatter alloc]init];

    [formatter setDateFormat:@"ss"];

    //将时间转换为字符串

    NSString *timeStr=[formatter stringFromDate:myDate];

    return timeStr;

}
+(NSString *)getTimeFromTimestampWithTimeStr:(NSString *)timestr{

    //将对象类型的时间转换为NSDate类型

    double time =[timestr doubleValue];

    NSDate * myDate=[NSDate dateWithTimeIntervalSince1970:time];

    //设置时间格式

    NSDateFormatter * formatter=[[NSDateFormatter alloc]init];

    [formatter setDateFormat:@"YYYY-MM-dd HH:mm:ss"];

    //将时间转换为字符串

    NSString *timeStr=[formatter stringFromDate:myDate];

    return timeStr;

}

#pragma mark ----两个数相加------------ number1 - number2
+(NSString *)calculateByadding:(NSString *)number1 secondNumber:(NSString *)number2
{
    NSDecimalNumber *num1 = [NSDecimalNumber decimalNumberWithString:number1];
    NSDecimalNumber *num2 = [NSDecimalNumber decimalNumberWithString:number2];
    NSDecimalNumber *addingNum = [num1 decimalNumberByAdding:num2];
    return [addingNum stringValue];
}

#pragma mark ----两个数相减------------ number1 - number2
+(NSString *)calculateBySubtractingMinuend:(NSString *)number1 subtractorNumber:(NSString *)number2
{
    NSDecimalNumber *num1 = [NSDecimalNumber decimalNumberWithString:number1];
    NSDecimalNumber *num2 = [NSDecimalNumber decimalNumberWithString:number2];
    NSDecimalNumber *addingNum = [num1 decimalNumberBySubtracting:num2];
    return [addingNum stringValue];
    
}
@end
