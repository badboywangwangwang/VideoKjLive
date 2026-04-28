//
//  UserBulletWindow.m
//  yunbaolive
//
//  Created by IOS1 on 2019/6/20.
//  Copyright © 2019 cat. All rights reserved.
//

#import "UserBulletWindow.h"
#import "userLevelView.h"
#import "CSActionSheet.h"
#import "CSActionPicker.h"

@implementation UserBulletWindow{
    NSString *toUid;
    NSString *liveUid;
    BOOL isAnchor;
    UIView *moveView;
    UIButton *leftButton;
    UIButton *guanliButton;
    UIImageView *iconImgView;
    UILabel *nameLabel;
    UIImageView *sexImgView;
    UILabel *idLabel;
    UILabel *cityLabel;
    
    UILabel *signLabel;
    userLevelView *userLevel;
    userLevelView *anchorLevel;
    UILabel * anchorlevelLab;
    UIView *impressView;
    UIButton *addImpressBtn;
    UILabel *fansLabel;
    UILabel *attentLabel;
    UILabel *payLabel;
    UILabel *incomeLabel;
    UIButton *attionButton;
    UIButton *msgButton;
    UIButton *homeButton;
    UIButton *atButton;

    NSArray *guanliArrays;
    CSActionSheet *_myActionSheet;
    NSString *userName;
    NSString *avatar_str;
    
    UIButton * wxBtn;
    
    NSDictionary * payerDic;
}
#define wordColor RGB_COLOR(@"#323232", 1)
- (void)closebtnClick{
    [UIView animateWithDuration:0.2 animations:^{
        moveView.y = _window_height;
    }completion:^(BOOL finished) {
        [self.delegate removeButtleView];
    }];
}
- (instancetype)initWithUserID:(NSString *)touid andIsAnchor:(BOOL)isanchor andAnchorID:(NSString *)liveid andLiveUserDic:(NSDictionary *)LiveUserdic{
    self = [super init];
    self.frame = CGRectMake(0, 0, _window_width, _window_height);
    isAnchor = isanchor;
    toUid = touid;
    liveUid = liveid;
    payerDic = LiveUserdic;
    if (self) {
        [self creatUI];
        [self requestData];
    }
    return self;
}
- (void)creatUI{
    moveView = [[UIView alloc]init];
    [self addSubview:moveView];
    UIView *backView = [[UIView alloc]init];
    backView.backgroundColor = [UIColor whiteColor];
    backView.clipsToBounds = YES;
    [moveView addSubview:backView];
    //判断自己还是主播来确定frame
    CGFloat viewHeight;
    if (isAnchor) {
//        if ([toUid isEqual:[Config getOwnID]]) {
//            viewHeight = (295+ShowDiff+62);
//        }else{
            viewHeight = (345+ShowDiff);
//        }
    }else{
        if ([toUid isEqual:liveUid]) {
            viewHeight = (385+ShowDiff);//主播
        }else{
            viewHeight = (345+ShowDiff);//非主播
        }
    }
    moveView.frame = CGRectMake(0, _window_height, _window_width, viewHeight);

    backView.frame = CGRectMake(0, 35, _window_width, moveView.height-35);
    backView.layer.mask = [[YBToolClass sharedInstance] setViewLeftTop:20 andRightTop:20 andView:backView];
    //透明关闭按钮
    UIButton *closebtn = [UIButton buttonWithType:0];
    closebtn.frame = CGRectMake(0, 0, _window_width, _window_height- (moveView.height));
    [closebtn addTarget:self action:@selector(closebtnClick) forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:closebtn];
    
    UIImageView *backImgview = [[UIImageView alloc]initWithFrame:CGRectMake(0, 0, _window_width, _window_width * 0.53)];
    backImgview.image = [UIImage imageNamed:@"bullet_back"];
    backImgview.userInteractionEnabled = YES;
    [backView addSubview:backImgview];
    
    iconImgView = [[UIImageView alloc]initWithFrame:CGRectMake(_window_width/2-35, 0, 70, 70)];
    iconImgView.layer.cornerRadius = 35;
    iconImgView.layer.masksToBounds = YES;
    iconImgView.layer.borderColor = [UIColor whiteColor].CGColor;
    iconImgView.layer.borderWidth = 2;
    [moveView addSubview:iconImgView];
    
    leftButton = [UIButton buttonWithType:0];
    leftButton.frame = CGRectMake(10, 10, 40, 30);
    [leftButton addTarget:self action:@selector(leftButtonClick) forControlEvents:UIControlEventTouchUpInside];
    [leftButton setTitle:YZMsg(@"举报") forState:0];
    [leftButton setTitleColor:RGB_COLOR(@"#646464", 1) forState:0];
    leftButton.titleLabel.font = [UIFont systemFontOfSize:11];
    [backView addSubview:leftButton];
    leftButton.hidden = YES;
    
    
    
//    if (self.isshowwx == NO) {
//        wxBtn.hidden = YES;
//    }else{
//        wxBtn.hidden = NO;
       
//    }
    guanliButton = [UIButton buttonWithType:0];
    guanliButton.frame = CGRectMake(10, 10, 40, 30);
    [guanliButton addTarget:self action:@selector(gunanliButtonClick) forControlEvents:UIControlEventTouchUpInside];
    [guanliButton setImage:[UIImage imageNamed:@"userMsg_set"] forState:0];
    guanliButton.imageEdgeInsets = UIEdgeInsetsMake(5, 10, 5, 10);
    [backView addSubview:guanliButton];
    guanliButton.hidden = YES;
    
    //姓名
    nameLabel = [[UILabel alloc]initWithFrame:CGRectMake(0, 40, _window_width, 20)];
    nameLabel.font = [UIFont boldSystemFontOfSize:15];
    nameLabel.textColor = wordColor;
    [backView addSubview:nameLabel];
    
    //性别
    sexImgView = [[UIImageView alloc]initWithFrame:CGRectMake(nameLabel.right+3, nameLabel.top+2.5, 18, 15)];
    [backView addSubview:sexImgView];
    
    //主播等级
//    anchorLevel = [[userLevelView alloc]initWithFrame:CGRectMake(sexImgView.right+3, nameLabel.top+2.5, 20, 15)];
//    anchorLevel.layer.masksToBounds = YES;
//    anchorLevel.layer.cornerRadius =15/2;
////      anchorLevel.nameL.text = YZMsg(@"主播等级");
//      [backView addSubview:anchorLevel];
    anchorlevelLab = [[UILabel alloc]init];
    anchorlevelLab.frame =  CGRectMake(nameLabel.right+24, nameLabel.top+2.5, 30, 15);
    anchorlevelLab.layer.masksToBounds = YES;
    anchorlevelLab.layer.cornerRadius = 15/2;
    anchorlevelLab.textColor = [UIColor whiteColor];
    anchorlevelLab.textAlignment = NSTextAlignmentCenter;
    anchorlevelLab.font = [UIFont boldSystemFontOfSize:11];
    [backView addSubview:anchorlevelLab];
    [anchorlevelLab mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(sexImgView.mas_right).offset(5);
        make.top.mas_equalTo(sexImgView.mas_top).offset(0);
        make.width.mas_equalTo(50);
        make.height.mas_equalTo(15);
    }];
    
    //ID
    idLabel = [[UILabel alloc]initWithFrame:CGRectMake(0, nameLabel.bottom+7, _window_width/2-15, 20)];
    idLabel.textAlignment = NSTextAlignmentRight;
    idLabel.font = [UIFont systemFontOfSize:12];
    idLabel.textColor = wordColor;
    [backView addSubview:idLabel];
    
    wxBtn = [UIButton buttonWithType:0];
    wxBtn.frame =  CGRectMake(_window_width/2+15, idLabel.bottom+10, 100, 30);
    [wxBtn setImage:[UIImage imageNamed:@"white微信"] forState:UIControlStateNormal];
    [wxBtn setTitle:@"查看微信" forState:UIControlStateNormal];
    [wxBtn addTarget:self action:@selector(WxBtnClick:) forControlEvents:UIControlEventTouchUpInside];
    [wxBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    wxBtn.backgroundColor =RGB_COLOR(@"#32cd32", 1);
    wxBtn.layer.masksToBounds = YES;
    wxBtn.layer.cornerRadius = 30/2;
    wxBtn.titleLabel.font = [UIFont systemFontOfSize:14];
    [backView addSubview:wxBtn];
    //button文字的偏移量
    wxBtn.hidden = YES;
    if ([[Config getOwnID] isEqual:liveUid]){
        //如果点继人id和主播id一样
         wxBtn.hidden = YES;
    }else{
         wxBtn.hidden = NO;
    }
    if (isAnchor == YES) {
               //我是主播
        wxBtn.hidden = NO;
        [wxBtn setTitle:@"发送微信" forState:UIControlStateNormal];
    }
  
    [[YBToolClass sharedInstance] lineViewWithFrame:CGRectMake(_window_width/2-0.5, idLabel.top+3, 1, 14) andColor:wordColor andView:backView];
    
    UIImageView *addressImgView = [[UIImageView alloc]initWithFrame:CGRectMake(_window_width/2+15, idLabel.top + 5, 10, 10)];
    addressImgView.image = [UIImage imageNamed:@"bullet_定位"];
    addressImgView.contentMode = UIViewContentModeScaleAspectFit;
    [backView addSubview:addressImgView];
    
    //城市
    cityLabel = [[UILabel alloc]initWithFrame:CGRectMake(addressImgView.right+5, idLabel.top, _window_width/2-40, 20)];
    cityLabel.font = [UIFont systemFontOfSize:12];
    cityLabel.textColor = wordColor;
    [backView addSubview:cityLabel];

    //用户等级
    userLevel = [[userLevelView alloc]initWithFrame:CGRectMake(_window_width/2-115, idLabel.bottom+10, 100, 30)];
    userLevel.nameL.text = YZMsg(@" 用户等级");
    userLevel.nameL.textAlignment = NSTextAlignmentRight;
    userLevel.layer.masksToBounds = YES;
    userLevel.layer.cornerRadius = 30/2;
    [backView addSubview:userLevel];
    
    //主播等级
//      anchorLevel = [[userLevelView alloc]initWithFrame:CGRectMake(_window_width/2+15, idLabel.bottom+10, 100, 45)];
//      anchorLevel.nameL.text = YZMsg(@"主播等级");
//      [backView addSubview:anchorLevel];

    //签名
    signLabel = [[UILabel alloc]initWithFrame:CGRectMake(0, userLevel.bottom+20, _window_width, 20)];
    signLabel.font = [UIFont systemFontOfSize:12];
    signLabel.textColor = RGB_COLOR(@"#646464", 1);
    signLabel.textAlignment = NSTextAlignmentCenter;
    [backView addSubview:signLabel];

    if ([toUid isEqual:liveUid]) {
        impressView = [[UIView alloc]initWithFrame:CGRectMake(0, signLabel.bottom, _window_width, 62)];
        [backView addSubview:impressView];
        if (!isAnchor) {
            addImpressBtn = [UIButton buttonWithType:0];
            addImpressBtn.frame = CGRectMake(impressView.width/2-37.5, 18, 75, 26);
            [addImpressBtn setBackgroundColor:RGB_COLOR(@"#F0F0F0", 1)];
            [addImpressBtn setTitle:YZMsg(@"添加印象") forState:0];
            [addImpressBtn setTitleColor:RGB_COLOR(@"#969696", 1) forState:0];
            addImpressBtn.titleLabel.font = [UIFont systemFontOfSize:11];
            addImpressBtn.layer.cornerRadius = 13;
            addImpressBtn.layer.masksToBounds = YES;
            [addImpressBtn addTarget:self action:@selector(addImpressBtnClick) forControlEvents:UIControlEventTouchUpInside];
            [impressView addSubview:addImpressBtn];
        }
    }
//    NSArray *array = @[YZMsg(@"关注"),YZMsg(@"粉丝"),[NSString stringWithFormat:@"%@%@",YZMsg(@"送出"),[common name_coin]],[NSString stringWithFormat:@"%@%@",YZMsg(@"收入"),[common name_votes]]];
    for (int i = 0; i < 4; i ++) {
        UILabel *label = [[UILabel alloc]initWithFrame:CGRectMake(0, impressView.height==0 ? signLabel.bottom+25 : impressView.bottom + 8, _window_width/4, 46)];
        label.centerX = _window_width / 8 * (i * 2 + 1);
        label.textColor = wordColor;
        label.numberOfLines = 2;
        label.font = [UIFont systemFontOfSize:15];
        label.textAlignment = NSTextAlignmentCenter;
        [backView addSubview:label];
        switch (i) {
            case 0:
                attentLabel = label;
                break;
            case 1:
                fansLabel = label;
                break;
            case 2:
                payLabel = label;
                break;
            case 3:
                incomeLabel = label;
                break;

            default:
                break;
        }
    }
    [[YBToolClass sharedInstance] lineViewWithFrame:CGRectMake(0, attentLabel.bottom+8, _window_width, 1) andColor:RGB_COLOR(@"#f0f0f0f", 1) andView:backView];
    if (isAnchor && [toUid isEqual:liveUid]) {
        
    }else{
        NSArray *array;
        if (isAnchor) {
            if ([[common letter_switch] isEqual:@"1"]) {
                array = @[@"关注",@"私信",@"@TA"];
            }else{
                array = @[@"关注",@"@TA"];

            }
        }else{
            if ([toUid isEqual:[Config getOwnID]]) {
                array = @[@"主页"];
            }else{
                if ([[common letter_switch] isEqual:@"1"]) {
                    array = @[@"关注",@"私信",@"主页",@"@TA"];
                }else{
                    array = @[@"关注",@"主页",@"@TA"];
                }
            }
        }
        for (int i = 0; i < array.count; i ++) {
            UIButton *button = [UIButton buttonWithType:0];
            button.frame = CGRectMake(i * _window_width/array.count, attentLabel.bottom+8, _window_width/array.count, 50);
            if (![array[i] isEqual:@"@TA"]) {
                [button setImage:[UIImage imageNamed:[NSString stringWithFormat:@"bullet-%@",array[i]]] forState:0];
            }
            [button setTitle:[NSString stringWithFormat:@" %@",YZMsg(array[i])] forState:0];
            button.titleLabel.font = [UIFont systemFontOfSize:12];
            if ([array[i] isEqual:YZMsg(@"关注")]) {
                attionButton = button;
                [button setTitleColor:normalColors forState:0];
            }else if ([array[i] isEqual:YZMsg(@"@TA")]){
                [button setTitleColor:wordColor forState:0];

                atButton = button;
            } else{
                [button setTitleColor:wordColor forState:0];
                if ([array[i] isEqual:YZMsg(@"主页")]) {
                    homeButton = button;
                }else{
                    msgButton = button;
                }
            }
            [button addTarget:self action:@selector(bottomButtonClick:) forControlEvents:UIControlEventTouchUpInside];
            [backView addSubview:button];
        }
    }
    
    [UIView animateWithDuration:0.2 animations:^{
        moveView.y = _window_height - viewHeight;
    }];
    
}
#pragma mark ============请求数据=============

