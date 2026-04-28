//
//  VideoBigViewController.m
//  YBPlaying
//
//  Created by IOS1 on 2019/10/30.
//  Copyright © 2019 IOS1. All rights reserved.
//

#import "VideoBigViewController.h"
#import "JPVideoPlayerKit.h"

@interface VideoBigViewController (){
    UIView *naviView;
    UIButton *bottomBtn;
}
@property (nonatomic,strong) UIImageView *playImgView;

@end

@implementation VideoBigViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.view.backgroundColor = [UIColor blackColor];
    _playImgView = [[UIImageView alloc]initWithFrame:CGRectMake(0, 0, _window_width, _window_height)];
    _playImgView.backgroundColor = [UIColor blackColor];
    _playImgView.image = _coverImage;
    _playImgView.contentMode = UIViewContentModeScaleAspectFit;
    [self.view addSubview:_playImgView];
    [self.view sendSubviewToBack:_playImgView];
    [_playImgView jp_playVideoWithURL:[NSURL fileURLWithPath:_videoPath] bufferingIndicator:[UIView new] controlView:[UIView new] progressView:[UIView new] configuration:^(UIView * _Nonnull view, JPVideoPlayerModel * _Nonnull playerModel) {
        view.jp_muted = NO;
        view.jp_videoPlayerView.backgroundColor = [UIColor clearColor];
        if (_coverImage.size.width > 0 && (_coverImage.size.width >= _coverImage.size.height)) {
            playerModel.playerLayer.videoGravity = AVLayerVideoGravityResizeAspect;
        }else{
            playerModel.playerLayer.videoGravity = AVLayerVideoGravityResizeAspectFill;
        }
        _playImgView.image = [UIImage new];
    }];
    [self creatView];
}
- (void)creatView{
    naviView = [[UIView alloc]initWithFrame:CGRectMake(0, 0, _window_width, 64+statusbarHeight)];
    naviView.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:0.5];
    [self.view addSubview:naviView];
     UIButton *returnBtn = [UIButton buttonWithType:0];
    returnBtn.frame = CGRectMake(0, 24+statusbarHeight, 40, 40);
    [returnBtn setImage:[UIImage imageNamed:@"navi_backImg"] forState:0];
    [returnBtn addTarget:self action:@selector(doReturn) forControlEvents:UIControlEventTouchUpInside];
    returnBtn.titleLabel.font = SYS_Font(15);
    [returnBtn setTitleColor:color32 forState:0];
    [naviView addSubview:returnBtn];
        
    UILabel *titleL = [[UILabel alloc]init];
    titleL.font = SYS_Font(15);
    titleL.textColor = [UIColor whiteColor];
    titleL.text = @"预览";
    [naviView addSubview:titleL];
    [titleL mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(naviView);
        make.top.equalTo(naviView).offset(34+statusbarHeight);
        make.height.mas_equalTo(20);
    }];

    bottomBtn = [UIButton buttonWithType:0];
    bottomBtn.frame = CGRectMake(0, _window_height-50, _window_width, 50);
    [bottomBtn setTitle:@"删除" forState:0];
    bottomBtn.titleLabel.font = SYS_Font(14);
    [bottomBtn setBackgroundColor:[[UIColor blackColor] colorWithAlphaComponent:0.5]];
    [bottomBtn addTarget:self action:@selector(doDelete) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:bottomBtn];
}
- (void)doReturn{
    [_playImgView jp_stopPlay];
    [self.navigationController popViewControllerAnimated:YES];
}
- (void)doDelete{
    if (self.block) {
        self.block();
    }
    [self doReturn];
}
- (void)dealloc{
    [_playImgView jp_stopPlay];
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
