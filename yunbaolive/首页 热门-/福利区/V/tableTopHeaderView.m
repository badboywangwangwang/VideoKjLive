//
//  tableTopHeaderView.m
//  yunbaolive
//
//  Created by mac on 2020/8/14.
//  Copyright © 2020 cat. All rights reserved.
//

#import "tableTopHeaderView.h"

@implementation tableTopHeaderView

/*
// Only override drawRect: if you perform custom drawing.
// An empty implementation adversely affects performance during animation.
- (void)drawRect:(CGRect)rect {
    // Drawing code
}
*/

- (IBAction)topBtn:(id)sender {
    if (self.headTopBlock) {
        self.headTopBlock();
    }
}

- (IBAction)shareBtn:(id)sender {
    if (self.shareBlock) {
        self.shareBlock();
    }
}


@end
