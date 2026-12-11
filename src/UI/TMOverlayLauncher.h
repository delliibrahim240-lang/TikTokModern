#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface TMOverlayLauncher : NSObject

+ (instancetype)shared;
- (void)start;
- (void)presentSettingsMenu;
- (void)refreshAppearance;

@end

NS_ASSUME_NONNULL_END
