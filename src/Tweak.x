#import "TikTokHeaders.h"
#import "TMConfig.h"
#import "TMHooks.h"
#import "TMOverlayLauncher.h"

%ctor {
    @autoreleasepool {
        // Initialize persisted settings defaults first
        [TMConfig shared];

        // Activate modular UI hook groups
        TMInitCleanUIHooks();
        TMInitProgressBarHooks();
        TMInitTabBarHooks();
        TMInitStylingHooks();
        TMInitCustomFeatureHooks();

        // Start gesture & floating frosted-pill settings launcher
        [[TMOverlayLauncher shared] start];
    }
}
