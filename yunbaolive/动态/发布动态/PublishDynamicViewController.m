//
//  PublishDynamicViewController.m
//  YBPlaying
//
//  Created by IOS1 on 2019/10/29.
//  Copyright © 2019 IOS1. All rights reserved.
//

#import "PublishDynamicViewController.h"
#import "MyTextView.h"
#import "TZImagePickerController.h"
#import "YBImageView.h"
#import "VideoBigViewController.h"
#import "PublishLocationViewController.h"
#import "SoundRecordView.h"
#import "XHSoundRecorder.h"
#import "audioShowView.h"
#import <Qiniu/QiniuSDK.h>
#import "PublishSkillViewController.h"

@interface PublishDynamicViewController ()<UITextViewDelegate,TZImagePickerControllerDelegate>{
    MyTextView *contenttextT;
    UILabel *wordNumLabel;
    UIScrollView *bottomScrollView;
    UIView *typeBtnView;
    UIView *bottomView;
    //
    UIView *imageShowView;
    NSMutableArray *imageArray;
    NSString *picThumbsStr;

    //
    UIView *videoShowView;
    NSString *videoPath;
    UIImage *videoCoverImage;
    NSString *videoCorverStr;
    NSString *videoHerfStr;

    //
    UIView *audioSelectView;
    audioShowView *audioPlayView;
    NSString *voiceUrlStr;

    //
    UILabel *adressNameL;
    UIImageView *adressImgV;
    NSString *adressStr;
    
    UILabel *skillNameL;
    UIImageView *skillImgV;
    NSDictionary *skillInfo;

    NSString *dynamicType;


}
@property(nonatomic,strong)SoundRecordView *soundView;
@property(nonatomic,strong)NSString *audioPath;//音频路径
@property(nonatomic,assign)int voicetime;//音频时长


@end

@implementation PublishDynamicViewController
- (void)changeRightBtnState:(BOOL)isSelect{
    self.rightBtn.selected = isSelect;
    self.rightBtn.userInteractionEnabled = isSelect;
}
- (void)rightBtnClick{
    self.rightBtn.userInteractionEnabled = NO;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        self.rightBtn.userInteractionEnabled = YES;
    });
    if (imageShowView) {
        dynamicType = @"1";
    }
    if (videoShowView) {
        dynamicType = @"2";
    }
    if (audioSelectView) {
        dynamicType = @"3";
    }
    [MBProgressHUD showMessage:YZMsg(@"正在上传")];

    if ([dynamicType isEqual:@"0"]) {
        [self doUploadDynamic];
    }else{
        [YBToolClass postNetworkWithUrl:@"Video.GetQiniuToken" andParameter:nil success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
            if (code == 0) {
                NSDictionary *dic = [info firstObject];
                if ([dynamicType isEqual:@"1"]) {
//                    [self updateQiNiuWithPic:[YBToolClass decrypt:minstr([dic valueForKey:@"token"])]];
                    [self updateQiNiuWithPic:minstr([dic valueForKey:@"token"])];

                }
                if ([dynamicType isEqual:@"2"]) {
                    [self updateQiNiuWithVideo:minstr([dic valueForKey:@"token"])];
                }
                if ([dynamicType isEqual:@"3"]) {
                    [self updateQiNiuWithAudio:minstr([dic valueForKey:@"token"])];
                }

            }else{
                [MBProgressHUD hideHUD];
                [MBProgressHUD showError:msg];
            }
        } fail:^{
            [MBProgressHUD hideHUD];
        }];

    }

}
#pragma mark -- 上传图片到七牛

