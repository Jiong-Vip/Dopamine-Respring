TARGET := iphone:clang:16.5:16.0
ARCHS = arm64 arm64e
THEOS_PACKAGE_SCHEME = rootless
INSTALL_TARGET_PROCESSES = SpringBoard

include $(THEOS)/makefiles/common.mk

TWEAK_NAME := Respring
Respring_FILES := Tweak.m
Respring_CFLAGS := -fobjc-arc -Wno-deprecated-declarations
Respring_FRAMEWORKS := UIKit Foundation CoreGraphics
Respring_PLIST := Respring.plist

include $(THEOS_MAKE_PATH)/tweak.mk
Respring_LDFLAGS += -Wl,-install_name,/var/jb/Library/MobileSubstrate/DynamicLibraries/Respring.dylib
