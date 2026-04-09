//
//  XYExtentUtil.m
//  XYExtentUtil
//
//  Created by XLee on 2016/4/12.
//

#import "XYExtentUtil.h"
#import "XYWindowUtil.h"
#import <objc/runtime.h>
#import <CoreData/CoreData.h>
#import <objc/runtime.h>
#import "XYCommonDefine.h"
#import <Photos/Photos.h>

@implementation XYExtentUtil

+ (void)executeMainForSafe:(void (^)(void))block {
   
    if ([self isMainThread]) {
        block();
    } else {
        dispatch_async(dispatch_get_main_queue(), ^{
            block();
        });
    }
}

+ (void)executeGlobalForSafe:(void (^)(void))block {
   
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        block();
    });
}

+ (BOOL)isMainThread {
  
    return [[NSThread currentThread] isMainThread];
}

+ (void)exchangeMethod:(SEL)originSel
         withNewMethod:(SEL)dstSel
                  with:(Class)cls {
    
    if (class_isMetaClass(cls)) { return; }
    
    Method originalMethod = class_getInstanceMethod(cls, originSel);
    Method swizzledMethod = class_getInstanceMethod(cls, dstSel);
    
    // 若已经存在，则添加会失败
    BOOL didAddMethod = class_addMethod(cls,
                                        originSel,
                                        method_getImplementation(swizzledMethod),
                                        method_getTypeEncoding(swizzledMethod));
    // 若原来的方法并不存在，则添加即可
    if (didAddMethod) {
       class_replaceMethod(cls,
                          dstSel,
                          method_getImplementation(originalMethod),
                          method_getTypeEncoding(originalMethod));
    } else {
       method_exchangeImplementations(originalMethod, swizzledMethod);
    }
}

+ (void)exchangeClassMethod:(SEL)originSel
         withNewClassMethod:(SEL)dstSel
                       with:(Class)cls {
    
    if (!class_isMetaClass(cls)) { cls = object_getClass(cls); }
    
    Method originalMethod = class_getClassMethod(cls, originSel);
    Method swizzledMethod = class_getClassMethod(cls, dstSel);
    
    // 若已经存在，则添加会失败
    BOOL didAddMethod = class_addMethod(cls,
                                        originSel,
                                        method_getImplementation(swizzledMethod),
                                        method_getTypeEncoding(swizzledMethod));
    // 若原来的方法并不存在，则添加即可
    if (didAddMethod) {
       class_replaceMethod(cls,
                          dstSel,
                          method_getImplementation(originalMethod),
                          method_getTypeEncoding(originalMethod));
    } else {
       method_exchangeImplementations(originalMethod, swizzledMethod);
    }
}

+ (CGFloat)degreesToRadians:(CGFloat)degrees {
    return degrees * M_PI / 180;;
}

+ (CGFloat)radiansToDegrees:(CGFloat)radians {
    return radians * 180 / M_PI;
}

+ (XYVersionType)compareWithV1:(const char *)v1 v2:(const char *)v2 {
    assert(v1);
    assert(v2);
    const char *p_v1 = v1;
    const char *p_v2 = v2;
    while (*p_v1 && *p_v2) {
        char buf_v1[32] = {0};
        char buf_v2[32] = {0};
        char *i_v1 = strchr(p_v1, '.');
        char *i_v2 = strchr(p_v2, '.');
        if (!i_v1 || !i_v2)  { break; }
        if (i_v1 != p_v1) {
            strncpy(buf_v1, p_v1, i_v1 - p_v1);
            p_v1 = i_v1;
        }else{
            p_v1++;
        }
        if (i_v2 != p_v2) {
            strncpy(buf_v2, p_v2, i_v2 - p_v2);
            p_v2 = i_v2;
        }else {
            p_v2++;
        }
        int order = atoi(buf_v1) - atoi(buf_v2);
        if (order != 0) {
            return order < 0 ? XYVersionTypeSmall : XYVersionTypeBig;
        }
    }
    double res = atof(p_v1) - atof(p_v2);
    if (res < 0) return XYVersionTypeSmall;
    if (res > 0) return XYVersionTypeBig;
    return XYVersionTypeEqual;
}

