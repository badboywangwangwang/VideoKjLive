//
//  RankVC.m
//  yunbaolive
//
//  Created by YunBao on 2018/2/1.
//  Copyright © 2018年 cat. All rights reserved.
//

#import "RankVC.h"
#import "ZYTabBar.h"
#import "RankModel.h"
#import "RankCell.h"
#import "otherUserMsgVC.h"

@interface RankVC ()<UITableViewDelegate,UITableViewDataSource> {
    UISegmentedControl *segment1;    //收益榜、消费榜榜
    UILabel *line1;                  //收益榜下划线
    UILabel *line2;                  //消费榜榜下划线
    UILabel * line3;
    int paging;
    NSArray *oneArr;                  //收益-消费
    NSArray *twoArr;                  //日-周-月-总
    NSMutableArray *btnArray;        //日-周-月-总 按钮数组
    int selectTypeIndex;
    UIImageView  *navi;
    YBNoWordView *noNetwork;
    CGFloat oldOffset;
}
@property (nonatomic,strong) UITableView *tableView;
//@property (nonatomic,strong) NSArray *models;
@property (nonatomic,strong) NSMutableArray *dataArray;

@end

@implementation RankVC

-(void)pullData {
    if (segment1.selectedSegmentIndex ==2) {
        NSDictionary * param = @{@"param":twoArr[selectTypeIndex]};
        [YBToolClass postH5NetworkWithUrl:@"api/gamecenter/richlist" andParameter:param success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
            NSLog(@"富豪榜info = %@",info);
            NSDictionary * infodic = info;
            NSString * codestr = [infodic objectForKey:@"code"];
            if ([codestr intValue]==0) {
                NSArray *infoA = [infodic valueForKey:@"info"];
                  if (paging == 1) {
                      [_dataArray removeAllObjects];
                  }
                  [_dataArray addObjectsFromArray:infoA];
                  if (infoA.count <=10) {
                      [_tableView.mj_footer endRefreshingWithNoMoreData];
                  }
                  [self.tableView reloadData];
                  if (paging == 1) {
                      [self resetTableHeaderView];
                  }
            }else{
                 [MBProgressHUD showError:msg];
            }
        } fail:^{
            
        }];
    }else{
        NSString *postUrl =oneArr[segment1.selectedSegmentIndex];
           NSDictionary *postDic = @{@"uid":[Config getOwnID],
                                     @"type":twoArr[selectTypeIndex],
                                     @"p":@(paging)
                                     };
           postUrl = [purl stringByAppendingFormat:@"?service=%@",postUrl];
           [YBNetworking postWithUrl:postUrl Dic:postDic Suc:^(NSDictionary *data, NSString *code, NSString *msg) {
               [_tableView.mj_header endRefreshing];
               [_tableView.mj_footer endRefreshing];
               noNetwork.hidden = YES;
               _tableView.hidden = NO;
               if ([code isEqual:@"0"]) {
                   NSArray *infoA = [data valueForKey:@"info"];
                   if (paging == 1) {
                       [_dataArray removeAllObjects];
                   }
                   [_dataArray addObjectsFromArray:infoA];
                   if (infoA.count <=10) {
                       [_tableView.mj_footer endRefreshingWithNoMoreData];
                   }
                   [self.tableView reloadData];
                   if (paging == 1) {
                       [self resetTableHeaderView];
                   }
               }else {
                   [MBProgressHUD showError:msg];
               }
           } Fail:^(id fail) {
               [_tableView.mj_header endRefreshing];
               [_tableView.mj_footer endRefreshing];
               if (_dataArray.count == 0) {
                   noNetwork.hidden = NO;
                   _tableView.hidden = YES;
               }
               [MBProgressHUD showError:@"网络请求失败"];
           }];
    }
}



