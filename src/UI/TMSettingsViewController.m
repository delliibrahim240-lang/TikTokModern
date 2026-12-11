#import "TMSettingsViewController.h"
#import "TMConfig.h"
#import "TMRuntimeDiagnostics.h"

typedef NS_ENUM(NSInteger, TMSettingsSection) {
    TMSettingsSectionMaster = 0,
    TMSettingsSectionCleanFeed = 1,
    TMSettingsSectionProgressBar = 2,
    TMSettingsSectionTabBar = 3,
    TMSettingsSectionStyling = 4,
    TMSettingsSectionAccess = 5,
    TMSettingsSectionCount = 6,
};

@interface TMSettingsViewController ()
@property (nonatomic, strong) UILabel *opacityValueLabel;
@end

@implementation TMSettingsViewController

- (instancetype)init {
    return [super initWithStyle:UITableViewStyleInsetGrouped];
}

- (void)viewDidLoad {
    [super viewDidLoad];

    self.overrideUserInterfaceStyle = UIUserInterfaceStyleDark;
    self.title = @"TikTokModern";
    self.navigationController.navigationBar.prefersLargeTitles = YES;
    self.tableView.backgroundColor = [UIColor colorWithRed:0.05 green:0.05 blue:0.06 alpha:1.0];
    self.tableView.separatorColor = [UIColor colorWithWhite:1.0 alpha:0.09];

    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc]
        initWithBarButtonSystemItem:UIBarButtonSystemItemDone
                             target:self
                             action:@selector(dismissSettings)];

    [self applyAccentTint];
}

- (void)applyAccentTint {
    UIColor *accent = [[TMConfig shared] accentColor];
    self.navigationController.navigationBar.tintColor = accent;
    self.view.tintColor = accent;
}

- (void)dismissSettings {
    [self dismissViewControllerAnimated:YES completion:nil];
}

#pragma mark - Table Data Source

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return TMSettingsSectionCount;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    switch ((TMSettingsSection)section) {
        case TMSettingsSectionMaster:      return 1;
        case TMSettingsSectionCleanFeed:   return 5;
        case TMSettingsSectionProgressBar: return 3;
        case TMSettingsSectionTabBar:      return 5;
        case TMSettingsSectionStyling:     return 3;
        case TMSettingsSectionAccess:      return 5;
        default:                           return 0;
    }
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    switch ((TMSettingsSection)section) {
        case TMSettingsSectionMaster:      return @"TikTokModern Engine";
        case TMSettingsSectionCleanFeed:   return @"Clean Feed & Zen Mode";
        case TMSettingsSectionProgressBar: return @"Always-Visible Progress Bar";
        case TMSettingsSectionTabBar:      return @"Modern Tab Bar & Top Bar";
        case TMSettingsSectionStyling:     return @"Custom Styling & Theme";
        case TMSettingsSectionAccess:      return @"Menu Triggers & Diagnostics";
        default:                           return nil;
    }
}

- (NSString *)tableView:(UITableView *)tableView titleForFooterInSection:(NSInteger)section {
    switch ((TMSettingsSection)section) {
        case TMSettingsSectionCleanFeed:
            return @"Clean Mode hides captions, buttons, and promos for distraction-free viewing. Overlay Opacity adjusts subtle dimming when Clean Mode is off.";
        case TMSettingsSectionTabBar:
            return @"Floating Frosted Glass turns the bottom bar into a translucent modern dock. Tab hide toggles take full effect on layout refresh or next launch.";
        case TMSettingsSectionAccess:
            return [NSString stringWithFormat:@"TikTokModern 1.0.0 • %@", [TMRuntimeDiagnostics appVersionSummary]];
        default:
            return nil;
    }
}

