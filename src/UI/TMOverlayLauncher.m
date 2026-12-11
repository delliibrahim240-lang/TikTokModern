#import "TMOverlayLauncher.h"
#import "TMSettingsViewController.h"
#import "TMConfig.h"
#import "TikTokHeaders.h"

static NSInteger const kTMFloatingPillTag = 0x544D504C; // 'TMPL'

@interface TMOverlayLauncher () <UIGestureRecognizerDelegate>
@property (nonatomic, weak) UIWindow *attachedWindow;
@property (nonatomic, strong, nullable) UITapGestureRecognizer *threeFingerTap;
@property (nonatomic, strong, nullable) UIVisualEffectView *floatingPill;
@property (nonatomic, strong, nullable) UIImageView *pillIconView;
@property (nonatomic, assign) BOOL started;
@end

@implementation TMOverlayLauncher

+ (instancetype)shared {
    static TMOverlayLauncher *instance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[TMOverlayLauncher alloc] init];
    });
    return instance;
}

- (void)start {
    if (self.started) return;
    self.started = YES;

    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(handleAppBecameActive)
                                                 name:UIApplicationDidBecomeActiveNotification
                                               object:nil];

    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(refreshAppearance)
                                                 name:TMConfigDidChangeNotification
                                               object:nil];

    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [self attachToActiveWindow];
    });
}

- (void)handleAppBecameActive {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.4 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [self attachToActiveWindow];
    });
}

- (void)attachToActiveWindow {
    UIWindow *window = TMActiveKeyWindow();
    if (!window) return;

    if (self.attachedWindow != window) {
        if (self.threeFingerTap && self.attachedWindow) {
            [self.attachedWindow removeGestureRecognizer:self.threeFingerTap];
        }
        [self.floatingPill removeFromSuperview];
        self.attachedWindow = window;

        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(handleThreeFingerDoubleTap:)];
        tap.numberOfTouchesRequired = 3;
        tap.numberOfTapsRequired = 2;
        tap.cancelsTouchesInView = NO;
        tap.delaysTouchesBegan = NO;
        tap.delaysTouchesEnded = NO;
        tap.delegate = self;
        [window addGestureRecognizer:tap];
        self.threeFingerTap = tap;

        [self installFloatingPillInWindow:window];
    }

    [self refreshAppearance];
}

- (void)installFloatingPillInWindow:(UIWindow *)window {
    UIView *existing = [window viewWithTag:kTMFloatingPillTag];
    if (existing) {
        [existing removeFromSuperview];
    }

    UIBlurEffect *blur = [UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemUltraThinMaterialDark];
    UIVisualEffectView *pill = [[UIVisualEffectView alloc] initWithEffect:blur];
    pill.tag = kTMFloatingPillTag;

    CGFloat size = 40.0;
    CGFloat topY = MAX(window.safeAreaInsets.top + 62.0, 112.0);
    CGFloat rightX = MAX(12.0, window.bounds.size.width - size - 12.0);
    pill.frame = CGRectMake(rightX, topY, size, size);
    pill.layer.cornerRadius = size / 2.0;
    pill.layer.masksToBounds = YES;
    pill.layer.borderWidth = 1.0;
    pill.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin | UIViewAutoresizingFlexibleBottomMargin;

    UIImageSymbolConfiguration *symCfg = [UIImageSymbolConfiguration configurationWithPointSize:16.0 weight:UIImageSymbolWeightSemibold];
    UIImage *icon = [UIImage systemImageNamed:@"sparkles" withConfiguration:symCfg];
    UIImageView *iconView = [[UIImageView alloc] initWithImage:icon];
    iconView.contentMode = UIViewContentModeScaleAspectFit;
    iconView.frame = CGRectMake(9.0, 9.0, size - 18.0, size - 18.0);
    [pill.contentView addSubview:iconView];
    self.pillIconView = iconView;

    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(handlePillTap:)];
    [pill addGestureRecognizer:tap];

    UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(handlePillPan:)];
    [pill addGestureRecognizer:pan];

    [window addSubview:pill];
    self.floatingPill = pill;
}

