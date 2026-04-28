//
//  myVideoV.m
//  iphoneLive
//
//  Created by 王敏欣 on 2017/8/4.
//  Copyright © 2017年 cat. All rights reserved.
//
#import "myVideoV.h"
#import "LookVideo.h"
#import "NearbyVideoModel.h"
//#import "VideoCollectionCell.h"
#import "HotCollectionViewCell.h"
#import "ZYTabBar.h"
#import "SPPageMenu.h"

#import "AFNetworking.h"
@interface myVideoV ()<UICollectionViewDataSource,UICollectionViewDelegate,UICollectionViewDelegateFlowLayout,UIScrollViewDelegate,SPPageMenuDelegate>{
    NSString *classid;
}
@property(nonatomic,strong)NSMutableArray *allArray;
@property(nonatomic,strong)NSMutableArray *videoArray;
@property(nonatomic,strong)NSArray *videoclassArr;

@property (nonatomic, weak) SPPageMenu *pageMenu;

@property(nonatomic,strong)NSArray *modelrray;
@property(nonatomic,strong)UICollectionView *collectionView;
@end
@implementation myVideoV
{
    CGFloat oldOffset;
    NSInteger _page;
    int pageIndex;
    
    NSInteger currentPageIndex;
    NSString *currentClassId;
}
-(void)requstVideoClass:(NSString *)idStr{
    currentClassId = idStr;
    NSDictionary *parmateDic = @{@"uid":[Config getOwnID],
                                 @"p":@(pageIndex),
                                 @"videoclassid":idStr
    };
    NSString *url = [purl stringByAppendingFormat:@"?service=Video.getClassVideo"];
    YBWeakSelf;

    [YBNetworking postWithUrl:url Dic:parmateDic Suc:^(NSDictionary *data, NSString *code, NSString *msg) {
        if ([code isEqual:@"0"]) {
                NSArray *info = [data valueForKey:@"info"];
                if (pageIndex == 1) {
                    [self.allArray removeAllObjects];
                }
                [self.allArray addObjectsFromArray:info];
                //加载成功 停止刷新
                [self.collectionView.mj_header endRefreshing];
                [self.collectionView.mj_footer endRefreshing];
                [self.collectionView reloadData];
                if (self.allArray.count > 0) {
                    [PublicView hiddenTextNoData:_collectionView];
                }else{
                    self.collectionView.mj_footer.hidden = YES;
                    [PublicView showTextNoData:_collectionView text1:@"暂无视频" text2:@"去看看其他分类的视频吧"];
                }
                if (info.count <= 0) {
                    [self.collectionView.mj_footer endRefreshingWithNoMoreData];
                }
            }else if ([code isEqual:@"700"]){
                [MBProgressHUD showError:minstr([data valueForKey:@"msg"])];

            }else{
                if (self.allArray) {
                    [self.allArray removeAllObjects];
                }
                [self.collectionView reloadData];
                [PublicView showTextNoData:_collectionView text1:@"暂无视频" text2:@"去看看其他分类的视频吧"];

        }
    } Fail:^(id fail) {
        weakSelf.collectionView.userInteractionEnabled = YES;
        [self checkNetwork];
        self.collectionView.userInteractionEnabled = YES;
        if (self.allArray) {
            [self.allArray removeAllObjects];
        }
        [self.collectionView reloadData];
        [PublicView showTextNoData:_collectionView text1:@"暂无视频" text2:@"去看看其他分类的视频吧"];
        [self.collectionView.mj_header endRefreshing];
        [self.collectionView.mj_footer endRefreshing];

    }];


}
- (void)viewDidLoad {
    [super viewDidLoad];
    self.automaticallyAdjustsScrollViewInsets = NO;
    
    _modelrray = [NSArray array];
    _page = 1;
    pageIndex = 1;
    currentPageIndex = 0;
    currentClassId = @"";
    self.navigationController.interactivePopGestureRecognizer.delegate = (id) self;
    self.automaticallyAdjustsScrollViewInsets = NO;
    self.allArray = [NSMutableArray array];
    self.videoArray = [NSMutableArray array];
    self.videoclassArr = [NSArray array];
    //添加视频分类
    self.videoclassArr = [common videoclass];
    for (NSDictionary *dic in self.videoclassArr) {
        [self.videoArray addObject:minstr([dic valueForKey:@"name"])];
    }
    [self.videoArray insertObject:@"推荐" atIndex:0];
    
    UICollectionViewFlowLayout *flow = [[UICollectionViewFlowLayout alloc]init];
    flow.scrollDirection = UICollectionViewScrollDirectionVertical;
    flow.itemSize = CGSizeMake(_window_width/2-1, (_window_width/2-1) * 1.4);
    flow.minimumLineSpacing = 2;
    flow.minimumInteritemSpacing = 2;
    self.collectionView = [[UICollectionView alloc]initWithFrame:CGRectMake(0,0, _window_width, _window_height) collectionViewLayout:flow];
    [self.collectionView registerNib:[UINib nibWithNibName:@"HotCollectionViewCell" bundle:nil] forCellWithReuseIdentifier:@"HotCollectionViewCELL"];
    self.collectionView.delegate =self;
    self.collectionView.dataSource = self;
    self.collectionView.mj_footer  = [MJRefreshAutoNormalFooter footerWithRefreshingBlock:^{
        if (currentPageIndex == 0) {
            _page ++;
            [self pullInternetforNew:_page];
        }else{
            pageIndex++;
            [self requstVideoClass:classid];
        }
    }];
    
    self.collectionView.mj_header = [MJRefreshNormalHeader headerWithRefreshingBlock:^{
        if (currentPageIndex == 0) {
            _page = 1;
            [self pullInternetforNew:_page];
        }else{
            pageIndex = 1;
            [self requstVideoClass:classid];

        }
    }];
    
    [self.view addSubview:self.collectionView];
    _collectionView.contentInset = UIEdgeInsetsMake(64+statusbarHeight+40, 0, 0, 0);

    self.view.backgroundColor = [UIColor whiteColor];
    self.collectionView.backgroundColor = [UIColor whiteColor];
  
//    [self pullInternetforNew:1];
    
    SPPageMenu *pageMenu = [SPPageMenu pageMenuWithFrame:CGRectMake(0, 64+statusbarHeight, _window_width, 40) trackerStyle:SPPageMenuTrackerStyleNothing];
    [pageMenu setItems:self.videoArray selectedItemIndex:0];
    pageMenu.delegate = self;
    pageMenu.dividingLine.hidden = YES;
    pageMenu.selectedItemTitleColor = normalColors;
    pageMenu.unSelectedItemTitleColor = [UIColor grayColor];
    pageMenu.selectedItemTitleFont =  [UIFont systemFontOfSize:14];
    pageMenu.unSelectedItemTitleFont = [UIFont systemFontOfSize:14];
    [self.view addSubview:pageMenu];
    _pageMenu = pageMenu;

    //因为列表不可以每次 都重新刷新，影响用户体验，也浪费流量
    //在视频页面输出视频后返回
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(getLiveList:) name:@"delete" object:nil];
    //发布视频成功之后返回首页刷新列表
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(pullInternetforNewDown) name:@"reloadlist" object:nil];
    
}
- (void)pageMenu:(SPPageMenu *)pageMenu itemSelectedAtIndex:(NSInteger)index {
    DLog(@"sssssss::::%zd",index);
    currentPageIndex = index;

    if (index != 0) {
        classid = minstr([self.videoclassArr[index-1] valueForKey:@"id"]);
        pageIndex = 1;
        [self requstVideoClass:classid];

    }else{
        [self pullInternetforNew:1];
    }

}

