//
//  DynamicDetailVC.m
//  yunbaolive
//
//  Created by ybRRR on 2019/11/15.
//  Copyright © 2019 cat. All rights reserved.
//

#import "DynamicDetailVC.h"
#import "DynamicDetailHeaderView.h"
#import "commentModel.h"
#import "DynamicCommentCell.h"
#import "HPGrowingTextView.h"
#import "twEmojiView.h"
@interface DynamicDetailVC ()<UITableViewDelegate, UITableViewDataSource,HPGrowingTextViewDelegate,twEmojiViewDelegate,dtcommCellDelegate,dtHeaderDelegate>
{
    NSInteger pageIndex;
    UILabel *nothingLabel;
    UIButton *finish;
    twEmojiView *_emojiV;
    BOOL isReply;//判断是否是回复
    NSMutableArray *_atArray;                                        //@用户的uid和uname数组

}
@property (nonatomic, strong)UITableView *tableview;
@property (nonatomic, strong)DynamicDetailHeaderView *tableTopHeader;
@property(nonatomic,strong)NSMutableArray *itemsarray;//评论列表
@property(nonatomic,strong)UIView *toolBar;//评论困底部view
@property(nonatomic,strong)HPGrowingTextView *textField;//评论框
@property(nonatomic,copy)NSString *parentid;//回复的评论ID
@property(nonatomic,copy)NSString *commentid;//回复的评论commentid
@property(nonatomic,copy)NSString *touid;//回复的评论UID

@end

@implementation DynamicDetailVC


-(void)pushmessage{
    if ([[Config getOwnID] intValue] < 0) {
        [_textField resignFirstResponder];
//        self.youkedenglu(nil);
        [PublicObj warnLogin];
        return;
    }
    
    
    /*
     parentid  回复的评论ID
     commentid 回复的评论commentid
     touid     回复的评论UID
     如果只是评论 这三个传0
     */
    if (_textField.text.length == 0 || _textField.text == NULL || _textField.text == nil || [_textField.text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]].length == 0) {
        [MBProgressHUD showError:YZMsg(@"请添加内容后再尝试")];
        return;
    }
     NSString *sendtouid = [NSString stringWithFormat:@"%@",_touid];
     NSString *sendcommentid = [NSString stringWithFormat:@"%@",_commentid];
     NSString *sendparentid = [NSString stringWithFormat:@"%@",_parentid];
     NSString *path = [NSString stringWithFormat:@"%@",_textField.text];
    
//    [self hideself];
//    [self endEditing:YES];
    
    NSString *at_json = @"";
    //转json、去除空格、回车
    if (_atArray.count>0) {
        NSData *jsonData = [NSJSONSerialization dataWithJSONObject:_atArray options:NSJSONWritingPrettyPrinted error:nil];
        at_json = [[NSString alloc]initWithData:jsonData encoding:NSUTF8StringEncoding];
        at_json = [at_json stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
        at_json = [at_json stringByReplacingOccurrencesOfString:@" " withString:@""];
        at_json = [at_json stringByReplacingOccurrencesOfString:@"\n" withString:@""];
    }
    NSDictionary *parDic = @{
        @"uid":[Config getOwnID],
        @"token":[Config getOwnToken],
        @"touid":sendtouid,
        @"dynamicid":_dtmodel.dyID,
        @"commentid":sendcommentid,
        @"parentid":sendparentid,
        @"content":path,
        @"type":@"0",
        @"voice":@"",
        @"length":@""
    };
        YBWeakSelf;
        [YBToolClass postNetworkWithUrl:@"Dynamic.setComment" andParameter:parDic success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
            if (code == 0) {
                
                _textField.text = @"";
                _textField.placeholder = YZMsg(@"说点什么...");
                //论完后 把状态清零
//                _touid = _hostid;
                _parentid = @"0";
                _commentid = @"0";
                
                [MBProgressHUD showSuccess:@"评论成功"];
//                lastCommentID = @"0";
                [weakSelf reloaddata:@""];
    //            NSDictionary *infoDic = [info firstObject];
                //刷新评论数
    //            int allcomments = [[NSString stringWithFormat:@"%@",[infoDic valueForKey:@"comments"]] intValue];
    //            weakSelf.allCommentLabels.text = [NSString stringWithFormat:@"%d %@",allcomments,YZMsg(@"评论")];
    //            weakSelf.talkCount([NSString stringWithFormat:@"%@",[infoDic valueForKey:@"comments"]] );
            }else{
                [MBProgressHUD showError:msg];
            }

        } fail:^{
            
        }];

