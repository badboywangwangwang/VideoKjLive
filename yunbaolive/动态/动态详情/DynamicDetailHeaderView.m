//
//  DynamicDetailHeaderView.m
//  yunbaolive
//
//  Created by ybRRR on 2019/11/15.
//  Copyright © 2019 cat. All rights reserved.
//

#import "DynamicDetailHeaderView.h"
@implementation DynamicDetailHeaderView

-(instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        self.backgroundColor = UIColor.whiteColor;
        dtcell = [[[NSBundle mainBundle] loadNibNamed:@"userCenterDTCell" owner:nil options:nil] lastObject];
        dtcell.frame = CGRectMake(0, 0, self.width, self.height-35);
        dtcell.delegate = self;
        dtcell.fromStr = @"dtdetail";
        [self addSubview:dtcell];

        UIView *titleView = [[UIView alloc]initWithFrame:CGRectMake(0, dtcell.height-3, self.width, 25)];
        [self addSubview:titleView];
        
        UILabel*titleLb = [[UILabel alloc]initWithFrame:CGRectMake(12, 8, titleView.width, 15)];
        titleLb.backgroundColor = [UIColor whiteColor];
        titleLb.font = [UIFont systemFontOfSize:14];
        titleLb.text = @"全部评论";
        [titleView addSubview:titleLb];
    }
    return self;
}
-(void)setModelData:(userCenterDTModel *)model{
    dtcell.model = model;
}
-(void)updataComments:(NSString *)comments
{
    dtcell.model.comments = comments;
    [dtcell.commentNumsBtn setTitle:dtcell.model.comments forState:0];

}
-(void)deleteMyDt:(NSString *_Nullable)dtId{
    if (self.delDtEvent) {
        self.delDtEvent(dtId);
    }
}
-(void)isZanOrFollow:(BOOL)isBool
{
    [self.delegate dtHeaderReloadData:isBool];
}
@end
