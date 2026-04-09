//
//  XYUUKeyChain.h
//  XYExtentUtil
//
//  Created by XLee on 2017/3/29.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface XYUUKeyChain : NSObject

/**
 * 获取设备的UUID 并存储
 */
+ (NSString *)getUUIDByKeyChain;

/**
 * 删除存储的UUID的存储;
*/
+ (void)deleteUUIDByKeyChain;

@end

NS_ASSUME_NONNULL_END