- (UITableViewCell *)makeSwitchCellWithTitle:(NSString *)title
                                    subtitle:(nullable NSString *)subtitle
                                  symbolName:(NSString *)symbolName
                                       isOn:(BOOL)isOn
                                         tag:(NSInteger)tag {
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:nil];
    cell.backgroundColor = [UIColor colorWithRed:0.10 green:0.10 blue:0.12 alpha:1.0];
    cell.selectionStyle = UITableViewCellSelectionStyleNone;

    cell.textLabel.text = title;
    cell.textLabel.font = [UIFont systemFontOfSize:15.5 weight:UIFontWeightMedium];
    cell.textLabel.textColor = [UIColor whiteColor];

    if (subtitle.length > 0) {
        cell.detailTextLabel.text = subtitle;
        cell.detailTextLabel.font = [UIFont systemFontOfSize:12.0 weight:UIFontWeightRegular];
        cell.detailTextLabel.textColor = [UIColor colorWithWhite:0.62 alpha:1.0];
    }

    UIImageSymbolConfiguration *sym = [UIImageSymbolConfiguration configurationWithPointSize:16.0 weight:UIImageSymbolWeightMedium];
    cell.imageView.image = [UIImage systemImageNamed:symbolName withConfiguration:sym];
    cell.imageView.tintColor = [[TMConfig shared] accentColor];

    UISwitch *sw = [[UISwitch alloc] init];
    sw.on = isOn;
    sw.tag = tag;
    sw.onTintColor = [[TMConfig shared] accentColor];
    [sw addTarget:self action:@selector(handleSwitchChanged:) forControlEvents:UIControlEventValueChanged];
    cell.accessoryView = sw;

    return cell;
}

- (UITableViewCell *)makeOpacitySliderCell {
    TMConfig *cfg = [TMConfig shared];
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:nil];
    cell.backgroundColor = [UIColor colorWithRed:0.10 green:0.10 blue:0.12 alpha:1.0];
    cell.selectionStyle = UITableViewCellSelectionStyleNone;

    UILabel *title = [[UILabel alloc] init];
    title.translatesAutoresizingMaskIntoConstraints = NO;
    title.text = @"Overlay Opacity";
    title.font = [UIFont systemFontOfSize:15.5 weight:UIFontWeightMedium];
    title.textColor = [UIColor whiteColor];

    UILabel *valLabel = [[UILabel alloc] init];
    valLabel.translatesAutoresizingMaskIntoConstraints = NO;
    valLabel.text = [NSString stringWithFormat:@"%ld%%", (long)llround(cfg.overlayOpacity * 100.0)];
    valLabel.font = [UIFont monospacedDigitSystemFontOfSize:14.0 weight:UIFontWeightSemibold];
    valLabel.textColor = [cfg accentColor];
    self.opacityValueLabel = valLabel;

    UISlider *slider = [[UISlider alloc] init];
    slider.translatesAutoresizingMaskIntoConstraints = NO;
    slider.minimumValue = 0.15f;
    slider.maximumValue = 1.00f;
    slider.value = (float)cfg.overlayOpacity;
    slider.minimumTrackTintColor = [cfg accentColor];
    [slider addTarget:self action:@selector(handleOpacitySliderChanged:) forControlEvents:UIControlEventValueChanged];

    [cell.contentView addSubview:title];
    [cell.contentView addSubview:valLabel];
    [cell.contentView addSubview:slider];

    [NSLayoutConstraint activateConstraints:@[
        [title.topAnchor constraintEqualToAnchor:cell.contentView.topAnchor constant:12.0],
        [title.leadingAnchor constraintEqualToAnchor:cell.contentView.leadingAnchor constant:18.0],

        [valLabel.centerYAnchor constraintEqualToAnchor:title.centerYAnchor],
        [valLabel.trailingAnchor constraintEqualToAnchor:cell.contentView.trailingAnchor constant:-18.0],

        [slider.topAnchor constraintEqualToAnchor:title.bottomAnchor constant:8.0],
        [slider.leadingAnchor constraintEqualToAnchor:cell.contentView.leadingAnchor constant:18.0],
        [slider.trailingAnchor constraintEqualToAnchor:cell.contentView.trailingAnchor constant:-18.0],
        [slider.bottomAnchor constraintEqualToAnchor:cell.contentView.bottomAnchor constant:-12.0],
    ]];

    return cell;
}

