//
//  otherUserMsgVC.m
//  yunbaolive
//
//  Created by Boom on 2018/10/7.
//  Copyright © 2018年 cat. All rights reserved.
//

#import "otherUserMsgVC.h"
#import "personLiveCell.h"
#import "LiveNodeModel.h"
#import "impressVC.h"
#import "hietoryPlay.h"
#import "JCHATConversationViewController.h"
#import "fenXiangView.h"
#import "guardRankVC.h"
#import "MessageListModel.h"
#import "mineVideoCell.h"
#import "NearbyVideoModel.h"
#import "LookVideo.h"
#import "fansViewController.h"
#import "attrViewController.h"
#import "myInfoEdit.h"
#import "UIImage+GradientColor.h"
#import "LivePlay.h"
#import "impressVC.h"
#import "shopDetailVC.h"
#import "userCenterDTview.h"
@interface otherUserMsgVC ()<UICollectionViewDelegate,UICollectionViewDataSource>{
    //导航栏控件
    
    UIButton *returnBtn;
    UIButton *shareBtn;
    UIButton *editBtn;
    UILabel *titleLabel;
    fenXiangView *shareView;

    //底部d三个按钮
    UIButton *attionBtn;
    UIButton *jmsgBtn;
    UIButton *blackBtn;
    //CollectionView
    UICollectionView *personCollection;
    UIView *collectionHeader;
    NSMutableArray *liveArray;
    int livePage;
    
    NSMutableArray *videoArray;
    int videoPage;

    //
    NSDictionary *infoDic;
    
    UIView *switchLine;
    UIView *segmentView;
    
    BOOL isVideo;
    UIButton *videoButton;
    UIButton *dynamicButton;

    UIButton *liveButton;
    NSMutableArray *itemButtonArray;
    
    UIButton *livingBtn;
    
    NSString *type_val;//
    NSString *livetype;//
    UIAlertController *md5AlertController;
    NSString *_sdkType;//0-金山  1-腾讯
    NSDictionary *selectedDic;
    moviePlay *temp;

}
@property (nonatomic,strong) UIView *naviView;
@property (nonatomic,strong) UIScrollView *dataScrollV;
@property (nonatomic,strong) userCenterDTview *dtView;
@property (nonatomic,strong) UIImageView * iconImgView;
@property (nonatomic,strong)UIImageView *iconImgView2;
@property (nonatomic,strong)UILabel *nameLabel;
@property (nonatomic,strong)UIImageView *sexImgView;
@property (nonatomic,strong)UIImageView *hostImgView;
@property (nonatomic,strong)UILabel *IDLabel;
@property (nonatomic,strong)UIButton *fansBtn;
@property (nonatomic,strong)UIImageView *storeImgV;
@property (nonatomic,strong)UILabel *storeNameL;
@property (nonatomic,strong)UILabel *storeNumL;
@property (nonatomic,strong)UIImageView *storeRightImgV;
@property (nonatomic,strong)UIButton *followBtn;
@property (nonatomic,strong)UIImageView *levelImgView;
@end

@implementation otherUserMsgVC
#pragma mark ================ 导航栏 ===============
//创建l资料卡

