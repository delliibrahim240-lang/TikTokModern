#import "TikTokHeaders.h"
#import "TMConfig.h"
#import "TMHooks.h"

static void *kTMCleanModeActiveKey = &kTMCleanModeActiveKey;
static void *kTMCleanButtonKey = &kTMCleanButtonKey;
static void *kTMCleanObserverInstalledKey = &kTMCleanObserverInstalledKey;
static void *kTMLastNativeHideKey = &kTMLastNativeHideKey;
static NSInteger const kTMCleanButtonTag = 0x544D434C; // 'TMCL'

static BOOL TMViewLooksLikeProgressControl(UIView *view) {
    if (!view) return NO;
    if ([view isKindOfClass:[UISlider class]]) return YES;
    NSString *cls = NSStringFromClass([view class]);
    if ([cls containsString:@"Progress"] || [cls containsString:@"Slider"] || [cls containsString:@"Scrub"]) {
        return YES;
    }
    return NO;
}

static BOOL TMViewLooksLikeClutter(UIView *view) {
    if (!view) return NO;
    NSString *cls = [NSStringFromClass([view class]) lowercaseString];
    NSArray<NSString *> *clutterTokens = @[
        @"anchor", @"ecommerce", @"ecom", @"shop", @"mall",
        @"goods", @"product", @"promo", @"banner", @"sticker",
        @"adtag", @"adlabel", @"adcard", @"liveguide", @"poll",
        @"commercial", @"shopping", @"coupon"
    ];
    for (NSString *token in clutterTokens) {
        if ([cls containsString:token]) {
            return YES;
        }
    }
    return NO;
}

static void TMApplyClutterAndVignetteRules(UIView *root, BOOL hideClutter, BOOL hideVignette, NSInteger depth) {
    if (!root || depth > 5) return;
    if (root.tag == kTMCleanButtonTag) return;

    for (UIView *sub in root.subviews) {
        if (sub.tag == kTMCleanButtonTag) continue;
        if (TMViewLooksLikeProgressControl(sub)) continue;

        if (hideClutter && TMViewLooksLikeClutter(sub)) {
            sub.hidden = YES;
            sub.alpha = 0.0;
            continue;
        }

        if (hideVignette) {
            NSString *cls = [NSStringFromClass([sub class]) lowercaseString];
            BOOL isGradientView = [sub.layer isKindOfClass:[CAGradientLayer class]] ||
                                  [cls containsString:@"gradient"] ||
                                  [cls containsString:@"maskview"] ||
                                  [cls containsString:@"vignette"];
            if (isGradientView && !sub.userInteractionEnabled) {
                sub.hidden = YES;
                continue;
            }
        }

        TMApplyClutterAndVignetteRules(sub, hideClutter, hideVignette, depth + 1);
    }
}

@interface AWEPlayInteractionViewController (TikTokModernCleanUI)
- (void)tm_installCleanModeButtonIfNeeded;
- (void)tm_layoutCleanModeButton;
- (void)tm_handleCleanModeTap:(UIButton *)sender;
- (void)tm_applyCleanUIState;
- (void)tm_handleConfigChanged;
@end

%group TMCleanUI

%hook AWEPlayInteractionViewController

- (void)viewDidLoad {
    %orig;

    if (!objc_getAssociatedObject(self, kTMCleanObserverInstalledKey)) {
        objc_setAssociatedObject(self, kTMCleanObserverInstalledKey, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector(tm_handleConfigChanged)
                                                     name:TMConfigDidChangeNotification
                                                   object:nil];
    }

    TMConfig *cfg = [TMConfig shared];
    if (cfg.tweakEnabled && cfg.startInCleanMode) {
        objc_setAssociatedObject(self, kTMCleanModeActiveKey, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }

    [self tm_installCleanModeButtonIfNeeded];
    [self tm_applyCleanUIState];
}

- (void)viewWillAppear:(BOOL)animated {
    %orig;
    [self tm_installCleanModeButtonIfNeeded];
    [self tm_applyCleanUIState];
}

- (void)viewDidLayoutSubviews {
    %orig;
    [self tm_layoutCleanModeButton];
    [self tm_applyCleanUIState];
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self name:TMConfigDidChangeNotification object:nil];
    %orig;
}

%new
- (void)tm_handleConfigChanged {
    [self tm_installCleanModeButtonIfNeeded];
    [self tm_layoutCleanModeButton];
    [self tm_applyCleanUIState];
}