-(void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self pullData];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.navigationController.interactivePopGestureRecognizer.delegate = nil;
    self.navigationController.navigationBarHidden = YES;
    self.view.backgroundColor = [UIColor whiteColor];
    self.dataArray = [NSMutableArray array];
    oneArr = @[@"Home.profitList",@"Home.consumeList"];
    twoArr = @[@"day",@"week",@"month",@"total"];
    [self creatNavi];
    
    paging = 1;
    [self.view addSubview:self.tableView];
    [self creatTableHeaderView];
    noNetwork = [[YBNoWordView alloc]initWithBlock:^(id msg) {
        [self pullData];
    }];
    noNetwork.hidden = YES;
    [self.view addSubview:noNetwork];

}
#pragma mark -
#pragma mark - UISegmentedControl
- (void)segmentChange:(UISegmentedControl *)seg{
    if (segment1.selectedSegmentIndex == 0) {
        line1.hidden = NO;
        line2.hidden = YES;
        line3.hidden = YES;
    }else if (segment1.selectedSegmentIndex == 1){
        line1.hidden = YES;
        line2.hidden = NO;
        line3.hidden = YES;
    }else if (segment1.selectedSegmentIndex == 2){
        line1.hidden = YES;
        line2.hidden = YES;
        line3.hidden = NO;
    }
    
    [self pullData];
}
-(UIImage *)drawBckgroundImage:(CGFloat)r :(CGFloat)g :(CGFloat)b {
    CGSize size = CGSizeMake(2, 35);
    UIGraphicsBeginImageContext(size);
    CGContextRef ctx = UIGraphicsGetCurrentContext();
    CGContextSetRGBFillColor(ctx, r/255.0, g/255.0, b/255.0, 1);
    CGContextFillRect(ctx, CGRectMake(0, 0, size.width, size.height));
    UIImage *img = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return img;
}
#pragma mark -
#pragma mark - 点击事件
-(void)clickFollowBtn:(UIButton *)btn {
    
    btn.enabled = NO;
    RankModel *model = [[RankModel alloc] initWithDic:[_dataArray objectAtIndex:btn.tag - 10085]];
    if ([model.uidStr isEqual:[Config getOwnID]]) {
        [MBProgressHUD showError:YZMsg(@"不能关注自己")];
        btn.enabled = YES;
        return;
    }
    NSString *postUrl = @"User.setAttent";
    NSDictionary *postDic = @{@"uid":[Config getOwnID],
                              @"touid":model.uidStr
                              };
    postUrl = [purl stringByAppendingFormat:@"?service=%@",postUrl];
    [YBNetworking postWithUrl:postUrl Dic:postDic Suc:^(NSDictionary *data, NSString *code, NSString *msg) {
        btn.enabled = YES;
        if ([code isEqual:@"0"]) {
            NSString *isAtt = YBValue([[data valueForKey:@"info"] firstObject], @"isattent");
            NSMutableDictionary *needReloadDic = [NSMutableDictionary dictionaryWithDictionary:_dataArray[btn.tag - 10085]];
            [needReloadDic setValue:isAtt forKey:@"isAttention"];
            NSMutableArray *m_arr = [NSMutableArray arrayWithArray:_dataArray];
            [m_arr replaceObjectAtIndex:(btn.tag - 10085) withObject:needReloadDic];
            _dataArray = [m_arr mutableCopy];
            
            if (btn.tag >= 10088) {
                NSIndexPath *indexPath=[NSIndexPath indexPathForRow:(btn.tag - 10088) inSection:0];
                [_tableView reloadRowsAtIndexPaths:[NSArray arrayWithObjects:indexPath,nil] withRowAnimation:UITableViewRowAnimationNone];
            }else{
                btn.selected = !btn.selected;
            }
            
        }
    } Fail:^(id fail) {
         btn.enabled = YES;
    }];
    
}
#pragma mark -
#pragma mark - UITableViewDelegate,UITableViewDataSource
-(CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    if (section == 0 ) {
        return 0.01;
    }
    return 0.01;
}
-(UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    if (section == 0) {
        return nil;
    }
    return nil;
}
-(CGFloat)tableView:(UITableView *)tableView heightForFooterInSection:(NSInteger)section {
    return 0.01;
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
//    if (indexPath.row == 0) {
//        return (_window_width*2/3*296/626 + 50);
//    }
    return 75;
}
-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if (self.dataArray.count <= 3) {
        return 0;
    }
    return self.dataArray.count-3;
}
-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    RankModel *model = [[RankModel alloc] initWithDic:[_dataArray objectAtIndex:indexPath.row+3]];
    RankCell *cell = [RankCell cellWithTab:tableView indexPath:indexPath];
    //收益榜-0 消费榜-1
    if (segment1.selectedSegmentIndex==0) {
        model.type = @"0";
    }else if (segment1.selectedSegmentIndex==1){
        model.type = @"1";
    }else {
        model.type =@"2";
    }
    cell.otherMCL.text = [NSString stringWithFormat:@"NO.%ld",indexPath.row+4];
    cell.model = model;
    
    [cell.followBtn addTarget:self action:@selector(clickFollowBtn:) forControlEvents:UIControlEventTouchUpInside];
    cell.followBtn.tag = 10088 + indexPath.row;
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    return cell;
}
-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    if (segment1.selectedSegmentIndex == 2) {
        return;
    }
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    RankModel *model = [[RankModel alloc] initWithDic:[_dataArray objectAtIndex:indexPath.row+3]];
    [self pushUserMessageVC:model.uidStr];
}
#pragma mark -
#pragma mark - tableView
-(UITableView *)tableView {
    if (!_tableView) {
        _tableView = [[UITableView alloc]initWithFrame:CGRectMake(0, 64+IS_IPHONE_NAV_H+24+15, _window_width, _window_height-49-(navi.height)-ShowDiff) style:UITableViewStylePlain];
        _tableView.delegate = self;
        _tableView.dataSource = self;
        _tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
        _tableView.backgroundColor = [UIColor whiteColor];
        _tableView.mj_header = [MJRefreshNormalHeader headerWithRefreshingBlock:^{
            paging = 1;
            [self pullData];
        }];
        _tableView.mj_footer = [MJRefreshAutoNormalFooter footerWithRefreshingBlock:^{
            paging +=1;
            [self pullData];
        }];
//      [_tableView.mj_header setBackgroundColor:RGB_COLOR(@"#ff754a", 1)];
    }
    return _tableView;
}
- (void)resetTableHeaderView{
    [_tableView.tableHeaderView removeAllSubViews];
    UIImageView *headerImgView = [[UIImageView alloc]initWithFrame:CGRectMake(0, 0, _window_width, _window_width/750*638)];
    headerImgView.userInteractionEnabled = YES;
//    headerImgView.image = [UIImage imageNamed:@"rank_bottom"];
    headerImgView.image = [UIImage imageNamed:@"ranknavi2-2"];
    [headerImgView addSubview:[self creatTopCellWithUserMsg:nil andNum:1]];
    [headerImgView addSubview:[self creatTopCellWithUserMsg:nil andNum:2]];
    [headerImgView addSubview:[self creatTopCellWithUserMsg:nil andNum:3]];
    
    if (_dataArray.count > 2) {
        [headerImgView addSubview:[self creatTopCellWithUserMsg:_dataArray[0] andNum:1]];
        [headerImgView addSubview:[self creatTopCellWithUserMsg:_dataArray[1] andNum:2]];
        [headerImgView addSubview:[self creatTopCellWithUserMsg:_dataArray[2] andNum:3]];
    }else if (_dataArray.count == 2) {
        [headerImgView addSubview:[self creatTopCellWithUserMsg:_dataArray[0] andNum:1]];
        [headerImgView addSubview:[self creatTopCellWithUserMsg:_dataArray[1] andNum:2]];
        [headerImgView addSubview:[self creatTopCellWithUserMsg:nil andNum:3]];
    }else if (_dataArray.count == 1) {
        [headerImgView addSubview:[self creatTopCellWithUserMsg:_dataArray[0] andNum:1]];
        [headerImgView addSubview:[self creatTopCellWithUserMsg:nil andNum:2]];
        [headerImgView addSubview:[self creatTopCellWithUserMsg:nil andNum:3]];
    }else{
        [headerImgView addSubview:[self creatTopCellWithUserMsg:nil andNum:1]];
        [headerImgView addSubview:[self creatTopCellWithUserMsg:nil andNum:2]];
        [headerImgView addSubview:[self creatTopCellWithUserMsg:nil andNum:3]];
    }
    
    _tableView.tableHeaderView = headerImgView;

}
- (void)creatTableHeaderView{
    UIImageView *headerImgView = [[UIImageView alloc]initWithFrame:CGRectMake(0, 0, _window_width, _window_width/750*638)];
    headerImgView.userInteractionEnabled = YES;
//    headerImgView.image = [UIImage imageNamed:@"rank_bottom"];
     headerImgView.image = [UIImage imageNamed:@"ranknavi2-2"];
    [headerImgView addSubview:[self creatTopCellWithUserMsg:nil andNum:1]];
    [headerImgView addSubview:[self creatTopCellWithUserMsg:nil andNum:2]];
    [headerImgView addSubview:[self creatTopCellWithUserMsg:nil andNum:3]];
    _tableView.tableHeaderView = headerImgView;
}
- (UIView *)creatTopCellWithUserMsg:(NSDictionary *)dic andNum:(int)num{
    UIView *view = [[UIView alloc]init];
    CGFloat width;
    UITapGestureRecognizer *tap;
    if (num == 1) {
        width = _window_width/375*130;
        view.frame = CGRectMake(_window_width/375*123, 0, width, _window_width/750*412);
        tap = [[UITapGestureRecognizer alloc]initWithTarget:self action:@selector(num1Click:)];

    }
    if (num == 2) {
        width = _window_width/375*104;
        view.frame = CGRectMake(_window_width/375*22, 0, width, _window_width/750*461);
        tap = [[UITapGestureRecognizer alloc]initWithTarget:self action:@selector(num2Click:)];
    }
    if (num == 3) {
        width = _window_width/375*105;
        view.frame = CGRectMake(_window_width/375*249, 0, width, _window_width/750*481);
        tap = [[UITapGestureRecognizer alloc]initWithTarget:self action:@selector(num3Click:)];
        
    }
    if (segment1.selectedSegmentIndex != 2){
        [view addGestureRecognizer:tap];
    }
//    view.backgroundColor = [UIColor whiteColor];
    if (dic) {
        
        //关注按钮
        UIButton *attionBtn = [UIButton buttonWithType:0];
        if (num == 1) {
            attionBtn.frame = CGRectMake(view.width/2-_window_width/375*22, view.height - _window_width/375*31, _window_width/375*44, _window_width/375*20);
        }
        if (num == 2) {
            attionBtn.frame = CGRectMake(view.width/2-_window_width/375*22, view.height - _window_width/375*35, _window_width/375*44, _window_width/375*20);
        }
        if (num == 3) {
            attionBtn.frame = CGRectMake(view.width/2-_window_width/375*22, view.height - _window_width/375*30, _window_width/375*44, _window_width/375*20);
        }

//        [attionBtn setImage:[UIImage imageNamed:@"fans_关注"] forState:UIControlStateNormal];
//        [attionBtn setImage:[UIImage imageNamed:@"fans_已关注"] forState:UIControlStateSelected];
        [attionBtn setTitle:@"关注" forState:UIControlStateNormal];
        [attionBtn setTitle:@"已关注" forState:UIControlStateSelected];
        [attionBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        [attionBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateSelected];
        attionBtn.titleLabel.font = [UIFont systemFontOfSize:11];
        attionBtn.layer.cornerRadius =(_window_width/375*20)/2;//2.0是圆角的弧度，根据需求自己更改
        attionBtn.layer.borderColor = [UIColor whiteColor].CGColor;//设置边框颜色
        attionBtn.layer.borderWidth = 1.0f;//设置边框颜色
        
        
        if ([minstr([dic valueForKey:@"isAttention"]) isEqual:@"1"]) {
            attionBtn.selected = YES;
        }else{
            attionBtn.selected = NO;
        }
        attionBtn.tag = 10084+num;
        [attionBtn addTarget:self action:@selector(clickFollowBtn:) forControlEvents:UIControlEventTouchUpInside];
        [view addSubview:attionBtn];

        
        UILabel *votesLabel = [[UILabel alloc]initWithFrame:CGRectMake(0, attionBtn.top-_window_width/375*29, view.width, _window_width/375*29)];
        votesLabel.font = [UIFont systemFontOfSize:11];
        votesLabel.textAlignment = NSTextAlignmentCenter;
        votesLabel.textColor = [UIColor whiteColor];
//        votesLabel.text = [NSString stringWithFormat:@"%@%@",minstr([dic valueForKey:@"totalcoin"]),[common name_votes]];
        
        if (segment1.selectedSegmentIndex == 2) {
            votesLabel.text =@"";
        }else{
            [votesLabel setAttributedText:[self setAttStr:minstr([dic valueForKey:@"totalcoin"])]];
        }
        [view addSubview:votesLabel];

        //性别
        UIImageView *sexImgView = [[UIImageView alloc]init];
        sexImgView.frame = CGRectMake(view.width/2-_window_width/375*20, votesLabel.top - _window_width/375*15, _window_width/375*18, _window_width/375*15);
        if ([minstr([dic valueForKey:@"sex"]) isEqual:@"1"]) {
            sexImgView.image = [UIImage imageNamed:@"sex_man"];
        }else{
            sexImgView.image = [UIImage imageNamed:@"sex_woman"];
        }
        [view addSubview:sexImgView];

        //等级
        UIImageView *levelImgView = [[UIImageView alloc]init];
        levelImgView.frame = CGRectMake(view.width/2, sexImgView.top, sexImgView.height * 2, sexImgView.height);
        //        levelImgView.image = [UIImage imageNamed:@"leve1"];
        if (segment1.selectedSegmentIndex==0) {
            NSDictionary *levelDic = [common getAnchorLevelMessage:minstr([dic valueForKey:@"level_anchor"])];
            [levelImgView sd_setImageWithURL:[NSURL URLWithString:minstr([levelDic valueForKey:@"thumb"])]];
            
        }else {
            
            NSDictionary *levelDic = [common getUserLevelMessage:minstr([dic valueForKey:@"level"])];
            [levelImgView sd_setImageWithURL:[NSURL URLWithString:minstr([levelDic valueForKey:@"thumb"])]];
        }
        
        [view addSubview:levelImgView];

        
        //名字
        UILabel *nameLabel = [[UILabel alloc]init];
        nameLabel.frame = CGRectMake(0, levelImgView.top-_window_width/375*28, view.width, _window_width/375*28);
        nameLabel.font = [UIFont boldSystemFontOfSize:15];
        nameLabel.textAlignment = NSTextAlignmentCenter;
        nameLabel.textColor = [UIColor whiteColor];
        nameLabel.text = minstr([dic valueForKey:@"user_nicename"]);
        [view addSubview:nameLabel];

        //头像边框
        UIImageView *headerImgView = [[UIImageView alloc]init];
        headerImgView.image = [UIImage imageNamed:[NSString stringWithFormat:@"rank_header%d",num]];
        //头像
        UIImageView *iconImgView = [[UIImageView alloc]init];
        
        

        if (num == 1) {
            iconImgView.frame = CGRectMake(view.width/2-view.width*13/25/2, 10+view.width/25*6, view.width*13/25, view.width*13/25);
            if (![PublicObj checkNull:[dic valueForKey:@"avatar_thumb"]]) {
                 [iconImgView sd_setImageWithURL:[NSURL URLWithString:[dic valueForKey:@"avatar_thumb"]]];
            }
            [view addSubview:iconImgView];
            headerImgView.frame =CGRectMake(view.width/2-view.width*195/250/2, 10, view.width*195/250, view.width*195/250);
//            nameLabel.frame = CGRectMake(0, headerImgView.bottom, view.width, view.width/25*5);
        }else{
            iconImgView.frame = CGRectMake(view.width/2-view.width*9/20/2, 10+view.width/200*45, view.width*9/20, view.width*9/20);
            if (![PublicObj checkNull:[dic valueForKey:@"avatar_thumb"]]) {
                [iconImgView sd_setImageWithURL:[NSURL URLWithString:[dic valueForKey:@"avatar_thumb"]]];
            }
            [view addSubview:iconImgView];
            headerImgView.frame =CGRectMake(view.width/2-view.width*14/20/2, 10, view.width*14/20, view.width*14/20);
//            nameLabel.frame = CGRectMake(0, headerImgView.bottom, view.width, view.width/200*55);
        }
         if (segment1.selectedSegmentIndex==2) {
             NSString * imgurl = [NSString stringWithFormat:@"%@",[dic objectForKey:@"avatar"]];
             if ([imgurl containsString:@"http"]) {
                  [iconImgView setYy_imageURL:[NSURL URLWithString:imgurl]];
             }else{
                 iconImgView.image = [UIImage imageNamed:@"appIcons"];
             }
            
         }
        iconImgView.layer.cornerRadius = iconImgView.width/2;
        iconImgView.layer.masksToBounds = YES;
        iconImgView.bottom = nameLabel.top-2;
        headerImgView.bottom = nameLabel.top;
        [view addSubview:headerImgView];
        
    }else{
//        UIImageView *nothingImgView = [[UIImageView alloc]initWithFrame:CGRectMake(view.width*0.3, 50, view.width*0.4, view.width*0.4)];
//        nothingImgView.image = [UIImage imageNamed:@"rank_nothing"];
//        [view addSubview:nothingImgView];
//
//        UILabel *nothingLabel = [[UILabel alloc]initWithFrame:CGRectMake(0, nothingImgView.bottom+10, view.width, 20)];
//        nothingLabel.text = YZMsg(@"暂时空缺");
//        nothingLabel.textAlignment = NSTextAlignmentCenter;
//        nothingLabel.textColor = RGB_COLOR(@"#c8c8c8", 1);
//        nothingLabel.font = [UIFont systemFontOfSize:13];
//        [view addSubview:nothingLabel];
    }
    return view;
}
- (NSMutableAttributedString *)setAttStr:(NSString *)votes{
    NSString *name;
    if (segment1.selectedSegmentIndex==0) {
        name = [common name_votes];
    }else{
        name = [common name_votes];
    }
    NSMutableAttributedString *att = [[NSMutableAttributedString alloc]initWithString:[NSString stringWithFormat:@"%@%@",votes,name]];
//    [att addAttribute:NSForegroundColorAttributeName value:RGB_COLOR(@"#ffffff", 1) range:NSMakeRange(votes.length+1, name.length)];
    return att;
}
#pragma mark -
#pragma mark - navi
-(void)creatNavi {
    CGFloat naviHeight = _window_width/75*21+statusbarHeight > 105 ?  _window_width/75*21+statusbarHeight:105;
//    navi = [[UIImageView alloc]initWithFrame:CGRectMake(0, 0, _window_width, naviHeight)];
     navi = [[UIImageView alloc]initWithFrame:CGRectMake(0, IS_IPHONE_NAV_H, _window_width, naviHeight)];
    navi.userInteractionEnabled = YES;
//    navi.image = [UIImage imageNamed:@"rank_navi"]; IS_IPHONE_NAV_H
    navi.image = [UIImage imageNamed:@"ranknavi2-3"];
    navi.contentMode =  UIViewContentModeScaleAspectFill;
    [self.view addSubview:navi];
    
//    NSArray *sgArr1 = [NSArray arrayWithObjects:YZMsg(@"收益榜"),YZMsg(@"贡献榜"),YZMsg(@"富豪榜"), nil];
    NSArray *sgArr1 = [NSArray arrayWithObjects:YZMsg(@"收益榜"),YZMsg(@"贡献榜"), nil];
    segment1 = [[UISegmentedControl alloc]initWithItems:sgArr1];
//    segment1.frame = CGRectMake(_window_width/2-80, 27+statusbarHeight, 160, 30);
    segment1.frame = CGRectMake(_window_width/2-80-40, 27, 160+80, 30);
//    if (@available(iOS 13.0, *)) {
//        [segment1 setSelectedSegmentTintColor:[UIColor clearColor]];
//    } else {
        segment1.tintColor = [UIColor clearColor];
//    }
    NSDictionary *nomalC = [NSDictionary dictionaryWithObjectsAndKeys:fontThin(15),NSFontAttributeName,[UIColor whiteColor], NSForegroundColorAttributeName, nil];//未选中
    [segment1 setTitleTextAttributes:nomalC forState:UIControlStateNormal];
    NSDictionary *selC = [NSDictionary dictionaryWithObjectsAndKeys:[UIFont boldSystemFontOfSize:16],NSFontAttributeName,[UIColor redColor], NSForegroundColorAttributeName, nil];//选中
    [segment1 setTitleTextAttributes:selC forState:UIControlStateSelected];
    segment1.selectedSegmentIndex = 0;
    [segment1 addTarget:self action:@selector(segmentChange:) forControlEvents:UIControlEventValueChanged];
    [navi addSubview:segment1];
    
    line1 = [[UILabel alloc]initWithFrame:CGRectMake(_window_width/2-120+25, segment1.bottom, 30, 3)];
    line1.backgroundColor = [UIColor whiteColor];
    line1.hidden = NO;
//    line1.layer.cornerRadius = 1.5;
//    line1.layer.masksToBounds  =YES;
    [navi addSubview:line1];
    line2 = [[UILabel alloc]initWithFrame:CGRectMake(_window_width/2-120+25+80, segment1.bottom, 30, 3)];
    line2.backgroundColor = [UIColor whiteColor];
//    line2.layer.cornerRadius = 1.5;
//    line2.layer.masksToBounds  =YES;
    line2.hidden = YES;
    [navi addSubview:line2];
    line3 = [[UILabel alloc]initWithFrame:CGRectMake(_window_width/2-120+25+160, segment1.bottom, 30, 3)];
    line3.backgroundColor = [UIColor whiteColor];
    line3.hidden = YES;
    [navi addSubview:line3];
    
    btnArray = [NSMutableArray array];
    NSArray *sgArr2 = [NSArray arrayWithObjects:YZMsg(@"日榜"),YZMsg(@"周榜"),YZMsg(@"月榜"),YZMsg(@"总榜"), nil];
    CGFloat speace = (_window_width*0.84 - 60*4)/3;
    for (int i = 0; i < sgArr2.count; i++) {
        UIButton *btn = [UIButton buttonWithType:0];
        btn.frame = CGRectMake(_window_width*0.08+i*(60+speace), line1.bottom+15, 60, 24);
        [btn setTitle:sgArr2[i] forState:0];
        btn.titleLabel.font = [UIFont systemFontOfSize:14];
        btn.layer.cornerRadius = 3.0;
        btn.layer.masksToBounds = YES;
        btn.layer.borderWidth = 1.0;
        btn.layer.borderColor = [UIColor clearColor].CGColor;
        btn.tag = 1000086+i;
        if (i == 0) {
            btn.layer.borderColor = [UIColor whiteColor].CGColor;
        }
        [btn addTarget:self action:@selector(changeRankType:) forControlEvents:UIControlEventTouchUpInside];
        [navi addSubview:btn];
        [btnArray addObject:btn];
    }
}
- (void)changeRankType:(UIButton *)sender{
    selectTypeIndex = (int)sender.tag - 1000086;
    for (UIButton *btn in btnArray) {
        if (btn == sender) {
            btn.layer.borderColor = [UIColor whiteColor].CGColor;
        }else{
            btn.layer.borderColor = [UIColor clearColor].CGColor;
        }
    }
    [self pullData];
}
- (void)num1Click:(id)tap{
    if (_dataArray.count>0) {
        RankModel *model = [[RankModel alloc] initWithDic:[_dataArray objectAtIndex:0]];
        [self pushUserMessageVC:model.uidStr];
    }else{
        [MBProgressHUD showError:YZMsg(@"暂时空缺")];
    }
}

- (void)num2Click:(id)tap{
    if (_dataArray.count>1) {
        RankModel *model = [[RankModel alloc] initWithDic:[_dataArray objectAtIndex:1]];
        [self pushUserMessageVC:model.uidStr];
    }else{
        [MBProgressHUD showError:YZMsg(@"暂时空缺")];
    }
    
}

- (void)num3Click:(id)tap{
    if (_dataArray.count>2) {
        RankModel *model = [[RankModel alloc] initWithDic:[_dataArray objectAtIndex:2]];
        [self pushUserMessageVC:model.uidStr];
    }else{
        [MBProgressHUD showError:YZMsg(@"暂时空缺")];
    }
    
}
- (void)pushUserMessageVC:(NSString *)uid{
    otherUserMsgVC *person = [[otherUserMsgVC alloc]init];
    person.userID = uid;
    [[MXBADelegate sharedAppDelegate] pushViewController:person animated:YES];
    
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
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
             CGFloat naviHeight = _window_width/75*21+statusbarHeight > 105 ?  _window_width/75*21+statusbarHeight:105;
            [navi setFrame:CGRectMake(0, IS_IPHONE_SB_H, _window_width, naviHeight)];
            [self.tableView setFrame:CGRectMake(0, IS_IPHONE_SB_H+64+24+15, _window_width, _window_height-49-(navi.height)-ShowDiff)];
        }
    }else{
        _pageView.hidden = NO;
        [self showTabBar];
        CGFloat naviHeight = _window_width/75*21+statusbarHeight > 105 ?  _window_width/75*21+statusbarHeight:105;
        [navi setFrame:CGRectMake(0, IS_IPHONE_NAV_H, _window_width, naviHeight)];
        [self.tableView setFrame:CGRectMake(0, 64+IS_IPHONE_NAV_H+24+15, _window_width, _window_height-49-(navi.height)-ShowDiff)];
    }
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
@end
