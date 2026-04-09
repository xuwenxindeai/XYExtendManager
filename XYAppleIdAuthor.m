//
//  XYAppleIdAuthor.m
//  XYExtentUtil
//
//  Created by XLee on 2022/4/11.
//

#import "XYAppleIdAuthor.h"
#import <AuthenticationServices/AuthenticationServices.h>
#import "XYWindowUtil.h"
#import "XYExtentUtil.h"

@interface XYAppleIdAuthor ()
<
ASAuthorizationControllerDelegate,
ASAuthorizationControllerPresentationContextProviding
>

@property(nonatomic, copy) void (^ _Nullable completionHandler)(NSString * _Nullable, NSString * _Nullable, NSString * _Nullable);
@property(nonatomic, copy) void (^ _Nullable completionError)(XYAuthorizationError);

@end
@implementation XYAppleIdAuthor

+ (instancetype)shareInstance {
    static XYAppleIdAuthor *_instance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        _instance = [[self alloc] init];
    });
    return _instance;
}

- (void)authorizationAppleID:(void (^)(NSString * _Nullable, NSString * _Nullable, NSString * _Nullable))completionHandler
                       error:(void (^)(XYAuthorizationError))completionError {
    XYAppleIdAuthor.shareInstance.completionHandler = completionHandler;
    XYAppleIdAuthor.shareInstance.completionError = completionError;
    [XYExtentUtil executeMainForSafe:^{
        if (@available(iOS 13.0, *)) {
             ASAuthorizationAppleIDProvider *provider = [[ASAuthorizationAppleIDProvider alloc] init];
             ASAuthorizationAppleIDRequest *request = [provider createRequest];
             request.requestedScopes = @[ASAuthorizationScopeFullName, ASAuthorizationScopeEmail];
             ASAuthorizationController *authorizationVC = [[ASAuthorizationController alloc] initWithAuthorizationRequests:@[request]];
             authorizationVC.delegate = XYAppleIdAuthor.shareInstance;
             authorizationVC.presentationContextProvider = XYAppleIdAuthor.shareInstance;
             [authorizationVC performRequests];
         }
    }];
    
}

- (void)authorizationController:(ASAuthorizationController *)controller
   didCompleteWithAuthorization:(ASAuthorization *)authorization API_AVAILABLE(ios(13.0)) {
    
    if ([authorization.credential isKindOfClass:[ASAuthorizationAppleIDCredential class]]) {
        ASAuthorizationAppleIDCredential *credential = (ASAuthorizationAppleIDCredential *)authorization.credential;
        NSString *identityToken = [[NSString alloc] initWithData:credential.identityToken encoding:NSUTF8StringEncoding];
        NSString *authorizationCode = [[NSString alloc] initWithData:credential.authorizationCode encoding:NSUTF8StringEncoding];
        NSString *user = credential.user;

        [XYExtentUtil executeMainForSafe:^{
            !XYAppleIdAuthor.shareInstance.completionHandler?:XYAppleIdAuthor.shareInstance.completionHandler(identityToken,authorizationCode,user);
        }];
    }
}

- (void)authorizationController:(ASAuthorizationController *)controller didCompleteWithError:(NSError *)error API_AVAILABLE(ios(13.0)) {
    
    [XYExtentUtil executeMainForSafe:^{
        switch (error.code) {
               case ASAuthorizationErrorCanceled:
               case ASAuthorizationErrorFailed:
               case ASAuthorizationErrorInvalidResponse:
               case ASAuthorizationErrorNotHandled:
               case ASAuthorizationErrorUnknown:

                !XYAppleIdAuthor.shareInstance.completionError?:XYAppleIdAuthor.shareInstance.completionError((XYAuthorizationError)error.code);
                   break;
            default:
                !XYAppleIdAuthor.shareInstance.completionError?:XYAppleIdAuthor.shareInstance.completionError(XYAuthorizationErrorUnknown);
                   break;
           }
    }];
}

- (nonnull ASPresentationAnchor)presentationAnchorForAuthorizationController:(nonnull ASAuthorizationController *)controller  API_AVAILABLE(ios(13.0)) {
   
    return XYWindowUtil.rootWindow;
}

@end
