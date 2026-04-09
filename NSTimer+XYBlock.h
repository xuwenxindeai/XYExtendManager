//
//  NSTimer+XYBlock.h
//  XYExtentUtil
//
//  Created by XLee on 2021/8/10.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface NSTimer (XYBlock)

/**
 * 定时器支持两种模式一种default模式 一种UI模式
 */
+ (instancetype)xy_scheduleTimerWithTimeInterval:(NSTimeInterval)interval
                                         repeats:(BOOL)repeat
                                           block:(void(^)(NSTimer * _Nullable))block;

@end

NS_ASSUME_NONNULL_END