//    NSString *url = [purl stringByAppendingFormat:@"/?service=Dynamic.setComment&dynamicid=%@&content=%@&uid=%@&token=%@&touid=%@&commentid=%@&parentid=%@",_dtmodel.dyID,path,[Config getOwnID],[Config getOwnToken],sendtouid,sendcommentid,sendparentid];
//
//    //url = [url stringByAddingPercentEscapesUsingEncoding:NSUTF8StringEncoding];
//    url = [url stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLQueryAllowedCharacterSet]];
//    YBWeakSelf;
//    [YBNetworking postWithUrl:url Dic:nil Suc:^(NSDictionary *data, NSString *code, NSString *msg) {
//        if ([code isEqual:@"0"]) {
//
//            _textField.text = @"";
//            _textField.placeholder = YZMsg(@"说点什么...");
//            //论完后 把状态清零
////            _touid = _hostid;
//            _parentid = @"0";
//            _commentid = @"0";
//
//            [MBProgressHUD showSuccess:@"评论成功"];
//            [_atArray removeAllObjects];
//            NSDictionary *info = [[data valueForKey:@"info"] firstObject];
//            //刷新评论数
//            int allcomments = [[NSString stringWithFormat:@"%@",[info valueForKey:@"comments"]] intValue];
////            weakSelf.allCommentLabels.text = [NSString stringWithFormat:@"%d %@",allcomments,YZMsg(@"评论")];
////            self.talkCount([NSString stringWithFormat:@"%@",[info valueForKey:@"comments"]] );
//        }else{
//             [MBProgressHUD showError:minstr([data valueForKey:@"msg"])];
//        }
//    } Fail:nil];
    
}

#pragma mark -------请求数据------------
-(void)reloaddata:(NSString *)from{
    _textField.text = @"";
    _textField.placeholder = @"说点什么...";
    NSDictionary *parameterDic = @{
                                   @"uid":[Config getOwnID],
                                   @"dynamicid":self.dtmodel.dyID,
                                   @"p":@(pageIndex),
                                   };

    YBWeakSelf;
    [YBToolClass postNetworkWithUrl:@"Dynamic.getComments" andParameter:parameterDic success:^(int code, id  _Nonnull info, NSString * _Nonnull msg) {
        [MBProgressHUD hideHUD];
        if(code == 0) {
            NSArray *datainfo = info;
            if (datainfo.count >0) {
                NSDictionary *infos = [datainfo firstObject];
                NSArray *commentlist = [infos valueForKey:@"commentlist"];
                
                NSString *allcomments = [NSString stringWithFormat:@"%@",[infos valueForKey:@"comments"]];
                [_tableTopHeader updataComments:allcomments];
                //weakSelf.allCommentLabels.text = [NSString stringWithFormat:@"%d %@",allcomments,YZMsg(@"评论")];
                if (pageIndex == 1) {
                    [_itemsarray removeAllObjects];
                }
                for (NSDictionary *dic in commentlist) {
                    [_itemsarray addObject:[dic mutableCopy]];
                }
                if (_itemsarray.count == 0) {
                    nothingLabel.hidden = NO;
                }else{
                    nothingLabel.hidden = YES;
                }
                if (commentlist.count == 0) {
                    [weakSelf.tableview.mj_footer endRefreshingWithNoMoreData];
                }else{
                    [weakSelf.tableview.mj_footer endRefreshing];
                }
                [weakSelf.tableview.mj_header endRefreshing];

                [weakSelf.tableview reloadData];
                if (self.reloadEvent) {
                    self.reloadEvent(NO);
                }

            }else{
                if (pageIndex == 1) {
                    nothingLabel.hidden = NO;

                }else{
                    nothingLabel.hidden = YES;

                }
                [weakSelf.tableview.mj_header endRefreshing];
                [weakSelf.tableview.mj_footer endRefreshingWithNoMoreData];
            }
        }else{
            [MBProgressHUD showError:msg];
        }
    } fail:^{
        [weakSelf.tableview.mj_footer endRefreshing];
    }];

}

