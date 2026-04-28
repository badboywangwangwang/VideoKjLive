//
//  PicDynamicDeatileViewController.m
//  YBPlaying
//
//  Created by IOS1 on 2019/11/1.
//  Copyright © 2019 IOS1. All rights reserved.
//

#import "PicDynamicDeatileViewController.h"
#import "commCell.h"
#import "YBImageView.h"
#import "twEmojiView.h"
#import "HPGrowingTextView.h"
//#import "PersonMsgViewController.h"
#import "audioShowView.h"

@interface PicDynamicDeatileViewController ()<UITableViewDelegate,UITableViewDataSource,UIScrollViewDelegate,commCellDelegate,twEmojiViewDelegate,HPGrowingTextViewDelegate>{
    UIView *naviView;
    UIButton *backBtn;
    UIButton *moreBtn;
    
    UIButton *attionSmallBtn;
    int page;
    UILabel *pageLabel;
    UIScrollView *imgScroll;
    UIButton *attionBtn;
    CGFloat headerHeight;
    twEmojiView *_emojiV;
    NSString *lastCommentID;
    UIButton *zanBtn;
    
    UIView *tableheader;
    UILabel *_allCommentLabels;
    UIButton *skillView;
    audioShowView *audioPlayView;

}
@property (nonatomic,strong) UITableView *deatileTableView;
@property (nonatomic,strong) UIScrollView *backScrollView;
@property(nonatomic,copy)NSString *videoid;//视频id
@property(nonatomic,strong)HPGrowingTextView *textField;//评论框
@property(nonatomic,strong)UIView *toolBar;//评论困底部view
@property(nonatomic,strong)NSMutableArray *itemsarray;//评论列表
//@property(nonatomic,strong)NSMutableArray *modelarray;//评论模型
@property(nonatomic,copy)NSString *parentid;//回复的评论ID
@property(nonatomic,copy)NSString *commentid;//回复的评论commentid
@property(nonatomic,copy)NSString *touid;//回复的评论UID
@property(nonatomic,copy)NSString *hostid;//发布视频的人的id

@end

@implementation PicDynamicDeatileViewController
- (void)doReturn{
    if (self.block) {
        self.block(NO);
    }
    [self.navigationController popViewControllerAnimated:YES];
}
- (void)creatNavi{
    backBtn = [UIButton buttonWithType:0];
    backBtn.frame = CGRectMake(0, 24+statusbarHeight, 40, 40);
    [backBtn setImage:[UIImage imageNamed:@"personBack"] forState:0];
    [backBtn addTarget:self action:@selector(doReturn) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:backBtn];
    moreBtn = [UIButton buttonWithType:0];
    [moreBtn addTarget:self action:@selector(moreBtnClick) forControlEvents:UIControlEventTouchUpInside];
    [moreBtn setBackgroundImage:[UIImage imageNamed:@"三点白"] forState:0];

    [self.view addSubview:moreBtn];
    [moreBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(self.view).offset(-10);
        make.centerY.equalTo(backBtn);
        make.width.mas_equalTo(20);
        make.height.mas_equalTo(20);
    }];
    if (![_model.type isEqual:@"1"]) {
        [backBtn setImage:[UIImage imageNamed:@"navi_backImg"] forState:0];
        [moreBtn setBackgroundImage:[UIImage imageNamed:@"三点"] forState:0];
    }
    naviView = [[UIView alloc]initWithFrame:CGRectMake(0, 0, _window_width, statusbarHeight+64)];
    naviView.hidden = YES;
    naviView.backgroundColor = [UIColor whiteColor];
    [self.view addSubview:naviView];
    
    UIButton *naviBackBtn = [UIButton buttonWithType:0];
    naviBackBtn.frame = CGRectMake(0, 24+statusbarHeight, 40, 40);
    [naviBackBtn setImage:[UIImage imageNamed:@"navi_backImg"] forState:0];
    [naviBackBtn addTarget:self action:@selector(doReturn) forControlEvents:UIControlEventTouchUpInside];
    [naviView addSubview:naviBackBtn];

    UIButton *smallIcon = [UIButton buttonWithType:0];
    smallIcon.frame = CGRectMake(50, 29+statusbarHeight, 30, 30);
    smallIcon.layer.cornerRadius = 5;
    smallIcon.layer.masksToBounds = YES;
    smallIcon.imageView.contentMode = UIViewContentModeScaleAspectFill;
    smallIcon.imageView.clipsToBounds = YES;
    [smallIcon sd_setImageWithURL:[NSURL URLWithString:_model.avatar] forState:0];
    [smallIcon addTarget:self action:@selector(goUserCenter) forControlEvents:UIControlEventTouchUpInside];
    [naviView addSubview:smallIcon];
    
    UILabel *nameL = [[UILabel alloc]initWithFrame:CGRectMake(smallIcon.right+8, smallIcon.top, _window_width/2-55, 15)];
    nameL.font = SYS_Font(12);
    nameL.text = _model.user_nickname;
    [naviView addSubview:nameL];
    
    
    if (![[Config getOwnID] isEqual:_model.userID]) {

        attionSmallBtn = [UIButton buttonWithType:0];
        [attionSmallBtn addTarget:self action:@selector(attionBtnClick) forControlEvents:UIControlEventTouchUpInside];
        [attionSmallBtn setBackgroundImage:[UIImage imageNamed:@"button_back"] forState:UIControlStateSelected];
        [attionSmallBtn setBackgroundImage:[PublicObj getImgWithColor:RGB_COLOR(@"#eeeeee", 1)] forState:0];
        [attionSmallBtn setTitle:[NSString stringWithFormat:@"+%@",YZMsg(@"关注")] forState:UIControlStateSelected];
        [attionSmallBtn setTitle:YZMsg(@"已关注") forState:0];
        [attionSmallBtn setTitleColor:RGB_COLOR(@"#c8c8c8", 1) forState:0];
        [attionSmallBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateSelected];
        attionSmallBtn.layer.cornerRadius = 13.0;
        attionSmallBtn.layer.masksToBounds = YES;
        attionSmallBtn.titleLabel.font = SYS_Font(11);
        attionSmallBtn.imageView.contentMode = UIViewContentModeScaleAspectFill;
        [naviView addSubview:attionSmallBtn];
        [attionSmallBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.right.equalTo(naviView).offset(-50);
            make.centerY.equalTo(smallIcon);
            make.width.mas_equalTo(50);
            make.height.mas_equalTo(26);
        }];
        if ([_model.isattent isEqual:@"1"]) {
            attionSmallBtn.selected  = NO;
        }else{
            attionSmallBtn.selected  = YES;
        }

    }
    UIButton *naviMoreBtn = [UIButton buttonWithType:0];
    [naviMoreBtn addTarget:self action:@selector(moreBtnClick) forControlEvents:UIControlEventTouchUpInside];
    [naviMoreBtn setBackgroundImage:[UIImage imageNamed:@"三点"] forState:0];
    
    [naviView addSubview:naviMoreBtn];
    [naviMoreBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(naviView).offset(-10);
        make.centerY.equalTo(moreBtn);
        make.width.mas_equalTo(20);
        make.height.mas_equalTo(20);
    }];

}
- (void)moreBtnClick{
    UIAlertController *alertContro = [UIAlertController alertControllerWithTitle:nil message:nil preferredStyle:UIAlertControllerStyleActionSheet];
    if ([[Config getOwnID] isEqual:_model.userID]) {
        UIAlertAction *sureAction = [UIAlertAction actionWithTitle:@"删除" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
            [self dodeleDynamic];
        }];
        
        [alertContro addAction:sureAction];
        
    }else{
        UIAlertAction *sureAction = [UIAlertAction actionWithTitle:@"举报" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        }];
        [alertContro addAction:sureAction];
    }
    UIAlertAction *cancleAction = [UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:^(UIAlertAction * _Nonnull action) {
        
    }];
    [alertContro addAction:cancleAction];

    [self presentViewController:alertContro animated:YES completion:nil];

}
- (void)attionBtnClick{
    [MBProgressHUD showMessage:@""];
    [YBToolClass postNetworkWithUrl:@"User.SetAttent" andParameter:@{@"touid":_model.userID} success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        [MBProgressHUD hideHUD];
        if (code == 0) {
            attionBtn.selected = !attionBtn.selected;
            attionSmallBtn.selected = attionBtn.selected;
            _model.isattent = minstr([[info firstObject] valueForKey:@"isattent"]);
        }
        [MBProgressHUD showError:msg];
    } fail:^{
        [MBProgressHUD hideHUD];
    }];

}
- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.navigationController.navigationBar.hidden = YES;
    self.view.backgroundColor = [UIColor whiteColor];
    
    _parentid = @"0";
    _commentid = @"0";
    _videoid = _model.dyID;//获取视频id
    _hostid = _model.userID;
    _touid = _hostid;

    
    [self.view addSubview:self.backScrollView];
