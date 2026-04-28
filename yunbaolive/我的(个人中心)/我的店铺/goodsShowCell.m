//
//  goodsShowCell.m
//  yunbaolive
//
//  Created by IOS1 on 2019/8/30.
//  Copyright © 2019 cat. All rights reserved.
//

#import "goodsShowCell.h"
#import "GoodsDetailViewController.h"
@implementation goodsShowCell

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}
- (void)setModel:(RelationGoodsModel *)model{
    _model = model;
    [_thumbImgV sd_setImageWithURL:[NSURL URLWithString:_model.thumb]];
    _nameL.text = _model.name;
    _priceL.text = [NSString stringWithFormat:@"¥%@",_model.price];
    if (_model.old_price.length > 0) {
        _priceOldL.text = [NSString stringWithFormat:@"¥%@",_model.old_price];
    }else{
        _priceOldL.text = @"";
    }
    if ([_model.issale isEqual:@"1"]) {
        [_setBtn setTitle:@"已添加" forState:0];
        [_setBtn setTitleColor:RGB_COLOR(@"#C8C8C8", 1) forState:0];
        _setBtn.layer.borderColor = RGB_COLOR(@"#C8C8C8", 1).CGColor;
    }else{
        [_setBtn setTitle:@"添加" forState:0];
        [_setBtn setTitleColor:normalColors forState:0];
        _setBtn.layer.borderColor = normalColors.CGColor;
    }

}
- (IBAction)setBtnClick:(id)sender {
    if (_model.goosdType == 3 || _model.goosdType == 1) {
        //增删在售商品
        NSString *saleStr;
        if (_model.goosdType == 1) {
            saleStr = @"0";
        }else{
            if ([_model.issale isEqual:@"1"]) {
                saleStr = @"0";
            }else{
                saleStr = @"1";
            }
        }
        [YBToolClass postNetworkWithUrl:@"Shop.SetSale" andParameter:@{@"goodsid":_model.goodsid,@"issale":saleStr} success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
            [MBProgressHUD showError:msg];
            if (code == 0) {
//                NSDictionary *infoDic = [info firstObject];
                _model.issale = saleStr;
                if (_model.goosdType == 1) {
                    if (self.delegate) {
                        [self.delegate removeThisGoods:_model];
                    }
                }else{
                    if ([_model.issale isEqual:@"1"]) {
                        [_setBtn setTitle:@"已添加" forState:0];
                        [_setBtn setTitleColor:RGB_COLOR(@"#C8C8C8", 1) forState:0];
                        _setBtn.layer.borderColor = RGB_COLOR(@"#C8C8C8", 1).CGColor;
                    }else{
                        [_setBtn setTitle:@"添加" forState:0];
                        [_setBtn setTitleColor:normalColors forState:0];
                        _setBtn.layer.borderColor = normalColors.CGColor;
                    }
                }
            }
        } fail:^{
            
        }];
    }else{
        if (_model.goosdType == 2){
            [MBProgressHUD showMessage:@""];
            [YBToolClass postNetworkWithUrl:@"Shop.GetShopInfo" andParameter:@{@"touid":minstr(_model.goodsUserid)} success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
                [MBProgressHUD hideHUD];
                if (code == 0) {
                    NSDictionary *infoDic = [info firstObject];
                    GoodsDetailViewController *vc = [[GoodsDetailViewController alloc]init];
                    NSDictionary *goodsDic = @{@"id":_model.goodsid,@"type":_model.type,@"name":_model.name,@"des":_model.des,@"old_price":_model.old_price,@"price":_model.price,@"status":_model.status,@"thumb":_model.thumb,@"href":_model.href};
                    vc.goosDic = goodsDic;
                    vc.shopDic = infoDic;
                    vc.isFromGoods = YES;
                    vc.goodsNums = minstr([infoDic valueForKey:@"nums"]);
                    [[MXBADelegate sharedAppDelegate] pushViewController:vc animated:YES];
                }
            } fail:^{
                [MBProgressHUD hideHUD];

            }];

//            if ([_model.type isEqual:@"1"]) {
//                [YBToolClass openWXMiniProgram:_model.href];
//            }else{
//                [[UIApplication sharedApplication] openURL:[NSURL URLWithString:_model.href]];
//            }
        }
    }
}

@end
