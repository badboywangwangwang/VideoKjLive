//
//  goOtherLiveAlert.m
//  yunbaolive
//
//  Created by mac on 2020/8/8.
//  Copyright © 2020 cat. All rights reserved.
//

#import "goOtherLiveAlert.h"

@implementation goOtherLiveAlert

/*
// Only override drawRect: if you perform custom drawing.
// An empty implementation adversely affects performance during animation.
- (void)drawRect:(CGRect)rect {
    // Drawing code
}
*/
- (IBAction)btnClick:(id)sender {
    if (self.goOtherBlock) {
        self.goOtherBlock();
    }
}
-(void)ChangeBJColor{
    // 可以用该语句查看当前线程/
    /**
    <color name="m66000000">#66000000</color>
    <color name="m33000000">#33000000</color>
    <color name="mcc000000">#cc000000</color>
    <color name="m735797dc">#735797dc</color>
    <color name="m73984642">#73984642</color>
    <color name="m732a92f7">732a92f7</color>
     */
    NSArray * colorarr = @[RGB_COLOR(@"#000000", 0.66),RGB_COLOR(@"#000000", 0.33),RGB_COLOR(@"#00FFFF", 0.73),RGB_COLOR(@"#5797dc", 0.73),RGB_COLOR(@"#984642", 0.73),RGB_COLOR(@"#2a92f7", 0.73)];
   
    NSLog(@"当前线程--%@", [NSThread currentThread]);
    // 此处需要写一个异步任务，是因为需要开辟一个新的线程去反复执行你的代码块，否则会阻塞主线程
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT,0), ^{
        
        while (self.isChange) {
                // 每隔5秒执行一次（当前线程阻塞5秒）
                [NSThread sleepForTimeInterval:0.6];
                NSLog(@"***每0.5秒输出一次这段文字***");
                dispatch_async(dispatch_get_main_queue(), ^{
                    self.bjView.backgroundColor = colorarr[arc4random() % [colorarr count]];
//                    self.backgroundColor =YBRandomColor;
                });
            };
        });
}

@end
