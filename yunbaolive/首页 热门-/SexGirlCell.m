//
//  SexGirlCell.m
//  yunbaolive
//
//  Created by mac on 2020/6/17.
//  Copyright © 2020 cat. All rights reserved.
//

#import "SexGirlCell.h"

@implementation SexGirlCell
- (void)btn:(UIButton *)sender{
   if (self.btnClick) {
       self.btnClick();
   }
}
-(void)video:(UIButton *)tap{
    if (self.videoClick) {
        self.videoClick();
    }
}
-(void)img:(UITapGestureRecognizer *)tap{
    if (self.imgClick) {
        self.imgClick();
    }
}
-(void)iconss:(UITapGestureRecognizer *)tap{
    if (self.iconClick) {
        self.iconClick();
    }
}
- (void)awakeFromNib {
    [super awakeFromNib];
    [self setuplayout];
    [self.CellBtn addTarget:self action:@selector(btn:)   forControlEvents:UIControlEventTouchUpInside];
    [self.playvideo addTarget:self action:@selector(video:)   forControlEvents:UIControlEventTouchUpInside];
    UITapGestureRecognizer *tapGesture1 = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(img:)];
    [self.bigIMg addGestureRecognizer:tapGesture1];
    self.bigIMg.userInteractionEnabled = YES;
//    [self.playvideo setImage:[UIImage imageNamed:@"kjvideoplay"] forState:UIControlStateNormal];
     [self.playvideo bringSubviewToFront:self.playvideo.imageView];
    self.playvideo.hidden = YES;
    self.playImgv.hidden = YES;
    self.icon.userInteractionEnabled = YES;
    UITapGestureRecognizer *tapGesture2 = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(iconss:)];
    [self.icon addGestureRecognizer:tapGesture2];
    
    self.yxArr =@[@"萝莉",@"御姐",@"窈窕",@"柔美",@"泼辣",@"纯情",@"单纯",  @"奔放",@"性感",@"妩媚",@"可爱",
            @"温柔",@"体贴",@"撒娇",@"任性",@"独立",@"爱美",@"另类",  @"慧质",@"美丽",@"纯情",@"淡雅",
            @"端庄",@"苗条",@"娇小",@"大方",@"可人",@"天真",@"活泼",  @"文静",@"魅力",@"奔放",@"知性",
            @"聪明",@"伶俐",@"清秀",@"高贵",@"修长",@"迷人",@"动人",  @"聪敏",@"腼腆",@"随和",@"迷惑",
            @"丰满",@"诱惑",@"魅惑",@"婀娜"];
    // Initialization code
    self.b1.layer.masksToBounds = YES;
    self.b1.layer.cornerRadius = 21/2;
    self.b2.layer.masksToBounds = YES;
    self.b2.layer.cornerRadius = 21/2;
    self.b3.layer.masksToBounds = YES;
    self.b3.layer.cornerRadius = 21/2;
    self.b4.layer.masksToBounds = YES;
    self.b4.layer.cornerRadius = 21/2;
    self.b5.layer.masksToBounds = YES;
    self.b5.layer.cornerRadius = 21/2;
    self.b6.layer.masksToBounds = YES;
    self.b6.layer.cornerRadius = 21/2;
    self.bigIMg.layer.masksToBounds = YES;
    self.bigIMg.layer.cornerRadius = 10;
    self.icon.layer.masksToBounds = YES;
    self.icon.layer.cornerRadius = 35;
    self.showLIve.layer.masksToBounds = YES;
    self.showLIve.layer.cornerRadius = 11;
    self.CellBtn.layer.masksToBounds = YES;
    self.CellBtn.layer.cornerRadius = 20;
