//
//  BaseWelfareViewController.m
//  yunbaolive
//
//  Created by mac on 2020/8/14.
//  Copyright © 2020 cat. All rights reserved.
//

#import "BaseWelfareViewController.h"
#import "WelfareCell.h"
#import "WelfareTopView.h"
#import "ZYTabBar.h"
#import "SDCycleScrollView.h"
#import "WelfareSectionBommView.h"
#import "SPPageMenu.h"
//#import "WelfarePlayViewController.h"
#import "NEWPlayViewController.h"
#import "WelfareInfoViewController.h"
@interface BaseWelfareViewController ()<UICollectionViewDelegate,UICollectionViewDataSource,SDCycleScrollViewDelegate,SPPageMenuDelegate,DZNEmptyDataSetSource,DZNEmptyDataSetDelegate>
{
    CGFloat oldOffset;
    NSInteger pageMenuInteger;
    int page;
    NSInteger  reloadInt;
}
@property (nonatomic,strong)UICollectionView * collectionV;
@property (nonatomic,strong)NSMutableArray * dataSout;
@property (nonatomic,strong)WelfareTopView * TopView;
@property (nonatomic,strong)WelfareSectionBommView * fotView;
@property (nonatomic,strong)SDCycleScrollView *cycleScroll;
@property (nonatomic,strong)NSArray* classArr;
@property (nonatomic,strong)SPPageMenu * pageMenu;
@property (nonatomic,assign)BOOL isShowHeader;
@property (nonatomic,strong)NSArray * slideArr;
@end

