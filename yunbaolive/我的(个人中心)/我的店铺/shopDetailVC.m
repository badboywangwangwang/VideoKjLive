//
//  shopDetailVC.m
//  iphoneLive
//
//  Created by IOS1 on 2019/7/5.
//  Copyright © 2019 cat. All rights reserved.
//

#import "shopDetailVC.h"
#import "shopCell.h"
#import "AddGoodsVC.h"
#import "GoodsDetailViewController.h"

@interface shopDetailVC ()<UICollectionViewDelegate,UICollectionViewDataSource>{
    int page;
    NSMutableArray *infoArray;
    UIImageView *bigImgView;
    UIImageView *iconImgV;
    UILabel *nameL;
    UILabel *contentL;
    UILabel *numL;
    UIView *headerView;
    UIButton *allreturnBtn;
    NSDictionary *shopInfo;
    NSString *numsStr;
}
@property (nonatomic,strong) UICollectionView *shopCollectView;

@end

@implementation shopDetailVC

- (void)addBtnClick{
    AddGoodsVC *vc = [[AddGoodsVC alloc]init];
    [[MXBADelegate sharedAppDelegate] pushViewController:vc animated:YES];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.naviView.hidden = YES;
//    self.titleL.text = @"是大是大非分身乏术";
    infoArray = [NSMutableArray array];
    page = 1;
    [self creatUI];
    [self requestData];
}
- (void)creatUI{
    headerView = [[UIView alloc]initWithFrame:CGRectMake(0, 0, _window_width, 200+statusbarHeight)];
    headerView.backgroundColor = Black_Cor;
//    [self.view addSubview:headerView];
    bigImgView = [[UIImageView alloc]initWithFrame:CGRectMake(0, 0, headerView.width, headerView.height-40)];
    bigImgView.contentMode = UIViewContentModeScaleAspectFill;
    bigImgView.clipsToBounds = YES;
    bigImgView.image = [UIImage imageNamed:@"店铺申请"];
    [headerView addSubview:bigImgView];
    
    UIView *blackView = [[UIView alloc]initWithFrame:CGRectMake(0, 0, bigImgView.width, bigImgView.height)];
    blackView.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:0.8];
    [bigImgView addSubview:blackView];

    iconImgV = [[UIImageView alloc]initWithFrame:CGRectMake(20, headerView.height-86-40, 70, 70)];
    iconImgV.layer.cornerRadius = 5;
    iconImgV.layer.masksToBounds = YES;
    iconImgV.contentMode = UIViewContentModeScaleAspectFill;
    iconImgV.clipsToBounds = YES;
    iconImgV.backgroundColor = normalColors;
    [headerView addSubview:iconImgV];
    
    
    nameL = [[UILabel alloc]init];
//    nameL.text = @"山东省方法";
    nameL.textColor = [UIColor whiteColor];
    [headerView addSubview:nameL];
    [nameL mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(iconImgV);
        make.left.equalTo(iconImgV.mas_right).offset(15);
        make.right.equalTo(headerView).offset(-15);
    }];
    contentL = [[UILabel alloc]init];
    contentL.numberOfLines = 2;
    contentL.textColor = RGB_COLOR(@"#C8C8C8", 1);
    contentL.font = [UIFont systemFontOfSize:11];
//    contentL.text = @"但是方法是分身乏术分身乏术水电费分身乏术";
    [headerView addSubview:contentL];
    [contentL mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(nameL);
        make.centerY.equalTo(iconImgV);
        make.right.equalTo(nameL);
    }];
    UIView *numView = [[UIView alloc]init];
    numView.backgroundColor = [UIColor whiteColor];
    [headerView addSubview:numView];
    [numView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.bottom.right.equalTo(headerView);
        make.height.mas_equalTo(40);
    }];
    numL = [[UILabel alloc]init];
    numL.textColor = RGB_COLOR(@"#C8C8C8", 1);
    numL.font = [UIFont systemFontOfSize:11];
