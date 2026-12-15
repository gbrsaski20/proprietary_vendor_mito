# Vendor blobs for MITO T10 (MT6582, non-Treble — everything lands in /system)
#
# Two sources, deliberately mixed, and the split matters:
#
#   A. Device-specific blobs (camera, audio, radio, sensors, NVRAM, OMX)
#      from THIS device's stock firmware:
#        gaoke_MITOT10_MR1018H6CW1_VX_4.4.2_DDR3.1024MB.2x16BIT_20141118
#      sparse 0xed26ff3a -> unsparse -> ext4 -> 7z extract.
#
#   B. Graphics stack (gralloc, hwcomposer, libMali, libui_ext, libgui_ext,
#      libgralloc_extra) from a Marshmallow MT6582 build:
#        LINEAGE OS-MM-R79(1-4-17)MT6582-3.4.67-FOR VIVO-Y15
#
# Why B is not from the Mito firmware: 4.4.2 does not ship libui_ext,
# libgui_ext or libgralloc_extra at all. Those are the MTK shims that let an
# old gralloc0 blob survive a newer framework, and Pie's SurfaceFlinger will
# not bring up a display without them. The MM set is a coherent group that
# shipped together in one working ROM on the same SoC and the same 3.4.67
# kernel generation, which is exactly the firmware this port targets.
#
# All six graphics files were verified ELF32 / little-endian / EM_ARM.

LOCAL_PATH := vendor/mito/MITOT10

PLIB := $(LOCAL_PATH)/proprietary/lib

# ---------------------------------------------------------------------------
# Hardware HAL modules.
#
# The audio module is renamed on the way in: the stock 4.4.2
# audio.primary.default.so becomes Pie's audio.primary.mt6582.so so the
# standard lookup finds it. It is still a 4.4.2 binary and may not talk to a
# Pie audioflinger — audio is the least likely subsystem to work unmodified.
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
# MTK display extensions. Without these, SurfaceFlinger dies on a non-Treble
# MT6582 device and the symptom is a black screen after the boot logo — with
# no obvious error in logcat unless you know to look for gralloc failures.
# ---------------------------------------------------------------------------
PRODUCT_COPY_FILES += \
    $(PLIB)/libui_ext.so:system/lib/libui_ext.so \
    $(PLIB)/libgui_ext.so:system/lib/libgui_ext.so \
    $(PLIB)/libgralloc_extra.so:system/lib/libgralloc_extra.so

# ---------------------------------------------------------------------------
# EGL / GPU. libMali.so plus libEGL_mali, libGLESv1_CM_mali and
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
# hw/ and egl/ files above are not duplicated here. Copying one file to the
# same destination twice makes the build fail with
# "overriding commands for target".
# ---------------------------------------------------------------------------
PRODUCT_COPY_FILES += $(call find-copy-subdir-files,*.so,$(PLIB),system/lib)