//    NSArray *colors = @[RGBA(233, 84, 94, 1),RGBA(255, 138, 92, 1)];
//    [self.CellBtn hz_SetViewGradientWithColors:colors andType:1];
//    [self.CellBtn setImage:[UIImage imageNamed:@"kongjiangfeiji"] forState:UIControlStateNormal];
//    [self.CellBtn bringSubviewToFront:self.CellBtn.imageView];
    NSArray * imgarr = @[[UIImage imageNamed:@"kjlive1"],[UIImage imageNamed:@"kjlive2"],[UIImage imageNamed:@"kjlive3"]];
    self.showLIve.animationImages = imgarr;
        // 设置播放周期时间
    self.showLIve.animationDuration = 1;
        // 设置播放次数
    self.showLIve.animationRepeatCount = 0;
        // 播放动画
    [self.showLIve startAnimating];
    
    NSArray * colorArr = @[RGB_COLOR(@"#ff30bd",1),RGB_COLOR(@"#ffc600",1),RGB_COLOR(@"#ff4400",1),RGB_COLOR(@"#0bbf3e", 1),RGB_COLOR(@"#0bbdbf", 1),RGB_COLOR(@"#0b5bbf", 1),RGB_COLOR(@"#a716e4", 1),RGB_COLOR(@"#ff005a", 1),RGB_COLOR(@"#ff7e00", 1),RGB_COLOR(@"#e33a3a", 1)];
                int colorInt1 = arc4random() % [colorArr count];
                int colorInt2 = arc4random() % [colorArr count];
                int colorInt3 = arc4random() % [colorArr count];
                int colorInt4 = arc4random() % [colorArr count];
                int colorInt5 = arc4random() % [colorArr count];
                int colorInt6 = arc4random() % [colorArr count];
              
               int numb =(1 + (arc4random() % (6 - 1 + 1)));
               switch (numb) {
                   case 1:
                       self.b1.backgroundColor = colorArr[colorInt1];
                    
                       break;
                    case 2:
                       self.b1.backgroundColor = colorArr[colorInt1];
                       self.b2.backgroundColor = colorArr[colorInt2];
                     
                       break;
                   case 3:
                       self.b1.backgroundColor = colorArr[colorInt1];
                       self.b2.backgroundColor = colorArr[colorInt2];
                       self.b3.backgroundColor = colorArr[colorInt3];
                    
                       break;
                   case 4:
                       self.b1.backgroundColor = colorArr[colorInt1];
                       self.b2.backgroundColor = colorArr[colorInt2];
                       self.b3.backgroundColor = colorArr[colorInt3];
                       self.b4.backgroundColor = colorArr[colorInt4];
              
                       break;
                   case 5:
                       self.b1.backgroundColor = colorArr[colorInt1];
                       self.b2.backgroundColor = colorArr[colorInt2];
                       self.b3.backgroundColor = colorArr[colorInt3];
                       self.b4.backgroundColor = colorArr[colorInt4];
                       self.b5.backgroundColor = colorArr[colorInt5];
                   
                       break;
                   case 6:
                       self.b1.backgroundColor = colorArr[colorInt1];
                       self.b2.backgroundColor = colorArr[colorInt2];
                       self.b3.backgroundColor = colorArr[colorInt3];
                       self.b4.backgroundColor = colorArr[colorInt4];
                       self.b5.backgroundColor = colorArr[colorInt5];
                       self.b6.backgroundColor = colorArr[colorInt6];
                       
                       break;
                   default:
                       break;
               }
    
  
}
- (void)setuplayout {
    
    self.contentView.layer.borderColor = [[UIColor colorWithRed:234/255.0 green:234/255.0 blue:234/255.0 alpha:1.0] CGColor];
    self.contentView.layer.borderWidth = 1.0f;
    self.contentView.layer.cornerRadius = 8.0f;
    self.backgroundColor = [UIColor clearColor];
    self.contentView.backgroundColor = [UIColor whiteColor];
}

- (void)layoutSubviews {
    [super layoutSubviews];
    
    self.contentView.frame = CGRectInset(self.bounds, 8, 8);
    //由于改了contentView.frame。所以这句话要在这里执行
    self.contentView.clipsToBounds = YES;
}