- (UITableViewCell *)makeProgressThicknessCell {
    TMConfig *cfg = [TMConfig shared];
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:nil];
    cell.backgroundColor = [UIColor colorWithRed:0.10 green:0.10 blue:0.12 alpha:1.0];
    cell.selectionStyle = UITableViewCellSelectionStyleNone;

    UILabel *title = [[UILabel alloc] init];
    title.translatesAutoresizingMaskIntoConstraints = NO;
    title.text = @"Scrub Bar Height";
    title.font = [UIFont systemFontOfSize:15.5 weight:UIFontWeightMedium];
    title.textColor = [UIColor whiteColor];

    UISegmentedControl *seg = [[UISegmentedControl alloc] initWithItems:@[@"Slim", @"Modern", @"Bold"]];
    seg.translatesAutoresizingMaskIntoConstraints = NO;
    seg.selectedSegmentIndex = cfg.progressBarThickness;
    seg.selectedSegmentTintColor = [[cfg accentColor] colorWithAlphaComponent:0.35];
    [seg setTitleTextAttributes:@{NSForegroundColorAttributeName: [UIColor whiteColor]} forState:UIControlStateNormal];
    [seg addTarget:self action:@selector(handleThicknessChanged:) forControlEvents:UIControlEventValueChanged];

    [cell.contentView addSubview:title];
    [cell.contentView addSubview:seg];

    [NSLayoutConstraint activateConstraints:@[
        [title.leadingAnchor constraintEqualToAnchor:cell.contentView.leadingAnchor constant:18.0],
        [title.centerYAnchor constraintEqualToAnchor:cell.contentView.centerYAnchor],

        [seg.trailingAnchor constraintEqualToAnchor:cell.contentView.trailingAnchor constant:-16.0],
        [seg.centerYAnchor constraintEqualToAnchor:cell.contentView.centerYAnchor],
        [seg.widthAnchor constraintEqualToConstant:184.0],
        [cell.contentView.heightAnchor constraintGreaterThanOrEqualToConstant:50.0],
    ]];

    return cell;
}

