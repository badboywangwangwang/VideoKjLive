//
//  GameClassificationViewController.m
//  yunbaolive
//
//  Created by mac on 2020/7/23.
//  Copyright © 2020 cat. All rights reserved.
//

#import "GameClassificationViewController.h"
#import "GameClassCell.h"
#import "JJCollectionViewRoundFlowLayout.h"
#import "MyCollectionReusableView.h"
#import "GameSearchViewController.h"
#import "ZYTabBar.h"
#import "GameWebViewController.h"
#import "GameClassListCell.h"
#import "GBPopMenuButtonView.h"
#define sign_key @"8df46a4cf536f7bd0512fad92357f6b0"
#define api_account @"826a10a77b9657c974e3cbe0dcb2cc73"

@interface GameClassificationViewController ()<UITableViewDelegate,UITableViewDataSource,UICollectionViewDelegate,UICollectionViewDataSource>{
     CGFloat oldOffset;
}
@property (nonatomic,strong)UITableView * tableV;
@property (nonatomic,strong)NSMutableArray * tableDatasout;
@property (nonatomic,strong)NSDictionary * tableCellDatasoutDic;
@property(nonatomic,strong)NSMutableArray*   isOpenArr;
@property (nonatomic,strong)UICollectionView * collectV;
@property (nonatomic,strong)NSMutableArray * collectDatasout;
@property (nonatomic,strong)UIView * navView;
@property (nonatomic,strong)NSString * collectHeaderTitle;
@end

@implementation GameClassificationViewController
#pragma mark - 导航返回
-(void)backAction{
    [self.navigationController popViewControllerAnimated:YES];
}
#pragma mark - 导航搜索
-(void)SearchAction{
    GameSearchViewController * gamesearchView = [[GameSearchViewController alloc]init];
   [[MXBADelegate sharedAppDelegate] pushViewController:gamesearchView animated:YES];
}
-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:YES];
    [self.navigationController setNavigationBarHidden:YES animated:nil];
    [self showTabBar];
