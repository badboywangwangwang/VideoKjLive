//
//  WelfareInfoViewController.m
//  yunbaolive
//
//  Created by mac on 2020/8/15.
//  Copyright © 2020 cat. All rights reserved.
//

#import "WelfareInfoViewController.h"
#import "SPPageMenu.h"
#import "WelfareTopView.h"
#import "ZYTabBar.h"
#import "SDCycleScrollView.h"
#import "SPPageMenu.h"
#import "WelfareCell.h"
//#import "WelfarePlayViewController.h"
#import "NEWPlayViewController.h"

@interface WelfareInfoViewController ()<UICollectionViewDelegate,UICollectionViewDataSource,SDCycleScrollViewDelegate,SPPageMenuDelegate,DZNEmptyDataSetSource,DZNEmptyDataSetDelegate>
{
    int page;
}
@property (nonatomic,strong)UICollectionView * collectionV;
@property (nonatomic,strong)NSMutableArray * dataSout;
@property (nonatomic,strong)SPPageMenu * pageMenu;
@property (nonatomic,strong)NSArray* classArr;
@property (nonatomic,strong)SDCycleScrollView *cycleScroll;
@property (nonatomic,strong)WelfareTopView * TopView;
@property (nonatomic,strong)NSArray * slideArr;
@end

