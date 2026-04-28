//
//  dynamicFrontView.m
//  YBPlaying
//
//  Created by IOS1 on 2019/11/2.
//  Copyright © 2019 IOS1. All rights reserved.
//

#import "dynamicFrontView.h"
//#import "PlaceOrderViewController.h"
#import "commentview.h"
//#import "SkillViewController.h"
//#import "PersonMsgViewController.h"

@interface dynamicFrontView(){
    UIButton *attionBtn;
    UIImageView *zanImgView;
    UIButton *zanBtn;
    UILabel *zanNumL;
    UIButton *commentBtn;
    UILabel *commnetNumL;
    UIButton *skillBtn;
}
@property (nonatomic,strong) userCenterDTModel *model;
@property (nonatomic,strong) commentview *comment;

@end
@implementation dynamicFrontView

-(instancetype)initWithFrame:(CGRect)frame andDynamicModel:(userCenterDTModel *)model{
    self = [super initWithFrame:frame];
    _model = model;
    if (self) {
        [self creatUI];
    }
    return self;
}
- (void)creatUI{
    CGFloat maxBottomSpeace = (22.0 + ShowDiff);
//    if (![_model.skillid isEqual:@"0"]) {
//        UIButton *skillView = [UIButton buttonWithType:0];
//        skillView.layer.cornerRadius = 9;
//        skillView.backgroundColor = [color32 colorWithAlphaComponent:0.8];
//        [skillView addTarget:self action:@selector(doGoSkillOrder) forControlEvents:UIControlEventTouchUpInside];
//        [self addSubview:skillView];
//        [skillView mas_makeConstraints:^(MASConstraintMaker *make) {
//            make.left.equalTo(self).offset(15);
//            make.bottom.equalTo(self).offset(-maxBottomSpeace);
//            make.height.mas_equalTo(18);
//        }];
//        UIImageView *skillImgV = [[UIImageView alloc]init];
//        skillImgV.layer.cornerRadius = 7;
//        skillImgV.layer.masksToBounds = YES;
//        [skillImgV sd_setImageWithURL:[NSURL URLWithString:_model.skillThumb]];
//        [skillView addSubview:skillImgV];
//        [skillImgV mas_makeConstraints:^(MASConstraintMaker *make) {
//            make.centerY.equalTo(skillView);
//            make.left.equalTo(skillView).offset(2);
//            make.width.height.mas_equalTo(14);
//        }];
//        UILabel *skillNameLabel = [[UILabel alloc]init];
//        skillNameLabel.font = [UIFont boldSystemFontOfSize:11];
//        skillNameLabel.text = _model.age;
//        skillNameLabel.textColor = [UIColor whiteColor];
//        skillNameLabel.text = [NSString stringWithFormat:@"%@  %@%@/%@",_model.skillName,_model.skillCoin,[common name_coin],_model.skillMethod];
//        [skillView addSubview:skillNameLabel];
//        [skillNameLabel mas_makeConstraints:^(MASConstraintMaker *make) {
//            make.centerY.equalTo(skillView);
//            make.right.equalTo(skillView).offset(-7);
//            make.left.equalTo(skillImgV.mas_right).offset(5);
//
//        }];
//       maxBottomSpeace = (22.0 + ShowDiff + 18 + 15);
//    }
    UILabel *contentLabel = [[UILabel alloc]init];
    contentLabel.text = _model.content;
    contentLabel.font = SYS_Font(14);
    contentLabel.textColor = [UIColor whiteColor];
    contentLabel.numberOfLines = 0;
    [self addSubview:contentLabel];
    [contentLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self).offset(15);
        make.bottom.equalTo(self).offset(-maxBottomSpeace);
        make.width.equalTo(self).multipliedBy(0.64);
    }];
    
    
    UIButton *smallIcon = [UIButton buttonWithType:0];
    smallIcon.layer.cornerRadius = 5;
    smallIcon.layer.masksToBounds = YES;
    smallIcon.imageView.contentMode = UIViewContentModeScaleAspectFill;
    smallIcon.imageView.clipsToBounds = YES;
    [smallIcon sd_setImageWithURL:[NSURL URLWithString:_model.avatar] forState:0];
    [smallIcon addTarget:self action:@selector(goUserCenter) forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:smallIcon];
    [smallIcon mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(contentLabel);
        make.bottom.equalTo(contentLabel.mas_top).offset(-15);
        make.width.height.mas_equalTo(40);
    }];
    UILabel *nameL = [[UILabel alloc]init];
    nameL.font = [UIFont boldSystemFontOfSize:15];
    nameL.text = _model.user_nickname;
    nameL.textColor = [UIColor whiteColor];
    [self addSubview:nameL];
    [nameL mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(smallIcon).offset(2);
        make.left.equalTo(smallIcon.mas_right).offset(10);
        make.width.mas_lessThanOrEqualTo(_window_width/2);
    }];

    UIView *sexView = [[UIView alloc]init];
    sexView.layer.cornerRadius = 6.5;
    [self addSubview:sexView];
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
    if (_model.addr.length > 0) {
        UILabel *cityLabel = [[UILabel alloc]init];
        cityLabel.backgroundColor = [color32 colorWithAlphaComponent:0.8];
        cityLabel.font = SYS_Font(9);
        cityLabel.text = [NSString stringWithFormat:@"  %@  ",_model.addr];
        cityLabel.layer.cornerRadius = 6.5;
        cityLabel.layer.masksToBounds = YES;
        cityLabel.textColor = [UIColor whiteColor];
        [self addSubview:cityLabel];
        [cityLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerY.equalTo(sexView);
            make.height.mas_equalTo(13);
            make.left.equalTo(sexView.mas_right).offset(5);
        }];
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
        attionBtn.layer.cornerRadius = 10.0;
        attionBtn.layer.masksToBounds = YES;
        attionBtn.imageView.contentMode = UIViewContentModeScaleAspectFill;
        attionBtn.titleLabel.font = SYS_Font(11);
        [self addSubview:attionBtn];
        [attionBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(nameL.mas_right).offset(8);
            make.centerY.equalTo(nameL);
            make.width.mas_equalTo(48);
            make.height.mas_equalTo(20);
        }];
        if ([_model.isattent isEqual:@"1"]) {
            attionBtn.selected  = NO;
        }else{
            attionBtn.selected  = YES;
            
        }
    }

    NSArray *array = @[@"评论",@"点赞"];
