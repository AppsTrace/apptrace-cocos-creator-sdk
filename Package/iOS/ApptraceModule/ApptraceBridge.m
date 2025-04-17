#import "ApptraceBridge.h"

#import "platform/apple/JsbBridgeWrapper.h"

static NSString * const kCallJSInstallEvent = @"installEvent";
static NSString * const kCallJSWakeUpEvent = @"wakeUpEvent";

static NSString * const kCode = @"code";
static NSString * const kMmsg = @"msg";
static NSString * const kParamsData = @"paramsData";

@interface ApptraceBridge ()

@property (nonatomic, assign) BOOL hasInit;

@property (nonatomic, copy) NSString *wakeUpTrace;
@property (nonatomic, assign) BOOL hasGetWakeUp;

@end

@implementation ApptraceBridge

+ (ApptraceBridge *)shared {
    static ApptraceBridge *sharedInstance = nil;
    static dispatch_once_t onceToken;
    
    dispatch_once(&onceToken, ^{
        sharedInstance = [[ApptraceBridge alloc] init];
    });
    return sharedInstance;
}

+ (void)startInit {
    ApptraceBridge * sharedInstance = [ApptraceBridge shared];
    
    if (sharedInstance.hasInit) {
        return;
    }
    
    // 把此处的appKey替换为管理平台分配的key
    [Apptrace initWithDelegate:sharedInstance appKey:@"se3wx47bse"];
    
    sharedInstance.hasInit = YES;
    
    // 注册ts的函数调用
    [self _addScriptEventListeners];
}

+ (void)_addScriptEventListeners {
    [[JsbBridgeWrapper sharedInstance] addScriptEventListener:@"getInstall" listener:^(NSString *message) {
        [ApptraceBridge _getInstall];
    }];
    
    [[JsbBridgeWrapper sharedInstance] addScriptEventListener:@"registerWakeUp" listener:^(NSString *message) {
        [ApptraceBridge _registerWakeUp];
    }];
}

+ (void)_getInstall {
    [Apptrace getInstall:^(AppInfo * _Nullable appData) {
        if (appData == nil) {
            NSString* ret = [ApptraceBridge _parseToResultDict:-1 msg:@"Extract data fail." paramsData:@""];
            
            [[JsbBridgeWrapper sharedInstance] dispatchEventToScript:kCallJSInstallEvent arg:ret];
            
            return;
        }
        
        NSString* ret = [ApptraceBridge _parseToResultDict:200 msg:@"Success" paramsData:appData.paramsData];
        
        [[JsbBridgeWrapper sharedInstance] dispatchEventToScript:kCallJSInstallEvent arg:ret];
    } fail:^(NSInteger code, NSString * _Nonnull message) {
        NSString* ret = [ApptraceBridge _parseToResultDict:code msg:message paramsData:@""];
        
        [[JsbBridgeWrapper sharedInstance] dispatchEventToScript:kCallJSInstallEvent arg:ret];
    }];
}

+ (void)_registerWakeUp {
    ApptraceBridge *sharedInstance = [ApptraceBridge shared];
    
    sharedInstance.hasGetWakeUp = YES;
    
    if (sharedInstance.wakeUpTrace != nil && sharedInstance.wakeUpTrace.length > 0) {
        [[JsbBridgeWrapper sharedInstance] dispatchEventToScript:kCallJSWakeUpEvent arg:sharedInstance.wakeUpTrace];
        
        sharedInstance.wakeUpTrace = nil;
    }
}

+ (void)disableClipboard {
    [Apptrace disableClipboard];
}

+ (BOOL)handleUniversalLink:(NSUserActivity * _Nullable)userActivity {
    return [Apptrace handleUniversalLink:userActivity];
}

#pragma mark - ApptraceDelegate

- (void)handleWakeUp:(AppInfo *)appData {
    if (appData == nil) {
        return;
    }
    
    NSString* ret = [ApptraceBridge _parseToResultDict:200 msg:@"Success" paramsData:appData.paramsData];
    
    ApptraceBridge *sharedInstance = [ApptraceBridge shared];
    
    if (sharedInstance.hasGetWakeUp) {
        [[JsbBridgeWrapper sharedInstance] dispatchEventToScript:kCallJSWakeUpEvent arg:ret];
        
        sharedInstance.wakeUpTrace = nil;
    } else {
        sharedInstance.wakeUpTrace = ret;
    }
    
}

#pragma mark - Private

+ (NSString *)_parseToResultDict:(NSInteger)code msg:(NSString *)msg paramsData:(NSString *)paramsData {
    NSMutableDictionary* dict = [[NSMutableDictionary alloc] init];
    dict[kCode] = [NSNumber numberWithInteger:code];
    dict[kMmsg] = msg ?: @"";
    dict[kParamsData] = paramsData ?: @"";
    
    NSError *error;
    NSData *jsonData = [NSJSONSerialization dataWithJSONObject:dict
                                                       options:0
                                                         error:&error];
    if (jsonData != nil) {
        NSString *jsonString = [[NSString alloc] initWithData:jsonData encoding:NSUTF8StringEncoding];
        return jsonString;
    } else {
        return @"";
    }
}

@end
