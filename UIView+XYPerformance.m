//
//  UIView+XYPerformance.m
//  XYExtentUtil
//
//  Created by XL on 2020/10/10.
//  Copyright © 2020 XLee All rights reserved.
//

#import "UIView+XYPerformance.h"
#import <objc/runtime.h>
#import "XYProxy.h"

@implementation UIView (XYPerformance)

// Global observer object
static CFRunLoopObserverRef currentObserver;

-(void)setXy_maxTaskPerformedCount:(NSInteger)xy_maxTaskPerformedCount {
    
    objc_setAssociatedObject(self,
                             @selector(xy_maxTaskPerformedCount),
                             @(xy_maxTaskPerformedCount),
                             OBJC_ASSOCIATION_ASSIGN);
}

- (NSInteger)xy_maxTaskPerformedCount {
    
    return (NSInteger)objc_getAssociatedObject(self, _cmd);
}

- (void)setXy_timer:(NSTimer * _Nullable)xy_timer {
    
    objc_setAssociatedObject(self,
                             @selector(xy_timer),
                             xy_timer,
                             OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

- (NSTimer *)xy_timer {
    
    return (NSTimer *)objc_getAssociatedObject(self, _cmd);
}

#pragma mark - Add task
-(NSMutableArray *)tasks {
    
    NSMutableArray * taskArr = objc_getAssociatedObject(self, @selector(tasks));
    if (!taskArr) {
        taskArr = [NSMutableArray array];
        objc_setAssociatedObject(self,
                                 @selector(tasks),
                                 taskArr,
                                 OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
    return taskArr;
}

/// not events
-(void)repeats { }

/// 使用这种方法，uitableview和uicollectionview性能可以通过添加观察者进行优化
-(void)xy_addRunLoopObserverOfPerformance {
    CFRunLoopRef runloop = CFRunLoopGetCurrent();
    CFRunLoopObserverContext context = {
        0,
        (__bridge void *)(self),
        &CFRetain,
        &CFRelease,
        NULL
    };
    currentObserver = CFRunLoopObserverCreate(NULL,
                                               kCFRunLoopBeforeWaiting,
                                               YES,
                                               0,
                                               &CallBack,
                                               &context);
    CFRunLoopAddObserver(runloop,
                         currentObserver,
                         kCFRunLoopCommonModes);
    
    CFRelease(currentObserver);
}

/// 移除观察者
-(void)xy_removeRunLoopObserver {
    CFRunLoopRef runloop = CFRunLoopGetCurrent();
    if (runloop && currentObserver) {
        
        CFRunLoopRemoveObserver(runloop,
                                currentObserver,
                                kCFRunLoopCommonModes);
    }
    [self removeTimer];
}

-(void)xy_addTask:(XYObjcRunloopBlock)task {
    /// 创建定时器
    if (self.xy_timer == nil) {
        XYProxy *proxy = [XYProxy proxyWithTarget:self];
        self.xy_timer = [NSTimer scheduledTimerWithTimeInterval:0.001
                                                         target:proxy
                                                       selector:@selector(repeats)
                                                       userInfo:nil
                                                        repeats:YES];
        [self.xy_timer fire];
    }
    
    [self.tasks addObject:task];
    NSInteger maxTaskCount = self.xy_maxTaskPerformedCount ? self.xy_maxTaskPerformedCount : 10;
    if (self.tasks.count > maxTaskCount) {
        [self.tasks removeObjectAtIndex:0];
    }
    
}

/// 事件监听回调
static void CallBack(CFRunLoopObserverRef observer, CFRunLoopActivity activity, void *info) {
    
    UIView * objc = (__bridge UIView *)info;
    if (objc.tasks.count == 0) {
        [objc removeTimer];
        return;
    };
    XYObjcRunloopBlock task =  objc.tasks.firstObject;
    task();
    [objc.tasks removeObjectAtIndex:0];
    
}

/// 移除计时器
-(void)removeTimer {
    
    if (self.xy_timer != nil && [self.xy_timer isValid]) {
        [self.xy_timer invalidate];
        [self setXy_timer:nil];
    }
}

@end
