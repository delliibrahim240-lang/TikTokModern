#import "TMConfig.h"

NSNotificationName const TMConfigDidChangeNotification = @"com.kai.tiktokmodern.configDidChange";

static NSString * const kTMKeyPrefix = @"TM_Modern_";

static NSString * const kTMTweakEnabled = @"TM_Modern_tweakEnabled";
static NSString * const kTMShowCleanModeButton = @"TM_Modern_showCleanModeButton";
static NSString * const kTMStartInCleanMode = @"TM_Modern_startInCleanMode";
static NSString * const kTMHideFeedClutter = @"TM_Modern_hideFeedClutter";
static NSString * const kTMOledBlackMode = @"TM_Modern_oledBlackMode";
static NSString * const kTMOverlayOpacity = @"TM_Modern_overlayOpacity";

static NSString * const kTMAlwaysShowProgressBar = @"TM_Modern_alwaysShowProgressBar";
static NSString * const kTMModernProgressBarStyle = @"TM_Modern_modernProgressBarStyle";
static NSString * const kTMProgressBarThickness = @"TM_Modern_progressBarThickness";

static NSString * const kTMFloatingGlassTabBar = @"TM_Modern_floatingGlassTabBar";
static NSString * const kTMHideShopTab = @"TM_Modern_hideShopTab";
static NSString * const kTMHideFriendsTab = @"TM_Modern_hideFriendsTab";
static NSString * const kTMHideCreateTab = @"TM_Modern_hideCreateTab";
static NSString * const kTMCleanTopNavBar = @"TM_Modern_cleanTopNavBar";

static NSString * const kTMAccentPreset = @"TM_Modern_accentPreset";
static NSString * const kTMRoundedVideoCanvas = @"TM_Modern_roundedVideoCanvas";
static NSString * const kTMHideBottomVignette = @"TM_Modern_hideBottomVignette";

static NSString * const kTMShowFloatingSettingsPill = @"TM_Modern_showFloatingSettingsPill";
static NSString * const kTMThreeFingerGestureEnabled = @"TM_Modern_threeFingerGestureEnabled";
static NSString * const kTMTabBarLongPressEnabled = @"TM_Modern_tabBarLongPressEnabled";

@interface TMConfig ()
@property (nonatomic, strong) NSUserDefaults *defaults;
@end

@implementation TMConfig

+ (instancetype)shared {
    static TMConfig *instance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[TMConfig alloc] init];
    });
    return instance;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        _defaults = [NSUserDefaults standardUserDefaults];
        [self registerDefaultValues];
    }
    return self;
}

- (void)registerDefaultValues {
    [self.defaults registerDefaults:@{
        kTMTweakEnabled: @YES,
        kTMShowCleanModeButton: @YES,
        kTMStartInCleanMode: @NO,
        kTMHideFeedClutter: @YES,
        kTMOledBlackMode: @YES,
        kTMOverlayOpacity: @(0.92),

        kTMAlwaysShowProgressBar: @YES,
        kTMModernProgressBarStyle: @YES,
        kTMProgressBarThickness: @(TMProgressBarThicknessModern),

        kTMFloatingGlassTabBar: @YES,
        kTMHideShopTab: @YES,
        kTMHideFriendsTab: @NO,
        kTMHideCreateTab: @NO,
        kTMCleanTopNavBar: @YES,

        kTMAccentPreset: @(TMAccentPresetCyan),
        kTMRoundedVideoCanvas: @YES,
        kTMHideBottomVignette: @NO,

        kTMShowFloatingSettingsPill: @YES,
        kTMThreeFingerGestureEnabled: @YES,
        kTMTabBarLongPressEnabled: @YES,
    }];
}

- (void)notifyChange {
    dispatch_async(dispatch_get_main_queue(), ^{
        [[NSNotificationCenter defaultCenter] postNotificationName:TMConfigDidChangeNotification object:self];
    });
}

#pragma mark - Bool Helper

- (BOOL)boolForKey:(NSString *)key {
    return [self.defaults boolForKey:key];
}

