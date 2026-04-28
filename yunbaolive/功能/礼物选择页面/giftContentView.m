//
//  giftContentView.m
//  yunbaolive
//
//  Created by IOS1 on 2019/8/27.
//  Copyright © 2019 cat. All rights reserved.
//

#import "giftContentView.h"
#define celll @"cell"
#import "LWLCollectionViewHorizontalLayout.h"
#import "giftCell.h"
@interface CollectionCellWhite : UICollectionViewCell
@end

@implementation CollectionCellWhite

- (instancetype)initWithFrame:(CGRect)frame andPlayDic:(NSDictionary *)zhuboDic{
    self = [super initWithFrame:frame];
    if (self) {
        self.backgroundColor = [UIColor clearColor];
    }
    return self;
}

@end

@interface giftContentView ()<UICollectionViewDelegate,UICollectionViewDataSource,NSURLSessionDelegate>
{
    NSTimer *timer;
    int a;
    NSMutableArray *selectedArray;
    BOOL isRight;
    NSInteger _pageCount;
    UIImageView *btnBgImgView;
    UIButton *giftCountBtn;
    NSArray *countArray;
    UIButton *haohuaBtn;
    
    UIView *allGiftView;
    BOOL isBag;
    UIImageView *coinIconImg;
    
    NSString *classStr;
    
    NSString *is_sticker;
}
@property(nonatomic,strong)CABasicAnimation *animation;
@property (nonatomic , strong) UIPageControl *pageControl;

@property(nonatomic,strong)NSDictionary *pldic;
@property(nonatomic,strong)NSMutableArray *mydic;

@property(nonatomic,strong)UICollectionView *collectionView;


@property(nonatomic,strong)UIView *buttomView;
@property(nonatomic,strong)NSArray *allArray;
@property(nonatomic,strong)NSMutableArray *models;
@property(nonatomic,strong)UILabel *chongzhi;
@property(nonatomic,strong)liwuModel *selectModel;
@property(nonatomic,strong)UIButton *jumpRecharge;
@property(nonatomic,strong)UIButton *continuBTN;
@property(nonatomic,strong)UIButton *push;
@property (nonatomic,strong) UIView *giftCountView;
@property (nonatomic, strong) NSURLSession *session;
@property (nonatomic, strong) NSArray *stickerArr;
@end

@implementation giftContentView
//-(NSArray *)models{
//    NSMutableArray *muatb = [NSMutableArray array];
//    for (int i=0;i<self.allArray.count;i++) {
//        liwuModel *model = [liwuModel modelWithDic:self.allArray[i]];
//        [muatb addObject:model];
//    }
//    _models = muatb;
//    return _models;
//}
-(void)reloadColl{
    [YBToolClass postNetworkWithUrl:isBag ? @"Backpack.GetBackpack" : @"Live.getGiftList" andParameter:nil success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        if (code == 0) {
            if ([classStr isEqual:@"prop"]) {
                self.allArray = isBag ? info :[[info firstObject]valueForKey:@"proplist"];
                is_sticker = @"1";
            }else{
                self.allArray = isBag ? info :[[info firstObject]valueForKey:@"giftlist"];
                is_sticker = @"0";

            }
            NSMutableArray *muatb = [NSMutableArray array];
            for (int i=0;i<self.allArray.count;i++) {
                liwuModel *model = [liwuModel modelWithDic:self.allArray[i]];
                [muatb addObject:model];
            }
            _models = muatb;

            for (int i=0; i<self.allArray.count; i++) {
                [selectedArray addObject:@"0"];
            }
            _pageCount = self.allArray.count;
            while (_pageCount % 10 != 0) {
                ++_pageCount;
                DLog(@"%zd", _pageCount);
            }
            for (int i=0; i<self.allArray.count; i++) {
                [selectedArray addObject:@"0"];
            }
            [self.collectionView reloadData];
            LiveUser *user = [Config myProfile];
            NSString *coin = [[info firstObject] valueForKey:@"coin"];
            user.coin = coin;
            [Config updateProfile:user];
            [self chongzhiV:coin];
            if (self.allArray.count > 0) {
                if ((int)self.allArray.count % 10 == 0) {
                    _pageControl.numberOfPages = self.allArray.count/10;
                }
                else{
                    _pageControl.numberOfPages = self.allArray.count/10 + 1;
                }
            }
        }
    } fail:^{
        
    }];
}

