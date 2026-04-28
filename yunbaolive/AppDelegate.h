
#import <UIKit/UIKit.h>
@interface AppDelegate : MXBADelegate
@property (nonatomic,assign)BOOL allowRotate;
@property (nonatomic,strong)UIImageView * maskView;
-(void)showMaskView;
-(void)hiddenMaskView;

@end

