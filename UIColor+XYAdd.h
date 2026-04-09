//
//  UIColor+XYBlock.h
//  XYExtentUtil
//
//  Created by XLee on 2016/8/9.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface UIColor (XYAdd)

/**暗黑模式监听*/
+ (UIColor *)xy_colorWithLight:(UIColor *)light dark:(UIColor *)dark;
 
/// 设置颜色色值
+ (nullable UIColor *)xy_colorWithHexString:(NSString *)hexStr;
+ (nullable UIColor *)xy_colorWithCSSString:(NSString*)cssStr;

/// 根据十六进制设置色值
+ (UIColor *)xy_colorWithRGB:(uint32_t)rgbValue;
+ (UIColor *)xy_colorWithRGBA:(uint32_t)rgbaValue;
+ (UIColor *)xy_colorWithRGB:(uint32_t)rgbValue alpha:(CGFloat)alpha;

/// 获取颜色值
- (uint)xy_hexInt;
- (NSString*)xy_hexString;
- (NSString*)xy_cssString;

@end

NS_ASSUME_NONNULL_END