//创建导航栏
-(UIView *)naviView{
    if (!_naviView) {
        _naviView = [[UIView alloc]initWithFrame:CGRectMake(0, 0, _window_width, 64+statusbarHeight)];
        _naviView.backgroundColor = [UIColor clearColor];
//        [self.view addSubview:_naviView];
        
        titleLabel = [[UILabel alloc]initWithFrame:CGRectMake(50, 34+statusbarHeight, _window_width-100, 20)];
        titleLabel.textAlignment = NSTextAlignmentCenter;
        titleLabel.font = navtionTitleFont;
        titleLabel.textColor = [UIColor blackColor];
        [_naviView addSubview:titleLabel];
        
        returnBtn = [UIButton buttonWithType:0];
        returnBtn.frame = CGRectMake(0, 24+statusbarHeight, 40, 40);
        [returnBtn setImage:[UIImage imageNamed:@"person_back_white"] forState:0];
        [returnBtn addTarget:self action:@selector(doReturn) forControlEvents:UIControlEventTouchUpInside];
        returnBtn.imageEdgeInsets = UIEdgeInsetsMake(10, 10, 10, 10);
        [_naviView addSubview:returnBtn];
        
        shareBtn = [UIButton buttonWithType:0];
        shareBtn.frame = CGRectMake(_window_width-40, 24+statusbarHeight, 40, 40);
        [shareBtn setImage:[UIImage imageNamed:@"person_share_white"] forState:0];
        [shareBtn addTarget:self action:@selector(doShare) forControlEvents:UIControlEventTouchUpInside];
        shareBtn.imageEdgeInsets = UIEdgeInsetsMake(10, 10, 10, 10);
//        [_naviView addSubview:shareBtn];

        editBtn = [UIButton buttonWithType:0];
        editBtn.frame = CGRectMake(shareBtn.left-40, 24+statusbarHeight, 40, 40);
        [editBtn setImage:[UIImage imageNamed:@"person_edit"] forState:0];
        [editBtn addTarget:self action:@selector(doEdit) forControlEvents:UIControlEventTouchUpInside];
        editBtn.imageEdgeInsets = UIEdgeInsetsMake(10, 10, 10, 10);
        if ([_userID isEqual:[Config getOwnID]]) {
            editBtn.hidden = NO;
        }else{
            editBtn.hidden = YES;
        }
        [_naviView addSubview:editBtn];

    }
    return _naviView;
}
- (void)doEdit{
    myInfoEdit *info = [[myInfoEdit alloc]init];
    [[MXBADelegate sharedAppDelegate] pushViewController:info animated:YES];
}
//分享
- (void)doShare{
    if (infoDic) {
        if (!shareView) {
            shareView = [[fenXiangView alloc]initWithFrame:CGRectMake(0, 0, _window_width, _window_height)];
            [shareView GetDIc:infoDic];
            [self.view addSubview:shareView];
        }else{
            [shareView show];
        }
    }
}
//返回
- (void)doReturn{
    [self.navigationController popViewControllerAnimated:YES];
}
#pragma mark ================ 底部按钮 ===============
- (void)creatBottomView{
    UIView *view = [[UIView alloc]initWithFrame:CGRectMake(0, _window_height-40-ShowDiff, _window_width, 40+ShowDiff)];
    view.backgroundColor = [UIColor whiteColor];
    [self.view addSubview:view];
    [[YBToolClass sharedInstance] lineViewWithFrame:CGRectMake(0, 0, _window_width, 1) andColor:RGB_COLOR(@"#f4f5f6", 1) andView:view];
    
    NSArray *bottomTitleArr;
    if ([[common letter_switch] isEqual:@"1"]) {
        bottomTitleArr = @[@"关注",@"私信",@"拉黑"];
    }else{
        bottomTitleArr = @[@"关注",@"拉黑"];
    }
    for (int i = 0; i< bottomTitleArr.count; i++) {
        UIButton *btn = [UIButton buttonWithType:0];
        btn.frame = CGRectMake(_window_width/bottomTitleArr.count*i, 0, _window_width/bottomTitleArr.count, 40);
        NSString *str = bottomTitleArr[i];
        [btn setTitle:[NSString stringWithFormat:@" %@",YZMsg(str)] forState:0];
        [btn setImage:[UIImage imageNamed:[NSString stringWithFormat:@"person-%@",str]] forState:0];
        [btn setTitleColor:RGB_COLOR(@"#333333", 1) forState:0];
        btn.titleLabel.font = [UIFont systemFontOfSize:14];
        [btn addTarget:self action:@selector(bottomBtnClick:) forControlEvents:UIControlEventTouchUpInside];
        [view addSubview:btn];
        
        if ([bottomTitleArr[i] isEqual:@"关注"]) {
            attionBtn = btn;
            [btn setTitle:@" 已关注" forState:UIControlStateSelected];
            [btn setImage:[UIImage imageNamed:@"person-已关注"] forState:UIControlStateSelected];

        }
        if ([bottomTitleArr[i] isEqual:@"私信"]) {
            jmsgBtn = btn;
        }
        if ([bottomTitleArr[i] isEqual:@"拉黑"]) {
            blackBtn = btn;
            [btn setTitle:@" 已拉黑" forState:UIControlStateSelected];
            [btn setImage:[UIImage imageNamed:@"person-拉黑"] forState:UIControlStateSelected];

        }
        if (i != bottomTitleArr.count - 1) {
            [[YBToolClass sharedInstance] lineViewWithFrame:CGRectMake(btn.right-0.5, 12, 1, 16) andColor:RGB_COLOR(@"#f4f5f6", 1) andView:view];
        }
    }
}
- (void)bottomBtnClick:(UIButton *)sender{
    //关注
    if (sender == attionBtn) {
        [YBToolClass postNetworkWithUrl:@"User.setAttent" andParameter:@{@"touid":_userID} success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
            if (code == 0) {
                NSString *isattent = [NSString stringWithFormat:@"%@",[[info firstObject] valueForKey:@"isattent"]];
                NSDictionary *subdic = [info firstObject];
                [[NSNotificationCenter defaultCenter] postNotificationName:@"reloadLiveplayAttion" object:subdic];

                if ([isattent isEqual:@"1"]) {
//                    [attionBtn setTitle:YZMsg(@"已关注") forState:UIControlStateNormal];
//                    [blackBtn setTitle:YZMsg(@"拉黑") forState:UIControlStateNormal];
                    attionBtn.selected = YES;
                    blackBtn.selected = NO;
                    DLog(@"关注成功");
                    if (self.block) {
                        self.block();
                    }
                }
                else
                {
//                    [attionBtn setTitle:YZMsg(@"关注") forState:UIControlStateNormal];
                    attionBtn.selected = NO;

                    DLog(@"取消关注成功");
                }
            }
        } fail:^{
            
        }];

    }
    //私信
    if (sender == jmsgBtn) {
        NSString *name = [NSString stringWithFormat:@"%@%@",JmessageName,self.userID];
        //创建会话
        [JMSGConversation createSingleConversationWithUsername:name completionHandler:^(id resultObject, NSError *error) {
            if (error == nil) {
                JCHATConversationViewController *sendMessageCtl =[[JCHATConversationViewController alloc] init];
                sendMessageCtl.hidesBottomBarWhenPushed = YES;
                sendMessageCtl.conversation = resultObject;
                NSMutableDictionary *dic = [NSMutableDictionary dictionary];
                [dic setObject:minstr(self.icon) forKey:@"avatar"];
                [dic setObject:minstr(self.userID) forKey:@"id"];
                [dic setObject:minstr(self.chatname) forKey:@"user_nicename"];
                [dic setObject:minstr(self.chatname) forKey:@"name"];
                if ([attionBtn.titleLabel.text isEqual:YZMsg(@"关注")]) {
                    [dic setObject:@"0" forKey:@"utot"];
                }else{
                    [dic setObject:@"1" forKey:@"utot"];
                }
                [dic setObject:resultObject forKey:@"conversation"];
                MessageListModel *model = [[MessageListModel alloc]initWithDic:dic];
                sendMessageCtl.userModel = model;
                [self.navigationController pushViewController:sendMessageCtl animated:YES];
            }else{
                [MBProgressHUD showError:YZMsg(@"对方未注册私信")];
            }
        }];

    }
    //拉黑
    if (sender == blackBtn) {
        [YBToolClass postNetworkWithUrl:@"User.setBlack" andParameter:@{@"touid":_userID} success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
            if (code == 0) {
                if (!blackBtn.selected) {
                    blackBtn.selected  = YES;
                    attionBtn.selected = NO;
                    [MBProgressHUD showError:YZMsg(@"已拉黑")];
                }
                else{
                    blackBtn.selected = NO;
                    [MBProgressHUD showError:YZMsg(@"已解除拉黑")];
                }

            }
        } fail:^{
            
        }];
    }
}
#pragma mark ================ viewdidload ===============
- (void)viewDidLoad {
    [super viewDidLoad];
    self.automaticallyAdjustsScrollViewInsets = NO;
    self.view.backgroundColor = [UIColor whiteColor];
    liveArray = [NSMutableArray array];
    livePage = 1;
    
    videoArray = [NSMutableArray array];
    videoPage = 1;
    [self.view addSubview:self.naviView];
//    [self requestData];
    
}
//请求直播记录分页
- (void)pullInternet{
    [YBToolClass postNetworkWithUrl:@"User.getLiverecord" andParameter:@{@"touid":_userID,@"p":@(livePage)} success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        [personCollection.mj_footer endRefreshing];
        if (code == 0) {
            [liveArray addObjectsFromArray:info];
            [personCollection reloadData];
            if ([info count] == 0) {
                [personCollection.mj_footer endRefreshingWithNoMoreData];
            }
        }
    } fail:^{
        [personCollection.mj_footer endRefreshing];
    }];
}
- (void)pullVideoList{
    [YBToolClass postNetworkWithUrl:@"video.gethomevideo" andParameter:@{@"touid":_userID,@"p":@(videoPage)} success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        [personCollection.mj_footer endRefreshing];
        if (code == 0) {
            [videoArray addObjectsFromArray:info];
            [personCollection reloadData];
            if ([info count] == 0) {
                [personCollection.mj_footer endRefreshingWithNoMoreData];
            }
        }
    } fail:^{
        [personCollection.mj_footer endRefreshing];
    }];

}
- (void)requestData{
    [YBToolClass postNetworkWithUrl:@"User.getUserHome" andParameter:@{@"touid":_userID} success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        if (code == 0) {
            NSDictionary *subDic = [info firstObject];
            infoDic = subDic;
            [self creatCollectionHeader:subDic];
            [liveArray addObjectsFromArray:[subDic valueForKey:@"liverecord"]];
            [videoArray addObjectsFromArray:[subDic valueForKey:@"videolist"]];

//            [personCollection reloadData];
            self.chatname = [subDic valueForKey:@"user_nicename"];
            self.icon = [subDic valueForKey:@"avatar"];

            if ([[subDic valueForKey:@"isattention"] isEqual:@"0"]) {
                attionBtn.selected = NO;
            }
            else{
                attionBtn.selected = YES;
            }
            if ([[subDic valueForKey:@"isblack"] isEqual:@"1"]) {
                blackBtn.selected = YES;
            }
            else{
                blackBtn.selected = NO;
            }

        }
    } fail:^{
        
    }];
}
-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:YES];
    [self requestData];
}
- (void)creatCollectionHeader:(NSDictionary *)dic{
    
    [self.view removeAllSubviews];
     [self.view addSubview:self.naviView];
    
    CGFloat shopHeight = [minstr([dic valueForKey:@"isshop"]) isEqual:@"1"] ? 60.0 : 0.0;
    collectionHeader = [[UIView alloc]initWithFrame:CGRectMake(0, 0, _window_width, 230+statusbarHeight + shopHeight)];
    collectionHeader.backgroundColor = RGB_COLOR(@"#f4f5f6", 1);
    [self.view addSubview:collectionHeader];
    [self.view sendSubviewToBack:collectionHeader];
    self.iconImgView = [[UIImageView alloc]init];
    [self.iconImgView sd_setImageWithURL:[NSURL URLWithString:minstr([dic valueForKey:@"avatar"])] placeholderImage:[UIImage imageNamed:@"bg1"]];
    self.iconImgView.contentMode = UIViewContentModeScaleAspectFill;
    self.iconImgView.clipsToBounds = YES;
    self.iconImgView.userInteractionEnabled = YES;
    [collectionHeader addSubview:self.iconImgView];
    [self.iconImgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.left.width.height.equalTo(collectionHeader);
    }];
    UIView *backView = [[UIView alloc]init];
    backView.backgroundColor = RGB_COLOR(@"#000000", 0.7);
    [self.iconImgView addSubview:backView];
    [backView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.left.width.height.equalTo(self.iconImgView);
    }];
    self.iconImgView2 = [[UIImageView alloc]initWithFrame:CGRectMake(15, statusbarHeight+16.00/46*backView.height, 60, 60)];
    [self.iconImgView2 sd_setImageWithURL:[NSURL URLWithString:minstr([dic valueForKey:@"avatar"])] placeholderImage:[UIImage imageNamed:@"bg1"]];
    self.iconImgView2.contentMode = UIViewContentModeScaleToFill;
    self.iconImgView2.clipsToBounds = YES;
    self.iconImgView2.layer.cornerRadius = 35;
    self.iconImgView2.layer.masksToBounds = YES;
    [backView addSubview:self.iconImgView2];
    [self.iconImgView2 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(15);
        make.width.height.mas_equalTo(70);
//        make.top.equalTo(backView).offset(_window_width/75*16+statusbarHeight);
        make.centerY.equalTo(backView).offset(-6-shopHeight/2);
    }];
    
    livingBtn = [UIButton buttonWithType:0];
    [livingBtn addTarget:self action:@selector(domoviePlay) forControlEvents:UIControlEventTouchUpInside];
