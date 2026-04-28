//
//  NEWPlayViewController.m
//  yunbaolive
//
//  Created by mac on 2020/8/24.
//  Copyright © 2020 cat. All rights reserved.
//

#import "NEWPlayViewController.h"
#import "ZQPlayerMaskView.h"
#import "ZQPlayerLandSpaceViewController.h"
#import "ZYTabBar.h"
#import "AppDelegate.h"
#import <AVFoundation/AVAsset.h>
#import <AVFoundation/AVAssetImageGenerator.h>
#import <AVFoundation/AVTime.h>
#import "tableTopHeaderView.h"
#import "WealfaTabCell.h"
//#import <AVAsset.h>
@interface NEWPlayViewController ()<ZQPlayerDelegate,UITableViewDelegate,UITableViewDataSource>
/** 视频播放器*/
@property (nonatomic, strong) ZQPlayerMaskView *playerMaskView;
@property (nonatomic,strong)UIView * PlaymaskView;
@property (nonatomic,strong)UIImageView * maskImg;
@property (nonatomic,strong)UILabel * maskLab;
@property (nonatomic,strong)NSDictionary * detailsDic;
@property (nonatomic,strong)NSDictionary * userDic;
@property (nonatomic,strong)NSString * isVip;
@property (nonatomic,strong)NSString * watch_times;
@property (nonatomic,strong)NSArray * recommlist;

@property (nonatomic,strong)UITableView * tableV;
@property (nonatomic,strong)NSMutableArray * dataSout;
@property (nonatomic,strong)UIView * topView;
@property (nonatomic,strong)tableTopHeaderView * heardView;

@end

@implementation NEWPlayViewController
- (void)hideTabBar {
    if (self.tabBarController.tabBar.hidden == YES) {
        return;
    }
    self.tabBarController.tabBar.hidden = YES;
    ZYTabBar *tabbar = (ZYTabBar *)self.tabBarController.tabBar;
    tabbar.plusBtn.hidden = YES;
}
- (void)showTabBar
{
    if (self.tabBarController.tabBar.hidden == NO){
        return;
    }
    self.tabBarController.tabBar.hidden = NO;
    ZYTabBar *tabbar = (ZYTabBar *)self.tabBarController.tabBar;
    tabbar.plusBtn.hidden = NO;
}
-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:YES];
    [UIApplication sharedApplication].statusBarStyle =  UIStatusBarStyleLightContent;
    [UIApplication sharedApplication].statusBarHidden = NO;
    [self hideTabBar];
}
-(void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    [UIApplication sharedApplication].statusBarStyle = UIStatusBarStyleDefault;
    AppDelegate * delegate = (AppDelegate *)[UIApplication sharedApplication].delegate;
    delegate.allowRotate = NO;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor blackColor];
    AppDelegate * delegate = (AppDelegate *)[UIApplication sharedApplication].delegate;
    delegate.allowRotate = YES;
    UIView * vv = [[UIView alloc]init];
       vv.backgroundColor =  UIColor.whiteColor;
       [self.view addSubview:vv];
       [vv mas_makeConstraints:^(MASConstraintMaker *make) {
           make.left.mas_equalTo(0);
           make.right.mas_equalTo(0);
           make.height.mas_equalTo(300);
           make.bottom.mas_equalTo(0);
       }];
    __block NEWPlayViewController *weakSelf = self;
    self.heardView = (tableTopHeaderView *)[[[NSBundle mainBundle] loadNibNamed:@"tableTopHeaderView" owner:nil options:nil] lastObject];
        self.heardView.headTopBlock = ^{
            PlayTJAlert * pAlert =(PlayTJAlert *)[[[NSBundle mainBundle] loadNibNamed:@"PlayTJAlert" owner:nil options:nil] lastObject];
            pAlert.frame = CGRectMake(0, 0, Screen_width, Screen_height);
             [[UIApplication sharedApplication].keyWindow addSubview:pAlert];
            pAlert.ShareBlock = ^{
              //分享
                NewShareView *ShareView = (NewShareView *)[[[NSBundle mainBundle] loadNibNamed:@"NewShareView" owner:nil options:nil] lastObject];
                   ShareView.frame = CGRectMake(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT);
                NSString * urlstr = [Config getavatar];
                NSURL * url = [NSURL URLWithString:urlstr];
                ShareView.otherView.hidden = YES;
                [ShareView.iconIMg sd_setImageWithURL:url placeholderImage:[UIImage imageNamed:@"default_head"]];
                [[UIApplication sharedApplication].keyWindow addSubview:ShareView];
            };
            pAlert.vipBlock = ^{
                NSString * webUrl = [NSString stringWithFormat:@"%@wap/funpay/buyvips?uid=%@&token=%@&mobile=%@",h5url,[Config getOwnID],[Config getOwnToken],[Config getphoneNubmer]];
                YBWebViewController *VC = [[YBWebViewController alloc]init];
                VC.titles =@"充值";
                VC.urls = webUrl;
                VC.itemID = @"1000";
                VC.isvip =@"9988";
                [[MXBADelegate sharedAppDelegate] pushViewController:VC animated:YES];
                VC.wkwebBlock = ^{
                    [weakSelf gethvideoDetail];
                };
            };
            pAlert.closeBlock = ^{
                [pAlert removeFromSuperview];
            };
        
        };
        self.heardView.tuiguangView.layer.masksToBounds = YES;
        self.heardView.tuiguangView.layer.cornerRadius = 25;
        self.view.backgroundColor = UIColor.blackColor;
        // Do any additional setup after loading the view.
        [self.view addSubview:self.tableV];
       self.recommlist = [[NSArray alloc]init];
       self.userDic = [[NSDictionary alloc]init];
       self.detailsDic = [[NSDictionary alloc]init];
    
    
    [self gethvideoDetail];
    // Do any additional setup after loading the view.
    // 视频播放
    _playerMaskView = [[ZQPlayerMaskView alloc] initWithFrame:CGRectMake(0, 100, self.view.frame.size.width, self.view.frame.size.width*0.56)];
    _playerMaskView.delegate = self;
    _playerMaskView.isWiFi = YES; // 是否允许自动加载，
    [self.view addSubview:_playerMaskView];
     __block NEWPlayViewController *strongBlock = self;
    _playerMaskView.backBtnBlock = ^{
        [_playerMaskView.player stop];
        [strongBlock.navigationController popViewControllerAnimated:YES];
    };
    _playerMaskView.TImeBlock = ^(CGFloat timef) {
       
            [strongBlock addViewPlayNumber];
           
    };
    [_playerMaskView mas_makeConstraints:^(MASConstraintMaker *make) {
       make.left.right.equalTo(self.view);
       make.top.mas_equalTo(IS_IPHONE_SB_H);
       make.height.mas_equalTo(200);
    }];
