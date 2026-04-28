//
//  NewShareView.m
//  yunbaolive
//
//  Created by mac on 2020/5/30.
//  Copyright © 2020 cat. All rights reserved.
//

#import "NewShareView.h"
#import "HGDQQRCodeView.h"

@implementation NewShareView

- (void)awakeFromNib {
    [super awakeFromNib];
    self.backgroundColor = [UIColor colorWithRed:54/255.0 green:54/255.0 blue:54/255.0 alpha:0.1];
    self.qrCode = [[NSString alloc]init];
    //    self.userInteractionEnabled = NO;
    self.BView.layer.masksToBounds = YES;
    self.BView.layer.cornerRadius = 8;
    self.saveBtn.layer.masksToBounds = YES;
    self.saveBtn.layer.cornerRadius =8;
//    [self getInfo];
    [self getNewInfo];
    [self.saveBtn addTarget:self action:@selector(saveRQImg) forControlEvents:UIControlEventTouchUpInside];
}
-(void)getInfo{
    [YBToolClass postNetworkWithUrl:@"Agent.getCode" andParameter:@{@"uid":[Config getOwnID],@"token":[Config getOwnToken]} success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        DLog(@"getcod ==%@",info);
        /**
         {
                code = KWUMC2;
                href = "http://zb.brdfqs.cn/Portal/index/scanqr";
                qr = "http://zb.brdfqs.cn/upload/qr/4390df0e83797d9098728537419a7d79.png";
            }
         */
       NSArray * arr =info;
        self.getCodeDic = [arr firstObject];
        self.yaoqingmaLab.text = [NSString stringWithFormat:@"邀请码：%@",[self.getCodeDic objectForKey:@"code"]];
        self.otherViewLab.text = [NSString stringWithFormat:@"邀请码：%@",[self.getCodeDic objectForKey:@"code"]];
        NSString * urlstr = [self.getCodeDic objectForKey:@"qr"];
        NSURL * qrurl = [NSURL URLWithString:urlstr];
        [self.otherViewImg sd_setImageWithURL:qrurl];
    } fail:^{
        [MBProgressHUD hideHUD];
       
    }];
    [YBToolClass postNetworkWithUrl:@"Home.getConfig" andParameter:nil success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
          DLog(@"getConfig ==%@",info);
        NSArray * arr =info;
        self.getConfigDic = [arr firstObject];;
        self.webLab.text = [self.getConfigDic objectForKey:@"wx_siteurl"];
        NSString * qrstr = [NSString stringWithFormat:@"%@",[self.getConfigDic objectForKey:@"wx_siteurl"]];
        self.qrImg.image=[self createNonInterpolatedUIImageFormCIImage:[self creatQRcodeWithUrlstring:qrstr] withSize:250];

       } fail:^{
           [MBProgressHUD hideHUD];
          
       }];
}

-(void)getNewInfo {
    //http://kongjiang.yimingk11.cn/api/gamecenter/getcode
    [YBToolClass postH5NetworkWithUrl:@"api/gamecenter/getcode" andParameter:@{@"username":[Config getphoneNubmer]} success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        
        NSDictionary * dicinfo = info;
        NSString * codestr = [dicinfo objectForKey:@"code"];
        if ([codestr intValue]==0) {
            NSDictionary *infodic = [dicinfo objectForKey:@"info"];
            NSString * qrscodestr =[infodic objectForKey:@"spread_code"];
            NSLog(@"new获取验证码：%@",qrscodestr);
            self.qrCode = qrscodestr;
             self.yaoqingmaLab.text = [NSString stringWithFormat:@"邀请码：%@",qrscodestr];
            [MBProgressHUD showMessage:@"" toView:self];
            
           [YBToolClass postNetworkWithUrl:@"Home.getConfig" andParameter:nil success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
                DLog(@"getConfig ==%@",info);
               NSArray * arr =info;
               self.getConfigDic = [arr firstObject];
               NSString * share_title = [self.getConfigDic objectForKey:@"share_title"];
               NSString * sina_url = [self.getConfigDic objectForKey:@"sina_url"];
               NSString *lastString = [sina_url substringFromIndex:sina_url.length-1];
               if (![lastString isEqualToString:@"/"]) {
                   sina_url  = [NSString stringWithFormat:@"%@/",sina_url];
               }
               self.titleLab.text =  share_title;
               //http://zb.brdfqs.cn/Appapi/Detail/share?spread_code=1ffw2
               NSString * qrUrl =[NSString stringWithFormat:@"%@Appapi/Detail/share?spread_code=%@",sina_url,self.qrCode];
               self.webLab.text = qrUrl;
               self.webLab.textColor = normalColors;
               self.qrImg.image=[self createNonInterpolatedUIImageFormCIImage:[self creatQRcodeWithUrlstring:qrUrl] withSize:250];
               [MBProgressHUD hideHUDForView:self];
               [MBProgressHUD hideHUD];
             } fail:^{
                [MBProgressHUD showError:@"获取邀请码失败！"];
                [MBProgressHUD hideHUDForView:self];
                [MBProgressHUD hideHUD];
             }];
        }
    } fail:^{
        
    }];
    
}

