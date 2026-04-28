//
//  SexGirlViewController.m
//  yunbaolive
//
//  Created by mac on 2020/6/17.
//  Copyright © 2020 cat. All rights reserved.
//

#import "SexGirlViewController.h"
#import "ZYTabBar.h"
#import "SexGirlCell.h"
#import "ShowDetailVC.h"
#import "YBImageView.h"
#import "otherUserMsgVC.h"
@interface SexGirlViewController ()<UITableViewDelegate,UITableViewDataSource,DZNEmptyDataSetSource,DZNEmptyDataSetDelegate>{
     CGFloat oldOffset;
}
@property (nonatomic,strong)UITableView * tableView;
@property (nonatomic,strong)NSMutableArray * dataSout;
@property (nonatomic,strong)UITextField * textField;
@property (nonatomic,strong)UIButton * scanBtn;
@end

@implementation SexGirlViewController
-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:YES];
   
}
- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    self.view.backgroundColor = [UIColor groupTableViewBackgroundColor];
//    [self CreateTopView];
    [self CreateUI];
//    [self postDatasout];
}
-(void)postDatasout{
    [YBToolClass postNetworkWithUrl:@"live.getAiruser" andParameter:@{} success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        if (code == 0) {
            NSArray * infoarr = info;
            NSMutableArray *nutableArray = [[NSMutableArray alloc]initWithArray:infoarr];
            int i = (int)[nutableArray count];
            while(--i > 0) {
                int j = rand() % (i+1);
                [nutableArray exchangeObjectAtIndex:i withObjectAtIndex:j];
            }
            self.dataSout =  nutableArray;
            [self.tableView.mj_header endRefreshing];
            dispatch_async(dispatch_get_main_queue(), ^{
                [self.tableView reloadData];
            });
        }
    } fail:^{
        
    }];
}
-(void)CreateTopView{
    UIView * topV = [[UIView alloc]init];
    topV.backgroundColor = [UIColor whiteColor];
    [self.view addSubview:topV];
    [topV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_offset(0);
        make.top.mas_offset(15+IS_IPHONE_NAV_H);
        make.right.mas_offset(0);
        make.height.mas_equalTo(44);
    }];
    UIButton * btn = [[UIButton alloc]init];
    [btn setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
    [btn setTitle:@"选择城市" forState:UIControlStateNormal];
    btn.titleLabel.font = [UIFont boldSystemFontOfSize:15];
    [btn setImage:[UIImage imageNamed:@"kjdw"] forState:UIControlStateNormal];
    [topV addSubview:btn];
    [btn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(0);
        make.top.mas_equalTo(12);
        make.bottom.mas_equalTo(-12);
        make.width.mas_equalTo(108);
    }];
    UILabel * line = [[UILabel alloc]init];
    [topV addSubview:line];
    line.backgroundColor = [UIColor lightGrayColor];
    [line mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(108);
        make.top.mas_equalTo(12);
        make.bottom.mas_equalTo(-12);
        make.width.mas_equalTo(1);
    }];
    self.textField = [[UITextField alloc]init];
    self.textField.placeholder = @" 请输入城市名";
    self.textField.font = [UIFont systemFontOfSize:14];
    self.textField.returnKeyType = UIReturnKeySearch;
    [topV addSubview:self.textField];
    [self.textField mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(112);
        make.top.mas_equalTo(12);
        make.bottom.mas_equalTo(-12);
        make.right.mas_equalTo(-80);
    }];

    
}
-(void)CreateUI{
//    self.tableView = [[UITableView alloc]initWithFrame:CGRectMake(0, 74+IS_IPHONE_NAV_H, Screen_width, SCREEN_HEIGHT-kHomeAreaHeight-50-74-IS_IPHONE_NAV_H) style:UITableViewStyleGrouped];
    self.tableView = [[UITableView alloc]initWithFrame:CGRectMake(0, IS_IPHONE_NAV_H, Screen_width, SCREEN_HEIGHT-kHomeAreaHeight-50-IS_IPHONE_NAV_H) style:UITableViewStyleGrouped];
    self.tableView.delegate = self;
    self.tableView.dataSource = self;
    self.tableView.emptyDataSetSource = self;
    self.tableView.emptyDataSetDelegate = self;
    UIView *view = [[UIView alloc]initWithFrame:CGRectMake(0, 0, self.view.frame.size.width, 0.001)];
    view.backgroundColor = [UIColor redColor];
    self.tableView.tableHeaderView = view;
    self.tableView.mj_header = [MJRefreshNormalHeader headerWithRefreshingTarget:self refreshingAction:@selector(postDatasout)];
    //进入刷新状态
    [self.tableView.mj_header beginRefreshing];
    self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    [self.view addSubview:self.tableView];
}
#pragma mark - Tableviewdelegate
-(NSInteger) numberOfSectionsInTableView:(UITableView *)tableView
{
    return self.dataSout.count;
//    return 4;
}