- (void)viewDidLoad {
    
    [super viewDidLoad];
    self.titleL.text = YZMsg(@"动态详情");
    _itemsarray = [NSMutableArray array];
    pageIndex = 1;
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(keyboardWillShow:)
                                                 name:UIKeyboardWillShowNotification
                                               object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(keyboardWillHide:)
                                                 name:UIKeyboardWillHideNotification
                                               object:nil];

    [self creatUI];
    [self reloaddata:@""];
}

-(UIView *)tableTopHeader{
    if (!_tableTopHeader) {
        YBWeakSelf;
        _tableTopHeader = [[DynamicDetailHeaderView alloc]initWithFrame:CGRectMake(0, 0, _window_width, self.dtmodel.rowH+35)];
        [_tableTopHeader setModelData:self.dtmodel];
        _tableTopHeader.delegate =self;
        _tableTopHeader.delDtEvent = ^(NSString * _Nonnull dtId) {
            
            [weakSelf deleteDtWithId:dtId];

        };
    }
    return _tableTopHeader;

}

-(void)creatUI{
    
    CGRect tabFrame = CGRectMake(0, 64+statusbarHeight, _window_width, _window_height-64-statusbarHeight-ShowDiff-50);
    _tableview = [[UITableView alloc]initWithFrame:tabFrame style:UITableViewStylePlain];
    _tableview.delegate   = self;
    _tableview.dataSource = self;
    _tableview.separatorStyle = UITableViewCellSeparatorStyleNone;
    _tableview.backgroundColor = [UIColor whiteColor];//Black_Cor;//RGB(248, 248, 248);
    _tableview.layer.masksToBounds = YES;
    _tableview.showsVerticalScrollIndicator = NO;
    _tableview.estimatedRowHeight = 250.0;
    _tableview.estimatedSectionHeaderHeight = 0;
    _tableview.estimatedSectionFooterHeight = 0;
    UIView *spaceView = [[UIView alloc]initWithFrame:CGRectMake(0, _tableview.bottom-12, _window_width, 15)];
    spaceView.backgroundColor = _tableview.backgroundColor;
    [self.view addSubview:spaceView];
    [self.view addSubview:_tableview];
    
    
    _tableview.tableHeaderView = self.tableTopHeader;
    _tableview.tableHeaderView.frame = CGRectMake(0, 0, _window_width, self.dtmodel.rowH+35);

    if (@available(iOS 11.0,*)) {
        _tableview.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    }else {
        self.automaticallyAdjustsScrollViewInsets = NO;
    }

    nothingLabel = [[UILabel alloc]initWithFrame:CGRectMake(0, self.dtmodel.rowH+50, _window_width, 20)];
    nothingLabel.font = [UIFont systemFontOfSize:13];
    nothingLabel.text = @"暂无评论，快来抢沙发吧";
    nothingLabel.textColor = RGB_COLOR(@"#969696", 1);
    nothingLabel.textAlignment = NSTextAlignmentCenter;
    nothingLabel.backgroundColor =[UIColor whiteColor];
    nothingLabel.hidden = YES;
    [_tableview addSubview:nothingLabel];

    
    _toolBar = [[UIView alloc]initWithFrame:CGRectMake(0,_window_height - 50-ShowDiff, _window_width, 50+ShowDiff)];
    _toolBar.backgroundColor = RGB_COLOR(@"#f4f5f6", 1);//RGB(248, 248, 248);
    
    //_toolBar顶部横线 和 顶部 view分割开
    UILabel *lineso = [[UILabel alloc]initWithFrame:CGRectMake(0,0,_window_width,1)];
    lineso.backgroundColor = Line_Cor;//[UIColor groupTableViewBackgroundColor];
    [_toolBar addSubview:lineso];

    //设置输入框
    UIView *vc  = [[UIView alloc]initWithFrame:CGRectMake(0, 0, 20, 20)];
    vc.backgroundColor = [UIColor clearColor];
    _textField = [[HPGrowingTextView alloc]initWithFrame:CGRectMake(10,8, _window_width - 68, 34)];
    _textField.layer.masksToBounds = YES;
    _textField.layer.cornerRadius = 17;
    _textField.font = SYS_Font(16);
    _textField.placeholder = YZMsg(@"说点什么...");
    _textField.textColor = GrayText;
    _textField.placeholderColor = GrayText;
    _textField.delegate = self;
    _textField.returnKeyType = UIReturnKeySend;
    _textField.enablesReturnKeyAutomatically = YES;
    
    _textField.internalTextView.textContainer.lineBreakMode = NSLineBreakByTruncatingHead;
    _textField.internalTextView.textContainer.maximumNumberOfLines = 1;
    
    /**
     * 由于 _textField 设置了contentInset 后有色差，在_textField后添
     * 加一个背景view并把_textField设置clearColor
     */
    _textField.contentInset = UIEdgeInsetsMake(2, 10, 2, 10);
    _textField.backgroundColor = [UIColor clearColor];
    UIView *tv_bg = [[UIView alloc]initWithFrame:_textField.frame];
    tv_bg.backgroundColor = [UIColor whiteColor];
    tv_bg.layer.masksToBounds = YES;
    tv_bg.layer.cornerRadius = _textField.layer.cornerRadius;
    [_toolBar addSubview:tv_bg];
    [_toolBar addSubview:_textField];
    
    //发送按钮
    finish = [UIButton buttonWithType:0];
    finish.frame = CGRectMake(_window_width - 44,8,34,34);
    [finish setImage:[UIImage imageNamed:@"chat_face.png"] forState:0];
    [finish addTarget:self action:@selector(atFrends) forControlEvents:UIControlEventTouchUpInside];
    [_toolBar addSubview:finish];
    
    _emojiV = [[twEmojiView alloc]initWithFrame:CGRectMake(0, _window_height, _window_width, EmojiHeight+ShowDiff)];
    _emojiV.delegate = self;
    [self.view addSubview:_emojiV];
    [self.view addSubview:_toolBar];
    

    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self
     action:@selector(hideTextField)];
    tap.cancelsTouchesInView = NO; //切记,否则cell不能点击 ,collectionview同样如此
    [_tableview addGestureRecognizer:tap];
    
}
-(void)atFrends {
    [_textField resignFirstResponder];

    LiveUser *userInfo = [Config myProfile];
       if ([userInfo.isVIp intValue]==1) {
          [UIView animateWithDuration:0.3 animations:^{
              _emojiV.frame = CGRectMake(0, _window_height - (EmojiHeight+ShowDiff), _window_width, EmojiHeight+ShowDiff);
              _toolBar.frame = CGRectMake(0, _emojiV.y - 50, _window_width, 50);
          }];
       }else{
           YBWeakSelf;
              [UIView animateWithDuration:0.1 animations:^{
                 weakSelf.toolBar.frame = CGRectMake(0, _window_height - 50-statusbarHeight, _window_width, 50+statusbarHeight);
                  _emojiV.frame = CGRectMake(0, _window_height, _window_width, EmojiHeight+ShowDiff);

              }];
           
           PlayTJAlert * pAlert =(PlayTJAlert *)[[[NSBundle mainBundle] loadNibNamed:@"PlayTJAlert" owner:nil options:nil] lastObject];
           __block PlayTJAlert *weakpAlert = pAlert;
           pAlert.frame = CGRectMake(0, 0, Screen_width, Screen_height);
           [[UIApplication sharedApplication].keyWindow addSubview:pAlert];
           pAlert.type = 1;
           pAlert.infolab.text = @"未开通vip权限";
           [pAlert.shareBtn setTitle:@"取消" forState:UIControlStateNormal];
           pAlert.shareimg.hidden = YES;
           pAlert.sharetoplab.hidden = YES;
           pAlert.shareBomlab.hidden = YES;
           pAlert.ShareBlock = ^{
             //消息
                [weakpAlert removeFromSuperview];
           };
           pAlert.vipBlock = ^{
               NSString * webUrl = [NSString stringWithFormat:@"%@wap/funpay/buyvips?uid=%@&token=%@&mobile=%@",h5url,[Config getOwnID],[Config getOwnToken],[Config getphoneNubmer]];
               YBWebViewController *VC = [[YBWebViewController alloc]init];
               VC.titles =@"充值";
               VC.urls = webUrl;
               VC.itemID = @"1000";
               [[MXBADelegate sharedAppDelegate] pushViewController:VC animated:YES];
               [weakpAlert removeFromSuperview];
           };
           pAlert.closeBlock = ^{
               [weakpAlert removeFromSuperview];
           };

       }

}

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    
    return self.itemsarray.count;
}
-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    [self.tableview deselectRowAtIndexPath:indexPath animated:NO];
    DynamicCommentCell *cell = [tableView dequeueReusableCellWithIdentifier:@"DynamicCommentCell"];
    if (!cell) {
        cell = [[[NSBundle mainBundle] loadNibNamed:@"DynamicCommentCell" owner:nil options:nil] lastObject];
    }
    cell.model = [[commentModel alloc]initWithDic:_itemsarray[indexPath.row]];
    cell.delegate = self;
    cell.curIndex = indexPath;
    return cell;
}

