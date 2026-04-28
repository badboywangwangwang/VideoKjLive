//
//  LotteryView.m
//  happlylive
//
//  Created by mac on 2020/3/31.
//  Copyright © 2020 cat. All rights reserved.
//

#import "LotteryView.h"
#import "LotteryDetailsViewController.h"//投注详情
@implementation LotteryView
{
    ///记录按钮
    UIButton *RecordButt;
    ///红线滚动
    UILabel *labelX_red;
    
    UITableView *Tableview;
    UITableView *Tableview2;
    UITableView *Tableview3;
    UIScrollView * mainScorV;

    NSDictionary *dic;
    float CellHeight;
    NSString *status;
    NSDictionary *dicGame;
    NSMutableArray *mutArr;
    int index;
    NSArray * dataSout;
    NSString * djsTimeStr;
}

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        
        self.backgroundColor = [UIColor whiteColor];

        [self creatUI];
        [self record];
    }
    return self;
}
//遮罩显示菜单页面
+ (instancetype)showOnView:(UIView *)view WithFrame:(CGRect)frame {
    
    LotteryView *VC = [[LotteryView alloc]initWithFrame:frame];
    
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

     NSArray *arr = @[@"全部",@"未中奖",@"中奖"];
     for (int i = 0; i < arr.count; i ++) {
         
         UIButton *btn = [UIButton buttonWithType:UIButtonTypeCustom];
         btn.frame = CGRectMake(i*(_window_width/3), 0, _window_width/3, 60);
         [btn setTitle:arr[i] forState:UIControlStateNormal];
         btn.titleLabel.font = [UIFont systemFontOfSize:13.0f];
         [btn setTitleColor:RGB_COLOR(@"#999999", 1) forState:UIControlStateNormal];
         btn.tag = i;
         [btn addTarget:self action:@selector(clickSwitch:) forControlEvents:UIControlEventTouchUpInside];
         if (i == 0) {
             
             [btn setTitleColor:RGB_COLOR(@"#e9545e", 1) forState:UIControlStateNormal];
             btn.titleLabel.font = [UIFont fontWithName:@"Helvetica-Bold" size:17.0f];
             
             RecordButt = btn;
             
         }
       
         
         [self addSubview:btn];
     }
    
    labelX_red = [[UILabel alloc] initWithFrame:CGRectMake(RecordButt.frame.origin.x+RecordButt.frame.size.width/2-32.5, 58, 65, 2)];
    labelX_red.backgroundColor = RGB_COLOR(@"#e9545e", 1);
    //设置圆角
    labelX_red.layer.cornerRadius = 1;
     //将多余的部分切掉
    labelX_red.layer.masksToBounds = YES;
    
    [self addSubview:labelX_red];
    mainScorV = [[UIScrollView alloc]init];
    mainScorV.frame =CGRectMake(0, 62, _window_width*3, self.frame.size.height - 62);
    [self addSubview:mainScorV];
    [self tableView];
    [self tableView2];
    [self tableView3];

}
-(void)tableView{
    Tableview = [[UITableView alloc] initWithFrame:CGRectMake(0, 0, _window_width,mainScorV.height-ShowDiff) style:UITableViewStyleGrouped];
    Tableview.delegate = self;
    Tableview.dataSource = self;
    Tableview.tag = 101;
    Tableview.emptyDataSetSource = self;
    Tableview.emptyDataSetDelegate = self;
    //    Tableview.backgroundColor = BlueColor;
    ///处理tableview头部间距
    Tableview.tableHeaderView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, _window_width, 0.001)];
    ///处理tableview尾部间距
    Tableview.tableFooterView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, _window_width, 0.001)];
    //    分段的tableView去掉段头段位
    Tableview.sectionFooterHeight = 0.01;
    Tableview.sectionHeaderHeight = 0.01;
    Tableview.backgroundColor = [UIColor whiteColor];
    Tableview.mj_header = [MJRefreshNormalHeader headerWithRefreshingTarget:self refreshingAction:@selector(record)];
    ///去掉所有的分割线
    [mainScorV addSubview:Tableview];
}
-(void)tableView2{
    Tableview2 = [[UITableView alloc] initWithFrame:CGRectMake(_window_width, 0, _window_width, mainScorV.height-ShowDiff) style:UITableViewStyleGrouped];
    Tableview2.delegate = self;
    Tableview2.dataSource = self;
    Tableview2.tag = 102;
    Tableview2.emptyDataSetSource = self;
    Tableview2.emptyDataSetDelegate = self;
    //    Tableview.backgroundColor = BlueColor;
    ///处理tableview头部间距
    Tableview2.tableHeaderView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, _window_width, 0.001)];
    ///处理tableview尾部间距
    Tableview2.tableFooterView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, _window_width, 0.001)];
    //    分段的tableView去掉段头段位
    Tableview2.sectionFooterHeight = 0.01;
    Tableview2.sectionHeaderHeight = 0.01;
    Tableview2.backgroundColor = [UIColor whiteColor];
    Tableview2.mj_header = [MJRefreshNormalHeader headerWithRefreshingTarget:self refreshingAction:@selector(record)];
    ///去掉所有的分割线
    [mainScorV addSubview:Tableview2];
}
-(void)tableView3{
    Tableview3 = [[UITableView alloc] initWithFrame:CGRectMake(_window_width*2, 0, _window_width, mainScorV.height-ShowDiff) style:UITableViewStyleGrouped];
    Tableview3.tag = 103;
    Tableview3.delegate = self;
    Tableview3.dataSource = self;
    Tableview3.emptyDataSetSource = self;
    Tableview3.emptyDataSetDelegate = self;
    //    Tableview.backgroundColor = BlueColor;
    ///处理tableview头部间距
    Tableview3.tableHeaderView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, _window_width, 0.001)];
    ///处理tableview尾部间距
    Tableview3.tableFooterView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, _window_width, 0.001)];
    //    分段的tableView去掉段头段位
    Tableview3.sectionFooterHeight = 0.01;
    Tableview3.sectionHeaderHeight = 0.01;
    Tableview3.backgroundColor = [UIColor whiteColor];
    Tableview3.mj_header = [MJRefreshNormalHeader headerWithRefreshingTarget:self refreshingAction:@selector(record)];
    ///去掉所有的分割线
    [mainScorV addSubview:Tableview3];
}

