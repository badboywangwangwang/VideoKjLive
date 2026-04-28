//
//  VideoDynamicViewController.m
//  YBPlaying
//
//  Created by IOS1 on 2019/11/2.
//  Copyright © 2019 IOS1. All rights reserved.
//

#import "VideoDynamicViewController.h"
#import "JPVideoPlayerKit.h"
#import "dynamicFrontView.h"

@interface VideoDynamicViewController ()
@property (nonatomic,strong) UIImageView *playBackImgView;
@property (nonatomic,strong) dynamicFrontView *frontView;

@end

@implementation VideoDynamicViewController
-(UIImageView *)playBackImgView{
    if (!_playBackImgView) {
        _playBackImgView = [[UIImageView alloc]initWithFrame:self.view.frame];
        _playBackImgView.contentMode = UIViewContentModeScaleAspectFit;
        if (_thumbImage) {
            _playBackImgView.image = _thumbImage;
        }else{
            [_playBackImgView sd_setImageWithURL:[NSURL URLWithString:_model.video_t]];
        }
    }
    return _playBackImgView;
}
- (dynamicFrontView *)frontView{
    if (!_frontView) {
        _frontView = [[dynamicFrontView alloc]initWithFrame:CGRectMake(0, 0, _window_width, _window_height) andDynamicModel:_model];
    }
    return _frontView;
}
- (void)creatNavi{
    UIButton *backBtn = [UIButton buttonWithType:0];
    backBtn.frame = CGRectMake(0, 24+statusbarHeight, 40, 40);
    [backBtn setImage:[UIImage imageNamed:@"personBack"] forState:0];
    [backBtn addTarget:self action:@selector(doReturn) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:backBtn];
    UIButton * moreBtn = [UIButton buttonWithType:0];
    [moreBtn addTarget:self action:@selector(moreBtnClick) forControlEvents:UIControlEventTouchUpInside];
    [moreBtn setBackgroundImage:[UIImage imageNamed:@"三点白"] forState:0];
    
    [self.view addSubview:moreBtn];
    [moreBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(self.view).offset(-10);
        make.centerY.equalTo(backBtn);
        make.width.mas_equalTo(20);
        make.height.mas_equalTo(20);
    }];
    
}
- (void)doReturn{
    if (self.block) {
        self.block(0);
    }
    [_playBackImgView jp_stopPlay];
    [self.navigationController popViewControllerAnimated:YES];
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

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.view.backgroundColor = [UIColor whiteColor];
    [self.view addSubview:self.playBackImgView];
    [self.view addSubview:self.frontView];
    [self creatNavi];
    [_playBackImgView jp_playVideoWithURL:[NSURL URLWithString:_model.video] bufferingIndicator:[UIView new] controlView:[UIView new] progressView:[UIView new] configuration:^(UIView * _Nonnull view, JPVideoPlayerModel * _Nonnull playerModel) {
//        view.jp_muted = NO;
//        view.jp_videoPlayerView.backgroundColor = [UIColor clearColor];
//        if (_coverImage.size.width > 0 && (_coverImage.size.width >= _coverImage.size.height)) {
//            playerModel.playerLayer.videoGravity = AVLayerVideoGravityResizeAspect;
//        }else{
//            playerModel.playerLayer.videoGravity = AVLayerVideoGravityResizeAspectFill;
//        }
//        _playImgView.image = [UIImage new];
    }];
}
- (void)dealloc{
    [_playBackImgView jp_stopPlay];
}
- (void)viewWillAppear:(BOOL)animated{
    [_playBackImgView jp_resume];
}
- (void)viewDidDisappear:(BOOL)animated{
    [_playBackImgView jp_pause];
}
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