- (void)setBool:(BOOL)value forKey:(NSString *)key {
    [self.defaults setBool:value forKey:key];
    [self notifyChange];
}

#pragma mark - Properties

- (BOOL)tweakEnabled { return [self boolForKey:kTMTweakEnabled]; }
- (void)setTweakEnabled:(BOOL)v { [self setBool:v forKey:kTMTweakEnabled]; }

- (BOOL)showCleanModeButton { return [self boolForKey:kTMShowCleanModeButton]; }
- (void)setShowCleanModeButton:(BOOL)v { [self setBool:v forKey:kTMShowCleanModeButton]; }

- (BOOL)startInCleanMode { return [self boolForKey:kTMStartInCleanMode]; }
- (void)setStartInCleanMode:(BOOL)v { [self setBool:v forKey:kTMStartInCleanMode]; }

- (BOOL)hideFeedClutter { return [self boolForKey:kTMHideFeedClutter]; }
- (void)setHideFeedClutter:(BOOL)v { [self setBool:v forKey:kTMHideFeedClutter]; }

- (BOOL)oledBlackMode { return [self boolForKey:kTMOledBlackMode]; }
- (void)setOledBlackMode:(BOOL)v { [self setBool:v forKey:kTMOledBlackMode]; }

- (CGFloat)overlayOpacity {
    double val = [self.defaults doubleForKey:kTMOverlayOpacity];
    if (val < 0.15) return 0.15;
    if (val > 1.0) return 1.0;
    return (CGFloat)val;
}
- (void)setOverlayOpacity:(CGFloat)v {
    CGFloat clamped = MAX(0.15, MIN(1.0, v));
    [self.defaults setDouble:(double)clamped forKey:kTMOverlayOpacity];
    [self notifyChange];
}

- (BOOL)alwaysShowProgressBar { return [self boolForKey:kTMAlwaysShowProgressBar]; }
- (void)setAlwaysShowProgressBar:(BOOL)v { [self setBool:v forKey:kTMAlwaysShowProgressBar]; }

- (BOOL)modernProgressBarStyle { return [self boolForKey:kTMModernProgressBarStyle]; }
- (void)setModernProgressBarStyle:(BOOL)v { [self setBool:v forKey:kTMModernProgressBarStyle]; }

- (TMProgressBarThickness)progressBarThickness {
    NSInteger raw = [self.defaults integerForKey:kTMProgressBarThickness];
    if (raw < TMProgressBarThicknessSlim || raw > TMProgressBarThicknessBold) {
        return TMProgressBarThicknessModern;
    }
    return (TMProgressBarThickness)raw;
}
- (void)setProgressBarThickness:(TMProgressBarThickness)v {
    [self.defaults setInteger:v forKey:kTMProgressBarThickness];
    [self notifyChange];
}

- (BOOL)floatingGlassTabBar { return [self boolForKey:kTMFloatingGlassTabBar]; }
- (void)setFloatingGlassTabBar:(BOOL)v { [self setBool:v forKey:kTMFloatingGlassTabBar]; }

- (BOOL)hideShopTab { return [self boolForKey:kTMHideShopTab]; }
- (void)setHideShopTab:(BOOL)v { [self setBool:v forKey:kTMHideShopTab]; }

- (BOOL)hideFriendsTab { return [self boolForKey:kTMHideFriendsTab]; }
- (void)setHideFriendsTab:(BOOL)v { [self setBool:v forKey:kTMHideFriendsTab]; }

- (BOOL)hideCreateTab { return [self boolForKey:kTMHideCreateTab]; }
- (void)setHideCreateTab:(BOOL)v { [self setBool:v forKey:kTMHideCreateTab]; }

- (BOOL)cleanTopNavBar { return [self boolForKey:kTMCleanTopNavBar]; }
- (void)setCleanTopNavBar:(BOOL)v { [self setBool:v forKey:kTMCleanTopNavBar]; }

- (TMAccentPreset)accentPreset {
    NSInteger raw = [self.defaults integerForKey:kTMAccentPreset];
    if (raw < TMAccentPresetCyan || raw > TMAccentPresetPureWhite) {
        return TMAccentPresetCyan;
    }
    return (TMAccentPreset)raw;
}
- (void)setAccentPreset:(TMAccentPreset)v {
    [self.defaults setInteger:v forKey:kTMAccentPreset];
    [self notifyChange];
}