- (void)updateQiNiuWithPic:(NSString *)token{
    YBWeakSelf;
    QNConfiguration *config = [QNConfiguration build:^(QNConfigurationBuilder *builder) {
        builder.zone = [QNFixedZone zone2];
    }];
    QNUploadOption *option = [[QNUploadOption alloc]initWithMime:nil progressHandler:^(NSString *key, float percent) {
        
    } params:nil checkCrc:NO cancellationSignal:nil];
    QNUploadManager *upManager = [[QNUploadManager alloc] initWithConfiguration:config];
    
    NSMutableArray *imageUrlArray = [NSMutableArray array];
    picThumbsStr = @"";
    for (int i = 0; i < imageArray.count ; i ++) {
        
        UIImage *image =imageArray[i];
        NSData *imageData = UIImagePNGRepresentation(image);
        if (!imageData) {
            [MBProgressHUD hideHUD];
            [MBProgressHUD showError:YZMsg(@"图片错误")];
            return;
        }
        NSString *imageName = [PublicObj getNameBaseCurrentTime:[NSString stringWithFormat:@"_action_image%d_cover.png", i]];

        [upManager putData:imageData key:imageName token:token complete:^(QNResponseInfo *info, NSString *key, NSDictionary *resp) {
            if (info.ok) {
                //图片成功
//                NSString *imgurl = [NSString stringWithFormat:@"%@%@",[common qiniu_domain],key];
                [imageUrlArray addObject:key];
                if (imageUrlArray.count == imageArray.count) {
                    for (NSString *str in imageUrlArray) {
                        if (picThumbsStr.length == 0) {
                            picThumbsStr = str;
                        }else{
                            picThumbsStr = [NSString stringWithFormat:@"%@;%@",picThumbsStr,str];
                        }
                    }
                    [weakSelf doUploadDynamic];
                }
            }else {
                [MBProgressHUD hideHUD];
                [MBProgressHUD showError:YZMsg(@"提交失败")];
            }
        } option:option];

    }

}
#pragma mark -- 上传视频到七牛

- (void)updateQiNiuWithVideo:(NSString *)token{
    QNConfiguration *config = [QNConfiguration build:^(QNConfigurationBuilder *builder) {
        builder.zone = [QNFixedZone zone2];
    }];
    QNUploadOption *option = [[QNUploadOption alloc]initWithMime:nil progressHandler:^(NSString *key, float percent) {
        
    } params:nil checkCrc:NO cancellationSignal:nil];
    QNUploadManager *upManager = [[QNUploadManager alloc] initWithConfiguration:config];

    NSData *imageData = UIImagePNGRepresentation(videoCoverImage);
    if (!imageData) {
        [MBProgressHUD hideHUD];
        [MBProgressHUD showError:YZMsg(@"请重新选择")];
        return;
    }
    NSString *imageName = [PublicObj getNameBaseCurrentTime:@"_action_video_cover.png"];
    //传图片
    YBWeakSelf;
    [upManager putData:imageData key:imageName token:token complete:^(QNResponseInfo *info, NSString *key, NSDictionary *resp) {
        if (info.ok) {
            //图片成功
            videoCorverStr = key;
            //传视频
            NSString *videoName = [PublicObj getNameBaseCurrentTime:@"_action_video.mp4"];
            [upManager putFile:videoPath key:videoName token:token complete:^(QNResponseInfo *info, NSString *key, NSDictionary *resp) {
                if (info.ok) {
                    videoHerfStr = key;
                    [weakSelf doUploadDynamic];
                }else {
                    [MBProgressHUD hideHUD];
                    [MBProgressHUD showError:YZMsg(@"提交失败")];
                }
            } option:option];
        }
        else {
            [MBProgressHUD hideHUD];
            [MBProgressHUD showError:YZMsg(@"提交失败")];
        }
    } option:option];

}
#pragma mark -- 上传语音到七牛