+ (UIImage *)cropImageWithOriginImage:(UIImage *)image
                             clipRect:(CGRect)clipRect
                         relativeRect:(CGRect)relativeRect
                     originImageScale:(CGFloat)originImageScale {
    CGSize imgSize = image.size;
    
    // 此处处理是为了解决：当以宽为基准的时候，图片高度大于相对视图的高度，当高度超出相对视图高度时则已高度为基准，缩放宽度
    CGFloat width = relativeRect.size.width;
    CGFloat height = width*originImageScale;
    if (height > relativeRect.size.height) {
        height = relativeRect.size.height;
        width = height/originImageScale;
    }
    
    // 计算比例系数
    CGRect rectRait = CGRectMake((clipRect.origin.x-(relativeRect.size.width-width)*0.5)/width,
                                 (clipRect.origin.y-(relativeRect.size.height-height)*0.5)/height,
                                 clipRect.size.width/width,
                                 clipRect.size.height/height);
    
    CGRect rect = CGRectMake(floor(imgSize.width*CGRectGetMinX(rectRait)),
                             floor(imgSize.height*CGRectGetMinY(rectRait)),
                             floor(imgSize.width*rectRait.size.width),
                             floor(imgSize.height*rectRait.size.height));
    
    UIImage *newImage = [self cropImageWithOriginImage:image
                                              clipRect:rect];
    return newImage;
}

+ (UIImage *)cropImageWithOriginImage:(UIImage *)image
                             clipRect:(CGRect)rect {
    
    CGRect imageRect = CGRectMake(0, 0, rect.size.width, rect.size.height);
    if (CGRectContainsRect(rect, imageRect) && !CGRectEqualToRect(imageRect, rect)) {
        // 要裁剪的区域比自身大，所以不用裁剪直接返回自身即可
        return image;
    }
    
    UIGraphicsBeginImageContextWithOptions(rect.size, NO, image.scale);
    [image drawAtPoint:CGPointMake(-rect.origin.x, -rect.origin.y)];
    UIImage *newImage = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return newImage?newImage:image;

}

+ (UIBezierPath *)maskBezierPathWithBelowRect:(CGRect)belowRect
                                    aboveRect:(CGRect)aboveRect
                                 cornerRadius:(CGFloat)cornerRadius {
    UIBezierPath *belowBezierPath = [UIBezierPath bezierPathWithRect:belowRect];
    [belowBezierPath appendPath:[[UIBezierPath bezierPathWithRoundedRect:aboveRect cornerRadius:cornerRadius] bezierPathByReversingPath]];
    return belowBezierPath;
}

+ (CALayer *)maskLayerWithBelowRect:(CGRect)belowRect
                          aboveRect:(CGRect)aboveRect
                       cornerRadius:(CGFloat)cornerRadius {
    CAShapeLayer *shapeLayer = [[CAShapeLayer alloc] init];
    UIBezierPath *path = [self maskBezierPathWithBelowRect:belowRect
                                                 aboveRect:aboveRect
                                              cornerRadius:cornerRadius];
    
    shapeLayer.path = path.CGPath;
    return shapeLayer;
}

+ (UIView *)coverViewWithEmptyView:(UIView *)emptyView
                         belowRect:(CGRect)belowRect
                         aboveRect:(CGRect)aboveRect
                      cornerRadius:(CGFloat)cornerRadius
                        belowAlpha:(CGFloat)alpha {
    UIView *coverView = emptyView;
    if (!coverView) {
        coverView = [[UIView alloc] init];
    }
    coverView.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:alpha];
    coverView.clearsContextBeforeDrawing = YES;
    coverView.frame = belowRect;
    coverView.layer.mask = [self maskLayerWithBelowRect:belowRect
                                              aboveRect:aboveRect
                                           cornerRadius:cornerRadius];
    [coverView layoutIfNeeded];
    return coverView;
}

