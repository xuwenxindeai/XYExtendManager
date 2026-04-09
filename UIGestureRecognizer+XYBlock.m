//
//  UIGestureRecognizer+XYBlock.m
//  XYExtentUtil
//
//  Created by XLee on 2016/8/3.
//

#import "UIGestureRecognizer+XYBlock.h"
#import <objc/runtime.h>

static const int xy_block_key_gesture;
@interface _XYGestureRecognizerBlockTarget : NSObject

@property (nonatomic, copy) void (^block)(id objc);

/// 初始化事件和回调函数
- (id)initWithBlock:(void (^)(id objc))block;

/// 执行回调函数对应的target
- (void)invokeTarget:(id)objc;

@end

@implementation _XYGestureRecognizerBlockTarget

- (id)initWithBlock:(void (^)(id objc))block{
    self = [super init];
    if (self) {
        _block = [block copy];
    }
    return self;
}

- (void)invokeTarget:(id)objc {
    if (_block) _block(objc);
}

@end

@implementation UIGestureRecognizer (XYBlock)

- (void)xy_addActionBlock:(void (^)(id sender))block {
    
    _XYGestureRecognizerBlockTarget *target = [[_XYGestureRecognizerBlockTarget alloc] initWithBlock:block];
    [self addTarget:target
             action:@selector(invokeTarget:)];
    NSMutableArray *targets = [self _xy_allBlockTargets];
    [targets addObject:target];
}

- (void)xy_removeAllActionBlocks {
    
    NSMutableArray *targets = [self _xy_allBlockTargets];
    [targets enumerateObjectsUsingBlock:^(id target, NSUInteger idx, BOOL *stop) {
        [self removeTarget:target
                    action:@selector(invokeTarget:)];
    }];
    [targets removeAllObjects];
}

- (NSMutableArray *)_xy_allBlockTargets {
    
    NSMutableArray *targets = objc_getAssociatedObject(self, &xy_block_key_gesture);
    if (!targets) {
        targets = [NSMutableArray array];
        objc_setAssociatedObject(self,
                                 &xy_block_key_gesture,
                                 targets,
                                 OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
    return targets;
}

@end
