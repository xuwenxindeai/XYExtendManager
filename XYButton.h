//
//  XYButton.h
//  XYExtendManager
//
//  Created by XLee on 2018/5/20.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface XYButton : UIButton

/// 扩大点击范围倍数 默认0.8倍
@property(assign, nonatomic) float expandCofficient;

- (BOOL)pointInside:(CGPoint)point withEvent:(UIEvent* _Nullable)event;

/// 添加回调监听
- (void)addTarget:(void(^_Nullable)(XYButton *button))target;

@end

NS_ASSUME_NONNULL_END
