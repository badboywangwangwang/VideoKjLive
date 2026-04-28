//
//  begViewCell.m
//  happlylive
//
//  Created by mac on 2020/4/28.
//  Copyright © 2020 cat. All rights reserved.
//

#import "begViewCell.h"

@implementation begViewCell


-(UILabel *)cellLb{
    if (_cellLb==nil) {
       _cellLb = [[UILabel alloc]initWithFrame:CGRectMake(0, 0, SCREEN_WIDTH, 44)];
                _cellLb.text = @"一分六合彩距离202004280966期    封盘：封盘中";
         _cellLb.font = SYS_Font(13);
         _cellLb.textAlignment = NSTextAlignmentCenter;
         _cellLb.textColor = [UIColor grayColor];

        [self addSubview:_cellLb];
    }
    return _cellLb;
}
-(UILabel *)begLb{
    if (_begLb==nil) {
        _begLb = [[UILabel alloc]initWithFrame:CGRectMake(10, 5, 250, 30)];
        _begLb.textColor = [UIColor redColor];
        _begLb.font = SYS_Font(17);
        [self addSubview:_begLb];

    }
    return _begLb;
}
-(UILabel *)typeBeg{
    if (!_typeBeg) {
        _typeBeg = [[UILabel alloc]initWithFrame:CGRectMake(10, 30, 150, 20)];
        
                    _typeBeg.text = [NSString stringWithFormat:@"一分六合彩"];
             
                  _typeBeg.font = SYS_Font(12);
                  _typeBeg.textColor = [UIColor grayColor];
         [self addSubview:_typeBeg];
    }
    return _typeBeg;
}
-(UILabel *)numBeg{
    if (!_numBeg) {
                      _numBeg = [UILabel new];
            [self.contentView addSubview:_numBeg];
        _numBeg.sd_layout
            .leftSpaceToView(_typeBeg, 2)
            .topSpaceToView(self.contentView, 30)
            .widthIs(100)
            .heightIs(30);
            _numBeg.text = @"1注1倍";
            _numBeg.textColor = [UIColor grayColor];
            _numBeg.font = SYS_Font(12);

    }
    return _numBeg;
}
-(UILabel *)begmoneyLb{
    if (!_begmoneyLb) {
        _begmoneyLb = [[UILabel alloc]init];
            [self.contentView addSubview:_begmoneyLb];
        _begmoneyLb.sd_layout
            .leftSpaceToView(_numBeg, 80)
            .topSpaceToView(self.contentView, 30)
            .widthIs(80)
            .heightIs(30);
          _begmoneyLb.text = @"";
                   _begmoneyLb.textColor = [UIColor redColor];
                   _begmoneyLb.font = SYS_Font(12);

    }
    return _begmoneyLb;
}
-(UIButton *)deletimg{
    
    if (!_deletimg) {
            _deletimg = [[UIButton alloc]initWithFrame:CGRectMake(SCREEN_WIDTH-40, 10, 40, 40)];
            [_deletimg setImage:MTGetImage(@"delete.png") forState:0];
                     _deletimg.userInteractionEnabled = YES;
            [_deletimg addTarget:self action:@selector(delete) forControlEvents:UIControlEventTouchUpInside];
        [self.contentView addSubview:_deletimg];

    }
    return _deletimg;
}
-(void)setModel:(NSDictionary *)model {
    self.begLb.text = @"";
    self.begmoneyLb.text = @"20";
    [self.deletimg setImage:MTGetImage(@"delete.png") forState:0];
    [self.deletimg setBackgroundImage:MTGetImage(@"delte.png") forState:0];
    self.numBeg.text = @"1注1倍";
    self.typeBeg.text = @"一分六合彩";
}
- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

}

@end
