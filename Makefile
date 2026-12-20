TARGET := iphone:clang:latest:14.0
ARCHS = arm64
INSTALL_TARGET_PROCESSES = TikTok
include $(THEOS)/makefiles/common.mk

TWEAK_NAME = ClaudeTok
ClaudeTok_FILES = Tweak.x CTSettingsViewController.m
ClaudeTok_CFLAGS = -fobjc-arc -Wno-deprecated-declarations
ClaudeTok_FRAMEWORKS = UIKit Foundation QuartzCore
include $(THEOS_MAKE_PATH)/tweak.mk
