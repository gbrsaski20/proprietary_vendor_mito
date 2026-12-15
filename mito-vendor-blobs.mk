# Vendor blobs for MITO T10 (MT6582, Android 4.4.2 stock)
#
# Extracted from the device's own stock firmware:
#   gaoke_MITOT10_MR1018H6CW1_VX_4.4.2_DDR3.1024MB.2x16BIT_20141118/system.img
#   (sparse 0xed26ff3a -> unsparse -> ext4 -> 7z extract)
#
# Filenames below are what is actually present in that image, not guesses
# copied from a peer device. This device is non-Treble, so everything lands
# in /system.
#
# IMPORTANT — these are KitKat-era blobs. Stock 4.4.2 does not ship the Pie
# naming: there is no lib/hw/audio.primary.mt6582.so (it is
# audio.primary.default.so), no libui_ext.so, no libgui_ext.so, no
# libgralloc_extra.so, and the GPU driver is libMali.so + libEGL_mali.so
# rather than libGLES_mali.so. A Pie port also needs MTK display extensions
# that simply are not in this firmware. Read README.md before assuming this
# tree is enough for a working Pie ROM.

LOCAL_PATH := vendor/mito/MITOT10

PLIB := $(LOCAL_PATH)/proprietary/lib

# ---------------------------------------------------------------------------
# Hardware HAL modules.
#
# The audio module is renamed on the way in: KitKat's
# audio.primary.default.so becomes Pie's audio.primary.mt6582.so so the
# standard lookup finds it. It is still a 4.4.2 binary and may not talk to a
# Pie audioflinger.
# ---------------------------------------------------------------------------
PRODUCT_COPY_FILES += \
    $(PLIB)/hw/gralloc.mt6582.so:system/lib/hw/gralloc.mt6582.so \
    $(PLIB)/hw/hwcomposer.mt6582.so:system/lib/hw/hwcomposer.mt6582.so \
    $(PLIB)/hw/camera.default.so:system/lib/hw/camera.default.so \
    $(PLIB)/hw/audio.primary.default.so:system/lib/hw/audio.primary.mt6582.so \
    $(PLIB)/hw/audio_policy.default.so:system/lib/hw/audio_policy.mt6582.so \
    $(PLIB)/hw/bluetooth.default.so:system/lib/hw/bluetooth.default.so \
    $(PLIB)/hw/gps.default.so:system/lib/hw/gps.default.so \
    $(PLIB)/hw/lights.default.so:system/lib/hw/lights.default.so \
    $(PLIB)/hw/sensors.default.so:system/lib/hw/sensors.default.so \
    $(PLIB)/hw/local_time.default.so:system/lib/hw/local_time.default.so \
    $(PLIB)/hw/power.default.so:system/lib/hw/power.default.so \
    $(PLIB)/hw/keystore.default.so:system/lib/hw/keystore.default.so \
    $(PLIB)/hw/gralloc.default.so:system/lib/hw/gralloc.default.so \
    $(PLIB)/hw/libaudio.r_submix.default.so:system/lib/hw/libaudio.r_submix.default.so \
    $(PLIB)/hw/libaudio.usb.default.so:system/lib/hw/libaudio.usb.default.so

# ---------------------------------------------------------------------------
# EGL / GPU. Stock ships libMali.so plus libEGL_mali, libGLESv1_CM_mali and
# libGLESv2_mali; egl.cfg already selects "0 1 mali".
# ---------------------------------------------------------------------------
PRODUCT_COPY_FILES += \
    $(PLIB)/egl/libEGL_mali.so:system/lib/egl/libEGL_mali.so \
    $(PLIB)/egl/libGLESv1_CM_mali.so:system/lib/egl/libGLESv1_CM_mali.so \
    $(PLIB)/egl/libGLESv2_mali.so:system/lib/egl/libGLESv2_mali.so \
    $(PLIB)/egl/libGLES_android.so:system/lib/egl/libGLES_android.so \
    $(PLIB)/egl/egl.cfg:system/lib/egl/egl.cfg \
    $(PLIB)/libMali.so:system/lib/libMali.so

# ---------------------------------------------------------------------------
# Everything else in lib/.
#
# find-copy-subdir-files with *.so only matches the top level of lib/, so the
# hw/ and egl/ files above are not duplicated here. Copying the same file to
# the same destination twice makes the build fail with
# "overriding commands for target".
# ---------------------------------------------------------------------------
PRODUCT_COPY_FILES += $(call find-copy-subdir-files,*.so,$(PLIB),system/lib)