+ (void)setTopCornerRadii:(CGSize)radii
               cornerView:(UIView *)cornerView
                 viewRect:(CGRect)viewRect {
    
    CALayer *layer = [self layerWithTopCornerRadii:radii
                                       viewRect:viewRect];
    cornerView.layer.mask = layer;
}

+ (void)setCornerRadii:(CGSize)radii
                corner:(UIRectCorner)corner
            cornerView:(UIView *)cornerView
              viewRect:(CGRect)viewRect {
    
    CALayer *layer = [self layerWithCornerRadii:radii
                                         corner:corner
                                       viewRect:viewRect];
    cornerView.layer.mask = layer;
}

+ (CALayer *)layerWithTopCornerRadii:(CGSize)radii
                            viewRect:(CGRect)viewRect {

    return [self layerWithCornerRadii:radii
                               corner:UIRectCornerTopLeft|UIRectCornerTopRight
                             viewRect:viewRect];
    
}

+ (CALayer *)layerWithCornerRadii:(CGSize)radii
                           corner:(UIRectCorner)corner
                         viewRect:(CGRect)viewRect {
    
    UIBezierPath *bezierPath = [UIBezierPath bezierPathWithRoundedRect:viewRect
                                                     byRoundingCorners:corner
                                                           cornerRadii:radii];
    CAShapeLayer *layer = [[CAShapeLayer alloc] init];
    layer.frame = viewRect;
    layer.path = bezierPath.CGPath;
   
    return layer;
}

+ (void)closeControllerWithController:(UIViewController *)controller
                             animated:(BOOL)isAnimate
                           completion:(void (^)(void))completion {

    NSArray *controllers = controller.navigationController.viewControllers;
    if (controllers.count > 1 && controllers.lastObject == controller) {

        [controller.navigationController popViewControllerAnimated:isAnimate];
        
    } else {
       
        if (controller.navigationController) {
            [controller.navigationController dismissViewControllerAnimated:isAnimate completion:completion];
            return;
        }
        [controller dismissViewControllerAnimated:isAnimate completion:completion];
    }
}

+ (void)closeControllerWithController:(UIViewController *)controller {
    
    [self closeControllerWithController:controller
                               animated:YES
                             completion:nil];
}

+ (void)popToControllerWithController:(Class)cls {
   
    [self popToControllerWithController:[cls class] toRootVC:NO];
}

+ (void)popToControllerWithController:(Class)cls
                             toRootVC:(BOOL)isToRootVC {
    
    [self popToControllerWithControllers:@[[cls class]]
                                toRootVC:isToRootVC];
}

+ (void)popToControllerWithControllers:(NSArray<Class> *)clss
                              toRootVC:(BOOL)isToRootVC {
   
    // 检索传进来的控制器集合是否符合要求的控制器 通过元类meta判断当前是否符合UIViewController类型的控制器
    NSArray *popCls = [self checkControllers:clss];
    
    // 获取当前控制器
    UIViewController *currentVC = [XYWindowUtil currentController];
    NSArray *viewVCs = currentVC.navigationController.viewControllers;
    
    // 查找要返回的控制器
    __block UIViewController * _Nullable popVC = nil;
    [viewVCs enumerateObjectsUsingBlock:^(id  _Nonnull viewVC, NSUInteger idx, BOOL * _Nonnull stop) {
        [popCls enumerateObjectsUsingBlock:^(id  _Nonnull popCls, NSUInteger idx, BOOL * _Nonnull stop) {
            if ([viewVC isKindOfClass:popCls]) {
                popVC  = viewVC;
                *stop = YES;
            }
        }];
    }];
    
    if (popVC) {
        [currentVC.navigationController popToViewController:popVC animated:YES];
    } else if (!isToRootVC) {
        [currentVC.navigationController popViewControllerAnimated:YES];
    } else {
        [currentVC.navigationController popToRootViewControllerAnimated:YES];
    }

}

