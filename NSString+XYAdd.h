//
//  NSString+XYBlock.h
//  XYExtentUtil
//
//  Created by XLee on 2021/8/9.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface NSString (XYAdd)

/// 给出宽度计算size
- (CGSize)xy_sizeWithPreferWidth:(CGFloat)width
                            font:(UIFont *)font;
- (CGSize)xy_sizeWithPreferWidth:(CGFloat)width
                       attribute:(NSDictionary *)attr;

/// 给出高度计算size
- (CGSize)xy_sizeWithPreferHeight:(CGFloat)height
                             font:(UIFont *)font;
- (CGSize)xy_sizeWithPreferHeight:(CGFloat)height
                        attribute:(NSDictionary *)attr;

/// 根据文字内容动态计算UILabel高度 lineSpacing 行间距
- (CGSize)xy_sizeWithWidth:(CGFloat)maxWidth
              withTextFont:(UIFont *)font
           withLineSpacing:(CGFloat)lineSpacing;

/// 根据文字内容动态计算UILabel宽高 lineSpacing  行间距
- (CGSize)xy_sizeWithHeight:(CGFloat)maxHeight
               withTextFont:(UIFont *)font
            withLineSpacing:(CGFloat)lineSpacing;

/// 判断字符是否包含字符串
- (BOOL)xy_containsString:(NSString *)string;

- (BOOL)xy_containsEmoji;

/// 去除字符串空格
- (NSString *)xy_stringByTrim;

/// 首字母大写
- (NSString *)xy_firstCharUpper;

/// 首字母小写
- (NSString *)xy_firstCharLower;

/// 驼峰转下划线
- (NSString *)xy_underlineFromCamel;

/// 下划线转驼峰
- (NSString *)xy_camelFromUnderline;

/// string -> id 类型
- (nullable id)xy_jsonStringToId;

/// id -> string
- (nullable NSString *)xy_jsonStringWithId:(id)objc;

/// cache 沙盒路径及创建
- (NSString *)xy_cacheFile;

/// document 路径及创建
- (NSString *)xy_documentFile;


/**
 参考文章https://stackoverflow.com/questions/964322/padding-string-to-left

 NSString *test1 = [@"6" stringByPaddingTheLeftToLength:10 withString:@"0" startingAtIndex:0];
 test1 = "0000000006"

 NSString *test2 = [@"asdf" stringByPaddingTheLeftToLength:10 withString:@"qwer" startingAtIndex:0];
 test2 = "qwerqwasdf"

 NSString *test3 = [@"More than ten characters" stringByPaddingTheLeftToLength:10 withString:@"bamboo" startingAtIndex:0];
 test3 = "More than ten characters"

 NSString *test4 = [test3 stringByPaddingTheLeftToLength:100 withString:test2 startingAtIndex:0];
 test4 = "qwerqwasdfqwerqwasdfqwerqwasdf...qwerqMore than ten characters"
 */
- (NSString *)xy_stringByPaddingTheLeftToLength:(NSUInteger)newLength
                                     withString:(NSString *)padString
                                startingAtIndex:(NSUInteger) padIndex;

/**
 参考文章https://stackoverflow.com/questions/964322/padding-string-to-left

 To call it, use [Util leftPadString:@"42" withPadding:@"0000"];.

 You could also put it in a category on NSString for an even easier call like [@"42" stringByLeftPadding:@"0000"].

 Both give you 0042.
 */

+ (NSString *)xy_leftPadString:(NSString *)string
                   withPadding:(NSString *)padding;

/// 汉字的拼音
+ (NSString *)xy_chineseToPinyin;

@end

NS_ASSUME_NONNULL_END