//    [livingBtn setImage:[UIImage imageNamed:@""] forState:0];
    NSURL *imgUrl = [[NSBundle mainBundle] URLForResource:@"person_living" withExtension:@"gif"];
    [livingBtn sd_setImageWithURL:imgUrl forState:0];
    [backView addSubview:livingBtn];
    if ([minstr([dic valueForKey:@"islive"]) isEqual:@"1"]) {
        livingBtn.hidden = NO;
    }else{
        livingBtn.hidden = YES;
    }
    [livingBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.iconImgView2);
        make.right.equalTo(backView).offset(-15);
        make.width.mas_equalTo(90);
        make.height.mas_equalTo(26);
    }];
    
    self.nameLabel = [[UILabel alloc]init];
    self.nameLabel.textColor = [UIColor whiteColor];
    self.nameLabel.font = [UIFont boldSystemFontOfSize:18];
    self.nameLabel.text = minstr([dic valueForKey:@"user_nicename"]);
    [backView addSubview:self.nameLabel];
    [self.nameLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.iconImgView2);
        make.left.equalTo(self.iconImgView2.mas_right).offset(15);
        make.height.mas_equalTo(25);
    }];
    self.sexImgView = [[UIImageView alloc]init];
    if ([minstr([dic valueForKey:@"sex"]) isEqual:@"1"]) {
        self.sexImgView .image = [UIImage imageNamed:@"sex_man"];
    }else{
        self.sexImgView .image = [UIImage imageNamed:@"sex_woman"];
    }
    [backView addSubview:self.sexImgView ];
    [self.sexImgView  mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.nameLabel);
        make.top.equalTo(self.nameLabel.mas_bottom).offset(5);
        make.height.mas_equalTo(15);
        make.width.mas_equalTo(18);

    }];
    self.hostImgView = [[UIImageView alloc]init];
    NSDictionary *levelDic1 = [common getAnchorLevelMessage:minstr([dic valueForKey:@"level_anchor"])];
    [self.hostImgView sd_setImageWithURL:[NSURL URLWithString:minstr([levelDic1 valueForKey:@"thumb"])]];

    [backView addSubview:self.hostImgView];
    [self.hostImgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.height.equalTo(self.sexImgView );
        make.left.equalTo(self.sexImgView .mas_right).offset(4);
        make.width.equalTo(self.hostImgView.mas_height).multipliedBy(2);
    }];
    
    self.levelImgView = [[UIImageView alloc]init];
    NSDictionary *levelDic = [common getUserLevelMessage:minstr([dic valueForKey:@"level"])];
    [ self.levelImgView sd_setImageWithURL:[NSURL URLWithString:minstr([levelDic valueForKey:@"thumb"])]];

    [backView addSubview: self.levelImgView];
    [ self.levelImgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.height.equalTo(self.hostImgView);
        make.left.equalTo(self.hostImgView.mas_right).offset(4);
        make.width.equalTo(self.hostImgView.mas_height).multipliedBy(2);
    }];
    
    self.IDLabel = [[UILabel alloc]init];
    self.IDLabel.textColor = [UIColor whiteColor];
    self.IDLabel.font = [UIFont systemFontOfSize:12];
    NSString *laingname = minstr([[dic valueForKey:@"liang"] valueForKey:@"name"]);
    
    if ([laingname isEqual:@"0"]) {
        self.IDLabel.text = [NSString stringWithFormat:@"ID:%@",minstr([dic valueForKey:@"id"])];
    }
    else{
        self.IDLabel.text = [NSString stringWithFormat:@"%@:%@",YZMsg(@"靓"),laingname];
    }

    [backView addSubview:self.IDLabel];
    [self.IDLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.sexImgView);
        make.top.equalTo(self.sexImgView.mas_bottom).offset(5);
        make.height.mas_equalTo(18);
    }];

    self.fansBtn = [UIButton buttonWithType:0];
    [self.fansBtn setTitle:[NSString stringWithFormat:@"%@  %@",minstr([dic valueForKey:@"fans"]),YZMsg(@"粉丝")] forState:0];
    self.fansBtn.titleLabel.font = [UIFont systemFontOfSize:12];
    self.fansBtn.tag = 181221;
    [self.fansBtn addTarget:self action:@selector(fansOrFollowBtnClick:) forControlEvents:UIControlEventTouchUpInside];
    [backView addSubview:self.fansBtn];
    [self.fansBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.IDLabel);
        make.top.equalTo(self.IDLabel.mas_bottom).offset(7);
        make.height.mas_equalTo(13);
    }];
    
    UIView *lineView = [[UIView alloc]init];
    lineView.backgroundColor = [UIColor whiteColor];
    [backView addSubview:lineView];
    [lineView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.height.equalTo(self.fansBtn);
        make.width.mas_equalTo(1);
        make.left.equalTo(self.fansBtn.mas_right).offset(15);
    }];
    
    self.followBtn = [UIButton buttonWithType:0];
    [self.followBtn setTitle:[NSString stringWithFormat:@"%@  %@",minstr([dic valueForKey:@"follows"]),YZMsg(@"关注")] forState:0];
    self.followBtn.titleLabel.font = [UIFont systemFontOfSize:12];
    self.followBtn.tag = 181222;
    [self.followBtn addTarget:self action:@selector(fansOrFollowBtnClick:) forControlEvents:UIControlEventTouchUpInside];
    [backView addSubview:self.followBtn];
    [self.followBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.height.equalTo(self.fansBtn);
        make.left.equalTo(lineView.mas_right).offset(15);
    }];

    UIView *itemView = [[UIView  alloc]init];
    itemView.backgroundColor = [UIColor whiteColor];
    [backView addSubview:itemView];
    [itemView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.bottom.equalTo(backView);
        make.height.mas_equalTo(50 + shopHeight);
    }];
    
    if (shopHeight == 60) {
        UIButton *storeButton = [UIButton buttonWithType:0];
        [storeButton addTarget:self action:@selector(doUserShoreHome) forControlEvents:UIControlEventTouchUpInside];
        [itemView addSubview:storeButton];
        [storeButton mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.right.top.equalTo(itemView);
            make.height.mas_equalTo(shopHeight);
        }];
        self.storeImgV = [[UIImageView alloc]init];
        [self.storeImgV sd_setImageWithURL:[NSURL URLWithString:minstr([[dic valueForKey:@"shop"] valueForKey:@"thumb"])]];
        self.storeImgV.layer.cornerRadius = 5;
        self.storeImgV.layer.masksToBounds = YES;
        self.storeImgV.layer.borderWidth = 1;
        self.storeImgV.layer.borderColor = RGB_COLOR(@"#f0f0f0", 1).CGColor;
        [storeButton addSubview:self.storeImgV];
        [self.storeImgV mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(storeButton).offset(15);
            make.centerY.equalTo(storeButton);
            make.width.height.mas_equalTo(40);
        }];
        
        self.storeNameL = [[UILabel alloc]init];
        self.storeNameL.font = [UIFont boldSystemFontOfSize:13];
        self.storeNameL.text = minstr([[dic valueForKey:@"shop"] valueForKey:@"name"]);
        [storeButton addSubview:self.storeNameL];
        [self.storeNameL mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.storeImgV.mas_right).offset(10);
            make.centerY.equalTo(self.storeImgV).multipliedBy(0.75);
        }];
        
        self.storeNumL = [[UILabel alloc]init];
        self.storeNumL.font = [UIFont systemFontOfSize:10];
        self.storeNumL.textColor = RGB_COLOR(@"#969696", 1);
        self.storeNumL.text = [NSString stringWithFormat:@"在售商品 %@",minstr([[dic valueForKey:@"shop"] valueForKey:@"nums"])];
        [storeButton addSubview:self.storeNumL];
        [self.storeNumL mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.storeImgV.mas_right).offset(10);
            make.centerY.equalTo(self.storeImgV).multipliedBy(1.25);
        }];
        
        self.storeRightImgV = [[UIImageView alloc]init];
        self.storeRightImgV.image = [UIImage imageNamed:@"profit_right"];
        [storeButton addSubview:self.storeRightImgV];
        [self.storeRightImgV mas_makeConstraints:^(MASConstraintMaker *make) {
            make.right.equalTo(storeButton).offset(-12);
            make.centerY.equalTo(storeButton);
            make.width.height.mas_equalTo(15);
        }];
        [[YBToolClass sharedInstance] lineViewWithFrame:CGRectMake(0, 59, _window_width, 1) andColor:RGB_COLOR(@"#f0f0f0", 1) andView:storeButton];
    }
    
    
    NSArray *array = @[YZMsg(@"资料"),[NSString stringWithFormat:@"视频 %@",minstr([dic valueForKey:@"videonums"])],[NSString stringWithFormat:@"动态 %@",minstr([dic valueForKey:@"dynamicnums"])],[NSString stringWithFormat:@"直播 %@",minstr([dic valueForKey:@"livenums"])]];
    itemButtonArray = [NSMutableArray array];
    for (int i = 0; i < array.count; i ++) {
        UIButton *btn = [UIButton buttonWithType:0];
        [btn addTarget:self action:@selector(itemBUttonCLick:) forControlEvents:UIControlEventTouchUpInside];
        [btn setTitle:array[i] forState:0];
        [btn setTitleColor:RGB_COLOR(@"#323232", 1) forState:UIControlStateSelected];
        [btn setTitleColor:RGB_COLOR(@"#969696", 1) forState:0];
        btn.titleLabel.font = [UIFont systemFontOfSize:13];
        [itemView addSubview:btn];
        [btn mas_makeConstraints:^(MASConstraintMaker *make) {
//            make.centerY.height.equalTo(itemView);
            make.bottom.equalTo(itemView);
            make.height.mas_equalTo(50);
            make.centerX.equalTo(backView).multipliedBy((i+1)*0.4);
            make.width.equalTo(backView).multipliedBy(0.25);
        }];
        if (i == 0) {
            btn.selected = YES;
        }
        if (i == 1) {
            videoButton = btn;
        }
        if (i ==2 ) {
            dynamicButton = btn;
        }
        if (i == 3) {
            liveButton = btn;
        }
        [itemButtonArray addObject:btn];
    }
    switchLine = [[UIView alloc]init];
    switchLine.backgroundColor = normalColors;
    switchLine.layer.cornerRadius = 1;
    switchLine.layer.masksToBounds = YES;
    [itemView addSubview:switchLine];
    [switchLine mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.mas_equalTo(10);
        make.height.mas_equalTo(2);
        make.centerX.equalTo(itemView).multipliedBy(0.4);
        make.bottom.equalTo(backView).offset(-13);
    }];
    [self.view layoutIfNeeded];
    itemView.layer.mask = [[YBToolClass sharedInstance] setViewLeftTop:15 andRightTop:15 andView:itemView];
    
    _dataScrollV = [[UIScrollView alloc]init];
    _dataScrollV.backgroundColor = [UIColor whiteColor];
    [self.view addSubview:_dataScrollV];
    [_dataScrollV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.equalTo(self.view);
        make.top.equalTo(collectionHeader.mas_bottom);
        make.bottom.equalTo(self.view).offset([_userID isEqual:[Config getOwnID]] ? 0 : -(40+ShowDiff));
    }];
    NSArray *array2 = @[@"person_paihang_back",@"person_shouhu_back"];
    NSArray *array3 = @[@"映票贡献榜",@"守护榜"];
    NSArray *perpleArr;
    UIImageView *rankImgView;
    for (int i = 0; i < 2; i ++) {
        UIImageView *imgv = [[UIImageView alloc]init];
        imgv.image = [UIImage imageNamed:array2[i]];
        imgv.userInteractionEnabled = YES;
        [_dataScrollV addSubview:imgv];
        [imgv mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(_dataScrollV);
            make.width.mas_equalTo((_window_width-40)/2);
            make.height.equalTo(imgv.mas_width).multipliedBy(0.5);
            make.centerX.equalTo(_dataScrollV).multipliedBy(0.5+i*1);
        }];
        UILabel *label = [[UILabel alloc]init];
        label.textColor = [UIColor whiteColor];
        label.font = [UIFont boldSystemFontOfSize:13];
        label.text = array3[i];
        [imgv addSubview:label];
        [label mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(imgv).offset(15);
            make.centerY.equalTo(imgv).multipliedBy(0.4625);
        }];
        if (i == 0) {
            perpleArr = [dic valueForKey:@"contribute"];
            rankImgView = imgv;
        }else{
            perpleArr = [dic valueForKey:@"guardlist"];
        }
        //
        UIImageView *linshiImgV;
        
        for (int j = 0; j < 3; j++) {
            if (j == 0) {
                linshiImgV  = [[UIImageView alloc]init];
                [imgv addSubview:linshiImgV];
            }

            UIImageView *iconImgV = [[UIImageView alloc]init];
            iconImgV.layer.masksToBounds = YES;
            if (j < perpleArr.count) {
                [iconImgV sd_setImageWithURL:[NSURL URLWithString:minstr([perpleArr[j] valueForKey:@"avatar"])]];
            }else{
                iconImgV.image = [UIImage imageNamed:@"person_kong"];
            }
            [imgv addSubview:iconImgV];
            [iconImgV mas_makeConstraints:^(MASConstraintMaker *make) {
                make.width.height.equalTo(imgv.mas_height).multipliedBy(0.375);
                make.centerY.equalTo(imgv).multipliedBy(1.475);
                make.left.equalTo(linshiImgV.mas_right).offset(10);
            }];
            linshiImgV = iconImgV;
            UIImageView *rankImgV = [[UIImageView alloc]init];
            rankImgV.image = [UIImage imageNamed:[NSString stringWithFormat:@"userlist_no%d",j+1]];
            [imgv addSubview:rankImgV];
            [rankImgV mas_makeConstraints:^(MASConstraintMaker *make) {
                make.width.height.equalTo(iconImgV).multipliedBy(1.4);
                make.centerY.equalTo(imgv).multipliedBy(1.35).offset(1);
                make.centerX.equalTo(iconImgV);
            }];
            [iconImgV layoutIfNeeded];
            iconImgV.layer.cornerRadius = iconImgV.width/2;
        }
        UIButton *rankBtn = [UIButton buttonWithType:0];
        [rankBtn addTarget:self action:@selector(rankBtnClick:) forControlEvents:UIControlEventTouchUpInside];
        rankBtn.tag = 1000+i;
        [_dataScrollV addSubview:rankBtn];
        [rankBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.left.width.height.equalTo(imgv);
        }];

    }
    NSArray *array4 = @[@"主播印象",@"个性签名",@"个人信息"];
    MASViewAttribute *bottomSpeace = rankImgView.mas_bottom;
    for (int i = 0; i < array4.count; i++) {
        UIView *lineV = [[UIView alloc]init];
        lineV.backgroundColor = normalColors;
        [_dataScrollV addSubview:lineV];
        [lineV mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(rankImgView);
            make.top.equalTo(bottomSpeace).offset(15);
            make.width.mas_equalTo(2);
            make.height.mas_equalTo(13);
        }];
        UILabel *label = [[UILabel alloc]init];
        label.text = array4[i];
        label.font = [UIFont systemFontOfSize:13];
        [_dataScrollV addSubview:label];
        [label mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerY.equalTo(lineV);
            make.left.equalTo(lineV.mas_right).offset(8);
        }];
        if (i == 0) {
            UIView *view = [[UIView alloc]init];
            [_dataScrollV addSubview:view];
            [view mas_makeConstraints:^(MASConstraintMaker *make) {
                make.left.equalTo(lineV);
                make.top.equalTo(lineV.mas_bottom).offset(5);
                make.height.mas_equalTo(26);
                make.width.equalTo(_dataScrollV).offset(-15);
            }];
            UIButton *addImpBtn = [UIButton buttonWithType:0];
            [addImpBtn setTitle:YZMsg(@"添加印象") forState:0];
            [addImpBtn setTitleColor:RGB_COLOR(@"#969696", 1) forState:0];
            addImpBtn.titleLabel.font = [UIFont systemFontOfSize:11];
            [addImpBtn addTarget:self action:@selector(addImpBtnClick) forControlEvents:UIControlEventTouchUpInside];
            addImpBtn.layer.cornerRadius = 13;
            addImpBtn.layer.masksToBounds = YES;
            [addImpBtn setBackgroundColor:RGB_COLOR(@"#f0f0f0", 1)];
            [view addSubview:addImpBtn];
            if ([_userID isEqual:[Config getOwnID]]) {
                addImpBtn.hidden = YES;
            }
            NSArray *labelArray = [dic valueForKey:@"label"];

            if (labelArray.count>0) {
                CGFloat jianju = 0;
                for (int j = 0; j < labelArray.count; j ++) {
                    UILabel *label = [[UILabel alloc]init];
                    label.font = [UIFont systemFontOfSize:11];
                    label.textAlignment = NSTextAlignmentCenter;
                    label.text = minstr([labelArray[j] valueForKey:@"name"]);
                    UIColor *color = RGB_COLOR(minstr([labelArray[j] valueForKey:@"colour"]), 1);
                    UIColor *color2 = RGB_COLOR(minstr([labelArray[j] valueForKey:@"colour2"]), 1);

                    label.textColor = [UIColor whiteColor];
//                    label.backgroundColor = color;
                    [view addSubview:label];
                    CGFloat yinxiangWidth = [[YBToolClass sharedInstance] widthOfString:label.text andFont:[UIFont systemFontOfSize:11] andHeight:26];
                    [label mas_makeConstraints:^(MASConstraintMaker *make) {
                        make.left.equalTo(view).offset(jianju);
                        make.width.mas_equalTo(yinxiangWidth + 20);
                        make.height.mas_equalTo(26);
                        make.top.equalTo(view).offset(5);
                    }];
                    jianju = yinxiangWidth+ 20 + 10 + jianju;
                    if (j == labelArray.count - 1) {
                        [addImpBtn mas_makeConstraints:^(MASConstraintMaker *make) {
                            make.left.equalTo(label.mas_right).offset(10);
                            make.height.mas_equalTo(30);
                            make.width.mas_equalTo(60+10);
                            make.top.equalTo(label);
                        }];
                    }
                    [label layoutIfNeeded];
                    UIImageView *gImgv = [[UIImageView alloc]init];
                    gImgv.image = [UIImage gradientColorImageFromColors:@[color,color2] gradientType:GradientTypeLeftToRight imgSize:label.size];
                    gImgv.layer.cornerRadius = 13;
                    gImgv.layer.masksToBounds = YES;
                    [view addSubview:gImgv];
                    [view sendSubviewToBack:gImgv];
                    [gImgv mas_makeConstraints:^(MASConstraintMaker *make) {
                        make.left.right.top.bottom.equalTo(label);
                    }];
                }
            }else{
                if ([_userID isEqual:[Config getOwnID]]) {
                    UILabel *nolabel = [[UILabel alloc]init];
                    nolabel.textColor = RGB_COLOR(@"#646464", 1);
                    nolabel.font = [UIFont systemFontOfSize:13];
                    nolabel.text = @"你还没有收到印象哦";
                    [view addSubview:nolabel];
                    [nolabel mas_makeConstraints:^(MASConstraintMaker *make) {
                        make.left.equalTo(lineV);
                        make.top.equalTo(view);
                        make.height.equalTo(view);
                    }];
                }
                [addImpBtn mas_makeConstraints:^(MASConstraintMaker *make) {
                    make.left.equalTo(view);
                    make.height.mas_equalTo(26);
                    make.width.mas_equalTo(75);
                    make.top.equalTo(view).offset(5);
                }];
            }
            if ([_userID isEqual:[Config getOwnID]]) {
                UIImageView *rightImgv = [[UIImageView alloc]init];
                rightImgv.image = [UIImage imageNamed:@"profit_right"];
                [view addSubview:rightImgv];
                [rightImgv mas_makeConstraints:^(MASConstraintMaker *make) {
                    make.centerY.equalTo(view);
                    make.right.equalTo(view).offset(-10);
                    make.width.height.mas_equalTo(13);
                }];
                UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc]initWithTarget:self action:@selector(impressGoSelf)];
                [view addGestureRecognizer:tap];
            }

            bottomSpeace = view.mas_bottom;
        }else{
            UILabel *labelllll = [[UILabel alloc]init];
            labelllll.textColor = RGB_COLOR(@"#646464", 1);
            labelllll.font = [UIFont systemFontOfSize:13];
            labelllll.numberOfLines = 0;
            [_dataScrollV addSubview:labelllll];
            [labelllll mas_makeConstraints:^(MASConstraintMaker *make) {
                make.left.equalTo(lineV);
                make.top.equalTo(lineV.mas_bottom).offset(10);
                make.height.mas_greaterThanOrEqualTo(34);
                make.width.equalTo(_dataScrollV);
            }];
            if (i == 1) {
                labelllll.text = minstr([dic valueForKey:@"signature"]);
            }else{
                labelllll.text = [NSString stringWithFormat:@"生日：%@\n\n所在地：%@",minstr([dic valueForKey:@"birthday"]),[Config location] ? [Config location] : minstr([dic valueForKey:@"city"])];
            }
            bottomSpeace = labelllll.mas_bottom;

        }
    }
    [_dataScrollV layoutIfNeeded];
    _dataScrollV.contentSize = CGSizeMake(0, _dataScrollV.height);
    if (![_userID isEqual:[Config getOwnID]]) {
        [self creatBottomView];
    }

    
    