-(NSInteger) tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    self.tableView.sectionFooterHeight=0;
    self.tableView.sectionHeaderHeight=0;
    return 1;
}

-(UITableViewCell*) tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    NSString *ID =  [NSString stringWithFormat:@"SexGirlCell-%ld",(long)indexPath.section];
    SexGirlCell *cell = [tableView dequeueReusableCellWithIdentifier:ID];
    if (cell == nil) {
        cell = [[[NSBundle mainBundle]loadNibNamed:@"SexGirlCell" owner:nil options:nil] firstObject];
    }
    NSDictionary * dic = self.dataSout[indexPath.section];
    [cell setdataDic:dic];
    cell.btnClick = ^{
       //点击btn
        NSDictionary * dic = self.dataSout[indexPath.section];
        NSString * liveID = [dic objectForKey:@"id"];
        NSString * wxcode = [dic objectForKey:@"wxcode"];
        [self getLIveuserWxCode:liveID andwxcode:wxcode];
    };
    cell.imgClick = ^{
        NSDictionary * dic = self.dataSout[indexPath.section];
        NSArray * imgAarr = [NSArray arrayWithObject:[dic objectForKey:@"thumb"]];
        YBImageView *imgView = [[YBImageView alloc] initWithImageArray:imgAarr andIndex:0 andMine:NO andBlock:^(NSArray * _Nonnull array) {
        }];
        [[UIApplication sharedApplication].keyWindow addSubview:imgView];
    };
    cell.videoClick = ^{
        NSDictionary * dic = self.dataSout[indexPath.section];
        ShowDetailVC *detail = [[ShowDetailVC alloc]init];
        detail.fromStr = @"trendlist";
        detail.videoPath =[dic objectForKey:@"video"];
        detail.deleteEvent = ^(NSString *type) {
        };
        [[MXBADelegate sharedAppDelegate]pushViewController:detail animated:NO];
    };
    cell.iconClick = ^{
        NSDictionary * dic = self.dataSout[indexPath.section];
        NSString * liveID = [dic objectForKey:@"id"];
        otherUserMsgVC  *person = [[otherUserMsgVC alloc]init];
        person.userID = liveID;
        [[MXBADelegate sharedAppDelegate]pushViewController:person animated:YES];
    };
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    return cell;
}

