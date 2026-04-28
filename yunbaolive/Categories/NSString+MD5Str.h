//
//  NSString+MD5Str.h
//  yunbaolive
//
//  Created by mac on 2020/7/23.
//  Copyright © 2020 cat. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <CommonCrypto/CommonDigest.h>
NS_ASSUME_NONNULL_BEGIN

@interface NSString (MD5Str)
+(NSString *)md5:(NSString *)string;
+(NSString *)gameNameChange:(NSString *)string;
+(NSString *)gameType:(NSString *)gamename;
@end

NS_ASSUME_NONNULL_END