//    [_tableV mas_remakeConstraints:^(MASConstraintMaker *make) {
//        make.top.mas_equalTo(self.playerMaskView.mas_bottom).offset(5);
//        make.left.mas_equalTo(0);
//        make.right.mas_equalTo(0);
//        make.bottom.mas_equalTo(-IS_IPHONE_TAB_H);
//    }];
}
- (void)ZQPlayerCurrentTime:(ZQPlayer *)player currentTime:(CGFloat)time{
    NSLog(@"播放时调用 =%f",time);
    NSInteger firsttimes = (NSInteger)time;
    if (firsttimes ==1) {
        [self addViewPlayNumber];
    }
}
#pragma mark - 增加视频播放次数
-(void)addViewPlayNumber{
     NSLog(@"视频开始播放，进行扣除次数！");
    //http://8.210.69.2/appapi/?service=video.addViews&uid=37189&hvideoid=1
    NSString * url = [NSString stringWithFormat:@"video.addViews&uid=%@&hvideoid=%@",[Config getOwnID],self.hvideoid];
    [YBToolClass postFLNetworkWithUrl:url andParameter:nil success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        
    } fail:^{
        
    }];
}
// 获取视频详情
-(void)gethvideoDetail{
    NSLog(@"hvideoid = %@",self.hvideoid);
    NSString * urlstr = [NSString stringWithFormat:@"video.gethvideoDetail&uid=%@&hvideoid=%@",[Config getOwnID],self.hvideoid];
    [MBProgressHUD showMessage:@""];
    [YBToolClass postFLNetworkWithUrl:urlstr andParameter:nil success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        [MBProgressHUD hideHUD];
        NSLog(@"获取视频详情 = %@",info);
        NSDictionary * dicinfo = info;
        self.detailsDic = [dicinfo objectForKey:@"details"];
        NSString * ispayfree = [self.detailsDic objectForKey:@"is_payfree"];//1vip视频0免费视频
        self.userDic = [dicinfo objectForKey:@"user"];
        self.recommlist = [dicinfo objectForKey:@"recommlist"];
        self.isVip = [self.userDic objectForKey:@"is_vip"];
//        self.isVip =@"1";
        self.watch_times = [self.userDic objectForKey:@"watch_times"];
        self.playerMaskView.titleLab.text = [self.detailsDic objectForKey:@"title"];
        dispatch_async(dispatch_get_main_queue(), ^{
//            self.titleLab.text = [self.detailsDic objectForKey:@"title"];
            self.heardView.title.text = [self.detailsDic objectForKey:@"title"];
            self.heardView.shengyulab.text = [NSString stringWithFormat:@"当前播放剩余%@次",self.watch_times];
            NSString * bofangliang = [NSString stringWithFormat:@"%@播放量    %@",[self.detailsDic objectForKey :@"views"],[self.detailsDic objectForKey:@"create_time"]];
            [self.heardView.likebtn setTitle:bofangliang forState:UIControlStateNormal];
            NSString * videourl = [NSString stringWithFormat:@"%@",[self.detailsDic objectForKey:@"video_url"]];
            if ([ispayfree intValue]==1) {
                //会员
                if ([self.isVip intValue]==1) {
                    //我是会员
//                    self.PlaymaskView.hidden = YES;
                }else{
                    videourl = @"";
                    [self.playerMaskView.backgroundImage setYy_imageURL:[NSURL URLWithString:[self.detailsDic objectForKey:@"face_img"]]];
                    self.playerMaskView.backtitleLab.text =@"vip会员可免费观看！";
                }
            }else{
                //免费
                if ([self.isVip intValue]==1) {
                     self.heardView.tuiguangView.hidden = YES;
                }else{
                    if ([self.watch_times intValue]==0) {
                        videourl = @"";
                        [self.playerMaskView.backgroundImage setYy_imageURL:[NSURL URLWithString:[self.detailsDic objectForKey:@"face_img"]]];
                        self.playerMaskView.backtitleLab.text =@"当前观影次数已达上限！";
                    }else{
//                        self.PlaymaskView.hidden = YES;
                    }
                }
            }
            if ([self.isVip intValue]==1) {
                self.heardView.tuiguangView.hidden = YES;
            }
         // 网络视频
            [self.playerMaskView playWithVideoUrl:videourl];
            [self.tableV reloadData];
        });
    } fail:^{
        
    }];
}

