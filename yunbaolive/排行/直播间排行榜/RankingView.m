//
//  RankingView.m
//  happlylive
//
//  Created by mac on 2020/3/30.
//  Copyright © 2020 cat. All rights reserved.
//

#import "RankingView.h"

@implementation RankingView
{
    ///记录按钮
    UIButton *RecordButt;
    ///红线滚动
    UILabel *labelX_red;
    UIScrollView *scr;
}
#pragma mark -获取数据
-(void)requestData {
    
    for (int i = 0; i < 10; i ++) {

        UILabel *num = [[UILabel alloc] initWithFrame:CGRectMake(20, 10 + i * (40 + 15), 40, 40)];
        num.text = [NSString stringWithFormat:@"%d",i+1];
        num.textAlignment = NSTextAlignmentCenter;
        num.textColor = [UIColor whiteColor];
        num.font = [UIFont systemFontOfSize:16.0f];
        
        UIImageView *pic = [[UIImageView alloc] initWithFrame:CGRectMake(CGRectGetMaxX(num.frame)+10, num.frame.origin.y, num.frame.size.width, num.frame.size.height)];
        [pic sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"https://shipin66.oss-cn-beijing.aliyuncs.com/f5k3.png"]] placeholderImage:[UIImage imageNamed:@""]];
        
        UILabel *name = [[UILabel alloc] initWithFrame:CGRectMake(CGRectGetMaxX(pic.frame)+10, pic.frame.origin.y, (_window_width - (CGRectGetMaxX(pic.frame)+10))/2, 20)];
        name.text = @"iOS - 梁爽";
        name.textAlignment = NSTextAlignmentLeft;
        name.textColor = [UIColor whiteColor];
        name.font = [UIFont systemFontOfSize:14.0f];
        
        UIImageView *Grade = [[UIImageView alloc] initWithImage:[UIImage imageNamed:@"骑士"]];
        Grade.frame = CGRectMake(name.frame.origin.x-5, CGRectGetMaxY(name.frame), 40, 20);
        
        UILabel *time = [[UILabel alloc] initWithFrame:CGRectMake(_window_width -((_window_width - (CGRectGetMaxX(pic.frame)+10))/2+10), num.frame.origin.y, (_window_width - (CGRectGetMaxX(pic.frame)+10))/2, num.frame.size.height)];
        time.text = @"17:04";
        time.textAlignment = NSTextAlignmentRight;
        time.textColor = [UIColor whiteColor];
        time.font = [UIFont systemFontOfSize:14.0f];
        
        scr.contentSize = CGSizeMake(0, CGRectGetMaxY(num.frame)+10);
        
        [scr addSubview:num];
        [scr addSubview:pic];
        [scr addSubview:name];
        [scr addSubview:Grade];
        [scr addSubview:time];
        
        if (i == 0) {
            
            UIImageView *ima = [[UIImageView alloc] initWithImage:[UIImage imageNamed:@"金牌"]];
            ima.frame = CGRectMake((num.frame.size.width/2+20)-ima.image.size.width/2, (num.frame.origin.y+num.frame.size.height/2)-ima.image.size.height/2, ima.image.size.width, ima.image.size.height);
            
            [scr addSubview:ima];
        }else if (i == 1) {
            
            UIImageView *ima = [[UIImageView alloc] initWithImage:[UIImage imageNamed:@"银牌"]];
            ima.frame = CGRectMake((num.frame.size.width/2+20)-ima.image.size.width/2, (num.frame.origin.y+num.frame.size.height/2)-ima.image.size.height/2, ima.image.size.width, ima.image.size.height);
            
            [scr addSubview:ima];
        }else if (i == 2) {
            
            UIImageView *ima = [[UIImageView alloc] initWithImage:[UIImage imageNamed:@"铜牌"]];
            ima.frame = CGRectMake((num.frame.size.width/2+20)-ima.image.size.width/2, (num.frame.origin.y+num.frame.size.height/2)-ima.image.size.height/2, ima.image.size.width, ima.image.size.height);
            
            [scr addSubview:ima];
        }
    }
}
- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        
        self.backgroundColor = RGB_COLOR(@"#000000", 0.6);
        
        
        [self creatUI];
    }
    return self;
}
//遮罩显示菜单页面
+ (instancetype)showOnView:(UIView *)view WithFrame:(CGRect)frame {
    
    RankingView *VC = [[RankingView alloc]initWithFrame:frame];
    
    VC.mask = [[UIView alloc] initWithFrame:CGRectMake(0, 0, _window_width, _window_height)];
    VC.mask.backgroundColor = [UIColor whiteColor];
    VC.mask.alpha = 0.1;
    
    [view addSubview:VC.mask];
    [view addSubview:VC];
    
    return VC;
}
-(void)drawRect:(CGRect)rect {
    [self addDanjiTap];
}
//遮罩添加点击手势
-(void)addDanjiTap{
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(removeSelfMaskView)];
    [self.mask addGestureRecognizer:tap];
}
//移除遮罩和本身
-(void)removeSelfMaskView {
    [self.mask removeFromSuperview];
    [self removeFromSuperview];
    
}
-(void)creatUI {
 
    NSArray *arr = @[@"日榜",@"周榜",@"月榜"];
    for (int i = 0; i < arr.count; i ++) {
        
        UIButton *btn = [UIButton buttonWithType:UIButtonTypeCustom];
        btn.frame = CGRectMake(i*(_window_width/3), 0, _window_width/3, 60);
        [btn setTitle:arr[i] forState:UIControlStateNormal];
        btn.titleLabel.font = [UIFont systemFontOfSize:15.0f];
        btn.tag = i;
        [btn addTarget:self action:@selector(clickSwitch:) forControlEvents:UIControlEventTouchUpInside];
        if (i == 0) {
            
            [btn setTitleColor:RGB_COLOR(@"#e9545e", 1) forState:UIControlStateNormal];
            btn.titleLabel.font = [UIFont fontWithName:@"Helvetica-Bold" size:19.0];
            
            RecordButt = btn;
        }
        
        [self addSubview:btn];
    }
    
    UILabel *labelX = [[UILabel alloc] initWithFrame:CGRectMake(0, 60, _window_width, 1)];
    labelX.backgroundColor = RGB_COLOR(@"#333333", 1);
    
    labelX_red = [[UILabel alloc] initWithFrame:CGRectMake(RecordButt.frame.origin.x+RecordButt.frame.size.width/2-32.5, 58, 65, 2)];
    labelX_red.backgroundColor = RGB_COLOR(@"#e9545e", 1);
    //设置圆角
    labelX_red.layer.cornerRadius = 1;
     //将多余的部分切掉
    labelX_red.layer.masksToBounds = YES;
    
    [self addSubview:labelX];
    [self addSubview:labelX_red];
    
    scr = [[UIScrollView alloc] initWithFrame:CGRectMake(0, 61, _window_width, self.frame.size.height - 160)];
    //设置代理
    scr.delegate = self;
    //是否显示竖直方向的显示条
    scr.showsVerticalScrollIndicator = NO;
    //是否显示水平方向的显示条
    scr.showsHorizontalScrollIndicator = NO;
    //是否分页显示
    //    scr.pagingEnabled = YES;
    //是否显示边界
    scr.bounces = NO;
    //偏移量
    scr.contentOffset = CGPointMake(0, 0);
    scr.backgroundColor = [UIColor clearColor];

    [self requestData];
    [self addSubview:scr];
    
    UIView *bottomView = [[UIView alloc] initWithFrame:CGRectMake(0, self.frame.size.height - 100, _window_width, 80)];
    bottomView.backgroundColor = RGB_COLOR(@"#333333", 1);
    
    [self addSubview:bottomView];
    
    UILabel *num = [[UILabel alloc] initWithFrame:CGRectMake(20, 10, 60, 60)];
    num.text = @"未上榜";
    num.textAlignment = NSTextAlignmentCenter;
    num.textColor = [UIColor whiteColor];
    num.font = [UIFont fontWithName:@"Helvetica-Bold" size:15.0];
    
    UIImageView *pic = [[UIImageView alloc] initWithFrame:CGRectMake(CGRectGetMaxX(num.frame)+10, num.frame.origin.y+5, 50, 50)];
    [pic sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"https://shipin66.oss-cn-beijing.aliyuncs.com/f5k3.png"]] placeholderImage:[UIImage imageNamed:@""]];
    
    UILabel *name = [[UILabel alloc] initWithFrame:CGRectMake(CGRectGetMaxX(pic.frame)+10, pic.frame.origin.y, (_window_width - (CGRectGetMaxX(pic.frame)+10))/2, 25)];
    name.text = @"iOS - 梁爽";
    name.textAlignment = NSTextAlignmentLeft;
    name.textColor = [UIColor whiteColor];
    name.font = [UIFont systemFontOfSize:15.0f];

    UIImageView *Grade = [[UIImageView alloc] initWithImage:[UIImage imageNamed:@"骑士"]];
    Grade.frame = CGRectMake(name.frame.origin.x-5, CGRectGetMaxY(name.frame), 50, 25);
    
    UILabel *time = [[UILabel alloc] initWithFrame:CGRectMake(_window_width -((_window_width - (CGRectGetMaxX(pic.frame)+10))/2+10), 0, (_window_width - (CGRectGetMaxX(pic.frame)+10))/2, bottomView.frame.size.height)];
    time.text = @"17:04";
    time.textAlignment = NSTextAlignmentRight;
    time.textColor = [UIColor whiteColor];
    time.font = [UIFont systemFontOfSize:15.0f];
    
    [bottomView addSubview:num];
    [bottomView addSubview:pic];
    [bottomView addSubview:name];
    [bottomView addSubview:Grade];
    [bottomView addSubview:time];
    [self rankload];
}

#pragma mark -点击切换榜单
-(void)clickSwitch:(UIButton *)btn {

    RecordButt.titleLabel.font = [UIFont systemFontOfSize:15.0f];
    [RecordButt setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    
    [btn setTitleColor:RGB_COLOR(@"#e9545e", 1) forState:UIControlStateNormal];
    btn.titleLabel.font = [UIFont fontWithName:@"Helvetica-Bold" size:19.0];
    
    RecordButt = btn;
    
    [UIView animateWithDuration:0.3 animations:^{
        
        self->labelX_red.frame = CGRectMake(btn.frame.origin.x+btn.frame.size.width/2-32.5, self->labelX_red.frame.origin.y, self->labelX_red.frame.size.width, self->labelX_red.frame.size.height);
    }];
}
-(void)rankload{
    [YBToolClass postNetworkWithUrl:@"live.LiveGifitRank" andParameter:nil success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        if (code==0) {
            [MBProgressHUD showSuccess:@"请求成功"];
        }else{
            [MBProgressHUD showError:msg];
        }
    } fail:^(NSError * _Nonnull err){
        [MBProgressHUD showError:@"请求失败"];
    }];
}
@end
