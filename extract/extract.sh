#!/bin/sh
# Extract Mito T10 vendor blobs from a stock system image.
#
# WARNING: UNTESTED. Read this file before running it.
#
# Usage:
#   sh extract.sh /path/to/system.img [output_dir]
#
# The stock image is mounted read-only on a loop device, files are copied,
# then it is unmounted. Nothing in the source image is modified and nothing
# is deleted from the output directory.
set -e

IMG=${1:?usage: extract.sh /path/to/system.img [output_dir]}
OUT=${2:-proprietary}
MNT=$(mktemp -d)

cleanup() {
    mountpoint -q "$MNT" 2>/dev/null && sudo umount "$MNT" 2>/dev/null
    rmdir "$MNT" 2>/dev/null || true
}
trap cleanup EXIT INT TERM

if [ ! -f "$IMG" ]; then
    echo "no such image: $IMG" >&2
    exit 1
fi

echo "mounting $IMG read-only..."
sudo mount -o loop,ro "$IMG" "$MNT"

mkdir -p "$OUT"/lib/hw "$OUT"/lib/egl "$OUT"/bin "$OUT"/etc "$OUT"/xbin

MISSING=0
copied=0

# copy_file <relative source path under mounted image> <destination dir>
copy_file() {
    src="$MNT/$1"
    dst="$2/$(basename "$1")"
    if [ -f "$src" ]; then
        cp "$src" "$dst"
        copied=$((copied + 1))
        return 0
    fi
    echo "  MISSING: $1"
    MISSING=$((MISSING + 1))
    return 1
}

echo "graphics:"
copy_file lib/hw/gralloc.mt6582.so         "$OUT/lib/hw"
copy_file lib/hw/hwcomposer.mt6582.so      "$OUT/lib/hw"
copy_file lib/hw/memtrack.mt6582.so        "$OUT/lib/hw"

# The GPU driver is not consistently named across MTK ROMs. Try the usual
# locations in order and stop at the first hit.
for candidate in \
    lib/egl/libGLES_mali.so \
    lib/libGLES_mali.so \
    lib/egl/libMali.so \
    lib/libMali.so
do
    if [ -f "$MNT/$candidate" ]; then
        cp "$MNT/$candidate" "$OUT/lib/egl/libGLES_mali.so"
        echo "  GPU driver taken from: $candidate"
        copied=$((copied + 1))
        break
    fi
done
[ -f "$OUT/lib/egl/libGLES_mali.so" ] || echo "  MISSING: GPU driver (searched 4 paths)"

echo "camera:"
for f in camera.mt6582.so; do copy_file "lib/hw/$f" "$OUT/lib/hw" || true; done
for f in libcam.client.so libcam.camsdkclient.so libcam.campipe.so \
         libcam.camshot.so libcam.device1.so libcam.paramsmgr.so \
         libcam.utils.so libcamalgo.so libcameracustom.so libfeatureio.so \
         libimageio.so libimageio_plat_drv.so libcam_utils.so libcamera_client.so
do
    copy_file "lib/$f" "$OUT/lib" || true
done

echo "audio:"
copy_file lib/hw/audio.primary.mt6582.so "$OUT/lib/hw"
for f in libaudiocompensationfilter.so libaudiocustparam.so libaudiodcrflt.so \
         libaudiomtkdcremoval.so libbessound_hd_mtk.so libblisrc.so \
         libblisrc32.so libmsbc_mtk.so
do
    copy_file "lib/$f" "$OUT/lib" || true
done

echo "radio:"
for f in mtk-ril.so librilmtk.so libmtk_drvb.so libnvram.so \
         libcustom_nvram.so libccci_util.so
do
    copy_file "lib/$f" "$OUT/lib" || true
done
for f in ccci_fsd ccci_mdinit ccci_rpcd gsm0710muxd nvram_agent_binder nvram_daemon
do
    copy_file "bin/$f" "$OUT/bin" || true
done

echo "sensors / misc:"
for f in sensors.mt6582.so libhwm.so libmtk_mali_user.so libgpu_aux.so \
         libged.so libion_mtk.so libm4u.so libstagefrighthw.so \
         libvcodecdrv.so libvcodec_utility.so libvcodec_oal.so \
         libvc1dec_sa.ca7.so libvp8dec_sa.ca7.so libmp4enc_sa.ca7.so \
         libgralloc_extra.so libui_ext.so libgui_ext.so
do
    copy_file "lib/$f" "$OUT/lib" || true
done

# egl.cfg — always write our own rather than trusting the stock one
printf '%s\n' '# MITO T10 - Mali-400 MP2' '0 0 android' '0 1 mali' > "$OUT/lib/egl/egl.cfg"

echo
echo "copied: $copied file(s)"
echo "missing: $MISSING entry(ies)"
if [ "$MISSING" -gt 0 ]; then
    echo
    echo "Some files were not found. Either this firmware does not ship them"
    echo "under that name, or the device does not have that feature. Do not"
    echo "assume a missing file is a mistake in this script."
fi