//    UILabel *siginLabel = [[UILabel alloc]init];
//    siginLabel.textColor = [UIColor whiteColor];
//    siginLabel.text = minstr([dic valueForKey:@"signature"]);
//    siginLabel.font = [UIFont systemFontOfSize:13];
//    siginLabel.numberOfLines = 0;
//    [backView addSubview:siginLabel];
//    [siginLabel mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.left.equalTo(iconImgView2);
//        make.top.equalTo(fansBtn.mas_bottom).offset(5);
//        make.bottom.equalTo(backView);
//        make.width.equalTo(backView).offset(-15);
//    }];
//    //印象
//    UIView *impressView = [[UIView alloc]init];
//    impressView.backgroundColor = [UIColor whiteColor];
//    [collectionHeader addSubview:impressView];
//    [impressView mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.top.equalTo(iconImgView.mas_bottom).offset(2);
//        make.left.width.equalTo(collectionHeader);
//        make.height.equalTo(collectionHeader).multipliedBy(18.00/92);
//    }];
//    UILabel *impressLabel = [[UILabel alloc]init];
//    impressLabel.font = [UIFont systemFontOfSize:15];
//    impressLabel.text = YZMsg(@"主播印象");
//    [impressView addSubview:impressLabel];
//    [impressLabel mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.left.equalTo(impressView).offset(15);
//        make.top.equalTo(impressView);
//        make.height.equalTo(impressView).multipliedBy(0.5);
//    }];
//    UIFont *impressFont;
//    CGFloat speace;
//    if (IS_IPHONE_5) {
//        impressFont = [UIFont systemFontOfSize:13];
//        speace = 10;
//    }else{
//        impressFont = [UIFont systemFontOfSize:14];
//        speace = 15;
//    }
//    UIButton *addImpBtn = [UIButton buttonWithType:0];
//    [addImpBtn setTitle:YZMsg(@"+添加印象") forState:0];
//    [addImpBtn setTitleColor:normalColors forState:0];
//    addImpBtn.titleLabel.font = impressFont;
//    [addImpBtn addTarget:self action:@selector(addImpBtnClick) forControlEvents:UIControlEventTouchUpInside];
//    addImpBtn.layer.cornerRadius = 5;
//    addImpBtn.layer.masksToBounds = YES;
//    addImpBtn.layer.borderWidth = 1;
//    addImpBtn.layer.borderColor = normalColors.CGColor;
//    [impressView addSubview:addImpBtn];
//    if ([_userID isEqual:[Config getOwnID]]) {
//        addImpBtn.hidden = YES;
//    }
//    NSArray *labelArray = [dic valueForKey:@"label"];
//
//    if (labelArray.count>0) {
//        CGFloat jianju = 0;
//        for (int i = 0; i < labelArray.count; i ++) {
//            UILabel *label = [[UILabel alloc]init];
//            label.font = impressFont;
//            label.textAlignment = NSTextAlignmentCenter;
//            label.layer.cornerRadius = 5;
//            label.layer.masksToBounds = YES;
//            label.text = minstr([labelArray[i] valueForKey:@"name"]);
//            UIColor *color = RGB_COLOR(minstr([labelArray[i] valueForKey:@"colour"]), 1);
//            label.textColor = [UIColor whiteColor];
//            label.backgroundColor = color;
//            [impressView addSubview:label];
//            CGFloat yinxiangWidth = [[YBToolClass sharedInstance] widthOfString:label.text andFont:impressFont andHeight:30];
//            [label mas_makeConstraints:^(MASConstraintMaker *make) {
//                make.left.equalTo(impressView).offset(15+jianju);
//                make.width.mas_equalTo(yinxiangWidth + speace);
//                make.height.mas_equalTo(30);
//                make.top.equalTo(impressLabel.mas_bottom);
//            }];
//            jianju = yinxiangWidth+ speace + 10 + jianju;
//            if (i == labelArray.count - 1) {
//                [addImpBtn mas_makeConstraints:^(MASConstraintMaker *make) {
//                    make.left.equalTo(label.mas_right).offset(15);
//                    make.height.mas_equalTo(30);
//                    make.width.mas_equalTo(60+speace);
//                    make.top.equalTo(label);
//                }];
//            }
//        }
//    }else{
//        [addImpBtn mas_makeConstraints:^(MASConstraintMaker *make) {
//            make.left.equalTo(impressView).offset(15);
//            make.height.mas_equalTo(30);
//            make.width.mas_equalTo(80);
//            make.top.equalTo(impressLabel.mas_bottom);
//        }];
//    }
//    //排行
//    UIView *rankView = [[UIView alloc]init];
//    rankView.backgroundColor = [UIColor whiteColor];
//    [collectionHeader addSubview:rankView];
//    [rankView mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.left.width.equalTo(collectionHeader);
//        make.top.equalTo(impressView.mas_bottom).offset(3);
//        make.bottom.equalTo(collectionHeader).offset(-34);
//    }];
//    NSArray *rankImgArr = @[@"person_rank",@"person_shouhu"];
//    NSArray *rankTitleArr = @[[NSString stringWithFormat:@"%@贡献榜",[common name_votes]],YZMsg(@"守护榜")];
//    for (int i = 0; i < rankImgArr.count; i++) {
//        UIView *viewww = [[UIView alloc]init];
//        [rankView addSubview:viewww];
//        if (i == 0) {
//            [viewww mas_makeConstraints:^(MASConstraintMaker *make) {
//                make.top.left.width.equalTo(rankView);
//                make.height.equalTo(rankView).multipliedBy(0.5);
//            }];
//        }else{
//            [viewww mas_makeConstraints:^(MASConstraintMaker *make) {
//                make.bottom.left.width.equalTo(rankView);
//                make.height.equalTo(rankView).multipliedBy(0.5);
//            }];
//
//            UIView *rankLine = [[UIView alloc]init];
//            rankLine.backgroundColor = RGB_COLOR(@"#f4f5f6", 1);
//            [rankView addSubview:rankLine];
//            [rankLine mas_makeConstraints:^(MASConstraintMaker *make) {
//                make.center.width.equalTo(rankView);
//                make.height.mas_equalTo(1);
//            }];
//        }
//        UIImageView *imageView = [[UIImageView alloc]init];
//        imageView.image = [UIImage imageNamed:rankImgArr[i]];
//        [viewww addSubview:imageView];
//        [imageView mas_makeConstraints:^(MASConstraintMaker *make) {
//            make.left.equalTo(viewww).offset(15);
//            make.centerY.equalTo(viewww);
//            make.height.equalTo(viewww).multipliedBy(0.4);
//            make.width.equalTo(imageView.mas_height).multipliedBy(1);
//        }];
//        UILabel *label = [[UILabel alloc]init];
//        label.font = [UIFont systemFontOfSize:15];
//        label.text = rankTitleArr[i];
//        [viewww addSubview:label];
//        [label mas_makeConstraints:^(MASConstraintMaker *make) {
//            make.left.equalTo(imageView.mas_right).offset(10);
//            make.centerY.equalTo(imageView);
//        }];
//        UIImageView *rightImgView = [[UIImageView alloc]init];
//        rightImgView.image = [UIImage imageNamed:@"person_right"];
//        [viewww addSubview:rightImgView];
//        [rightImgView mas_makeConstraints:^(MASConstraintMaker *make) {
//            make.right.equalTo(viewww).offset(-5);
//            make.centerY.equalTo(viewww);
//            make.height.equalTo(viewww).multipliedBy(0.4);
//            make.width.equalTo(imageView.mas_height);
//        }];
//        NSArray *perpleArr;
//        if (i == 0) {
//            perpleArr = [dic valueForKey:@"contribute"];
//        }else{
//            perpleArr = [dic valueForKey:@"guardlist"];
//        }
//        int maxPerple = perpleArr.count > 3 ? 3:(int)perpleArr.count;
//        for (int i = 0; i < maxPerple; i ++ ) {
//            UIImageView *icon = [[UIImageView alloc]init];
//            [icon sd_setImageWithURL:[NSURL URLWithString:minstr([perpleArr[i] valueForKey:@"avatar"])] placeholderImage:[UIImage imageNamed:@"bg1"]];
//            icon.layer.cornerRadius = 15;
//            icon.layer.masksToBounds = YES;
//            icon.layer.borderWidth = 1;
//            [viewww addSubview:icon];
//            [icon mas_makeConstraints:^(MASConstraintMaker *make) {
//                make.width.height.mas_equalTo(30);
//                make.centerY.equalTo(viewww);
//            }];
//            if (i == 0) {
//                [icon mas_updateConstraints:^(MASConstraintMaker *make) {
//                    make.right.equalTo(rightImgView.mas_left).offset(-40*(maxPerple -1));
//                }];
//                icon.layer.borderColor= RGB_COLOR(@"#ffdd00", 1).CGColor;
//            }
//            if (i == 1) {
//                [icon mas_updateConstraints:^(MASConstraintMaker *make) {
//                    make.right.equalTo(rightImgView.mas_left).offset(-40*(maxPerple -2));
//                }];
//                icon.layer.borderColor= RGB_COLOR(@"#cbd4da", 1).CGColor;
//
//            }
//            if (i == 2) {
//                [icon mas_updateConstraints:^(MASConstraintMaker *make) {
//                    make.right.equalTo(rightImgView.mas_left).offset(-40*(maxPerple -3));
//                }];
//                icon.layer.borderColor= RGB_COLOR(@"#ac6a00", 1).CGColor;
//
//            }
//
//        }
//        UIButton *rankBtn = [UIButton buttonWithType:0];
//        [rankBtn addTarget:self action:@selector(rankBtnClick:) forControlEvents:UIControlEventTouchUpInside];
//        rankBtn.tag = 1000+i;
//        [viewww addSubview:rankBtn];
//        [rankBtn mas_makeConstraints:^(MASConstraintMaker *make) {
//            make.top.left.width.height.equalTo(viewww);
//        }];
//    }
//    //视频+直播
//    segmentView = [[UIView alloc]init];
//    segmentView.backgroundColor = [UIColor whiteColor];
//    [collectionHeader addSubview:segmentView];
//    [segmentView mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.top.equalTo(rankView.mas_bottom).offset(4);
//        make.left.width.bottom.equalTo(collectionHeader);
//    }];
//
//    UIButton *videoBtn = [UIButton buttonWithType:0];
//    [videoBtn setTitle:[NSString stringWithFormat:@"视频 %@",minstr([dic valueForKey:@"videonums"])] forState:0];
//    [videoBtn setTitleColor:[UIColor blackColor] forState:0];
//    videoBtn.titleLabel.font = [UIFont systemFontOfSize:14];
//    [videoBtn addTarget:self action:@selector(live_videoSwitch:) forControlEvents:UIControlEventTouchUpInside];
//    videoBtn.tag = 1213;
//    [segmentView addSubview:videoBtn];
//    [videoBtn mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.centerX.equalTo(segmentView).multipliedBy(0.5);
//        make.height.equalTo(segmentView);
//        make.centerY.equalTo(segmentView);
//    }];
//
//    UIButton *liveBtn = [UIButton buttonWithType:0];
//    [liveBtn setTitle:[NSString stringWithFormat:@"直播 %@",minstr([dic valueForKey:@"livenums"])] forState:0];
//    [liveBtn setTitleColor:[UIColor blackColor] forState:0];
//    liveBtn.titleLabel.font = [UIFont systemFontOfSize:14];
//    [liveBtn addTarget:self action:@selector(live_videoSwitch:) forControlEvents:UIControlEventTouchUpInside];
//    liveBtn.tag = 1214;
//    [segmentView addSubview:liveBtn];
//    [liveBtn mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.centerX.equalTo(segmentView).multipliedBy(1.5);
//        make.height.equalTo(segmentView);
//        make.centerY.equalTo(segmentView);
//    }];
//    switchLine = [[UIView alloc]init];
//    switchLine.backgroundColor = normalColors;
//    [segmentView addSubview:switchLine];
//    [switchLine mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.width.mas_equalTo(10);
//        make.height.mas_equalTo(2);
////        make.centerX.equalTo(liveBtn);
//        make.bottom.equalTo(segmentView).offset(-2);
//        make.left.equalTo(videoBtn.mas_left).offset(10);
//    }];
}
- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section{
    if (isVideo) {
        return videoArray.count;
    }
    return liveArray.count;
}
-(UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath{
    if (isVideo) {
        mineVideoCell *cell = (mineVideoCell *)[collectionView dequeueReusableCellWithReuseIdentifier:@"mineVideoCELL" forIndexPath:indexPath];
        cell.model = [[NearbyVideoModel alloc]initWithDic:videoArray[indexPath.row]];
        return cell;

    }else{
        personLiveCell *cell = (personLiveCell *)[collectionView dequeueReusableCellWithReuseIdentifier:@"personLiveCELL" forIndexPath:indexPath];
        cell.model = [[LiveNodeModel alloc]initWithDic:liveArray[indexPath.item]];
        return cell;
    }
    
}
- (void) collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath{
    if (isVideo) {
        mineVideoCell *cell = (mineVideoCell *)[collectionView cellForItemAtIndexPath:indexPath];
        LookVideo *video = [[LookVideo alloc]init];
        
        video.fromWhere = @"myVideoV";
        video.curentIndex = indexPath.row;
        video.videoList = videoArray;
        video.pages = videoPage;
        video.firstPlaceImage = cell.thumbImgView.image;
        video.requestUrl = [NSString stringWithFormat:@"%@/?service=video.gethomevideo&uid=%@&touid=%@",purl,[Config getOwnID],[Config getOwnID]];
        video.block = ^(NSMutableArray *array, NSInteger page,NSInteger index) {
            self->videoPage = (int)page;
            self->videoArray = array;
            [self->personCollection reloadData];
            [self->personCollection scrollToItemAtIndexPath:[NSIndexPath indexPathForItem:index inSection:0] atScrollPosition:UICollectionViewScrollPositionBottom animated:NO];
        };
        video.hidesBottomBarWhenPushed = YES;
        [[MXBADelegate sharedAppDelegate] pushViewController:video animated:YES];

    }else{
        NSDictionary *subdics = liveArray[indexPath.item];
        [MBProgressHUD showMessage:@""];

        [YBToolClass postNetworkWithUrl:@"User.getAliCdnRecord" andParameter:@{@"id":minstr([subdics valueForKey:@"id"])} success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
            [MBProgressHUD hideHUD];

            if (code == 0) {
                NSDictionary *userDic = [NSDictionary dictionaryWithObjectsAndKeys:minstr([self->infoDic valueForKey:@"user_nicename"]),@"name",minstr([self->infoDic valueForKey:@"avatar"]),@"icon",minstr([self->infoDic valueForKey:@"id"]),@"id",minstr([self->infoDic valueForKey:@"level_anchor"]),@"level", nil];
                hietoryPlay *history = [[hietoryPlay alloc]init];
                history.url = [[info firstObject] valueForKey:@"url"];
                history.selectDic = userDic;
    //            [self presentViewController:history animated:YES completion:nil];
                [self.navigationController pushViewController:history animated:YES];

            }else{
                [MBProgressHUD showError:msg];
            }
        } fail:^{
            [MBProgressHUD hideHUD];
        }];
    }
}
-(CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath{
    if (isVideo) {
        return CGSizeMake((_window_width-2)/3, (_window_width-2)/3/25*33);
    }else{
        return CGSizeMake(_window_width, 50);

    }
}

#pragma mark ================ collectionview头视图 ===============


- (UICollectionReusableView *)collectionView:(UICollectionView *)collectionView viewForSupplementaryElementOfKind:(NSString *)kind atIndexPath:(NSIndexPath *)indexPath{
    UICollectionReusableView *header = [collectionView dequeueReusableSupplementaryViewOfKind:UICollectionElementKindSectionHeader withReuseIdentifier:@"hotHeaderV" forIndexPath:indexPath];
    header.backgroundColor = [UIColor whiteColor];
    [header addSubview:collectionHeader];
    return header;

}
//添加印象
- (void)addImpBtnClick{
    impressVC *vc = [[impressVC alloc]init];
    vc.isAdd = YES;
    vc.touid = _userID;
    [self.navigationController pushViewController:vc animated:YES];
}
//贡献榜
- (void)rankBtnClick:(UIButton *)sender{
    if (sender.tag == 1000) {
        //贡献榜
        YBWebViewController *rank = [[YBWebViewController alloc]init];
        rank.urls = [NSString stringWithFormat:@"%@/Appapi/contribute/index?uid=%@",WebUrl,self.userID];
        [self.navigationController pushViewController:rank animated:YES];
    }else{
        //守护榜
        guardRankVC *rank = [[guardRankVC alloc]init];
        rank.liveUID = self.userID;
        [self.navigationController pushViewController:rank animated:YES];
    }
}
//切换直播视频
- (void)live_videoSwitch:(UIButton *)sender{
    [UIView animateWithDuration:0.3 animations:^{
        [self->switchLine mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(sender.mas_left).offset(10);
            make.width.mas_equalTo(10);
            make.height.mas_equalTo(2);
            make.bottom.equalTo(self->segmentView).offset(-2);
        }];
    }];

    if (sender.tag == 1213) {
        //视频
        isVideo = YES;
    }else{
        //直播
        isVideo = NO;
    }
    [personCollection reloadData];
}
#pragma mark ================ scrollviewDelegate ===============
- (void)scrollViewDidScroll:(UIScrollView *)scrollView{
//    if (scrollView.contentOffset.y > 64+statusbarHeight) {
//        naviView.backgroundColor = RGB_COLOR(@"#ffffff", 1);
//        [returnBtn setImage:[UIImage imageNamed:@"person_back_black"] forState:0];
//        [shareBtn setImage:[UIImage imageNamed:@"person_share_black"] forState:0];
//        titleLabel.text = minstr(self.chatname);
//    }else{
//        naviView.backgroundColor = RGB_COLOR(@"#ffffff", scrollView.contentOffset.y/(64.00000+statusbarHeight));
//        [returnBtn setImage:[UIImage imageNamed:@"person_back_white"] forState:0];
//        [shareBtn setImage:[UIImage imageNamed:@"person_share_white"] forState:0];
//        titleLabel.text = @"";
//    }
    
}
#pragma 粉丝 关注
- (void)fansOrFollowBtnClick:(UIButton *)sender{
    if (sender.tag == 181221) {
        fansViewController *fans = [[fansViewController alloc]init];
        fans.fensiUid = _userID;
        [self.navigationController pushViewController:fans animated:YES];
    }else{
        attrViewController *att = [[attrViewController alloc]init];
        att.guanzhuUID = _userID;
        [self.navigationController pushViewController:att animated:YES];
    }
}
#pragma mark ============顶部选项卡点击=============

