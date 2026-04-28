//
//  GameResultsView.h
//  yunbaolive
//
//  Created by mac on 2020/6/30.
//  Copyright © 2020 cat. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface GameResultsView : UIView
@property (weak, nonatomic) IBOutlet UILabel *TitleLab;
@property (weak, nonatomic) IBOutlet UIView *infoView;
@property (weak, nonatomic) IBOutlet UILabel *infolab;


-(void)setGameLuckNumber:(NSString *)luckNumber andlessueNum:(NSString *)lessueNum andCpcode:(NSString * )cpcode;

@end

NS_ASSUME_NONNULL_END