//    if ([_model.skillid isEqual:@"0"]) {
//        array = @[@"评论",@"点赞"];
//    }
    for (int i = 0; i < array.count; i ++) {
        UIButton *btn = [UIButton buttonWithType:0];
        [btn addTarget:self action:@selector(btnClick:) forControlEvents:UIControlEventTouchUpInside];
        [self addSubview:btn];
        [btn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.right.equalTo(self).offset(-2);
            make.width.height.mas_equalTo(50);
            make.bottom.equalTo(self).offset(-(28+ShowDiff + i * 70));
        }];
        UIImageView *imgV = [[UIImageView alloc]init];
        [btn addSubview:imgV];
        [imgV mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.centerX.equalTo(btn);
            make.width.height.mas_equalTo(30);
        }];
        UILabel *label = [[UILabel alloc]init];
        label.font = [UIFont boldSystemFontOfSize:13];
        label.text = @"0";
        label.textColor = [UIColor whiteColor];
        [btn addSubview:label];
        [label mas_makeConstraints:^(MASConstraintMaker *make) {
            make.bottom.equalTo(btn);
            make.centerX.equalTo(btn);
        }];
//        if ([array[i] isEqual:@"技能"]) {
//            skillBtn = btn;
//            label.hidden = YES;
//            imgV.layer.cornerRadius = 15;
//            imgV.layer.masksToBounds = YES;
//            [imgV sd_setImageWithURL:[NSURL URLWithString:_model.skillThumb]];
//        }else
        if ([array[i] isEqual:@"点赞"]){
            label.text = _model.likes;
            zanBtn = btn;
            zanImgView = imgV;
            [self setZanimage];
            zanNumL = label;
        }else{
            label.text = _model.comments;
            commentBtn = btn;
            imgV.image = [UIImage imageNamed:@"front_评论"];
            commnetNumL = label;
        }
    }
}
- (void)attionBtnClick{
    [MBProgressHUD showMessage:@""];
    [YBToolClass postNetworkWithUrl:@"User.SetAttent" andParameter:@{@"touid":_model.userID} success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        [MBProgressHUD hideHUD];
        if (code == 0) {
            attionBtn.selected = !attionBtn.selected;
            _model.isattent = minstr([[info firstObject] valueForKey:@"isattent"]);
        }
        [MBProgressHUD showError:msg];
    } fail:^{
        [MBProgressHUD hideHUD];
    }];
    
}
- (void)btnClick:(UIButton *)sender{
    if (sender == skillBtn) {
//        [self doGoSkillOrder];
    }else if (sender == commentBtn){
        [self doCommentView];
    }else{
        sender.userInteractionEnabled = NO;
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            sender.userInteractionEnabled = YES;
        });
        [self dolike];
    }
}
- (void)doCommentView{
    YBWeakSelf;
    if (!_comment) {
        _comment = [[commentview alloc]initWithFrame:CGRectMake(0,_window_height, _window_width, _window_height) hide:^(NSString *type) {
            [UIView animateWithDuration:0.3 animations:^{
                weakSelf.comment.frame = CGRectMake(0, _window_height, _window_width, _window_height);
            } ];
        } andvideoid:_model.dyID andhostid:_model.userID count:[_model.comments intValue] talkCount:^(id type) {
            dispatch_async(dispatch_get_main_queue(), ^{
                _model.comments = type;
                commnetNumL.text = _model.comments;
            });
        } detail:^(id type) {
            
        } youke:^(id type) {
            
        } andFrom:@""];
        
        [self addSubview:_comment];
    }
    
    [_comment getNewCount:[_model.comments intValue]];
    [UIView animateWithDuration:0.3 animations:^{
        _comment.frame = CGRectMake(0,0,_window_width, _window_height);
    }];

}
- (void)dolike{
    NSDictionary *dic = @{@"uid":[Config getOwnID],@"dynamicid":_model.dyID};
    NSString *sign = [YBToolClass sortString:dic];
    [YBToolClass postNetworkWithUrl:@"Dynamic.addLike" andParameter:@{@"did":_model.dyID,@"sign":sign} success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        if (code == 0) {
            NSDictionary *infoDic = [info firstObject];
            _model.islike = minstr([infoDic valueForKey:@"islike"]);
            _model.likes = minstr([infoDic valueForKey:@"likes"]);
            if ([_model.islike isEqual:@"0"]) {
                [self setZanimage];
            }else{
                [self showZanAnimations];
            }
        }else{
            [MBProgressHUD showError:msg];
        }
    } fail:^{
        
    }];
}
- (void)setZanimage{
    if ([_model.islike isEqual:@"1"]) {
        zanImgView.image = [UIImage imageNamed:@"front_点赞_sel"];
    }else{
        zanImgView.image = [UIImage imageNamed:@"front_点赞"];
    }

}
- (void)showZanAnimations{
    NSArray *array = @[[UIImage imageNamed:@"zan_animation1"],[UIImage imageNamed:@"zan_animation2"],[UIImage imageNamed:@"zan_animation3"],[UIImage imageNamed:@"zan_animation4"],[UIImage imageNamed:@"zan_animation5"]];
    zanImgView.animationImages = array;
    zanImgView.animationDuration = 0.8;
    zanImgView.animationRepeatCount = 1;
    [zanImgView startAnimating];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.8 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [zanImgView stopAnimating];
        [self setZanimage];
    });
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

@end
