# Vendor blobs for MITO T10 — MANIFEST ONLY
#
# WARNING: UNTESTED WORK IN PROGRESS
#
# No proprietary binaries are committed to this repository. This file lists
# what must be extracted from the device's own stock firmware and where it
# has to go. See README.md.

LOCAL_PATH := vendor/mito/MITOT10

# Everything lands in /system because this device is non-Treble.
# Verified against the vendor makefile of an MT6582 peer device, which also
# copies all blobs into system/ with no vendor/ partition.

PRODUCT_COPY_FILES += $(call find-copy-subdir-files,*,vendor/mito/MITOT10/proprietary/lib,system/lib)
PRODUCT_COPY_FILES += $(call find-copy-subdir-files,*,vendor/mito/MITOT10/proprietary/bin,system/bin)
PRODUCT_COPY_FILES += $(call find-copy-subdir-files,*,vendor/mito/MITOT10/proprietary/etc,system/etc)
PRODUCT_COPY_FILES += $(call find-copy-subdir-files,*,vendor/mito/MITOT10/proprietary/xbin,system/xbin)

# The MT6582 GPU driver must be reachable as system/lib/egl/libGLES_mali.so
# and selected by egl.cfg. Some stock MTK ROMs ship it as libMali.so in a
# different directory; if your firmware does that, symlink or rename it into
# lib/egl/ rather than editing code.
PRODUCT_COPY_FILES += \
    vendor/mito/MITOT10/proprietary/lib/egl/libGLES_mali.so:system/lib/egl/libGLES_mali.so \
    vendor/mito/MITOT10/proprietary/lib/egl/egl.cfg:system/lib/egl/egl.cfg
