//
//  WelfareCell.m
//  yunbaolive
//
//  Created by mac on 2020/8/14.
//  Copyright © 2020 cat. All rights reserved.
//

#import "WelfareCell.h"

@implementation WelfareCell

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
    self.isVip.layer.masksToBounds = YES;
    self.isVip.layer.cornerRadius =4;
}
-(void)setCellModeDIc:(NSDictionary *)Modedic{
    /**
     "create_time" = 1597467164;
     "erclass_id" = 0;
     "face_img" = "http://cdn.yimingk13.cn/admin/20200815/e25cfe07ff420e6b2824d5aef0e3b8c4.png";
     "hclass_id" = 2;
     "htheme_id" = 2;
     id = 2;
     "is_del" = 0;
     "is_payfree" = 1;
     status = 1;
     subtitle = "<null>";
     title = 234234;
     "update_time" = 1597467164;
     "video_status" = 1;
     "video_times" = 0;
     "video_url" = "http://cdn.yimingk13.cn/admin/20200814/f682611eeaeae0557cf1c16231443c86.mp4";
     views = 0;
     */
    self.nameLab.text = [Modedic objectForKey:@"title"];
    self.timeLable.text = [Modedic objectForKey:@"video_times"];
    NSString * imgUrl = [Modedic objectForKey:@"face_img"];
    [self.iconImg setYy_imageURL:[NSURL URLWithString:imgUrl]];
    NSString * status = [Modedic objectForKey:@"is_payfree"];
    if ([status intValue]==1) {
        self.isVip.hidden = NO;
        [self.isVip setTitle:@"VIP" forState:UIControlStateNormal];
    }else{
        self.isVip.hidden = YES;
    }
}

@end
