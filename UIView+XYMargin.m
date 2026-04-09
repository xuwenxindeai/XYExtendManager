//
//  UIView+XYMargin.m
//  XYExtentUtil
//
//  Created by XLee on 2018/8/9.
//

#import "UIView+XYMargin.h"

@implementation UIView (XYMargin)

- (void)setXy_x:(CGFloat)xy_x {
    CGRect frame = self.frame;
    frame.origin.x = xy_x;
    self.frame = frame;
}

-(CGFloat)xy_x {
    return self.frame.origin.x;
}

- (void)setXy_y:(CGFloat)xy_y {
    CGRect frame = self.frame;
    frame.origin.y = xy_y;
    self.frame = frame;
}

- (CGFloat)xy_y {
    return self.frame.origin.y;
}

- (void)setXy_center_x:(CGFloat)xy_center_x {
    CGPoint center = self.center;
    center.x = xy_center_x;
    self.center = center;
}

- (CGFloat)xy_center_x {
    return self.center.x;
}

- (void)setXy_center_y:(CGFloat)xy_center_y {
    CGPoint center = self.center;
    center.y = xy_center_y;
    self.center = center;
}

- (CGFloat)xy_center_y {
    return self.center.y;
}

- (void)setXy_width:(CGFloat)xy_width {
    CGRect frame = self.frame;
    frame.size.width = xy_width;
    self.frame = frame;
}

- (CGFloat)xy_width {
    return self.frame.size.width;
}

- (void)setXy_height:(CGFloat)xy_height {
    CGRect frame = self.frame;
    frame.size.height = xy_height;
    self.frame = frame;
}

- (CGFloat)xy_height {
    return self.frame.size.height;
}

-(void)setXy_origin:(CGPoint)xy_origin {
    CGRect frame = self.frame;
    frame.origin = xy_origin;
    self.frame = frame;
}

-(CGPoint)xy_origin {
    return self.frame.origin;
}

- (void)setXy_size:(CGSize)xy_size {
    CGRect frame = self.frame;
    frame.size = xy_size;
    self.frame = frame;
}

- (CGSize)xy_size {
    return self.frame.size;
}

-(void)setXy_right:(CGFloat)xy_right {
    CGRect frame = self.frame;
    frame.origin.x = xy_right - frame.size.width;
    self.frame = frame;
}

-(CGFloat)xy_right {
    return CGRectGetMaxX(self.frame);
}

-(void)setXy_bottom:(CGFloat)xy_bottom {
    CGRect frame = self.frame;
    frame.origin.y = xy_bottom - frame.size.height;
    self.frame = frame;
}

-(CGFloat)xy_bottom {
    return CGRectGetMaxY(self.frame);
}

-(void)setXy_top:(CGFloat)xy_top {
    CGRect frame = self.frame;
    frame.origin.y = xy_top;
    self.frame = frame;
}

-(CGFloat)xy_top {
    return self.frame.origin.y;
}

- (void)setXy_left:(CGFloat)xy_left {
    CGRect frame = self.frame;
    frame.origin.x = xy_left;
    self.frame = frame;
}

- (CGFloat)xy_left {
    return self.frame.origin.x;
}

@end