//    [self.view addSubview:self.deatileTableView];
    [self creatNavi];
    [self creatBottomView];
    [self requestData];
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(keyboardWillShow:)
                                                 name:UIKeyboardWillShowNotification
                                               object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(keyboardWillHide:)
                                                 name:UIKeyboardWillHideNotification
                                               object:nil];

}
- (void)creatUIView{
    UIView *headerView = [[UIView alloc]init];
    headerView.backgroundColor = [UIColor whiteColor];
    [_backScrollView addSubview:headerView];

    headerHeight = 64.0 + statusbarHeight;
    if ([_model.type isEqual:@"1"]) {
        imgScroll = [[UIScrollView alloc]initWithFrame:CGRectMake(0, 0, _window_width, _window_width/3*4)];
        imgScroll.delegate = self;
        imgScroll.pagingEnabled = YES;
        [headerView addSubview:imgScroll];
        imgScroll.contentSize = CGSizeMake(_window_width*_model.thumbs.count, 0);
        headerHeight = imgScroll.height;
        for (int i = 0; i < _model.thumbs.count; i++) {
            UIImageView *imgV = [[UIImageView alloc]initWithFrame:CGRectMake(_window_width*i, 0, _window_width, _window_width/3*4)];
            imgV.contentMode = UIViewContentModeScaleAspectFill;
            imgV.tag = 1000 + i;
            imgV.clipsToBounds = YES;
            imgV.userInteractionEnabled = YES;
            [imgV sd_setImageWithURL:[NSURL URLWithString:_model.thumbs[i]]];
            [imgScroll addSubview:imgV];
            UITapGestureRecognizer*tapGesture = [[UITapGestureRecognizer alloc]initWithTarget:self action:@selector(onPressImage:)];
            [imgV addGestureRecognizer:tapGesture];

        }
        pageLabel = [[UILabel alloc]initWithFrame:CGRectMake(_window_width-50, imgScroll.height-34 - 10, 40, 24)];
        pageLabel.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:0.5];
        pageLabel.textColor = [UIColor whiteColor];
        pageLabel.font = SYS_Font(12);
        pageLabel.layer.cornerRadius = 12;
        pageLabel.layer.masksToBounds = YES;
        pageLabel.textAlignment = NSTextAlignmentCenter;
        pageLabel.text = [NSString stringWithFormat:@"1/%ld",_model.thumbs.count];
        [headerView addSubview:pageLabel];

    }
    UIView *bottomView = [[UIView alloc]initWithFrame:CGRectMake(0, headerHeight == 0 ? 0 : headerHeight-10, _window_width, 100)];
    bottomView.backgroundColor = [UIColor whiteColor];
    [headerView addSubview:bottomView];
    
    UIButton *smallIcon = [UIButton buttonWithType:0];
    smallIcon.frame = CGRectMake(15, 15, 40, 40);
    smallIcon.layer.cornerRadius = 5;
    smallIcon.layer.masksToBounds = YES;
    smallIcon.imageView.contentMode = UIViewContentModeScaleAspectFill;
    smallIcon.imageView.clipsToBounds = YES;
    [smallIcon sd_setImageWithURL:[NSURL URLWithString:_model.avatar] forState:0];
    [smallIcon addTarget:self action:@selector(goUserCenter) forControlEvents:UIControlEventTouchUpInside];
    [bottomView addSubview:smallIcon];
    
    UILabel *nameL = [[UILabel alloc]initWithFrame:CGRectMake(smallIcon.right+8, smallIcon.top+2, _window_width/2-55, 15)];
    nameL.font = [UIFont boldSystemFontOfSize:15];
    nameL.text = _model.user_nickname;
    [bottomView addSubview:nameL];

    UIView *sexView = [[UIView alloc]init];
    sexView.layer.cornerRadius = 6.5;
    [bottomView addSubview:sexView];
    [sexView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(nameL);
        make.bottom.equalTo(smallIcon).offset(-2.5);
        make.height.mas_equalTo(13);
    }];
    UIImageView *sexImgV = [[UIImageView alloc]init];
    [sexView addSubview:sexImgV];
    [sexImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(sexView);
        make.left.equalTo(sexView).offset(5);
        make.width.height.mas_equalTo(10);
    }];
    UILabel *ageLabel = [[UILabel alloc]init];
    ageLabel.font = [UIFont boldSystemFontOfSize:9];
    ageLabel.text = _model.age;
    ageLabel.textColor = [UIColor whiteColor];
    [sexView addSubview:ageLabel];
    [ageLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(sexView);
        make.right.equalTo(sexView).offset(-7);
        make.left.equalTo(sexImgV.mas_right).offset(5);
    }];
    if ([_model.sex isEqual:@"1"]) {
        sexView.backgroundColor = RGB_COLOR(@"#54B3FC", 1);
        sexImgV.image = [UIImage imageNamed:@"sex_nan"];
    }else{
        sexView.backgroundColor = RGB_COLOR(@"#FC5480", 1);
        sexImgV.image = [UIImage imageNamed:@"sex_nv"];
    }
    
    if (![[Config getOwnID] isEqual:_model.userID]) {
        attionBtn = [UIButton buttonWithType:0];
        [attionBtn addTarget:self action:@selector(attionBtnClick) forControlEvents:UIControlEventTouchUpInside];
        [attionBtn setBackgroundImage:[UIImage imageNamed:@"button_back"] forState:UIControlStateSelected];
        [attionBtn setBackgroundImage:[PublicObj getImgWithColor:RGB_COLOR(@"#eeeeee", 1)] forState:0];
        [attionBtn setTitle:[NSString stringWithFormat:@"+%@",YZMsg(@"关注")] forState:UIControlStateSelected];
        [attionBtn setTitle:YZMsg(@"已关注") forState:0];
        [attionBtn setTitleColor:RGB_COLOR(@"#c8c8c8", 1) forState:0];
        [attionBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateSelected];
        attionBtn.layer.cornerRadius = 13.0;
        attionBtn.layer.masksToBounds = YES;
        attionBtn.imageView.contentMode = UIViewContentModeScaleAspectFill;
        attionBtn.titleLabel.font = SYS_Font(11);
        [bottomView addSubview:attionBtn];
        [attionBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.right.equalTo(bottomView).offset(-15);
            make.centerY.equalTo(smallIcon);
            make.width.mas_equalTo(60);
            make.height.mas_equalTo(26);
        }];
        if ([_model.isattent isEqual:@"1"]) {
            attionBtn.selected  = NO;
        }else{
            attionBtn.selected  = YES;
            
        }

    }
    CGFloat wordH;
    if (_model.content.length > 0) {
        wordH = [[YBToolClass sharedInstance] heightOfString:_model.content andFont:SYS_Font(14) andWidth:_window_width-30] + 5;
        UILabel *contentLabel = [[UILabel alloc]initWithFrame:CGRectMake(15, smallIcon.bottom + 15, _window_width-30, wordH)];
        contentLabel.font = SYS_Font(14);
        contentLabel.textColor = color32;
        contentLabel.text = _model.content;
        contentLabel.numberOfLines = 0;
        [bottomView addSubview:contentLabel];
    }else{
        wordH = 0.0;
    }
    CGFloat voiceH = 0.0;

    if ([_model.type isEqual:@"3"]) {
        audioPlayView = [[audioShowView alloc]initWithFrame:CGRectMake(15, wordH == 0 ? smallIcon.bottom + 15 : smallIcon.bottom + 30 + wordH, 180, 36) andAudioPath:[NSURL URLWithString:_model.voice] andAudioTimeCount:[_model.voice_l intValue]];
        [bottomView addSubview:audioPlayView];
        voiceH = 50.0;
    }
    UILabel *timeLbale = [[UILabel alloc]initWithFrame:CGRectMake(15, wordH == 0 ? smallIcon.bottom + 15 + voiceH: smallIcon.bottom + 30 + wordH + voiceH, _window_width, 12)];
    timeLbale.font = SYS_Font(11);
    timeLbale.text = [NSString stringWithFormat:@"%@%@",_model.addr.length > 0 ? [NSString stringWithFormat:@"%@|",_model.addr] : @"",_model.time];
    timeLbale.textColor = color96;
    [bottomView addSubview:timeLbale];

    if (_model.location.length > 0) {
        UIView *addrView = [[UIView alloc]init];
        addrView.layer.cornerRadius = 10;
        addrView.backgroundColor = RGB_COLOR(@"#F1F2F4", 1);
        [bottomView addSubview:addrView];
        [addrView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(smallIcon);
            make.centerY.equalTo(timeLbale);
            make.height.mas_equalTo(20);
        }];
        UIImageView *addrImgV = [[UIImageView alloc]init];
        addrImgV.image = [UIImage imageNamed:@"userDT位置"];
        [addrView addSubview:addrImgV];
        [addrImgV mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerY.equalTo(addrView);
            make.left.equalTo(addrView).offset(6);
            make.width.height.mas_equalTo(12);
        }];
        UILabel *addrLabel = [[UILabel alloc]init];
        addrLabel.font = SYS_Font(11);
        addrLabel.text = _model.location;
        addrLabel.textColor = color96;
        [addrView addSubview:addrLabel];
        [addrLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerY.equalTo(addrView);
            make.right.equalTo(addrView).offset(-15);
            make.left.equalTo(addrImgV.mas_right).offset(5);
        }];
        [addrView layoutIfNeeded];
        timeLbale.x = addrView.right + 20;
    }