- (UITableViewCell *)makeAccentPickerCell {
    TMConfig *cfg = [TMConfig shared];
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:nil];
    cell.backgroundColor = [UIColor colorWithRed:0.10 green:0.10 blue:0.12 alpha:1.0];
    cell.selectionStyle = UITableViewCellSelectionStyleNone;

    UILabel *title = [[UILabel alloc] init];
    title.translatesAutoresizingMaskIntoConstraints = NO;
    title.text = [NSString stringWithFormat:@"Accent Theme • %@", [TMConfig nameForAccentPreset:cfg.accentPreset]];
    title.font = [UIFont systemFontOfSize:15.5 weight:UIFontWeightMedium];
    title.textColor = [UIColor whiteColor];

    UIStackView *stack = [[UIStackView alloc] init];
    stack.translatesAutoresizingMaskIntoConstraints = NO;
    stack.axis = UILayoutConstraintAxisHorizontal;
    stack.distribution = UIStackViewDistributionEqualSpacing;
    stack.alignment = UIStackViewAlignmentCenter;

    for (NSNumber *presetNum in [TMConfig allAccentPresets]) {
        TMAccentPreset preset = (TMAccentPreset)presetNum.integerValue;
        UIButton *swatch = [UIButton buttonWithType:UIButtonTypeCustom];
        swatch.translatesAutoresizingMaskIntoConstraints = NO;
        swatch.tag = preset;
        swatch.backgroundColor = [TMConfig colorForAccentPreset:preset];
        swatch.layer.cornerRadius = 15.0;
        swatch.layer.borderWidth = (preset == cfg.accentPreset) ? 3.0 : 1.0;
        swatch.layer.borderColor = (preset == cfg.accentPreset)
            ? [UIColor whiteColor].CGColor
            : [UIColor colorWithWhite:1.0 alpha:0.25].CGColor;
        [swatch addTarget:self action:@selector(handleAccentPresetTapped:) forControlEvents:UIControlEventTouchUpInside];

        [NSLayoutConstraint activateConstraints:@[
            [swatch.widthAnchor constraintEqualToConstant:30.0],
            [swatch.heightAnchor constraintEqualToConstant:30.0],
        ]];
        [stack addArrangedSubview:swatch];
    }

    [cell.contentView addSubview:title];
    [cell.contentView addSubview:stack];

    [NSLayoutConstraint activateConstraints:@[
        [title.topAnchor constraintEqualToAnchor:cell.contentView.topAnchor constant:12.0],
        [title.leadingAnchor constraintEqualToAnchor:cell.contentView.leadingAnchor constant:18.0],
        [title.trailingAnchor constraintEqualToAnchor:cell.contentView.trailingAnchor constant:-18.0],

        [stack.topAnchor constraintEqualToAnchor:title.bottomAnchor constant:12.0],
        [stack.leadingAnchor constraintEqualToAnchor:cell.contentView.leadingAnchor constant:18.0],
        [stack.trailingAnchor constraintEqualToAnchor:cell.contentView.trailingAnchor constant:-18.0],
        [stack.bottomAnchor constraintEqualToAnchor:cell.contentView.bottomAnchor constant:-14.0],
    ]];

    return cell;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    TMConfig *cfg = [TMConfig shared];

    switch ((TMSettingsSection)indexPath.section) {
        case TMSettingsSectionMaster:
            return [self makeSwitchCellWithTitle:@"Enable TikTokModern"
                                        subtitle:@"Master toggle for all UI & styling hooks"
                                      symbolName:@"sparkles"
                                            isOn:cfg.tweakEnabled
                                             tag:100];

        case TMSettingsSectionCleanFeed:
            switch (indexPath.row) {
                case 0:
                    return [self makeSwitchCellWithTitle:@"Clean Mode Toggle Button"
                                                subtitle:@"Floating frosted eye button on video feed"
                                              symbolName:@"eye.slash"
                                                    isOn:cfg.showCleanModeButton
                                                     tag:200];
                case 1:
                    return [self makeSwitchCellWithTitle:@"Start Feed in Clean Mode"
                                                subtitle:@"Automatically hide overlays on every video"
                                              symbolName:@"rectangle.dashed"
                                                    isOn:cfg.startInCleanMode
                                                     tag:201];
                case 2:
                    return [self makeSwitchCellWithTitle:@"Hide Shop & Promo Clutter"
                                                subtitle:@"Strips anchor banners, stickers & shop pills"
                                              symbolName:@"bag.badge.minus"
                                                    isOn:cfg.hideFeedClutter
                                                     tag:202];
                case 3:
                    return [self makeSwitchCellWithTitle:@"True OLED Black Mode"
                                                subtitle:@"Pure #000000 canvas behind feed & chrome"
                                              symbolName:@"circle.lefthalf.filled"
                                                    isOn:cfg.oledBlackMode
                                                     tag:203];
                case 4:
                    return [self makeOpacitySliderCell];
            }
            break;

        case TMSettingsSectionProgressBar:
            switch (indexPath.row) {
                case 0:
                    return [self makeSwitchCellWithTitle:@"Always Show Scrub Bar"
                                                subtitle:@"Keep progress bar visible on all videos"
                                              symbolName:@"slider.horizontal.below.rectangle"
                                                    isOn:cfg.alwaysShowProgressBar
                                                     tag:300];
                case 1:
                    return [self makeSwitchCellWithTitle:@"Modern Accented Scrub Bar"
                                                subtitle:@"Apply theme accent & sleek rounded track"
                                              symbolName:@"paintbrush.pointed"
                                                    isOn:cfg.modernProgressBarStyle
                                                     tag:301];
                case 2:
                    return [self makeProgressThicknessCell];
            }
            break;

        case TMSettingsSectionTabBar:
            switch (indexPath.row) {
                case 0:
                    return [self makeSwitchCellWithTitle:@"Floating Frosted-Glass Dock"
                                                subtitle:@"Modern pill-shaped blurred bottom bar"
                                              symbolName:@"dock.rectangle"
                                                    isOn:cfg.floatingGlassTabBar
                                                     tag:400];
                case 1:
                    return [self makeSwitchCellWithTitle:@"Hide Shop Tab"
                                                subtitle:@"Remove TikTok Shop from bottom bar"
                                              symbolName:@"cart.badge.minus"
                                                    isOn:cfg.hideShopTab
                                                     tag:401];
                case 2:
                    return [self makeSwitchCellWithTitle:@"Hide Friends Tab"
                                                subtitle:@"Remove Friends tab from bottom bar"
                                              symbolName:@"person.2.slash"
                                                    isOn:cfg.hideFriendsTab
                                                     tag:402];
                case 3:
                    return [self makeSwitchCellWithTitle:@"Hide Create (+) Button"
                                                subtitle:@"Pure viewer layout without upload button"
                                              symbolName:@"plus.app"
                                                    isOn:cfg.hideCreateTab
                                                     tag:403];
                case 4:
                    return [self makeSwitchCellWithTitle:@"Clean Top Feed Bar"
                                                subtitle:@"Hide Explore / Shop / LIVE pills at top"
                                              symbolName:@"line.3.horizontal.decrease.circle"
                                                    isOn:cfg.cleanTopNavBar
                                                     tag:404];
            }
            break;

        case TMSettingsSectionStyling:
            switch (indexPath.row) {
                case 0:
                    return [self makeAccentPickerCell];
                case 1:
                    return [self makeSwitchCellWithTitle:@"Rounded Video Canvas"
                                                subtitle:@"Subtle 16pt modern card corners on video"
                                              symbolName:@"rectangle.roundedtop"
                                                    isOn:cfg.roundedVideoCanvas
                                                     tag:500];
                case 2:
                    return [self makeSwitchCellWithTitle:@"Hide Bottom Vignette"
                                                subtitle:@"Remove dark gradient shadow over video"
                                              symbolName:@"sun.max"
                                                    isOn:cfg.hideBottomVignette
                                                     tag:501];
            }
            break;

        case TMSettingsSectionAccess:
            switch (indexPath.row) {
                case 0:
                    return [self makeSwitchCellWithTitle:@"Floating Settings Pill"
                                                subtitle:@"Draggable sparkles button on screen edge"
                                              symbolName:@"circle.grid.2x2"
                                                    isOn:cfg.showFloatingSettingsPill
                                                     tag:600];
                case 1:
                    return [self makeSwitchCellWithTitle:@"3-Finger Double-Tap"
                                                subtitle:@"Open TikTokModern anywhere with gesture"
                                              symbolName:@"hand.tap"
                                                    isOn:cfg.threeFingerGestureEnabled
                                                     tag:601];
                case 2:
                    return [self makeSwitchCellWithTitle:@"Long-Press Tab Bar"
                                                subtitle:@"Hold bottom bar 0.6s to open settings"
                                              symbolName:@"hand.point.up.left"
                                                    isOn:cfg.tabBarLongPressEnabled
                                                     tag:602];
                case 3: {
                    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:nil];
                    cell.backgroundColor = [UIColor colorWithRed:0.10 green:0.10 blue:0.12 alpha:1.0];
                    cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
                    cell.textLabel.text = @"Runtime Hook Diagnostics";
                    cell.textLabel.font = [UIFont systemFontOfSize:15.5 weight:UIFontWeightMedium];
                    cell.textLabel.textColor = [UIColor whiteColor];
                    cell.detailTextLabel.text = @"Inspect AWE* classes on this TikTok build";
                    cell.detailTextLabel.textColor = [UIColor colorWithWhite:0.62 alpha:1.0];
                    cell.imageView.image = [UIImage systemImageNamed:@"stethoscope"];
                    cell.imageView.tintColor = [cfg accentColor];
                    return cell;
                }
                case 4: {
                    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:nil];
                    cell.backgroundColor = [UIColor colorWithRed:0.10 green:0.10 blue:0.12 alpha:1.0];
                    cell.textLabel.text = @"Reset All Settings to Defaults";
                    cell.textLabel.font = [UIFont systemFontOfSize:15.5 weight:UIFontWeightSemibold];
                    cell.textLabel.textColor = [UIColor systemRedColor];
                    cell.textLabel.textAlignment = NSTextAlignmentCenter;
                    return cell;
                }
            }
            break;

        default:
            break;
    }

    return [[UITableViewCell alloc] init];
}

