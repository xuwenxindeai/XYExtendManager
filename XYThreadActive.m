//
//  XYThreadActive.m
//  XYExtentUtil
//
//  Created by Mac on 2020/9/26.
//  Copyright © 2020 XLee All rights reserved.
//

#import "XYThreadActive.h"
#import "XYProxy.h"
#import "XYCommonDefine.h"

/** XYThread **/
@interface XYThread : NSThread
@end
@implementation XYThread
- (void)dealloc {
    XYCommonLog(@"%s", __func__);
}
@end

@interface XYThreadActive()
@property (strong, nonatomic) XYThread *innerThread;
@property (assign, nonatomic) BOOL isStart;

@end

@implementation XYThreadActive

#pragma mark - public methods
- (instancetype)init {
    if (self = [super init]) {
        if (@available(iOS 10.0, *)) {
            __weak typeof(self)weakSelf = self;
            self.innerThread = [[XYThread alloc] initWithBlock:^{
                [weakSelf __saveThread];
            }];
        } else {
            XYProxy *proxy = [XYProxy proxyWithTarget:self];
            self.innerThread = [[XYThread alloc]initWithTarget:proxy
                                                      selector:@selector(__saveThread)
                                                        object:nil];
        }
        [self start];
    }
    return self;
}

- (void)start {
    
    if (!self.innerThread) return;
    if (!self.innerThread.isExecuting && !self.isStart) {
         self.isStart = true;
         [self.innerThread start];
    }
}

- (void)executeTask:(void (^)(void))task {
    
    if (!self.innerThread || !task) return;
    [self performSelector:@selector(__executeTask:)
                 onThread:self.innerThread
               withObject:task
            waitUntilDone:NO];
}

- (void)stop {
    
    if (!self.innerThread) return;
    [self performSelector:@selector(__stop)
                 onThread:self.innerThread
               withObject:nil
            waitUntilDone:YES];
}

- (void)dealloc {
    
    NSLog(@"%s", __func__);
    [self stop];
}

#pragma mark - private methods
-(void)__saveThread {
    
    CFRunLoopSourceContext context = {0};
    CFRunLoopSourceRef source = CFRunLoopSourceCreate(kCFAllocatorDefault,
                                                      0,
                                                      &context);
    CFRunLoopAddSource(CFRunLoopGetCurrent(),
                       source,
                       kCFRunLoopDefaultMode);
    CFRelease(source);
    CFRunLoopRunInMode(kCFRunLoopDefaultMode,
                       1.0e10,
                       false);
}

- (void)__stop {
    
    CFRunLoopStop(CFRunLoopGetCurrent());
    self.innerThread = nil;
    self.isStart = false;
}

- (void)__executeTask:(void (^)(void))task {
    
    task();
}

@end