- (void)updateQiNiuWithAudio:(NSString *)token{
    YBWeakSelf;
    QNConfiguration *config = [QNConfiguration build:^(QNConfigurationBuilder *builder) {
        builder.zone = [QNFixedZone zone2];
    }];
    QNUploadOption *option = [[QNUploadOption alloc]initWithMime:nil progressHandler:^(NSString *key, float percent) {
        
    } params:nil checkCrc:NO cancellationSignal:nil];
    QNUploadManager *upManager = [[QNUploadManager alloc] initWithConfiguration:config];
    //获取视频和图片
    
    NSString *voiceName = [PublicObj getNameBaseCurrentTime:@"_action_audio.m4a"];
    //传图片
    [upManager putFile:self.audioPath key:voiceName token:token complete:^(QNResponseInfo *info, NSString *key, NSDictionary *resp) {
        if (info.ok) {
            voiceUrlStr = key;
            [weakSelf doUploadDynamic];
        }else {
            [MBProgressHUD hideHUD];
            [MBProgressHUD showError:YZMsg(@"提交失败")];
        }
    } option:option];

}
#pragma mark - 发布动态开始
- (void)doUploadDynamic{
    NSMutableDictionary *mudic = @{
        @"uid":[Config getOwnID],
        @"type":dynamicType
    }.mutableCopy;
    NSString *sign = [YBToolClass dynamicSortString:mudic];
    [mudic setObject:sign forKey:@"sign"];
    [mudic setObject:@(_voicetime) forKey:@"length"];
    [mudic setObject:adressStr forKey:@"address"];
    [mudic setObject:[Config getOwnToken] forKey:@"token"];
    [mudic setObject:minstr(contenttextT.text) forKey:@"title"];
    [mudic setObject:picThumbsStr forKey:@"thumb"];
    [mudic setObject:videoHerfStr forKey:@"href"];
    [mudic setObject:videoCorverStr forKey:@"video_thumb"];
    [mudic setObject:voiceUrlStr forKey:@"voice"];
    [mudic setObject:[cityDefault getMylat] forKey:@"lat"];
    [mudic setObject:[cityDefault getMylng] forKey:@"lng"];
    [mudic setObject:[cityDefault getMyCity] forKey:@"city"];

    [YBToolClass postNetworkWithUrl:@"Dynamic.SetDynamic" andParameter:mudic success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        [MBProgressHUD hideHUD];
//        [MBProgressHUD showError:msg];
        if (code == 0) {
//            [self doReturn];
            [self uploadSuccess];
        }else{
            [MBProgressHUD showError:msg];
        }
    } fail:^{
        [MBProgressHUD hideHUD];
        [MBProgressHUD showError:@"网络断开-上传失败"];

    }];

}

-(void)uploadSuccess{
    [super doReturn];
}
-(void)doReturn{
    if (contenttextT.text.length > 0 || typeBtnView.hidden == YES || ![adressNameL.text isEqual:@"所在位置"]) {
        UIAlertController *alertControl = [UIAlertController alertControllerWithTitle:@"确定放弃当前编辑内容？" message:@"" preferredStyle:UIAlertControllerStyleAlert];
        UIAlertAction *cancleBtn = [UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:^(UIAlertAction * _Nonnull action) {
            
        }];
        UIAlertAction *sureBtn = [UIAlertAction actionWithTitle:@"确定" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
            [super doReturn];

        }];
        [sureBtn setValue:normalColors forKey:@"_titleTextColor"];
        [cancleBtn setValue:[UIColor blackColor] forKey:@"_titleTextColor"];

        [alertControl addAction:cancleBtn];
        [alertControl addAction:sureBtn];
        [self presentViewController:alertControl animated:YES completion:nil];
    }else{
        [super doReturn];
    }
}