#pragma mark - Actions

- (void)handleSwitchChanged:(UISwitch *)sender {
    TMConfig *cfg = [TMConfig shared];
    switch (sender.tag) {
        case 100: cfg.tweakEnabled = sender.isOn; break;
        case 200: cfg.showCleanModeButton = sender.isOn; break;
        case 201: cfg.startInCleanMode = sender.isOn; break;
        case 202: cfg.hideFeedClutter = sender.isOn; break;
        case 203: cfg.oledBlackMode = sender.isOn; break;
        case 300: cfg.alwaysShowProgressBar = sender.isOn; break;
        case 301: cfg.modernProgressBarStyle = sender.isOn; break;
        case 400: cfg.floatingGlassTabBar = sender.isOn; break;
        case 401: cfg.hideShopTab = sender.isOn; break;
        case 402: cfg.hideFriendsTab = sender.isOn; break;
        case 403: cfg.hideCreateTab = sender.isOn; break;
        case 404: cfg.cleanTopNavBar = sender.isOn; break;
        case 500: cfg.roundedVideoCanvas = sender.isOn; break;
        case 501: cfg.hideBottomVignette = sender.isOn; break;
        case 600: cfg.showFloatingSettingsPill = sender.isOn; break;
        case 601: cfg.threeFingerGestureEnabled = sender.isOn; break;
        case 602: cfg.tabBarLongPressEnabled = sender.isOn; break;
        default: break;
    }
}