#pragma mark - 获取金额
-(void)getCoin{
   
    [YBToolClass postNetworkWithUrl:@"Live.getCoin" andParameter:nil success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        if(code == 0 )
        {
            NSDictionary *infoDic = info ;
            LiveUser *user = [Config myProfile];
            NSString * coinstr = [NSString stringWithFormat:@"%@",[infoDic valueForKey:@"coin"]];
            user.coin = [NSString stringWithFormat:@"%@",[infoDic valueForKey:@"coin"]];
            [Config updateProfile:user];
             [self chongzhiV:coinstr];
        }

    } fail:^{
        
    }];
}
#pragma mark - 跳转到小窗口充值
-(void)jumpRechargess{
    [self.delegate pushCoinV];
}
- (void)closeBtnClick{
    [self.delegate zhezhaoBTNdelegate];
}
- (void)giftCountBtnClick:(UIButton *)sender{
    if (!_giftCountView) {
        _giftCountView = [[UIView alloc]initWithFrame:CGRectMake(0, 0, self.width, self.height)];
        _giftCountView.backgroundColor = [UIColor clearColor];
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc]initWithTarget:self action:@selector(hideGiftCountView)];
        [_giftCountView addGestureRecognizer:tap];
        [self addSubview:_giftCountView];
        UIImageView *imgView = [[UIImageView alloc]initWithFrame:CGRectMake(_window_width-140, _giftCountView.height-25*countArray.count-10-40-ShowDiff, 65, 25*countArray.count+10)];
        imgView.image = [UIImage imageNamed:@"gift_nums"];
        imgView.userInteractionEnabled = YES;
        [_giftCountView addSubview:imgView];
        for (int i = 0; i < countArray.count; i ++) {
            UIButton *btn = [UIButton buttonWithType:0];
            btn.frame = CGRectMake(0, i*25, 65, 25);
            [btn setTitle:countArray[i] forState:0];
            [btn setTitleColor:normalColors forState:0];
            btn.titleLabel.font = [UIFont systemFontOfSize:14];
            [btn addTarget:self action:@selector(selectGiftNum:) forControlEvents:UIControlEventTouchUpInside];
            [imgView addSubview:btn];
        }
    }else{
        _giftCountView.hidden = NO;
    }
    [giftCountBtn setImage:[UIImage imageNamed:@"gift_top"] forState:0];
    
}
- (void)selectGiftNum:(UIButton *)sender{
    _giftCountView.hidden = YES;
    [giftCountBtn setTitle:sender.titleLabel.text forState:0];
    [giftCountBtn setImage:[UIImage imageNamed:@"gift_down"] forState:0];
}
- (void)hideGiftCountView{
    _giftCountView.hidden = YES;
    [giftCountBtn setImage:[UIImage imageNamed:@"gift_down"] forState:0];
    
}

