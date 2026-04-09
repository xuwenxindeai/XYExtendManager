//
//  XYProxy.m
//  XYExtentUtil
//
//  Created by Mac on 2016/9/26.
//  Copyright © 2016 XLee All rights reserved.
//

#import "XYProxy.h"

@implementation XYProxy

+ (instancetype)proxyWithTarget:(id)target {
  
    XYProxy *proxy = [XYProxy alloc];
    proxy.target = target;
    return proxy;
}

- (NSMethodSignature *)methodSignatureForSelector:(SEL)sel {
  
    return [self.target methodSignatureForSelector:sel];
}

- (void)forwardInvocation:(NSInvocation *)invocation {
    
    [invocation invokeWithTarget:self.target];
}

@end