- (void)handleOpacitySliderChanged:(UISlider *)sender {
    [TMConfig shared].overlayOpacity = (CGFloat)sender.value;
    self.opacityValueLabel.text = [NSString stringWithFormat:@"%ld%%", (long)llround(sender.value * 100.0)];
}

- (void)handleThicknessChanged:(UISegmentedControl *)sender {
    [TMConfig shared].progressBarThickness = (TMProgressBarThickness)sender.selectedSegmentIndex;
}

- (void)handleAccentPresetTapped:(UIButton *)sender {
    UISelectionFeedbackGenerator *haptic = [[UISelectionFeedbackGenerator alloc] init];
    [haptic selectionChanged];
    [TMConfig shared].accentPreset = (TMAccentPreset)sender.tag;
    [self applyAccentTint];
    [self.tableView reloadData];
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    if (indexPath.section != TMSettingsSectionAccess) return;

    if (indexPath.row == 3) {
        TMDiagnosticsViewController *diagVC = [[TMDiagnosticsViewController alloc] init];
        [self.navigationController pushViewController:diagVC animated:YES];
    } else if (indexPath.row == 4) {
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Reset TikTokModern?"
                                                                       message:@"Restores all Clean UI, Progress Bar, Tab Bar, and Theme settings to defaults."
                                                                preferredStyle:UIAlertControllerStyleAlert];
        [alert addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
        [alert addAction:[UIAlertAction actionWithTitle:@"Reset" style:UIAlertActionStyleDestructive handler:^(UIAlertAction * _Nonnull action) {
            [[TMConfig shared] resetToDefaults];
            [self applyAccentTint];
            [self.tableView reloadData];
        }]];
        [self presentViewController:alert animated:YES completion:nil];
    }
}

@end

// ============================================================================
// Runtime Hook Diagnostics View Controller
// ============================================================================

@interface TMDiagnosticsViewController ()
@property (nonatomic, copy) NSArray<TMHookProbeResult *> *results;
@end

@implementation TMDiagnosticsViewController

- (instancetype)init {
    return [super initWithStyle:UITableViewStyleInsetGrouped];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.overrideUserInterfaceStyle = UIUserInterfaceStyleDark;
    self.title = @"Hook Diagnostics";
    self.tableView.backgroundColor = [UIColor colorWithRed:0.05 green:0.05 blue:0.06 alpha:1.0];
    self.results = [TMRuntimeDiagnostics probeTargetClasses];
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return (NSInteger)self.results.count;
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    return [TMRuntimeDiagnostics appVersionSummary];
}

- (NSString *)tableView:(UITableView *)tableView titleForFooterInSection:(NSInteger)section {
    return @"Green = target Objective-C class present in this TikTok IPA. Amber = renamed/absent in this build; TikTokModern falls back to safe view-hierarchy hooks.";
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    TMHookProbeResult *item = self.results[(NSUInteger)indexPath.row];
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:nil];
    cell.backgroundColor = [UIColor colorWithRed:0.10 green:0.10 blue:0.12 alpha:1.0];
    cell.selectionStyle = UITableViewCellSelectionStyleNone;

    cell.textLabel.text = item.className;
    cell.textLabel.font = [UIFont monospacedSystemFontOfSize:13.5 weight:UIFontWeightSemibold];
    cell.textLabel.textColor = [UIColor whiteColor];

    cell.detailTextLabel.text = [NSString stringWithFormat:@"%@ — %@", item.featureArea, item.details];
    cell.detailTextLabel.font = [UIFont systemFontOfSize:11.5 weight:UIFontWeightRegular];
    cell.detailTextLabel.textColor = [UIColor colorWithWhite:0.65 alpha:1.0];
    cell.detailTextLabel.numberOfLines = 0;

    NSString *symName = item.classFound ? @"checkmark.circle.fill" : @"exclamationmark.triangle.fill";
    cell.imageView.image = [UIImage systemImageNamed:symName];
    cell.imageView.tintColor = item.classFound ? [UIColor systemGreenColor] : [UIColor systemOrangeColor];

    return cell;
}

@end