@implementation BaseWelfareViewController
#pragma mark - 获取轮播图
-(void)pullInternet{
    self.slideArr = [[NSArray alloc]init];
    [SDCycleScrollView clearImagesCache];
    [YBToolClass postNetworkWithUrl:@"Video.getBanner" andParameter:nil success:^(int code,id info,NSString *msg) {
        [MBProgressHUD hideHUD];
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
                [_cycleScroll setImageURLStringsGroup:sliderMuArr];
            });
//            [self->_collectionV reloadData];
        }
        
    } fail:^{
        [self->_collectionV.mj_header endRefreshing];
        [self->_collectionV.mj_footer endRefreshing];
    }];
}
#pragma mark - 获取福利分类
-(void)getCollectionViewDatasout{
    //http://8.210.69.2/appapi/?service=video.getHvideoListByclass
    NSDictionary * param;
     NSString *url =[[NSString alloc]init];
    if (self.isShowHeader) {
        NSDictionary * dic = self.classArr[pageMenuInteger];
        param =@{@"hclassid":[dic objectForKey:@"id"]};
        url = [NSString stringWithFormat:@"Video.getHvideoListByclass&hclassid=%@&p=%@",[dic objectForKey:@"id"],@1];
        self->page =1;
    }else{
        NSDictionary * dic = self.classArr[pageMenuInteger];
        param =@{@"hclassid":[dic objectForKey:@"id"],@"p":@(page)};
        url = [NSString stringWithFormat:@"Video.getHvideoListByclass&hclassid=%@&p=%@",[dic objectForKey:@"id"],@(page)];
    }
    [MBProgressHUD showMessage:@""];
    //http://8.210.69.2/appapi/?service=Video.getHvideoListByclass&hclassid=9
   
    [YBToolClass postFLNetworkWithUrl:url andParameter:nil success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        [self->_collectionV.mj_header endRefreshing];
        [self->_collectionV.mj_footer endRefreshing];
        NSArray * infoArr = info;
        [MBProgressHUD hideHUD];
        if (self->page==1) {
            [self.dataSout removeAllObjects];
        }
        for (NSDictionary * dic in infoArr) {
            [self.dataSout addObject:dic];
        }

        NSLog(@"获取福利分类 = %@",info);
        dispatch_async(dispatch_get_main_queue(), ^{
            [self.collectionV reloadData];
        });
    } fail:^{
        [self->_collectionV.mj_header endRefreshing];
        [self->_collectionV.mj_footer endRefreshing];
    }];
}
-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:YES];
    [self showTabBar];
    
}
//获取顶部分类
-(void)getHvideoclass{
    self.classArr = [[NSArray alloc]init];
    [MBProgressHUD showMessage:@""];
    [YBToolClass postFLNetworkWithUrl:@"Video.getHvideoclass" andParameter:nil success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        [MBProgressHUD hideHUD];
        NSArray * infoarr = info;
        self.classArr = infoarr;
        
        [self CreateTOpUI];
        [self getCollectionViewDatasout];
    } fail:^{
        
    }];
}
- (void)viewDidLoad {
    [super viewDidLoad];
    self.isShowHeader =  YES;
    pageMenuInteger =0;
    page =1;
    reloadInt = 99999999999999999;
    self.dataSout = [[NSMutableArray alloc]init];
    [self collectionV];
    // Do any additional setup after loading the view.
    self.view.backgroundColor = [UIColor whiteColor];
    self.TopView = (WelfareTopView *)[[[NSBundle mainBundle] loadNibNamed:@"WelfareTopView" owner:nil options:nil] lastObject];
    self.fotView = (WelfareSectionBommView *)[[[NSBundle mainBundle] loadNibNamed:@"WelfareSectionBommView" owner:nil options:nil] lastObject];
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
    [self pullInternet];
    [self getHvideoclass];
}
-(void)CreateTOpUI{
    NSMutableArray * titleArr = [[NSMutableArray alloc]init];
    for (int i=0; i<self.classArr.count; i++) {
        NSDictionary * dic = self.classArr[i];
        [titleArr addObject:[dic objectForKey:@"name"]];
    }
//    NSArray * pageArr = @[@"国产",@"国产",@"国产",@"国产",@"国产",@"国产",];
    self.pageMenu = [SPPageMenu pageMenuWithFrame:CGRectMake(0, 64+statusbarHeight, _window_width, 40) trackerStyle:SPPageMenuTrackerStyleLineAttachment];
    [self.pageMenu setItems:titleArr selectedItemIndex:0];
    self.pageMenu.delegate = self;
    self.pageMenu.dividingLine.hidden = YES;
    self.pageMenu.selectedItemTitleColor = [UIColor blackColor];
    self.pageMenu.unSelectedItemTitleColor = [UIColor grayColor];
    self.pageMenu.selectedItemTitleFont =  [UIFont systemFontOfSize:14];
    self.pageMenu.unSelectedItemTitleFont = [UIFont boldSystemFontOfSize:15];
    [self.view addSubview:self.pageMenu];
}
#pragma mark -pageMenuDelegate
- (void)pageMenu:(SPPageMenu *)pageMenu itemSelectedAtIndex:(NSInteger)index {
    DLog(@"baseWelfareView:%zd",index);
    pageMenuInteger =  index;
    if (index>0) {
        self.isShowHeader =NO;
    }else{
        self.isShowHeader = YES;
    }
    dispatch_async(dispatch_get_main_queue(), ^{
        self->page = 1;
//        [self->_collectionV.mj_header beginRefreshing];
        [self getCollectionViewDatasout];
    });

//    [self.collectionV reloadData];
}

