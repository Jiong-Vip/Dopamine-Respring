// 注销 Respring tweak: injected into SpringBoard. Triggered by the
// Control Center module via Darwin notification. Resprings SpringBoard
// (jailbreak and tweaks stay active).
#import <UIKit/UIKit.h>
#import <CoreFoundation/CoreFoundation.h>
#import <objc/runtime.h>
#import <unistd.h>

static void RespringLog(NSString *event) {
    NSString *dir = @"/var/mobile/Library/Respring";
    [[NSFileManager defaultManager] createDirectoryAtPath:dir
        withIntermediateDirectories:YES attributes:nil error:nil];
    NSString *line = [NSString stringWithFormat:@"%@ %@\n",
        [NSDate date], event];
    NSString *path = [dir stringByAppendingPathComponent:@"debug.log"];
    NSFileHandle *fh = [NSFileHandle fileHandleForWritingAtPath:path];
    if (!fh) {
        [line writeToFile:path atomically:YES encoding:NSUTF8StringEncoding error:nil];
        return;
    }
    [fh seekToEndOfFile];
    [fh writeData:[line dataUsingEncoding:NSUTF8StringEncoding]];
    [fh closeFile];
}

static void RespringNow(void) {
    RespringLog(@"respring requested");
    // Preferred: FrontBoard system service exit-and-relaunch.
    Class cls = NSClassFromString(@"FBSystemService");
    if (cls && [cls respondsToSelector:@selector(sharedInstance)]) {
        id service = [cls performSelector:@selector(sharedInstance)];
        SEL sel = @selector(exitAndRelaunch:);
        if (service && [service respondsToSelector:sel]) {
            NSMethodSignature *sig = [service methodSignatureForSelector:sel];
            NSInvocation *inv = [NSInvocation invocationWithMethodSignature:sig];
            inv.target = service;
            inv.selector = sel;
            BOOL yes = YES;
            [inv setArgument:&yes atIndex:2];
            [inv invoke];
            // If we are still alive shortly after, fall through to exit.
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)),
                           dispatch_get_main_queue(), ^{
                RespringLog(@"exitAndRelaunch did not exit, forcing _exit");
                _exit(0);
            });
            return;
        }
    }
    // Fallback: exiting SpringBoard makes launchd relaunch it.
    RespringLog(@"FBSystemService unavailable, forcing _exit");
    _exit(0);
}

static void RespringCallback(CFNotificationCenterRef center, void *observer,
                             CFNotificationName name, const void *object,
                             CFDictionaryRef userInfo) {
    dispatch_async(dispatch_get_main_queue(), ^{
        RespringNow();
    });
}

__attribute__((constructor))
static void RespringInit(void) {
    CFNotificationCenterAddObserver(CFNotificationCenterGetDarwinNotifyCenter(),
        NULL, RespringCallback, CFSTR("com.jiong.respring.now"),
        NULL, CFNotificationSuspensionBehaviorDeliverImmediately);
    RespringLog(@"loaded");
}
