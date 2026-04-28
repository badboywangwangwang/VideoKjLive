//
//  GameClassCell.h
//  yunbaolive
//
//  Created by mac on 2020/7/24.
//  Copyright © 2020 cat. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface GameClassCell : UICollectionViewCell

@property (weak, nonatomic) IBOutlet YYAnimatedImageView *icon;
@property (weak, nonatomic) IBOutlet UILabel *name;

@end

NS_ASSUME_NONNULL_END
