//
//  XYAppleIdAuthor.h
//  XYExtentUtil
//
//  Created by XLee on 2020/4/11.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

typedef enum : NSUInteger {
    XYAuthorizationErrorUnknown = 1000,     // 授权请求失败未知原因
    XYAuthorizationErrorCanceled = 1001,    // 用户取消了授权请求
    XYAuthorizationErrorResponse = 1002,    // 授权请求响应无效
    XYAuthorizationErrorNotHandled = 1003,  // 未能处理授权请求
    XYAuthorizationErrorFailed = 1004,      // 授权请求失败
} XYAuthorizationError ;

@interface XYAppleIdAuthor : NSObject

/**
 * 单例模式
 */
+ (instancetype)shareInstance;

/**
 *  appleId授权登录 项目 Bundle ID（Bundle identifier）勾选 Sign In With Apple 功能
 */
- (void)authorizationAppleID:(void (^ _Nullable)(NSString * _Nullable identityToken, NSString * _Nullable authorizationCode, NSString * _Nullable user))completionHandler
                       error:(void (^ _Nullable)(XYAuthorizationError error))completionError API_AVAILABLE(ios(13.0));

@end

NS_ASSUME_NONNULL_END