+ (NSArray <Class>*)checkControllers:(NSArray<Class> *)clss {
    
    NSMutableArray *popVCS = [NSMutableArray array];
    [clss enumerateObjectsUsingBlock:^(Class  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        if (!class_isMetaClass(obj) && [[obj class] isKindOfClass:object_getClass([UIViewController class])]) {
            [popVCS addObject:obj];
        }
    }];
    return popVCS;
}

+ (NSString *)stringEncodingWithAllowedCharacters:(NSString *)string {
    
    if (string.length == 0) {
        return string;
    }
    
    NSCharacterSet *characterSet = [NSCharacterSet URLQueryAllowedCharacterSet];
    return [string stringByAddingPercentEncodingWithAllowedCharacters:characterSet];

}

+ (NSString *)stringByRemovingPercentEncoding:(NSString *)string {
    
    if (string.length == 0) {
        return string;
    }
    
    return [string stringByRemovingPercentEncoding];
}

+ (void)checkAuth:(XYPhotosAuthType)type
          isAlert:(BOOL)isAlert
         callBack:(void (^)(BOOL isPass))callBack {
    
    @XYWeakObj(self)
    [XYExtentUtil executeMainForSafe:^{
      @XYStrongObj(self)
        switch (type) {
            case XYPhotosAuthTypePhoto:
                [self checkPhotoAuth:isAlert callBack:callBack];
                break;
            case XYPhotosAuthTypeVideo:
                [self checkCameraAuth:AVMediaTypeVideo
                              isAlert:isAlert callBack:callBack];
                break;
            case XYPhotosAuthTypeAudio:
                [self checkCameraAuth:AVMediaTypeAudio
                              isAlert:isAlert callBack:callBack];
                break;
            default:
                [self checkPhotoAuth:isAlert callBack:callBack];
                break;
        }
    }];
}

+ (void)checkAuth:(XYPhotosAuthType)type
         callBack:(void (^)(BOOL))callBack {
    
    @XYWeakObj(self)
    [XYExtentUtil executeMainForSafe:^{
      @XYStrongObj(self)
        [self checkAuth:type isAlert:YES callBack:callBack];
    }];
}

/// 检查相册权限
+ (void)checkPhotoAuth:(BOOL)isAlert
              callBack:(void (^)(BOOL isPass))callBack {
    
    PHAuthorizationStatus status = [PHPhotoLibrary authorizationStatus];
    if (status == PHAuthorizationStatusRestricted) {
        !callBack?:callBack(NO);
        if (isAlert) {
           [self unableAccessPermissions:@"无法访问您的相册权限"];
        }
    } else if (status == PHAuthorizationStatusDenied) {
        !callBack?:callBack(NO);
        if (isAlert) {
            [self expectAccessPermissions:@"开启相册权限"
                                  message:[NSString stringWithFormat:@"“%@”想访问您的照片，开启后即可使用相册图片", XYBUNDLE_PROJECT_NAME]];
        }
    } else if (status == PHAuthorizationStatusAuthorized) {
        !callBack?:callBack(YES);
    } else if (status == PHAuthorizationStatusNotDetermined) {
        [PHPhotoLibrary requestAuthorization:^(PHAuthorizationStatus status) {
            [XYExtentUtil executeMainForSafe:^{
                !callBack?:callBack(status == PHAuthorizationStatusAuthorized);
            }];
        }];
    }
}

