//
//  XYExtentUtil.h
//  XYExtentUtil
//
//  Created by XLee on 2016/4/12.
//

#import <UIKit/UIKit.h>
#import <AVFoundation/AVFoundation.h>

NS_ASSUME_NONNULL_BEGIN

typedef enum : NSUInteger {
    XYVersionTypeSmall = -1,
    XYVersionTypeEqual = 0,
    XYVersionTypeBig   = 1
} XYVersionType;

typedef enum : NSUInteger {
    XYPhotosAuthTypePhoto = 0, /// 图片（ 相册 ）
    XYPhotosAuthTypeAudio,     /// 音频（ 麦克风 ）
    XYPhotosAuthTypeVideo,     /// 视频（ 相机 ）
} XYPhotosAuthType;

@interface XYExtentUtil : NSObject

#pragma mark - 线程

/**
 * 主线程加载回调
 */
+ (void)executeMainForSafe:(void (^)(void))block;

/**
 * 异步线程执行block
 */
+ (void)executeGlobalForSafe:(void(^)(void)) block;

/**
 * 判断是否在主线程
 */
+ (BOOL)isMainThread;

#pragma mark - 方法交换

/**
 * 方法交换 主要是交换对象方法的实现 method_getImplementation
 */
+ (void)exchangeMethod:(SEL)originSel
         withNewMethod:(SEL)dstSel
                  with:(Class)cls;

/**
 * 方法交换 主要是交换类方法的实现 method_getImplementation
 */
+ (void)exchangeClassMethod:(SEL)originSel
         withNewClassMethod:(SEL)dstSel
                       with:(Class)cls;

#pragma mark - 弧度与度转换

/**
 * 将度换为弧度转
 */
+ (CGFloat)degreesToRadians:(CGFloat)degrees;

/**
 * 将弧度转换为度
 */
+ (CGFloat)radiansToDegrees:(CGFloat)radians;

#pragma mark - 版本比较

/**
 * 版本升级 版本比较大小 XYVersionTypeEqual: v1 == v2, XYVersionTypeSmall: v1 < v2, XYVersionTypeBig:   v1 > v2
 */
+ (XYVersionType)compareWithV1:(const char * _Nullable)v1
                            v2:(const char * _Nullable)v2;

#pragma mark - 视图蒙层和裁剪

/**
 * 图片裁剪，返回一张裁剪的图片，如果裁剪失败，则返回image传入的image
 * - parameter:
 * - image 图片资源
 * - clipRect 是裁剪框尺寸
 * - originRect 裁剪框相对尺寸（一般是屏幕尺寸）
 * - originImageScale 图片比例（例如16:9）
 */
+ (UIImage *)cropImageWithOriginImage:(UIImage *)image
                             clipRect:(CGRect)clipRect
                         relativeRect:(CGRect)relativeRect
                     originImageScale:(CGFloat)originImageScale;

/**
 * 图片裁剪，返回一张裁剪的图片，如果裁剪失败，则返回image传入的image
 * - parameter:
 * - image 图片资源
 * - rect 裁剪的尺寸
 */
+ (UIImage *)cropImageWithOriginImage:(UIImage *)image
                             clipRect:(CGRect)rect;

/**
 *  返回UIBezierPath（灰度+部分透明）
 * - parameter:
 * - belowRect 下面灰色尺寸
 * - aboveRect 上面透明尺寸
 * - cornerRadius 上面透明尺寸圆角
 */
+ (UIBezierPath *)maskBezierPathWithBelowRect:(CGRect)belowRect
                                    aboveRect:(CGRect)aboveRect
                                 cornerRadius:(CGFloat)cornerRadius;

/**
 *  返回CALayer（灰度+部分透明）
 * - parameter:
 * - belowRect 下面灰色尺寸
 * - aboveRect 上面透明尺寸
 * - cornerRadius 上面透明尺寸圆角
 */
+ (CALayer *)maskLayerWithBelowRect:(CGRect)belowRect
                          aboveRect:(CGRect)aboveRect
                       cornerRadius:(CGFloat)cornerRadius;

