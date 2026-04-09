//
//  UIGestureRecognizer+XYBlock.h
//  XYExtentUtil
//
//  Created by XLee on 2016/8/3.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface UIGestureRecognizer (XYBlock)

/// 将事件block块添加到手势识别器对象
- (void)xy_addActionBlock:(void (^)(id sender))block;

/// 移除所有回调函数即block回调函数
- (void)xy_removeAllActionBlocks;

@end

NS_ASSUME_NONNULL_END
