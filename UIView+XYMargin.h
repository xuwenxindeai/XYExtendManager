//
//  UIView+XYMargin.h
//  XYExtentUtil
//
//  Created by XLee on 2018/8/9.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface UIView (XYMargin)

@property (nonatomic, assign) CGFloat xy_x;
@property (nonatomic, assign) CGFloat xy_y;
@property (nonatomic, assign) CGFloat xy_center_x;
@property (nonatomic, assign) CGFloat xy_center_y;
@property (nonatomic, assign) CGFloat xy_width;
@property (nonatomic, assign) CGFloat xy_height;
@property (nonatomic, assign) CGSize  xy_size;
@property (nonatomic, assign) CGPoint xy_origin;
@property (nonatomic, assign) CGFloat xy_right;
@property (nonatomic, assign) CGFloat xy_bottom;
@property (nonatomic, assign) CGFloat xy_left;
@property (nonatomic, assign) CGFloat xy_top;

@end

NS_ASSUME_NONNULL_END