#pragma mark - Tableviewdelegate
-(NSInteger) numberOfSectionsInTableView:(UITableView *)tableView
{
    return 1;
}

-(NSInteger) tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    return self.recommlist.count;
}

-(UITableViewCell*) tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    WealfaTabCell * cell = [tableView dequeueReusableCellWithIdentifier:@"WealfaTabCell"];
    cell.backgroundColor = UIColor.clearColor;
    NSDictionary * dic = self.recommlist[indexPath.row];
    cell.title.text = [dic objectForKey:@"title"];
    NSString * imgurl = [dic objectForKey:@"face_img"];
    [cell.img setYy_imageURL:[NSURL URLWithString:imgurl]];
    cell.time.text = [dic objectForKey:@"video_times"];
    cell.playnumb.text = [NSString stringWithFormat:@"%@播放量",[dic objectForKey:@"views"]];
    return cell;
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath{
    return 100;
}
-(void) tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    NSDictionary * dic = self.recommlist[indexPath.row];
    self.hvideoid = [dic objectForKey:@"id"];
    NSLog(@"tablview 点击=%@",dic);
    [self gethvideoDetail];
}
-(UIView*)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section{
    return self.heardView;
}
-(UITableView *)tableV{
    if (!_tableV) {
        _tableV = [[UITableView alloc]initWithFrame:CGRectMake(0, IS_IPHONE_SB_H+200, Screen_width, Screen_height-200-IS_IPHONE_TAB_H) style:UITableViewStylePlain];
        _tableV.delegate = self;
        _tableV.dataSource = self;
        _tableV.backgroundColor =  UIColor.whiteColor;
        [_tableV registerNib:[UINib nibWithNibName:@"tableTopHeaderView" bundle:nil] forCellReuseIdentifier:@"tableTopHeaderView"];
        [_tableV registerNib:[UINib nibWithNibName:@"WealfaTabCell" bundle:nil] forCellReuseIdentifier:@"WealfaTabCell"];
        _tableV.tableFooterView = [[UIView alloc]initWithFrame:CGRectMake(0, 0, 0.01, 0.01)];
        _tableV.separatorStyle = NO;
    }
    return _tableV;
}
-(CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section{
    if ([self.isVip intValue]==1) {
        return 120;
    }else{
        return 190;
    }
   
}


#pragma mark - 屏幕旋转
//是否自动旋转,返回YES可以自动旋转
- (BOOL)shouldAutorotate {
    return YES;
}
- (UIStatusBarStyle)preferredStatusBarStyle {
 return UIStatusBarStyleLightContent;
}
//返回支持的方向
- (UIInterfaceOrientationMask)supportedInterfaceOrientations {
    return UIInterfaceOrientationMaskAll;
}
//这个是返回优先方向
- (UIInterfaceOrientation)preferredInterfaceOrientationForPresentation {
    return UIInterfaceOrientationPortrait;
}
// 全屏需要重写方法
- (void)viewWillTransitionToSize:(CGSize)size withTransitionCoordinator:(id<UIViewControllerTransitionCoordinator>)coordinator  {
    UIDeviceOrientation orientation = [UIDevice currentDevice].orientation;
    if (orientation == UIDeviceOrientationPortrait || orientation
        == UIDeviceOrientationPortraitUpsideDown) {
        // 隐藏导航栏
//        [self.navigationController setNavigationBarHidden:NO animated:YES];
        [_playerMaskView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.right.equalTo(self.view);
            make.top.mas_equalTo(IS_IPHONE_SB_H);
            make.height.mas_equalTo(200);
        }];
    }else {
        // 显示导航栏
//        [self.navigationController setNavigationBarHidden:NO animated:YES];
        [_playerMaskView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self.view);
        }];
    }
    [super viewWillTransitionToSize:size withTransitionCoordinator:coordinator];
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