- (void)requestData{
    guanliArrays = [NSArray array];
    NSDictionary *getPop = @{
                             @"uid":[Config getOwnID],
                             @"touid":toUid,
                             @"liveuid":liveUid
                             };
    [YBToolClass postNetworkWithUrl:@"Live.getPop" andParameter:getPop success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        if (code == 0) {
            NSArray *singleUserArray = [info firstObject];
            //头像
            avatar_str = minstr([singleUserArray valueForKey:@"avatar"]);
            [iconImgView sd_setImageWithURL:[NSURL URLWithString:avatar_str] placeholderImage:[UIImage imageNamed:@"bg1"]];
            //ID
            
            NSString *liangname = [NSString stringWithFormat:@"%@",[[singleUserArray valueForKey:@"liang"] valueForKey:@"name"]];
            if ([liangname isEqual:@"0"]) {
                idLabel.text = [NSString stringWithFormat:@"ID:%@",[singleUserArray valueForKey:@"id"]];
                
            }else{
                idLabel.text = [NSString stringWithFormat:@"%@:%@",YZMsg(@"靓"),liangname];
            }
            signLabel.text = minstr([singleUserArray valueForKey:@"signature"]);
            //姓名
            userName = minstr([singleUserArray valueForKey:@"user_nicename"]);
            nameLabel.text = userName;
            CGFloat nameW = [[YBToolClass sharedInstance] widthOfString:userName andFont:[UIFont boldSystemFontOfSize:15] andHeight:20];
            nameLabel.x = _window_width/2-nameW/2;
            nameLabel.width = nameW;
            //性别
            NSString *sex = [NSString stringWithFormat:@"%@",[singleUserArray valueForKey:@"sex"]];
            if ([sex isEqual:@"1"]) {
                sexImgView.image = [UIImage imageNamed:@"sex_man"];
            }
            else{
                sexImgView.image = [UIImage imageNamed:@"sex_woman"];//性别
            }
            sexImgView.x = nameLabel.right+5;
            
            //位置
            if ([[singleUserArray valueForKey:@"city"] isEqual:[NSNull null]] || [[singleUserArray valueForKey:@"city"] isEqual:@"null"] || [[singleUserArray valueForKey:@"city"] isEqual:@"(null)"] || [singleUserArray valueForKey:@"city"] == NULL || [singleUserArray valueForKey:@"city"] == nil) {
                cityLabel.text = YZMsg(@"好像在火星");
            }
            else{
                cityLabel.text = [NSString stringWithFormat:@"%@",[singleUserArray valueForKey:@"city"]];//地址
            }

            //用户等级
            NSString *uLevel = minstr([singleUserArray valueForKey:@"level"]);
            NSDictionary *levelDic = [common getUserLevelMessage:uLevel];
//            userLevel.levelLabel.text = [NSString stringWithFormat:@" %@",uLevel];
            userLevel.nameL.text = [NSString stringWithFormat:@"用户等级LV%@",uLevel];
//            userLevel.levelLabel.textAlignment =  NSTextAlignmentCenter;
            [userLevel.backImgView sd_setImageWithURL:[NSURL URLWithString:minstr([levelDic valueForKey:@"bg"])]];
//            [userLevel.levelImgView sd_setImageWithURL:[NSURL URLWithString:minstr([levelDic valueForKey:@"thumb_mark"])]];
//            userLevel.backgroundColor = [UIColor orangeColor];
//            userLevel.levelImgView.contentMode =  UIViewContentModeScaleAspectFill;

            //主播等级
            NSString *anLevel = minstr([singleUserArray valueForKey:@"level_anchor"]);
            NSDictionary *levelDic1 = [common getAnchorLevelMessage:anLevel];
//            [anchorLevel.levelImgView sd_setImageWithURL:[NSURL URLWithString:minstr([levelDic1 valueForKey:@"thumb"])]];
//            anchorLevel.levelLabel.text = [NSString stringWithFormat:@"Lv%@",anLevel];
            anchorlevelLab.text = [NSString stringWithFormat:@"Lv%@",anLevel];
            anchorlevelLab.backgroundColor = [common getAnchorleveBjColock:anLevel];
            
        
//            [anchorLevel.backImgView sd_setImageWithURL:[NSURL URLWithString:minstr([levelDic1 valueForKey:@"bg"])]];
//            anchorLevel.levelLabel.text = anLevel;
//            [anchorLevel.backImgView sd_setImageWithURL:[NSURL URLWithString:minstr([levelDic1 valueForKey:@"thumb"])]];
//            anchorLevel.backImgView.backgroundColor = [UIColor whiteColor];
            
            //印象
            NSArray * yinxiangLabel = [singleUserArray valueForKey:@"label"];
            CGFloat speace;
            if (!isAnchor) {
                speace = (_window_width - (yinxiangLabel.count + 1)*75)/(yinxiangLabel.count + 2);
            }else{
                speace = (_window_width - yinxiangLabel.count*75)/(yinxiangLabel.count + 1);
            }
            for (int i = 0; i < yinxiangLabel.count; i ++) {
                UIView *view = [[UIView alloc]initWithFrame:CGRectMake(speace + i *(75+speace), 18, 75, 26)];
                view.layer.cornerRadius = 13;
                view.layer.masksToBounds = YES;
                view.clipsToBounds = YES;
                [impressView addSubview:view];
                UILabel *label = [[UILabel alloc]initWithFrame:CGRectMake(0, 0, 75, 26)];
                label.font = [UIFont systemFontOfSize:11];
                label.textColor = [UIColor whiteColor];
                label.text = minstr([yinxiangLabel[i] valueForKey:@"name"]);
                label.textAlignment = NSTextAlignmentCenter;
                [view addSubview:label];
                [[YBToolClass sharedInstance] addGradientWithFromColor:RGB_COLOR(minstr([yinxiangLabel[i] valueForKey:@"colour"]), 1) andEndColor:RGB_COLOR(minstr([yinxiangLabel[i] valueForKey:@"colour2"]), 1) andView:label];

                if (!isAnchor && [toUid isEqualToString:liveUid] && i == yinxiangLabel.count - 1) {
                    addImpressBtn.x = view.right+speace;
                }
            }
            //数据信息//    NSArray *array = @[YZMsg(@"关注"),YZMsg(@"粉丝"),[NSString stringWithFormat:@"%@%@",YZMsg(@"送出"),[common name_coin]],[NSString stringWithFormat:@"%@%@",YZMsg(@"收入"),[common name_votes]]];

            if ([minstr([singleUserArray valueForKey:@"consumption"]) intValue] > 10000) {
                NSString *attString = [NSString stringWithFormat:@"%.1f%@\n%@",[minstr([singleUserArray valueForKey:@"consumption"]) intValue]/10000.0,YZMsg(@"万"),[NSString stringWithFormat:@"%@%@",YZMsg(@"送出"),[common name_votes]]];
                [payLabel setAttributedText:[self fuwenben:attString andChangeStr:[NSString stringWithFormat:@"%@%@",YZMsg(@"送出"),[common name_votes]]]];
                
            }else{
                NSString *str = [NSString stringWithFormat:@"%@\n%@",minstr([singleUserArray valueForKey:@"consumption"]),[NSString stringWithFormat:@"%@%@",YZMsg(@"送出"),[common name_votes]]];
                
                [payLabel setAttributedText:[self fuwenben:str andChangeStr:[NSString stringWithFormat:@"%@%@",YZMsg(@"送出"),[common name_votes]]]];

            }
            payLabel.textAlignment = NSTextAlignmentCenter;
            if ([minstr([singleUserArray valueForKey:@"fans"]) intValue] > 10000) {
                NSString *attString = [NSString stringWithFormat:@"%.1f%@\n%@",[minstr([singleUserArray valueForKey:@"fans"]) intValue]/10000.0,YZMsg(@"万"),YZMsg(@"粉丝")];
                [fansLabel setAttributedText:[self fuwenben:attString andChangeStr:YZMsg(@"粉丝")]];
                
            }else{
                NSString *attString = [NSString stringWithFormat:@"%@\n%@",minstr([singleUserArray valueForKey:@"fans"]) ,YZMsg(@"粉丝")];
                [fansLabel setAttributedText:[self fuwenben:attString andChangeStr:YZMsg(@"粉丝")]];
            }
            fansLabel.textAlignment = NSTextAlignmentCenter;
            if ([minstr([singleUserArray valueForKey:@"votestotal"]) intValue] > 10000) {
                NSString *attString = [NSString stringWithFormat:@"%.1f%@\n%@",[minstr([singleUserArray valueForKey:@"votestotal"]) intValue]/10000.0,YZMsg(@"万"),[NSString stringWithFormat:@"%@%@",YZMsg(@"收入"),[common name_votes]]];
                [incomeLabel setAttributedText:[self fuwenben:attString andChangeStr:[NSString stringWithFormat:@"%@%@",YZMsg(@"收入"),[common name_votes]]]];
                
            }else{
                NSString *attString = [NSString stringWithFormat:@"%@\n%@",minstr([singleUserArray valueForKey:@"votestotal"]) ,[NSString stringWithFormat:@"%@%@",YZMsg(@"收入"),[common name_votes]]];
                [incomeLabel setAttributedText:[self fuwenben:attString andChangeStr:[NSString stringWithFormat:@"%@%@",YZMsg(@"收入"),[common name_votes]]]];
            }
            incomeLabel.textAlignment = NSTextAlignmentCenter;
            if ([minstr([singleUserArray valueForKey:@"follows"]) intValue] > 10000) {
                NSString *attString = [NSString stringWithFormat:@"%.1f%@\n%@",[minstr([singleUserArray valueForKey:@"follows"]) intValue]/10000.0,YZMsg(@"万"),YZMsg(@"关注")];
                [attentLabel setAttributedText:[self fuwenben:attString andChangeStr:YZMsg(@"关注")]];
            }else{
                NSString *attString = [NSString stringWithFormat:@"%@\n%@",minstr([singleUserArray valueForKey:@"follows"]),YZMsg(@"关注")];
                [attentLabel setAttributedText:[self fuwenben:attString andChangeStr:YZMsg(@"关注")]];
            }
            attentLabel.textAlignment = NSTextAlignmentCenter;
            
            NSString *isattention = [NSString stringWithFormat:@"%@",[singleUserArray valueForKey:@"isattention"]];
            //判断关注
            if ([isattention isEqual:@"0"]) {
                [attionButton setTitle:YZMsg(@"关注") forState:UIControlStateNormal];
                [attionButton setTitleColor:normalColors forState:UIControlStateNormal];
                //                _forceBtn.enabled = YES;
            }
            else{
                [attionButton setTitle:YZMsg(@"已关注") forState:UIControlStateNormal];
                [attionButton setTitleColor:[UIColor lightGrayColor] forState:UIControlStateNormal];
                //                _forceBtn.enabled = NO;
            }
            //判断管理 操作显示，0表示自己，30表示普通用户，40表示管理员，501表示主播设置管理员，502表示主播取消管理员，60表示超管管理主播
            NSString *action = [NSString stringWithFormat:@"%@",[singleUserArray valueForKey:@"action"]];

            if ([action isEqual:@"0"]) {
                leftButton.hidden = YES;
                guanliButton.hidden = YES;
                //自己
            }else if ([action isEqual:@"30"]){
                leftButton.hidden = NO;
                guanliButton.hidden = YES;
                //普通用户
            }else{
                leftButton.hidden = YES;
                guanliButton.hidden = NO;
                if ([action isEqual:@"40"]){
                    guanliArrays = @[YZMsg(@"踢人"),YZMsg(@"本场禁言"),YZMsg(@"永久禁言")];
                    //管理员
                }else if ([action isEqual:@"501"]){
                    guanliArrays = @[YZMsg(@"踢人"),YZMsg(@"本场禁言"),YZMsg(@"永久禁言"),YZMsg(@"设为管理"),YZMsg(@"管理员列表")];
                    //主播设置管理员
                }else if ([action isEqual:@"502"]){
                    guanliArrays = @[YZMsg(@"踢人"),YZMsg(@"本场禁言"),YZMsg(@"永久禁言"),YZMsg(@"取消管理"),YZMsg(@"管理员列表")];
                    //主播取消管理员
                }else if ([action isEqual:@"60"]){
                    //超管管理主播
                    guanliArrays = @[YZMsg(@"关闭直播"),YZMsg(@"禁用直播"),YZMsg(@"禁用账户")];
                }
            }
            
        }
    } fail:^{
        
    }];

}
- (NSMutableAttributedString *)fuwenben:(NSString *)str andChangeStr:(NSString *)nameStr{
    NSMutableAttributedString *attStr = [[NSMutableAttributedString alloc]initWithString:str];
    [attStr addAttribute:NSFontAttributeName value:[UIFont systemFontOfSize:10] range:NSMakeRange(str.length-nameStr.length, nameStr.length)];
    [attStr addAttribute:NSStrokeColorAttributeName value:RGB_COLOR(@"#646464", 1) range:NSMakeRange(str.length-nameStr.length, nameStr.length)];
    NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
    paragraphStyle.lineSpacing = 8;
    [attStr addAttribute:NSParagraphStyleAttributeName value:paragraphStyle range:NSMakeRange(0, str.length)];

    return [attStr copy];
}