- (BOOL)roundedVideoCanvas { return [self boolForKey:kTMRoundedVideoCanvas]; }
- (void)setRoundedVideoCanvas:(BOOL)v { [self setBool:v forKey:kTMRoundedVideoCanvas]; }

- (BOOL)hideBottomVignette { return [self boolForKey:kTMHideBottomVignette]; }
- (void)setHideBottomVignette:(BOOL)v { [self setBool:v forKey:kTMHideBottomVignette]; }

- (BOOL)showFloatingSettingsPill { return [self boolForKey:kTMShowFloatingSettingsPill]; }
- (void)setShowFloatingSettingsPill:(BOOL)v { [self setBool:v forKey:kTMShowFloatingSettingsPill]; }

- (BOOL)threeFingerGestureEnabled { return [self boolForKey:kTMThreeFingerGestureEnabled]; }
- (void)setThreeFingerGestureEnabled:(BOOL)v { [self setBool:v forKey:kTMThreeFingerGestureEnabled]; }

- (BOOL)tabBarLongPressEnabled { return [self boolForKey:kTMTabBarLongPressEnabled]; }
- (void)setTabBarLongPressEnabled:(BOOL)v { [self setBool:v forKey:kTMTabBarLongPressEnabled]; }

#pragma mark - Theme Palette

- (UIColor *)accentColor {
    return [TMConfig colorForAccentPreset:self.accentPreset];
}

- (CGFloat)progressBarTrackHeight {
    switch (self.progressBarThickness) {
        case TMProgressBarThicknessSlim: return 2.0;
        case TMProgressBarThicknessBold: return 6.0;
        case TMProgressBarThicknessModern:
        default: return 4.0;
    }
}

+ (UIColor *)colorForAccentPreset:(TMAccentPreset)preset {
    switch (preset) {
        case TMAccentPresetCyan:
            return [UIColor colorWithRed:0.15 green:0.93 blue:0.92 alpha:1.0];
        case TMAccentPresetNeonRose:
            return [UIColor colorWithRed:1.00 green:0.18 blue:0.42 alpha:1.0];
        case TMAccentPresetElectricViolet:
            return [UIColor colorWithRed:0.62 green:0.42 blue:1.00 alpha:1.0];
        case TMAccentPresetEmerald:
            return [UIColor colorWithRed:0.18 green:0.88 blue:0.55 alpha:1.0];
        case TMAccentPresetAmberGold:
            return [UIColor colorWithRed:1.00 green:0.75 blue:0.20 alpha:1.0];
        case TMAccentPresetPureWhite:
        default:
            return [UIColor whiteColor];
    }
}

+ (NSString *)nameForAccentPreset:(TMAccentPreset)preset {
    switch (preset) {
        case TMAccentPresetCyan: return @"Cyan";
        case TMAccentPresetNeonRose: return @"Neon Rose";
        case TMAccentPresetElectricViolet: return @"Violet";
        case TMAccentPresetEmerald: return @"Emerald";
        case TMAccentPresetAmberGold: return @"Amber";
        case TMAccentPresetPureWhite:
        default: return @"Pure White";
    }
}

+ (NSArray<NSNumber *> *)allAccentPresets {
    return @[
        @(TMAccentPresetCyan),
        @(TMAccentPresetNeonRose),
        @(TMAccentPresetElectricViolet),
        @(TMAccentPresetEmerald),
        @(TMAccentPresetAmberGold),
        @(TMAccentPresetPureWhite),
    ];
}

- (void)resetToDefaults {
    NSDictionary<NSString *, id> *dict = [self.defaults dictionaryRepresentation];
    for (NSString *key in dict.allKeys) {
        if ([key hasPrefix:kTMKeyPrefix]) {
            [self.defaults removeObjectForKey:key];
        }
    }
    [self registerDefaultValues];
    [self notifyChange];
}

@end