@implementation WelfareInfoViewController
- (void)hideTabBar {
    if (self.tabBarController.tabBar.hidden == YES) {
        return;
    }
    self.tabBarController.tabBar.hidden = YES;
    ZYTabBar *tabbar = (ZYTabBar *)self.tabBarController.tabBar;
    tabbar.plusBtn.hidden = YES;
}
- (void)showTabBar{
    if (self.tabBarController.tabBar.hidden == NO){
        return;
    }
    self.tabBarController.tabBar.hidden = NO;
    ZYTabBar *tabbar = (ZYTabBar *)self.tabBarController.tabBar;
    tabbar.plusBtn.hidden = NO;
}
-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:YES];
    [self hideTabBar];
}
#pragma mark - 获取轮播图
-(void)pullInternet{
    self.slideArr = [[NSArray alloc]init];
    [YBToolClass postNetworkWithUrl:@"Video.getBanner" andParameter:nil success:^(int code,id info,NSString *msg) {
        [self->_collectionV.mj_header endRefreshing];
        [self->_collectionV.mj_footer endRefreshing];
        if (code == 0) {
            [self->_collectionV.mj_header endRefreshing];
            dispatch_async(dispatch_get_main_queue(), ^{
                self.slideArr = info ;
                NSMutableArray *sliderMuArr = [NSMutableArray array];
                for (NSDictionary *dic in self.slideArr) {
                    [sliderMuArr addObject:minstr([dic valueForKey:@"slide_pic"])];
                }
                self->_cycleScroll.imageURLStringsGroup = sliderMuArr;
            });
//            [self->_collectionV reloadData];
        }
        
    } fail:^{
        [self->_collectionV.mj_header endRefreshing];
        [self->_collectionV.mj_footer endRefreshing];
    }];
}
-(void)Createnavtion{
    UIView *navtion = [[UIView alloc] initWithFrame:CGRectMake(0, 0, _window_width, 64 + statusbarHeight)];
    navtion.backgroundColor =navigationBGColor;
    UILabel *label = [[UILabel alloc]init];
    label.text =self.infoTItle;
    [label setFont:navtionTitleFont];
    label.textColor = navtionTitleColor;
    label.frame = CGRectMake(0, statusbarHeight,_window_width,84);
    label.textAlignment = NSTextAlignmentCenter;
    [navtion addSubview:label];
    UIButton *returnBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    UIButton *bigBTN = [[UIButton alloc]initWithFrame:CGRectMake(0, statusbarHeight, _window_width/2, 64)];
    [bigBTN addTarget:self action:@selector(doReturn) forControlEvents:UIControlEventTouchUpInside];
    [navtion addSubview:bigBTN];
    returnBtn.frame = CGRectMake(8,24 + statusbarHeight,40,40);
    returnBtn.imageEdgeInsets = UIEdgeInsetsMake(12.5, 0, 12.5, 25);
    [returnBtn setImage:[UIImage imageNamed:@"icon_arrow_leftsssa.png"] forState:UIControlStateNormal];
    [returnBtn addTarget:self action:@selector(doReturn) forControlEvents:UIControlEventTouchUpInside];
    [navtion addSubview:returnBtn];
    UIButton *btnttttt = [UIButton buttonWithType:UIButtonTypeCustom];
    btnttttt.backgroundColor = [UIColor clearColor];
    [btnttttt addTarget:self action:@selector(doReturn) forControlEvents:UIControlEventTouchUpInside];
    btnttttt.frame = CGRectMake(0,0,100,64);
    [navtion addSubview:btnttttt];
    [[YBToolClass sharedInstance] lineViewWithFrame:CGRectMake(0, navtion.height-1, _window_width, 1) andColor:RGB(244, 245, 246) andView:navtion];
    [self.view addSubview:navtion];
}
-(void)doReturn{
    [self.navigationController popViewControllerAnimated:YES];
     [self showTabBar];
}
- (void)viewDidLoad {
    [super viewDidLoad];
    self.dataSout = [[NSMutableArray alloc]init];
    [self Createnavtion];
    
    page = 1;
    self.TopView = (WelfareTopView *)[[[NSBundle mainBundle] loadNibNamed:@"WelfareTopView" owner:nil options:nil] lastObject];
    // Do any additional setup after loading the view.
    _cycleScroll = [[SDCycleScrollView alloc]initWithFrame:CGRectMake(8, 6, _window_width-16, RealW(170))];
    _cycleScroll.delegate = self;
    _cycleScroll.pageControlStyle = SDCycleScrollViewPageContolStyleAnimated;
    [self.TopView.Bview addSubview:_cycleScroll];
    _cycleScroll.scrollDirection = UICollectionViewScrollDirectionHorizontal;
    _cycleScroll.autoScrollTimeInterval = 3.0;//轮播时间间隔，默认1.0秒，可自定义
    _cycleScroll.currentPageDotColor = [UIColor whiteColor];
    _cycleScroll.pageDotColor = [[UIColor whiteColor] colorWithAlphaComponent:0.4];
    _cycleScroll.pageControlStyle = SDCycleScrollViewPageContolStyleNone;
    _cycleScroll.layer.masksToBounds = YES;
    _cycleScroll.layer.cornerRadius = 8;
    [_cycleScroll mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(6);
        make.left.mas_equalTo(8);
        make.right.mas_equalTo(-8);
        make.bottom.mas_equalTo(0);
    }];
    [self collectionV];
    [self pullInternet];
    [self getCollectionDatasout];
}
-(void)getCollectionDatasout{
    //video.getVideoByTheme
    /**
      .params("htheme_id", htheme_id)
                .params("p",p)
                .execute(callback);
     */
    NSDictionary * para =@{@"htheme_id":[self.cellDic objectForKey:@"id"],@"p":@(page)};
    [YBToolClass postFLNetworkWithUrl:@"video.getVideoByTheme" andParameter:para success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        NSLog(@"info = %@",info);
        [self.collectionV.mj_header endRefreshing];
        [self.collectionV.mj_footer endRefreshing];
        if (code == 0) {
            NSArray * infoarr =  info;
            if (self->page==1) {
                [self.dataSout removeAllObjects];
            }
            for (NSDictionary * dic in infoarr) {
                [self.dataSout addObject:dic];
            }
        }
        dispatch_async(dispatch_get_main_queue(), ^{
            [self.collectionV reloadData];
        });
        
    } fail:^{
        
    }];
}
#pragma mark ============轮播图点击=============
-(void)cycleScrollView:(SDCycleScrollView *)cycleScrollView didSelectItemAtIndex:(NSInteger)index{
    NSString *uuuuuuu = minstr([self.slideArr[index] valueForKey:@"slide_url"]);
    if ([YBToolClass isUrlString:uuuuuuu]) {
        YBWebViewController *web = [[YBWebViewController alloc]init];
        web.urls = uuuuuuu;
        [[MXBADelegate sharedAppDelegate] pushViewController:web animated:YES];
    }
}

#pragma mark - COllectionViewDelegate
- (NSInteger)numberOfSectionsInCollectionView:(UICollectionView *)collectionView {
        return 1;
}
- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    return self.dataSout.count;
}

- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    WelfareCell *cell = (WelfareCell *)[collectionView dequeueReusableCellWithReuseIdentifier:@"WelfareCell" forIndexPath:indexPath];
    NSDictionary * dic = self.dataSout[indexPath.row];
    [cell setCellModeDIc:dic];
    return cell;
}
-(void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath{
   NSDictionary * dic = self.dataSout[indexPath.row];
    NSString *hvideoid = [dic objectForKey:@"id"];
//    WelfarePlayViewController * PlayView = [[WelfarePlayViewController alloc]init];
    NEWPlayViewController * PlayView = [[NEWPlayViewController alloc]init];
    PlayView.hvideoid = hvideoid;
    [self.navigationController pushViewController:PlayView animated:YES];
}

- (UICollectionReusableView *)collectionView:(UICollectionView *)collectionView viewForSupplementaryElementOfKind:(NSString *)kind atIndexPath:(NSIndexPath *)indexPath{
    if (kind == UICollectionElementKindSectionHeader){
        UICollectionReusableView *header = [collectionView dequeueReusableSupplementaryViewOfKind:UICollectionElementKindSectionHeader withReuseIdentifier:@"WelfareTopView" forIndexPath:indexPath];
        UIView  * titleView = [[UIView alloc]init];
        titleView.backgroundColor = [UIColor orangeColor];
        UILabel * lable = [[UILabel alloc]init];
        lable.text = @"分类标题！！！！";
        UIButton * titleBton = [[UIButton alloc]init];
        [titleView addSubview:lable];
        [titleView addSubview:titleBton];
        if (indexPath.section == 0) {
            [header addSubview:self.TopView];
            [self.TopView mas_remakeConstraints:^(MASConstraintMaker *make) {
                    make.top.mas_equalTo(0);
                    make.left.mas_equalTo(0);
                    make.right.mas_equalTo(0);
                    make.bottom.mas_equalTo(0);
                }];
        }else{
            [header removeAllSubViews];
            UIView * nilview = [[UIView alloc]initWithFrame:CGRectMake(0, 0, 0.01, 0.01)];
            [header addSubview:nilview];
            
        }
        return header;
    }
    else{
        UICollectionReusableView *fotter = [collectionView dequeueReusableSupplementaryViewOfKind:UICollectionElementKindSectionFooter withReuseIdentifier:@"WelfareSectionBommView" forIndexPath:indexPath];
        UIView * nilview = [[UIView alloc]initWithFrame:CGRectMake(0, 0, 0.01, 0.01)];
        [fotter addSubview:nilview];
        return fotter;
    }
    
    
}
- (CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout*)collectionViewLayout referenceSizeForHeaderInSection:(NSInteger)section{
    if (section ==0) {
        return  CGSizeMake(Screen_width, 220);
    }else{
      
        return  CGSizeMake(0.01, 0.01);
    }
    
}
- (CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout*)collectionViewLayout referenceSizeForFooterInSection:(NSInteger)section{
        return CGSizeMake(0.01, 0.01);//宽默认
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
    [self getCollectionDatasout];
    NSLog(@"%s",__FUNCTION__);
}




-(UICollectionView *)collectionV{
    if (!_collectionV) {
        UICollectionViewFlowLayout *flow = [[UICollectionViewFlowLayout alloc]init];
        flow.scrollDirection = UICollectionViewScrollDirectionVertical;
        flow.itemSize = CGSizeMake(_window_width/2-4.5, 180);
        flow.minimumLineSpacing = 3;
        flow.minimumInteritemSpacing = 3;
        flow.sectionInset = UIEdgeInsetsMake(3, 3,3, 3);
        _collectionV = [[UICollectionView alloc]initWithFrame:CGRectMake(0,statusbarHeight+64, _window_width, _window_height-kTabBarHeight-kHomeAreaHeight) collectionViewLayout:flow];
        _collectionV.delegate   = self;
        _collectionV.dataSource = self;
        _collectionV.emptyDataSetSource = self;
        _collectionV.emptyDataSetDelegate = self;
        [self.view addSubview:_collectionV];
        
        [_collectionV registerNib:[UINib nibWithNibName:@"WelfareCell" bundle:nil] forCellWithReuseIdentifier:@"WelfareCell"];
        [_collectionV registerClass:[UICollectionReusableView class] forSupplementaryViewOfKind:UICollectionElementKindSectionHeader withReuseIdentifier:@"WelfareTopView"];
        [_collectionV registerClass:[UICollectionReusableView class] forSupplementaryViewOfKind:UICollectionElementKindSectionFooter withReuseIdentifier:@"WelfareSectionBommView"];
        if (@available(iOS 11.0, *)) {
            _collectionV.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
        } else {
            self.automaticallyAdjustsScrollViewInsets = NO;
        }
        _collectionV.mj_header = [MJRefreshNormalHeader headerWithRefreshingBlock:^{
                        self->page = 1;
            [self->_collectionV.mj_header beginRefreshing];
            [self getCollectionDatasout];
        }];
        _collectionV.mj_footer = [MJRefreshBackNormalFooter footerWithRefreshingBlock:^{
            self->page ++;
            [self->_collectionV.mj_footer beginRefreshing];
            [self getCollectionDatasout];
        }];
        _collectionV.backgroundColor = [UIColor whiteColor];
//        _collectionV.contentInset = UIEdgeInsetsMake(64+statusbarHeight+self.pageMenu.height, 0, 0, 0);
        //            [self pullInternet];
//        [_collectionV mas_updateConstraints:^(MASConstraintMaker *make) {
//            make.top.mas_equalTo(self.pageMenu.mas_bottom).offset(0);
//            make.bottom.mas_equalTo(-kTabBarHeight);
//        }];
    }
    return _collectionV;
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