-(void)getLIveuserWxCode:(NSString *)liveUId andwxcode:(NSString * )wxcode{
    NSDictionary * param = @{@"liveuid":liveUId,@"uid":[Config getOwnID]};
       [YBToolClass postNetworkWithUrl:@"live.getWxcode" andParameter:param success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
           if (code == 0) {
               DLog(@"获取主播微信号 == %@",info);
               NSArray * dicarr = info;
               NSDictionary * dic = [dicarr firstObject];
               NSString * wxCode = [dic objectForKey:@"wxcode"];
               UIView * view = [[UIView alloc]initWithFrame:CGRectMake(LEEAlert.getAlertWindow.frame.origin.x, 0, LEEAlert.getAlertWindow.width, 50)];
               view.backgroundColor = [UIColor whiteColor];
               UILabel * lab = [[UILabel alloc]initWithFrame:view.frame];
               [view addSubview:lab];
               lab.textAlignment = NSTextAlignmentCenter;
               lab.text =[NSString stringWithFormat:@"微信号：%@",wxCode];
               [LEEAlert alert].config
               .LeeTitle(@"查看微信")
               .LeeCustomView(view)
               .LeeAction(@"复制", ^{
                   UIPasteboard *pasteboard = [UIPasteboard generalPasteboard];
                   NSArray * strArr = [lab.text componentsSeparatedByString:@"微信号："];
                   [pasteboard setString:[NSString stringWithFormat:@"%@",[strArr lastObject]]];
                   [MBProgressHUD  showSuccess:@"已复制"];
               })
               .LeeShow();
           }else{
               [self reloadViewDatasoutwithUid:liveUId andwxcode:wxcode];
           }
       } fail:^{
           
       }];
}
-(void)reloadViewDatasoutwithUid:(NSString *)uid andwxcode:(NSString *)wxcode{
    [YBToolClass postNetworkWithUrl:@"luck.getluckinfo" andParameter:@{@"liveuid":uid} success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        DLog(@"获取获取主播空降任务 = %@",info);
         NSDictionary * dic = info;
        NSArray * ddc = [dic objectForKey:@"0"];
        NSDictionary * ddcdic = [ddc firstObject];
        NSString * jpnum = [ddcdic objectForKey:@"jp_num"];
       [LEEAlert alert].config
       .LeeTitle([NSString stringWithFormat:@"你需要支付%@机票",jpnum])
       .LeeDestructiveAction(@"取消", ^{
           
       })
       .LeeAction(@"确认", ^{
           [self paymoneyGetLiveWxCode:uid andwxcode:wxcode];
       })
       .LeeShow();
     
    } fail:^{
        
    }];
}
-(void)paymoneyGetLiveWxCode:(NSString *)liveUId andwxcode:(NSString *)wxcode{
    NSDictionary * param = @{@"liveuid":liveUId,@"uid":[Config getOwnID],@"wxcode":wxcode};
    [YBToolClass postNetworkWithUrl:@"live.payforwx" andParameter:param success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
              if (code == 0) {
                  DLog(@"获取主播微信号 == %@",info);
                  NSArray * dicarr = info;
                  NSDictionary * dic = [dicarr firstObject];
                  NSString * wxCode = [dic objectForKey:@"wxcode"];
                  if (wxCode.length<1 || SCPNullString(wxcode)) {
                      [LEEAlert alert].config
                       .LeeTitle(@"此用户未通过微信认证")
                       .LeeAction(@"确定", ^{
                       })
                       .LeeShow();
                  }else{
                      UIView * view = [[UIView alloc]initWithFrame:CGRectMake(LEEAlert.getAlertWindow.frame.origin.x, 0, LEEAlert.getAlertWindow.width, 50)];
                      view.backgroundColor = [UIColor whiteColor];
                      UILabel * lab = [[UILabel alloc]initWithFrame:view.frame];
                      [view addSubview:lab];
                      lab.textAlignment = NSTextAlignmentCenter;
                      lab.text =[NSString stringWithFormat:@"微信号：%@",wxCode];
                      [LEEAlert alert].config
                      .LeeTitle(@"查看微信")
                      .LeeCustomView(view)
                      .LeeAction(@"复制", ^{
                          UIPasteboard *pasteboard = [UIPasteboard generalPasteboard];
                          NSArray * strArr = [lab.text componentsSeparatedByString:@"微信号："];
                          [pasteboard setString:[NSString stringWithFormat:@"%@",[strArr lastObject]]];
                          [MBProgressHUD  showSuccess:@"已复制"];
                      })
                      .LeeShow();
                  }
              }else{
                  [MBProgressHUD showError:msg];
                  
              }
          } fail:^{
              
          }];
    [MBProgressHUD hideHUD];
    
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath{
    return 295;
}

-(void) tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    DLog(@"tablview 点击时间");
}

#pragma mark ================ socrollview代理 ===============
- (void)scrollViewWillBeginDragging:(UIScrollView *)scrollView {
    oldOffset = scrollView.contentOffset.y;
}
- (void)scrollViewDidScroll:(UIScrollView *)scrollView{
    if (scrollView.contentOffset.y > oldOffset) {
        if (scrollView.contentOffset.y > 0) {
            _pageView.hidden = YES;
            [self hideTabBar];
            
            [self.tableView setFrame:CGRectMake(0, 0, Screen_width, SCREEN_HEIGHT)];
        }
    }else{
        _pageView.hidden = NO;
        [self showTabBar];
        [self.tableView setFrame:CGRectMake(0, IS_IPHONE_NAV_H, Screen_width, SCREEN_HEIGHT-kHomeAreaHeight-50-IS_IPHONE_NAV_H)];
    }
}
- (void)scrollViewDidEndDecelerating:(UIScrollView *)scrollView {
    DLog(@"%f",oldOffset);
}
#pragma mark ================ 隐藏和显示tabbar ===============
- (void)hideTabBar {
    if (self.tabBarController.tabBar.hidden == YES) {
        return;
    }
    self.tabBarController.tabBar.hidden = YES;
    ZYTabBar *tabbar = (ZYTabBar *)self.tabBarController.tabBar;
    tabbar.plusBtn.hidden = YES;
}
- (void)showTabBar{
    if (self.tabBarController.tabBar.hidden == NO)
    {
        return;
    }
    self.tabBarController.tabBar.hidden = NO;
    ZYTabBar *tabbar = (ZYTabBar *)self.tabBarController.tabBar;
    tabbar.plusBtn.hidden = NO;
    
}
-(NSMutableArray *)dataSout{
    if (!_dataSout||_dataSout==nil) {
        _dataSout = [[NSMutableArray alloc]init];
    }
    return _dataSout;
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
    [self.tableView.mj_header beginRefreshing];
    [self postDatasout];
    NSLog(@"%s",__FUNCTION__);
}




/*
#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
*/

@end
