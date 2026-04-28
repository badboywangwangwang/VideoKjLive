//
//  GameClassListCell.m
//  yunbaolive
//
//  Created by mac on 2020/7/24.
//  Copyright © 2020 cat. All rights reserved.
//

#import "GameClassListCell.h"

@implementation GameClassListCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        self.selectionStyle = UITableViewCellSelectionStyleNone;
    }
    return self;
}

- (void)awakeFromNib {
    [super awakeFromNib];
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];
    
    if (selected) {
        self.textLabel.textColor = normalColors;
        self.textLabel.font = [UIFont boldSystemFontOfSize:10];
        self.lineLab.hidden = NO;
        self.backgroundColor = [UIColor whiteColor];
    } else {
        self.textLabel.textColor = [UIColor blackColor];
        self.textLabel.font = [UIFont systemFontOfSize:10];
        self.lineLab.hidden = YES;
        self.backgroundColor = [UIColor clearColor];
    }
}
-(UILabel *)lineLab{
    if (!_lineLab) {
        _lineLab =[[UILabel alloc]initWithFrame:CGRectMake(3, 0, 3, self.height)];
        _lineLab.backgroundColor = normalColors;
           _lineLab.hidden = YES;
        [self addSubview:_lineLab];
    }
    return _lineLab;
}

//+ (NSString *)forCellWithReuseIdentifier {
//    return NSStringFromClass(SelectionCell.class);
//}


@end
