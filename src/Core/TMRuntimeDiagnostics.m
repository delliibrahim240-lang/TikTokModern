#import "TMRuntimeDiagnostics.h"
#import <objc/runtime.h>

@interface TMHookProbeResult ()
@property (nonatomic, copy, readwrite) NSString *className;
@property (nonatomic, copy, readwrite) NSString *featureArea;
@property (nonatomic, assign, readwrite) BOOL classFound;
@property (nonatomic, copy, readwrite) NSString *details;
@end

@implementation TMHookProbeResult
@end

@implementation TMRuntimeDiagnostics

+ (NSArray<TMHookProbeResult *> *)probeTargetClasses {
    NSArray<NSDictionary<NSString *, id> *> *targets = @[
        @{
            @"class": @"AWEPlayInteractionViewController",
            @"area": @"Clean Feed & Zen Mode",
            @"selectors": @[@"viewDidLoad", @"viewWillAppear:", @"setHide:", @"hideAllElements:exceptArray:"]
        },
        @{
            @"class": @"AWEPlayInteractionProgressController",
            @"area": @"Always-Visible Progress Bar",
            @"selectors": @[@"viewDidLoad", @"shouldShowProgressBar", @"setHidden:animated:", @"showProgressBar"]
        },
        @{
            @"class": @"AWEFeedProgressSlider",
            @"area": @"Modern Progress Bar Styling",
            @"selectors": @[@"layoutSubviews", @"setHidden:"]
        },
        @{
            @"class": @"AWETabBar",
            @"area": @"Floating Glass Tab Bar & Tab Hiding",
            @"selectors": @[@"layoutSubviews", @"didMoveToWindow"]
        },
        @{
            @"class": @"AWETabBarController",
            @"area": @"Tab Controller Layout",
            @"selectors": @[@"viewDidLayoutSubviews"]
        },
        @{
            @"class": @"AWEFeedSegmentedControl",
            @"area": @"Clean Top Feed Bar",
            @"selectors": @[@"layoutSubviews"]
        },
        @{
            @"class": @"AWEAwemePlayVideoPlayerController",
            @"area": @"Rounded Video Canvas & OLED",
            @"selectors": @[@"viewDidLayoutSubviews"]
        },
        @{
            @"class": @"AWEFeedTableViewController",
            @"area": @"Feed Container Styling",
            @"selectors": @[@"viewDidLoad"]
        }
    ];

    NSMutableArray<TMHookProbeResult *> *results = [NSMutableArray arrayWithCapacity:targets.count];
    for (NSDictionary<NSString *, id> *entry in targets) {
        NSString *clsName = entry[@"class"];
        NSString *area = entry[@"area"];
        NSArray<NSString *> *selectors = entry[@"selectors"];

        Class cls = objc_getClass(clsName.UTF8String);
        TMHookProbeResult *res = [[TMHookProbeResult alloc] init];
        res.className = clsName;
        res.featureArea = area;
        res.classFound = (cls != Nil);

        if (cls) {
            NSMutableArray<NSString *> *matched = [NSMutableArray array];
            for (NSString *selStr in selectors) {
                SEL sel = NSSelectorFromString(selStr);
                if (class_respondsToSelector(cls, sel)) {
                    [matched addObject:selStr];
                }
            }
            res.details = [NSString stringWithFormat:@"Found (%lu/%lu selectors matched: %@)",
                           (unsigned long)matched.count,
                           (unsigned long)selectors.count,
                           matched.count > 0 ? [matched componentsJoinedByString:@", "] : @"none"];
        } else {
            res.details = @"Class absent in this TikTok build (fallback view-hierarchy hooks active)";
        }
        [results addObject:res];
    }

    return results;
}

+ (NSString *)appVersionSummary {
    NSDictionary *info = NSBundle.mainBundle.infoDictionary;
    NSString *bundleID = info[@"CFBundleIdentifier"] ?: @"unknown";
    NSString *version = info[@"CFBundleShortVersionString"] ?: @"?";
    NSString *build = info[@"CFBundleVersion"] ?: @"?";
    return [NSString stringWithFormat:@"%@ v%@ (%@)", bundleID, version, build];
}

@end