#pragma mark ============举报设置按钮=============
- (void)leftButtonClick{
    [self.delegate doReportAnchor:toUid];
    [self closebtnClick];
}
- (void)gunanliButtonClick{
    [self doGuanLi];

}
#pragma mark - 点击查看微信按钮
-(void)WxBtnClick:(UIButton *)btn{
    if ([btn.titleLabel.text isEqualToString:@"查看微信"]) {
        [self getplayerWxCode];

//         [self closebtnClick];
    }else{
        //主播给用户发私信，
        [self.delegate sendVChatMsg:toUid];
        [self.delegate setUsergetLiverPlayer:toUid andName:userName andCt:@"获得了主播分享的名片"];
       if ([attionButton.titleLabel.text isEqual:[NSString stringWithFormat:@" %@",YZMsg(@"关注")]]) {
              [self.delegate siXinforwxcode:avatar_str andName:userName andID:toUid andIsatt:@"0" andtouid:toUid];
          }else{
              [self.delegate siXinforwxcode:avatar_str andName:userName andID:toUid andIsatt:@"1" andtouid:toUid];
          }
    }
}

-(void)getplayerWxCode{
    //live.getWxcode
    NSDictionary * param = @{@"liveuid":liveUid,@"uid":[Config getOwnID]};
    [YBToolClass postNetworkWithUrl:@"live.getWxcode" andParameter:param success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        if (code == 0) {
            DLog(@"获取主播微信号 == %@",info);
            NSArray * dicarr = info;
            NSDictionary * dic = [dicarr firstObject];
            NSString * wxCode = [dic objectForKey:@"wxcode"];
            UIView * view = [[UIView alloc]initWithFrame:CGRectMake(LEEAlert.getAlertWindow.frame.origin.x, 0, LEEAlert.getAlertWindow.width, 50)];
            view.backgroundColor = [UIColor whiteColor];
            UILabel * lab = [[UILabel alloc]initWithFrame:view.frame];
            [view addSubview:lab];
            lab.textAlignment = NSTextAlignmentCenter;
            lab.text =[NSString stringWithFormat:@"微信号：%@",wxCode];
            [LEEAlert alert].config
            .LeeTitle(@"查看微信")
            .LeeCustomView(view)
            .LeeAction(@"复制", ^{
                UIPasteboard *pasteboard = [UIPasteboard generalPasteboard];
                NSArray * strArr = [lab.text componentsSeparatedByString:@"微信号："];
                [pasteboard setString:[NSString stringWithFormat:@"%@",[strArr lastObject]]];
                [MBProgressHUD  showSuccess:@"已复制"];
            })
            .LeeShow();
        }else{
            [MBProgressHUD  showError:msg];
        }
    } fail:^{
        
    }];
}