- (IBAction)CloseBtn:(id)sender {
      [self removeFromSuperview];
}


- (CIImage *)creatQRcodeWithUrlstring:(NSString *)urlString{
    
    // 1.实例化二维码滤镜
    CIFilter *filter = [CIFilter filterWithName:@"CIQRCodeGenerator"];
    // 2.恢复滤镜的默认属性 (因为滤镜有可能保存上一次的属性)
    [filter setDefaults];
    // 3.将字符串转换成NSdata
    NSData *data  = [urlString dataUsingEncoding:NSUTF8StringEncoding];
    // 4.通过KVO设置滤镜, 传入data, 将来滤镜就知道要通过传入的数据生成二维码
    [filter setValue:data forKey:@"inputMessage"];
    // 5.生成二维码
    CIImage *outputImage = [filter outputImage];
    return outputImage;
}
- (UIImage *)createNonInterpolatedUIImageFormCIImage:(CIImage *)image withSize:(CGFloat) size
{
    CGRect extent = CGRectIntegral(image.extent);
    CGFloat scale = MIN(size/CGRectGetWidth(extent), size/CGRectGetHeight(extent));
    
    // 1.创建bitmap;
    size_t width = CGRectGetWidth(extent) * scale;
    size_t height = CGRectGetHeight(extent) * scale;
    CGColorSpaceRef cs = CGColorSpaceCreateDeviceGray();
    CGContextRef bitmapRef = CGBitmapContextCreate(nil, width, height, 8, 0, cs, (CGBitmapInfo)kCGImageAlphaNone);
    CIContext *context = [CIContext contextWithOptions:nil];
    CGImageRef bitmapImage = [context createCGImage:image fromRect:extent];
    CGContextSetInterpolationQuality(bitmapRef, kCGInterpolationNone);
    CGContextScaleCTM(bitmapRef, scale, scale);
    CGContextDrawImage(bitmapRef, extent, bitmapImage);
    
    // 2.保存bitmap到图片
    CGImageRef scaledImage = CGBitmapContextCreateImage(bitmapRef);
    CGContextRelease(bitmapRef);
    CGImageRelease(bitmapImage);
    return [UIImage imageWithCGImage:scaledImage];
}

#pragma mark - 保存图片
-(void)saveRQImg{
    UIImage * SeatView = [HGDQQRCodeView screenShotFormView:self.BView];
    [[PHPhotoLibrary sharedPhotoLibrary]performChanges:^{
        [PHAssetChangeRequest creationRequestForAssetFromImage:SeatView];
    } completionHandler:^(BOOL success, NSError * _Nullable error) {
        if (error) {
            DLog(@"%@",@"保存失败");
            dispatch_async(dispatch_get_main_queue(), ^{
                 [EasyTextView showErrorText:@"保存失败！"];
               
            });
           
        } else {
            DLog(@"%@",@"保存成功");
            dispatch_async(dispatch_get_main_queue(), ^{
                [EasyTextView showSuccessText:@"已保存到相册！"];
            });
        }
    }];
}




