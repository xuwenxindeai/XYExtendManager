//
//  XYWindowUtil.m
//  XYExtentUtil
//
//  Created by XLee on 2016/4/12.
//

#import "XYWindowUtil.h"

@implementation XYWindowUtil

+ (UIWindow *)rootWindow {
   
    UIWindow *mainWindow = nil;
    // 如果是多场景，可以遍历windows,检查window.isKeyWindow获取
    NSArray *windows = [self windows];
    if (@available(iOS 13.0, *)) {
        for (UIWindow *window in windows) {
            if (window.isKeyWindow) {
                mainWindow = window;
                break;
            }
        }
        if (!mainWindow) {
            mainWindow = windows.firstObject;
        }
    } else {
        mainWindow = [UIApplication sharedApplication].keyWindow;
        if (!mainWindow) {
            mainWindow =  windows.firstObject;
        }
    }
    return mainWindow;
}

/// 获取最外层窗口
+ (UIWindow *)lastWindow {
   
    NSArray *windows = [self windows];
    for (NSInteger i = windows.count - 1; i > 0; i--) {
        Class c = NSClassFromString(@"UIRemoteKeyboardWindow");
        if (![windows[i] isKindOfClass:c]) {
            return windows[i];
        }
    }
    return windows.lastObject;
}

/// 获取所有窗口
+ (NSArray<UIWindow *> *)windows {
  
    return [UIApplication sharedApplication].windows;
}

+ (UIViewController *)currentController {
   
    UIWindow *lastWindow = [self lastWindow];
    return lastWindow.rootViewController;
}

+ (UIViewController *)currentControllerOfView:(UIView *)view{
    
    UIResponder *responder = view;
    while ((responder = [responder nextResponder])){
        if ([responder isKindOfClass: [UIViewController class]]){
            return (UIViewController *)responder;
        }
    }
    return nil;
}

+ (UINavigationController *)navController {
   
    return [self rootNavController];
}

+ (UINavigationController *)rootNavController {
  
    UIViewController *rootVC = [self rootController];
    if ([rootVC isKindOfClass:[UINavigationController class]]) {
        return (UINavigationController *)rootVC;
    } else if ([rootVC isKindOfClass:[UITabBarController class]]) {
        UITabBarController *tabbarVC = (UITabBarController *)rootVC;
        return (UINavigationController *)tabbarVC.viewControllers[tabbarVC.selectedIndex];
    } else {
        return nil;
    }
}

+ (UIViewController *)presentController {
    
    UIViewController *rootVC = [self rootController];
    return [self presentControllerFrom:rootVC];;
}

+ (UIViewController *)rootController {
    UIWindow *rootWindow = [self rootWindow];

    return rootWindow.rootViewController;
}

+ (UIViewController *)presentControllerFrom:(UIViewController *)rootVC {
  
    while (rootVC.presentedViewController) {
        rootVC = rootVC.presentedViewController;
    }
    return rootVC;
}

+ (UIViewController *)currentControllerFrom:(UIViewController *)rootVC {
   
    UIViewController *currentVC = [self presentControllerFrom:rootVC];
    if ([rootVC isKindOfClass:[UITabBarController class]]) {
        currentVC = [self currentControllerFrom:[(UITabBarController *)rootVC selectedViewController]];
    } else if ([rootVC isKindOfClass:[UINavigationController class]]){
        currentVC = [self currentControllerFrom:[(UINavigationController *)rootVC visibleViewController]];
    } else {
        currentVC = rootVC;
    }
    return currentVC;;
}

@end
