//
//  XYCommonDefine.h
//  Pods
//
//  Created by XLee on 2017/4/22.
//

#ifndef XYCommonDefine_h
#define XYCommonDefine_h

#define XYWeakObj(o) try{}@finally{} __weak typeof(o) o##Weak = o;
#define XYStrongObj(o) autoreleasepool{} __strong typeof(o) o = o##Weak;

#define XYSCREEN_WIDTH [UIScreen mainScreen].bounds.size.width
#define XYSCREEN_HEIGHT [UIScreen mainScreen].bounds.size.height
#define XYSAFEAREAINSETS [XYWindowUtil rootWindow].safeAreaInsets
#define XYSCREEN_STATUSHEIGHT ((XYSAFEAREAINSETS.top == 0) ? 20 : XYSAFEAREAINSETS.top)
#define XYSCREEN_NAVBARHEIGHT (XYSCREEN_STATUSHEIGHT + 44)
#define XYSCREEN_TOUCHBARHEIGHT XYSAFEAREAINSETS.bottom
#define XYSCREEN_TABBARHEIGHT (XYSCREEN_TOUCHBARHEIGHT +49)
 
#define XYSCREEN_SCALE_IP6_WIDTH(x) (x * (XYSCREEN_WIDTH / 375.0))
#define XYSCREEN_SCALE_IP6_HEIGHT(x) (x * (XYSCREEN_HEIGHT / 667.0))

#define XY_Mask8(x) ( (x) & 0xFF )
#define XY_R(x) ( XY_Mask8(x) )
#define XY_G(x) ( XY_Mask8(x >> 8 ) )
#define XY_B(x) ( XY_Mask8(x >> 16) )
#define XY_A(x) ( XY_Mask8(x >> 24) )
#define XY_RGBAMake(r, g, b, a) (XY_Mask8(r) | XY_Mask8(g) << 8 | XY_Mask8(b) << 16 | XY_Mask8(a) << 24 )
#define XY_OBJC_NIL_ISEMPTY(a) (a == nil || [a isEqual:[NSNull null]])

/// 输出日志
#ifdef DEBUG
    #define XYCommonLog(...) NSLog(__VA_ARGS__)
#else
    #define XYCommonLog(...)
#endif

/// 获取mainBundle 字典信息
#define XYBUNDLEINFO [NSBundle mainBundle].infoDictionary

/// 获取项目名，如果项目名为nil 则获取工程名代替
#define XYBUNDLE_PROJECT_NAME ((XYBUNDLEINFO[@"CFBundleDisplayName"] == nil) ? XYBUNDLEINFO[@"CFBundleName"] : XYBUNDLEINFO[@"CFBundleDisplayName"])

#endif /* XYCommonDefine_h */
