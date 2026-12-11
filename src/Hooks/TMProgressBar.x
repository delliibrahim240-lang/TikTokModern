#import "TikTokHeaders.h"
#import "TMConfig.h"
#import "TMHooks.h"

static void *kTMProgressObserverKey = &kTMProgressObserverKey;
static void *kTMSliderStyleSigKey = &kTMSliderStyleSigKey;

static UIImage *TMMakeTrackImage(UIColor *color, CGFloat height) {
    CGFloat h = MAX(2.0, height);
    CGSize size = CGSizeMake(h * 2.0, h);
    UIGraphicsImageRenderer *renderer = [[UIGraphicsImageRenderer alloc] initWithSize:size];
    UIImage *img = [renderer imageWithActions:^(UIGraphicsImageRendererContext * _Nonnull ctx) {
        UIBezierPath *path = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(0, 0, size.width, size.height)
                                                        cornerRadius:h / 2.0];
        [color setFill];
        [path fill];
    }];
    return [img resizableImageWithCapInsets:UIEdgeInsetsMake(0, h / 2.0, 0, h / 2.0)];
}

static UIImage *TMMakeThumbImage(UIColor *color, CGFloat diameter) {
    CGFloat d = MAX(8.0, diameter);
    CGSize size = CGSizeMake(d, d);
    UIGraphicsImageRenderer *renderer = [[UIGraphicsImageRenderer alloc] initWithSize:size];
    return [renderer imageWithActions:^(UIGraphicsImageRendererContext * _Nonnull ctx) {
        UIBezierPath *circle = [UIBezierPath bezierPathWithOvalInRect:CGRectMake(0, 0, d, d)];
        [color setFill];
        [circle fill];
    }];
}

static void TMStyleSlider(UISlider *slider) {
    if (!slider || ![slider isKindOfClass:[UISlider class]]) return;
    TMConfig *cfg = [TMConfig shared];
    if (!cfg.tweakEnabled) return;

    if (cfg.alwaysShowProgressBar) {
        slider.hidden = NO;
        slider.alpha = 1.0;
    }

    if (cfg.modernProgressBarStyle) {
        NSString *styleSig = [NSString stringWithFormat:@"%ld_%.1f",
                              (long)cfg.accentPreset,
                              [cfg progressBarTrackHeight]];
        NSString *prevSig = objc_getAssociatedObject(slider, kTMSliderStyleSigKey);
        if ([prevSig isEqualToString:styleSig]) {
            return;
        }
        objc_setAssociatedObject(slider, kTMSliderStyleSigKey, styleSig, OBJC_ASSOCIATION_COPY_NONATOMIC);

        UIColor *accent = [cfg accentColor];
        CGFloat height = [cfg progressBarTrackHeight];

        UIImage *minTrack = TMMakeTrackImage(accent, height);
        UIImage *maxTrack = TMMakeTrackImage([UIColor colorWithWhite:1.0 alpha:0.24], height);
        UIImage *thumb = TMMakeThumbImage([UIColor whiteColor], height + 6.0);

        [slider setMinimumTrackImage:minTrack forState:UIControlStateNormal];
        [slider setMaximumTrackImage:maxTrack forState:UIControlStateNormal];
        [slider setThumbImage:thumb forState:UIControlStateNormal];
        [slider setThumbImage:TMMakeThumbImage(accent, height + 10.0) forState:UIControlStateHighlighted];
        slider.minimumTrackTintColor = accent;
        slider.maximumTrackTintColor = [UIColor colorWithWhite:1.0 alpha:0.24];
    } else if (objc_getAssociatedObject(slider, kTMSliderStyleSigKey) != nil) {
        objc_setAssociatedObject(slider, kTMSliderStyleSigKey, nil, OBJC_ASSOCIATION_COPY_NONATOMIC);
        [slider setMinimumTrackImage:nil forState:UIControlStateNormal];
        [slider setMaximumTrackImage:nil forState:UIControlStateNormal];
        [slider setThumbImage:nil forState:UIControlStateNormal];
        [slider setThumbImage:nil forState:UIControlStateHighlighted];
    }
}

static void TMStyleSlidersInView(UIView *view, NSInteger depth) {
    if (!view || depth > 4) return;
    if ([view isKindOfClass:[UISlider class]]) {
        TMStyleSlider((UISlider *)view);
        return;
    }
    for (UIView *sub in view.subviews) {
        TMStyleSlidersInView(sub, depth + 1);
    }
}

@interface AWEPlayInteractionProgressController (TikTokModernProgress)
- (void)tm_applyProgressBarStyle;
@end

%group TMProgressBar

%hook AWEPlayInteractionProgressController

- (BOOL)shouldShowProgressBar {
    TMConfig *cfg = [TMConfig shared];
    if (cfg.tweakEnabled && cfg.alwaysShowProgressBar) {
        return YES;
    }
    return %orig;
}

- (void)setHidden:(BOOL)hidden animated:(BOOL)animated {
    TMConfig *cfg = [TMConfig shared];
    if (cfg.tweakEnabled && cfg.alwaysShowProgressBar && hidden) {
        %orig(NO, animated);
        [self tm_applyProgressBarStyle];
        return;
    }
    %orig;
}

- (void)viewDidLoad {
    %orig;
    if (!objc_getAssociatedObject(self, kTMProgressObserverKey)) {
        objc_setAssociatedObject(self, kTMProgressObserverKey, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector(tm_applyProgressBarStyle)
                                                     name:TMConfigDidChangeNotification
                                                   object:nil];
    }
    [self tm_applyProgressBarStyle];
}

- (void)viewDidLayoutSubviews {
    %orig;
    [self tm_applyProgressBarStyle];
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self name:TMConfigDidChangeNotification object:nil];
    %orig;
}

%new
- (void)tm_applyProgressBarStyle {
    TMConfig *cfg = [TMConfig shared];
    if (!cfg.tweakEnabled) return;

    if (cfg.alwaysShowProgressBar) {
        self.view.hidden = NO;
        self.view.alpha = 1.0;
    }

    id sliderObj = TMSafePerformObject(self, @selector(progressSlider));
    if ([sliderObj isKindOfClass:[UISlider class]]) {
        TMStyleSlider((UISlider *)sliderObj);
    } else if (self.view) {
        TMStyleSlidersInView(self.view, 0);
    }
}

%end

%hook AWEFeedProgressSlider

- (void)setHidden:(BOOL)hidden {
    TMConfig *cfg = [TMConfig shared];
    if (cfg.tweakEnabled && cfg.alwaysShowProgressBar && hidden) {
        %orig(NO);
        return;
    }
    %orig;
}

- (void)setAlpha:(CGFloat)alpha {
    TMConfig *cfg = [TMConfig shared];
    if (cfg.tweakEnabled && cfg.alwaysShowProgressBar && alpha < 0.85) {
        %orig(1.0);
        return;
    }
    %orig;
}

- (void)layoutSubviews {
    %orig;
    TMStyleSlider((UISlider *)self);
}

%end

%end // TMProgressBar

void TMInitProgressBarHooks(void) {
    %init(TMProgressBar);
}
