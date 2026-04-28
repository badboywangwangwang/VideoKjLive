//
//  GameSearchViewController.m
//  yunbaolive
//
//  Created by mac on 2020/7/23.
//  Copyright © 2020 cat. All rights reserved.
//

#import "GameSearchViewController.h"
#import "ZYTabBar.h"
#import "HXSearchBar.h"
#import "fansModel.h"
#import "fans.h"
#import "LivePlay.h"
#import "otherUserMsgVC.h"
#import "GameClassCell.h"
#import "GameWebViewController.h"
#import "JJCollectionViewRoundFlowLayout.h"
#import "MyCollectionReusableView.h"
@interface GameSearchViewController ()<UISearchBarDelegate,UITableViewDataSource,UITableViewDelegate,guanzhu ,UICollectionViewDelegate,UICollectionViewDataSource>
{
    UIImageView *imageView;
    HXSearchBar *searchBars;
    int page;

}
@property(nonatomic,strong)NSMutableArray *allArray;
@property (nonatomic,strong)UICollectionView * collectV;
@end

@implementation GameSearchViewController
-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:YES];
    [self hideTabBar];
}
-(void)viewDidDisappear:(BOOL)animated{
    [super viewDidAppear:YES];
    [self showTabBar];
}
-(void)backAction{
    [self.navigationController popViewControllerAnimated:YES];
}
-(UICollectionView *)collectV{
    if (_collectV==nil) {
        JJCollectionViewRoundFlowLayout *layout = [[JJCollectionViewRoundFlowLayout alloc]init];
        layout.scrollDirection =  UICollectionViewScrollDirectionVertical;
        layout.isCalculateHeader =YES;
        layout.isCalculateFooter = YES;
        _collectV = [[UICollectionView alloc]initWithFrame:CGRectMake(0, 10+IS_IPHONE_NAV_H, SCREEN_WIDTH-100, SCREEN_HEIGHT-IS_IPHONE_NAV_H-IS_IPHONE_TAB_H) collectionViewLayout:layout];
        _collectV.backgroundColor = [UIColor whiteColor];
        _collectV.delegate = self;
        _collectV.dataSource = self;
        _collectV.alwaysBounceVertical = NO;  // 垂直
        _collectV.alwaysBounceHorizontal = NO;   // 水平
        _collectV.contentSize = CGSizeMake(0, 0);
        _collectV.scrollEnabled = YES;
        [_collectV registerNib:[UINib nibWithNibName:@"GameClassCell" bundle:nil] forCellWithReuseIdentifier:@"GameClassCell"];
        [_collectV registerClass:[MyCollectionReusableView class] forSupplementaryViewOfKind:UICollectionElementKindSectionHeader withReuseIdentifier:NSStringFromClass([MyCollectionReusableView class])];
        [_collectV registerClass:[MyCollectionReusableView class] forSupplementaryViewOfKind:UICollectionElementKindSectionFooter withReuseIdentifier:NSStringFromClass([MyCollectionReusableView class])];
       
    }
    return _collectV;
}
- (void)viewDidLoad {
    [super viewDidLoad];
    self.allArray = [[NSMutableArray alloc]init];
    self.view.backgroundColor = [UIColor whiteColor];
    // Do any additional setup after loading the view.
    self.navigationController.interactivePopGestureRecognizer.delegate = (id) self;
    self.navigationController.navigationBar.hidden = YES;
    self.automaticallyAdjustsScrollViewInsets = NO;
    page = 1;
    [self addSearchBar];
    [self collectV];
    self.collectV.backgroundColor = [UIColor groupTableViewBackgroundColor];
    [self.view addSubview:_collectV];
    [_collectV mas_remakeConstraints:^(MASConstraintMaker *make) {
       make.top.mas_equalTo(self->searchBars.mas_bottom).offset(10);
       make.left.mas_equalTo(0);
       make.right.mas_equalTo(0);
       make.bottom.mas_equalTo(0);
    }];
   
    imageView = [[UIImageView alloc] initWithFrame:CGRectMake(0.35 * _window_width, 0.25 * _window_height, 0.3 * _window_width,  0.3 * _window_width)];
    imageView.image = [UIImage imageNamed:@"搜索（无）"];
    imageView.contentMode = UIViewContentModeScaleAspectFit;
    imageView.hidden = YES;
    [self.view addSubview:imageView];
}
#pragma mark - UICollectionViewDelegate,UICollectionViewDataSource
//返回section个数
- (NSInteger)numberOfSectionsInCollectionView:(UICollectionView *)collectionView
{
    return 1;
}
//每个section的item个数
- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section
{
    return self.allArray.count;
}
/**
 创建cell
 */