- (void)viewDidLoad {
    [super viewDidLoad];
    
    imageArray = [NSMutableArray array];
    dynamicType = @"0";
    picThumbsStr = @"";
    videoCorverStr = @"";
    videoHerfStr = @"";
    voiceUrlStr = @"";
    skillInfo = @{};
    _voicetime = 0;
    self.titleL.text =YZMsg(@"发布约会信息");
    [self.returnBtn setImage:[UIImage new] forState:0];
    [self.returnBtn setTitle:YZMsg(@"取消") forState:0];
    self.returnBtn.titleLabel.font = [UIFont systemFontOfSize:14];
    [self.returnBtn setTitleColor:[UIColor blackColor] forState:0];
    self.rightBtn.hidden = NO;
    [self.rightBtn setTitle:YZMsg(@"发布") forState:0];
    [self.rightBtn setTitleColor:RGB_COLOR(@"#c7c7c7", 1) forState:0];
    [self.rightBtn setTitleColor:normalColors forState:UIControlStateSelected];
    self.rightBtn.userInteractionEnabled = NO;
    [self creatUI];
}
- (void)creatUI{
    contenttextT = [[MyTextView alloc] initWithFrame:CGRectMake(15, 64+statusbarHeight +5, _window_width-30, 95)];
    contenttextT.font = SYS_Font(15);
    contenttextT.placeholder = YZMsg(@"分享你的想法......");
    contenttextT.placeholderColor = RGB_COLOR(@"#b4b4b4", 1);
    contenttextT.delegate = self;
    [self.view addSubview:contenttextT];
    wordNumLabel = [[UILabel alloc]init];
    wordNumLabel.font = SYS_Font(11);
    wordNumLabel.textColor = RGB_COLOR(@"#B5B5B5", 1);
    wordNumLabel.text = @"0/200";
    [self.view addSubview:wordNumLabel];
    [wordNumLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(contenttextT);
        make.bottom.equalTo(contenttextT).offset(-4);
    }];
    bottomScrollView = [[UIScrollView alloc]initWithFrame:CGRectMake(0, contenttextT.bottom + 10, _window_width, _window_height-(contenttextT.bottom + 10 + ShowDiff))];
    [self.view addSubview:bottomScrollView];
    
    typeBtnView = [[UIView alloc]initWithFrame:CGRectMake(15, 70, _window_width-30, 20)];
    [bottomScrollView addSubview:typeBtnView];

    NSArray *array = @[@"publish_图片",@"publish_视频",@"publish_录音"];
    for (int i = 0; i < array.count; i++) {
        UIButton *btn = [UIButton buttonWithType:0];
        btn.frame = CGRectMake(i * 50, 0, 20, 20);
        [btn setImage:[UIImage imageNamed:array[i]] forState:0];
        btn.tag = 1000+i;
        [btn addTarget:self action:@selector(typeBtnClick:) forControlEvents:UIControlEventTouchUpInside];
        [typeBtnView addSubview:btn];
    }
    bottomView = [[UIView alloc]initWithFrame:CGRectMake(0, typeBtnView.bottom + 25, _window_width, 101)];
    [[YBToolClass sharedInstance] lineViewWithFrame:CGRectMake(15, 0, _window_width-30, 1) andColor:colorf0 andView:bottomView];

    bottomView.backgroundColor = [UIColor whiteColor];
    [bottomScrollView addSubview:bottomView];
    NSArray *array2 = @[@"所在位置"];
    adressStr = @"";