//    [self getGameHttpInfo];
}
-(void)CreageNav{
    self.navView = [[UIView alloc]initWithFrame:CGRectMake(0, 0, Screen_width, IS_IPHONE_NAV_H)];
    self.navView.backgroundColor = [UIColor whiteColor];
    [self.view addSubview:self.navView];
    UIView * lineView = [[UIView alloc]initWithFrame:CGRectMake(0, IS_IPHONE_NAV_H-0.8, Screen_width, 0.8)];
    lineView.backgroundColor = [[UIColor lightGrayColor]colorWithAlphaComponent:0.8];
    [self.navView addSubview:lineView];
    UILabel * titlelab = [[UILabel alloc]initWithFrame:CGRectMake(0, IS_IPHONE_SB_H, Screen_width, IS_IPHONE_NAV_H-IS_IPHONE_SB_H)];
    titlelab.textAlignment =  NSTextAlignmentCenter;
    titlelab.textColor  =[UIColor blackColor];
    titlelab.text = @"游戏中心";
    [self.navView addSubview:titlelab];
    if (self.isPush) {
        UIButton * bacbtn = [[UIButton alloc]init];
        [bacbtn addTarget:self action:@selector(backAction) forControlEvents:UIControlEventTouchUpInside];
        [bacbtn setBackgroundImage:[UIImage imageNamed:@"navi_backImg"] forState:UIControlStateNormal];
        bacbtn.frame = CGRectMake(20, IS_IPHONE_SB_H, 30, titlelab.height);
        [self.navView addSubview:bacbtn];
    }
    UIButton * searchBtn = [[UIButton alloc]init];
    searchBtn.frame = CGRectMake(Screen_width-50, IS_IPHONE_SB_H, 30, titlelab.height);
    [searchBtn setImage:[UIImage imageNamed:@"game搜索"] forState:UIControlStateNormal];
    [searchBtn addTarget:self action:@selector(SearchAction) forControlEvents:UIControlEventTouchUpInside];
    [self.navView addSubview:searchBtn];
}
- (void)viewDidLoad {
    [super viewDidLoad];
    self.collectHeaderTitle = [[NSString alloc]init];
    self.view.backgroundColor = [UIColor whiteColor];
    // Do any additional setup after loading the view.
    [self CreageNav];
//    [self createUI];
    [self getGameHttpInfo];
    
    
}
#pragma mark - 接口请求
-(void)getGameHttpInfo{
    self.tableDatasout = [[NSMutableArray alloc]init];
    self.tableCellDatasoutDic = [[NSDictionary alloc]init];
    self.isOpenArr = [[NSMutableArray alloc]init];
    [YBToolClass postH5NetworkWithUrl:@"api/gamecenter/getgameclass" andParameter:@{} success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        NSLog(@"获取游戏返回 == %@",info);
        NSDictionary * infodic = info;
        
        NSDictionary * params = [infodic objectForKey:@"info"];
        NSArray * infoarr = [params allKeys];
        for (int i=0; i<infoarr.count; i++) {
            if (i==0) {
                [self.isOpenArr addObject:@"open"];
            }else{
                [self.isOpenArr addObject:@"close"];
            }
        }
        self.tableCellDatasoutDic = params;
        NSArray *resultArray = [infoarr sortedArrayUsingComparator:^NSComparisonResult(id obj1, id obj2) {
                NSString *str1 = obj1;
                NSString *str2 = obj2;
                NSComparisonResult result = [str1 compare:str2];
                return result == NSOrderedDescending; // 升序
            }];
        self.tableDatasout = [resultArray mutableCopy];
        for (int i=0;i<self.tableDatasout.count;i++) {
            NSString *nnstr = self.tableDatasout[i];
            if ([nnstr isEqualToString:@"MT"]) {
                [self.tableDatasout removeObject:nnstr];
            }
            if ([nnstr isEqual:@"CP"]) {
                [self.tableDatasout removeObject:nnstr];
            }
        }
        NSString * onegameStr = @"MT";
        [self.tableDatasout insertObject:@"CP" atIndex:0];
        [self.tableDatasout insertObject:onegameStr atIndex:1];
        [self.tableV reloadData];
        [self.tableV selectRowAtIndexPath:[NSIndexPath indexPathForRow:0 inSection:0]animated:YES scrollPosition:UITableViewScrollPositionNone];//tableview设置默认行必须放在reloaddata后
        NSString * NameStr = [self.tableDatasout firstObject];
        NSArray * firstgameArr = [self.tableCellDatasoutDic objectForKey:NameStr];
        NSDictionary * firstGameDic = [firstgameArr firstObject];
        NSString * headerTitle = [NSString stringWithFormat:@"%@%@",NameStr,[firstGameDic objectForKey:@"name"]];
        self.collectHeaderTitle = headerTitle;
        NSString * gameCid = [firstGameDic objectForKey:@"cid"];
        
        if ([NameStr isEqual:@"CP"]) {
            [self getCaipiaoGameList];
        }else{
           [self getGameList:NameStr.lowercaseString withCateid:gameCid andSeccid:@""];
        }
    } fail:^{
        
    }];

}
#pragma mark - 创建布局
-(UITableView *)tableV{
    if (_tableV==nil) {
        _tableV = [[UITableView alloc]initWithFrame:CGRectMake(0, IS_IPHONE_NAV_H, 100, Screen_height-IS_IPHONE_NAV_H) style:UITableViewStylePlain];
        _tableV.delegate = self;
        _tableV.dataSource = self;
        _tableV.separatorStyle = UITableViewCellSeparatorStyleNone;
        _tableV.backgroundColor = [UIColor groupTableViewBackgroundColor];
        _tableV.estimatedRowHeight = 0;
        _tableV.estimatedSectionHeaderHeight = 45;
        _tableV.estimatedSectionFooterHeight = 0;
        [self.view addSubview:_tableV];
    }
    return _tableV;
}
-(UICollectionView *)collectV{
    if (_collectV==nil) {
        JJCollectionViewRoundFlowLayout *layout = [[JJCollectionViewRoundFlowLayout alloc]init];
        layout.scrollDirection =  UICollectionViewScrollDirectionVertical;
        layout.isCalculateHeader =YES;
        layout.isCalculateFooter = YES;
        _collectV = [[UICollectionView alloc]initWithFrame:CGRectMake(100, 10+IS_IPHONE_NAV_H, SCREEN_WIDTH-100, SCREEN_HEIGHT-IS_IPHONE_NAV_H-IS_IPHONE_TAB_H) collectionViewLayout:layout];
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
        [self.view addSubview:_collectV];
    }
    return _collectV;
}
-(void)createUI{
    
   
    
   
}
#pragma mark - Tableviewdelegate
-(NSInteger) numberOfSectionsInTableView:(UITableView *)tableView
{
    return self.tableDatasout.count;
}

