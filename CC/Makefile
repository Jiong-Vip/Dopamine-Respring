TARGET := iphone:clang:16.5:16.0
ARCHS = arm64 arm64e
THEOS_PACKAGE_SCHEME = rootless

include $(THEOS)/makefiles/common.mk

BUNDLE_NAME := RespringCC
RespringCC_FILES := RespringCC.m
RespringCC_CFLAGS := -fobjc-arc
RespringCC_FRAMEWORKS := UIKit
RespringCC_PRIVATE_FRAMEWORKS := ControlCenterUIKit
RespringCC_INSTALL_PATH := /Library/ControlCenter/Bundles
RespringCC_PLIST := Info.plist

include $(THEOS_MAKE_PATH)/bundle.mk
RespringCC_LDFLAGS += -Wl,-install_name,/var/jb/Library/ControlCenter/Bundles/RespringCC.bundle/RespringCC