- (instancetype)initWithFrame:(CGRect)frame andZhuboMsg:(NSDictionary *)dic andIsbag:(BOOL)bag andTag:(NSString *)classtr{
    self = [super initWithFrame:frame];
    if (self) {
        classStr = classtr;
        selectedArray = [NSMutableArray array];
        self.models = [NSMutableArray array];
        self.allArray = [NSArray array];
        self.stickerArr = [NSArray array];
        self.pldic = dic;
        isBag = bag;
        countArray = @[@"1314",@"520",@"100",@"88",@"66",@"10",@"1"];
        self.backgroundColor = RGB_COLOR(@"#000000", 0.96);
        [self creatAllGiftView];

        _buttomView = [[UIView alloc]initWithFrame:CGRectMake(0,_window_width/2+20, _window_width,40+ShowDiff)];
        //        _buttomView.backgroundColor = RGB_COLOR(@"#323232", 0.9);
        [self addSubview:_buttomView];
        
        btnBgImgView = [[UIImageView alloc]init];
        btnBgImgView.frame = CGRectMake(_window_width-140, 2, 130, 36);
        btnBgImgView.userInteractionEnabled = YES;
        btnBgImgView.image = [UIImage imageNamed:@"gift_send"];
        [_buttomView addSubview:btnBgImgView];
        
        haohuaBtn = [UIButton buttonWithType:0];
        [haohuaBtn setTitle:@"赠送" forState:UIControlStateNormal];
        [haohuaBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateSelected];
        [haohuaBtn setTitleColor:RGB_COLOR(@"#949596", 1) forState:UIControlStateNormal];
        [haohuaBtn setBackgroundImage:[PublicObj getImgWithColor:normalColors] forState:UIControlStateSelected];
        [haohuaBtn setBackgroundImage:[PublicObj getImgWithColor:RGB_COLOR(@"#282518", 1)] forState:UIControlStateNormal];
        haohuaBtn.selected = NO;
        [haohuaBtn addTarget:self action:@selector(doLiWu:) forControlEvents:UIControlEventTouchUpInside];
        haohuaBtn.frame = CGRectMake(btnBgImgView.left+47,2,65+18,36);
        haohuaBtn.layer.cornerRadius = 18.0;
        haohuaBtn.layer.masksToBounds = YES;
        haohuaBtn.hidden = NO;
        [_buttomView addSubview:haohuaBtn];
        
        //选择数量按钮
        giftCountBtn = [UIButton buttonWithType:0];
        giftCountBtn.frame = CGRectMake(0, 0, 65, 36);
        [giftCountBtn setTitle:@"1" forState:0];
        [giftCountBtn setImage:[UIImage imageNamed:@"gift_down"] forState:0];
        [giftCountBtn addTarget:self action:@selector(giftCountBtnClick:) forControlEvents:UIControlEventTouchUpInside];
        giftCountBtn.titleLabel.font = [UIFont systemFontOfSize:13];
        [giftCountBtn setTitleColor:normalColors forState:0];
        giftCountBtn.titleEdgeInsets = UIEdgeInsetsMake(0, -17, 0, 17);
        giftCountBtn.imageEdgeInsets = UIEdgeInsetsMake(13, 48, 13, 5);
        [btnBgImgView addSubview:giftCountBtn];
        btnBgImgView.hidden = YES;
        //发送按钮
        _push = [UIButton buttonWithType:UIButtonTypeSystem];
        [_push setTitle:@"赠送" forState:UIControlStateNormal];
        [_push setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        [_push addTarget:self action:@selector(doLiWu:) forControlEvents:UIControlEventTouchUpInside];
        _push.enabled = NO;
        _push.tag = 6789;
        _push.frame = CGRectMake(65,0,65,36);
        [btnBgImgView addSubview:_push];
        
        CGFloat w = 80;
        _continuBTN = [UIButton buttonWithType:UIButtonTypeCustom];
        _continuBTN.frame = CGRectMake(_window_width - 85,_buttomView.top-40,w,w);
        [_continuBTN setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        [_continuBTN addTarget:self action:@selector(doLiWu:) forControlEvents:UIControlEventTouchDown];
        _continuBTN.tag = 5678;
        _continuBTN.titleLabel.numberOfLines = 2;
        [_continuBTN setBackgroundImage:[UIImage imageNamed:@"gift_continus"] forState:UIControlStateNormal];
        _continuBTN.hidden = YES;
        [self addSubview:_continuBTN];

        if (!isBag) {
            coinIconImg = [[UIImageView alloc]initWithFrame:CGRectMake(10, 10, 20, 20)];
            coinIconImg.image = [UIImage imageNamed:@"icon_live_gift_zsSm"];
            [_buttomView addSubview:coinIconImg];
            
            //充值lable
            _chongzhi = [[UILabel alloc] init];
            LiveUser *user = [Config myProfile];
            _chongzhi.textColor = normalColors;
            _chongzhi.font = [UIFont boldSystemFontOfSize:14];
            _chongzhi.frame = CGRectMake(coinIconImg.right+10,10,_window_width-150-40,20);
            [_buttomView addSubview:_chongzhi];
            //充值上透明按钮
            _jumpRecharge = [[UIButton alloc] initWithFrame:CGRectMake(0,0,_window_width-150,40)];
            _jumpRecharge.titleLabel.text = @"";
            [_jumpRecharge setBackgroundColor:[UIColor clearColor]];
            [_jumpRecharge addTarget:self action:@selector(jumpRechargess) forControlEvents:UIControlEventTouchUpInside];
            [_buttomView addSubview:_jumpRecharge];
            
            
            

        }
        [self reloadColl];
        [self getCoin];
    }
    return self;
}
- (void)creatAllGiftView{
    allGiftView = [[UIView alloc]initWithFrame:CGRectMake(0, 0, _window_width, _window_width/2+20)];
    [self addSubview:allGiftView];
    UIImageView *colBgImgView = [[UIImageView alloc]initWithFrame:CGRectMake(0, 0, _window_width, _window_width/2)];
    colBgImgView.image = [UIImage imageNamed:@"gift_col_back"];
    [allGiftView addSubview:colBgImgView];
    LWLCollectionViewHorizontalLayout *Flowlayout =[[LWLCollectionViewHorizontalLayout alloc]init];
    Flowlayout.itemCountPerRow = 5;
    Flowlayout.rowCount = 2;
    Flowlayout.minimumLineSpacing = 0;
    Flowlayout.minimumInteritemSpacing = 0;
    Flowlayout.scrollDirection = UICollectionViewScrollDirectionHorizontal;
    
    self.collectionView = [[UICollectionView alloc]initWithFrame:CGRectMake(0,0,_window_width, _window_width/2) collectionViewLayout:Flowlayout];
    self.collectionView.showsHorizontalScrollIndicator = NO;
    self.collectionView.pagingEnabled = YES;
    //注册cell
    self.collectionView.backgroundColor = [UIColor clearColor];
    [self.collectionView registerNib:[UINib nibWithNibName:@"giftCell" bundle:nil] forCellWithReuseIdentifier:celll];
    self.collectionView.dataSource = self;
    self.collectionView.delegate = self;
    self.collectionView.multipleTouchEnabled = NO;
    [self.collectionView registerClass:[CollectionCellWhite class]
            forCellWithReuseIdentifier:@"CellWhite"];
    [allGiftView addSubview:self.collectionView];
    
    //page
    UIPageControl *pageControl = [[UIPageControl alloc] init];
    pageControl.frame = CGRectMake(0,_collectionView.bottom,_window_width,20);
    //    pageControl.center = CGPointMake(0,_collectionView.bottom+10);
    pageControl.pageIndicatorTintColor = [UIColor grayColor];
    pageControl.currentPageIndicatorTintColor = [UIColor whiteColor];
    //        pageControl.backgroundColor = RGB_COLOR(@"#323232", 0.9);
    pageControl.enabled = NO;
    _pageControl = pageControl;
    [allGiftView addSubview:pageControl];
    
}
-(void)setBottomAdd{
    
    
}
- (void)scrollViewWillEndDragging:(UIScrollView *)scrollView withVelocity:(CGPoint)velocity targetContentOffset:(inout CGPoint *)targetContentOffset{
    //水平滑动时 判断是右滑还是左滑
    if(velocity.x>0){
        //右滑
        DLog(@"右滑");
        isRight = YES;
    }else{
        //左滑
        DLog(@"左滑");
        isRight = NO;
    }
    DLog(@"scrollViewWillEndDragging");
    if (isRight) {
        self.pageControl.currentPage+=1;
    }
    else{
        self.pageControl.currentPage-=1;
    }
}



//发送礼物
-(void)doLiWu:(UIButton *)sender
{
    

    if(!_selectModel){
        return;
    }
    
    
    NSString *lianfa = @"y";
    _push.enabled = NO;
    //    _push.backgroundColor = [UIColor lightGrayColor];
    DLog(@"发送了%@",_selectModel.giftname);
    //判断连发
    NSString *giftCount;
    if(![classStr isEqual:@"prop"]){
            if (![_guradType isEqual:@"2"] && [_selectModel.mark isEqual:@"2"]) {
                [MBProgressHUD showError:YZMsg(@"年守护专属礼物")];
                return;
            }

            if ([_selectModel.type isEqual:@"1"]) {
                giftCount = @"1";
                lianfa = @"n";
                _continuBTN.hidden = YES;
                _push.enabled = YES;
                //        _push.backgroundColor = normalColors;
            }
            else{
                giftCount = minstr(giftCountBtn.titleLabel.text);
                btnBgImgView.hidden = YES;
                _continuBTN.hidden = NO;
                a = 5;
                if(timer == nil)
                {
                    timer = [NSTimer scheduledTimerWithTimeInterval:1 target:self selector:@selector(jishiqi) userInfo:nil repeats:YES];
                }
                if(sender == _push)
                {
                    [timer setFireDate:[NSDate date]];
                }
            }
    }else{
        giftCount = @"1";

    }

    /*******发送礼物开始 **********/
    NSDictionary *giftDic = @{
                              @"liveuid":[self.pldic valueForKey:@"uid"],
                              @"stream":[self.pldic valueForKey:@"stream"],
                              @"giftid":_selectModel.ID,
                              @"giftcount":giftCount,
                              @"ispack":@(isBag),
                              @"is_sticker":is_sticker
                              };
    [YBToolClass postNetworkWithUrl:@"Live.sendGift" andParameter:giftDic success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        if (code == 0) {
            NSArray *info2 = [info firstObject];
            NSString *coin = minstr([info2 valueForKey:@"coin"]);
            LiveUser *liveUser = [Config myProfile];
            liveUser.coin  =  [NSString stringWithFormat:@"%@",coin];
            [Config updateProfile:liveUser];
            [self chongzhiV:coin];
            [self.delegate sendGift:self.mydic andPlayDic:self.pldic andData:info andLianFa:lianfa andName:_selectModel.giftname];
            if (isBag) {
                _selectModel.num = [NSString stringWithFormat:@"%d",[_selectModel.num intValue] - [giftCount intValue]];
                if ([_selectModel.num isEqual:@"0"]) {
                    [_models removeObject:_selectModel];
                    [selectedArray removeAllObjects];
                    for (int i=0; i<_models.count; i++) {
                        [selectedArray addObject:@"0"];
                    }
                    _pageCount = _models.count;
                    while (_pageCount % 10 != 0) {
                        ++_pageCount;
                        DLog(@"%zd", _pageCount);
                    }
                    if (![classStr isEqual:@"prop"]) {
                        _continuBTN.hidden = YES;
                        btnBgImgView.hidden = NO;
                    }
                }
                [_collectionView reloadData];
            }
        }else{
            if (![classStr isEqual:@"prop"]) {
                _continuBTN.hidden = YES;
                btnBgImgView.hidden = NO;
            }
            [MBProgressHUD showError:msg];
        }
    } fail:^{
        btnBgImgView.hidden = NO;
        _continuBTN.hidden = YES;
    }];
}
/*********************发送礼物结束 ************************/

//连发倒计时
-(void)jishiqi{
    a-=1;
    [_continuBTN setTitle:[NSString stringWithFormat:@"%@\n  %ds",YZMsg(@"连发"),a] forState:UIControlStateNormal];
    if (a == 0) {
        [timer setFireDate:[NSDate distantFuture]];
        //        _push.backgroundColor = normalColors;
        _push.enabled = YES;
        _continuBTN.hidden = YES;
        btnBgImgView.hidden = NO;
        
    }
}
-(void)chongzhiV:(NSString *)coins{
    if (_chongzhi) {
//        NSMutableAttributedString *noteStr = [[NSMutableAttributedString alloc] initWithString:[NSString stringWithFormat:@" %@",coins]];
//        NSTextAttachment *attch = [[NSTextAttachment alloc] init];
//        attch.image = [UIImage imageNamed:@"icon_live_gift_zsSm"];
//        attch.bounds = CGRectMake(0,5,20,20);
//        NSAttributedString *string = [NSAttributedString attributedStringWithAttachment:attch];
//        [noteStr appendAttributedString:string];
//        [noteStr insertAttributedString:string atIndex:0];
//        [_chongzhi setAttributedText:noteStr];
        _chongzhi.text = coins;
    }
}
//展示cell的个数
-(NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section{
    return _pageCount;
}
//定义section的个数
-(NSInteger)numberOfSectionsInCollectionView:(UICollectionView *)collectionView{
    return 1;
}
-(UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath{
    
    if (indexPath.item >= self.models.count) {
        UICollectionViewCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"CellWhite"
                                                                               forIndexPath:indexPath];
        return cell;
    } else {
        giftCell *cell = (giftCell *)[collectionView dequeueReusableCellWithReuseIdentifier:celll forIndexPath:indexPath];
        
        liwuModel *model = self.models[indexPath.item];
        [collectionView selectItemAtIndexPath:indexPath animated:NO scrollPosition:UICollectionViewScrollPositionNone];
        cell.model = model;
        NSString *duihao = [NSString stringWithFormat:@"%@",selectedArray[indexPath.item]];
        if (isBag) {
            cell.giftCoinL.text = [NSString stringWithFormat:@"%@个",model.num];
        }
        if ([duihao isEqual:@"1"]) {
            cell.selectImgView.hidden = NO;
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                [cell.giftIcon.layer addAnimation:self.animation forKey:nil];
            });
        }
        else{
            cell.selectImgView.hidden = YES;
            [cell.giftIcon.layer removeAllAnimations];
        }
        return cell;
    }
    
}
- (void)addAnimation:(NSIndexPath *)indexpath{
    for (giftCell *cell in _collectionView.visibleCells) {
        if ([[_collectionView indexPathForCell:cell] isEqual:indexpath]) {
            [cell.giftIcon.layer addAnimation:self.animation forKey:nil];
        }else{
            [cell.giftIcon.layer removeAllAnimations];
        }
    }
    
}
- (void)scrollViewDidEndDecelerating:(UIScrollView *)scrollView;{
    [_collectionView reloadData];
    //    [self addAnimation];
}
-(CABasicAnimation *)animation{
    if (!_animation) {
        _animation = [CABasicAnimation animationWithKeyPath:@"transform.scale"];
        //速度控制函数，控制动画运行的节奏
        _animation.timingFunction = [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionEaseInEaseOut];
        _animation.duration = 0.88;       //执行时间
        _animation.repeatCount = 9999999;      //执行次数
        _animation.autoreverses = YES;    //完成动画后会回到执行动画之前的状态
        _animation.fromValue = [NSNumber numberWithFloat:1];   //初始伸缩倍数
        _animation.toValue = [NSNumber numberWithFloat:0.8];     //结束伸缩倍数
    }
    return _animation;
}
-(void)reloadPushState{
    for (NSString *type in selectedArray) {
        if ([type isEqual:@"1"]) {
            //            _push.backgroundColor = normalColors;
            _push.enabled = YES;
            break;
        }
    }
}
//UICollectionView被选中时调用的方法
-(void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath
{
    if (indexPath.item>=self.models.count) {
        return;
    }
    haohuaBtn.selected = YES;
    selectedArray = nil;
    selectedArray = [NSMutableArray array];
    for (int i=0; i<self.allArray.count; i++) {
        [selectedArray addObject:@"0"];
    }
    [selectedArray replaceObjectAtIndex:indexPath.item withObject:@"1"];
    _selectModel = self.models[indexPath.item];
    _push.enabled = YES;
    if (timer) {
        //        [timer setFireDate:[NSDate distantFuture]];
        [timer invalidate];
        timer = nil;
    }
    _continuBTN.hidden = YES;
    if ([classStr isEqual:@"prop"]) {
        haohuaBtn.hidden = NO;
        btnBgImgView.hidden = YES;
    }else
        if ([_selectModel.type isEqual:@"1"]) {
        haohuaBtn.hidden = NO;
        btnBgImgView.hidden = YES;
    }else{
        haohuaBtn.hidden = YES;
        btnBgImgView.hidden = NO;
    }
    //    [self.collectionView reloadData];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.01 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [self.collectionView reloadData];
    });
    //    [self addAnimation:indexPath];
    
}
//每个cell的大小
-(CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath{
    return CGSizeMake(_window_width/5-0.01, _window_width/4-0.01);
}
//定义每个UICollectionView 的 margin
-(UIEdgeInsets)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout insetForSectionAtIndex:(NSInteger)section
{
    return UIEdgeInsetsMake(0,0,0,0);
}
//cell的最小行间距
- (CGFloat)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout*)collectionViewLayout minimumLineSpacingForSectionAtIndex:(NSInteger)section{
    return 0;
}
//cell的最小列间距
- (CGFloat)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout*)collectionViewLayout minimumInteritemSpacingForSectionAtIndex:(NSInteger)section{
    return 0;
}


