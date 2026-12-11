TARGET := iphone:clang:latest:15.0
ARCHS = arm64
INSTALL_TARGET_PROCESSES = TikTok

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = TikTokModern

TikTokModern_FILES = \
	src/Tweak.x \
	src/Core/TMConfig.m \
	src/Core/TMRuntimeDiagnostics.m \
	src/UI/TMOverlayLauncher.m \
	src/UI/TMSettingsViewController.m \
	src/Hooks/TMCleanUI.x \
	src/Hooks/TMProgressBar.x \
	src/Hooks/TMTabBar.x \
	src/Hooks/TMStyling.x \
	src/Hooks/TMCustomFeatureTemplate.x

TikTokModern_CFLAGS = -fobjc-arc -Wno-deprecated-declarations -Wno-unused-parameter -Isrc -Isrc/Headers -Isrc/Core -Isrc/UI -Isrc/Hooks
TikTokModern_FRAMEWORKS = UIKit Foundation QuartzCore

include $(THEOS_MAKE_PATH)/tweak.mk