//    if (!_isAuth) {
//        array2 = @[@"所在位置"];
//    }
    for (int i = 0; i < array2.count; i ++) {
        UIButton *btn = [UIButton buttonWithType:0];
        btn.frame = CGRectMake(15, i*51, _window_width-30, 50);
        [btn addTarget:self action:@selector(skillAdressSelected:) forControlEvents:UIControlEventTouchUpInside];
        [bottomView addSubview:btn];
        UIImageView *imgV = [[UIImageView alloc]initWithFrame:CGRectMake(0, 17.5, 15, 15)];
        imgV.image = [UIImage imageNamed:[NSString stringWithFormat:@"publish_%@",array2[i]]];
        [btn addSubview:imgV];
        UILabel *label = [[UILabel alloc]initWithFrame:CGRectMake(imgV.right+15, 0, btn.width-50, 50)];
        label.font = SYS_Font(14);
        label.textColor = color32;
        label.text = array2[i];
        [btn addSubview:label];
        UIImageView *rightImgV = [[UIImageView alloc]initWithFrame:CGRectMake(btn.width-20, 15, 20, 20)];
        rightImgV.image = [UIImage imageNamed:@"profit_right"];
        [btn addSubview:rightImgV];

        if ([array2[i] isEqual:@"所在位置"]) {
            adressImgV = imgV;
            adressNameL = label;
            btn.tag = 2000;
        }else{
            skillImgV = imgV;
            skillNameL = label;
            btn.tag = 2001;
        }
        [[YBToolClass sharedInstance] lineViewWithFrame:CGRectMake(btn.left, btn.bottom, btn.width, 1) andColor:colorf0 andView:bottomView];
    }
}
#pragma mark - UITextViewDelegate
- (void)textViewDidChange:(UITextView*)textView {

    NSString *toBeString = textView.text;
    NSString *lang = [[[UITextInputMode activeInputModes]firstObject] primaryLanguage]; // 键盘输入模式
    if ([lang isEqualToString:@"zh-Hans"]) { // 简体中文输入，包括简体拼音，健体五笔，简体手写
        UITextRange *selectedRange = [textView markedTextRange];//获取高亮部分
        UITextPosition *position = [textView positionFromPosition:selectedRange.start offset:0];
        //没有高亮选择的字，则对已输入的文字进行字数统计和限制
        if (!position) {
            if (toBeString.length > 200) {
                textView.text = [toBeString substringToIndex:200];
                wordNumLabel.text = [NSString stringWithFormat:@"%lu/200",textView.text.length];
            }else{
                wordNumLabel.text = [NSString stringWithFormat:@"%lu/200",toBeString.length];
            }
        }else{
            //有高亮选择的字符串，则暂不对文字进行统计和限制
        }
    }else{
        // 中文输入法以外的直接对其统计限制即可，不考虑其他语种情况
        if (toBeString.length > 200) {
            textView.text = [toBeString substringToIndex:200];
            wordNumLabel.text = [NSString stringWithFormat:@"%lu/200",textView.text.length];
        }else{
            wordNumLabel.text = [NSString stringWithFormat:@"%lu/200",toBeString.length];
        }
    }
    if (textView.text.length > 0) {
        [self changeRightBtnState:YES];
    }else{
        [self changeRightBtnState:NO];
    }
}