//在视频页面删除视频回来后删除
-(void)getLiveList:(NSNotification *)nsnitofition{
    NSString *videoid = [NSString stringWithFormat:@"%@",[[nsnitofition userInfo] valueForKey:@"videoid"]];
    NSDictionary *deletedic = [NSDictionary dictionary];
    for (NSDictionary *subdic in self.allArray) {
        NSString *videoids = [NSString stringWithFormat:@"%@",[subdic valueForKey:@"id"]];
        if ([videoid isEqual:videoids]) {
            deletedic = subdic;
            break;
        }
    }
    if (deletedic) {
        [self.allArray removeObject:deletedic];
        [self.collectionView reloadData];
    }
}
-(void)refreshNear{
}
//down
-(void)pullInternetforNewDown{
    self.allArray = [NSMutableArray array];
    _page = 1;
    [self pullInternetforNew:_page];
}
-(void)getDataByFooterup{
    _page ++;
    [self pullInternetforNew:_page];
}
-(void)pullInternetforNew:(NSInteger)pages{
   
    self.collectionView.userInteractionEnabled = NO;
   
    NSString *url = [NSString stringWithFormat:@"%@&p=%ld",_url,(long)pages];
    YBWeakSelf;
    [YBNetworking postWithUrl:url Dic:nil Suc:^(NSDictionary *data, NSString *code, NSString *msg) {
        [weakSelf.collectionView.mj_header endRefreshing];
        [weakSelf.collectionView.mj_footer endRefreshing];
        weakSelf.collectionView.userInteractionEnabled = YES;
        if ([code isEqual:@"0"]) {
            NSArray *info = [data valueForKey:@"info"];
            if (_page == 1) {
                [self.allArray removeAllObjects];
            }
            [self.allArray addObjectsFromArray:info];
            //加载成功 停止刷新
            [self.collectionView.mj_header endRefreshing];
            [self.collectionView.mj_footer endRefreshing];
            [self.collectionView reloadData];
            if (self.allArray.count > 0) {
                [PublicView hiddenTextNoData:_collectionView];
            }else{
                [PublicView showTextNoData:_collectionView text1:@"" text2:@"暂无热门视频哦~"];
            }
            if (info.count <= 0) {
                [self.collectionView.mj_footer endRefreshingWithNoMoreData];
            }
        }else if ([code isEqual:@"700"]){
            [MBProgressHUD showError:minstr([data valueForKey:@"msg"])];

        }else{
            if (self.allArray) {
                [self.allArray removeAllObjects];
            }
            [self.collectionView reloadData];
            [PublicView showTextNoData:_collectionView text1:@"" text2:@"暂无热门视频哦~"];
        }
    } Fail:^(id fail) {
        weakSelf.collectionView.userInteractionEnabled = YES;
//        [self checkNetwork];
        self.collectionView.userInteractionEnabled = YES;
        if (self.allArray) {
            [self.allArray removeAllObjects];
        }
        [self.collectionView reloadData];
        [PublicView showTextNoData:_collectionView text1:@"" text2:@"暂无热门视频哦~"];
        [self.collectionView.mj_header endRefreshing];
        [self.collectionView.mj_footer endRefreshing];
    }];
    
    
}
#pragma mark - Table view data source
//-(CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath{
//    return CGSizeMake((_window_width - 6)/2,(_window_width - 6)/2 * 1.4);
//}
//-(UIEdgeInsets)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout insetForSectionAtIndex:(NSInteger)section
//{
//    return UIEdgeInsetsMake(2,2,2,2);
//}