- (void)itemBUttonCLick:(UIButton *)sender{
    if (sender.selected) {
        return;
    }
    switchLine.centerX = sender.centerX;
    for (UIButton *button in itemButtonArray) {
        if (button == sender) {
            button.selected = YES;
        }else{
            button.selected = NO;
        }
    }
    if (sender == videoButton) {
        //视频
        if (!personCollection) {
            [self creatCollectionView];
        }
        isVideo = YES;
        [self.dtView removeFromSuperview];
        _dataScrollV.hidden = YES;
        personCollection.hidden = NO;
        [personCollection reloadData];
    }else if (sender == liveButton) {
        //直播
        if (!personCollection) {
            [self creatCollectionView];
        }
        isVideo = NO;
        _dataScrollV.hidden = YES;
        personCollection.hidden = NO;
        [personCollection reloadData];
        [self.dtView removeFromSuperview];

    }else if (sender == dynamicButton){
        [self.view addSubview:self.dtView];
        [self.dtView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.right.equalTo(self.view);
            make.top.equalTo(self->collectionHeader.mas_bottom);
            make.bottom.equalTo(self.view).offset([self->_userID isEqual:[Config getOwnID]] ? 0 : -(40+ShowDiff));
        }];

    } else{
        //资料
        [self.dtView removeFromSuperview];
        personCollection.hidden = YES;
        _dataScrollV.hidden = NO;

    }
}
//
- (userCenterDTview *)dtView{
    if (!_dtView) {
        _dtView = [[userCenterDTview alloc]initWithFrame:CGRectMake(0, 0, _window_width, _window_height-64-ShowDiff) andTouserID:_userID andRequestUrl:@"Dynamic.getHomeDynamic"];
    }
    return _dtView;
}