- (void)typeBtnClick:(UIButton *)sender{
    if (sender.tag == 1000) {
        TZImagePickerController *imagePC = [[TZImagePickerController alloc]initWithMaxImagesCount:9-imageArray.count delegate:self];
        imagePC.showSelectBtn = YES;
        imagePC.allowCrop = NO;
        imagePC.allowPickingOriginalPhoto = NO;
        imagePC.oKButtonTitleColorNormal = normalColors;
        imagePC.allowTakePicture = YES;
        imagePC.allowTakeVideo = NO;
        imagePC.allowPickingVideo = NO;
        imagePC.allowPickingMultipleVideo = NO;
        imagePC.takePictureImageName = @"ybtakePicture80";

        [self presentViewController:imagePC animated:YES completion:nil];

    }else if (sender.tag == 1001){
        TZImagePickerController *imagePC = [[TZImagePickerController alloc]initWithMaxImagesCount:1 delegate:self];
        imagePC.showSelectBtn = NO;
        imagePC.allowCrop = NO;
        imagePC.allowPickingOriginalPhoto = NO;
        imagePC.oKButtonTitleColorNormal = normalColors;
        imagePC.allowPickingImage = NO;
        imagePC.allowTakePicture = NO;
        imagePC.allowTakeVideo = YES;
        imagePC.allowPickingVideo = YES;
        imagePC.allowPickingMultipleVideo = NO;
        imagePC.videoMaximumDuration = MAX_RECORD_TIME;
        imagePC.takePictureImageName = @"ybtakevideo80";

        [self presentViewController:imagePC animated:YES completion:nil];

    }else{
        YBWeakSelf;
        if (_soundView) {
            [_soundView removeFromSuperview];
            _soundView = nil;
        }
        _soundView = [[SoundRecordView alloc]initWithFrame:CGRectMake(0, 0, _window_width, _window_height)];
        _soundView.backgroundColor = RGBA(29, 29, 29, 0.3);
        _soundView.hideBlock = ^{
            [weakSelf.soundView removeFromSuperview];
            weakSelf.soundView =nil;
        };
        _soundView.recordEvent = ^(NSString * _Nonnull audioPath, int voiceTime) {
            weakSelf.audioPath = audioPath;
            weakSelf.voicetime = voiceTime;
            [weakSelf.soundView removeFromSuperview];
            weakSelf.soundView =nil;
            dispatch_async(dispatch_get_main_queue(), ^{
                [weakSelf changeAudioFrame];
                [weakSelf changeRightBtnState:YES];
            });


        };
        [self.view addSubview:_soundView];

    }
}
#pragma mark - TZImagePickerControllerDelegate
- (void)imagePickerController:(TZImagePickerController *)picker didFinishPickingVideo:(UIImage *)coverImage sourceAssets:(PHAsset *)asset {
    DLog(@"-dsddddddddd--%@\n===%@",asset,coverImage);
    
    [MBProgressHUD showMessage:@""];
    [[TZImageManager manager] getVideoOutputPathWithAsset:asset presetName:AVAssetExportPresetMediumQuality success:^(NSString *outputPath) {
        DLog(@"视频导出到本地完成,沙盒路径为:%@",outputPath);
        if (outputPath) {
            [MBProgressHUD hideHUD];
            videoPath = outputPath;
            videoCoverImage = coverImage;
            [self showVideoSelectView];
            [self changeRightBtnState:YES];

        }else{
            [MBProgressHUD hideHUD];
            [MBProgressHUD showError:@"请重新选择(iCloud视频请先在本地相册下载后上传)"];
        }

    } failure:^(NSString *errorMessage, NSError *error) {
        [MBProgressHUD hideHUD];
        [MBProgressHUD showError:errorMessage];
        DLog(@"视频导出失败:%@,error:%@",errorMessage, error);
    }];
    
    
}
- (void)imagePickerController:(TZImagePickerController *)picker didFinishPickingPhotos:(NSArray<UIImage *> *)photos sourceAssets:(NSArray *)assets isSelectOriginalPhoto:(BOOL)isSelectOriginalPhoto{
    DLog(@"------多选择图片--：%@",photos);
    [imageArray addObjectsFromArray:photos];
    [self showPicSelectView];
    [self changeRightBtnState:YES];

}
#pragma mark -- 选择图片后创建图片view