- (__kindof UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath{
   static NSString *ID=@"GameClassCell";
    GameClassCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:ID forIndexPath:indexPath];
    NSDictionary * dic = self.allArray[indexPath.row];
    NSString  * imgurl = [dic objectForKey:@"image"];
    NSString *imageUrl =[NSString stringWithFormat:@"%@%@",h5url,imgurl];
    NSString * name = [dic objectForKey:@"name"];
    cell.name.text = name;
    [cell.icon yy_setImageWithURL:[NSURL URLWithString:imageUrl] options:YYWebImageOptionProgressive];
//    cell.icon.layer.masksToBounds = YES;
//    cell.icon.layer.cornerRadius =  cell.icon.frame.size.width/2;
    cell.icon.contentMode = UIViewContentModeScaleAspectFill;
    return cell;
}

/**
 点击某个cell
 */
- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath{
     [MBProgressHUD showMessage:@"" toView:self.collectV];
    NSDictionary * dic = self.allArray[indexPath.row];
    NSLog(@"点击某个celldic ==");
    NSString * plat_type = [dic objectForKey:@"plat_type"];
//    NSString * category_id = [dic objectForKey:@"category_id"];
    NSString * category_id = [dic objectForKey:@"category_id"];
    NSString * ng_game_code = [dic objectForKey:@"ng_game_code"];
//    NSString * category_name = [dic objectForKey:@"category_name"];
    NSString * gameType = [NSString gameType:category_id];
    [self createGameuserWith:plat_type.lowercaseString andCateGoryid:gameType andgamecode:ng_game_code];
}
#pragma mark - 创建游戏账户
-(void)createGameuserWith:(NSString *)plat_type andCateGoryid:(NSString *)cateGoryid andgamecode:(NSString *)gameCode{
    //create_user
    /**
// 字段名称    类型    长度    必选    说明
// username    string    5-11    是    会员名称，不需要前缀 （用户名为5-11的字母加数字）
// sign_key    string    32    是    加密签名
// plat_type    string    32    是    平台类型（参见附录平台类型）
// code    string    32    是    md5(sign_key+api_account+plat_type+username)
     */
    
    NSString * userName = [NSString stringWithFormat:@"%@",[Config getphoneNubmer]];
    NSDictionary * param = @{@"username":userName,@"plat_type":plat_type};
    [YBToolClass postH5NetworkWithUrl:@"api/gamecenter/get_username" andParameter:param success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
       
        NSDictionary * infodic = info;
        id  ddcinfo = [infodic objectForKey:@"info"];
        if ([ddcinfo isKindOfClass:[NSArray class]]) {
           NSDictionary * arrdic = [ddcinfo firstObject];
            NSString * dataStr = [arrdic objectForKey:@"username"];
            NSString * auto_trans = [arrdic objectForKey:@"auto_trans"];
            NSString * playtype = [arrdic objectForKey:@"plat_type"];
            NSString * balance = [arrdic objectForKey:@"balance"];
            if ([auto_trans intValue]==1) {
                [self gamecentertrans_balanceusername:playtype];
            }
             NSLog(@"创建游戏账户=%@",info);
            if (!SCPNullString(dataStr)) {
               [self getGameUrlWithName:dataStr andplat_type:plat_type andgame_type:cateGoryid andgameCode:gameCode andbalance:balance andauto_trans:auto_trans];
            }
        }else if ([ddcinfo isKindOfClass:[NSDictionary class]]){
             NSString * dataStr = [ddcinfo objectForKey:@"username"];
            NSString * auto_trans = [ddcinfo objectForKey:@"auto_trans"];
            NSString * playtype = [ddcinfo objectForKey:@"plat_type"];
            NSString * balance = [ddcinfo objectForKey:@"balance"];
            if ([auto_trans intValue]==1) {
                [self gamecentertrans_balanceusername:playtype];
            }
             NSLog(@"创建游戏账户=%@",info);
            if (!SCPNullString(dataStr)) {
                [self getGameUrlWithName:dataStr andplat_type:plat_type andgame_type:cateGoryid andgameCode:gameCode andbalance:balance andauto_trans:auto_trans];
            }
        }
//        NSDictionary * arrdic  = [infodic objectForKey:@"info"];
        
//        NSDictionary * arrdic = [infoarr firstObject];
       
    } fail:^{
        
    }];
     
}
-(void)gamecentertrans_balanceusername:(NSString *)plat_type{
    [YBToolClass postH5NetworkWithUrl:@"api/gamecenter/trans_balance?username" andParameter:@{@"plat_type":plat_type,@"username":[Config getphoneNubmer],@"uid":[Config getOwnID],@"token":[Config getOwnToken]} success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        NSLog(@"全部转入 = %@",info);
        NSDictionary * infodic = info;
        NSString * codestr = [infodic objectForKey:@"code"];
        NSString * msgstr = [infodic objectForKey:@"msg"];
        if ([codestr intValue]==0) {
            [MBProgressHUD showSuccess:msgstr];
        }else{
            [MBProgressHUD showError:msgstr];
        }
    } fail:^{
        
    }];
}
#pragma mark - 获取游戏地址
-(void)getGameUrlWithName:(NSString *)name andplat_type:(NSString *)plat_type andgame_type:(NSString *)game_type andgameCode:(NSString *)gamecode andbalance:(NSString *)balance andauto_trans:(NSString *)auto_trans{
    //game_login
    NSDictionary * param = @{@"username":name,@"plat_type":plat_type,@"game_type":game_type,@"is_mobile_url":@"1",@"game_code":gamecode};
    [YBToolClass postH5NetworkWithUrl:@"api/gamecenter/game_login" andParameter:param success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        NSLog(@"获取游戏地址 == %@",info);
        NSDictionary * dic = info;
         NSDictionary * infodic  = [dic objectForKey:@"info"];
        NSString * gameUrl = [infodic objectForKey:@"data"];
        NSLog(@"获取游戏地址 == %@",gameUrl);
        if ([gameUrl isKindOfClass:[NSString class]]) {
            GameWebViewController * gameWerb = [[GameWebViewController alloc]init];
            gameWerb.gameUr = gameUrl;
            gameWerb.balance = balance;
            gameWerb.andauto_trans =  auto_trans;
            gameWerb.playtype = plat_type;
            [self.navigationController pushViewController:gameWerb animated:YES];
        }
    } fail:^{
        
    }];
    [MBProgressHUD hideHUDForView:self.collectV];
    
}
/**
 cell的大小
 */