%new
- (void)tm_installCleanModeButtonIfNeeded {
    UIView *container = self.view;
    if (!container) return;

    UIButton *btn = objc_getAssociatedObject(self, kTMCleanButtonKey);
    if (!btn) {
        btn = [UIButton buttonWithType:UIButtonTypeCustom];
        btn.tag = kTMCleanButtonTag;
        btn.layer.cornerRadius = 18.0;
        btn.layer.masksToBounds = YES;
        btn.layer.borderWidth = 1.0;

        UIBlurEffect *blur = [UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemUltraThinMaterialDark];
        UIVisualEffectView *blurView = [[UIVisualEffectView alloc] initWithEffect:blur];
        blurView.userInteractionEnabled = NO;
        blurView.frame = CGRectMake(0, 0, 36.0, 36.0);
        blurView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        [btn insertSubview:blurView atIndex:0];

        [btn addTarget:self action:@selector(tm_handleCleanModeTap:) forControlEvents:UIControlEventTouchUpInside];
        objc_setAssociatedObject(self, kTMCleanButtonKey, btn, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }

    if (btn.superview != container) {
        [container addSubview:btn];
    }
    [container bringSubviewToFront:btn];
    [self tm_layoutCleanModeButton];
}

%new
- (void)tm_layoutCleanModeButton {
    UIButton *btn = objc_getAssociatedObject(self, kTMCleanButtonKey);
    UIView *container = self.view;
    if (!btn || !container) return;

    TMConfig *cfg = [TMConfig shared];
    BOOL visible = cfg.tweakEnabled && cfg.showCleanModeButton;
    btn.hidden = !visible;
    if (!visible) return;

    CGFloat topSafe = container.safeAreaInsets.top;
    CGFloat y = MAX(topSafe + 62.0, 112.0);
    btn.frame = CGRectMake(12.0, y, 36.0, 36.0);

    BOOL cleanActive = [objc_getAssociatedObject(self, kTMCleanModeActiveKey) boolValue];
    NSString *symName = cleanActive ? @"eye.fill" : @"eye.slash.fill";
    UIImageSymbolConfiguration *symCfg = [UIImageSymbolConfiguration configurationWithPointSize:15.0 weight:UIImageSymbolWeightSemibold];
    UIImage *img = [UIImage systemImageNamed:symName withConfiguration:symCfg];
    [btn setImage:img forState:UIControlStateNormal];

    UIColor *accent = [cfg accentColor];
    btn.tintColor = cleanActive ? accent : [UIColor colorWithWhite:1.0 alpha:0.88];
    btn.layer.borderColor = (cleanActive
        ? [accent colorWithAlphaComponent:0.75]
        : [UIColor colorWithWhite:1.0 alpha:0.22]).CGColor;

    [container bringSubviewToFront:btn];
}

%new
- (void)tm_handleCleanModeTap:(UIButton *)sender {
    BOOL currentlyClean = [objc_getAssociatedObject(self, kTMCleanModeActiveKey) boolValue];
    BOOL nextClean = !currentlyClean;
    objc_setAssociatedObject(self, kTMCleanModeActiveKey, @(nextClean), OBJC_ASSOCIATION_RETAIN_NONATOMIC);

    UIImpactFeedbackGenerator *haptic = [[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleLight];
    [haptic impactOccurred];

    [UIView animateWithDuration:0.22 animations:^{
        [self tm_applyCleanUIState];
    }];
    [self tm_layoutCleanModeButton];
}

%new
- (void)tm_applyCleanUIState {
    TMConfig *cfg = [TMConfig shared];
    UIView *root = self.view;
    if (!root) return;

    UIButton *cleanBtn = objc_getAssociatedObject(self, kTMCleanButtonKey);
    BOOL cleanActive = cfg.tweakEnabled && [objc_getAssociatedObject(self, kTMCleanModeActiveKey) boolValue];

    if (!cfg.tweakEnabled) {
        for (UIView *sub in root.subviews) {
            if (sub == cleanBtn) continue;
            sub.alpha = 1.0;
        }
        return;
    }

    // Apply native TikTok hide API only when state changes (avoids layout feedback loops)
    NSNumber *lastHide = objc_getAssociatedObject(self, kTMLastNativeHideKey);
    if ((!lastHide || lastHide.boolValue != cleanActive) && [self respondsToSelector:@selector(setHide:)]) {
        objc_setAssociatedObject(self, kTMLastNativeHideKey, @(cleanActive), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        TMSafePerformVoidBool(self, @selector(setHide:), cleanActive);
    }

    // Universal view-hierarchy fallback (guarantees Clean Mode + Opacity work across TikTok versions)
    CGFloat targetAlpha = cleanActive ? 0.0 : cfg.overlayOpacity;
    for (UIView *sub in root.subviews) {
        if (sub == cleanBtn || sub.tag == kTMCleanButtonTag) {
            sub.alpha = 1.0;
            continue;
        }
        if (cfg.alwaysShowProgressBar && TMViewLooksLikeProgressControl(sub)) {
            sub.hidden = NO;
            sub.alpha = 1.0;
            continue;
        }
        sub.alpha = targetAlpha;
    }

    if (!cleanActive && (cfg.hideFeedClutter || cfg.hideBottomVignette)) {
        TMApplyClutterAndVignetteRules(root, cfg.hideFeedClutter, cfg.hideBottomVignette, 0);
    }
}

%end

%hook AWEFeedTableViewController

- (void)viewDidLoad {
    %orig;
    TMConfig *cfg = [TMConfig shared];
    if (cfg.tweakEnabled && cfg.oledBlackMode) {
        self.view.backgroundColor = [UIColor blackColor];
    }
}

%end

%end // TMCleanUI

void TMInitCleanUIHooks(void) {
    %init(TMCleanUI);
}