/**  getConfig ===
{
    address = "";
    "apk_des" = "\U6709\U65b0\U7248\U672c\Uff0c\U8bf7\U66f4\U65b0\Uff0c\U540e\U53f0\U53ef\U8bbe\U7f6e\U662f\U5426\U5f3a\U5236\U66f4\U65b0";
    "apk_ewm" = "";
    "apk_url" = "";
    "apk_ver" = "5.1.0";
    "app_android" = "https://fir.im/mibailive";
    "app_ios" = "https://fir.im/mibailive";
    "applets_switch" = 0;
    "big_eye" = 10;
    "chin_lift" = 10;
    cloudtype = 1;
    "eye_alat" = 10;
    "eye_brow" = 10;
    "eye_corner" = 10;
    "eye_length" = 10;
    "face_lift" = 10;
    "face_shave" = 10;
    "forehead_lift" = 10;
    guide =     {
        list =         (
                        {
                href = "http://dh.fir8.vip";
                thumb = "http://qn.zilctvp.cn/admin/20200324/c29fc6bddcb24616a94071df7fa232b9.png";
            },
                        {
                href = "http://dh.fir8.vip";
                thumb = "http://qn.zilctvp.cn/admin/20200324/bb22c1daa8262219d80e93055d0a55f3.png";
            }
        );
        switch = 1;
        time = 5;
        type = 0;
    };
    "ios_shelves" = "";
    "ipa_des" = "\U6709\U65b0\U7248\U672c\Uff0c\U8bf7\U66f4\U65b0\Uff0c\U540e\U53f0\U53ef\U8bbe\U7f6e\U662f\U5426\U5f3a\U5236\U66f4\U65b0";
    "ipa_ewm" = "";
    "ipa_url" = "";
    "ipa_ver" = "";
    isup = 1;
    "lengthen_noseLift" = 10;
    "letter_switch" = 0;
    level =     (
                {
            bg = "http://qn.zilctvp.cn/admin/20200529/a8d47d7289938e473821fe1294c5a559.png";
            colour = "#b2d65e";
            levelid = 1;
            thumb = "http://qn.zilctvp.cn/admin/20200529/dfc399f1306aa0a2694660fc2b894e60.png";
            "thumb_mark" = "http://qn.zilctvp.cn/admin/20200529/1a819f7994639b8a019dec88643d7e4e.png";
        },
                {
            bg = "http://qn.zilctvp.cn/admin/20200529/efca1d7830fdd398945650ac98073f01.png";
            colour = "#b2d65e";
            levelid = 2;
            thumb = "http://qn.zilctvp.cn/admin/20200529/cb326a188728bb2d00711185ceff5c2f.png";
            "thumb_mark" = "http://qn.zilctvp.cn/admin/20200529/3b8e96e4e2db17126dc0b807b8e5a4cd.png";
        },
                {
            bg = "http://qn.zilctvp.cn/admin/20200529/62cdd2d45eb72131e2c266cb7d765db0.png";
            colour = "#b2d65e";
            levelid = 3;
            thumb = "http://qn.zilctvp.cn/admin/20200529/5d1e73b6fb4d25bbc248fe4e6e6ac0e0.png";
            "thumb_mark" = "http://qn.zilctvp.cn/admin/20200529/c9499c989438d48b30b4bb16c0cfb6b0.png";
        },
                {
            bg = "http://qn.zilctvp.cn/admin/20200529/3904180bf987be122b7f9a1dcf956814.png";
            colour = "#b2d65e";
            levelid = 4;
            thumb = "http://qn.zilctvp.cn/admin/20200529/5862ae19e0ced33f22cc81ddbf13e011.png";
            "thumb_mark" = "http://qn.zilctvp.cn/admin/20200529/71db8f361dcfb0fc9124b025456dd905.png";
        },
                {
            bg = "http://qn.zilctvp.cn/admin/20200529/ae8b252339b2a86a66a32cc5400edf69.png";
            colour = "#b2d65e";
            levelid = 5;
            thumb = "http://qn.zilctvp.cn/admin/20200529/77e95b729fc23fb671ddf2b884c4319f.png";
            "thumb_mark" = "http://qn.zilctvp.cn/admin/20200529/1ed182cdad3fc06af009555efa4f533c.png";
        },
                {
            bg = "http://qn.zilctvp.cn/admin/20200529/f9f7c5db6d625be63003c680cd7fd95f.png";
            colour = "#ffb500";
            levelid = 6;
            thumb = "http://qn.zilctvp.cn/admin/20200529/9debbc2ae2975c6811a6d67c2c03bf57.png";
            "thumb_mark" = "http://qn.zilctvp.cn/admin/20200529/ec93bdd63ae0a0d7c64654ffa160b811.png";
        },
                {
            bg = "http://qn.zilctvp.cn/admin/20200529/7c7886436abcde122cdd374f887af692.png";
            colour = "#ffb500";
            levelid = 7;
            thumb = "http://qn.zilctvp.cn/admin/20200529/1eff5b15a585b44a7cedce78006b68ea.png";
            "thumb_mark" = "http://qn.zilctvp.cn/admin/20200529/d55cce19f3e4c242920c723ee304491c.png";
        },
                {
            bg = "http://qn.zilctvp.cn/admin/20200529/0868f70a5a0580fcc045f1f56083e737.png";
            colour = "#ffb500";
            levelid = 8;
            thumb = "http://qn.zilctvp.cn/admin/20200529/deb338634c07f39d10b53b5fbd20d620.png";
            "thumb_mark" = "http://qn.zilctvp.cn/admin/20200529/b01ad4d0743f9ad236255fc30084f339.png";
        },
                {
            bg = "http://qn.zilctvp.cn/admin/20200529/9addc5efd019d21fc36b4d4403f47306.png";
            colour = "#ffb500";
            levelid = 9;
            thumb = "http://qn.zilctvp.cn/admin/20200529/5d0aef750db5455479816d8062e1dfec.png";
            "thumb_mark" = "http://qn.zilctvp.cn/admin/20200529/7d0ec2e45a2093b003bc30eed502c8aa.png";
        },
                {
            bg = "http://qn.zilctvp.cn/admin/20200529/97d9bb67d5bb9a8f83b4fcf7ab2492ae.png";
            colour = "#ffb500";
            levelid = 10;
            thumb = "http://qn.zilctvp.cn/admin/20200529/b0150e5f2113f4c672c5559341fda1ae.png";
            "thumb_mark" = "http://qn.zilctvp.cn/admin/20200529/fbd0dd3dd84192f47551420f2ca10a15.png";
        },
                {
            bg = "http://qn.zilctvp.cn/admin/20200529/73fabe0f1eed6f1a0c5c5d3c89b10388.png";
            colour = "#00b6f1";
            levelid = 11;
            thumb = "http://qn.zilctvp.cn/admin/20200529/4bc290d2571c3bc47dd2a375723acf6b.png";
            "thumb_mark" = "http://qn.zilctvp.cn/admin/20200529/be887d2ad21bf2c5980a5dee5d8cf3c5.png";
        },
                {
            bg = "http://qn.zilctvp.cn/admin/20200529/f60c9ba79cdc2a0aade786b2dfed6a5d.png";
            colour = "#00b6f1";
            levelid = 12;
            thumb = "http://qn.zilctvp.cn/admin/20200529/125bcc8463d668a1322a05a17a2cf0a1.png";
            "thumb_mark" = "http://qn.zilctvp.cn/admin/20200529/ea2d96d9788b42d8f6a00b912e2eab1f.png";
        },
                {
            bg = "http://qn.zilctvp.cn/admin/20200529/73ad6e52791be79347c711684a62a74c.png";
            colour = "#00b6f1";
            levelid = 13;
            thumb = "http://qn.zilctvp.cn/admin/20200529/6a72e4666d5eaf6864a0a4d39b4e2022.png";
            "thumb_mark" = "http://qn.zilctvp.cn/admin/20200529/a12fecacaadc3987178122e4fbfc8e72.png";
        },
                {
            bg = "http://qn.zilctvp.cn/admin/20200529/35b1fbc09fe2cec082a2eafbfc3e0576.png";
            colour = "#00b6f1";
            levelid = 14;
            thumb = "http://qn.zilctvp.cn/admin/20200529/a9ea4faae713f82532c5b52bd6da11bc.png";
            "thumb_mark" = "http://qn.zilctvp.cn/admin/20200529/169fb0d69aa0dcc438194fa94d36e74e.png";
        },
                {
            bg = "http://qn.zilctvp.cn/admin/20200529/41793aa85f108baceb896f099b86ac7e.png";
            colour = "#00b6f1";
            levelid = 15;
            thumb = "http://qn.zilctvp.cn/admin/20200529/3592f53cdd33eca5102ff864a6f534a8.png";
            "thumb_mark" = "http://qn.zilctvp.cn/admin/20200529/af2d0dbbc54db39bd4a9daea7ed37bdf.png";
        },
                {
            bg = "http://qn.zilctvp.cn/admin/20200529/7dae426f0432d3039b732f2bbd7998aa.png";
            colour = "#f36836";
            levelid = 16;
            thumb = "http://qn.zilctvp.cn/admin/20200529/a7136b85f4acc9f23bb24dc0c62e9dde.png";
            "thumb_mark" = "http://qn.zilctvp.cn/admin/20200529/751b4224c45a6ef16b3f067811068379.png";
        },
                {
            bg = "http://qn.zilctvp.cn/admin/20200529/b13766f5576f3d4a9f188b7b93fc17b4.png";
            colour = "#f36836";
            levelid = 17;
            thumb = "http://qn.zilctvp.cn/admin/20200529/9f468465e9a53580d82ef56286783413.png";
            "thumb_mark" = "http://qn.zilctvp.cn/admin/20200529/2ee386ca4b82bed55b4ec43e54804d20.png";
        },
                {
            bg = "http://qn.zilctvp.cn/admin/20200529/a6837323421dc7e413a51ce396dc34e7.png";
            colour = "#f36836";
            levelid = 18;
            thumb = "http://qn.zilctvp.cn/admin/20200529/2b151038fd1e3e5f9685c49a307d1430.png";
            "thumb_mark" = "http://qn.zilctvp.cn/admin/20200529/224736fbd02396a4749c6693a529b2d9.png";
        },
                {
            bg = "http://qn.zilctvp.cn/admin/20200529/63909aede152766f417c8d4d30361e34.png";
            colour = "#f36836";
            levelid = 19;
            thumb = "http://qn.zilctvp.cn/admin/20200529/6e74f6b557d28cf6ecbf136b9af44e24.png";
            "thumb_mark" = "http://qn.zilctvp.cn/admin/20200529/e09cebf3190cf9d30b56e294b7d114e1.png";
        },
                {
            bg = "http://qn.zilctvp.cn/admin/20200529/00daf5ce24a896c18743c43348c3729b.png";
            colour = "#f36836";
            levelid = 20;
            thumb = "http://qn.zilctvp.cn/admin/20200529/559c18ea15cba1731c926af3529b800d.png";
            "thumb_mark" = "http://qn.zilctvp.cn/admin/20200529/adbf3d54dad8395d5c85864387479434.png";
        }
    );
    levelanchor =     (
                {
            bg = "http://qn.zilctvp.cn/Fn40xTkIGNOPDs10ldbIghTjTuTO.png";
            levelid = 1;
            thumb = "http://qn.zilctvp.cn/FvNzgvxXRyKy9eov7dW0SIQ6ZxPs.png";
            "thumb_mark" = "http://mibailive.mbym.xyz/20191228/5e0704a97a96b.png";
        },
                {
            bg = "http://qn.zilctvp.cn/Fn40xTkIGNOPDs10ldbIghTjTuTO.png";
            levelid = 2;
            thumb = "http://qn.zilctvp.cn/FqXPhNpalk1p7C8rjoym3WIUc9eL.png";
            "thumb_mark" = "http://qn.zilctvp.cn/Frh_WzJYIFOjGlutfGwdOLx723ac.png";
        },
                {
            bg = "http://qn.zilctvp.cn/Fn40xTkIGNOPDs10ldbIghTjTuTO.png";
            levelid = 3;
            thumb = "http://qn.zilctvp.cn/Flgs08xnps9SGseywZ6Hn4arwDpC.png";
            "thumb_mark" = "http://qn.zilctvp.cn/Frh_WzJYIFOjGlutfGwdOLx723ac.png";
        },
                {
            bg = "http://qn.zilctvp.cn/Fn40xTkIGNOPDs10ldbIghTjTuTO.png";
            levelid = 4;
            thumb = "http://qn.zilctvp.cn/FhKjJhX7i8lf7Elbim8FzB67p677.png";
            "thumb_mark" = "http://qn.zilctvp.cn/Frh_WzJYIFOjGlutfGwdOLx723ac.png";
        },
                {
            bg = "http://qn.zilctvp.cn/Fn40xTkIGNOPDs10ldbIghTjTuTO.png";
            levelid = 5;
            thumb = "http://qn.zilctvp.cn/FtQ4wwujQslGCborRlRK-NCrNCQP.png";
            "thumb_mark" = "http://qn.zilctvp.cn/Frh_WzJYIFOjGlutfGwdOLx723ac.png";
        },
                {
            bg = "http://qn.zilctvp.cn/Fi76pxnlFqC0SirSBf0xiClw-7Ww.png";
            levelid = 6;
            thumb = "http://qn.zilctvp.cn/FnVE0wNHgxZMJYHqB_2knxTXAAZn.png";
            "thumb_mark" = "http://qn.zilctvp.cn/FjmFjKAjJe1hLziXlcfE0p82Fg_-.png";
        },
                {
            bg = "http://qn.zilctvp.cn/Fi76pxnlFqC0SirSBf0xiClw-7Ww.png";
            levelid = 7;
            thumb = "http://qn.zilctvp.cn/Fi-z0YEvHdNu-gP00-J4Uh6X-R_g.png";
            "thumb_mark" = "http://qn.zilctvp.cn/FjmFjKAjJe1hLziXlcfE0p82Fg_-.png";
        },
                {
            bg = "http://qn.zilctvp.cn/Fi76pxnlFqC0SirSBf0xiClw-7Ww.png";
            levelid = 8;
            thumb = "http://qn.zilctvp.cn/FhX4gNiLfaSf3W3i2rCN6jVlTRwo.png";
            "thumb_mark" = "http://qn.zilctvp.cn/FjmFjKAjJe1hLziXlcfE0p82Fg_-.png";
        },
                {
            bg = "http://qn.zilctvp.cn/Fi76pxnlFqC0SirSBf0xiClw-7Ww.png";
            levelid = 9;
            thumb = "http://qn.zilctvp.cn/Fpih_puadpiT97yzynIhqeOkV3i-.png";
            "thumb_mark" = "http://qn.zilctvp.cn/FjmFjKAjJe1hLziXlcfE0p82Fg_-.png";
        },
                {
            bg = "http://qn.zilctvp.cn/Fi76pxnlFqC0SirSBf0xiClw-7Ww.png";
            levelid = 10;
            thumb = "http://qn.zilctvp.cn/FpRE93IUxZAVjhfGrOkEYtHdK7GV.png";
            "thumb_mark" = "http://qn.zilctvp.cn/FjmFjKAjJe1hLziXlcfE0p82Fg_-.png";
        }
    );
    "live_time_coin" =     (
        20
    );
    "live_type" =     (
                (
            0,
            "\U666e\U901a\U623f\U95f4"
        ),
                (
            1,
            "\U5bc6\U7801\U623f\U95f4"
        ),
                (
            2,
            "\U95e8\U7968\U623f\U95f4"
        ),
                (
            3,
            "\U8ba1\U65f6\U623f\U95f4"
        )
    );
    liveclass =     (
                {
            des = "\U73b0\U4ee3\U821e\U3001\U94a2\U7ba1\U821e\U3001\U809a\U76ae\U821e\U7b49\Uff0c\U8c08\U604b\U7231\U4e0d\U5982\U8df3\U821e";
            id = 2;
            "list_order" = 1;
            name = "\U821e\U8e48";
            thumb = "http://qn.zilctvp.cn/FrJiRvPBlqUXc6JmbrXKnX-ME7XM.png";
        },
                {
            des = "\U8857\U5934\U3001\U91ce\U5916\U4efb\U4f60\U9009\U62e9\Uff0c\U5065\U8eab\U3001\U65c5\U884c\U4efb\U4f60\U7545\U73a9";
            id = 3;
            "list_order" = 3;
            name = "\U6237\U5916";
            thumb = "http://qn.zilctvp.cn/Fry3DPT50KaGGOxEdlk-1zRkNx9n.png";
        },
                {
            des = "\U5b66\U751f\U515a\U5206\U4eab\U6821\U56ed\U4e50\U4e8b";
            id = 4;
            "list_order" = 4;
            name = "\U6821\U56ed";
            thumb = "http://qn.zilctvp.cn/FjuqOdQGdBYQasOrTL1gUPGuT3VZ.png";
        },
                {
            des = "\U5355\U8eab\U7537\U5973\U805a\U96c6\U5730\Uff0c\U7ebf\U4e0a\U4ea4\U53cb\U8da3\U4e8b\U591a";
            id = 5;
            "list_order" = 5;
            name = "\U4ea4\U53cb";
            thumb = "http://qn.zilctvp.cn/FrySQS6m3QuMuXN2CtCvOrx7148y.png";
        },
                {
            des = "\U6b27\U7f8e\U6709RAP\Uff0c\U6211\U4eec\U6709MC";
            id = 6;
            "list_order" = 6;
            name = "\U558a\U9ea6";
            thumb = "http://qn.zilctvp.cn/Fgn4Q4Ca5NaTJqbq79Cn5oLYkDT_.png";
        },
                {
            des = "\U662f\U65f6\U5019\U5c55\U793a\U4f60\U771f\U6b63\U7684\U6280\U672f\U4e86";
            id = 7;
            "list_order" = 7;
            name = "\U6e38\U620f";
            thumb = "http://qn.zilctvp.cn/FsqHiTIV3vlL7Minma7Bi6zVLhh3.png";
        },
                {
            des = "\U5403\U8d27\Uff1f\U4e3b\U53a8\Uff1f\U552f\U7f8e\U98df\U4e0d\U53ef\U8f9c\U8d1f";
            id = 9;
            "list_order" = 9;
            name = "\U7f8e\U98df";
            thumb = "http://qn.zilctvp.cn/FpqJdnHS3p7QAzY4YaoVwkX_F7sN.png";
        },
                {
            des = "\U624b\U5de5\U827a\U3001\U9b54\U672f\U3001\U753b\U753b\U3001\U5316\U5986\U7b49\Uff0c\U827a\U672f\U9ad8\U624b\U5728\U6c11\U95f4";
            id = 10;
            "list_order" = 10;
            name = "\U624d\U827a";
            thumb = "http://qn.zilctvp.cn/FkzEyn8oyKZKN4Yob7H2W502G1Lu.png";
        },
                {
            des = "\U524d\U65b9\U6709\U4e00\U5927\U6ce2\U8ff7\U59b9\U5373\U5c06\U8d76\U5230";
            id = 11;
            "list_order" = 11;
            name = "\U7537\U795e";
            thumb = "http://qn.zilctvp.cn/FrySQS6m3QuMuXN2CtCvOrx7148y.png";
        },
                {
            des = "\U9ad8\U989c\U503c\Uff0c\U597d\U8eab\U6750\U5c31\U8981\U79c0\U51fa\U6765";
            id = 12;
            "list_order" = 12;
            name = "\U5973\U795e";
            thumb = "http://qn.zilctvp.cn/FmELbAE1xR2JgmbHrbzVhdmJNDaB.png";
        },
                {
            des = "\U6d41\U884c\U3001\U6447\U6eda\U3001\U8bf4\U5531\U3001\U6c11\U65cf\U7b49\Uff0c\U7ebf\U4e0a\U6700\U5f3a\U6f14\U5531\U4f1a";
            id = 1;
            "list_order" = 13;
            name = "\U97f3\U4e50";
            thumb = "http://qn.zilctvp.cn/FkzEyn8oyKZKN4Yob7H2W502G1Lu.png";
        },
                {
            des = "\U4e70\U4e70\U4e70\Uff0c\U5206\U4eab\U6700\U7f8e\U597d\U7684\U4e1c\U897f";
            id = 8;
            "list_order" = 14;
            name = "\U76f4\U64ad\U8d2d";
            thumb = "http://qn.zilctvp.cn/FpqJdnHS3p7QAzY4YaoVwkX_F7sN.png";
        }
    );
    "login_type" =     (
        wx
    );
    "maintain_switch" = 0;
    "maintain_tips" = "\U7ef4\U62a4\U901a\U77e5\Uff1a\U4e3a\U4e86\U66f4\U597d\U7684\U4e3a\U60a8\U670d\U52a1\Uff0c\U672c\U7ad9\U6b63\U5728\U5347\U7ea7\U7ef4\U62a4\U4e2d\Uff0c\U56e0\U6b64\U5e26\U6765\U4e0d\U4fbf\U6df1\U8868\U6b49\U610f";
    mobile = "";
    "mouse_lift" = 10;
    "name_coin" = "\U94bb\U77f3";
    "name_score" = "\U79ef\U5206";
    "name_votes" = "\U6620\U7968";
    "nose_lift" = 10;
    "qiniu_domain" = "http://qn.zilctvp.cn/";
    "sensitive_words" =     (
        "\U6bdb\U6cfd\U4e1c",
        "\U4e60\U8fd1\U5e73",
        "\U80e1\U9526\U6d9b",
        "\U6c5f\U6cfd\U6c11",
        "\U6731\U9555\U57fa"
    );
    "share_des" = "\U6b63\U5728\U76f4\U64ad\Uff0c\U5feb\U6765\U4e00\U8d77\U770b\U5440!";
    "share_title" = "\U6211\U5728\U8fd9\U91cc\U76f4\U64ad\Uff0c\U5927\U5bb6\U90fd\U6765\U89c2\U770b\U54e6\U3002";
    "share_type" =     (
        wx,
        wchat
    );
    "shopexplain_url" = "http://zb.brdfqs.cn/portal/page/index?id=38";
    site = "http://zb.brdfqs.cn";
    "site_name" = "\U5915\U79c0\U76f4\U64ad";
    "skin_smooth" = 3;
    "skin_tenderness" = 3;
    "skin_whiting" = 3;
    "sprout_key" = "";
    "sprout_key_ios" = "";
    "stricker_url" = "http://zb.brdfqs.cn/portal/page/index?id=39";
    "txcloud_appid" = "";
    "txcloud_bucket" = "";
    "txcloud_region" = "";
    tximgfolder = "";
    txvideofolder = "";
    "video_audit_switch" = 0;
    "video_share_des" = "\U6211\U770b\U5230\U4e00\U4e2a\U5f88\U597d\U770b\U7684\U89c6\U9891\Uff0c\U5feb\U6765\U8ddf\U6211\U4e00\U8d77\U56f4\U89c2\U5427";
    "video_share_title" = "\U4e00\U8d77\U6765\U5206\U4eab\U5feb\U4e50\U611f\U53d7\U751f\U6d3b\U5427";
    "video_watermark" = "";
    videoclass =     (
                {
            id = 7;
            "list_order" = 0;
            name = "\U641e\U7b11";
        },
                {
            id = 6;
            "list_order" = 0;
            name = "\U5ba0\U7269";
        },
                {
            id = 1;
            "list_order" = 1;
            name = "\U7f8e\U98df";
        },
                {
            id = 2;
            "list_order" = 2;
            name = "\U65c5\U884c";
        },
                {
            id = 3;
            "list_order" = 3;
            name = "\U6444\U5f71";
        },
                {
            id = 4;
            "list_order" = 4;
            name = "\U7a7f\U642d";
        },
                {
            id = 5;
            "list_order" = 5;
            name = "\U7f8e\U5986";
        }
    );
    "wechat_ewm" = "";
    "wx_siteurl" = "https://xxxx.com/wxshare/Share/show?roomnum=";
}
*/

@end
