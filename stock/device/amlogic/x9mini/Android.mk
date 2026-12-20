LOCAL_PATH := $(call my-dir)

ifeq ($(TARGET_DEVICE),x9mini)
include $(call all-makefiles-under,$(LOCAL_PATH))
endif
