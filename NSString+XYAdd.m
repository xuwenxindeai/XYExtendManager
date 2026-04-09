//
//  NSString+XYBlock.m
//  XYExtentUtil
//
//  Created by XLee on 2021/8/9.
//

#import "NSString+XYAdd.h"

@implementation NSString (XYAdd)

- (CGSize)xy_sizeWithPreferWidth:(CGFloat)width
                            font:(UIFont *)font {
    
    if (!font) { return CGSizeZero; }
    NSDictionary *dict = @{NSFontAttributeName: font};
    
    return [self xy_sizeWithPreferWidth:width
                              attribute:dict];
}

- (CGSize)xy_sizeWithPreferWidth:(CGFloat)width
                       attribute:(NSDictionary *)attr {
    
    CGRect rect = [self boundingRectWithSize:
                   CGSizeMake(width, MAXFLOAT)
                                     options: NSStringDrawingUsesLineFragmentOrigin
                                  attributes:attr
                                     context:nil];
    
    CGFloat sizeWidth = ceilf(CGRectGetWidth(rect));
    CGFloat sizeHieght = ceilf(CGRectGetHeight(rect));
    return CGSizeMake(sizeWidth, sizeHieght);
}

- (CGSize)xy_sizeWithPreferHeight:(CGFloat)height
                             font:(UIFont *)font {
    
    if (!font) { return CGSizeZero; }

    NSDictionary *dict = @{NSFontAttributeName: font};

    return [self xy_sizeWithPreferHeight:height attribute:dict];
}

- (CGSize)xy_sizeWithPreferHeight:(CGFloat)height
                        attribute:(NSDictionary *)attr {
    
    CGRect rect = [self boundingRectWithSize:
                   CGSizeMake(MAXFLOAT, height)
                                     options:(NSStringDrawingUsesLineFragmentOrigin)
                                  attributes:attr
                                     context:nil];
    CGFloat sizeWidth = ceilf(CGRectGetWidth(rect));
    CGFloat sizeHieght = ceilf(CGRectGetHeight(rect));
    return CGSizeMake(sizeWidth, sizeHieght);
}

- (CGSize)xy_sizeWithWidth:(CGFloat)maxWidth
              withTextFont:(UIFont *)font
           withLineSpacing:(CGFloat)lineSpacing {
    
    CGSize maxSize = CGSizeMake(maxWidth, CGFLOAT_MAX);
    //段落样式
    NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
    [paragraphStyle setLineSpacing:lineSpacing];
    //计算文字尺寸
    return [self boundingRectWithSize:maxSize
                              options:NSStringDrawingUsesLineFragmentOrigin
                           attributes:@{NSFontAttributeName:font,
                                        NSParagraphStyleAttributeName:paragraphStyle}
                              context:nil].size;
}

- (CGSize)xy_sizeWithHeight:(CGFloat)maxHeight
               withTextFont:(UIFont *)font
            withLineSpacing:(CGFloat)lineSpacing {
    
    CGSize maxSize = CGSizeMake(CGFLOAT_MAX, maxHeight);
    //段落样式
    NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
    //设置行间距
    [paragraphStyle setLineSpacing:lineSpacing];
    //计算文字尺寸
    return [self boundingRectWithSize:maxSize
                              options:NSStringDrawingUsesLineFragmentOrigin
                           attributes:@{NSFontAttributeName:font,
                                        NSParagraphStyleAttributeName:paragraphStyle}
                              context:nil].size;
}

- (BOOL)xy_containsString:(NSString *)string {
    
    if (string == nil) return NO;
    return [self rangeOfString:string].location != NSNotFound;
}

- (BOOL)xy_containsEmoji {
    
    __block BOOL returnValue = NO;
    [self enumerateSubstringsInRange:NSMakeRange(0, [self length])
                             options:NSStringEnumerationByComposedCharacterSequences
                          usingBlock:^(NSString *substring, NSRange substringRange, NSRange enclosingRange, BOOL *stop) {
        
       const unichar hs = [substring characterAtIndex:0];
       if (0xd800 <= hs && hs <= 0xdbff) {
           if (substring.length > 1) {
               const unichar ls = [substring characterAtIndex:1];
               const int uc = ((hs - 0xd800) * 0x400) + (ls - 0xdc00) + 0x10000;
               if (0x1d000 <= uc && uc <= 0x1f77f) {
                   returnValue = YES;
               }
           }
       } else if (substring.length > 1) {
           const unichar ls = [substring characterAtIndex:1];
           if (ls == 0x20e3) {
               returnValue = YES;
           }
       } else {
           if (0x2100 <= hs && hs <= 0x27ff) {
               returnValue = YES;
           } else if (0x2B05 <= hs && hs <= 0x2b07) {
               returnValue = YES;
           } else if (0x2934 <= hs && hs <= 0x2935) {
               returnValue = YES;
           } else if (0x3297 <= hs && hs <= 0x3299) {
               returnValue = YES;
           } else if (hs == 0xa9 || hs == 0xae || hs == 0x303d || hs == 0x3030 || hs == 0x2b55 || hs == 0x2b1c || hs == 0x2b1b || hs == 0x2b50) {
               returnValue = YES;
           }
       }
   }];
   return returnValue;
}