- (void)refreshAppearance {
    TMConfig *cfg = [TMConfig shared];
    if (self.threeFingerTap) {
        self.threeFingerTap.enabled = cfg.threeFingerGestureEnabled;
    }

    if (self.floatingPill) {
        self.floatingPill.hidden = !cfg.showFloatingSettingsPill;
        UIColor *accent = cfg.tweakEnabled ? [cfg accentColor] : [UIColor secondaryLabelColor];
        self.floatingPill.layer.borderColor = [accent colorWithAlphaComponent:0.55].CGColor;
        self.pillIconView.tintColor = accent;
        if (self.attachedWindow && self.floatingPill.superview == self.attachedWindow) {
            [self.attachedWindow bringSubviewToFront:self.floatingPill];
        }
    }
}

#pragma mark - Gestures

- (void)handleThreeFingerDoubleTap:(UITapGestureRecognizer *)gesture {
    if (gesture.state != UIGestureRecognizerStateRecognized) return;
    if (![TMConfig shared].threeFingerGestureEnabled) return;
    [self presentSettingsMenu];
}

- (void)handlePillTap:(UITapGestureRecognizer *)gesture {
    if (gesture.state != UIGestureRecognizerStateRecognized) return;
    UIImpactFeedbackGenerator *haptic = [[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleLight];
    [haptic impactOccurred];
    [self presentSettingsMenu];
}

- (void)handlePillPan:(UIPanGestureRecognizer *)gesture {
    UIWindow *window = self.attachedWindow;
    UIView *pill = self.floatingPill;
    if (!window || !pill) return;

    CGPoint translation = [gesture translationInView:window];
    pill.center = CGPointMake(pill.center.x + translation.x, pill.center.y + translation.y);
    [gesture setTranslation:CGPointZero inView:window];

    if (gesture.state == UIGestureRecognizerStateEnded || gesture.state == UIGestureRecognizerStateCancelled) {
        UIEdgeInsets insets = window.safeAreaInsets;
        CGFloat halfW = pill.bounds.size.width / 2.0;
        CGFloat halfH = pill.bounds.size.height / 2.0;
        CGFloat minY = insets.top + halfH + 12.0;
        CGFloat maxY = window.bounds.size.height - insets.bottom - halfH - 92.0;
        CGFloat targetY = MAX(minY, MIN(maxY, pill.center.y));
        CGFloat targetX = (pill.center.x < window.bounds.size.width / 2.0)
            ? (12.0 + halfW)
            : (window.bounds.size.width - 12.0 - halfW);

        [UIView animateWithDuration:0.32
                              delay:0
             usingSpringWithDamping:0.78
              initialSpringVelocity:0.6
                            options:UIViewAnimationOptionAllowUserInteraction
                         animations:^{
            pill.center = CGPointMake(targetX, targetY);
        } completion:nil];
    }
}

- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer
shouldRecognizeSimultaneouslyWithGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer {
    return YES;
}

#pragma mark - Settings Presentation

- (void)presentSettingsMenu {
    dispatch_async(dispatch_get_main_queue(), ^{
        UIViewController *topVC = TMTopMostViewController();
        if (!topVC) return;

        if ([topVC isKindOfClass:[TMSettingsViewController class]]) {
            return;
        }
        if ([topVC isKindOfClass:[UINavigationController class]]) {
            UIViewController *root = ((UINavigationController *)topVC).viewControllers.firstObject;
            if ([root isKindOfClass:[TMSettingsViewController class]]) {
                return;
            }
        }

        TMSettingsViewController *settingsVC = [[TMSettingsViewController alloc] init];
        UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:settingsVC];
        nav.overrideUserInterfaceStyle = UIUserInterfaceStyleDark;
        nav.modalPresentationStyle = UIModalPresentationPageSheet;

        if (@available(iOS 15.0, *)) {
            UISheetPresentationController *sheet = nav.sheetPresentationController;
            if (sheet) {
                sheet.detents = @[
                    [UISheetPresentationControllerDetent mediumDetent],
                    [UISheetPresentationControllerDetent largeDetent]
                ];
                sheet.selectedDetentIdentifier = UISheetPresentationControllerDetentIdentifierLarge;
                sheet.prefersGrabberVisible = YES;
                sheet.preferredCornerRadius = 24.0;
            }
        }

        [topVC presentViewController:nav animated:YES completion:nil];
    });
}

@end
