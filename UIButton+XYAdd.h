//
//  UIButton+XYAdd.h
//  XYExtentUtil
//
//  Created by XLee on 2022/4/14.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN
@interface UIButton (XYAdd)

/**
 * 图片在上、文字在下 space是两者之间的间距
 */
- (void)xy_horizontalCenterWithSpace:(CGFloat)space;

/**
 * 图片文字左右间距处理
 */
- (void)xy_verticalCenterWithSpace:(CGFloat)space
                       isLeftImage:(BOOL)isLeftImage;

@end

NS_ASSUME_NONNULL_END
