//
//  UIColor+XYBlock.m
//  XYExtentUtil
//
//  Created by XLee on 2016/8/9.
//

#import "UIColor+XYAdd.h"
#import "XYExtentUtil.h"
#import "NSString+XYAdd.h"

@implementation UIColor (XYAdd)

+ (UIColor *)xy_colorWithLightName:(NSString *)lightName
                          darkName:(NSString *)darkName {
  
    return [self xy_colorWithLight:[UIColor xy_colorWithHexString:lightName]
                              dark:[UIColor xy_colorWithHexString:darkName]];
}

+ (UIColor *)xy_colorWithLight:(UIColor *)light dark:(UIColor *)dark {
   
    if (@available(iOS 13.0, *)) {
        return [UIColor colorWithDynamicProvider:^UIColor *_Nonnull (UITraitCollection *_Nonnull traitCollection) {
         if (traitCollection.userInterfaceStyle == UIUserInterfaceStyleDark) {
             return dark; //dark
         }
            return light; //light
        }];
    } else {
        return light;
    }
}

+ (instancetype)xy_colorWithHexString:(NSString *)hexStr {
    
    CGFloat r, g, b, a;
    if (hexStringToRGBA(hexStr, &r, &g, &b, &a)) {
        return [UIColor colorWithRed:r green:g blue:b alpha:a];
    }
    return nil;
}

+ (UIColor*)xy_colorWithCSSString:(NSString *)cssStr {
  
    if (cssStr.length == 0) {
        return [UIColor blackColor];
    }

    if ([cssStr characterAtIndex:0] == '#') {
        cssStr = [cssStr substringFromIndex:1];
    }

    NSString *a, *r, *g, *b;
    NSUInteger len = cssStr.length;
    if (len == 6) {
    six:
        a = @"FF";
        r = [cssStr substringWithRange:NSMakeRange(0, 2)];
        g = [cssStr substringWithRange:NSMakeRange(2, 2)];
        b = [cssStr substringWithRange:NSMakeRange(4, 2)];
    }
    else if (len == 8) {
    eight:
        a = [cssStr substringWithRange:NSMakeRange(0, 2)];
        r = [cssStr substringWithRange:NSMakeRange(2, 2)];
        g = [cssStr substringWithRange:NSMakeRange(4, 2)];
        b = [cssStr substringWithRange:NSMakeRange(6, 2)];
    }
    else if (len == 3) {
    three:
        a = @"FF";
        r = [cssStr substringWithRange:NSMakeRange(0, 1)];
        r = [r stringByAppendingString:a];
        g = [cssStr substringWithRange:NSMakeRange(1, 1)];
        g = [g stringByAppendingString:a];
        b = [cssStr substringWithRange:NSMakeRange(2, 1)];
        b = [b stringByAppendingString:a];
    }
    else if (len == 4) {
        a = [cssStr substringWithRange:NSMakeRange(0, 1)];
        a = [a stringByAppendingString:a];
        r = [cssStr substringWithRange:NSMakeRange(1, 1)];
        r = [r stringByAppendingString:a];
        g = [cssStr substringWithRange:NSMakeRange(2, 1)];
        g = [g stringByAppendingString:a];
        b = [cssStr substringWithRange:NSMakeRange(3, 1)];
        b = [b stringByAppendingString:a];
    }
    else if (len == 5 || len == 7) {
        cssStr = [@"0" stringByAppendingString:cssStr];
        if (len == 5) goto six;
        goto eight;
    }
    else if (len < 3) {
        cssStr = [cssStr xy_stringByPaddingTheLeftToLength:3 withString:@"0" startingAtIndex:0];
        goto three;
    }
    else if (len > 8) {
        cssStr = [cssStr substringFromIndex:len-8];
        goto eight;
    }
    else {
        a = @"FF";
        r = @"00";
        g = @"00";
        b = @"00";
    }

    // parse each component separately. This gives more accurate results than
    // throwing it all together in one string and use scanf on the global string.
    a = [@"0x" stringByAppendingString:a];
    r = [@"0x" stringByAppendingString:r];
    g = [@"0x" stringByAppendingString:g];
    b = [@"0x" stringByAppendingString:b];

    uint av, rv, gv, bv;
    sscanf([a cStringUsingEncoding:NSASCIIStringEncoding], "%x", &av);
    sscanf([r cStringUsingEncoding:NSASCIIStringEncoding], "%x", &rv);
    sscanf([g cStringUsingEncoding:NSASCIIStringEncoding], "%x", &gv);
    sscanf([b cStringUsingEncoding:NSASCIIStringEncoding], "%x", &bv);

    return [UIColor colorWithRed: rv / 255.f
                           green: gv / 255.f
                            blue: bv / 255.f
                           alpha: av / 255.f];
}

