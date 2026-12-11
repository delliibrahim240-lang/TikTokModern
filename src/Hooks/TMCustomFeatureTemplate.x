#import "TikTokHeaders.h"
#import "TMConfig.h"
#import "TMHooks.h"

// ============================================================================
// TikTokModern Custom Feature Starter Template
// ============================================================================
// Want to add your own feature? Follow these 3 steps:
//   1. Add a BOOL/number property to src/Core/TMConfig.h & TMConfig.m
//   2. Add a toggle row in src/UI/TMSettingsViewController.m
//   3. Uncomment the %group below, add your %hook blocks, and uncomment %init
//
// Example:
//
// %group TMCustomFeatures
// %hook AWEFeedContainerViewController
// - (void)viewDidAppear:(BOOL)animated {
//     %orig;
//     if ([TMConfig shared].tweakEnabled) {
//         // Your custom logic here
//     }
// }
// %end
// %end
// ============================================================================

void TMInitCustomFeatureHooks(void) {
    // Uncomment after adding at least one %hook inside %group TMCustomFeatures:
    // %init(TMCustomFeatures);
}