/// 检查相机权限
+ (void)checkCameraAuth:(AVMediaType)type
                isAlert:(BOOL)isAlert
               callBack:(void (^)(BOOL isPass))callBack {
    
     AVAuthorizationStatus status = [AVCaptureDevice authorizationStatusForMediaType:type];
    if (status == AVAuthorizationStatusRestricted) {
        !callBack?:callBack(NO);
        if (isAlert) {
            if (type == AVMediaTypeAudio) {
                [self unableAccessPermissions:@"无法访问您的麦克风权限"];
            } else if (type == AVMediaTypeVideo){
                [self unableAccessPermissions:@"无法访问您的相机权限"];
            }
        }
    } else if (status == AVAuthorizationStatusDenied) {
        !callBack?:callBack(NO);
        if (isAlert) {
            if (type == AVMediaTypeAudio) {
                [self expectAccessPermissions:@"开启麦克风权限"
                                      message:[NSString stringWithFormat:@"“%@”想访问您的麦克风，开启之后即可录音或播音", XYBUNDLE_PROJECT_NAME] ];
            } else if (type == AVMediaTypeVideo){
                [self expectAccessPermissions:@"开启相机权限"
                                      message:[NSString stringWithFormat:@"“%@”想访问您的相机，开启之后即可拍照或者拍摄", XYBUNDLE_PROJECT_NAME]];
            }
        }
    } else if (status == AVAuthorizationStatusAuthorized) {
        !callBack?:callBack(YES);
    } else if (status == AVAuthorizationStatusNotDetermined) {
        [AVCaptureDevice requestAccessForMediaType:type completionHandler:^(BOOL granted) {
            [XYExtentUtil executeMainForSafe:^{
                !callBack?:callBack(granted);
            }];
        }];
    }
}

/// 无法访问您的权限
+ (void)unableAccessPermissions:(NSString *)title {
    
    [XYExtentUtil executeMainForSafe:^{
        UIAlertController *alertController = [UIAlertController alertControllerWithTitle:title
                                                                                 message:@""
                                                                          preferredStyle: UIAlertControllerStyleAlert];
        [alertController addAction:[UIAlertAction actionWithTitle:[NSString stringWithFormat:@"%@",@"确定"]
                                                            style:UIAlertActionStyleDefault
                                                          handler:^(UIAlertAction * _Nonnull action) { }]];
        [[XYWindowUtil currentController] presentViewController:alertController
                                                       animated:YES
                                                     completion:nil];
    }];
}

/// 推荐打开权限
+ (void)expectAccessPermissions:(NSString *)title message:(NSString *)message {
    @XYWeakObj(self)

    [XYExtentUtil executeMainForSafe:^{
      @XYStrongObj(self)
        UIAlertController *alertController = [UIAlertController alertControllerWithTitle:title
                                                                                 message:message
                                                                          preferredStyle:UIAlertControllerStyleAlert];
        [alertController addAction:[UIAlertAction actionWithTitle:[NSString stringWithFormat:@"%@",@"以后再说"]
                                                            style:UIAlertActionStyleDefault
                                                          handler:^(UIAlertAction * _Nonnull action) {
        }]];
        [alertController addAction:[UIAlertAction actionWithTitle:[NSString stringWithFormat:@"%@",@"设置"]
                                                            style:UIAlertActionStyleDefault
                                                          handler:^(UIAlertAction * _Nonnull action) {
            [self jumpToSetting];
        }]];
        [[XYWindowUtil currentController] presentViewController:alertController
                                                       animated:YES
                                                     completion:nil];
    }];
}

+ (void)writeVideoToAbulmWithUrl:(NSURL *)url
                 collectionTitle:(NSString *)collectionTitle
               completionHandler:(void (^)(BOOL, NSString * _Nonnull))completionHandler {
    
    @XYWeakObj(self)
    [self writeVideoToAbulmWithUrl:url
                 completionHandler:^(BOOL success, NSError *error, NSString *assetUrlLocalIdentifier) {
        @XYStrongObj(self)
        if (success) {
            [self writeAssetToCustomCollection:collectionTitle
                          assetLocalIdentifier:assetUrlLocalIdentifier
                             completionHandler:completionHandler];
        } else {
            [XYExtentUtil executeMainForSafe:^{
                !completionHandler?:completionHandler(NO, error.localizedDescription);
            }];
        }
    }];
}