- (void)showPicSelectView{
    typeBtnView.hidden = YES;
    int count = 0;
    if (imageArray.count < 9) {
        count = (int)imageArray.count+1;
    }else{
        count = 9;
    }
    
    CGFloat imgWidth = (_window_width - 60)/3;
    if (imageShowView) {
        [imageShowView removeFromSuperview];
        imageShowView = nil;
    }
    if (imageArray.count == 0) {
        typeBtnView.hidden = NO;
        [self changeBottomViewFrameWithY:typeBtnView.bottom + 25];
        return;
    }

    imageShowView = [[UIView alloc]initWithFrame:CGRectMake(0, 15, _window_width, (imgWidth+15) * (count%3==0 ? (count/3) : (count/3+1)))];
    [bottomScrollView addSubview:imageShowView];
    [self changeBottomViewFrameWithY:imageShowView.bottom];
    for (int i = 0; i < count; i ++) {
        
        UIButton *btn = [UIButton buttonWithType:0];
        btn.imageView.contentMode = UIViewContentModeScaleAspectFill;
        btn.layer.cornerRadius = 5;
        btn.layer.masksToBounds = YES;
        if (i < imageArray.count) {
            [btn setImage:imageArray[i] forState:0];
            btn.tag = 3000 + i;
            [btn addTarget:self action:@selector(showBigImage:) forControlEvents:UIControlEventTouchUpInside];
        }else{
            [btn setImage:[UIImage imageNamed:@"publish_添加图片"] forState:0];
            btn.tag = 1000;
            [btn addTarget:self action:@selector(typeBtnClick:) forControlEvents:UIControlEventTouchUpInside];
        }
        btn.frame = CGRectMake(15+(i%3)*(imgWidth + 15), (i/3)*(imgWidth + 15), imgWidth, imgWidth);
        [imageShowView addSubview:btn];
    }
}
- (void)showBigImage:(UIButton *)sender{
    YBImageView *imgView = [[YBImageView alloc] initWithImageArray:imageArray andIndex:sender.tag-3000 andMine:NO andBlock:^(NSArray * _Nonnull array) {
        dispatch_async(dispatch_get_main_queue(), ^{
            picThumbsStr = @"";
            imageArray = array.mutableCopy;
            [self showPicSelectView];
            if (imageArray.count == 0) {
                [self changeRightBtnState:NO];
            }
        });
    }];
    [[UIApplication sharedApplication].keyWindow addSubview:imgView];
}
#pragma mark -- 选择视频后创建视频view
- (void)showVideoSelectView{
    typeBtnView.hidden = YES;
    if (videoShowView) {
        [videoShowView removeFromSuperview];
        videoShowView = nil;
    }
    videoShowView = [[UIView alloc]initWithFrame:CGRectMake(0, 15, _window_width, _window_width*0.6 + 10)];
    [bottomScrollView addSubview:videoShowView];
    [self changeBottomViewFrameWithY:videoShowView.bottom];
    UIButton *btn = [UIButton buttonWithType:0];
    btn.frame = CGRectMake(15, 0, _window_width*0.6, _window_width*0.6);
    btn.imageView.contentMode = UIViewContentModeScaleAspectFill;
    btn.layer.cornerRadius = 5;
    btn.layer.masksToBounds = YES;
    [btn setImage:videoCoverImage forState:0];
    [btn addTarget:self action:@selector(showBigVideo) forControlEvents:UIControlEventTouchUpInside];
    [videoShowView addSubview:btn];
    UIImageView *imgV = [[UIImageView alloc]initWithFrame:CGRectMake(btn.width * 0.4, btn.width*0.4, btn.width*0.2, btn.width*0.2)];
    imgV.image = [UIImage imageNamed:@"publish_video_play"];
    imgV.contentMode = UIViewContentModeScaleAspectFit;
    [btn addSubview:imgV];
}
- (void)showBigVideo{
    VideoBigViewController *vc = [[VideoBigViewController alloc]init];
    vc.coverImage = videoCoverImage;
    vc.videoPath = videoPath;
    vc.block = ^{
        dispatch_async(dispatch_get_main_queue(), ^{
            [self changeRightBtnState:NO];
            videoCoverImage = nil;
            videoPath = @"";
            videoHerfStr = @"";
            videoCorverStr = @"";
            if (videoShowView) {
                [videoShowView removeFromSuperview];
                videoShowView = nil;
            }
            typeBtnView.hidden = NO;
            [self changeBottomViewFrameWithY:typeBtnView.bottom + 25];
        });
    };
    [[MXBADelegate sharedAppDelegate] pushViewController:vc animated:YES];
}
#pragma mark -- 选择语音后创建语音view
-(void)changeAudioFrame{
    if (audioSelectView) {
        [audioSelectView removeFromSuperview];
        audioSelectView = nil;
    }
    typeBtnView.hidden = YES;
    audioSelectView = [[UIView alloc]initWithFrame:CGRectMake(0, 0, _window_width, 130)];
    [bottomScrollView addSubview:audioSelectView];
    [self changeBottomViewFrameWithY:audioSelectView.bottom];
    
    audioPlayView = [[audioShowView alloc]initWithFrame:CGRectMake(15, 40, 180, 36) andAudioPath:[NSURL fileURLWithPath:_audioPath] andAudioTimeCount:_voicetime];
    [audioSelectView addSubview:audioPlayView];
    UIButton *deleteBtn = [UIButton buttonWithType:0];
    [deleteBtn setImage:[UIImage imageNamed:@"audio-删除"] forState:0];
    [deleteBtn addTarget:self action:@selector(doDeleteSelectAudio) forControlEvents:UIControlEventTouchUpInside];
    deleteBtn.frame = CGRectMake(audioPlayView.right, audioPlayView.top, 12, 12);
    [audioSelectView addSubview:deleteBtn];
}
- (void)doDeleteSelectAudio{
    [self changeRightBtnState:NO];
    [audioPlayView resetPlayer];
    [audioSelectView removeFromSuperview];
    audioSelectView = nil;
    _audioPath = @"";
    _voicetime = 0;
    voiceUrlStr = @"";
    typeBtnView.hidden = NO;
    [self changeBottomViewFrameWithY:typeBtnView.bottom + 25];
}
#pragma mark -- 选择图片视频语音后，改变底部view的位置
- (void)changeBottomViewFrameWithY:(CGFloat)yyyyyy{
    bottomView.y = yyyyyy;
    bottomScrollView.contentSize = CGSizeMake(0, bottomView.bottom+ShowDiff);
}
#pragma mark -- 位置和技能选择

