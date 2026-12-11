#import "TikTokHeaders.h"
#import "TMConfig.h"
#import "TMHooks.h"
#import "TMOverlayLauncher.h"

static NSInteger const kTMGlassDockTag = 0x544D4744; // 'TMGD'
static void *kTMTabLongPressKey = &kTMTabLongPressKey;
static void *kTMTabObserverKey = &kTMTabObserverKey;

static NSString *TMCollectTextInView(UIView *view, NSInteger depth) {
    if (!view || depth > 4) return @"";
    NSMutableArray<NSString *> *parts = [NSMutableArray array];
    if (view.accessibilityLabel.length > 0) [parts addObject:view.accessibilityLabel];
    if (view.accessibilityIdentifier.length > 0) [parts addObject:view.accessibilityIdentifier];
    if ([view isKindOfClass:[UILabel class]]) {
        NSString *t = ((UILabel *)view).text;
        if (t.length > 0) [parts addObject:t];
    } else if ([view isKindOfClass:[UIButton class]]) {
        NSString *t = [((UIButton *)view) titleForState:UIControlStateNormal];
        if (t.length > 0) [parts addObject:t];
    }
    for (UIView *sub in view.subviews) {
        NSString *child = TMCollectTextInView(sub, depth + 1);
        if (child.length > 0) [parts addObject:child];
    }
    return [[parts componentsJoinedByString:@" "] lowercaseString];
}

static BOOL TMTabViewMatchesAnyToken(UIView *tabView, NSArray<NSString *> *tokens) {
    NSString *cls = [NSStringFromClass([tabView class]) lowercaseString];
    NSString *text = TMCollectTextInView(tabView, 0);
    for (NSString *tok in tokens) {
        if ([cls containsString:tok] || [text containsString:tok]) {
            return YES;
        }
    }
    return NO;
}

@interface AWETabBar (TikTokModernTabBar)
- (void)tm_installGesturesAndObserverIfNeeded;
- (void)tm_handleTabLongPress:(UILongPressGestureRecognizer *)gesture;
- (void)tm_applyModernTabBar;
- (void)tm_handleTabConfigChanged;
@end

%group TMTabBar

%hook AWETabBar

- (void)didMoveToWindow {
    %orig;
    [self tm_installGesturesAndObserverIfNeeded];
    [self tm_applyModernTabBar];
}

- (void)layoutSubviews {
    %orig;
    [self tm_installGesturesAndObserverIfNeeded];
    [self tm_applyModernTabBar];
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self name:TMConfigDidChangeNotification object:nil];
    %orig;
}

