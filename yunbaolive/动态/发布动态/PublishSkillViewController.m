//
//  PublishSkillViewController.m
//  YBPlaying
//
//  Created by IOS1 on 2019/10/30.
//  Copyright © 2019 IOS1. All rights reserved.
//

#import "PublishSkillViewController.h"
#import "PublishAdressCell.h"

@interface PublishSkillViewController ()<UITableViewDelegate,UITableViewDataSource>{
    NSMutableArray *infoArray;
}
@property (nonatomic,strong) UITableView *skillTableView;

@end

@implementation PublishSkillViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.titleL.text = @"所在位置";
    infoArray = [NSMutableArray array];
    [infoArray addObject:@"不选择"];
    [self.view addSubview:self.skillTableView];
    [self requestData];
}
- (void)requestData{
    [YBToolClass postNetworkWithUrl:@"Skill.GetMySkill" andParameter:nil success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        if (code == 0) {
            [infoArray addObjectsFromArray:info];;
            [_skillTableView reloadData];
        }
    } fail:^{
        
    }];
}

-(UITableView *)skillTableView{
    if (!_skillTableView) {
        _skillTableView  =[[UITableView alloc]initWithFrame:CGRectMake(0, 64+statusbarHeight, _window_width, _window_height-64-statusbarHeight-ShowDiff) style:0];
        _skillTableView.delegate = self;
        _skillTableView.dataSource = self;
        _skillTableView.backgroundColor = [UIColor whiteColor];
        _skillTableView.separatorStyle = 0;
    }
    return _skillTableView;
}
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    return infoArray.count;
}
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    PublishAdressCell *cell = [tableView dequeueReusableCellWithIdentifier:@"PublishAdressCELL"];
    if (!cell) {
        cell = [[[NSBundle mainBundle] loadNibNamed:@"PublishAdressCell" owner:nil options:nil] lastObject];
    }
    cell.nameL.hidden = YES;
    cell.adressL.hidden = YES;
    cell.singleNameL.hidden = NO;
    if (indexPath.row == 0) {
        cell.singleNameL.text = infoArray[0];
    }else{
        NSDictionary *dic = infoArray[indexPath.row];
        NSDictionary *skillDic = [dic valueForKey:@"skill"];
        if ([minstr([dic valueForKey:@"switch"]) isEqual:@"1"]) {
            cell.singleNameL.text = minstr([skillDic valueForKey:@"name"]);
        }else{
            cell.singleNameL.text = [NSString stringWithFormat:@"%@（未开启）",minstr([skillDic valueForKey:@"name"])];
        }

    }
    return cell;

}
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
//    selectIndex = indexPath.row;
//    [tableView reloadData];
    if (self.block) {
        if (indexPath.row == 0) {
            self.block(@{});
            [self doReturn];

        }else{
            NSDictionary *dic = infoArray[indexPath.row];
            NSDictionary *skillDic = [dic valueForKey:@"skill"];
//            if ([minstr([dic valueForKey:@"switch"]) isEqual:@"1"]) {
            self.block(skillDic);
            [self doReturn];
//            }else{
//                [MBProgressHUD showError:@"请到“我的-我的技能”中开启后添加"];
//            }
        }

    }
}

/*
#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
*/

@end
