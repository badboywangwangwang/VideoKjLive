//
//  audioShowView.m
//  YBPlaying
//
//  Created by IOS1 on 2019/10/30.
//  Copyright © 2019 IOS1. All rights reserved.
//

#import "audioShowView.h"
#import <YYWebImage/YYWebImage.h>
@interface audioShowView ()
@property (nonatomic,strong) AVPlayer *voicePlayer;
//监听播放起状态的监听者
@property (nonatomic ,strong) id playbackTimeObserver;
@property (strong, nonatomic)  YYAnimatedImageView *animationView;
@property(nonatomic,strong)UIImageView *vioceImgNormal;
@property(nonatomic,strong)NSURL *audioPathUrl;//音频路径
@property(nonatomic,assign)int voicetime;//音频路径
@property(nonatomic,strong)UILabel *voiceTimeLb;//时间显示label
@end
@implementation audioShowView

- (instancetype)initWithFrame:(CGRect)frame andAudioPath:(NSURL *)url andAudioTimeCount:(int)count{
    self = [super initWithFrame:frame];
    _audioPathUrl = url;
    _voicetime = count;
    _isPlaying = NO;
    [[NSNotificationCenter defaultCenter]addObserver:self selector:@selector(voicePause:) name:VOICEPAUSE object:nil];
    if (self) {
        [self creatUI];
    }
    return self;
}
- (void)creatUI{
    UIButton *btn = [UIButton buttonWithType:0];
    btn.frame = CGRectMake(0, 0, 180, 36);
    [btn setBackgroundColor:normalColors];
    btn.layer.cornerRadius = 18;
    btn.layer.masksToBounds = YES;
    [btn addTarget:self action:@selector(clickAudioPlayButton:) forControlEvents:UIControlEventTouchUpInside];
    btn.selected = NO;
    [self addSubview:btn];
    _animationView = [[YYAnimatedImageView alloc]init];
    _animationView.frame = CGRectMake(15, 9, 116, 18);
    NSURL *url = [[NSBundle mainBundle] URLForResource:@"trendslistaudeo" withExtension:@"gif"];
    _animationView.yy_imageURL = url;
    _animationView.hidden = YES;
    [btn addSubview:_animationView];

    
    _vioceImgNormal = [[UIImageView alloc]init];
    _vioceImgNormal.image =[UIImage imageNamed:@"icon_voice_play_1"];
    [btn addSubview:_vioceImgNormal];
    _vioceImgNormal.frame = CGRectMake(15, 9, 116, 18);

    _voiceTimeLb = [[UILabel alloc]init];
    _voiceTimeLb.textColor =[UIColor whiteColor];
    _voiceTimeLb.font = [UIFont systemFontOfSize:10];
    _voiceTimeLb.text = [NSString stringWithFormat:@"%ds",_voicetime];
    [btn addSubview:_voiceTimeLb];
    [_voiceTimeLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(btn.mas_centerY);
        make.right.equalTo(btn.mas_right).offset(-16);
    }];

}
- (void)clickAudioPlayButton:(UIButton *)sender{
    sender.userInteractionEnabled = NO;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        sender.userInteractionEnabled = YES;
    });
    if (sender.selected == NO) {
        int floattotal = self.voicetime;

        if (_voicePlayer) {
            [[NSNotificationCenter defaultCenter] removeObserver:self name:AVPlayerItemDidPlayToEndTimeNotification object:_voicePlayer.currentItem];
            [_voicePlayer removeTimeObserver:self.playbackTimeObserver];
            [_voicePlayer removeObserver:self forKeyPath:@"status"];
            [_voicePlayer pause];
            _voicePlayer = nil;
        }else{
        }
        NSMutableDictionary * headers = [NSMutableDictionary dictionary];
        [headers setObject:h5url forKey:@"referer"];
        AVURLAsset *urlAsset =  [AVURLAsset URLAssetWithURL:_audioPathUrl options:@{@"AVURLAssetHTTPHeaderFieldsKey" : headers}];
//        AVPlayerItem * songItem = [[AVPlayerItem alloc]initWithURL:_audioPathUrl];
         AVPlayerItem * songItem =   [AVPlayerItem playerItemWithAsset:urlAsset];
        _voicePlayer = [[AVPlayer alloc]initWithPlayerItem:songItem];
        [_voicePlayer addObserver:self forKeyPath:@"status" options:NSKeyValueObservingOptionNew | NSKeyValueObservingOptionOld context:nil];
        //        _voicePlayer.automaticallyWaitsToMinimizeStalling = NO;
        AVAudioSession *session = [AVAudioSession sharedInstance];
        [session setCategory:AVAudioSessionCategoryAmbient error:nil];
        YBWeakSelf;
        _playbackTimeObserver = [_voicePlayer addPeriodicTimeObserverForInterval:CMTimeMake(1, NSEC_PER_SEC) queue:dispatch_get_main_queue() usingBlock:^(CMTime time) {
            //当前播放的时间
            CGFloat floatcurrent = CMTimeGetSeconds(time);
            DLog(@"floatcurrent = %.1f",floatcurrent);
            //总时间
            weakSelf.voiceTimeLb.text =[NSString stringWithFormat:@"%.0fs",(floattotal-floatcurrent) > 0 ? (floattotal-floatcurrent) : 0];
            
        }];
        
        [_voicePlayer play];
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(playFinished:) name:AVPlayerItemDidPlayToEndTimeNotification object:_voicePlayer.currentItem];
        sender.selected = YES;
    }else{
        _vioceImgNormal.hidden = NO;
        
        _animationView.hidden = YES;
        if (_voicePlayer) {
            [_voicePlayer pause];
        }
        sender.selected = NO;

    }
}
- (void)playFinished:(NSNotification *)not{
    
    _isPlaying = NO;
    [[NSNotificationCenter defaultCenter] removeObserver:self name:AVPlayerItemDidPlayToEndTimeNotification object:_voicePlayer.currentItem];
    [_voicePlayer removeTimeObserver:self.playbackTimeObserver];
    [_voicePlayer removeObserver:self forKeyPath:@"status"];
    [_voicePlayer pause];
    _voicePlayer = nil;
    
    _animationView.hidden = YES;
    _voiceTimeLb.text = [NSString stringWithFormat:@"%ds",self.voicetime];
    _vioceImgNormal.hidden = NO;
    
}
- (void)appDidEnterBackground:(NSNotification *)not{
    if (_voicePlayer) {
        [_voicePlayer pause];
        [self playFinished:not];
    }
    
}

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change context:(void *)context{
    if ([keyPath isEqualToString:@"status"]) {
        AVPlayerStatus status = [[change objectForKey:NSKeyValueChangeNewKey] integerValue];
        switch (status)
        {
                /* Indicates that the status of the player is not yet known because
                 it has not tried to load new media resources for playback */
            case AVPlayerStatusUnknown:
            {
                DLog(@"----播放失败----------");
                [MBProgressHUD showError:@"播放失败"];
                _isPlaying = NO;
                
            }
                break;
                
            case AVPlayerStatusReadyToPlay:
            {
                DLog(@"----播放----------");
                
                _isPlaying = YES;
                _vioceImgNormal.hidden = YES;
                _animationView.hidden = NO;
                
                
            }
                break;
                
            case AVPlayerStatusFailed:
            {
                [MBProgressHUD showError:@"播放失败"];
                _isPlaying = NO;
                
            }
                break;
        }
        
    }
    
}
-(void)dealloc{
    [self resetPlayer];
}
- (void)resetPlayer{
    if (_voicePlayer) {
        [[NSNotificationCenter defaultCenter] removeObserver:self name:AVPlayerItemDidPlayToEndTimeNotification object:_voicePlayer.currentItem];
        [_voicePlayer removeTimeObserver:self.playbackTimeObserver];
        [_voicePlayer removeObserver:self forKeyPath:@"status"];
        [_voicePlayer pause];
        _voicePlayer = nil;
    }

}

-(void)voicePause:(NSNotification *)not{
    if (_isPlaying) {
        if (_voicePlayer) {
            [_voicePlayer pause];
            [self playFinished:not];
        }

    }
}
@end
