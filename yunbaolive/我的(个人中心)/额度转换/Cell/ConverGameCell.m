//
//  ConverGameCell.m
//  yunbaolive
//
//  Created by mac on 2020/7/29.
//  Copyright © 2020 cat. All rights reserved.
//

#import "ConverGameCell.h"

@implementation ConverGameCell

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
   
    self.zhunru.layer.masksToBounds = YES;
    self.zhunru.layer.cornerRadius = 15;
    self.zhunchu.layer.masksToBounds = YES;
    self.zhunchu.layer.cornerRadius = 15;
    [self.zhunchu setBackgroundColor:[UIColor lightGrayColor]];
    [self.zhunru setBackgroundColor:[UIColor lightGrayColor]];
    [self.zhunchu setAdjustsImageWhenHighlighted:NO];
    [self.zhunru setAdjustsImageWhenHighlighted:NO];
    [self.moneyBtn setImage:[UIImage imageNamed:@"game转换 (2)"] forState:UIControlStateNormal];
    [self.moneyBtn setTitle:@"0.0" forState:UIControlStateNormal];
    [self.moneyBtn layoutButtonWithImageStyle:ZJButtonImageStyleRight imageTitleToSpace:15];
    self.bjImg.layer.masksToBounds = NO;
    // 阴影颜色
    self.bjImg.layer.shadowColor = [UIColor lightGrayColor].CGColor;
    // 阴影偏移，默认(0, -3)
    self.bjImg.layer.shadowOffset = CGSizeMake(0,0);
    // 阴影透明度，默认0
    self.bjImg.layer.shadowOpacity = 0.5;
    // 阴影半径，默认3
    self.bjImg.layer.shadowRadius = 5;
}
-(instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
       if(self)
       {
          
       }
    return self;
}

-(void)setCellModel:(NSDictionary *)Model WithIndexPath:(NSIndexPath *)indexPath WithUserbalance:(NSString *)userbalance andBool:(BOOL)ison{
    self.usermoney = userbalance;
    self.modelDic = Model;
    if (indexPath.row%3==0) {
         self.bjImg.image = [UIImage imageNamed:@"gamechange1"];
    }else if (indexPath.row%3==1){
        self.bjImg.image = [UIImage imageNamed:@"gamechange2"];
    }else if (indexPath.row%3==2){
        self.bjImg.image = [UIImage imageNamed:@"gamechange3"];
    }
    NSString * balance = [NSString stringWithFormat:@"%@",[Model objectForKey:@"balance"]];
    NSString * plat_type = [NSString stringWithFormat:@"%@",[Model objectForKey:@"plat_type"]];
    self.icon.image = [UIImage imageNamed:plat_type];
    [self.moneyBtn setTitle:balance forState:UIControlStateNormal];
    self.Name.text = [NSString gameNameChange:plat_type.uppercaseString];
    
    if ([userbalance floatValue]>0 && ison!=YES ) {
        [self.zhunru setBackgroundColor:normalColors];
        [self.zhunru setAdjustsImageWhenHighlighted:YES];
        self.zhunru.userInteractionEnabled = YES;
    }else{
        [self.zhunru setBackgroundColor:[UIColor lightGrayColor]];
        [self.zhunru setAdjustsImageWhenHighlighted:NO];
        self.zhunru.userInteractionEnabled = NO;
    }
    if ([balance floatValue]>0) {
        [self.zhunchu setBackgroundColor:normalColors];
        [self.zhunchu setAdjustsImageWhenHighlighted:YES];
        self.zhunchu.userInteractionEnabled = YES;
    }else{
        [self.zhunchu setBackgroundColor:[UIColor lightGrayColor]];
        [self.zhunchu setAdjustsImageWhenHighlighted:NO];
        self.zhunchu.userInteractionEnabled = NO;
    }
    [self.moneyBtn layoutButtonWithImageStyle:ZJButtonImageStyleRight imageTitleToSpace:10];
}