//    if (![_model.skillid isEqual:@"0"]) {
//        skillView = [UIButton buttonWithType:0];
//        skillView.frame = CGRectMake(12, timeLbale.bottom + 15, _window_width-24, 88);
//        skillView.backgroundColor = [UIColor whiteColor];
//        skillView.layer.cornerRadius = 7.5;
//        skillView.layer.borderColor = RGB_COLOR(@"#EEEEEE", 1).CGColor;
//        skillView.layer.borderWidth = 0.5;
//        skillView.layer.shadowOffset = CGSizeMake(5, 5);
//        skillView.layer.shadowOpacity = 1;
//        skillView.layer.shadowRadius = 7.5;
//        skillView.layer.shadowColor = RGB_COLOR(@"#0B2544", 0.05).CGColor;
//        [skillView addTarget:self action:@selector(doGoSkillOrder) forControlEvents:UIControlEventTouchUpInside];
//        [bottomView addSubview:skillView];
//        bottomView.frame = CGRectMake(0, headerHeight == 0 ? 0 : headerHeight-10, _window_width, skillView.bottom + 10);
//        [self getSkillInfo];
//    }else{
        bottomView.frame = CGRectMake(0, headerHeight == 0 ? 0 : headerHeight-10, _window_width, timeLbale.bottom + 15);
