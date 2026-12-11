#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>
#import <objc/runtime.h>
#import <objc/message.h>

NS_ASSUME_NONNULL_BEGIN

// ============================================================================
// Safe Runtime Dispatch Helpers (arm64-safe objc_msgSend casts)
// ============================================================================

static inline id _Nullable TMSafePerformObject(id _Nullable target, SEL selector) {
    if (!target || ![target respondsToSelector:selector]) {
        return nil;
    }
    return ((id (*)(id, SEL))objc_msgSend)(target, selector);
}

static inline BOOL TMSafePerformBool(id _Nullable target, SEL selector, BOOL fallback) {
    if (!target || ![target respondsToSelector:selector]) {
        return fallback;
    }
    return ((BOOL (*)(id, SEL))objc_msgSend)(target, selector);
}

static inline void TMSafePerformVoid(id _Nullable target, SEL selector) {
    if (!target || ![target respondsToSelector:selector]) {
        return;
    }
    ((void (*)(id, SEL))objc_msgSend)(target, selector);
}

static inline void TMSafePerformVoidBool(id _Nullable target, SEL selector, BOOL value) {
    if (!target || ![target respondsToSelector:selector]) {
        return;
    }
    ((void (*)(id, SEL, BOOL))objc_msgSend)(target, selector, value);
}

static inline void TMSafePerformVoidBoolAnimated(id _Nullable target, SEL selector, BOOL value, BOOL animated) {
    if (!target || ![target respondsToSelector:selector]) {
        return;
    }
    ((void (*)(id, SEL, BOOL, BOOL))objc_msgSend)(target, selector, value, animated);
}

// ============================================================================
// Window & ViewController Lookup (iOS 15+ UIWindowScene safe)
// ============================================================================

static inline UIWindow * _Nullable TMActiveKeyWindow(void) {
    NSSet<UIScene *> *scenes = UIApplication.sharedApplication.connectedScenes;
    UIWindow *fallback = nil;
    for (UIScene *scene in scenes) {
        if (![scene isKindOfClass:[UIWindowScene class]]) {
            continue;
        }
        UIWindowScene *windowScene = (UIWindowScene *)scene;
        for (UIWindow *window in windowScene.windows) {
            if (window.isKeyWindow) {
                return window;
            }
            if (!fallback && !window.isHidden && window.windowLevel == UIWindowLevelNormal) {
                fallback = window;
            }
        }
    }
    return fallback;
}

static inline UIViewController * _Nullable TMTopMostViewController(void) {
    UIWindow *window = TMActiveKeyWindow();
    UIViewController *top = window.rootViewController;
    while (top) {
        if (top.presentedViewController && !top.presentedViewController.isBeingDismissed) {
            top = top.presentedViewController;
        } else if ([top isKindOfClass:[UINavigationController class]]) {
            UIViewController *visible = ((UINavigationController *)top).visibleViewController;
            if (!visible || visible == top) break;
            top = visible;
        } else if ([top isKindOfClass:[UITabBarController class]]) {
            UIViewController *selected = ((UITabBarController *)top).selectedViewController;
            if (!selected || selected == top) break;
            top = selected;
        } else {
            break;
        }
    }
    return top;
}

// ============================================================================
// Private TikTok (AWE Framework) Class Declarations
// Note: TikTok internals vary slightly by version; all hooks guard access via
// respondsToSelector: / runtime class checks so missing symbols never crash.
// ============================================================================

@interface AWEAwemeModel : NSObject
@property (nonatomic, assign, readonly) BOOL isAds;
@property (nonatomic, assign, readonly) BOOL isLive;
@property (nonatomic, assign, readonly) NSInteger awemeType;
@property (nonatomic, copy, readonly, nullable) NSString *itemID;
@end

@interface AWEPlayInteractionViewController : UIViewController
@property (nonatomic, strong, nullable) AWEAwemeModel *model;
@property (nonatomic, strong, nullable) AWEAwemeModel *awemeModel;
- (void)setHide:(BOOL)hidden;
- (void)hideAllElements:(BOOL)hidden exceptArray:(nullable NSArray *)exceptArray;
@end

@interface AWEPlayInteractionProgressController : UIViewController
@property (nonatomic, strong, nullable) UISlider *progressSlider;
- (BOOL)shouldShowProgressBar;
- (void)setHidden:(BOOL)hidden animated:(BOOL)animated;
- (void)showProgressBar;
- (void)updateProgressSliderWithTime:(double)time totalDuration:(double)duration;
@end

@interface AWEFeedProgressSlider : UISlider
@property (nonatomic, assign) BOOL isActive;
@property (nonatomic, strong, nullable) UIColor *minimumTrackTintColor;
@property (nonatomic, strong, nullable) UIColor *maximumTrackTintColor;
@end

@interface AWEFeedTableViewController : UIViewController
@end

@interface AWEFeedCellViewController : UIViewController
@property (nonatomic, strong, nullable) AWEPlayInteractionViewController *interactionController;
@end

@interface AWEFeedContainerViewController : UIViewController
@end

@interface AWEFeedSegmentedControl : UIView
@end

@interface AWETabBar : UIView
@property (nonatomic, copy, nullable) NSArray<UIView *> *tabBarButtons;
@property (nonatomic, strong, nullable) UIButton *plusButton;
@end

@interface AWETabBarController : UITabBarController
@end

@interface AWEAwemePlayVideoPlayerController : UIViewController
@property (nonatomic, strong, nullable) UIView *contentView;
@end

@interface AWESettingBaseViewController : UIViewController
@end

NS_ASSUME_NONNULL_END