//    numL.text = @"1211232133213";
    [numView addSubview:numL];
    [numL mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(numView);
        make.left.equalTo(iconImgV);
    }];
    if ([_toUserID isEqual:[Config getOwnID]]) {
        UIButton *addBtn = [UIButton buttonWithType:0];
        [addBtn setTitle:@"添加商品" forState:0];
        [addBtn setTitleColor:RGB_COLOR(@"#FB483A", 1) forState:0];
        addBtn.titleLabel.font = SYS_Font(13);
        [addBtn addTarget:self action:@selector(addBtnClick) forControlEvents:UIControlEventTouchUpInside];
        [numView addSubview:addBtn];
        [addBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerY.equalTo(numView);
            make.right.equalTo(numView).offset(-15);
        }];

    }
    [self.view addSubview:self.shopCollectView];
    [self.view sendSubviewToBack:_shopCollectView];
    allreturnBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    allreturnBtn.frame = CGRectMake(20,24 + statusbarHeight,40,40);
    allreturnBtn.imageEdgeInsets = UIEdgeInsetsMake(10, 0, 10, 20);
    [allreturnBtn setImage:[UIImage imageNamed:@"navi_backImg"] forState:UIControlStateNormal];
    [allreturnBtn addTarget:self action:@selector(doReturn) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:allreturnBtn];

    UIButton *infoBtn = [UIButton buttonWithType:0];
    infoBtn.frame = CGRectMake(_window_width-60, 24 + statusbarHeight, 40, 40);
    [infoBtn setImage:[UIImage imageNamed:@"小店说明"] forState:0];
    [infoBtn addTarget:self action:@selector(infoBtnClick) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:infoBtn];
    

}
-(void)infoBtnClick{
    YBWebViewController *VC = [[YBWebViewController alloc]init];
    VC.urls = [common shopexplain_url];
    [[MXBADelegate sharedAppDelegate] pushViewController:VC animated:YES];

}
//- (void)doReturn{
//    [self.navigationController popViewControllerAnimated:YES];
//}
- (UICollectionView *)shopCollectView{
    if (!_shopCollectView) {
        UICollectionViewFlowLayout *flow = [[UICollectionViewFlowLayout alloc]init];
        flow.scrollDirection = UICollectionViewScrollDirectionVertical;
        flow.itemSize = CGSizeMake((_window_width-21)/2, (_window_width-21)/2 + 75);
        flow.minimumLineSpacing = 7;
        flow.minimumInteritemSpacing = 7;
        flow.sectionInset = UIEdgeInsetsMake(7, 7, 7, 7);
        flow.headerReferenceSize = CGSizeMake(_window_width, statusbarHeight+200);
        _shopCollectView = [[UICollectionView alloc]initWithFrame:CGRectMake(0,0, _window_width, _window_height) collectionViewLayout:flow];
        [_shopCollectView registerNib:[UINib nibWithNibName:@"shopCell" bundle:nil] forCellWithReuseIdentifier:@"shopCELL"];
        [_shopCollectView registerClass:[UICollectionReusableView class] forSupplementaryViewOfKind:UICollectionElementKindSectionHeader withReuseIdentifier:@"storeHeaderV"];
        _shopCollectView.delegate =self;
        _shopCollectView.dataSource = self;
        _shopCollectView.backgroundColor = RGB_COLOR(@"#f5f5f5", 1);
        _shopCollectView.mj_footer  = [MJRefreshAutoNormalFooter footerWithRefreshingBlock:^{
            page ++;
            [self requestData];
        }];
        
        _shopCollectView.mj_header = [MJRefreshNormalHeader headerWithRefreshingBlock:^{
            page = 1;
            [self requestData];
            
        }];
        
        if (@available(iOS 11.0, *)) {
            _shopCollectView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
        } else {
            // Fallback on earlier versions
            self.automaticallyAdjustsScrollViewInsets = NO;
        }

    }
    return _shopCollectView;
}
- (void)requestData{
    NSString *url = [purl stringByAppendingFormat:@"?service=Shop.GetShop"];
    [YBNetworking postWithUrl:url Dic:@{@"uid":[Config getOwnID],@"p":@(page),@"touid":_toUserID} Suc:^(NSDictionary *data, NSString *code, NSString *msg) {
        [_shopCollectView.mj_header endRefreshing];
        [_shopCollectView.mj_footer endRefreshing];
        if ([code isEqual:@"0"]) {
            NSDictionary *dic = [[data valueForKey:@"info"] firstObject];
            
            NSArray *list = [dic valueForKey:@"list"];
            shopInfo = [dic valueForKey:@"shopinfo"];
            numsStr = minstr([dic valueForKey:@"nums"]);
            numL.text = [NSString stringWithFormat:@"全部商品 %@",numsStr];
            if (!iconImgV.image) {
                [bigImgView sd_setImageWithURL:[NSURL URLWithString:minstr([shopInfo valueForKey:@"thumb"])]];
                [iconImgV sd_setImageWithURL:[NSURL URLWithString:minstr([shopInfo valueForKey:@"thumb"])]];
                nameL.text = minstr([shopInfo valueForKey:@"name"]);
                contentL.text = minstr([shopInfo valueForKey:@"des"]);
            }
            if (page == 1) {
                [infoArray removeAllObjects];
            }
            [infoArray addObjectsFromArray:list];
        }
        [_shopCollectView reloadData];
        
    } Fail:^(id fail) {
        [_shopCollectView.mj_header endRefreshing];
        [_shopCollectView.mj_footer endRefreshing];
        
    }];

}
- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section{
    return infoArray.count;
}