//    }
    bottomView.layer.mask = [[YBToolClass sharedInstance] setViewLeftTop:10 andRightTop:10 andView:bottomView];

    UIView *lineV = [[UIView alloc]init];
    lineV.backgroundColor = colorf0;
    [bottomView addSubview:lineV];
    [lineV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.equalTo(bottomView);
        make.bottom.equalTo(bottomView);
        make.height.mas_equalTo(1);
    }];
    headerHeight = bottomView.bottom;
    headerView.frame = CGRectMake(0, 0, _window_width, headerHeight);
    [_backScrollView addSubview:self.deatileTableView];
    _backScrollView.contentSize = CGSizeMake(0, _deatileTableView.bottom + ShowDiff);
}
- (void)creatBottomView{
    _toolBar = [[UIView alloc]initWithFrame:CGRectMake(0,_window_height - 50-ShowDiff, _window_width, 50+ShowDiff)];
    _toolBar.backgroundColor = [UIColor whiteColor];//RGB(248, 248, 248);
    [self.view addSubview:_toolBar];
    //_toolBar顶部横线 和 顶部 view分割开
    UILabel *lineso = [[UILabel alloc]initWithFrame:CGRectMake(0,0,_window_width,1)];
    lineso.backgroundColor = colorf0;
    [_toolBar addSubview:lineso];
    
    //设置输入框
    UIView *inputView = [[UIView alloc]init];
    inputView.backgroundColor = RGB_COLOR(@"#F6F7F9", 1);
    inputView.layer.cornerRadius = 15;
    [_toolBar addSubview:inputView];
    [inputView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(_toolBar).offset(15);
        make.top.equalTo(_toolBar).offset(10);
        make.height.mas_equalTo(30);
    }];
    //发送按钮
    UIButton *faceButton = [UIButton buttonWithType:0];
    [faceButton setImage:[UIImage imageNamed:@"chat_face.png"] forState:0];
    [faceButton addTarget:self action:@selector(atFrends) forControlEvents:UIControlEventTouchUpInside];
    [inputView addSubview:faceButton];
    [faceButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(inputView);
        make.right.equalTo(inputView).offset(-10);
        make.width.height.mas_equalTo(20);
    }];
    _textField = [[HPGrowingTextView alloc]initWithFrame:CGRectMake(10,8, _window_width - 68, 34)];
    _textField.font = SYS_Font(14);
    _textField.placeholder = YZMsg(@"说点什么...");
    _textField.textColor = color32;
    _textField.placeholderColor = RGB_COLOR(@"#CAD3E5", 1);
    _textField.delegate = self;
    _textField.returnKeyType = UIReturnKeySend;
    _textField.enablesReturnKeyAutomatically = YES;
    
    _textField.internalTextView.textContainer.lineBreakMode = NSLineBreakByTruncatingHead;
    _textField.internalTextView.textContainer.maximumNumberOfLines = 1;
    _textField.backgroundColor = [UIColor clearColor];
    [inputView addSubview:_textField];
    [_textField mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.height.equalTo(inputView);
        make.left.equalTo(inputView).offset(13);
        make.right.equalTo(faceButton.mas_left).offset(-10);
    }];
    zanBtn = [UIButton buttonWithType:0];
    [zanBtn setImage:[UIImage imageNamed:@"home_zan_nor"] forState:0];
    [zanBtn setImage:[UIImage imageNamed:@"home_dt_zan_sel"] forState:UIControlStateSelected];
    [zanBtn setTitle:_model.likes forState:0];
    [zanBtn setTitleColor:color96 forState:0];
    zanBtn.titleLabel.font = SYS_Font(12);
    zanBtn.selected = [_model.islike intValue];
    [zanBtn addTarget:self action:@selector(zanBtnClick) forControlEvents:UIControlEventTouchUpInside];
    [_toolBar addSubview:zanBtn];
    [zanBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(_toolBar);
        make.right.equalTo(_toolBar).offset(-10);
        make.height.mas_equalTo(20);
        make.left.equalTo(inputView.mas_right).offset(15);
    }];
    _emojiV = [[twEmojiView alloc]initWithFrame:CGRectMake(0, _window_height, _window_width, EmojiHeight+ShowDiff)];
    _emojiV.delegate = self;
    [self.view addSubview:_emojiV];

}
//- (void)getSkillInfo{
//    [YBToolClass postNetworkWithUrl:@"Skill.GetSkillInfo" andParameter:@{@"skillid":_model.skillid,@"liveuid":_model.userID} success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
//        if (code == 0) {
//            NSDictionary *infoDic = [info firstObject];
//            dispatch_async(dispatch_get_main_queue(), ^{
//                  [self creatSkillViewWithMessage:infoDic];
//            });
//        }
//    } fail:^{
//
//    }];
//}
//- (void)creatSkillViewWithMessage:(NSDictionary *)dic{
//    NSDictionary *authinfo = [dic valueForKey:@"authinfo"];
//    UIImageView *skillThumbImgV = [[UIImageView alloc]init];
//    skillThumbImgV.contentMode = UIViewContentModeScaleAspectFill;
//    skillThumbImgV.clipsToBounds = YES;
//    skillThumbImgV.clipsToBounds = YES;
//    skillThumbImgV.layer.cornerRadius = 10;
//    [skillThumbImgV sd_setImageWithURL:[NSURL URLWithString:minstr([authinfo valueForKey:@"thumb"])]];
//    [skillView addSubview:skillThumbImgV];
//    [skillThumbImgV mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.left.equalTo(skillView).offset(13);
//        make.centerY.equalTo(skillView);
//        make.width.height.mas_equalTo(60);
//    }];
//    UILabel *skillNameL = [[UILabel alloc]init];
//    skillNameL.text = _model.skillName;
//    skillNameL.font = [UIFont boldSystemFontOfSize:14];
//    skillNameL.textColor = color32;
//    [skillView addSubview:skillNameL];
//    [skillNameL mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.left.equalTo(skillThumbImgV.mas_right).offset(10);
//        make.top.equalTo(skillThumbImgV.mas_top).offset(1);
//    }];
//    
//    UILabel *skillPriceL = [[UILabel alloc]init];
//    skillPriceL.text = [NSString stringWithFormat:@"%@%@/%@",_model.skillCoin,[common name_coin],_model.skillMethod];
//    skillPriceL.font = [UIFont boldSystemFontOfSize:15];
//    skillPriceL.textColor = RGB_COLOR(@"#FF124F", 1);
//    [skillView addSubview:skillPriceL];
//    [skillPriceL mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.left.equalTo(skillThumbImgV.mas_right).offset(10);
//        make.bottom.equalTo(skillThumbImgV.mas_bottom).offset(-1);
//    }];
//
//    UILabel *skilllevelL = [[UILabel alloc]init];
//    skilllevelL.text = [NSString stringWithFormat:@" %@ ",minstr([authinfo valueForKey:@"level"])];
//    skilllevelL.font = SYS_Font(10);
//    skilllevelL.textColor = [UIColor whiteColor];
//    skilllevelL.backgroundColor = normalColors;
//    skilllevelL.layer.cornerRadius = 2.5;
//    skilllevelL.layer.masksToBounds = YES;
//    [skillView addSubview:skilllevelL];
//    [skilllevelL mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.left.equalTo(skillThumbImgV.mas_right).offset(10);
//        make.centerY.equalTo(skillThumbImgV);
//        make.height.mas_equalTo(16);
//    }];
//
//    
//    UILabel *skillOrderNumL = [[UILabel alloc]init];
//    skillOrderNumL.text = [NSString stringWithFormat:@"接单 %@次",minstr([authinfo valueForKey:@"orders"])];
//    skillOrderNumL.font = SYS_Font(12);
//    skillOrderNumL.textColor = RGB_COLOR(@"#b2b2b2", 1);
//    [skillView addSubview:skillOrderNumL];
//    [skillOrderNumL mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.right.equalTo(skillView).offset(-15);
//        make.centerY.equalTo(skillView);
//    }];
//    UIImageView *orderImgV = [[UIImageView alloc]init];
//    orderImgV.image = [UIImage imageNamed:@"skill_接单量"];
//    [skillView addSubview:orderImgV];
//    [orderImgV mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.right.equalTo(skillOrderNumL.mas_left).offset(-5);
//        make.centerY.equalTo(skillOrderNumL);
//        make.width.height.mas_equalTo(12);
//    }];
//
//}
- (void)requestData{
    
    [YBToolClass postNetworkWithUrl:@"Dynamic.GetComments" andParameter:@{@"lastid":lastCommentID,@"did":_videoid} success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        [_deatileTableView.mj_footer endRefreshing];
        [_deatileTableView.mj_header endRefreshing];
        if (code == 0) {
            NSDictionary *infoDic = [info firstObject];
            NSArray *commentlist = [infoDic valueForKey:@"list"];
            
            int allcomments = [[NSString stringWithFormat:@"%@",[infoDic valueForKey:@"nums"]] intValue];
            _allCommentLabels.text = [NSString stringWithFormat:@"%@(%d)",YZMsg(@"评论"),allcomments];
            if ([lastCommentID isEqual:@"0"]) {
                [_itemsarray removeAllObjects];
            }
            for (NSDictionary *dic in commentlist) {
                [_itemsarray addObject:[dic mutableCopy]];
            }
            if (_itemsarray.count == 0) {
            }else{
                lastCommentID = minstr([[_itemsarray lastObject] valueForKey:@"id"]);
            }
            
            if (commentlist.count == 0) {
                [_deatileTableView.mj_footer endRefreshingWithNoMoreData];
            }
            [_deatileTableView reloadData];
        }else{
            [MBProgressHUD showError:msg];

        }
    } fail:^{
        [_deatileTableView.mj_footer endRefreshing];
        [_deatileTableView.mj_header endRefreshing];

    }];

}