//这是弹窗的事件
-(void)doGuanLi{
    
    
    
    if (_myActionSheet) {
        [_myActionSheet removeFromSuperview];
        _myActionSheet = nil;
    }
    CGSize winsize = [UIScreen mainScreen].bounds.size;
    CGFloat x;
    x = 0;
    _myActionSheet = [[CSActionSheet alloc] initWithFrame:CGRectMake(x,0, winsize.width, winsize.height) titles:guanliArrays cancal:YZMsg(@"取消") normal_color:[UIColor blueColor] highlighted_color:[UIColor blueColor] tips:nil tipsColor:[UIColor whiteColor] cellBgColor:[[UIColor whiteColor] colorWithAlphaComponent:0.9] cellLineColor:RGB_COLOR(@"#c3c4c5", 1)];
    
    [self.superview addSubview:_myActionSheet];
    
    [_myActionSheet showView:^(int index, id sender) {
        NSString *title = guanliArrays[index-1];
        if ([title isEqual:YZMsg(@"踢人")]) {
            [self kickuser];
        }
        if ([title isEqual:YZMsg(@"本场禁言")]) {
            [self jinyan:@"1"];
        }
        if ([title isEqual:YZMsg(@"永久禁言")]) {
            [self jinyan:@"0"];
        }
        
        if ([title isEqual:YZMsg(@"关闭直播")]) {
            [self superStopRoom];
        }
        if ([title isEqual:YZMsg(@"禁用直播")]) {
            [self superCloseRoom:@"1"];
        }
        if ([title isEqual:YZMsg(@"设为管理")]) {
            [self setAdmin];;
        }
        if ([title isEqual:YZMsg(@"取消管理")]) {
            [self setAdmin];;
        }
        if ([title isEqual:YZMsg(@"管理员列表")]) {
            [self adminLIst];
        }
        if ([title isEqual:YZMsg(@"禁用账户")]) {
            [self superCloseRoom:@"2"];
        }
        
        CSActionSheet *view1 = (CSActionSheet*)sender;
        [view1 hideView];
    }close:^(id sender) {
           CSActionSheet *view1 = (CSActionSheet*)sender;
           if (view1) {
               [view1 removeFromSuperview];
               view1 = nil;
           }
    }];
    
}
//超管管理主播
-(void)superStopRoom{
    //关闭当前直播
    NSDictionary *setadmin = @{
                               @"liveuid":liveUid,
                               @"type":@"0",
                               };
    [YBToolClass postNetworkWithUrl:@"Live.superStopRoom" andParameter:setadmin success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        if (code == 0) {
            [MBProgressHUD showError:[[info firstObject] valueForKey:@"msg"]];
            [self.delegate superAdmin:@"0"];
        }
        [self closebtnClick];

    } fail:^{
        
    }];
}
-(void)superCloseRoom:(NSString *)type{
    //关闭当前直播
    NSDictionary *setadmin = @{
                               @"liveuid":liveUid,
                               @"type":type,
                               };
    [YBToolClass postNetworkWithUrl:@"Live.superStopRoom" andParameter:setadmin success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        if (code == 0) {
            [MBProgressHUD showError:msg];
            [self.delegate superAdmin:@"1"];
            
        }
        [self closebtnClick];

    } fail:^{
        
    }];
}
-(void)adminLIst{
    [self.delegate adminList];
    [self closebtnClick];

}
-(void)setAdmin{
    NSDictionary *setadmin = @{
                               @"liveuid":liveUid,
                               @"touid":toUid,
                               };
    [YBToolClass postNetworkWithUrl:@"Live.setAdmin" andParameter:setadmin success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        if (code == 0) {
            NSString *isadmin = [NSString stringWithFormat:@"%@",[[info firstObject] valueForKey:@"isadmin"]];
            [self.delegate setAdminSuccess:isadmin andName:userName andID:toUid];
        }
        [self closebtnClick];

    } fail:^{
        
    }];
    
}
//踢人
-(void)kickuser{
    
    NSDictionary *kickuser = @{
                               @"liveuid":liveUid,
                               @"touid":toUid,
                               };
    [YBToolClass postNetworkWithUrl:@"Live.kicking" andParameter:kickuser success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        if (code == 0) {
            if ([self.delegate respondsToSelector:@selector(socketkickuser:andID:)]) {
                [self.delegate socketkickuser:userName andID:toUid];
            }
            [self closebtnClick];

        }else{
            [MBProgressHUD showError:msg];
        }
    } fail:^{
        
    }];
}
//禁言
-(void)jinyan:(NSString *)type{
    //  User.setShutUp
    
    NSDictionary *shutup = @{
                             @"liveuid":liveUid,
                             @"touid":toUid,
                             @"type":type,
                             @"stream":[type intValue] == 0 ? @"0":_stream
                             };
    
    [YBToolClass postNetworkWithUrl:@"Live.setShutUp" andParameter:shutup success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        if (code == 0) {
            if ([self.delegate respondsToSelector:@selector(socketkickuser:andID:)]) {
                [self.delegate socketShutUp:userName andID:toUid andType:type];
            }
            [self closebtnClick];

        }
        else{
            [MBProgressHUD showError:msg];
        }
    } fail:^{
        
    }];
    
}