- (CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout*)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath{
    return CGSizeMake((SCREEN_WIDTH-60)/4-10,(SCREEN_WIDTH-60)/4+10);
}
/**
 每个分区的内边距（上左下右）
 */
- (UIEdgeInsets)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout*)collectionViewLayout insetForSectionAtIndex:(NSInteger)section{
    return UIEdgeInsetsMake(0,20,20,20);
}
//设置每个item水平间距
- (CGFloat)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout minimumInteritemSpacingForSectionAtIndex:(NSInteger)section
{
    return 5;
}


//设置每个item垂直间距
- (CGFloat)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout minimumLineSpacingForSectionAtIndex:(NSInteger)section
{
    return 5;
}


- (UIEdgeInsets)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout*)collectionViewLayout borderEdgeInsertsForSectionAtIndex:(NSInteger)section{
    return UIEdgeInsetsMake(10, 30, 15, -10);
}

- (JJCollectionViewRoundConfigModel *)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout configModelForSectionAtIndex:(NSInteger)section{
    JJCollectionViewRoundConfigModel *model = [[JJCollectionViewRoundConfigModel alloc]init];
    model.cornerRadius = 8;
    model.shadowColor = [UIColor colorWithRed:204/255.0 green:204/255.0 blue:204/255.0 alpha:0.6];
    model.shadowOffset = CGSizeMake(0,3);
    model.shadowOpacity = 1;
    model.shadowRadius = 4;
    model.backgroundColor = [UIColor whiteColor];
       
    return model;
}


#pragma mark - header&footer