-(void)setdataDic:(NSDictionary *)dic{
    DLog(@"空降dic == %@",dic);
    if (dic.allValues>0) {
        NSArray * colorArr = @[RGB_COLOR(@"#ff30bd",1),RGB_COLOR(@"#ffc600",1),RGB_COLOR(@"#ff4400",1),RGB_COLOR(@"#0bbf3e", 1),RGB_COLOR(@"#0bbdbf", 1),RGB_COLOR(@"#0b5bbf", 1),RGB_COLOR(@"#a716e4", 1),RGB_COLOR(@"#ff005a", 1),RGB_COLOR(@"#ff7e00", 1),RGB_COLOR(@"#e33a3a", 1)];
      
         NSString * str1=self.yxArr [arc4random() % [colorArr count]];
         NSString * str2=self.yxArr [arc4random() % [colorArr count]];
         NSString * str3=self.yxArr [arc4random() % [colorArr count]];
         NSString * str4=self.yxArr [arc4random() % [colorArr count]];
         NSString * str5=self.yxArr [arc4random() % [colorArr count]];
         NSString * str6=self.yxArr [arc4random() % [colorArr count]];
         self.b1.text = str1;
         self.b2.text = str2;
         self.b3.text = str3;
         self.b4.text = str4;
         self.b5.text = str5;
         self.b6.text = str6;
            NSMutableAttributedString *attributedString = [[NSMutableAttributedString alloc] initWithString:[NSString stringWithFormat:@"%@ ",[dic objectForKey:@"user_nicename"]]];
            NSTextAttachment *attchment = [[NSTextAttachment alloc]init];
            attchment.bounds = CGRectMake(0, 0, 18, 15);//设置frame 36 30
            attchment.image = [UIImage imageNamed:@"sex_woman"];//设置图片
            NSAttributedString *string = [NSAttributedString attributedStringWithAttachment:(NSTextAttachment *)(attchment)];
            [attributedString appendAttributedString:string];   //添加到尾部
             self.nameLab.attributedText = attributedString;
            
            NSString * fgstr = [NSString stringWithFormat:@"粉丝：%@     关注：%@",[dic objectForKey:@"fans"],[dic objectForKey:@"attention"]];
            self.twoLab.text = fgstr;
            NSString * timeStampString = [dic objectForKey:@"birthday"];
        if ([timeStampString isEqual:@"0"]) {
            NSString * bcstr = [NSString stringWithFormat:@"生日：%@ ",@"未知"];
            self.threeLab.text = bcstr;
        }else{
            NSTimeInterval interval    =[timeStampString doubleValue] ;
            NSDate *date = [NSDate dateWithTimeIntervalSince1970:interval];
            NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
            [formatter setDateFormat:@"yyyy年MM月dd日"];
            NSString *dateString  = [formatter stringFromDate: date];
            NSString * bcstr = [NSString stringWithFormat:@"生日：%@ ",dateString];
            self.threeLab.text = bcstr;
        }
        NSString * citystr = [NSString stringWithFormat:@"所在地：%@",[dic objectForKey:@"location"]];
        self.cityLab.text = citystr;
            NSString * qmstr = [NSString stringWithFormat:@"签名：%@",[dic objectForKey:@"signature"]];
            self.qmlab.text = qmstr;
            NSString * imgUrl = [NSString stringWithFormat:@"%@",[dic objectForKey:@"avatar_thumb"]];
            [self.icon sd_setImageWithURL:[NSURL URLWithString:imgUrl]];
            NSString * liveStr = [NSString stringWithFormat:@"%@",[dic objectForKey:@"video"]];
            self.playvideo.hidden = NO;
            self.playImgv.hidden = NO;
            if ([liveStr isEqualToString:@"<null>"] || SCPNullString(liveStr) ) {
                liveStr = @"http://api.btstu.cn/sjtx/api.php?lx=b1&format=images";
                self.playvideo.hidden = YES;
                self.playImgv.hidden = YES;
            }else{
                liveStr = [NSString stringWithFormat:@"%@",[dic objectForKey:@"thumb"]];
                self.playvideo.hidden = NO;
                self.playImgv.hidden = NO;
            }
            [self.bigIMg sd_setImageWithURL:[NSURL URLWithString:liveStr]];
        }

    }
     
- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

/**
{
    attention = 6;
    avatar = "/upload/avatar/20200616/06456565339601382.png";
    "avatar_thumb" = "http://zb.brdfqs.cn/upload//avatar/20200616/06456565339601382_thumb.png";
    birthday = 1434470400;
    city = "\U897f\U5b89\U5e02";
    coin = 10;
    consumption = 0;
    fans = 9;
    id = 37074;
    iszb = 1;
    location = "";
    province = "";
    sex = 0;
    sign =     (
    );
    signature = "\U8fd9\U5bb6\U4f19\U5f88\U61d2\Uff0c\U4ec0\U4e48\U90fd\U6ca1\U7559\U4e0b";
    thumb = "http://qn.zilctvp.cn/android_37074_20200611_093554_4525067_c.jpg";
    "user_nicename" = "\U592a\U9633\U661f";
    video = "http://qn.zilctvp.cn/android_37074_20200611_093554_4525067.mp4";
    votes = "20.00";
    votestotal = 20;
    wxcode = "<null>";
}
*/

@end