- (void)skillAdressSelected:(UIButton *)sender{
    if (sender.tag == 2000) {
        //位置
        YBWeakSelf;
        PublishLocationViewController *vc = [[PublishLocationViewController alloc]init];
        vc.block = ^(NSDictionary * _Nonnull dic) {
            [weakSelf changeAddressViewStatus:dic];
        };
        [[MXBADelegate sharedAppDelegate] pushViewController:vc animated:YES];
    }
//    else{
//        YBWeakSelf;
//        PublishSkillViewController *vc = [[PublishSkillViewController alloc]init];
//        vc.block = ^(NSDictionary * _Nonnull dic) {
//
//            [weakSelf changeSkillViewStatus:dic];
//        };
//        [[MXBADelegate sharedAppDelegate] pushViewController:vc animated:YES];
//
//    }
}

- (void)changeAddressViewStatus:(NSDictionary *)dic{
    if (dic.count == 0) {
        adressImgV.image = [UIImage imageNamed:@"publish_所在位置"];
        adressNameL.text = @"所在位置";
        adressNameL.textColor = color32;
        adressStr = @"";

    }else{
//        adressImgV.image = [UIImage imageNamed:@"publish_所在位置_sel"];
        adressNameL.text = minstr([dic valueForKey:@"address"]);
        adressNameL.textColor = color32;
        adressStr = minstr([dic valueForKey:@"address"]);
    }
}
- (void)changeSkillViewStatus:(NSDictionary *)dic{
    skillInfo = dic;
    if (skillInfo.count == 0) {
        skillImgV.image = [UIImage imageNamed:@"publish_关联技能"];
        skillNameL.text = @"关联技能";
        skillNameL.textColor = color32;
    }else{
        skillImgV.image = [UIImage imageNamed:@"publish_关联技能_sel"];
        skillNameL.text = minstr([dic valueForKey:@"name"]);
        skillNameL.textColor = normalColors;
    }

}

-(void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event
{
    [contenttextT resignFirstResponder];
    [self.view.window endEditing:YES];
//    [[[UIApplication sharedApplication] keyWindow] endEditing:YES];
}

@end