/**
 *  返回一个已经处理好的蒙层view（灰度+部分透明）
 * - parameter:
 * - view belowRect尺寸对应的view，可以为nil，如果为nil内部自己创建view
 * - belowRect 下面灰色尺寸
 * - aboveRect 上面透明尺寸
 * - cornerRadius 上面透明尺寸圆角
 * - belowAlpha belowRect对应的view的背景色的透明度
 */
+ (UIView *)coverViewWithEmptyView:(UIView * _Nullable)emptyView
                         belowRect:(CGRect)belowRect
                         aboveRect:(CGRect)aboveRect
                      cornerRadius:(CGFloat)cornerRadius
                        belowAlpha:(CGFloat)alpha;

#pragma mark - 设置圆角

/**设置圆角 上左下右*/
+ (void)setTopCornerRadii:(CGSize)radii
               cornerView:(UIView *)cornerView
                 viewRect:(CGRect)viewRect;
+ (void)setCornerRadii:(CGSize)radii
                corner:(UIRectCorner)corner
            cornerView:(UIView *)cornerView
              viewRect:(CGRect)viewRect;
+ (CALayer *)layerWithTopCornerRadii:(CGSize)radii
                            viewRect:(CGRect)viewRect;
+ (CALayer *)layerWithCornerRadii:(CGSize)radii
                           corner:(UIRectCorner)corner
                         viewRect:(CGRect)viewRect;

#pragma mark - 关闭页面

/**
 * 判断当前控制器的弹出方案：push 和 present 两种。注意⚠️：completion回调只有present弹出的时候才会执行
 *
 * 经测试这个方案也是可以的，但目前采取的方案是另一种：也是此函数的真正实现方案
 * if (controller.presentingViewController) {
 *    [controller dismissViewControllerAnimated:YES completion:nil];
 * }  else {
 *    [controller.navigationController popViewControllerAnimated:YES];
 * }
 */
+ (void)closeControllerWithController:(UIViewController *)controller
                             animated:(BOOL)isAnimate
                           completion:(void (^ __nullable)(void))completion;
+ (void)closeControllerWithController:(UIViewController *)controller;

/**
 * 返回指定的控制器，如果没找到制定控制器，则返回上一级控制器，此方法只支持在push队列的控制器 cls必须是控制器
 */
+ (void)popToControllerWithController:(Class)cls;

/**
 * 返回指定的控制器，如果没找到制定控制器，则根据isToRootVC属性返回到哪里
 * 此方法只支持在push队列的控制器
 * 注意⚠️：cls控制器类
 * （1）必须是控制器
 * （2）不要传入meta类
 */
+ (void)popToControllerWithController:(Class)cls
                             toRootVC:(BOOL)isToRootVC;

/**
 * 返回指定的控制器，如果没找到制定控制器，则根据isToRootVC属性返回到哪里
 * 此方法只支持在push队列的控制器
 * 注意⚠️：clss控制器类集合 就是判断多个控制器返回
 * （1）必须是控制器
 * （2）不要传入meta类
 */
+ (void)popToControllerWithControllers:(NSArray<Class> *)clss
                              toRootVC:(BOOL)isToRootVC;

#pragma mark - 特殊字符编码解码
/**
 * 对字符串中的特殊字符进行编码
 */
+ (NSString *)stringEncodingWithAllowedCharacters:(NSString *)string;

/**
 * 对字符串中的特殊字符进行编码后的解码操作
 */
+ (NSString *)stringByRemovingPercentEncoding:(NSString *)string;

#pragma mark - 图片视频权限设置

/** 检查隐私权限
 * - type 类型：
 *  XYAssetAuthTypePhoto，在plist文件里设置 Privacy - Photo Library Usage Description
 *  XYAssetAuthTypeAudio，在plist文件里设置 Privacy - Microphone Usage Description
 *  XYAssetAuthTypeVideo，在plist文件里设置 Privacy - Camera Usage Description
 * - isAlert 是否显示弹窗提示 YES则显示弹窗 NO不显示弹窗
 * - callBack 权限结果回调 isPass == YES，则权限通过
 */
+ (void)checkAuth:(XYPhotosAuthType)type
          isAlert:(BOOL)isAlert
         callBack:(void (^)(BOOL isPass))callBack;