- (void)scrollViewDidEndDecelerating:(UIScrollView *)scrollView{
    if (scrollView == imgScroll) {
        NSInteger index = scrollView.contentOffset.x/_window_width;
        pageLabel.text = [NSString stringWithFormat:@"%ld/%ld",index+1,_model.thumbs.count];
    }
}
- (void)scrollViewDidScroll:(UIScrollView *)scrollView{
    [_textField resignFirstResponder];

    if (scrollView == _backScrollView) {
        CGFloat hhhhh = 45.0;
        if ([_model.type isEqual:@"1"]) {
            hhhhh = _window_width/3*4 + 45;
        }
        if (scrollView.contentOffset.y >= hhhhh) {
            naviView.hidden = NO;
            backBtn.hidden = YES;
            moreBtn.hidden = YES;
        }else{
            naviView.hidden = YES ;
            backBtn.hidden = NO;
            moreBtn.hidden = NO;
        }
    }
}
- (UIScrollView *)backScrollView{
    if (!_backScrollView) {
        _backScrollView = [[UIScrollView alloc]initWithFrame:CGRectMake(0, 0, _window_width, _window_height)];
        _backScrollView.backgroundColor = [UIColor blackColor];
        _backScrollView.bounces = NO;
        _backScrollView.showsVerticalScrollIndicator = NO;
        _backScrollView.delegate = self;
        if (@available(iOS 11.0, *)) {
            _backScrollView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
        } else {
            // Fallback on earlier versions
            self.automaticallyAdjustsScrollViewInsets = NO;
        }

        [self creatUIView];
    }
    return _backScrollView;
}
-(UITableView *)deatileTableView{
    if (!_deatileTableView) {
        _itemsarray = [NSMutableArray array];
        lastCommentID = @"0";
        _deatileTableView = [[UITableView alloc]initWithFrame:CGRectMake(0, headerHeight, _window_width, _window_height) style:1];
        _deatileTableView.delegate = self;
        _deatileTableView.dataSource = self;
        _deatileTableView.separatorStyle = 0;
        _deatileTableView.showsVerticalScrollIndicator = NO;
        _deatileTableView.estimatedRowHeight = 80.0;
        _deatileTableView.mj_header = [MJRefreshNormalHeader headerWithRefreshingBlock:^{
            lastCommentID = @"0";
            [self requestData];
        }];
        _deatileTableView.mj_footer = [MJRefreshBackNormalFooter footerWithRefreshingBlock:^{
            [self requestData];
        }];
        tableheader = [[UIView alloc]initWithFrame:CGRectMake(0, 0, _window_width,50)];
        tableheader.backgroundColor = [UIColor whiteColor];
        
        //显示评论的数量
        _allCommentLabels = [[UILabel alloc]initWithFrame:CGRectMake(20,0,_window_width/2,50)];
        _allCommentLabels.textColor = color32;
        _allCommentLabels.text = [NSString stringWithFormat:@"%@(0)",YZMsg(@"评论")]; _allCommentLabels.font = [UIFont boldSystemFontOfSize:14];
        [tableheader addSubview:_allCommentLabels];
        _deatileTableView.tableHeaderView = tableheader;
    }
    return _deatileTableView;
}
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    return _itemsarray.count;
}
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    commCell *cell = [tableView dequeueReusableCellWithIdentifier:@"commCELL"];
    if (!cell) {
        cell = [[[NSBundle mainBundle] loadNibNamed:@"commCell" owner:nil options:nil] lastObject];
    }
    cell.model = [[commentModel alloc]initWithDic:_itemsarray[indexPath.row]];
    cell.delegate = self;
    cell.curIndex = indexPath;
    return cell;

}


