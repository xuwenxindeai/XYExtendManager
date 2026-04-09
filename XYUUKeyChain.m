//
//  XYUUKeyChain.m
//  XYExtentUtil
//
//  Created by XLee on 2017/3/29.
//

#import "XYUUKeyChain.h"
#import <AdSupport/AdSupport.h>
#import "XYCommonDefine.h"

@implementation XYUUKeyChain

/**  获取UUID*/
+ (NSString *)getUUIDByKeyChain {
   
    // 这个key的前缀最好是你的BundleID
    NSString *uuidStr = (NSString*)[XYUUKeyChain loadKeychain];
    //首次执行该方法时，uuid为空
    if([uuidStr isEqualToString:@""]|| !uuidStr) {
        // 获取UUID 这个是要引入<AdSupport/AdSupport.h>的
        uuidStr = [[[ASIdentifierManager sharedManager] advertisingIdentifier] UUIDString];
        if(uuidStr.length == 0 || [uuidStr isEqualToString:@"00000000-0000-0000-0000-000000000000"]) {
            // 生成一个uuid的方法
            CFUUIDRef uuidRef= CFUUIDCreate(kCFAllocatorDefault);
            uuidStr = (NSString*)CFBridgingRelease(CFUUIDCreateString(kCFAllocatorDefault,uuidRef));
            CFRelease(uuidRef);
        }
        
        //将该uuid保存到keychain
        [XYUUKeyChain saveWithKeychain:uuidStr];
    }
    return uuidStr;
}

+ (NSMutableDictionary*)getKeychainQuery {
    
    NSString *bundleId = [self bundleIdentifier];
    return[NSMutableDictionary dictionaryWithObjectsAndKeys:
           (id)kSecClassGenericPassword,(id)kSecClass,
           bundleId,(id)kSecAttrService,
           bundleId,(id)kSecAttrAccount,
           (id)kSecAttrAccessibleAfterFirstUnlock,(id)kSecAttrAccessible,
           nil];
}
 
+ (void)saveWithKeychain:(id)uuid {
    
    NSMutableDictionary *keychainQuery = [self getKeychainQuery];
    SecItemDelete((CFDictionaryRef)keychainQuery);
    
    if (@available(iOS 11.0, *)) {
        [keychainQuery setObject:[NSKeyedArchiver archivedDataWithRootObject:uuid requiringSecureCoding:YES error:nil] forKey:(id)kSecValueData];
    } else {
        [keychainQuery setObject:[NSKeyedArchiver archivedDataWithRootObject:uuid]forKey:(id)kSecValueData];
    }
    
    SecItemAdd((CFDictionaryRef)keychainQuery,NULL);
}
 
+ (id)loadKeychain {
    
    id ret = nil;
    NSMutableDictionary*keychainQuery = [self getKeychainQuery];
    [keychainQuery setObject:(id)kCFBooleanTrue forKey:(id)kSecReturnData];
    [keychainQuery setObject:(id)kSecMatchLimitOne forKey:(id)kSecMatchLimit];
    CFDataRef keyData =NULL;
    if(SecItemCopyMatching((CFDictionaryRef)keychainQuery,(CFTypeRef*)&keyData) ==noErr) {
        @try{
            if (@available(iOS 11.0, *)) {
                ret = [NSKeyedUnarchiver unarchivedObjectOfClasses:
                           [NSSet setWithArray:
                                @[NSArray.class,
                                  NSMutableArray.class,
                                  NSDictionary.class,
                                  NSMutableDictionary.class,
                                  NSString.class,
                                  NSMutableString.class,
                                  NSMutableData.class,
                                  NSData.class,
                                  NSNull.class,
                                  NSValue.class,
                                  NSDate.class]
                            ] fromData:(__bridge NSData*)keyData error:nil];
            } else {
                ret = [NSKeyedUnarchiver unarchiveObjectWithData:(__bridge NSData*)keyData];
            }
        }@catch(NSException *e) {
          XYCommonLog(@"Unarchiveof %@ failed: %@", [self bundleIdentifier], e);
        }@finally{
            
        }
    }
    if(keyData) CFRelease(keyData);
    return ret;
}
 
+ (void)deleteUUIDByKeyChain {
    
    NSMutableDictionary *keychainQuery = [self getKeychainQuery];
    SecItemDelete((CFDictionaryRef)keychainQuery);
}

+ (NSString *)bundleIdentifier {
  
    return [[NSBundle mainBundle] bundleIdentifier];
}

@end