//创建collectionview
- (void)creatCollectionView{
    UICollectionViewFlowLayout *flow = [[UICollectionViewFlowLayout alloc]init];
    flow.scrollDirection = UICollectionViewScrollDirectionVertical;
    flow.minimumLineSpacing = 0;
    flow.minimumInteritemSpacing = 0;
    personCollection = [[UICollectionView alloc]initWithFrame:CGRectMake(0,0, _window_width, _window_height-ShowDiff-40) collectionViewLayout:flow];
    personCollection.delegate   = self;
    personCollection.dataSource = self;
    personCollection.backgroundColor = [UIColor whiteColor];
    [self.view addSubview:personCollection];
    [personCollection mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.equalTo(self.view);
        make.top.equalTo(self->collectionHeader.mas_bottom);
        make.bottom.equalTo(self.view).offset([self->_userID isEqual:[Config getOwnID]] ? 0 : -(40+ShowDiff));
    }];

    [personCollection registerNib:[UINib nibWithNibName:@"personLiveCell" bundle:nil] forCellWithReuseIdentifier:@"personLiveCELL"];
    [personCollection registerNib:[UINib nibWithNibName:@"mineVideoCell" bundle:nil] forCellWithReuseIdentifier:@"mineVideoCELL"];
    [personCollection registerClass:[UICollectionReusableView class] forSupplementaryViewOfKind:UICollectionElementKindSectionHeader withReuseIdentifier:@"hotHeaderV"];

    if (@available(iOS 11.0, *)) {
        personCollection.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    } else {
        // Fallback on earlier versions
        self.automaticallyAdjustsScrollViewInsets = NO;
    }

    personCollection.mj_footer = [MJRefreshBackNormalFooter footerWithRefreshingBlock:^{
        if (self->isVideo) {
            self->videoPage++;
            [self pullVideoList];
        }else{
            self->livePage ++;
            [self pullInternet];
        }
    }];

}