- (IBAction)chu:(id)sender {
     [LEEAlert alert].config
        .LeeMaxWidth(Screen_width-100)
        .LeeTitle(@"转出")
        .LeeAddCustomView(^(LEECustomView *custom) {
            // 设置视图对象
           UIView * contentView = [[UIView alloc]init];
           contentView.frame = CGRectMake(0, 0, Screen_width-100, 50);
            self.textfield = [[UITextField alloc]init];
    //           textfield.backgroundColor = [UIColor orangeColor];
           self.textfield.frame = CGRectMake(10, 0, contentView.width-160, 50);
           self.textfield.placeholder =@"请输入转出金额";
           self.textfield.keyboardType = UIKeyboardTypeNumberPad;
           [contentView addSubview:self.textfield];
           UILabel * line = [[UILabel alloc]initWithFrame:CGRectMake(contentView.width-148.5, 5, 0.5, 40)];
           line.backgroundColor = [UIColor grayColor];
           [contentView addSubview:line];
           UIButton * btn = [[UIButton alloc]initWithFrame:CGRectMake(contentView.width-130, 5, 85, 40)];
           btn.layer.masksToBounds = YES;
           btn.layer.cornerRadius = 20;
           [btn setBackgroundColor:[UIColor redColor]];
           [btn setTitle:@"全部转出" forState:UIControlStateNormal];
            [btn addTarget:self action:@selector(allzhuanchu) forControlEvents:UIControlEventTouchUpInside];
            btn.titleLabel.font = [UIFont systemFontOfSize:14];
           [btn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
           [contentView addSubview:btn];
            custom.view = contentView;
            custom.positionType = LEECustomViewPositionTypeLeft;
            custom.isAutoWidth = YES;
        })
        .LeeCancelAction(@"取消", ^{
        })
    .LeeAction(@"确认", ^{
        if (self.textfield.text.length>0) {
            if ([self.textfield.text doubleValue]>[self.usermoney doubleValue]) {
                [MBProgressHUD showError:@"请核对金额！"];
            }else{
                if ([self.textfield.text floatValue]<1) {
                    [MBProgressHUD showError:@"余额不足1元，无法转出！"];
                    return;
                }else{
                    if (self.zhuanchubtn) {
                        self.zhuanchubtn(self.modelDic, self.textfield.text);
                    }
                }
            }
        }else{
             [LEEAlert alert].config
              .LeeTitle(@"请输入转出金额")
             .LeeAction(@"确定", ^{

             })
             .LeeShow();
        }
        
    })
    
        .LeeShow();
}
-(void)allzhuanchu{
    NSString * balance = [NSString stringWithFormat:@"%@",[self.modelDic objectForKey:@"balance"]];
    self.textfield.text = balance;
}

- (IBAction)ru:(id)sender {
    
     [LEEAlert alert].config
    .LeeMaxWidth(Screen_width-100)
    .LeeTitle(@"转入")
    .LeeAddCustomView(^(LEECustomView *custom) {
        // 设置视图对象
       UIView * contentView = [[UIView alloc]init];
       contentView.frame = CGRectMake(0, 0, Screen_width-100, 50);
        self.textfield = [[UITextField alloc]init];
//           textfield.backgroundColor = [UIColor orangeColor];
       self.textfield.frame = CGRectMake(10, 0, contentView.width-160, 50);
       self.textfield.placeholder =@"请输入转入金额";
       self.textfield.keyboardType = UIKeyboardTypeNumberPad;
       [contentView addSubview:self.textfield];
       UILabel * line = [[UILabel alloc]initWithFrame:CGRectMake(contentView.width-148.5, 5, 0.5, 40)];
       line.backgroundColor = [UIColor grayColor];
       [contentView addSubview:line];
       UIButton * btn = [[UIButton alloc]initWithFrame:CGRectMake(contentView.width-130, 5, 85, 40)];
       btn.layer.masksToBounds = YES;
       btn.layer.cornerRadius = 20;
       [btn setBackgroundColor:[UIColor redColor]];
       [btn setTitle:@"全部转入" forState:UIControlStateNormal];
        [btn addTarget:self action:@selector(allzhuanru) forControlEvents:UIControlEventTouchUpInside];
        btn.titleLabel.font = [UIFont systemFontOfSize:14];
       [btn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
       [contentView addSubview:btn];
        custom.view = contentView;
        custom.positionType = LEECustomViewPositionTypeLeft;
        custom.isAutoWidth = YES;
    })
    .LeeCancelAction(@"取消", ^{
    })
    .LeeAction(@"确认", ^{
        if (self.textfield.text.length>0) {
            if ([self.textfield.text doubleValue]>[self.usermoney doubleValue]) {
                [MBProgressHUD showError:@"请核对金额！"];
            }else{
                if ([self.textfield.text floatValue]<1) {
                    [MBProgressHUD showError:@"额度不足1元，无法转入！"];
                    return;
                }else{
                    if (self.zhuanrubtn) {
                        self.zhuanrubtn(self.modelDic, self.textfield.text);
                    }
                }
                
            }
        }else{
            [LEEAlert alert].config
             .LeeTitle(@"请输入转入金额")
            .LeeAction(@"确定", ^{

            })
            .LeeShow();
        }
        
        
    })
    .LeeShow();
}
- (IBAction)reloadMoney:(id)sender {
    if (self.reloadModebtn) {
        self.reloadModebtn(self.modelDic);
    }
}

-(void)allzhuanru{
    self.textfield.text = self.usermoney;
}




- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}
- (NSString *)noRepeatRandomArrayWithMinNum:(NSInteger)min maxNum:(NSInteger )max count:(NSInteger)count{
    
    NSMutableSet *set = [NSMutableSet setWithCapacity:count];
    while (set.count < count) {
        NSInteger value = arc4random() % (max-min+1) + min;
        [set addObject:[NSNumber numberWithInteger:value]];
    }
    NSArray * arr = set.allObjects;
    NSString * str = [NSString stringWithFormat:@"%@",[arr firstObject]];
    return str;
}
@end
