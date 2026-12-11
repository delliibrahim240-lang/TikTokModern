#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface TMHookProbeResult : NSObject
@property (nonatomic, copy, readonly) NSString *className;
@property (nonatomic, copy, readonly) NSString *featureArea;
@property (nonatomic, assign, readonly) BOOL classFound;
@property (nonatomic, copy, readonly) NSString *details;
@end

@interface TMRuntimeDiagnostics : NSObject
+ (NSArray<TMHookProbeResult *> *)probeTargetClasses;
+ (NSString *)appVersionSummary;
@end

NS_ASSUME_NONNULL_END