-(UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section{
    return nil;//self.tableTopHeader
}
-(CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section{
   
    return 0.01;
}

- (UIView *)tableView:(UITableView *)tableView viewForFooterInSection:(NSInteger)section {
    return nil;
}
- (CGFloat)tableView:(UITableView *)tableView heightForFooterInSection:(NSInteger)section {
    return 0.01;
}
-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
     [self.tableview deselectRowAtIndexPath:indexPath animated:NO];
    NSDictionary *subdic = _itemsarray[indexPath.row];
    NSDictionary *userinfo = [subdic valueForKey:@"userinfo"];

    _touid = [NSString stringWithFormat:@"%@",[userinfo valueForKey:@"id"]];
    if ([_touid isEqual:[Config getOwnID]]) {
        return;
    }

    [_textField becomeFirstResponder];
    NSString *path = [NSString stringWithFormat:@"%@给:%@",YZMsg(@"回复"),[userinfo valueForKey:@"user_nicename"]];
    _textField.placeholder = path;
    _parentid = [NSString stringWithFormat:@"%@",[subdic valueForKey:@"id"]];
    _commentid = [NSString stringWithFormat:@"%@",[subdic valueForKey:@"commentid"]];
    isReply = YES;
    
}
-(void)pushDetails:(NSDictionary *)commentdic{
    NSDictionary *userinfo = [commentdic valueForKey:@"userinfo"];

    NSString *idddddddd = [NSString stringWithFormat:@"%@",[userinfo valueForKey:@"id"]];
    if ([idddddddd isEqual:[Config getOwnID]]) {
        return;
    }
    [_textField becomeFirstResponder];
    NSString *path = [NSString stringWithFormat:@"%@给:%@",YZMsg(@"回复"),[userinfo valueForKey:@"user_nickname"]];
    _textField.placeholder = path;
    _parentid = [NSString stringWithFormat:@"%@",[commentdic valueForKey:@"id"]];
    _commentid = [NSString stringWithFormat:@"%@",[commentdic valueForKey:@"cid"]];
    _touid = idddddddd;
}

#pragma mark cell代理方法
//这个地方找到点赞的字典，在数组中删除再重新插入 处理点赞
-(void)makeLikeRloadList:(NSString *)commectid andLikes:(NSString *)likes islike:(NSString *)islike{

    int numbers = 0;
    for (int i=0; i<_itemsarray.count; i++) {
        NSMutableDictionary *subdic = _itemsarray[i];
        NSString *parentid = [NSString stringWithFormat:@"%@",[subdic valueForKey:@"id"]];
        if ([parentid isEqual:commectid]) {
            [subdic setObject:likes forKey:@"likes"];
            [subdic setObject:islike forKey:@"islike"];

            numbers = i;
            break;
        }
    }
    [_tableview reloadRowsAtIndexPaths:@[[NSIndexPath indexPathForRow:numbers inSection:0]] withRowAnimation:UITableViewRowAnimationNone];
}

#pragma mark - 输入框代理事件
- (void)growingTextView:(HPGrowingTextView *)growingTextView willChangeHeight:(float)height {
    _textField.height = height;
}

- (BOOL)growingTextViewShouldReturn:(HPGrowingTextView *)growingTextView {
    [_textField resignFirstResponder];
//    [self pushmessage];
    return YES;
}

- (BOOL)growingTextView:(HPGrowingTextView *)growingTextView shouldChangeTextInRange:(NSRange)range replacementText:(NSString *)text {
    if ([text isEqualToString:@""]) {
        NSRange selectRange = growingTextView.selectedRange;
        if (selectRange.length > 0) {
            //用户长按选择文本时不处理
            return YES;
        }
        
        // 判断删除的是一个@中间的字符就整体删除
        NSMutableString *string = [NSMutableString stringWithString:growingTextView.text];
        NSArray *matches = [self findAllAt];
        
        BOOL inAt = NO;
        NSInteger index = range.location;
        for (NSTextCheckingResult *match in matches) {
            NSRange newRange = NSMakeRange(match.range.location + 1, match.range.length - 1);
            if (NSLocationInRange(range.location, newRange)) {
                inAt = YES;
                index = match.range.location;
                [string replaceCharactersInRange:match.range withString:@""];
                break;
            }
        }
        
        if (inAt) {
            growingTextView.text = string;
            growingTextView.selectedRange = NSMakeRange(index, 0);
            return NO;
        }
    }
    
    //判断是回车键就发送出去
    if ([text isEqualToString:@"\n"]) {
        [self pushmessage];
        return NO;
    }
    
    return YES;
}

- (void)growingTextViewDidChange:(HPGrowingTextView *)growingTextView {
    UITextRange *selectedRange = growingTextView.internalTextView.markedTextRange;
    NSString *newText = [growingTextView.internalTextView textInRange:selectedRange];
    
    if (newText.length < 1) {
        // 高亮输入框中的@
        UITextView *textView = _textField.internalTextView;
        NSRange range = textView.selectedRange;
        
        NSMutableAttributedString *string = [[NSMutableAttributedString alloc] initWithString:textView.text              attributes:@{NSForegroundColorAttributeName:GrayText,NSFontAttributeName:[UIFont systemFontOfSize:16]}];
        
        NSArray *matches = [self findAllAt];
        
        for (NSTextCheckingResult *match in matches) {
            [string addAttribute:NSForegroundColorAttributeName value:AtCol range:NSMakeRange(match.range.location, match.range.length - 1)];
        }
        
        textView.attributedText = string;
        textView.selectedRange = range;
    }
    
    if (growingTextView.text.length >0) {
        NSString *theLast = [growingTextView.text substringFromIndex:[growingTextView.text length]-1];
        if ([theLast isEqual:@"@"]) {
            //去掉手动输入的  @
            NSString *end_str = [growingTextView.text substringToIndex:growingTextView.text.length-1];
            _textField.text = end_str;
            [self atFrends];
        }
    }
    
}

- (void)growingTextViewDidChangeSelection:(HPGrowingTextView *)growingTextView {
    // 光标不能点落在@词中间
    NSRange range = growingTextView.selectedRange;
    if (range.length > 0) {
        // 选择文本时可以
        return;
    }
    
    NSArray *matches = [self findAllAt];
    
    for (NSTextCheckingResult *match in matches) {
        NSRange newRange = NSMakeRange(match.range.location + 1, match.range.length - 1);
        if (NSLocationInRange(range.location, newRange)) {
            growingTextView.internalTextView.selectedRange = NSMakeRange(match.range.location + match.range.length, 0);
            break;
        }
    }
}

#pragma mark - Private
- (NSArray<NSTextCheckingResult *> *)findAllAt {
    // 找到文本中所有的@
    NSString *string = _textField.text;
    NSRegularExpression *regex = [NSRegularExpression regularExpressionWithPattern:kATRegular options:NSRegularExpressionCaseInsensitive error:nil];
    NSArray *matches = [regex matchesInString:string options:NSMatchingReportProgress range:NSMakeRange(0, [string length])];
    return matches;
}

#pragma mark - Emoji 代理
-(void)sendimage:(NSString *)str {
    if ([str isEqual:@"msg_del"]) {
        [_textField.internalTextView deleteBackward];
    }else {
        [_textField.internalTextView insertText:str];
    
    }
}
-(void)clickSendEmojiBtn {
    
    //    [self prepareTextMessage:_toolBarContainer.toolbar.textView.text];
//    [self pushmessage];
}
#pragma mark -- 获取键盘高度
- (void)keyboardWillShow:(NSNotification *)aNotification {
    LiveUser *userInfo = [Config myProfile];
    if ([userInfo.isVIp intValue]==1) {
        //获取键盘的高度
           NSDictionary *userInfo = [aNotification userInfo];
           NSValue *aValue = [userInfo objectForKey:UIKeyboardFrameEndUserInfoKey];
           CGRect keyboardRect = [aValue CGRectValue];
           CGFloat height = keyboardRect.origin.y;
           CGFloat yyyy = keyboardRect.size.height;
           _toolBar.frame = CGRectMake(0, height - 50, _window_width, 50);
           _emojiV.frame = CGRectMake(0, _window_height, _window_width, EmojiHeight+ShowDiff);
    }else{
        [self hideTextField];
        PlayTJAlert * pAlert =(PlayTJAlert *)[[[NSBundle mainBundle] loadNibNamed:@"PlayTJAlert" owner:nil options:nil] lastObject];
        __block PlayTJAlert *weakpAlert = pAlert;
        pAlert.frame = CGRectMake(0, 0, Screen_width, Screen_height);
        [[UIApplication sharedApplication].keyWindow addSubview:pAlert];
        pAlert.type = 1;
        pAlert.infolab.text = @"未开通vip权限";
        [pAlert.shareBtn setTitle:@"取消" forState:UIControlStateNormal];
        pAlert.shareimg.hidden = YES;
        pAlert.sharetoplab.hidden = YES;
        pAlert.shareBomlab.hidden = YES;
        pAlert.ShareBlock = ^{
          //消息
             [weakpAlert removeFromSuperview];
        };
        pAlert.vipBlock = ^{
            NSString * webUrl = [NSString stringWithFormat:@"%@wap/funpay/buyvips?uid=%@&token=%@&mobile=%@",h5url,[Config getOwnID],[Config getOwnToken],[Config getphoneNubmer]];
            YBWebViewController *VC = [[YBWebViewController alloc]init];
            VC.titles =@"充值";
            VC.urls = webUrl;
            VC.itemID = @"1000";
            [[MXBADelegate sharedAppDelegate] pushViewController:VC animated:YES];
            [weakpAlert removeFromSuperview];
        };
        pAlert.closeBlock = ^{
            [weakpAlert removeFromSuperview];
        };

    }

}
- (void)keyboardWillHide:(NSNotification *)aNotification {
    YBWeakSelf;
    [UIView animateWithDuration:0.1 animations:^{
       weakSelf.toolBar.frame = CGRectMake(0, _window_height - 50-statusbarHeight, _window_width, 50+statusbarHeight);
        _emojiV.frame = CGRectMake(0, _window_height, _window_width, EmojiHeight+ShowDiff);

    }];
    
}
- (void)reloadCurCell:(commentModel *)model andIndex:(NSIndexPath *)curIndex andReplist:(NSArray *)list{
    for (int i = 0; i < _itemsarray.count; i++) {
        NSMutableDictionary *muDic = _itemsarray[i];
        if ([minstr([muDic valueForKey:@"id"]) isEqual:model.parentid]) {
            [muDic setObject:list forKey:@"replylist"];
//            mol.replyList = list;
//            DLog(@"-------%@",mol.replyList);
////            [_modelarray removeObject:mol];
//            [_modelarray replaceObjectAtIndex:i withObject:model];
            break;
        }
    }
    [_tableview reloadRowsAtIndexPaths:@[curIndex] withRowAnimation:UITableViewRowAnimationNone];
}

//隐藏键盘
-(void)hideTextField{
    [_textField resignFirstResponder];
}

//删除动态
-(void)deleteDtWithId:(NSString *)dtId{
    UIAlertController *alertControl = [UIAlertController alertControllerWithTitle:nil message:@"确定删除此条动态？" preferredStyle:UIAlertControllerStyleAlert];
    UIAlertAction *sure = [UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:^(UIAlertAction * _Nonnull action) {
        
    }];
    UIAlertAction *cancel = [UIAlertAction actionWithTitle:@"确定" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        
        NSDictionary *parmateDic = @{@"uid":[Config getOwnID],
                                     @"token":[Config getOwnToken],
                                     @"dynamicid":dtId
        };
        NSString *url = [purl stringByAppendingFormat:@"?service=Dynamic.del"];
        
        [YBNetworking postWithUrl:url Dic:parmateDic Suc:^(NSDictionary *data, NSString *code, NSString *msg) {
            if ([code isEqual:@"0"]) {
                [MBProgressHUD showError:@"删除成功"];
                [[MXBADelegate sharedAppDelegate]popViewController:YES];
            }
        } Fail:^(id fail) {
            [MBProgressHUD showError:@"删除失败"];

        }];

        
        
    }];
    [alertControl addAction:sure];
    [alertControl addAction:cancel];
    [[[MXBADelegate sharedAppDelegate]topViewController]presentViewController:alertControl animated:YES completion:nil];

}
-(void)dtHeaderReloadData:(BOOL)isreload
{
    if (self.reloadEvent) {
        self.reloadEvent(NO);
    }
}
@end