/// 保存视频资源到系统相册
+ (void)writeVideoToAbulmWithUrl:(NSURL *)url
               completionHandler:(void (^)(BOOL, NSError * _Nonnull, NSString * _Nonnull))completionHandler {
    __block NSString *assetUrlLocalIdentifier = nil;
    [[PHPhotoLibrary sharedPhotoLibrary] performChanges:^{
        //保存图片A到"相机胶卷"中
        if (@available(iOS 9.0, *)) {
            assetUrlLocalIdentifier = [PHAssetCreationRequest creationRequestForAssetFromVideoAtFileURL:url].placeholderForCreatedAsset.localIdentifier;
        }
    } completionHandler:^(BOOL success, NSError * _Nullable error) {
        !completionHandler?:completionHandler(success, error, assetUrlLocalIdentifier);
    }];
}

+ (void)writeImageToAbulmWithImage:(UIImage *)image
                   collectionTitle:(NSString *)collectionTitle
                 completionHandler:(void (^)(BOOL, NSString * _Nonnull))completionHandler {
    @XYWeakObj(self)
    [self writeImageToAbulmWithImage:image
                   completionHandler:^(BOOL success, NSError *error, NSString *assetImageLocalIdentifier) {
        @XYStrongObj(self)
        if (success){
            [self writeAssetToCustomCollection:collectionTitle
                          assetLocalIdentifier:assetImageLocalIdentifier
                             completionHandler:completionHandler];
        } else {
            [XYExtentUtil executeMainForSafe:^{
                !completionHandler?:completionHandler(NO, error.localizedDescription);
            }];
        }
    }];
}

/// 保存图片资源到系统相册
+ (void)writeImageToAbulmWithImage:(UIImage *)image
                 completionHandler:(void (^)(BOOL, NSError * _Nonnull, NSString * _Nonnull))completionHandler {
    
    __block NSString *assetImageLocalIdentifier = nil;
    [[PHPhotoLibrary sharedPhotoLibrary] performChanges:^{
        //保存图片A到"相机胶卷"中
        if (@available(iOS 9.0, *)) {
            assetImageLocalIdentifier = [PHAssetCreationRequest creationRequestForAssetFromImage:image].placeholderForCreatedAsset.localIdentifier;
        }
    } completionHandler:^(BOOL success, NSError * _Nullable error) {
        !completionHandler?:completionHandler(success,error,assetImageLocalIdentifier);
    }];
}

/// 添加资源到自定义相册
+ (void)writeAssetToCustomCollection:(NSString * _Nullable)collectionTitle
                assetLocalIdentifier:(NSString *)assetLocalIdentifier
                   completionHandler:(void (^)(BOOL isSuccess, NSString * _Nonnull error))completionHandler {
    // 获得相簿
    @XYWeakObj(self)
    [self getAssetCollection:collectionTitle
                    callBack:^(PHAssetCollection * _Nullable assetCollection) {
        @XYStrongObj(self)
        if (assetCollection){
            [self addCameraAssetToAlbum:assetLocalIdentifier
                        assetCollection:assetCollection
                      completionHandler:^(BOOL success, NSError *error) {
                [XYExtentUtil executeMainForSafe:^{
                    !completionHandler?:completionHandler(success, error.localizedDescription);
                }];
            }];
        } else {
            [XYExtentUtil executeMainForSafe:^{
                !completionHandler?:completionHandler(NO, @"获取相册失败");
            }];
        }
    }];
}

