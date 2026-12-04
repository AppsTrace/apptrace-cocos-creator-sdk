#import <Foundation/Foundation.h>

#import "ApptraceSDK/Apptrace.h"

@interface ApptraceBridge : NSObject<ApptraceDelegate>

@property (nonatomic, assign, readonly) BOOL hasInit;

+ (ApptraceBridge *_Nonnull)shared;

/**
 * ApptraceSDK 初始化
 */
+ (void)startInit;

/**
 * 设置SDK不访问剪切板
 */
+ (void)disableClipboard;

/**
 * 处理 Universal link 逻辑
 * @param userActivity 通过Universal link调起时，包含系统回调回来的URL信息的NSUserActivity
 * @return bool Apptrace是否成功识别该URL
 */
+ (BOOL)handleUniversalLink:(NSUserActivity * _Nullable)userActivity;

@end

