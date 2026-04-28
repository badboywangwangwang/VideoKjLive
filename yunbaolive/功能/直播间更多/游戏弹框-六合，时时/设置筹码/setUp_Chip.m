//
//  setUp_Chip.m
//  happlylive
//
//  Created by mac on 2020/3/31.
//  Copyright © 2020 cat. All rights reserved.
//

#import "setUp_Chip.h"
#import "WMZAlert.h"
@implementation setUp_Chip

-(instancetype)initWithFrame:(CGRect)frame{
    self = [super initWithFrame:frame];
    if (self) {
        self.ValueArr = [[NSArray alloc]init];
        self.ValueArr = @[@"筹码2",@"筹码5",@"筹码10",@"筹码50",@"筹码100",@"筹码200",@"筹码500",@"筹码自定义"];
        self.backgroundColor = RGB_COLOR(@"#000000", 1);
        self.mask = [[UIView alloc] initWithFrame:CGRectMake(0, 0, _window_width, _window_height)];
        self.mask.backgroundColor = [UIColor whiteColor];
        self.mask.alpha = 0.5;
       
        [self creatUI];
    }
    return self;
}
//移除遮罩和本身
-(void)removeSelfMaskView {
    [self removeFromSuperview];
}

-(void)creatUI {
    UILabel *title = [[UILabel alloc] initWithFrame:CGRectMake(10, 10, 100, 40)];
    title.text = @"设置筹码";
    title.textAlignment = NSTextAlignmentLeft;
    title.textColor = [UIColor whiteColor];
    title.font = [UIFont systemFontOfSize:15.0f];
    //添加底部按钮
    UIButton *_returnCancle = [UIButton buttonWithType:UIButtonTypeCustom];
    _returnCancle.frame = CGRectMake(_window_width - 80, 10, 70, 40);
    [_returnCancle setImage:[UIImage imageNamed:@"live_关闭"] forState:UIControlStateNormal];//直播间观众—关闭
    _returnCancle.backgroundColor = [UIColor clearColor];
    [_returnCancle addTarget:self action:@selector(removeSelfMaskView) forControlEvents:UIControlEventTouchUpInside];
    
    UILabel *labelX = [[UILabel alloc] initWithFrame:CGRectMake(0, CGRectGetMaxY(title.frame)+10, _window_width, 1)];
    labelX.backgroundColor = RGB_COLOR(@"#333333", 1);
    NSArray *arr = self.ValueArr; //@[@"筹码2",@"筹码5",@"筹码10",@"筹码50",@"筹码100",@"筹码200",@"筹码500",@"筹码自定义"];
    for (int i = 0; i < arr.count; i ++) {
        int row = i/4;
        int col = i%4;
      _chip = [UIButton buttonWithType:UIButtonTypeCustom];
        _chip.tag = 100+i;
        _chip.frame = CGRectMake(40+col*((_window_width-140)/4+20), CGRectGetMaxY(labelX.frame)+20+row*((_window_width-140)/4+30), (_window_width-140)/4, (_window_width-140)/4);
        [_chip addTarget:self action:@selector(clickSelectChip:) forControlEvents:UIControlEventTouchUpInside];
//        [_chip setImage:[UIImage imageNamed:arr[i]] forState:UIControlStateNormal];
        [_chip setBackgroundImage:[UIImage imageNamed:arr[i]] forState:UIControlStateNormal];
        if (i == 0) {
            _current = [[UILabel alloc] initWithFrame:CGRectMake(_chip.frame.origin.x-20, CGRectGetMaxY(_chip.frame), _chip.frame.size.width+40, 20)];
              _current.text = @"当前筹码";
              _current.textAlignment = NSTextAlignmentCenter;
              _current.textColor = [UIColor whiteColor];
              _current.font = [UIFont systemFontOfSize:12.0f];
            [self addSubview:_current];
        }else if (i == 7) {
            [_chip addTarget:self action:@selector(changeChip) forControlEvents:UIControlEventTouchUpInside];
            UILabel *current = [[UILabel alloc] initWithFrame:CGRectMake(_chip.frame.origin.x-20, CGRectGetMaxY(_chip.frame), _chip.frame.size.width+40, 20)];
            current.text = @"设置筹码";
            current.textAlignment = NSTextAlignmentCenter;
            current.textColor = RGB_COLOR(@"#ebbb4c", 1);
            current.font = [UIFont systemFontOfSize:12.0f];
//            [self addSubview:current];
            [_chip setTitle:@"自定义" forState:0];
            [_chip setTitleColor:RGB(115, 114, 113) forState:0];
            _chip.titleLabel.font = [UIFont systemFontOfSize:5 weight:UIFontWeightHeavy];
            _chip.titleLabel.textAlignment = NSTextAlignmentCenter;
            _chip.userInteractionEnabled=YES;
//             _chip.titleEdgeInsets = UIEdgeInsetsMake(0, -70, 0, 0);
        }
        [self addSubview:_chip];
    }
    UIButton *Determine = [UIButton buttonWithType:UIButtonTypeCustom];
    Determine.frame = CGRectMake(_window_width/2/2, CGRectGetMaxY(_chip.frame)+30, _window_width/2, 50);
    [Determine setTitle:@"确定" forState:UIControlStateNormal];
    [Determine addTarget:self action:@selector(ensure) forControlEvents:UIControlEventTouchUpInside];
   
    Determine.titleLabel.font = [UIFont systemFontOfSize:15.0f];
    Determine.backgroundColor = RGB_COLOR(@"#e9545e", 1);
    //设置圆角
    Determine.layer.cornerRadius = 25;
     //将多余的部分切掉
    Determine.layer.masksToBounds = YES;
    [self addSubview:title];
    [self addSubview:_returnCancle];
    [self addSubview:labelX];
    [self addSubview:Determine];
}
-(void)ensure{
    NSDictionary * dic =@{@"tag":[NSString stringWithFormat:@"%ld",(long)_selectChip.tag],@"title":_selectChip.titleLabel.text?:@"0"};
    NSLog(@"设置筹码选择的筹码== %@",dic);
    NSUserDefaults *userDefaults = [NSUserDefaults standardUserDefaults];
    [userDefaults setObject:dic forKey:@"choumaDic"];
    [userDefaults synchronize];
    if (self.selecBlock) {
        self.selecBlock(dic);
    }
     [self removeFromSuperview];
   
}

-(void)clickSelectChip:(UIButton*)btn{
     btn.layer.borderWidth = 2;
    _selectChip.backgroundColor = [UIColor clearColor];
    _selectChip.layer.borderColor = [UIColor clearColor].CGColor;
    btn.layer.borderColor = [UIColor yellowColor].CGColor;
    _selectChip = btn;
    _current.frame = CGRectMake(_selectChip.frame.origin.x-20, CGRectGetMaxY(_selectChip.frame), _selectChip.frame.size.width+40, 20);
    [self addSubview:_current];
}
-(void)changeChip{
    
    [[WMZAlert shareInstance]showAlertWithType:AlertTypeWrite headTitle:@"输入自定义筹码" textTitle:@"自定义范围：1～10000" leftHandle:^(id anyID) {
        NSLog(@"%@",anyID);
        
    } rightHandle:^(NSString *anyID) {
        NSLog(@"%@",anyID);
//        self->_chipLb.text = anyID;
        [self->_chip setTitle:anyID forState:0];
        

    }];
       

}
@end

