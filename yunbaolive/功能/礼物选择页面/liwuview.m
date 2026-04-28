#import "liwuview.h"
#import "TYPagerView.h"
#import "TYTabPagerBar.h"
#import "giftContentView.h"



@interface liwuview ()<TYPagerViewDataSource, TYPagerViewDelegate,TYTabPagerBarDataSource,TYTabPagerBarDelegate,giftContentViewDelegate>
{
    giftContentView *allGiftView;
    giftContentView *bagGiftView;
    giftContentView *propGiftView;
    UIButton *luckyBtn;
    UILabel *luckylabel;
}
@property(nonatomic,strong)CABasicAnimation *animation;
@property (nonatomic, weak) TYTabPagerBar *tabBar;
@property (nonatomic, weak) TYPagerView *pageView;

@property (nonatomic, strong) NSArray *datas;

@end
@implementation liwuview
-(instancetype)initWithDic:(NSDictionary *)playdic andMyDic:(NSMutableArray *)myDic{
    self = [super init];
    if (self) {
        self.backgroundColor = RGB_COLOR(@"#000000", 0.96);
        TYTabPagerBar *tabBar = [[TYTabPagerBar alloc]init];
        tabBar.frame = CGRectMake(0, 0, _window_width/2, 30);
        tabBar.layout.barStyle = TYPagerBarStyleProgressElasticView;
        tabBar.dataSource = self;
        tabBar.delegate = self;
        tabBar.layout.cellWidth = 60;
        [tabBar registerClass:[TYTabPagerBarCell class] forCellWithReuseIdentifier:[TYTabPagerBarCell cellIdentifier]];
        [self addSubview:tabBar];
        _tabBar = tabBar;
        TYPagerView *pageView = [[TYPagerView alloc]init];
        pageView.frame = CGRectMake(0, 40, _window_width, _window_width/2+60+ShowDiff);
        pageView.layout.autoMemoryCache = NO;
        pageView.dataSource = self;
        pageView.delegate = self;
        [pageView.layout registerClass:[UIView class] forItemWithReuseIdentifier:@"cellId"];
        pageView.scrollView.bounces = NO;
        [self addSubview:pageView];
        _pageView = pageView;

        if ([[common getIsTXfiter] isEqual:@"1"]) {
            _datas = @[YZMsg(@"礼物"),YZMsg(@"背包")];
        }else{
            _datas = @[YZMsg(@"礼物"),YZMsg(@"道具"),YZMsg(@"背包")];
            propGiftView = [[giftContentView alloc]initWithFrame:CGRectMake(0, 0, _window_width, _window_width/2+60+ShowDiff) andZhuboMsg:playdic andIsbag:NO andTag:@"prop"];
            propGiftView.delegate = self;
        }

        allGiftView = [[giftContentView alloc]initWithFrame:CGRectMake(0, 0, _window_width, _window_width/2+60+ShowDiff) andZhuboMsg:playdic andIsbag:NO andTag:@"gift"];
        allGiftView.delegate = self;
        

        
        bagGiftView = [[giftContentView alloc]initWithFrame:CGRectMake(0, 0, _window_width, _window_width/2+60+ShowDiff) andZhuboMsg:playdic andIsbag:YES andTag:@"bag"];
        bagGiftView.delegate = self;

        
        
        //底部条
        
        [_tabBar reloadData];
        [_pageView updateData];
        [self creatLuckyMessageBtn];


    }
    return self;
}

#pragma mark - TYTabPagerBarDataSource

- (NSInteger)numberOfItemsInPagerTabBar {
    return _datas.count;
}

- (UICollectionViewCell<TYTabPagerBarCellProtocol> *)pagerTabBar:(TYTabPagerBar *)pagerTabBar cellForItemAtIndex:(NSInteger)index {
    UICollectionViewCell<TYTabPagerBarCellProtocol> *cell = [pagerTabBar dequeueReusableCellWithReuseIdentifier:[TYTabPagerBarCell cellIdentifier] forIndex:index];
    cell.titleLabel.text = _datas[index];
    return cell;
}

#pragma mark - TYTabPagerBarDelegate

- (CGFloat)pagerTabBar:(TYTabPagerBar *)pagerTabBar widthForItemAtIndex:(NSInteger)index {
    NSString *title = _datas[index];
    return [pagerTabBar cellWidthForTitle:title];
}

- (void)pagerTabBar:(TYTabPagerBar *)pagerTabBar didSelectItemAtIndex:(NSInteger)index {
    [_pageView scrollToViewAtIndex:index animate:YES];
}

#pragma mark - TYPagerViewDataSource

- (NSInteger)numberOfViewsInPagerView {
    return _datas.count;
}

