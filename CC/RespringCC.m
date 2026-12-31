#import <UIKit/UIKit.h>
#import <CoreFoundation/CoreFoundation.h>

@interface CCUIToggleModule : NSObject
@property(nonatomic, assign, getter=isSelected) BOOL selected;
- (UIImage *)iconGlyph;
- (UIColor *)selectedColor;
- (void)refreshState;
@end

@interface RespringCCModule : CCUIToggleModule {
    BOOL _selected;
}
@end

@implementation RespringCCModule

- (UIImage *)iconGlyph {
    NSBundle *bundle = [NSBundle bundleForClass:[self class]];
    UIImage *image = [UIImage imageNamed:@"glyph" inBundle:bundle
               compatibleWithTraitCollection:nil];
    if (image) {
        return [image imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal];
    }
    return [UIImage systemImageNamed:@"arrow.clockwise.circle"];
}

- (UIColor *)selectedColor {
    return [UIColor systemTealColor];
}

- (BOOL)isSelected {
    return _selected;
}

- (void)setSelected:(BOOL)selected {
    _selected = selected;
    [super refreshState];
    if (selected) {
        CFNotificationCenterPostNotification(CFNotificationCenterGetDarwinNotifyCenter(),
                                             CFSTR("com.jiong.respring.now"),
                                             NULL, NULL, true);
        dispatch_async(dispatch_get_main_queue(), ^{
            self->_selected = NO;
            [super refreshState];
        });
    }
}

@end
