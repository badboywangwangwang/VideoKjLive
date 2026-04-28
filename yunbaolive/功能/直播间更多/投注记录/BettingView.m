//
//  BettingView.m
//  happlylive
//
//  Created by mac on 2020/3/31.
//  Copyright © 2020 cat. All rights reserved.
//

#import "BettingView.h"

@implementation BettingView
{
    UITableView *Tableview;
    float CellHeight;
    NSDictionary *recordDic;
    NSMutableArray *recordArr;
    int index;
    NSString * getcpcode;
    NSArray * dataSout;

}
- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        
        self.backgroundColor = [UIColor whiteColor];
        recordArr = [NSMutableArray array];
//        [self creatUI];
//        [self record];
        
    }
    return self;
}
//遮罩显示菜单页面
+ (instancetype)showOnView:(UIView *)view WithFrame:(CGRect)frame andCpCode:(NSString *)cpcode{
    
    BettingView *VC = [[BettingView alloc]initWithFrame:frame];
    
    VC.mask = [[UIView alloc] initWithFrame:CGRectMake(0, 0, _window_width, _window_height)];
    VC.mask.backgroundColor = [UIColor whiteColor];
    VC.mask.alpha = 0.1;
//    VC.CpCode = cpcode;
    
    [view addSubview:VC.mask];
    [view addSubview:VC];
    
    return VC;
}

-(void)setCpCode:(NSString *)CpCode{
    NSLog(@"setcpcode = %@",CpCode);
    getcpcode = CpCode;
    [self creatUI];
    [self record];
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

    Tableview = [[UITableView alloc] initWithFrame:CGRectMake(0, 0, _window_width, self.frame.size.height-ShowDiff) style:UITableViewStyleGrouped];
    Tableview.delegate = self;
    Tableview.dataSource = self;
//    Tableview.backgroundColor = BlueColor;
    ///处理tableview头部间距
    Tableview.tableHeaderView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, _window_width, 0.001)];
    ///处理tableview尾部间距
    Tableview.tableFooterView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, _window_width, 0.001)];
    //    分段的tableView去掉段头段位
    Tableview.sectionFooterHeight = 0.01;
    Tableview.sectionHeaderHeight = 0.01;
    Tableview.backgroundColor = [UIColor whiteColor];
    Tableview.scrollEnabled = YES;
    Tableview.emptyDataSetSource = self;
    Tableview.emptyDataSetDelegate = self;
    Tableview.mj_header = [MJRefreshNormalHeader headerWithRefreshingTarget:self refreshingAction:@selector(record)];
    [self addSubview:Tableview];
    
}
-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    
    return 1;
}
-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return dataSout.count;
}
- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    
    return 70;
}
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    
    BettingCell *cell = [BettingCell cellWithtableView:tableView addIndexPath:indexPath];
    
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    NSDictionary * dic = dataSout[indexPath.row];
    [cell setModel:dic andCpcode:getcpcode ForRowAtIndexPath:indexPath];
    return cell;
}
-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {

    [tableView deselectRowAtIndexPath:indexPath animated:NO];

}
-(void)record{
    dataSout = [[NSArray alloc]init];
//    [Tableview.mj_header beginRefreshing];
    NSLog(@"当前 copde == %@",getcpcode);
    [YBToolClass postH5NetworkWithUrl:@"Api/game/getkjrecord" andParameter:@{@"cpcode":getcpcode} success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        NSLog(@"获取投注记录 == %@",info);
        NSDictionary * postdic = info;
        NSArray * infoarr = [postdic objectForKey:@"info"];
        dataSout = infoarr;
        /**
         cpcode = yflhc;
         "end_time" = 1593610391;
         "game_no" = 202007010932;
         id = 745;
         "result_no" = "<null>";// 开奖号码
         */
         [Tableview.mj_header endRefreshing];
        dispatch_async(dispatch_get_main_queue(), ^{
            [self->Tableview reloadData];
        });
    } fail:^{
        
    }];
}
- (UIImage *)imageForEmptyDataSet:(UIScrollView *)scrollView
{
    return [UIImage imageNamed:@"暂无数据"];
}
- (NSAttributedString *)titleForEmptyDataSet:(UIScrollView *)scrollView
{
    NSString *text = @"暂无数据~";
    
    NSMutableParagraphStyle *paragraphStyle = [NSMutableParagraphStyle new];
    paragraphStyle.lineBreakMode = NSLineBreakByWordWrapping;
    paragraphStyle.alignment = NSTextAlignmentCenter;
    
    NSDictionary *attributes = @{NSFontAttributeName: [UIFont boldSystemFontOfSize:13.0],
                                 NSForegroundColorAttributeName: [UIColor colorWithRed:170/255.0 green:171/255.0 blue:179/255.0 alpha:1.0],
                                 NSParagraphStyleAttributeName: paragraphStyle};
    
    return [[NSMutableAttributedString alloc] initWithString:text attributes:attributes];
}
- (void)emptyDataSet:(UIScrollView *)scrollView didTapView:(UIView *)view
{
    [self record];
    NSLog(@"%s",__FUNCTION__);
}
@end