- (void)onPressImage:(UITapGestureRecognizer *)sender{
    
    UIImageView *imageview = (UIImageView *)sender.view;
    NSInteger index = imageview.tag - 1000;
    YBImageView *imgView = [[YBImageView alloc] initWithImageArray:_model.thumbs andIndex:index andMine:NO andBlock:^(NSArray * _Nonnull array) {
    }];
    [[UIApplication sharedApplication].keyWindow addSubview:imgView];

    
}
#pragma mark - 召唤好友
-(void)atFrends {
    [_textField resignFirstResponder];
    
    //    [_textField becomeFirstResponder];
    [UIView animateWithDuration:0.3 animations:^{
        _emojiV.frame = CGRectMake(0, _window_height - (EmojiHeight+ShowDiff), _window_width, EmojiHeight+ShowDiff);
        _toolBar.frame = CGRectMake(0, _emojiV.y - 50, _window_width, 50);
        
    }];

}
- (IBAction)zanBtnClick{

    if ([[Config getOwnID] intValue]<0) {
        return;
    }
    if ([_model.userID isEqual:[Config getOwnID]]) {
        [MBProgressHUD showError:YZMsg(@"不能给自己的动态点赞")];
        
        return;
    }
    zanBtn.userInteractionEnabled = NO;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        zanBtn.userInteractionEnabled = YES;
    });
    NSDictionary *dic = @{@"uid":[Config getOwnID],@"token":[Config getOwnToken],@"did":_model.dyID};
    NSString *sign = [YBToolClass sortString:dic];
    [YBToolClass postNetworkWithUrl:@"Dynamic.AddLike" andParameter:@{@"did":_model.dyID,@"sign":sign} success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        if (code == 0) {
            NSDictionary *infoDic = [info firstObject];
            _model.islike = minstr([infoDic valueForKey:@"islike"]);
            _model.likes = minstr([infoDic valueForKey:@"likes"]);
            [zanBtn setTitle:_model.likes forState:0];
            if ([_model.islike isEqual:@"1"]) {
                [self showZanAnimations];
            }else{
                zanBtn.selected = NO;
            }

        }else{
            [MBProgressHUD showError:msg];
        }
    } fail:^{
        
    }];
    //_bigbtn.userInteractionEnabled = NO;
//    NSString *url = [purl stringByAppendingFormat:@"?service=Video.addCommentLike&uid=%@&commentid=%@&token=%@",[Config getOwnID],_model.parentid,[Config getOwnToken]];
//    [YBNetworking postWithUrl:url Dic:nil Suc:^(NSDictionary *data, NSString *code, NSString *msg) {
//        if ([code isEqual:@"0"]) {
//            //动画
//            dispatch_async(dispatch_get_main_queue(), ^{
//                [_zanBtn.imageView.layer addAnimation:[PublicObj bigToSmallRecovery] forKey:nil];
//            });
//
//            NSDictionary *info = [[data valueForKey:@"info"] firstObject];
//            NSString *islike = [NSString stringWithFormat:@"%@",[info valueForKey:@"islike"]];
//            NSString *likes = [NSString stringWithFormat:@"%@",[info valueForKey:@"likes"]];
//
//            [self.delegate makeLikeRloadList:_model.parentid andLikes:likes islike:islike];
//        }else{
//            [MBProgressHUD showError:msg];
//        }
//    } Fail:nil];
    
}
- (void)showZanAnimations{
    NSArray *array = @[[UIImage imageNamed:@"zan_animation1"],[UIImage imageNamed:@"zan_animation2"],[UIImage imageNamed:@"zan_animation3"],[UIImage imageNamed:@"zan_animation4"],[UIImage imageNamed:@"zan_animation5"]];
    zanBtn.imageView.animationImages = array;
    zanBtn.imageView.animationDuration = 0.8;
    zanBtn.imageView.animationRepeatCount = 1;
    [zanBtn.imageView startAnimating];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.8 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [zanBtn.imageView stopAnimating];
        zanBtn.selected = YES;
    });
}
#pragma mark - 输入框代理事件
- (void)growingTextView:(HPGrowingTextView *)growingTextView willChangeHeight:(float)height {
    _textField.height = height;
}

- (BOOL)growingTextViewShouldReturn:(HPGrowingTextView *)growingTextView {
    [_textField resignFirstResponder];
    [self pushmessage];
    return YES;
}

- (BOOL)growingTextView:(HPGrowingTextView *)growingTextView shouldChangeTextInRange:(NSRange)range replacementText:(NSString *)text {
//    if ([text isEqualToString:@""]) {
//        NSRange selectRange = growingTextView.selectedRange;
//        if (selectRange.length > 0) {
//            //用户长按选择文本时不处理
//            return YES;
//        }
//
//        // 判断删除的是一个@中间的字符就整体删除
//        NSMutableString *string = [NSMutableString stringWithString:growingTextView.text];
//        NSArray *matches = [self findAllAt];
//
//        BOOL inAt = NO;
//        NSInteger index = range.location;
//        for (NSTextCheckingResult *match in matches) {
//            NSRange newRange = NSMakeRange(match.range.location + 1, match.range.length - 1);
//            if (NSLocationInRange(range.location, newRange)) {
//                inAt = YES;
//                index = match.range.location;
//                [string replaceCharactersInRange:match.range withString:@""];
//                break;
//            }
//        }
//
//        if (inAt) {
//            growingTextView.text = string;
//            growingTextView.selectedRange = NSMakeRange(index, 0);
//            return NO;
//        }
//    }
//
    //判断是回车键就发送出去
    if ([text isEqualToString:@"\n"]) {
        [self pushmessage];
        return NO;
    }
    
    return YES;
}