-(void)setDJSTimeStr:(NSString *)djsStr{
    djsTimeStr = djsStr;
}
-(void)setGameNo:(NSString *)gameNO{
    [self record];
}
#pragma mark -点击切换榜单
-(void)clickSwitch:(UIButton *)btn {
  
    RecordButt.titleLabel.font = [UIFont systemFontOfSize:13.0f];
    [RecordButt setTitleColor:RGB_COLOR(@"#999999", 1) forState:UIControlStateNormal];
    [btn setTitleColor:RGB_COLOR(@"#e9545e", 1) forState:UIControlStateNormal];
    btn.titleLabel.font = [UIFont fontWithName:@"Helvetica-Bold" size:17.0f];
    RecordButt = btn;
    [UIView animateWithDuration:0.3 animations:^{
        self->labelX_red.frame = CGRectMake(btn.frame.origin.x+btn.frame.size.width/2-32.5, self->labelX_red.frame.origin.y, self->labelX_red.frame.size.width, self->labelX_red.frame.size.height);
        
    }];
    if (btn.tag == 0) {
        [mainScorV setContentOffset:CGPointMake(0, 0) animated:YES];
    }else if (btn.tag ==1){
        [mainScorV setContentOffset:CGPointMake(SCREEN_WIDTH, 0) animated:YES];
    }else if (btn.tag ==2){
        [mainScorV setContentOffset:CGPointMake(SCREEN_WIDTH*2, 0) animated:YES];
    }
    [self record];
}
-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    
    return 1;
}
-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
//    if (tableView.tag ==101) {
//        return 3;
//    }else if (tableView.tag == 102){
//        return 0;
//    }else if (tableView.tag == 103){
//        return 1;
//    }
    return dataSout.count;
}
- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    
    return CellHeight;
}
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    
    LotteryCell *cell = [LotteryCell cellWithtableView:tableView addIndexPath:indexPath];
    
