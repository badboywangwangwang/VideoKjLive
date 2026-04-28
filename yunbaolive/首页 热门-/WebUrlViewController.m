//
//  WebUrlViewController.m
//  yunbaolive
//
//  Created by 陶成堂 on 2019/8/20.
//  Copyright © 2019年 cat. All rights reserved.
//

#import "WebUrlViewController.h"

@interface WebUrlViewController ()
{
    UIWebView *webView;
}
@end

@implementation WebUrlViewController

- (void)viewDidLoad {
    [super viewDidLoad];
   
    UIView *view = [[UIView alloc]init];
    view.backgroundColor = [UIColor whiteColor];
    
    webView = [[UIWebView alloc]init];
    [webView loadRequest:[NSURLRequest requestWithURL:[NSURL URLWithString:_url]]];
    if (iPhoneX) {
        view.frame = CGRectMake(0, 0, _window_width, 100);
        webView.frame = CGRectMake(0, 100,_window_width , _window_height- 100);
    }else{
        view.frame = CGRectMake(0, 0, _window_width, 64);
        webView.frame = CGRectMake(0, 64,_window_width , _window_height- 64);
    }
    
    [self.view addSubview:view];
    [self.view addSubview:webView];
    
    UIButton *backBtn = [[UIButton alloc]initWithFrame:CGRectMake(15, view.frame.size.height/2-15, 30, 30)];
    [backBtn setImage:[UIImage imageNamed:@"icon_arrow_leftsssa"] forState:UIControlStateNormal];
    [backBtn addTarget:self action:@selector(backClick:) forControlEvents:UIControlEventTouchUpInside];
    [view addSubview:backBtn];

}


-(void)backClick:(UIButton *)sender{
    [self.navigationController popViewControllerAnimated:YES];
}

@end
