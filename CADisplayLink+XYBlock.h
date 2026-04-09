//
//  CADisplayLink+XYBlock.h
//  XYExtentUtil
//
//  Created by XLee on 2016/4/12.
//

#import <QuartzCore/QuartzCore.h>

NS_ASSUME_NONNULL_BEGIN

typedef void(^XYDisplayLinkBlock) (CADisplayLink *displayLink);

@interface CADisplayLink (XYBlock)

@property (nonatomic, copy) XYDisplayLinkBlock xy_executeBlock;

+ (CADisplayLink *)xy_displayLinkWithBlock:(XYDisplayLinkBlock)block;

@end

NS_ASSUME_NONNULL_END