- (NSString *)xy_stringByTrim {
    
    NSCharacterSet *set = [NSCharacterSet whitespaceAndNewlineCharacterSet];
    return [self stringByTrimmingCharactersInSet:set];
}

- (NSString *)xy_firstCharLower {
    
    if (self.length == 0) return self;
    NSMutableString *string = [NSMutableString string];
    [string appendString:[NSString stringWithFormat:@"%c", [self characterAtIndex:0]].lowercaseString];
    if (self.length >= 2) [string appendString:[self substringFromIndex:1]];
    return string;
}

- (NSString *)xy_firstCharUpper {
    
    if (self.length == 0) return self;
    NSMutableString *string = [NSMutableString string];
    [string appendString:[NSString stringWithFormat:@"%c", [self characterAtIndex:0]].uppercaseString];
    if (self.length >= 2) [string appendString:[self substringFromIndex:1]];
    return string;
}

- (NSString *)xy_underlineFromCamel {
    
    if (self.length == 0) return self;
    NSMutableString *string = [NSMutableString string];
    for (NSUInteger i = 0; i<self.length; i++) {
        unichar c = [self characterAtIndex:i];
        NSString *cString = [NSString stringWithFormat:@"%c", c];
        NSString *cStringLower = [cString lowercaseString];
        if ([cString isEqualToString:cStringLower]) {
            [string appendString:cStringLower];
        } else {
            [string appendString:@"_"];
            [string appendString:cStringLower];
        }
    }
    return string;
}

- (NSString *)xy_camelFromUnderline {
    
    if (self.length == 0) return self;
    NSMutableString *string = [NSMutableString string];
    NSArray *cmps = [self componentsSeparatedByString:@"_"];
    for (NSUInteger i = 0; i<cmps.count; i++) {
        NSString *cmp = cmps[i];
        if (i && cmp.length) {
            [string appendString:[NSString stringWithFormat:@"%c", [cmp characterAtIndex:0]].uppercaseString];
            if (cmp.length >= 2) [string appendString:[cmp substringFromIndex:1]];
        } else {
            [string appendString:cmp];
        }
    }
    return string;
}

- (id)xy_jsonStringToId {
    
    if (!self || self.length == 0) { return nil; }
    NSData *data = [self dataUsingEncoding:NSUTF8StringEncoding];
    return [NSJSONSerialization JSONObjectWithData:data
                                           options:NSJSONReadingMutableContainers error:nil];
}

- (NSString *)xy_jsonStringWithId:(id)objc {
    
    if (!self) return nil;
    NSError* error = nil;
    NSData* jsonData = [NSJSONSerialization dataWithJSONObject:objc
                                                       options:0
                                                         error:&error];
    if (error) { return nil; }
    return [[NSString alloc] initWithData:jsonData
                                 encoding:NSUTF8StringEncoding];
}

- (NSString *)xy_documentFile {
    
    NSString * docsdir = [NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) objectAtIndex:0];
    return [self createFilePath:[docsdir stringByAppendingPathComponent:self]];
}

- (NSString *)xy_cacheFile {
    
  NSString * docsdir = [NSSearchPathForDirectoriesInDomains(NSCachesDirectory, NSUserDomainMask, YES) objectAtIndex:0];
  return [self createFilePath:[docsdir stringByAppendingPathComponent:self]];
}

- (NSString *)createFilePath:(NSString *)filePath {
    
    NSFileManager *fileManager = [NSFileManager defaultManager];
    BOOL isDir = NO;
    // fileExistsAtPath 判断一个文件或目录是否有效，isDirectory判断是否一个目录
    BOOL existed = [fileManager fileExistsAtPath:filePath
                                     isDirectory:&isDir];
    if ( !(isDir == YES && existed == YES) ) {
        // 在 Document 目录下创建一个 head 目录
        [fileManager createDirectoryAtPath:filePath
               withIntermediateDirectories:YES
                                attributes:nil
                                     error:nil];
    }
    return filePath;
}

- (NSString *)xy_stringByPaddingTheLeftToLength:(NSUInteger)newLength
                                     withString:(NSString *)padString
                                startingAtIndex:(NSUInteger) padIndex {
    if ([self length] <= newLength) {
        return [[@"" stringByPaddingToLength:newLength - [self length] withString:padString startingAtIndex:padIndex] stringByAppendingString:self];
    } else {
        return [self copy];
    }
}

+ (NSString *)xy_leftPadString:(NSString *)string
                   withPadding:(NSString *)padding {
    NSString *padded = [padding stringByAppendingString:string];
    return [padded substringFromIndex:[padded length] - [padding length]];
}

/// 汉字的拼音
+ (NSString *)xy_chineseToPinyin {
    
    NSMutableString *mString = [self mutableCopy];
    CFStringTransform((CFMutableStringRef)mString,
                      NULL,
                      kCFStringTransformMandarinLatin,
                      NO);
    CFStringTransform((CFMutableStringRef)mString,
                      NULL,
                      kCFStringTransformStripDiacritics,
                      NO);
    return [mString stringByReplacingOccurrencesOfString:@" "
                                              withString:@""];
}

@end