- (void)growingTextViewDidChange:(HPGrowingTextView *)growingTextView {
    UITextRange *selectedRange = growingTextView.internalTextView.markedTextRange;
    NSString *newText = [growingTextView.internalTextView textInRange:selectedRange];
    
//    if (newText.length < 1) {
//        // 高亮输入框中的@
//        UITextView *textView = _textField.internalTextView;
//        NSRange range = textView.selectedRange;
//
//        NSMutableAttributedString *string = [[NSMutableAttributedString alloc] initWithString:textView.text              attributes:@{NSForegroundColorAttributeName:color64,NSFontAttributeName:[UIFont systemFontOfSize:16]}];
//
//        NSArray *matches = [self findAllAt];
//
//
//        textView.attributedText = string;
//        textView.selectedRange = range;
//    }
//
//    if (growingTextView.text.length >0) {
//        NSString *theLast = [growingTextView.text substringFromIndex:[growingTextView.text length]-1];
//        if ([theLast isEqual:@"@"]) {
//            //去掉手动输入的  @
//            NSString *end_str = [growingTextView.text substringToIndex:growingTextView.text.length-1];
//            _textField.text = end_str;
//            [self atFrends];
//        }
//    }
    
}

- (void)growingTextViewDidChangeSelection:(HPGrowingTextView *)growingTextView {
    // 光标不能点落在@词中间
    NSRange range = growingTextView.selectedRange;
    if (range.length > 0) {
        // 选择文本时可以
        return;
    }
    
}

#pragma mark - Private

-(void)touchesEnded:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event{
    
    [self hideself];
}
-(void)hideself{
    [self.view endEditing:YES];
}
-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    [tableView deselectRowAtIndexPath:indexPath animated:NO];
    NSDictionary *subdic = _itemsarray[indexPath.row];
    NSDictionary *userinfo = [subdic valueForKey:@"userinfo"];

    _touid = [NSString stringWithFormat:@"%@",[userinfo valueForKey:@"id"]];
    if ([_touid isEqual:[Config getOwnID]]) {
        
        
        return;
    }

    [_textField becomeFirstResponder];
    NSString *path = [NSString stringWithFormat:@"%@给:%@",YZMsg(@"回复"),[userinfo valueForKey:@"user_nickname"]];
    _textField.placeholder = path;
    _parentid = [NSString stringWithFormat:@"%@",[subdic valueForKey:@"id"]];
    _commentid = [NSString stringWithFormat:@"%@",[subdic valueForKey:@"cid"]];
    
}
-(void)pushmessage{
    if ([[Config getOwnID] intValue] < 0) {
        [_textField resignFirstResponder];
        return;
    }
    
    
    /*
     parentid  回复的评论ID
     commentid 回复的评论commentid
     touid     回复的评论UID
     如果只是评论 这三个传0
     */
    if (_textField.text.length == 0 || _textField.text == NULL || _textField.text == nil || [_textField.text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]].length == 0) {
        [MBProgressHUD showError:YZMsg(@"请添加内容后再尝试")];
        return;
    }
     NSString *sendtouid = [NSString stringWithFormat:@"%@",_touid];
     NSString *sendcommentid = [NSString stringWithFormat:@"%@",_commentid];
     NSString *sendparentid = [NSString stringWithFormat:@"%@",_parentid];
     NSString *path = [NSString stringWithFormat:@"%@",_textField.text];
    [self shoqijianpan];
//    [self endEditing:YES];
    NSDictionary *parDic = @{
        @"uid":[Config getOwnID],
        @"token":[Config getOwnToken],
        @"touid":sendtouid,
        @"dynamicid":_model.dyID,
        @"commentid":sendcommentid,
        @"parentid":sendparentid,
        @"content":path,
        @"type":@"0",
        @"voice":@"",
        @"length":@""
    };
//    NSString *sign = [YBToolClass sortString:parDic];
//    [parDic setObject:sign forKey:@"sign"];
//    NSString *url = [NSString stringWithFormat:@"Dynamic.SetComment&did=%@&content=%@&uid=%@&token=%@&touid=%@&cid=%@&pid=%@",_videoid,path,[Config getOwnID],[Config getOwnToken],sendtouid,sendcommentid,sendparentid];
    
    YBWeakSelf;
    [YBToolClass postNetworkWithUrl:@"Dynamic.setComment" andParameter:parDic success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        if (code == 0) {
            
            _textField.text = @"";
            _textField.placeholder = YZMsg(@"说点什么...");
            //论完后 把状态清零
            _touid = _hostid;
            _parentid = @"0";
            _commentid = @"0";
            
            [MBProgressHUD showSuccess:@"评论成功"];
            lastCommentID = @"0";
            [weakSelf requestData];
//            NSDictionary *infoDic = [info firstObject];
            //刷新评论数
//            int allcomments = [[NSString stringWithFormat:@"%@",[infoDic valueForKey:@"comments"]] intValue];
//            weakSelf.allCommentLabels.text = [NSString stringWithFormat:@"%d %@",allcomments,YZMsg(@"评论")];
//            weakSelf.talkCount([NSString stringWithFormat:@"%@",[infoDic valueForKey:@"comments"]] );
        }else{
            [MBProgressHUD showError:msg];
        }

    } fail:^{
        
    }];

    
}
#pragma mark -- 获取键盘高度
- (void)keyboardWillShow:(NSNotification *)aNotification {
    
    //获取键盘的高度
    NSDictionary *userInfo = [aNotification userInfo];
    NSValue *aValue = [userInfo objectForKey:UIKeyboardFrameEndUserInfoKey];
    CGRect keyboardRect = [aValue CGRectValue];
    CGFloat height = keyboardRect.origin.y;
    CGFloat yyyy = keyboardRect.size.height;
    _toolBar.frame = CGRectMake(0, height - 50, _window_width, 50);
    _emojiV.frame = CGRectMake(0, _window_height, _window_width, EmojiHeight+ShowDiff);

}
- (void)keyboardWillHide:(NSNotification *)aNotification {
    [self shoqijianpan];
    
}