#pragma mark ============进入直播间=============
- (void)domoviePlay{
    for (UIViewController *tempVc in self.navigationController.viewControllers) {
        if ([tempVc isKindOfClass:[moviePlay class]]) {
            temp = (moviePlay *)tempVc;
        }
    }
    if (temp) {
        DLog(@"%@",temp.playDoc) ;
        if ([minstr([temp.playDoc valueForKey:@"uid"]) isEqual:self.userID]) {
            [self.navigationController popToViewController:temp animated:YES];
        }else{
            [self goNewMoviePlay];
        }
    }
    else{
        [self goNewMoviePlay];
    }

}
- (void)goNewMoviePlay{
    [YBToolClass postNetworkWithUrl:@"Live.getLiveInfo" andParameter:@{@"liveuid":_userID} success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        if (code == 0) {
            self->selectedDic = [info firstObject];
            [self checklive:[self->selectedDic valueForKey:@"stream"] andliveuid:[self->selectedDic valueForKey:@"uid"]];
        }else{
            [MBProgressHUD showError:msg];
        }
        
    } fail:^{
        
    }];

}
-(void)checklive:(NSString *)stream andliveuid:(NSString *)liveuid{
    
    NSString *url = [purl stringByAppendingFormat:@"?service=Live.checkLive"];
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:[NSURL URLWithString:url]];
    request.timeoutInterval = 5.0;
    request.HTTPMethod = @"post";
    NSString *param = [NSString stringWithFormat:@"uid=%@&token=%@&liveuid=%@&stream=%@",[Config getOwnID],[Config getOwnToken],liveuid,stream];
    request.HTTPBody = [param dataUsingEncoding:NSUTF8StringEncoding];
    NSURLResponse *response;
    NSError *error;
    NSData *backData = [NSURLConnection sendSynchronousRequest:request returningResponse:&response error:&error];
    if (error) {
        [MBProgressHUD showError:@"无网络"];
    }
    else{
        
        
        NSDictionary *dic = [NSJSONSerialization JSONObjectWithData:backData options:NSJSONReadingMutableContainers error:nil];
        NSNumber *number = [dic valueForKey:@"ret"];
        
        if([number isEqualToNumber:[NSNumber numberWithInt:200]])
        {
            NSArray *data = [dic valueForKey:@"data"];
            NSString *code = [NSString stringWithFormat:@"%@",[data valueForKey:@"code"]];
            if([code isEqual:@"0"])
            {
                NSDictionary *info = [[data valueForKey:@"info"] firstObject];
                NSString *type = [NSString stringWithFormat:@"%@",[info valueForKey:@"type"]];
                
                type_val =  [NSString stringWithFormat:@"%@",[info valueForKey:@"type_val"]];
                livetype =  [NSString stringWithFormat:@"%@",[info valueForKey:@"type"]];
                _sdkType = minstr([info valueForKey:@"live_sdk"]);
                
                if ([type isEqual:@"0"]) {
                    [self pushMovieVC];
                }
                else if ([type isEqual:@"1"]){
                    NSString *_MD5 = [NSString stringWithFormat:@"%@",[info valueForKey:@"type_msg"]];
                    //密码
                    md5AlertController = [UIAlertController alertControllerWithTitle:YZMsg(@"提示") message:YZMsg(@"该房间为密码房间") preferredStyle:UIAlertControllerStyleAlert];
                    //添加一个取消按钮
                    [md5AlertController addAction:[UIAlertAction actionWithTitle:YZMsg(@"取消") style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
                        [self.navigationController popViewControllerAnimated:YES];
                        [self dismissViewControllerAnimated:NO completion:nil];
                    }]];
                    
                    //在AlertView中添加一个输入框
                    [md5AlertController addTextFieldWithConfigurationHandler:^(UITextField * _Nonnull textField) {
                        
                        textField.placeholder = @"请输入密码";
                    }];
                    
                    //添加一个确定按钮 并获取AlertView中的第一个输入框 将其文本赋值给BUTTON的title
                    [md5AlertController addAction:[UIAlertAction actionWithTitle:YZMsg(@"确定") style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
                        UITextField *alertTextField = md5AlertController.textFields.firstObject;
                        //                        [self checkMD5WithText:envirnmentNameTextField.text andMD5:_MD5];
                        //输出 检查是否正确无误
                        DLog(@"你输入的文本%@",alertTextField.text);
                        if ([_MD5 isEqualToString:[self stringToMD5:alertTextField.text]]) {
                            [self pushMovieVC];
                        }else{
                            alertTextField.text = @"";
                            [MBProgressHUD showError:YZMsg(@"密码错误")];
                            [self presentViewController:md5AlertController animated:true completion:nil];
                            return ;
                        }
                        
                    }]];
                    
                    
                    //present出AlertView
                    dispatch_async(dispatch_get_main_queue(), ^{
                        [self presentViewController:md5AlertController animated:true completion:nil];
                    });
                }
                else if ([type isEqual:@"2"] || [type isEqual:@"3"]){
                    UIAlertController *alertContro = [UIAlertController alertControllerWithTitle:YZMsg(@"提示") message:minstr([info valueForKey:@"type_msg"]) preferredStyle:UIAlertControllerStyleAlert];
                    UIAlertAction *cancleAction = [UIAlertAction actionWithTitle:YZMsg(@"取消") style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
                        [self.navigationController popViewControllerAnimated:YES];
                        [self dismissViewControllerAnimated:NO completion:nil];
                        
                    }];
                    [alertContro addAction:cancleAction];
                    UIAlertAction *sureAction = [UIAlertAction actionWithTitle:YZMsg(@"确定") style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
                        [self doCoast];
                    }];
                    [alertContro addAction:sureAction];
                    dispatch_async(dispatch_get_main_queue(), ^{
                        [self presentViewController:alertContro animated:YES completion:nil];
                    });
                    
                }
                
            }
            else{
                NSString *msg = [NSString stringWithFormat:@"%@",[data valueForKey:@"msg"]];
                [MBProgressHUD showError:msg];
            }
        }
        
    }
    
}
-(void)pushMovieVC{
    if (temp) {
        NSDictionary *dic = @{
                              @"dic":selectedDic,
                              @"type_val":type_val,
                              @"livetype":livetype,
                              @"sdkType":_sdkType
                              };
        [[NSNotificationCenter defaultCenter] postNotificationName:@"changePlayRoom" object:nil userInfo:dic];
        [self.navigationController popToViewController:temp animated:YES];

    }else{
        moviePlay *player = [[moviePlay alloc]init];
        player.scrollarray = nil;
        player.scrollindex = 0;
        player.playDoc = selectedDic;
        player.type_val = type_val;
        player.livetype = livetype;
        player.sdkType = _sdkType;
        [[MXBADelegate sharedAppDelegate] pushViewController:player animated:YES];
    }
}
- (NSString *)stringToMD5:(NSString *)str
{
    
    //1.首先将字符串转换成UTF-8编码, 因为MD5加密是基于C语言的,所以要先把字符串转化成C语言的字符串
    const char *fooData = [str UTF8String];
    
    //2.然后创建一个字符串数组,接收MD5的值
    unsigned char result[CC_MD5_DIGEST_LENGTH];
    
    //3.计算MD5的值, 这是官方封装好的加密方法:把我们输入的字符串转换成16进制的32位数,然后存储到result中
    CC_MD5(fooData, (CC_LONG)strlen(fooData), result);
    /**
     第一个参数:要加密的字符串
     第二个参数: 获取要加密字符串的长度
     第三个参数: 接收结果的数组
     */
    
    //4.创建一个字符串保存加密结果
    NSMutableString *saveResult = [NSMutableString string];
    
    //5.从result 数组中获取加密结果并放到 saveResult中
    for (int i = 0; i < CC_MD5_DIGEST_LENGTH; i++) {
        [saveResult appendFormat:@"%02x", result[i]];
    }
    /*
     x表示十六进制，%02X  意思是不足两位将用0补齐，如果多余两位则不影响
     DLog("%02X", 0x888);  //888
     DLog("%02X", 0x4); //04
     */
    return saveResult;
}
//执行扣费
-(void)doCoast{
    [YBToolClass postNetworkWithUrl:@"Live.roomCharge" andParameter:@{@"liveuid":minstr([selectedDic valueForKey:@"uid"]),@"stream":minstr([selectedDic valueForKey:@"stream"])} success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        if(code == 0)
        {
            [self pushMovieVC];
            //计时扣费
            
        }
        
    } fail:^{
    }];
    
}
- (void)impressGoSelf{
    impressVC *vc = [[impressVC alloc]init];
    vc.isAdd = NO;
    vc.touid = @"0";
    [[MXBADelegate sharedAppDelegate] pushViewController:vc animated:YES];

}
#pragma mark ============店铺主页=============
- (void)doUserShoreHome{
    shopDetailVC *store = [[shopDetailVC alloc]init];
    store.toUserID = _userID;
    [[MXBADelegate sharedAppDelegate] pushViewController:store animated:YES];
}
@end
