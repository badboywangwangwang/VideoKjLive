//
//  ShowDetailVC.m
//  live1v1
//
//  Created by ybRRR on 2019/8/2.
//  Copyright © 2019 IOS1. All rights reserved.
//

#import "ShowDetailVC.h"
#import "JPVideoPlayerKit.h"

@interface ShowDetailVC ()
{
    UIImageView *playVideoImg;
    BOOL isPause;
    UIImageView *_pauseIV;
}
@end

@implementation ShowDetailVC

-(void)viewWillDisappear:(BOOL)animated
{
    [super viewWillDisappear:YES];
    [playVideoImg jp_stopPlay];
    playVideoImg = nil;

}
-(void)hideSelf{
    isPause = !isPause;
    if (isPause) {
        [playVideoImg jp_pause];
        _pauseIV.hidden = NO;
    }else{
        [playVideoImg jp_resume];
        _pauseIV.hidden = YES;

    }
}
-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:YES];
    [self createPlay];
}
- (void)viewDidLoad {
    
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor blackColor];
    self.navigationController.navigationBar.hidden = YES;

}
-(void)createPlay{
    isPause = NO;
       UITapGestureRecognizer *hideTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(hideSelf)];
       [self.view addGestureRecognizer:hideTap];
       UIButton *returnBtn = [UIButton buttonWithType:0];
       returnBtn.frame = CGRectMake(12, 22+statusbarHeight, 40, 40);
       [returnBtn setImage:[UIImage imageNamed:@"personBack"] forState:0];
       [returnBtn addTarget:self action:@selector(returnBtnClick) forControlEvents:UIControlEventTouchUpInside];
       
       playVideoImg = [[UIImageView alloc]init];
       playVideoImg.frame = CGRectMake(0, 0, _window_width, _window_height);
       [self.view addSubview:playVideoImg];
       [self.view sendSubviewToBack:playVideoImg];
       [self.view addSubview:returnBtn];

    [playVideoImg jp_playVideoMuteWithURL:[NSURL URLWithString:self.videoPath]
                                  bufferingIndicator:[UIView new]
                                        progressView:[UIView new]
                                       configuration:^(UIView *view, JPVideoPlayerModel *playerModel) {
                                           view.jp_muted = NO;
                                           view.jp_videoPlayerView.backgroundColor = [UIColor clearColor];
                                               playerModel.playerLayer.videoGravity = AVLayerVideoGravityResizeAspect;
                                               playVideoImg.contentMode = UIViewContentModeScaleAspectFit;
                                       }];

       _pauseIV = [[UIImageView alloc]init];
       _pauseIV.image = [UIImage imageNamed:@"ask_play"];//publish_video_play
       [self.view addSubview:_pauseIV];
       [_pauseIV mas_makeConstraints:^(MASConstraintMaker *make) {
           make.width.height.equalTo(@50);
           make.centerX.centerY.equalTo(self.view);
       }];
       _pauseIV.hidden = YES;
}
-(void)returnBtnClick{
    [[MXBADelegate sharedAppDelegate]popViewController:YES];

}
-(void)deleteClick{
    UIAlertController *alertContro = [UIAlertController alertControllerWithTitle:nil message:@"要删除此视频吗？" preferredStyle:UIAlertControllerStyleActionSheet];
    UIAlertAction *cancleAction = [UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
    }];
    [alertContro addAction:cancleAction];
    UIAlertAction *sureAction = [UIAlertAction actionWithTitle:@"删除" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        
        if (self.deleteEvent) {
            self.deleteEvent(@"视频");

        }
        [[MXBADelegate sharedAppDelegate]popViewController:YES];
    }];
    [sureAction setValue:[UIColor redColor] forKey:@"_titleTextColor"];
    [alertContro addAction:sureAction];
    [self presentViewController:alertContro animated:YES completion:nil];

}

@end
