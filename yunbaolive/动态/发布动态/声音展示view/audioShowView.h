//
//  audioShowView.h
//  YBPlaying
//
//  Created by IOS1 on 2019/10/30.
//  Copyright © 2019 IOS1. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface audioShowView : UIView
@property (nonatomic,assign) BOOL isPlaying;
- (void)resetPlayer;
- (instancetype)initWithFrame:(CGRect)frame andAudioPath:(NSURL *)url andAudioTimeCount:(int)count;
@end

NS_ASSUME_NONNULL_END