/// 添加相机资源到自定义相册
+ (void)addCameraAssetToAlbum:(NSString *)assetLocalIdentifier
              assetCollection:(PHAssetCollection *)assetCollection
            completionHandler:(void(^)(BOOL success, NSError *error))completionHandler {
    
    [[PHPhotoLibrary sharedPhotoLibrary] performChanges:^{
        // 添加"相机胶卷"中的资源A到"相簿"D中，获取图片
        PHAsset *asset = [PHAsset fetchAssetsWithLocalIdentifiers:@[assetLocalIdentifier] options:nil].lastObject;
        // 添加图片到相簿中的请求
        PHAssetCollectionChangeRequest *request = [PHAssetCollectionChangeRequest changeRequestForAssetCollection:assetCollection];
        // 添加图片到相簿
        [request insertAssets:@[asset]
                    atIndexes:[NSIndexSet indexSetWithIndex:0]];
    } completionHandler:^(BOOL success, NSError * _Nullable error) {
        completionHandler(success, error);
    }];
}

///获取自定义相册
+ (void)getAssetCollection:(NSString * _Nullable)collectionTitle
                  callBack:(void(^)(PHAssetCollection * __nullable assetCollection))callBack {
    if (!collectionTitle || collectionTitle.length == 0) {
        collectionTitle = XYBUNDLE_PROJECT_NAME;
    }
    
    /// 查找相册
    PHFetchResult<PHAssetCollection *> *assetCollections = [PHAssetCollection fetchAssetCollectionsWithType:PHAssetCollectionTypeAlbum subtype:PHAssetCollectionSubtypeAlbumRegular options:nil];
    for (PHAssetCollection *assetCollection in assetCollections) {
        if ([assetCollection.localizedTitle isEqualToString:collectionTitle]) {
            callBack(assetCollection);
            return ;
        }
    }
    
    /// 创建相册
    NSError *error = nil;
    __block NSString *assetCollectionLocalIdentifier = nil;
    [[PHPhotoLibrary sharedPhotoLibrary] performChangesAndWait:^{
        assetCollectionLocalIdentifier = [PHAssetCollectionChangeRequest creationRequestForAssetCollectionWithTitle:collectionTitle].placeholderForCreatedAssetCollection.localIdentifier;
    } error:&error];
    if (error) {
        callBack(nil);
    } else {
        PHAssetCollection *assetCollection = [PHAssetCollection fetchAssetCollectionsWithLocalIdentifiers:@[assetCollectionLocalIdentifier] options:nil].lastObject;
        callBack(assetCollection);
    }
}

+ (void)jumpToSetting {
    
    NSURL *url = [NSURL URLWithString: UIApplicationOpenSettingsURLString];
    if ([[UIApplication sharedApplication] canOpenURL:url]) {
        if (@available(iOS 10.0, *)){
            [[UIApplication sharedApplication] openURL:url options:@{ } completionHandler:nil];
        } else {
            #pragma clang diagnostic push
            #pragma clang diagnostic ignored "-Wdeprecated-declarations"
            [[UIApplication sharedApplication] openURL:url];
            #pragma clang diagnostic pop
        }
    }
}

+ (BOOL)canOpenUrlWithUrlString:(NSString *)urlString {
   
    NSURL *url = [NSURL URLWithString:urlString];
    return [self canOpenUrlWithUrl:url];
}

+ (BOOL)canOpenUrlWithUrl:(NSURL *)url {
   
    return [[UIApplication sharedApplication] canOpenURL:url];
}

+ (void)openUrlWithUrlString:(NSString *)urlString
           completionHandler:(void (^)(bool))completionHandler {
    
    NSURL *url = [NSURL URLWithString:urlString];
    [self openUrlWithUrl:url completionHandler:completionHandler];
}

+ (void)openUrlWithUrl:(NSURL *)url
     completionHandler:(void (^)(bool))completionHandler {
    
    if (![self canOpenUrlWithUrl:url]) {
        !completionHandler?:completionHandler(NO);
        return;
    }
    
    if (@available(iOS 10.0, *)) {
        [[UIApplication sharedApplication] openURL:url
                                           options:@{}
                                 completionHandler:completionHandler];
    } else {
        [[UIApplication sharedApplication] openURL:url];
    }
}

@end
