#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

FOUNDATION_EXTERN NSNotificationName const TMConfigDidChangeNotification;

typedef NS_ENUM(NSInteger, TMAccentPreset) {
    TMAccentPresetCyan = 0,
    TMAccentPresetNeonRose = 1,
    TMAccentPresetElectricViolet = 2,
    TMAccentPresetEmerald = 3,
    TMAccentPresetAmberGold = 4,
    TMAccentPresetPureWhite = 5,
};

typedef NS_ENUM(NSInteger, TMProgressBarThickness) {
    TMProgressBarThicknessSlim = 0,    // 2.0 pt
    TMProgressBarThicknessModern = 1,  // 4.0 pt
    TMProgressBarThicknessBold = 2,    // 6.0 pt
};

@interface TMConfig : NSObject

+ (instancetype)shared;

// Master switch
@property (nonatomic, assign) BOOL tweakEnabled;

// Clean Feed / Zen Mode
@property (nonatomic, assign) BOOL showCleanModeButton;
@property (nonatomic, assign) BOOL startInCleanMode;
@property (nonatomic, assign) BOOL hideFeedClutter;
@property (nonatomic, assign) BOOL oledBlackMode;
@property (nonatomic, assign) CGFloat overlayOpacity; // 0.15 .. 1.0

// Progress Bar
@property (nonatomic, assign) BOOL alwaysShowProgressBar;
@property (nonatomic, assign) BOOL modernProgressBarStyle;
@property (nonatomic, assign) TMProgressBarThickness progressBarThickness;

// Tab Bar & Top Navigation
@property (nonatomic, assign) BOOL floatingGlassTabBar;
@property (nonatomic, assign) BOOL hideShopTab;
@property (nonatomic, assign) BOOL hideFriendsTab;
@property (nonatomic, assign) BOOL hideCreateTab;
@property (nonatomic, assign) BOOL cleanTopNavBar;

// Visual Styling
@property (nonatomic, assign) TMAccentPreset accentPreset;
@property (nonatomic, assign) BOOL roundedVideoCanvas;
@property (nonatomic, assign) BOOL hideBottomVignette;

// Settings Access
@property (nonatomic, assign) BOOL showFloatingSettingsPill;
@property (nonatomic, assign) BOOL threeFingerGestureEnabled;
@property (nonatomic, assign) BOOL tabBarLongPressEnabled;

// Helpers
- (UIColor *)accentColor;
- (CGFloat)progressBarTrackHeight;
+ (UIColor *)colorForAccentPreset:(TMAccentPreset)preset;
+ (NSString *)nameForAccentPreset:(TMAccentPreset)preset;
+ (NSArray<NSNumber *> *)allAccentPresets;

- (void)resetToDefaults;

@end

NS_ASSUME_NONNULL_END