- (CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout referenceSizeForHeaderInSection:(NSInteger)section{
//    if (self.isHaveHeaderFooterView) {
        return CGSizeMake(100, 60);
//    }
//    return CGSizeMake(0, 0);
}

- (UICollectionReusableView *)collectionView:(UICollectionView *)collectionView viewForSupplementaryElementOfKind:(NSString *)kind atIndexPath:(NSIndexPath *)indexPath{
     MyCollectionReusableView *view = [collectionView dequeueReusableSupplementaryViewOfKind:kind withReuseIdentifier:NSStringFromClass([MyCollectionReusableView class]) forIndexPath:indexPath];
        if ([kind isEqualToString:UICollectionElementKindSectionHeader]) {
            view.myLabel.text = @"搜索结果";
            return view;
        }else{
            view.myLabel.text = @"Footer";
            return view;
        }
}
//添加搜索条
- (void)addSearchBar {
    //加上 搜索栏
    searchBars = [[HXSearchBar alloc] initWithFrame:CGRectMake(10,10 + statusbarHeight, self.view.frame.size.width -20,60)];
    searchBars.backgroundColor = [UIColor clearColor];
    searchBars.delegate = self;
    //输入框提示
    searchBars.placeholder = YZMsg(@"请输入您要搜索的游戏昵称");
    //光标颜色
    searchBars.cursorColor = normalColors;
    //TextField
    searchBars.searchBarTextField.layer.cornerRadius = 16;
    searchBars.searchBarTextField.layer.masksToBounds = YES;
    searchBars.searchBarTextField.backgroundColor = RGB(241, 241, 241);
    //清除按钮图标
    //去掉取消按钮灰色背景
    searchBars.hideSearchBarBackgroundImage = YES;
    searchBars.searchBarTextField.font = [UIFont systemFontOfSize:14];
    [searchBars becomeFirstResponder];
    [self.view addSubview:searchBars];
}
//已经开始编辑时的回调
- (void)searchBarTextDidBeginEditing:(UISearchBar *)searchBar {
    HXSearchBar *sear = (HXSearchBar *)searchBar;
    //取消按钮
    sear.cancleButton.backgroundColor = [UIColor clearColor];
    [sear.cancleButton setTitle:YZMsg(@"取消") forState:UIControlStateNormal];
    [sear.cancleButton setTitleColor:[UIColor grayColor] forState:UIControlStateNormal];
    sear.cancleButton.titleLabel.font = [UIFont systemFontOfSize:14];
}
//搜索按钮
- (void)searchBarSearchButtonClicked:(UISearchBar *)searchBar {
    
    [self.allArray removeAllObjects];
    [self.collectV reloadData];
    page = 1;
    [self getIN];
    [searchBar resignFirstResponder];

}
-(void)searchBar:(UISearchBar *)searchBar textDidChange:(NSString *)searchText{
    
    [self.allArray removeAllObjects];
    [self.collectV reloadData];
    page = 1;
    [self getIN];
}
//取消按钮点击的回调
- (void)searchBarCancelButtonClicked:(UISearchBar *)searchBar {
    searchBar.showsCancelButton = NO;
    searchBar.text = nil;
    [self.view endEditing:YES];
    [self.navigationController popViewControllerAnimated:YES];
    [self dismissViewControllerAnimated:YES completion:nil];
}
-(void)scrollViewDidScroll:(UIScrollView *)scrollView{
    [self.view endEditing:YES];
}
-(void)getIN{
    if (searchBars.text.length<1) {
        if (self.allArray.count == 0) {
                imageView.hidden = NO;
            }
        else{
            imageView.hidden = YES;
        }
        return;
    }
    [MBProgressHUD showMessage:@""];
    [YBToolClass postH5NetworkWithUrl:@"api/gamecenter/searchgame" andParameter:@{@"gamename":searchBars.text} success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        NSLog(@"搜索结果 == %@",info);
        NSDictionary * dicinfo = info;
        NSString * codestr = [dicinfo objectForKey:@"code"];
        if ([codestr intValue]==0) {
             NSArray * searchList = [dicinfo objectForKey:@"info"];
            self.allArray =[searchList mutableCopy];
            [self.collectV reloadData];
        }
 
            if (self.allArray.count == 0) {
                imageView.hidden = NO;
            }
        else{
            imageView.hidden = YES;
        }
        [MBProgressHUD hideHUD];
    } fail:^{
        imageView.hidden = NO;
    }];

}
/*
#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
*/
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

-(void)touchesBegan:(NSSet *)touches withEvent:(UIEvent *)event
{
    [self.view endEditing:YES];
} 
@end