/*
// Only override drawRect: if you perform custom drawing.
// An empty implementation adversely affects performance during animation.
- (void)drawRect:(CGRect)rect {
    // Drawing code
}
*/
#pragma mark -----获取道具礼物------------------
-(void)getStickerList:(void(^)(NSArray * stickerlist))success{
    NSDictionary *dic = @{@"package_name":[self bundleName],
                          @"source":@"ios",
    };
    
    NSString *sign = [YBToolClass stickerSortString:dic];

    NSString *urlssss =[NSString stringWithFormat:@"https://data.facegl.com/appapi/gift/index?package_name=%@&source=%@&sign=%@",[self bundleName],@"ios",sign] ;
    
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:[NSURL URLWithString:urlssss] cachePolicy:NSURLRequestReloadIgnoringLocalCacheData timeoutInterval:10];
    request.HTTPMethod = @"POST";
    [request setValue:@"application/json" forHTTPHeaderField:@"content-Type"];
    [request setValue:@"application/json;charset=utf-8" forHTTPHeaderField:@"Accept"];

    [[self.session dataTaskWithRequest:request completionHandler:^(NSData * _Nullable data, NSURLResponse * _Nullable response, NSError * _Nullable error) {
        if (error) {
            //failed(self.sticker, self.index, self);
            [MBProgressHUD showError:YZMsg(@"网络错误")];
        } else {
            NSDictionary *dic = [NSJSONSerialization JSONObjectWithData:data options:kNilOptions error:nil];
            self.stickerArr = [dic valueForKey:@"info"];
            success(self.stickerArr);
        }

    }] resume];

}
#pragma mark - NSURLSession delegate
-(void)URLSession:(NSURLSession *)session didReceiveChallenge:(NSURLAuthenticationChallenge *)challenge completionHandler:(void (^)(NSURLSessionAuthChallengeDisposition, NSURLCredential * _Nullable))completionHandler {
    SecTrustRef serverTrust = challenge.protectionSpace.serverTrust;
    SecCertificateRef certificate = SecTrustGetCertificateAtIndex(serverTrust, 0);
    
    // Set SSL policies for domain name check
    NSMutableArray *policies = [NSMutableArray array];
    [policies addObject:(__bridge_transfer id)SecPolicyCreateSSL(true, (__bridge CFStringRef)challenge.protectionSpace.host)];
    SecTrustSetPolicies(serverTrust, (__bridge CFArrayRef)policies);
    
    // Evaluate server certificate
    SecTrustResultType result;
    SecTrustEvaluate(serverTrust, &result);
    // BOOL certificateIsValid = (result == kSecTrustResultUnspecified || result == kSecTrustResultProceed);
    
    // Get local and remote cert data
    NSData *remoteCertificateData = CFBridgingRelease(SecCertificateCopyData(certificate));
    NSString *pathToCert = [[NSBundle mainBundle] pathForResource:@"server" ofType:@"cer"];
    NSData *localCertificate = [NSData dataWithContentsOfFile:pathToCert];
    
    // The pinnning check
    if ([remoteCertificateData isEqualToData:localCertificate]) {
        NSURLCredential *credential = [NSURLCredential credentialForTrust:serverTrust];
        completionHandler(NSURLSessionAuthChallengeUseCredential, credential);
    } else {
        completionHandler(NSURLSessionAuthChallengeCancelAuthenticationChallenge, NULL);
    }

}
- (NSURLSession *)session {
    if (!_session) {
        NSURLSessionConfiguration *config = [NSURLSessionConfiguration defaultSessionConfiguration];
        // config.requestCachePolicy = NSURLRequestReloadIgnoringLocalCacheData;
        _session =
        [NSURLSession sessionWithConfiguration:config delegate:self delegateQueue:[[NSOperationQueue alloc] init]];
    }
    return _session;
}

- (NSString *)bundleName {
    NSString *bundleName = [[NSBundle mainBundle] bundleIdentifier];
    
    return bundleName;
}

@end