-(NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section{
    return self.allArray.count;
}

- (CGFloat)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout minimumLineSpacingForSectionAtIndex:(NSInteger)section{
    return 2;
}
-(NSInteger)numberOfSectionsInCollectionView:(UICollectionView *)collectionView{
    return 1;
}
-(void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath{
    HotCollectionViewCell *cell = (HotCollectionViewCell *)[collectionView cellForItemAtIndexPath:indexPath];
    LookVideo *video = [[LookVideo alloc]init];
    cell.gameName.hidden = YES;
    video.fromWhere = @"myVideoV";
    video.curentIndex = indexPath.row;
    video.videoList = _allArray;
    video.pages = _page;
    video.firstPlaceImage = cell.thumbImageView.image;
    if (currentClassId.length > 0) {
        video.requestUrl = [NSString stringWithFormat:@"%@/?service=Video.getClassVideo&uid=%@&videoclassid=%@&p=%d",purl,[Config getOwnID],currentClassId,pageIndex];
    }else{
        video.requestUrl = _url;

    }
    video.block = ^(NSMutableArray *array, NSInteger page,NSInteger index) {
        _page = page;
        self.allArray = array;
        [self.collectionView reloadData];
        [self.collectionView scrollToItemAtIndexPath:[NSIndexPath indexPathForItem:index inSection:0] atScrollPosition:UICollectionViewScrollPositionBottom animated:NO];
    };
    video.hidesBottomBarWhenPushed = YES;
    [[MXBADelegate sharedAppDelegate] pushViewController:video animated:YES];
}
-(UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath{
    HotCollectionViewCell *cell = (HotCollectionViewCell *)[collectionView dequeueReusableCellWithReuseIdentifier:@"HotCollectionViewCELL" forIndexPath:indexPath];
    NSDictionary *subdic = _allArray[indexPath.row];
    cell.videoModel = [[NearbyVideoModel alloc] initWithDic:subdic];
    cell.gameName.hidden = YES;
    return cell;
}

- (void)checkNetwork{
    AFNetworkReachabilityManager *netManager = [AFNetworkReachabilityManager sharedManager];
    [netManager startMonitoring];  //开始监听 防止第一次安装不显示
    [netManager setReachabilityStatusChangeBlock:^(AFNetworkReachabilityStatus status){
        if (status == AFNetworkReachabilityStatusNotReachable) {
            _page = 1;
            [self pullInternetforNew:_page];
            return;
        }else if (status == AFNetworkReachabilityStatusUnknown || status == AFNetworkReachabilityStatusNotReachable){
            DLog(@"nonetwork-------");
            _page = 1;
            [self pullInternetforNew:_page];
        }else if ((status == AFNetworkReachabilityStatusReachableViaWWAN)||(status == AFNetworkReachabilityStatusReachableViaWiFi)){
            _page = 1;
            [self pullInternetforNew:_page];
            DLog(@"wifi-------");
        }
    }];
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
        }
    }else{
        _pageView.hidden = NO;
        [self showTabBar];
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
    
    _pageMenu.hidden = YES;
    _pageMenu.backgroundColor = [UIColor clearColor];

}
- (void)showTabBar
{
    if (self.tabBarController.tabBar.hidden == NO)
    {
        return;
    }
    self.tabBarController.tabBar.hidden = NO;
    ZYTabBar *tabbar = (ZYTabBar *)self.tabBarController.tabBar;
    tabbar.plusBtn.hidden = NO;
    _pageMenu.hidden = NO;
    _pageMenu.backgroundColor = [UIColor whiteColor];

}

@end
