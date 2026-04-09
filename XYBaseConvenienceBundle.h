//
//  XYBaseConvenienceBundle.h
//  XYUUKeyChainModule
//
//  Created by XLee on 2022/4/18.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

/**
 *@interface UIImage (XYBundle)
 
 加载图片资源 bundle里的资源用于私有库开发神器
 + (nullable UIImage *)xy_imageName:(NSString *)imageName path:(NSString *)path;

 加载图片资源 bundle里的资源用于私有库开发神器
 + (nullable UIImage *)xy_imageName:(NSString *)imageName;
 @end
 *
 *
 *#import <XYExtendManager/XYExtendManager.h>
 
 @interface _XYBundleImage : NSObject
 + (_XYBundleImage *)shared;
 - (XYBaseConvenienceBundle *)bundle;
 @end

 @implementation _XYBundleImage
 static _XYBundleImage *instance;
 + (_XYBundleImage *)shared {
 static dispatch_once_t oneToken;
     dispatch_once(&oneToken, ^{
         instance = [[self alloc]init];
     });
     return instance;
 }

 - (XYBaseConvenienceBundle *)bundle {
     NSString *bundlePath = [NSBundle bundleForClass:[self class]].bundlePath;
     return [[XYBaseConvenienceBundle alloc] initWithBundlePath:bundlePath bundleName:@"CTLibs.bundle" path:nil];
 }
 @end
 @implementation UIImage (XYBundle)

 + (nullable UIImage *)xy_imageName:(NSString *)imageName path:(NSString *)path {
     return [[_XYBundleImage shared].bundle imageNamed:imageName path:path];
 }

 + (nullable UIImage *)xy_imageName:(NSString *)imageName {
     return [[_XYBundleImage shared].bundle imageNamed:imageName path:@""];
 }

 @end

 */

/**
 * 推荐@2x @3x图都要存在，只有一个图 不推荐使用，请正规化写项目写代码
 */
@interface XYBaseConvenienceBundle : NSObject

/**
 * 初始化Bundle路径和Bundle名字以及图片path的路径
 * bundlePath NSBundle的路径 [NSBundle bundleForClass:self.class].bundlePath
 * bundleName NSBundle名字 xx.bundle
 */
- (instancetype)initWithBundlePath:(NSString *)bundlePath
                        bundleName:(NSString *)bundleName
                              path:(NSString *_Nullable)path;

/**
 * 根据资源名称和资源路径加载资源
 * imageName 是资源图片名字
 * path 是资源图片路径
 */
- (UIImage * _Nullable)imageNamed:(NSString *)imageName
                             path:(NSString *_Nullable)path;

@end

NS_ASSUME_NONNULL_END