-(NSInteger) tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
     NSString*  state=[self.isOpenArr objectAtIndex:section];
    if ([state isEqualToString:@"open"]) {
        NSString * Name =  self.tableDatasout[section];
        NSArray * arr = [self.tableCellDatasoutDic objectForKey:Name];
        return arr.count;
    }
    return 0;
}

-(UITableViewCell*) tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    static NSString *CellTableIndentifier = @"CellTableIdentifier";
    GameClassListCell *cell = [tableView dequeueReusableCellWithIdentifier:CellTableIndentifier];
    if(cell == nil)
    {
        cell = [[GameClassListCell alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:CellTableIndentifier];
    }
    cell.backgroundColor = [UIColor clearColor];
    NSString * NameStr = self.tableDatasout[indexPath.section];
    //    cell.textLabel.text = [strArr componentsJoinedByString:@" "];
    
    NSArray * Arrdic = [self.tableCellDatasoutDic objectForKey:NameStr];
    NSDictionary * dic = Arrdic[indexPath.row];
    NSString * gameNae = [NSString stringWithFormat:@"%@%@",NameStr,[dic objectForKey:@"name"]];
    if ([NameStr isEqualToString:@"CP"]) {
        cell.textLabel.text =  [NSString stringWithFormat:@"%@",[dic objectForKey:@"name"]];
    }else{
        cell.textLabel.text =  gameNae;
    }

    cell.textLabel.textAlignment = NSTextAlignmentCenter;
    cell.textLabel.textColor =  [UIColor lightGrayColor];
    cell.textLabel.font = [UIFont systemFontOfSize:10];
    cell.textLabel.backgroundColor = [UIColor clearColor];
    UILabel * line = [[UILabel alloc]init];
//    [cell addSubview:line];
    line.frame = CGRectMake(0, cell.height-0.5, cell.width, 0.5);
    line.backgroundColor = [[UIColor lightGrayColor]colorWithAlphaComponent:0.5];
    return cell;
}
-(UIView*)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section
{
    UIView*  sectionBackView=[[UIView alloc] initWithFrame:CGRectMake(0, 0, 100, 45)];
    sectionBackView.backgroundColor=[UIColor groupTableViewBackgroundColor];
    UILabel*  nameLabel=[[UILabel alloc] initWithFrame:CGRectMake(15, 0, 60, 44)];
//    NSDictionary * dic = self.tableDatasout[section];
    NSString * namestr = self.tableDatasout[section];
    NSString * imagename =  self.isOpenArr[section];
    if ([imagename isEqualToString:@"open"]) {
        nameLabel.textColor =[UIColor whiteColor];
        sectionBackView.backgroundColor=normalColors;
    }else{
        nameLabel.textColor = [UIColor blackColor];
        sectionBackView.backgroundColor=[UIColor groupTableViewBackgroundColor];
    }
    nameLabel.text=[NSString gameNameChange:namestr];
    nameLabel.textAlignment =  NSTextAlignmentLeft;
    nameLabel.font = [UIFont systemFontOfSize:10];
    [sectionBackView addSubview:nameLabel];
    UILabel * line = [[UILabel alloc]init];
    line.backgroundColor = [[UIColor lightGrayColor]colorWithAlphaComponent:0.8];
    line.frame = CGRectMake(0, 44.5, 100, 0.5);
    [sectionBackView addSubview:line];
    UIImageView * imageV = [[UIImageView alloc]init];
    imageV.frame =  CGRectMake(82, 20, 10, 10);
    imageV.image = [UIImage imageNamed:imagename];
    [sectionBackView addSubview:imageV];
    UIButton*  button=[UIButton buttonWithType:UIButtonTypeCustom];
    [button setFrame:CGRectMake(0, 0, 100, 50)];
    button.tag=100+section;
    [button addTarget:self action:@selector(ClickSection:) forControlEvents:UIControlEventTouchUpInside];
    [sectionBackView addSubview:button];
    return sectionBackView;
}
#pragma mark - 折叠效果
-(void)ClickSection:(UIButton*)sender{
//    NSDictionary * dic = [self.tableDatasout objectAtIndex:sender.tag-100];
    NSString*  state=[self.isOpenArr objectAtIndex:sender.tag-100];
//    NSString*  state=[dic objectForKey:@"isopen"];
    if ([state isEqualToString:@"open"]) {
        state=@"close";
    }else
    {
        state=@"open";
    }
//    self.isOpenArr[sender.tag-100]=state;
    int tag = (int)sender.tag-100;
    for (int i=0; i<self.isOpenArr.count; i++) {
        if (i == tag) {
            self.isOpenArr[i]=state;
        }else{
            self.isOpenArr[i]=@"close";
        }
    }
//    NSIndexSet *indexSet = [[NSIndexSet alloc] initWithIndex:sender.tag-100];
//    NSLog(@"=====%ld",sender.tag-100);
//    [self.tableV reloadSections:indexSet withRowAnimation:UITableViewRowAnimationAutomatic];
    [self.tableV reloadData];
    [self.tableV selectRowAtIndexPath:[NSIndexPath indexPathForRow:0 inSection:tag]animated:YES scrollPosition:UITableViewScrollPositionNone];//tableview设置默认行必须放在
    NSString * NameStr = self.tableDatasout[tag];
    NSArray * firstgameArr = [self.tableCellDatasoutDic objectForKey:NameStr];
    NSDictionary * firstGameDic = [firstgameArr firstObject];
   
    
    NSString * gameCid = [firstGameDic objectForKey:@"cid"];
    if ([NameStr isEqual:@"CP"]) {
        //彩票游戏
        NSString * headerTitle = [NSString stringWithFormat:@"%@",[firstGameDic objectForKey:@"name"]];
               self.collectHeaderTitle = headerTitle;
          [self getCaipiaoGameList];
        
    }else{
        //三方游戏
         NSString * headerTitle = [NSString stringWithFormat:@"%@%@",NameStr,[firstGameDic objectForKey:@"name"]];
        self.collectHeaderTitle = headerTitle;
      [self getGameList:NameStr.lowercaseString withCateid:gameCid andSeccid:@""];
        
    }
    
    
}
-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath{
    return 45;
}
-(void) tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    NSLog(@"tablview 选中");
    NSString * NameStr = self.tableDatasout[indexPath.section];
    NSArray * firstgameArr = [self.tableCellDatasoutDic objectForKey:NameStr];
    NSDictionary * firstGameDic = firstgameArr [indexPath.row];
    NSString * headerTitle = [NSString stringWithFormat:@"%@%@",NameStr,[firstGameDic objectForKey:@"name"]];
    self.collectHeaderTitle = headerTitle;
    NSString * gameCid = [firstGameDic objectForKey:@"cid"];
     if ([NameStr isEqual:@"CP"]) {
         [self getCaipiaoGameList];
     }else{
         [self getGameList:NameStr.lowercaseString withCateid:gameCid andSeccid:@""];
     }
    
    
}
#pragma mark - 获取彩票游戏
-(void)getCaipiaoGameList{
    //api/gamecenter/getLotterygame
    [MBProgressHUD showMessage:@"" toView:self.collectV];
    [YBToolClass postH5NetworkWithUrl:@"api/gamecenter/getLotterygame" andParameter:nil success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        if (code == 0) {
             NSLog(@"获取游戏分类列表 = %@",info);
                   NSDictionary * dicinf = info;
                   NSArray * gamelist = [dicinf objectForKey:@"info"];
                   self.collectDatasout = [gamelist mutableCopy];
                   [self.collectV reloadData];
            [MBProgressHUD hideHUDForView:self.collectV];
        }
        [MBProgressHUD hideHUDForView:self.collectV];
    } fail:^{
        [MBProgressHUD hideHUDForView:self.collectV];
    }];
}
#pragma mark - 获取三方游戏分类列表
-(void)getGameList:(NSString *)plat_type{
/**
 plat_type    string    32    是    平台类型（参见附录平台类型）
 sign_key    string    32    是    加密签名
 keyword    string    100    可选参数    搜索游戏中英文名称和游戏关键词
 category_id    int    10    可选参数    一级分类id
 sec_category_id    int    10    可选参数    二级分类id
 code    string    32    是    md5(sign_key+api_account+plat_type)
 */
    [MBProgressHUD showMessage:@"" toView:self.collectV];
    NSDictionary * param = @{@"plat_type":plat_type};
    [YBToolClass postH5NetworkWithUrl:@"api/gamecenter/getgamecode" andParameter:param success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        if (code == 0) {
             NSLog(@"获取游戏分类列表 = %@",info);
                   NSDictionary * dicinf = info;
                   NSArray * gamelist = [dicinf objectForKey:@"info"];
                   self.collectDatasout = [gamelist mutableCopy];
                   [self.collectV reloadData];
            [MBProgressHUD hideHUDForView:self.collectV];
        }
        [MBProgressHUD hideHUDForView:self.collectV];
    } fail:^{
        [MBProgressHUD hideHUDForView:self.collectV];
    }];
}
-(void)getGameList:(NSString *)plat_type withCateid:(NSString *)cid andSeccid:(NSString *)scid{
/**
 plat_type    string    32    是    平台类型（参见附录平台类型）
 sign_key    string    32    是    加密签名
 keyword    string    100    可选参数    搜索游戏中英文名称和游戏关键词
 category_id    int    10    可选参数    一级分类id
 sec_category_id    int    10    可选参数    二级分类id
 code    string    32    是    md5(sign_key+api_account+plat_type)
 */
    [MBProgressHUD showMessage:@"" toView:self.collectV];
     NSDictionary * param = @{@"plat_type":plat_type,@"category_id":cid};
    [YBToolClass postH5NetworkWithUrl:@"api/gamecenter/getgamecode" andParameter:param success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        if (code == 0) {
             NSLog(@"获取游戏分类列表 = %@",info);
                   NSDictionary * dicinf = info;
                   NSArray * gamelist = [dicinf objectForKey:@"info"];
                   self.collectDatasout = [gamelist mutableCopy];
                   [self.collectV reloadData];
            [MBProgressHUD hideHUDForView:self.collectV];
        }
        [MBProgressHUD hideHUDForView:self.collectV];
    } fail:^{
        [MBProgressHUD hideHUDForView:self.collectV];
    }];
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
    return self.collectDatasout.count;
}
/**
 创建cell
 */