/** 检查隐私权限 有弹窗提示信息
 * - type 类型：
 *  XYAssetAuthTypePhoto，在plist文件里设置 Privacy - Photo Library Usage Description
 *  XYAssetAuthTypeAudio，在plist文件里设置 Privacy - Microphone Usage Description
 *  XYAssetAuthTypeVideo，在plist文件里设置 Privacy - Camera Usage Description
 * - callBack 权限结果回调 isPass == YES，则权限通过
 */
+ (void)checkAuth:(XYPhotosAuthType)type
         callBack:(void (^)(BOOL isPass))callBack;

#pragma mark - 图片视频写入相册
/** 将视频写入相册（系统相册+自定义相册） (建议先执行方法checkAuth:(XYAssetAuthType)type callBack:(void (*)(BOOL isPass))callBack 或 checkAuth:(XYAssetAuthType)type isAlert:(BOOL)isAlert callBack:(void (*)(BOOL isPass))callBack XYAssetAuthType = XYAssetAuthTypePhoto  对相册隐私权限检测)
 * - parameter:
 * - url 视频资源
 * - collectionTitle 相册名称，相册名称为nil或者@"",则相册名是项目名
 */
+ (void)writeVideoToAbulmWithUrl:(NSURL *)url
                 collectionTitle:(NSString * _Nullable)collectionTitle
               completionHandler:(void (^)(BOOL isSuccess, NSString *error))completionHandler API_AVAILABLE(ios(9.0));

/**
 * 将视频写入相册(系统相册) (建议先执行方法checkAuth:(XYAssetAuthType)type callBack:(void (*)(BOOL isPass))callBack 或 checkAuth:(XYAssetAuthType)type isAlert:(BOOL)isAlert callBack:(void (*)(BOOL isPass))callBack XYAssetAuthType = XYAssetAuthTypePhoto  对相册隐私权限检测)
 */
+ (void)writeVideoToAbulmWithUrl:(NSURL *)url
               completionHandler:(void (^)(BOOL isSuccess, NSError *error, NSString *assetUrlLocalIdentifier))completionHandler API_AVAILABLE(ios(9.0));

/** 将图片写入相册（系统相册+自定义相册） (建议先执行方法checkAuth:(XYAssetAuthType)type callBack:(void (*)(BOOL isPass))callBack 或 checkAuth:(XYAssetAuthType)type isAlert:(BOOL)isAlert callBack:(void (*)(BOOL isPass))callBack XYAssetAuthType = XYAssetAuthTypePhoto  对相册隐私权限检测)
 * - parameter:
 * - image 图片资源
 * - collectionTitle 相册名称，相册名称为nil或者@"",则相册名是项目名
 */
+ (void)writeImageToAbulmWithImage:(UIImage *)image
                   collectionTitle:(NSString * _Nullable)collectionTitle
                 completionHandler:(void (^)(BOOL isSuccess, NSString *error))completionHandler API_AVAILABLE(ios(9.0));

/**
 *将图片写入相册(系统相册) (建议先执行方法checkAuth:(XYAssetAuthType)type callBack:(void (*)(BOOL isPass))callBack 或 checkAuth:(XYAssetAuthType)type isAlert:(BOOL)isAlert callBack:(void (*)(BOOL isPass))callBack XYAssetAuthType = XYAssetAuthTypePhoto  对相册隐私权限检测)
 */
+ (void)writeImageToAbulmWithImage:(UIImage *)image
                 completionHandler:(void (^)(BOOL isSuccess, NSError *error, NSString *assetImageLocalIdentifier))completionHandler API_AVAILABLE(ios(9.0));

#pragma mark - 打开url

/** 打开url
 * completionHandler 只有iOS 10之后才支持打开url成功失败的回调
 */
+ (BOOL)canOpenUrlWithUrlString:(NSString *)urlString;
+ (BOOL)canOpenUrlWithUrl:(NSURL * __nonnull)url;
+ (void)openUrlWithUrlString:(NSString *)urlString
           completionHandler:(void(^)(bool))completionHandler;
+ (void)openUrlWithUrl:(NSURL * __nonnull)url
     completionHandler:(void(^ _Nullable)(bool))completionHandler;

@end

NS_ASSUME_NONNULL_END