#pragma mark - COllectionViewDelegate
- (NSInteger)numberOfSectionsInCollectionView:(UICollectionView *)collectionView {
    if (self.isShowHeader == YES) {
        return self.dataSout.count;
    }else{
        return 1;
    }
    
}
- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    if (self.isShowHeader==YES) {
        NSDictionary * dic = self.dataSout[section];
        NSArray * list=[dic objectForKey:@"list"];
        if (list.count>4) {
            return 4;
        }else{
            return list.count;
        }
    }else{
        return self.dataSout.count;
    }
    return 4;
}
-(NSMutableArray*)getRandomArrFrome:(NSArray*)arr
{
    NSMutableArray *newArr = [NSMutableArray new];
    while (newArr.count != arr.count) {
        //生成随机数
        int x =arc4random() % arr.count;
        id obj = arr[x];
        if (![newArr containsObject:obj]) {
            [newArr addObject:obj];
        }
    }
    return newArr;
}
- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    WelfareCell *cell = (WelfareCell *)[collectionView dequeueReusableCellWithReuseIdentifier:@"WelfareCell" forIndexPath:indexPath];
    NSDictionary * dic = self.dataSout[indexPath.section];
    if (reloadInt == indexPath.section) {
        if (pageMenuInteger>0) {
            NSDictionary * ndic = self.dataSout[indexPath.row];
            [cell setCellModeDIc:ndic];
        }else{
            NSArray * list=[dic objectForKey:@"list"];
            NSMutableArray * newlistArr = [self getRandomArrFrome:list];//随机
            NSDictionary * cellDic = newlistArr[indexPath.row];
            [cell setCellModeDIc:cellDic];
        }
    }else{
        if (pageMenuInteger>0) {
            NSDictionary * ndic = self.dataSout[indexPath.row];
            [cell setCellModeDIc:ndic];
        }else{
            NSArray * list=[dic objectForKey:@"list"];
            NSDictionary * cellDic = list[indexPath.row];
            [cell setCellModeDIc:cellDic];
        }
    }
   
    return cell;
}
-(void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath{
    if (pageMenuInteger>0) {
        NSDictionary * dic = self.dataSout[indexPath.row];
        NSString *hvideoid = [dic objectForKey:@"id"];
//        WelfarePlayViewController * PlayView = [[WelfarePlayViewController alloc]init];
        NEWPlayViewController * PlayView = [[NEWPlayViewController alloc]init];
        PlayView.hvideoid = hvideoid;
        [self.navigationController pushViewController:PlayView animated:YES];
    }else{
        NSDictionary * dic = self.dataSout[indexPath.section];
        NSArray * list=[dic objectForKey:@"list"];
        NSDictionary * cellDic = list[indexPath.row];
        NSLog(@"点击的视频 = %@",cellDic);
        //http://8.210.69.2/appapi/?service=video.gethvideoDetail&uid=37189&hvideoid=1
        NSString *hvideoid = [cellDic objectForKey:@"id"];
//        WelfarePlayViewController * PlayView = [[WelfarePlayViewController alloc]init];
        NEWPlayViewController * PlayView = [[NEWPlayViewController alloc]init];
        PlayView.hvideoid = hvideoid;
        [self.navigationController pushViewController:PlayView animated:YES];
    }
    
}

- (UICollectionReusableView *)collectionView:(UICollectionView *)collectionView viewForSupplementaryElementOfKind:(NSString *)kind atIndexPath:(NSIndexPath *)indexPath{
    if (kind == UICollectionElementKindSectionHeader){
        NSDictionary * dic =  self.dataSout[indexPath.section];
        UICollectionReusableView *header = [collectionView dequeueReusableSupplementaryViewOfKind:UICollectionElementKindSectionHeader withReuseIdentifier:@"WelfareTopView" forIndexPath:indexPath];
        UIView  * titleView = [[UIView alloc]init];
//        titleView.backgroundColor = [UIColor orangeColor];
        UILabel * lable = [[UILabel alloc]init];
        lable.text = [dic objectForKey:@"name"];
        lable.font = [UIFont boldSystemFontOfSize:15];
        UIImageView * imgV = [[UIImageView alloc]init];
        imgV.image = [UIImage imageNamed:@"jiantouyou"];
        UIButton * titleBton = [[UIButton alloc]init];
        titleBton.tag = 456+indexPath.section;
        [titleBton addTarget:self action:@selector(clickSesionTitle:) forControlEvents:UIControlEventTouchUpInside];
        [titleView addSubview:lable];
        [titleView addSubview:imgV];
        [titleView addSubview:titleBton];
        if (indexPath.section == 0) {
            [header addSubview:self.TopView];
            if (self.isShowHeader) {
                [self.TopView mas_remakeConstraints:^(MASConstraintMaker *make) {
                    make.top.mas_equalTo(0);
                    make.left.mas_equalTo(0);
                    make.right.mas_equalTo(0);
                    make.bottom.mas_equalTo(-40);
                }];
                [header addSubview:titleView];
                [titleView mas_remakeConstraints:^(MASConstraintMaker *make) {
                    make.left.mas_equalTo(0);
                    make.right.mas_equalTo(0);
                    make.top.mas_equalTo(self.TopView.mas_bottom).offset(10);
                    make.height.mas_equalTo(30);
                }];
                [lable mas_remakeConstraints:^(MASConstraintMaker *make) {
                    make.top.mas_equalTo(0);
                    make.left.mas_equalTo(10);
                    make.right.mas_equalTo(0);
                    make.bottom.mas_equalTo(0);
                }];
                [imgV mas_remakeConstraints:^(MASConstraintMaker *make) {
                    make.top.mas_equalTo(5);
                    make.right.mas_equalTo(-8);
                    make.bottom.mas_equalTo(-5);
                    make.width.mas_equalTo(20);
                }];
                [titleBton mas_remakeConstraints:^(MASConstraintMaker *make) {
                    make.top.mas_equalTo(0);
                    make.left.mas_equalTo(0);
                    make.right.mas_equalTo(0);
                    make.bottom.mas_equalTo(0);
                }];
            }else{
                [self.TopView mas_remakeConstraints:^(MASConstraintMaker *make) {
                    make.top.mas_equalTo(0);
                    make.left.mas_equalTo(0);
                    make.right.mas_equalTo(0);
                    make.bottom.mas_equalTo(0);
                }];
            }
        }else{
            [header removeAllSubViews];
            if (self.isShowHeader) {
                [header addSubview:titleView];
                [titleView mas_remakeConstraints:^(MASConstraintMaker *make) {
                    make.left.mas_equalTo(10);
                    make.right.mas_equalTo(0);
                    make.top.mas_equalTo(0);
                    make.height.mas_equalTo(30);
                }];
                [lable mas_remakeConstraints:^(MASConstraintMaker *make) {
                    make.top.mas_equalTo(0);
                    make.left.mas_equalTo(0);
                    make.right.mas_equalTo(0);
                    make.bottom.mas_equalTo(0);
                }];
                [imgV mas_remakeConstraints:^(MASConstraintMaker *make) {
                    make.top.mas_equalTo(5);
                    make.right.mas_equalTo(-8);
                    make.bottom.mas_equalTo(-5);
                    make.width.mas_equalTo(20);
                }];

                [titleBton mas_remakeConstraints:^(MASConstraintMaker *make) {
                    make.top.mas_equalTo(0);
                    make.left.mas_equalTo(0);
                    make.right.mas_equalTo(0);
                    make.bottom.mas_equalTo(0);
                }];
            }else{
                UIView * nilview = [[UIView alloc]initWithFrame:CGRectMake(0, 0, 0.01, 0.01)];
                [header addSubview:nilview];
            }
        }
        return header;
    }
    else{
        UICollectionReusableView *fotter = [collectionView dequeueReusableSupplementaryViewOfKind:UICollectionElementKindSectionFooter withReuseIdentifier:@"WelfareSectionBommView" forIndexPath:indexPath];
        if (self.isShowHeader) {
            [fotter removeAllSubViews];
            UIView * nilview = [[UIView alloc]initWithFrame:CGRectMake(0, 0, 0.01, 0.01)];
            [fotter addSubview:nilview];
//            UIButton * btn = [[UIButton alloc]init];
//            btn.tag = 567+indexPath.section;
//           [btn setTitle:@" 换一换" forState:UIControlStateNormal];
//            btn.titleLabel.font = [UIFont systemFontOfSize:14];
//           [btn setImage:[UIImage imageNamed:@"换一换"] forState:UIControlStateNormal];
//            [btn addTarget:self action:@selector(ClickSesionFootBtn:) forControlEvents:UIControlEventTouchUpInside];
//           [btn setTitleColor:[UIColor grayColor] forState:UIControlStateNormal];
//           btn.titleLabel.textAlignment = NSTextAlignmentCenter;
//           [fotter addSubview:btn];
//           [btn mas_remakeConstraints:^(MASConstraintMaker *make) {
//               make.top.mas_equalTo(10);
//               make.left.mas_equalTo(0);
//               make.right.mas_equalTo(0);
//               make.bottom.mas_equalTo(-10);
////               make.height.mas_equalTo(35);
//           }];
        }else{
            [fotter removeAllSubViews];
            UIView * nilview = [[UIView alloc]initWithFrame:CGRectMake(0, 0, 0.01, 0.01)];
            [fotter addSubview:nilview];
        }
        
         
       
        return fotter;
    }
}
#pragma mark - 点击主题查看更多
-(void)clickSesionTitle:(UIButton *)btn{
    NSInteger tag = btn.tag-456;
    NSDictionary * dic =  self.dataSout[tag];
    WelfareInfoViewController * infoView = [[WelfareInfoViewController alloc]init];
    infoView.infoTItle = [dic objectForKey:@"name"];
    infoView.cellDic = dic;
    infoView.SectionId = [NSString stringWithFormat:@"%ld",(long)tag];
    [self.navigationController pushViewController:infoView animated:YES];
}
#pragma mark - 点击主题换一换
-(void)ClickSesionFootBtn:(UIButton *)btn{
    NSInteger tag = btn.tag-567;
    reloadInt =  tag;
    dispatch_async(dispatch_get_main_queue(), ^{
        [self.collectionV reloadData];
    });
    
}
- (CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout*)collectionViewLayout referenceSizeForHeaderInSection:(NSInteger)section{
    if (section ==0) {
        if (self.isShowHeader) {
             return  CGSizeMake(Screen_width, 220);
        }else{
             return  CGSizeMake(Screen_width, 180);
        }
      
    }else{
        if (self.isShowHeader) {
             return  CGSizeMake(Screen_width, 40);
        }else{
            return  CGSizeMake(0.01, 0.01);
        }
       
    }
    
}
- (CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout*)collectionViewLayout referenceSizeForFooterInSection:(NSInteger)section{
//    if (self.isShowHeader) {
//        return CGSizeMake(Screen_width, 70);//宽默认
//    }else{
        return CGSizeMake(0.01, 0.01);//宽默认
//    }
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
    [self getCollectionViewDatasout];
    NSLog(@"%s",__FUNCTION__);
}

#pragma mark - scrollViewDelegate
- (void)scrollViewWillBeginDragging:(UIScrollView *)scrollView {
    oldOffset = scrollView.contentOffset.y;
}
- (void)scrollViewDidScroll:(UIScrollView *)scrollView{
    if (scrollView.contentOffset.y > oldOffset) {
        if (scrollView.contentOffset.y > 0) {
            [self hideTabBar];
        }
    }else{
        [self showTabBar];
       
    }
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
    if (self.tabBarController.tabBar.hidden == NO){
        return;
    }
    self.tabBarController.tabBar.hidden = NO;
    ZYTabBar *tabbar = (ZYTabBar *)self.tabBarController.tabBar;
    tabbar.plusBtn.hidden = NO;
}
-(UICollectionView *)collectionV{
    if (!_collectionV) {
        UICollectionViewFlowLayout *flow = [[UICollectionViewFlowLayout alloc]init];
        flow.scrollDirection = UICollectionViewScrollDirectionVertical;
        flow.itemSize = CGSizeMake(_window_width/2-4.5, 180);
        flow.minimumLineSpacing = 3;
        flow.minimumInteritemSpacing = 3;
        flow.sectionInset = UIEdgeInsetsMake(3, 3,3, 3);
        _collectionV = [[UICollectionView alloc]initWithFrame:CGRectMake(0,statusbarHeight+35+64, _window_width, _window_height-kTabBarHeight-kHomeAreaHeight) collectionViewLayout:flow];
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
            [self getCollectionViewDatasout];
            
        }];
        _collectionV.mj_footer = [MJRefreshBackNormalFooter footerWithRefreshingBlock:^{
            self->page ++;
//                        [self pullInternet];
            [self->_collectionV.mj_footer beginRefreshing];
            [self getCollectionViewDatasout];
            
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