//    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator; //显示最右边的箭头
    NSDictionary * celldic = dataSout[indexPath.row];
    [cell setModel:celldic];
    CellHeight = cell.cellHeight;
//    cell.cellStateBlock = ^{
//        cell.DjsTime.text = [NSString stringWithFormat:@"封盘:00:%@",self->djsTimeStr];
//        if ([self->djsTimeStr intValue]<10) {
//            cell.DjsTime.text = [NSString stringWithFormat:@"封盘:00:0%@",self->djsTimeStr];
//        }
//    };
    NSString * status = [celldic objectForKey:@"status"];
    if ([status intValue]==1) {
        cell.state.image = [UIImage imageNamed:@"game中奖"];
    }else if ([status intValue]==2){
        cell.state.image = [UIImage imageNamed:@"game未中奖"];
    }else{
        cell.DjsTime.font = [UIFont systemFontOfSize:9];
//        cell.DjsTime.text = [NSString stringWithFormat:@"封盘:00:%@",[[DJSTime sharedDJSTime]getDjsTimeStr]];
//        if ([self->djsTimeStr intValue]<10) {
//            cell.DjsTime.text = [NSString stringWithFormat:@"封盘:00:0%@",[[DJSTime sharedDJSTime]getDjsTimeStr]];
//        }
//    }
    
    [[DJSTime sharedDJSTime]CellDjsTimebeginState:^(NSInteger time) {
        cell.DjsTime.text = [NSString stringWithFormat:@"封盘:00:%@",[[DJSTime sharedDJSTime]getDjsTimeStr]];
        if ([self->djsTimeStr intValue]<10) {
            cell.DjsTime.text = [NSString stringWithFormat:@"封盘:00:0%@",[[DJSTime sharedDJSTime]getDjsTimeStr]];
        }
    } endState:^{
        cell.DjsTime.text =@"封盘中";
        
    }];
    }
    
    [cell addSubview:cell.time];
    [cell addSubview:cell.name];
    [cell addSubview:cell.amount];
    [cell addSubview:cell.money];
    [cell addSubview:cell.state];
    [cell addSubview:cell.DjsTime];
    return cell;
}
-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {

    [tableView deselectRowAtIndexPath:indexPath animated:NO];
    NSDictionary * dic = dataSout[indexPath.row];
    LotteryDetailsViewController * LdetaView = [[LotteryDetailsViewController alloc]init];
    LdetaView.modedic = dic;
     [[MXBADelegate sharedAppDelegate]pushViewController:LdetaView animated:YES];

}
-(void)record{
    dataSout = [[NSArray alloc]init];
    NSDictionary * param = [[NSDictionary alloc]init];
    if (RecordButt.tag ==0) {
        param = @{@"mobile":[Config getphoneNubmer],@"type":@"3"};//全部
//        [Tableview.mj_header beginRefreshing];
    }else if (RecordButt.tag == 1){
        param = @{@"mobile":[Config getphoneNubmer],@"type":@"2"};//不中
//        [Tableview2.mj_header beginRefreshing];
    }else if (RecordButt.tag ==2){
        param = @{@"mobile":[Config getphoneNubmer],@"type":@"1"};//中奖
//        [Tableview3.mj_header beginRefreshing];
    }
    [YBToolClass postH5NetworkWithUrl:@"Api/game/gethistory" andParameter:param success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        NSLog(@"获取投注记录结果 == %@",info);
        NSDictionary * dic = info;
        NSArray * infoArr = [dic objectForKey:@"info"];
        self->dataSout =  infoArr;
        [self->Tableview.mj_header endRefreshing];
        [self->Tableview2.mj_header endRefreshing];
        [self->Tableview3.mj_header endRefreshing];
        dispatch_async(dispatch_get_main_queue(), ^{
            if (self->RecordButt.tag ==0) {
                [self->Tableview reloadData];
            }else if (self->RecordButt.tag == 1){
                [self->Tableview2 reloadData];
            }else if (self->RecordButt.tag ==2){
                [self->Tableview3 reloadData];
           }
        });
    } fail:^{
        [self->Tableview.mj_header endRefreshing];
        [self->Tableview2.mj_header endRefreshing];
        [self->Tableview3.mj_header endRefreshing];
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