- (__kindof UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath{
   static NSString *ID=@"GameClassCell";
    GameClassCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:ID forIndexPath:indexPath];
    NSDictionary * dic = self.collectDatasout[indexPath.row];
    NSString  * imgurl = [dic objectForKey:@"image"];
    NSString *imageUrl =[NSString stringWithFormat:@"%@%@",h5url,imgurl];
    NSString * name = [dic objectForKey:@"name"];
    cell.name.text = name;
    if ([dic objectForKey:@"cpcode"]!=nil) {
        [cell.icon yy_setImageWithURL:[NSURL URLWithString:imgurl] options:YYWebImageOptionProgressive];
    }else{
         [cell.icon yy_setImageWithURL:[NSURL URLWithString:imageUrl] options:YYWebImageOptionProgressive];
    }
   
    cell.icon.contentMode = UIViewContentModeScaleAspectFill;
    return cell;
    
}

/**
 点击某个cell
 */
- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath{
     
    NSDictionary * dic = self.collectDatasout[indexPath.row];
    NSLog(@"点击某个celldic ==");
    if ([dic objectForKey:@"cpcode"]!=nil) {
        /**
            http://47.242.167.63:7979/wap/Funpay/onepointlottery?mobile=1590290818213201706666&nickname=%E8%90%8C*%E6%96%B06666&uid=54726&token=cf27bbcdd5212f77523af5341386ea69
         */
         [MBProgressHUD hideHUD];
        NSString * linkurl = [NSString stringWithFormat:@"%@",[dic objectForKey:@"link_url"]];
        NSUserDefaults *userDefaults = [NSUserDefaults standardUserDefaults];
        NSString * weburl = [NSString stringWithFormat:@"%@%@?mobile=%@&nickname=%@&uid=%@&token=%@",[userDefaults objectForKey:@"wx_siteurl"],linkurl,[Config getphoneNubmer],[Config getOwnNicename],[Config getOwnID],[Config getOwnToken]];
        YBWebViewController *VC = [[YBWebViewController alloc]init];
        VC.titles = [NSString stringWithFormat:@"%@",[dic objectForKey:@"name"]];
        VC.urls = weburl;
        VC.itemID = @"1000";
        [[MXBADelegate sharedAppDelegate] pushViewController:VC animated:YES];
    }else{
        [MBProgressHUD showMessage:@"" toView:self.collectV];
        NSString * plat_type = [dic objectForKey:@"plat_type"];
          NSString * category_id = [dic objectForKey:@"category_id"];
          NSString * ng_game_code = [dic objectForKey:@"ng_game_code"];
          NSString * category_name = [dic objectForKey:@"category_name"];
          NSString * gameType = [NSString gameType:category_id];
          [self createGameuserWith:plat_type.lowercaseString andCateGoryid:gameType andgamecode:ng_game_code];
    }
  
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
            NSString * dataStr = [arrdic objectForKey:@"data"];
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
    return CGSizeMake((SCREEN_WIDTH-160)/3-10,(SCREEN_WIDTH-160)/3+10);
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
            view.myLabel.text = self.collectHeaderTitle;
            return view;
        }else{
            view.myLabel.text = @"Footer";
            return view;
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

- (void)scrollViewWillBeginDragging:(UIScrollView *)scrollView {
    oldOffset = scrollView.contentOffset.y;
}
- (void)scrollViewDidScroll:(UIScrollView *)scrollView{
    if (scrollView.contentOffset.y > oldOffset) {
        if (scrollView.contentOffset.y > 0) {
            if (self.navView.hidden == YES) {
                return;
            }
            [self hideTabBar];
            [self.navView setFrame:CGRectMake(0,-IS_IPHONE_NAV_H, SCREEN_WIDTH, IS_IPHONE_NAV_H)];
            self.navView.hidden = YES;
//            [self.tableV setFrame:CGRectMake(0, 0, 100, Screen_height)];
//            [self.collectV setFrame:CGRectMake(100, 10, SCREEN_WIDTH-100, SCREEN_HEIGHT-40)];
            [self.tableV mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.top.mas_equalTo(self.navView.mas_bottom).offset(0);
                make.bottom.mas_equalTo(0);
                make.left.mas_equalTo(0);
                make.width.mas_equalTo(100);
            }];
            [self.collectV mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.top.mas_equalTo(self.navView.mas_bottom).offset(10);
                make.bottom.mas_equalTo(-10);
                make.left.mas_equalTo(100);
                make.right.mas_equalTo(0);
            }];
        }
    }else{
       
        if (self.navView.hidden == NO) {
            return;
        }
         [self showTabBar];
        [self.navView setFrame:CGRectMake(0,0, SCREEN_WIDTH, IS_IPHONE_NAV_H)];
        self.navView.hidden = NO;
//        [self.tableV setFrame:CGRectMake(0, IS_IPHONE_NAV_H, 100, Screen_height-IS_IPHONE_NAV_H)];
//        [self.collectV setFrame:CGRectMake(100, 10+IS_IPHONE_NAV_H, SCREEN_WIDTH-100, SCREEN_HEIGHT-40-IS_IPHONE_NAV_H)];
      [self.tableV mas_remakeConstraints:^(MASConstraintMaker *make) {
          make.top.mas_equalTo(IS_IPHONE_NAV_H);
          make.bottom.mas_equalTo(-IS_IPHONE_NAV_H);
          make.left.mas_equalTo(0);
          make.width.mas_equalTo(100);
      }];
//      [self.collectV mas_remakeConstraints:^(MASConstraintMaker *make) {
//          make.top.mas_equalTo(10+IS_IPHONE_NAV_H);
//          make.bottom.mas_equalTo(-kTabBarHeight-20);
//          make.left.mas_equalTo(100);
//          make.right.mas_equalTo(0);
//      }];
    }
}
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