-(UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath{
    shopCell *cell = (shopCell *)[collectionView dequeueReusableCellWithReuseIdentifier:@"shopCELL" forIndexPath:indexPath];
    NSDictionary *subDic = infoArray[indexPath.row];
    [cell.thumbImgV sd_setImageWithURL:[NSURL URLWithString:minstr([subDic valueForKey:@"thumb"])]];
    cell.titleL.text = minstr([subDic valueForKey:@"name"]);
    cell.priceL.text = [NSString stringWithFormat:@"¥%@",minstr([subDic valueForKey:@"price"])];
    if (minstr([subDic valueForKey:@"old_price"]).length > 0) {
        cell.oldPriceL.text = [NSString stringWithFormat:@"¥%@",minstr([subDic valueForKey:@"old_price"])];
    }else{
        cell.oldPriceL.text = @"";
    }
    if ([_toUserID isEqual:[Config getOwnID]]) {
        if ([minstr([subDic valueForKey:@"status"]) isEqual:@"-1"]) {
            cell.statusView.hidden = NO;
            cell.statusLabel.text = @"已下架";
        }else if ([minstr([subDic valueForKey:@"status"]) isEqual:@"-2"]) {
            cell.statusView.hidden = NO;
            cell.statusLabel.text = @"管理下架";
        }else{
            cell.statusView.hidden = YES;
        }
    }else{
        cell.statusView.hidden = YES;
    }
    return cell;
}
- (UICollectionReusableView *)collectionView:(UICollectionView *)collectionView viewForSupplementaryElementOfKind:(NSString *)kind atIndexPath:(NSIndexPath *)indexPath{
    if ([kind isEqualToString:UICollectionElementKindSectionHeader]) {
        
        UICollectionReusableView *header = [collectionView dequeueReusableSupplementaryViewOfKind:UICollectionElementKindSectionHeader withReuseIdentifier:@"storeHeaderV" forIndexPath:indexPath];
        
        header.backgroundColor = [UIColor whiteColor];
        [header addSubview:headerView];
        return header;
    }else{
        return nil;
    }
}

-(void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath{
    NSDictionary *subDic = infoArray[indexPath.row];
    GoodsDetailViewController *vc = [[GoodsDetailViewController alloc]init];
    vc.goosDic = subDic;
    vc.shopDic = shopInfo;
    vc.goodsNums = numsStr;
    vc.block = ^{
        dispatch_async(dispatch_get_main_queue(), ^{
            [collectionView.mj_header beginRefreshing];
        });
    };
    [[MXBADelegate sharedAppDelegate] pushViewController:vc animated:YES];
}

- (void)scrollViewDidScroll:(UIScrollView *)scrollView{
    if (scrollView.contentOffset.y > 64+statusbarHeight) {
        self.naviView.hidden = NO;
        self.naviView.alpha = 1;
        allreturnBtn.hidden = YES;
        allreturnBtn.alpha = 0;
    }else{
        self.naviView.hidden = NO;
        self.naviView.alpha = scrollView.contentOffset.y/(64.00000+statusbarHeight);
        allreturnBtn.alpha = 1 - self.naviView.alpha;
        if (scrollView.contentOffset.y == 0) {
            self.naviView.hidden = YES;
            allreturnBtn.hidden = NO;
            allreturnBtn.alpha = 1;
        }
    }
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