- (UIView *)pagerView:(TYPagerView *)pagerView viewForIndex:(NSInteger)index prefetching:(BOOL)prefetching {
    if (index == 0) {
        return allGiftView;
    }else if (index == 1){
        if ([[common getIsTXfiter] isEqual:@"1"]) {
            return bagGiftView;
        }else{
            return propGiftView;
        }
    } else{
        return bagGiftView;
    }
}

#pragma mark - TYPagerViewDelegate

- (void)pagerView:(TYPagerView *)pagerView willAppearView:(UIView *)view forIndex:(NSInteger)index {
    if (view == allGiftView) {
        luckyBtn.hidden = NO;
        luckylabel.text = @"幸运礼物说明";
    }else if (view == propGiftView){
        luckyBtn.hidden = NO;
        luckylabel.text = @"道具礼物说明";
    } else{
        luckyBtn.hidden = YES;
    }
}

- (void)pagerView:(TYPagerView *)pagerView willDisappearView:(UIView *)view forIndex:(NSInteger)index {
    DLog(@"---------willDisappearView:%ld",index);

}

- (void)pagerView:(TYPagerView *)pagerView transitionFromIndex:(NSInteger)fromIndex toIndex:(NSInteger)toIndex animated:(BOOL)animated {
    DLog(@"fromIndex:%ld, toIndex:%ld",fromIndex,toIndex);
    [_tabBar scrollToItemFromIndex:fromIndex toIndex:toIndex animate:animated];
}

- (void)pagerView:(TYPagerView *)pagerView transitionFromIndex:(NSInteger)fromIndex toIndex:(NSInteger)toIndex progress:(CGFloat)progress {
    //DLog(@"fromIndex:%ld, toIndex:%ld progress%.3f",fromIndex,toIndex,progress);
    [_tabBar scrollToItemFromIndex:fromIndex toIndex:toIndex progress:progress];
}
//重置礼物列表下方的机票数量
-(void)chongzhiV:(NSString *)coins{
    [allGiftView chongzhiV:coins];
}
- (void)creatLuckyMessageBtn{
        luckyBtn = [UIButton buttonWithType:0];
        [luckyBtn addTarget:self action:@selector(luckyBtnClick) forControlEvents:UIControlEventTouchUpInside];
        [self addSubview:luckyBtn];
        [luckyBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self);
            make.right.equalTo(self).offset(-10);
            make.height.mas_equalTo(30);
        }];
        luckylabel = [[UILabel alloc]init];
        luckylabel.font = [UIFont systemFontOfSize:12];
        luckylabel.textColor = RGB_COLOR(@"#959595", 1);
        luckylabel.text = @"幸运礼物说明";
        [luckyBtn addSubview:luckylabel];
        [luckylabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(luckyBtn);
            make.centerY.equalTo(luckyBtn);
        }];
        UIImageView *imgV = [[UIImageView alloc]init];
        imgV.image = [UIImage imageNamed:@"profit_right"];
        [luckyBtn addSubview:imgV];
        [imgV mas_makeConstraints:^(MASConstraintMaker *make) {
            make.right.equalTo(luckyBtn);
            make.centerY.equalTo(luckyBtn);
            make.width.height.mas_equalTo(13);
            make.left.equalTo(luckylabel.mas_right).offset(3);
        }];
    //
}
- (void)luckyBtnClick{
    BOOL isLuckGift;
    if ([luckylabel.text isEqual:@"幸运礼物说明"]) {
        isLuckGift = YES;
    }else{
        isLuckGift = NO;
    }
    [self.giftDelegate luckyBtnClickdelegate:isLuckGift];
}
//-(void)sendGift:(NSMutableArray *)myDic andPlayDic:(NSDictionary *)playDic andData:(NSArray *)datas andLianFa:(NSString *)lianfa{
//    [self.giftDelegate sendGift:myDic andPlayDic:playDic andData:datas andLianFa:lianfa];
//}
-(void)sendGift:(NSMutableArray *)myDic andPlayDic:(NSDictionary *)playDic andData:(NSArray *)datas andLianFa:(NSString *)lianfa andName:(NSString *)name{
     [self.giftDelegate sendGift:myDic andPlayDic:playDic andData:datas andLianFa:lianfa andName:name];
}
-(void)pushCoinV{
    [self.giftDelegate pushCoinV];
}
-(void)zhezhaoBTNdelegate{
    [self.giftDelegate zhezhaoBTNdelegate];
}
-(void)setGuradType:(NSString *)guradType{
    _guradType = guradType;
    allGiftView.guradType = _guradType;
    bagGiftView.guradType = _guradType;
}
@end
