//
//  CADisplayLink+XYBlock.m
//  XYExtentUtil
//
//  Created by XLee on 2021/5/5.
//

#import "CADisplayLink+XYBlock.h"
#import <objc/runtime.h>
#import "XYProxy.h"

@implementation CADisplayLink (XYBlock)

- (void)setXy_executeBlock:(XYDisplayLinkBlock)xy_executeBlock {
    
    objc_setAssociatedObject(self,
                             @selector(xy_executeBlock),
                             xy_executeBlock,
                             OBJC_ASSOCIATION_COPY_NONATOMIC);
}

- (XYDisplayLinkBlock)xy_executeBlock {
    
    return objc_getAssociatedObject(self,
                                    @selector(xy_executeBlock));
}

+ (CADisplayLink *)xy_displayLinkWithBlock:(XYDisplayLinkBlock)block {
    
    XYProxy *proxy = [XYProxy proxyWithTarget:self];
    CADisplayLink *displayLink = [CADisplayLink displayLinkWithTarget:proxy
                                                             selector:@selector(xy_displayLink:)];
    displayLink.xy_executeBlock = [block copy];
    return displayLink;
}

+ (void)xy_displayLink:(CADisplayLink *)displayLink {
    
    !displayLink.xy_executeBlock?:displayLink.xy_executeBlock(displayLink);
}

@end
