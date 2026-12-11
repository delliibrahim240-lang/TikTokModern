#import "TikTokHeaders.h"
#import "TMConfig.h"
#import "TMHooks.h"

static void *kTMStylingObserverKey = &kTMStylingObserverKey;

@interface AWEAwemePlayVideoPlayerController (TikTokModernStyling)
- (void)tm_applyVideoCanvasStyling;
@end

%group TMStyling

%hook AWEAwemePlayVideoPlayerController

- (void)viewDidLoad {
    %orig;
    if (!objc_getAssociatedObject(self, kTMStylingObserverKey)) {
        objc_setAssociatedObject(self, kTMStylingObserverKey, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector(tm_applyVideoCanvasStyling)
                                                     name:TMConfigDidChangeNotification
                                                   object:nil];
    }
    [self tm_applyVideoCanvasStyling];
}

- (void)viewDidLayoutSubviews {
    %orig;
    [self tm_applyVideoCanvasStyling];
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self name:TMConfigDidChangeNotification object:nil];
    %orig;
}

%new
- (void)tm_applyVideoCanvasStyling {
    TMConfig *cfg = [TMConfig shared];
    UIView *playerView = self.view;
    if (!playerView) return;

    if (cfg.tweakEnabled && cfg.roundedVideoCanvas) {
        playerView.layer.cornerRadius = 16.0;
        playerView.layer.cornerCurve = kCACornerCurveContinuous;
        playerView.layer.masksToBounds = YES;
    } else {
        playerView.layer.cornerRadius = 0.0;
        playerView.layer.masksToBounds = NO;
    }

    if (cfg.tweakEnabled && cfg.oledBlackMode) {
        playerView.backgroundColor = [UIColor blackColor];
        if (playerView.superview) {
            playerView.superview.backgroundColor = [UIColor blackColor];
        }
    }
}

%end

%hook AWEFeedCellViewController

- (void)viewDidLoad {
    %orig;
    TMConfig *cfg = [TMConfig shared];
    if (cfg.tweakEnabled && cfg.oledBlackMode) {
        self.view.backgroundColor = [UIColor blackColor];
    }
}

%end

%end // TMStyling

void TMInitStylingHooks(void) {
    %init(TMStyling);
}