#pragma mark ============添加印象=============
- (void)addImpressBtnClick{
    [self.delegate setLabel:toUid];
    [self closebtnClick];
}
#pragma mark ============底部按钮点击=============
- (void)bottomButtonClick:(UIButton *)sender{
    if (sender == attionButton) {
        //关注
        [self forceBtnClick];
    }
    if (sender == msgButton) {
        // 私信
        [self messageBtnClick];
        [self closebtnClick];
    }
    if (sender == homeButton) {
        //主页
        [self homeBtnClick];
        [self closebtnClick];

    }
    if (sender == atButton) {
        //@ta
        [self atPeopleClick:userName];
        [self closebtnClick];

    }
}
//设置取消关注
-(void)forceBtnClick{
    
    // User.setAttentionAnchor
    NSDictionary *attent = @{
                             @"touid":toUid
                             };
    [YBToolClass postNetworkWithUrl:@"User.setAttent" andParameter:attent success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        if (code == 0) {
            NSDictionary *subdic = [info firstObject];
            if ([toUid isEqualToString:liveUid]) {
                [[NSNotificationCenter defaultCenter] postNotificationName:@"reloadLiveplayAttion" object:subdic];
            }
            NSString *isattention = [NSString stringWithFormat:@"%@",[subdic valueForKey:@"isattent"]];
            //判断关注
            if ([isattention isEqual:@"0"]) {
                [attionButton setTitle:[NSString stringWithFormat:@" %@",YZMsg(@"关注")] forState:UIControlStateNormal];
                [attionButton setTitleColor:normalColors forState:UIControlStateNormal];
            }
            else{
                [attionButton setTitle:[NSString stringWithFormat:@" %@",YZMsg(@"已关注")] forState:UIControlStateNormal];
                [attionButton setTitleColor:[UIColor lightGrayColor] forState:UIControlStateNormal];
            }
            
            //            [self.upmessageDelegate doUpMessageGuanZhu];
        }
    } fail:^{
        
    }];
}
-(void)homeBtnClick{
    [self.delegate pushZhuYe:toUid];
}

-(void)atPeopleClick:(NSString *)nameStr{
    [self.delegate sendAtMsgClick:nameStr];
}
-(void)messageBtnClick{
    if ([attionButton.titleLabel.text isEqual:[NSString stringWithFormat:@" %@",YZMsg(@"关注")]]) {
        [self.delegate siXin:avatar_str andName:userName andID:toUid andIsatt:@"0"];
    }else{
        [self.delegate siXin:avatar_str andName:userName andID:toUid andIsatt:@"1"];
    }
    
}

@end
