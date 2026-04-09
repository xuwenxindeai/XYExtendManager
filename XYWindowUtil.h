//
//  XYWindowUtil.h
//  XYExtentUtil
//
//  Created by XLee on 2016/4/12.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface XYWindowUtil : NSObject

/**
 * 获取跟窗口,适配iOS13.0+ PS:如果需要实现iPad多屏处理
 * 最好是使用SceneDelegate管理Window
 */
+ (UIWindow *)rootWindow;

/**
 * 获取最外层窗口，并且过滤了相册授权弹起的窗口
 * 因为关闭后Windows里面依然存在hidden的相册窗口，避免影响后续操作，特在此过滤掉
 */
+ (UIWindow *)lastWindow;

/**
 * 获取当前显示的视图控制器
 */
+ (UIViewController *)currentController;

/**
 * 获取当前view所在的控制器
 */
+ (UIViewController * _Nullable)currentControllerOfView:(UIView *)view;

/**
 * 获取nav控制器
 */
+ (UINavigationController * _Nullable)navController NS_DEPRECATED_IOS(2.0, 5.5.9,"Please use [XYWindowUtil rootNavController]");

/**
 * 获取Root 的导航控制器
 */
+ (UINavigationController * _Nullable)rootNavController;

/**
 * 获取present控制器
 */
+ (UIViewController *)presentController;

/**
 * 获取root视图控制器
 */
+ (UIViewController *)rootController;

@end

NS_ASSUME_NONNULL_END