- (void)shoqijianpan{
    YBWeakSelf;
    [UIView animateWithDuration:0.1 animations:^{
       weakSelf.toolBar.frame = CGRectMake(0, _window_height - 50-statusbarHeight, _window_width, 50+statusbarHeight);
        _emojiV.frame = CGRectMake(0, _window_height, _window_width, EmojiHeight+ShowDiff);
    }];

}
#pragma mark cell代理方法
//这个地方找到点赞的字典，在数组中删除再重新插入 处理点赞
-(void)makeLikeRloadList:(NSString *)commectid andLikes:(NSString *)likes islike:(NSString *)islike{

    int numbers = 0;
    for (int i=0; i<_itemsarray.count; i++) {
        NSMutableDictionary *subdic = _itemsarray[i];
        NSString *parentid = [NSString stringWithFormat:@"%@",[subdic valueForKey:@"id"]];
        if ([parentid isEqual:commectid]) {
            [subdic setObject:likes forKey:@"likes"];
            [subdic setObject:islike forKey:@"islike"];

            numbers = i;
            break;
        }
    }
    [_deatileTableView reloadRowsAtIndexPaths:@[[NSIndexPath indexPathForRow:numbers inSection:0]] withRowAnimation:UITableViewRowAnimationNone];
}
-(void)reload:(NSNotification *)ns{
    NSDictionary *subdicsss = [ns userInfo];
    //904
    BOOL isLike = NO;
    int numbers = 0;
    NSMutableDictionary *dic = [NSMutableDictionary dictionary];
    for (int i=0; i<_itemsarray.count; i++) {
        NSDictionary *subdic = _itemsarray[i];
        NSString *parentid = [NSString stringWithFormat:@"%@",[subdic valueForKey:@"id"]];
        NSString *myparentid = [NSString stringWithFormat:@"%@",[subdicsss valueForKey:@"commentid"]];
        if ([parentid isEqual:myparentid]) {
            dic = [NSMutableDictionary dictionaryWithDictionary:subdic];
            numbers = i;
            isLike = YES;
            break;
        }
    }
    if (isLike == YES) {
        [_itemsarray removeObject:dic];
        [dic setObject:[subdicsss valueForKey:@"likes"] forKey:@"likes"];
        [dic setObject:[subdicsss valueForKey:@"islike"] forKey:@"islike"];
        [_itemsarray insertObject:dic atIndex:(NSUInteger)numbers];
        [_deatileTableView reloadData];
    }
}
-(void)pushDetails:(NSDictionary *)commentdic{
    NSDictionary *userinfo = [commentdic valueForKey:@"userinfo"];

    NSString *idddddddd = [NSString stringWithFormat:@"%@",[userinfo valueForKey:@"id"]];
    if ([idddddddd isEqual:[Config getOwnID]]) {
        return;
    }
    [_textField becomeFirstResponder];
    NSString *path = [NSString stringWithFormat:@"%@给:%@",YZMsg(@"回复"),[userinfo valueForKey:@"user_nickname"]];
    _textField.placeholder = path;
    _parentid = [NSString stringWithFormat:@"%@",[commentdic valueForKey:@"id"]];
    _commentid = [NSString stringWithFormat:@"%@",[commentdic valueForKey:@"cid"]];
    _touid = idddddddd;
}

#pragma mark - Emoji 代理
-(void)sendimage:(NSString *)str {
    if ([str isEqual:@"msg_del"]) {
        [_textField.internalTextView deleteBackward];
    }else {
        [_textField.internalTextView insertText:str];
    
    }
}
-(void)clickSendEmojiBtn {
    
    //    [self prepareTextMessage:_toolBarContainer.toolbar.textView.text];
    [self pushmessage];
}
- (void)reloadCurCell:(commentModel *)model andIndex:(NSIndexPath *)curIndex andReplist:(NSArray *)list{
    for (int i = 0; i < _itemsarray.count; i++) {
        NSMutableDictionary *muDic = _itemsarray[i];
        if ([minstr([muDic valueForKey:@"id"]) isEqual:model.parentid]) {
            [muDic setObject:list forKey:@"reply"];
//            mol.replyList = list;
//            DLog(@"-------%@",mol.replyList);
////            [_modelarray removeObject:mol];
//            [_modelarray replaceObjectAtIndex:i withObject:model];
            break;
        }
    }
    [_deatileTableView reloadRowsAtIndexPaths:@[curIndex] withRowAnimation:UITableViewRowAnimationNone];
}




//- (void)doGoSkillOrder{
//    [MBProgressHUD showMessage:@""];
//    [YBToolClass postNetworkWithUrl:@"Skill.GetSkillHome" andParameter:@{@"skillid":_model.skillid,@"liveuid":_model.userID} success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
//        [MBProgressHUD hideHUD];
//        if (code == 0) {
//            NSDictionary *dic = [info firstObject];
//            SkillViewController *vc = [[SkillViewController alloc]init];
//            vc.skillUserDic = dic;
//            [[MXBADelegate sharedAppDelegate] pushViewController:vc animated:YES];
//        }else{
//            [MBProgressHUD showError:msg];
//        }
//    } fail:^{
//        [MBProgressHUD hideHUD];
//    }];
//
//}
//- (void)goUserCenter{
//    PersonMsgViewController *person = [[PersonMsgViewController alloc]init];
//    person.toUid = _model.userID;
//    [[MXBADelegate sharedAppDelegate] pushViewController:person animated:YES];
//}
- (void)dodeleDynamic{
    [MBProgressHUD showMessage:@""];
    NSDictionary *dic = @{@"uid":[Config getOwnID],@"token":[Config getOwnToken],@"did":_model.dyID};
    NSString *sign = [YBToolClass sortString:dic];

    [YBToolClass postNetworkWithUrl:@"Dynamic.Del" andParameter:@{@"sign":sign,@"did":_model.dyID} success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        [MBProgressHUD hideHUD];
        [MBProgressHUD showError:msg];
        if (code == 0) {
            if (self.block) {
                self.block(YES);
            }
            [self.navigationController popViewControllerAnimated:YES];
        }
    } fail:^{
        [MBProgressHUD hideHUD];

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

@end
