//
//  XYBaseConvenienceBundle.m
//  XYCameraModule
//
//  Created by XLee on 2022/4/18.
//

#import "XYBaseConvenienceBundle.h"

@protocol _XYImageAdaptNode <NSObject>

// 图片加载器
- (UIImage * _Nullable)loadImage:(NSString *)imagePath;
@property(nonatomic,copy)NSString *str;
@end

@interface _XYXBaseImageBuilder : NSObject<_XYImageAdaptNode>
@property(nonatomic,weak)id<_XYImageAdaptNode> successor;
- (instancetype)initWithSuccessor:(id<_XYImageAdaptNode>)successor;
@end
@implementation _XYXBaseImageBuilder

- (instancetype)initWithSuccessor:(id<_XYImageAdaptNode>)successor {
    if (self = [super init]) {
        self.successor = successor;
    }
    return self;
}

/*默认实现一下 为了不显示警告⚠️，此方法是需要子类去实现的*/
- (UIImage * _Nullable)loadImage:(NSString *)imagePath {
    return nil;
}
@synthesize str;

@end

@interface _XYX1ImageBuilder : _XYXBaseImageBuilder
@end
@implementation _XYX1ImageBuilder
- (UIImage * _Nullable)loadImage:(NSString *)imagePath {
    NSString *filePath = [NSString stringWithFormat:@"%@%@",imagePath,@".png"];
    UIImage *image = [[UIImage alloc] initWithContentsOfFile:filePath];
    if (image) return image;
    return [self.successor loadImage:imagePath];
}
@end

@interface _XYX2ImageBuilder : _XYXBaseImageBuilder
@end
@implementation _XYX2ImageBuilder
- (UIImage * _Nullable)loadImage:(NSString *)imagePath {
    NSString *filePath = [NSString stringWithFormat:@"%@%@",imagePath,@"@2x.png"];
    UIImage *image = [[UIImage alloc] initWithContentsOfFile:filePath];
    if (image) return image;
    return [self.successor loadImage:imagePath];
}
@end

@interface _XYX3ImageBuilder : _XYXBaseImageBuilder
@end
@implementation _XYX3ImageBuilder
- (UIImage * _Nullable)loadImage:(NSString *)imagePath {
    NSString *filePath = [NSString stringWithFormat:@"%@%@",imagePath,@"@3x.png"];
    UIImage *image = [[UIImage alloc] initWithContentsOfFile:filePath];
    if (image) return image;
    return [self.successor loadImage:imagePath];
}
@end

@class _XYX1ImageBuilder;
@interface _XYImageBuilder : NSObject
+ (id<_XYImageAdaptNode>)x1ImageBuilder;
+ (id<_XYImageAdaptNode>)x2ImageBuilder;
+ (id<_XYImageAdaptNode>)x3ImageBuilder;
+ (UIImage * _Nullable)loadImage:(NSString *)imagePath;

@end

@implementation _XYImageBuilder

+ (UIImage * _Nullable)loadImage:(NSString *)imagePath {
    CGFloat scale = [UIScreen mainScreen].scale;
    if (ABS(scale - 3) <= 0.01) {
        return [[self x3ImageBuilder] loadImage:imagePath];
    } else if (ABS(scale - 2) <= 0.01) {
        return [[self x2ImageBuilder] loadImage:imagePath];
    } else {
        return [[self x1ImageBuilder] loadImage:imagePath];
    }
}
+ (id<_XYImageAdaptNode>)x1ImageBuilder {
    return [[_XYX1ImageBuilder alloc] initWithSuccessor:[[_XYX2ImageBuilder alloc] initWithSuccessor:[[_XYX3ImageBuilder alloc] init]]];
}
+ (id<_XYImageAdaptNode>)x2ImageBuilder {
    return [[_XYX2ImageBuilder alloc] initWithSuccessor:[[_XYX3ImageBuilder alloc] initWithSuccessor:[[_XYX1ImageBuilder alloc] init]]];
}
+ (id<_XYImageAdaptNode>)x3ImageBuilder {
    return [[_XYX3ImageBuilder alloc] initWithSuccessor:[[_XYX2ImageBuilder alloc] initWithSuccessor:[[_XYX1ImageBuilder alloc] init]]];
}
@end

@interface XYBaseConvenienceBundle ()
@property(nonatomic,strong, nullable)NSString *path;
@property(nonatomic,strong)NSString *bundlePath;
@property(nonatomic,strong)NSString *bundleName;
@end

@implementation XYBaseConvenienceBundle

- (instancetype)initWithBundlePath:(NSString *)bundlePath
                        bundleName:(NSString *)bundleName
                              path:(NSString *)path {
    if (self = [super init]) {
        self.bundlePath = bundlePath;
        self.bundleName = bundleName;
        self.path = path;
    }
    return self;
}

- (UIImage *)imageNamed:(NSString *)imageName path:(NSString *)path {
    
    NSString *imagePath = [NSString stringWithFormat:@"%@/%@/",self.bundlePath,self.bundleName];
    if (path && path.length > 0) {
        imagePath = [NSString stringWithFormat:@"%@%@/",imagePath,path];
    } else if (self.path && self.path.length > 0) {
        imagePath = [NSString stringWithFormat:@"%@%@/",imagePath,self.path];
    }
    imagePath = [NSString stringWithFormat:@"%@%@",imagePath,imageName];
    return [_XYImageBuilder loadImage:imagePath];
}

@end