%new
- (void)tm_installGesturesAndObserverIfNeeded {
    if (!objc_getAssociatedObject(self, kTMTabLongPressKey)) {
        UILongPressGestureRecognizer *lp = [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(tm_handleTabLongPress:)];
        lp.minimumPressDuration = 0.6;
        lp.cancelsTouchesInView = NO;
        [self addGestureRecognizer:lp];
        objc_setAssociatedObject(self, kTMTabLongPressKey, lp, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }

    if (!objc_getAssociatedObject(self, kTMTabObserverKey)) {
        objc_setAssociatedObject(self, kTMTabObserverKey, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector(tm_handleTabConfigChanged)
                                                     name:TMConfigDidChangeNotification
                                                   object:nil];
    }
}

%new
- (void)tm_handleTabConfigChanged {
    [self setNeedsLayout];
    [self tm_applyModernTabBar];
}

%new
- (void)tm_handleTabLongPress:(UILongPressGestureRecognizer *)gesture {
    if (gesture.state != UIGestureRecognizerStateBegan) return;
    if (![TMConfig shared].tabBarLongPressEnabled) return;

    UIImpactFeedbackGenerator *haptic = [[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleMedium];
    [haptic impactOccurred];
    [[TMOverlayLauncher shared] presentSettingsMenu];
}

%new
- (void)tm_applyModernTabBar {
    TMConfig *cfg = [TMConfig shared];
    UILongPressGestureRecognizer *lp = objc_getAssociatedObject(self, kTMTabLongPressKey);
    if (lp) {
        lp.enabled = cfg.tabBarLongPressEnabled;
    }

    UIVisualEffectView *glassDock = (UIVisualEffectView *)[self viewWithTag:kTMGlassDockTag];

    if (!cfg.tweakEnabled) {
        glassDock.hidden = YES;
        for (UIView *sub in self.subviews) {
            if (sub == glassDock) continue;
            sub.hidden = NO;
        }
        return;
    }

    // 1. Floating Frosted-Glass Dock
    if (cfg.floatingGlassTabBar) {
        if (!glassDock) {
            UIBlurEffect *blur = [UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemChromeMaterialDark];
            glassDock = [[UIVisualEffectView alloc] initWithEffect:blur];
            glassDock.tag = kTMGlassDockTag;
            glassDock.userInteractionEnabled = NO;
            glassDock.layer.cornerRadius = 24.0;
            glassDock.layer.cornerCurve = kCACornerCurveContinuous;
            glassDock.layer.masksToBounds = YES;
            glassDock.layer.borderWidth = 0.75;
            [self insertSubview:glassDock atIndex:0];
        }
        glassDock.hidden = NO;

        CGFloat insetX = 12.0;
        CGFloat dockHeight = MIN(56.0, MAX(44.0, self.bounds.size.height - self.safeAreaInsets.bottom - 2.0));
        CGFloat dockY = MAX(2.0, (self.bounds.size.height - self.safeAreaInsets.bottom - dockHeight) / 2.0);
        glassDock.frame = CGRectMake(insetX, dockY, MAX(0.0, self.bounds.size.width - insetX * 2.0), dockHeight);
        glassDock.layer.borderColor = [[cfg accentColor] colorWithAlphaComponent:0.28].CGColor;

        self.backgroundColor = [UIColor clearColor];
        for (UIView *sub in self.subviews) {
            if (sub == glassDock) continue;
            NSString *cls = [NSStringFromClass([sub class]) lowercaseString];
            if ([cls containsString:@"background"] || [cls containsString:@"separator"] || [cls containsString:@"hairline"]) {
                sub.hidden = YES;
            }
        }
    } else {
        if (glassDock) {
            glassDock.hidden = YES;
        }
        if (cfg.oledBlackMode) {
            self.backgroundColor = [UIColor blackColor];
        }
    }

    // 2. Selectively Hide Clutter Tabs (Shop / Friends / Create) & Re-balance Spacing
    BOOL anyHidden = NO;
    id buttonsObj = TMSafePerformObject(self, @selector(tabBarButtons));
    NSArray<UIView *> *candidates = [buttonsObj isKindOfClass:[NSArray class]] ? (NSArray<UIView *> *)buttonsObj : self.subviews;
    NSMutableArray<UIView *> *visibleTabs = [NSMutableArray array];

    UIView *plusBtn = TMSafePerformObject(self, @selector(plusButton));

    for (UIView *item in candidates) {
        if (item == glassDock) continue;
        if (item.bounds.size.width <= 1.0 || item.bounds.size.height <= 1.0) continue;

        NSString *cls = [NSStringFromClass([item class]) lowercaseString];
        BOOL isInteractiveTab = [item isKindOfClass:[UIControl class]] ||
                                [cls containsString:@"tabbarbutton"] ||
                                [cls containsString:@"tabitem"] ||
                                [cls containsString:@"plusbutton"] ||
                                (item == plusBtn);
        if (!isInteractiveTab) continue;

        BOOL shouldHide = NO;
        if (cfg.hideShopTab && TMTabViewMatchesAnyToken(item, @[@"shop", @"mall", @"ecom", @"store"])) {
            shouldHide = YES;
        } else if (cfg.hideFriendsTab && TMTabViewMatchesAnyToken(item, @[@"friend", @"familiar"])) {
            shouldHide = YES;
        } else if (cfg.hideCreateTab && ((item == plusBtn) || TMTabViewMatchesAnyToken(item, @[@"plus", @"shoot", @"create", @"camera", @"record"]))) {
            shouldHide = YES;
        }

        if (item.hidden != shouldHide) {
            item.hidden = shouldHide;
        }
        if (shouldHide) {
            anyHidden = YES;
        } else {
            [visibleTabs addObject:item];
        }
    }

    if (anyHidden && visibleTabs.count > 0 && self.bounds.size.width > 40.0) {
        CGFloat sideInset = cfg.floatingGlassTabBar ? 18.0 : 0.0;
        CGFloat usableWidth = self.bounds.size.width - sideInset * 2.0;
        CGFloat slotWidth = usableWidth / (CGFloat)visibleTabs.count;

        [visibleTabs sortUsingComparator:^NSComparisonResult(UIView *a, UIView *b) {
            if (a.frame.origin.x < b.frame.origin.x) return NSOrderedAscending;
            if (a.frame.origin.x > b.frame.origin.x) return NSOrderedDescending;
            return NSOrderedSame;
        }];

        for (NSUInteger i = 0; i < visibleTabs.count; i++) {
            UIView *tab = visibleTabs[i];
            CGRect f = tab.frame;
            CGFloat targetX = sideInset + slotWidth * (CGFloat)i;
            if (fabs(f.origin.x - targetX) > 0.5 || fabs(f.size.width - slotWidth) > 0.5) {
                f.origin.x = targetX;
                f.size.width = slotWidth;
                tab.frame = f;
            }
        }
    }
}

%end

%hook AWEFeedSegmentedControl

- (void)layoutSubviews {
    %orig;
    TMConfig *cfg = [TMConfig shared];
    if (!cfg.tweakEnabled || !cfg.cleanTopNavBar) {
        for (UIView *sub in self.subviews) {
            if (sub.hidden && sub.alpha == 0.0) {
                sub.hidden = NO;
                sub.alpha = 1.0;
            }
        }
        return;
    }

    NSArray<NSString *> *noisyTopTabs = @[@"shop", @"mall", @"live", @"explore", @"stem", @"nearby"];
    for (UIView *sub in self.subviews) {
        NSString *text = TMCollectTextInView(sub, 0);
        if (text.length == 0) continue;

        // Always keep For You / Following visible
        if ([text containsString:@"for you"] || [text containsString:@"following"]) {
            continue;
        }

        for (NSString *tok in noisyTopTabs) {
            if ([text isEqualToString:tok] || [text containsString:tok]) {
                sub.hidden = YES;
                sub.alpha = 0.0;
                break;
            }
        }
    }
}

%end

%end // TMTabBar

void TMInitTabBarHooks(void) {
    %init(TMTabBar);
}