+ (UIColor *)xy_colorWithRGB:(uint32_t)rgbValue {
    
    return [UIColor colorWithRed:((rgbValue & 0xFF0000) >> 16) / 255.0f
                           green:((rgbValue & 0xFF00) >> 8) / 255.0f
                            blue:(rgbValue & 0xFF) / 255.0f
                           alpha:1];
}

+ (UIColor *)xy_colorWithRGBA:(uint32_t)rgbaValue {
    
    return [UIColor colorWithRed:((rgbaValue & 0xFF000000) >> 24) / 255.0f
                           green:((rgbaValue & 0xFF0000) >> 16) / 255.0f
                            blue:((rgbaValue & 0xFF00) >> 8) / 255.0f
                           alpha:(rgbaValue & 0xFF) / 255.0f];
}

+ (UIColor *)xy_colorWithRGB:(uint32_t)rgbValue alpha:(CGFloat)alpha {
    
    return [UIColor colorWithRed:((rgbValue & 0xFF0000) >> 16) / 255.0f
                           green:((rgbValue & 0xFF00) >> 8) / 255.0f
                            blue:(rgbValue & 0xFF) / 255.0f
                           alpha:alpha];
}

static inline NSUInteger hexStringToInt(NSString *str) {
    
    uint32_t result = 0;
    sscanf([str UTF8String], "%X", &result);
    return result;
}

static BOOL hexStringToRGBA(NSString *str, CGFloat *r, CGFloat *g, CGFloat *b, CGFloat *a) {
    
    str = [[str xy_stringByTrim] uppercaseString];
    if ([str hasPrefix:@"#"]) {
        str = [str substringFromIndex:1];
    } else if ([str hasPrefix:@"0X"]) {
        str = [str substringFromIndex:2];
    }
    NSUInteger length = [str length];
    if (length != 3 && length != 4 && length != 6 && length != 8) {
        return NO;
    }
    
    if (length < 5) {
        *r = hexStringToInt([str substringWithRange:NSMakeRange(0, 1)]) / 255.0f;
        *g = hexStringToInt([str substringWithRange:NSMakeRange(1, 1)]) / 255.0f;
        *b = hexStringToInt([str substringWithRange:NSMakeRange(2, 1)]) / 255.0f;
        if (length == 4)  *a = hexStringToInt([str substringWithRange:NSMakeRange(3, 1)]) / 255.0f;
        else *a = 1;
    } else {
        *r = hexStringToInt([str substringWithRange:NSMakeRange(0, 2)]) / 255.0f;
        *g = hexStringToInt([str substringWithRange:NSMakeRange(2, 2)]) / 255.0f;
        *b = hexStringToInt([str substringWithRange:NSMakeRange(4, 2)]) / 255.0f;
        if (length == 8) *a = hexStringToInt([str substringWithRange:NSMakeRange(6, 2)]) / 255.0f;
        else *a = 1;
    }
    return YES;
}

- (uint)xy_hexInt {
    CGFloat red, green, blue, alpha;
    if (![self getRed:&red green:&green blue:&blue alpha:&alpha]) {
        [self getWhite:&red alpha:&alpha];
        green = red;
        blue = red;
    }

    red = roundf(red * 255.f);
    green = roundf(green * 255.f);
    blue = roundf(blue * 255.f);
    alpha = roundf(alpha * 255.f);

    return ((uint)alpha << 24) | ((uint)red << 16) | ((uint)green << 8) | ((uint)blue);
}

- (NSString*)xy_hexString {
    return [NSString stringWithFormat:@"0x%08x", [self xy_hexInt]];
}

- (NSString*)xy_cssString {
    uint hex = [self xy_hexInt];
    if ((hex & 0xFF000000) == 0xFF000000)
        return [NSString stringWithFormat:@"#%06x", hex & 0xFFFFFF];

    return [NSString stringWithFormat:@"#%08x", hex];
}


@end
