# proprietary_vendor_mito

> ## ⚠️ NO BLOBS ARE INCLUDED IN THIS REPOSITORY
>
> This repo contains the **layout, manifest and extraction notes** for the
> Mito T10 vendor blobs. The binaries themselves are proprietary MediaTek /
> MITO code and must be extracted from firmware you own. See
> [Extraction](#extraction).

Vendor blobs for the **Mito T10** (MediaTek MT6582, non-Treble — everything
goes into `/system`, there is no vendor partition).

## Blob inventory

Assembled from the device itself, from the LG Magna MT6582 vendor repo
(used only as a class reference to know which files a Pie port needs), and
from the kernel's compiled feature set. **This table is a target list, not a
verified extraction result.**

### Graphics — the hardest part

| Blob | Target | Notes |
|---|---|---|
| `libGLES_mali.so` | `system/lib/egl/` | Mali-400 MP2 driver. Stock Mito may ship it as `libMali.so` elsewhere |
| `egl.cfg` | `system/lib/egl/` | `0 0 android` / `0 1 mali` |
| `gralloc.mt6582.so` | `system/lib/hw/` | **gralloc0**, not gralloc1 |
| `hwcomposer.mt6582.so` | `system/lib/hw/` | tied to this panel; cannot be substituted |
| `memtrack.mt6582.so` | `system/lib/hw/` | |
| `libion_mtk.so`, `libm4u.so` | `system/lib/` | ion memory + MTK M4U |
| `libgralloc_extra.so`, `libui_ext.so`, `libgui_ext.so` | `system/lib/` | MTK display extensions — **these are the Pie compatibility layer** |

**Important:** every MT6582 blob in existence is gralloc0. Android 9 expects
the HIDL `allocator@2.0` / `mapper@2.0` interface, which AOSP implements on
top of gralloc0 via shims. Do not go looking for a gralloc1 blob — there
isn't one for this chip.

### Camera

| Blob | Target |
|---|---|
| `camera.mt6582.so` | `system/lib/hw/` |
| `libcam.client.so`, `libcam.utils.sensorlistener.so` | `system/lib/` |
| `libcam.camadapter.so`, `libcam.campipe.so`, `libcam.camshot.so` | `system/lib/` |
| `libcam.device1.so`, `libcam.paramsmgr.so`, `libcam.utils.so` | `system/lib/` |
| `libcamalgo.so` | `system/lib/` |
| `libcameracustom.so` | `system/lib/` — **board-specific (GC2145/GC0328)** |
| `libfeatureio.so`, `libimageio.so`, `libimageio_plat_drv.so` | `system/lib/` |

### Audio

| Blob | Target |
|---|---|
| `audio.primary.mt6582.so` | `system/lib/hw/` |
| `libaudiocompensationfilter.so`, `libaudiocustparam.so` | `system/lib/` |
| `libaudiodcrflt.so`, `libaudiomtkdcremoval.so` | `system/lib/` |
| `libbessound_hd_mtk.so`, `libblisrc.so`, `libblisrc32.so` | `system/lib/` |
| `libmsbc_mtk.so`, `libmatv_cust.so` | `system/lib/` |

`libaudiocustparam.so` holds the Mito's speaker/EQ tuning and the AW8155
amplifier sequence. A blob from another device will not work.

### Radio / modem

| Blob | Target |
|---|---|
| `mtk-ril.so`, `librilmtk.so`, `libmtk_drvb.so` | `system/lib/` |
| `libril.so`, `librilutils.so` | `system/lib/` |
| `ccci_fsd`, `ccci_mdinit`, `ccci_rpcd`, `gsm0710muxd` | `system/bin/` |
| `nvram_agent_binder`, `nvram_daemon` | `system/bin/` |
| `libnvram.so`, `libcustom_nvram.so`, `libccci_util.so` | `system/lib/` |

### Sensors / misc

| Blob | Target |
|---|---|
| `sensors.mt6582.so` | `system/lib/hw/` |
| `libhwm.so`, `libmsdk*` | `system/lib/` |
| `libmtk_mali_user.so`, `libgpu_aux.so`, `libged.so` | `system/lib/` |
| `libstagefrighthw.so` | `system/lib/` |
| `libvcodecdrv.so`, `libvcodec_utility.so`, `libvcodec_oal.so` | `system/lib/` |
| `libvc1dec_sa.ca7.so`, `libvp8dec_sa.ca7.so`, `libmp4enc_sa.ca7.so` | `system/lib/` |

### Safe to omit for a first boot

Dropping these saves several MiB against the 1 GB system budget:

- Widevine DRM: `libwvdrm*`, `libWV*`, `libfrsdk.so`, `libdrmwvmplugin.so`,
  `libdrmclearkeyplugin.so`, `libwvdrmengine.so` (~7 MiB)
- Wallpaper / ringtone assets under `proprietary/etc/`

## Extraction

Use the stock firmware you already have, **not** a blob repo for another
device:

```
gaoke_MITOT10_MR1018H6CW1_VX_4.4.2_DDR3.1024MB.2x16BIT_20141118/
├── system.img        <- main source
├── boot.img
└── ...
```

Mount the ext4 image read-only and copy the files listed above:

```bash
mkdir -p /tmp/mito-system
sudo mount -o loop,ro system.img /tmp/mito-system

mkdir -p proprietary/lib proprietary/lib/hw proprietary/lib/egl \
         proprietary/bin proprietary/etc proprietary/xbin

cp /tmp/mito-system/lib/libMali.so            proprietary/lib/egl/libGLES_mali.so
cp /tmp/mito-system/lib/hw/gralloc.mt6582.so proprietary/lib/hw/
cp /tmp/mito-system/lib/hw/hwcomposer.mt6582.so proprietary/lib/hw/
# ... and so on, following the inventory above

sudo umount /tmp/mito-system
```

Then copy the whole `proprietary/` tree into your build tree at
`vendor/mito/MITOT10/proprietary/`.

### Wrapper for the whole extraction

`extract/extract.sh` walks a mounted stock system image and copies every
file in the inventory, reporting which ones were missing. Read it before
running; it does not delete anything.

## Why not reuse LG Magna blobs

The LG Magna vendor repo is MT6582 too, and its `libGLES_mali.so` (r6p2) is
newer than the stock Mito driver. But MTK ties almost every blob to the
board's `cust_*` configuration:

- `hwcomposer.mt6582.so` — hardcoded to the LG panel's timing
- `libcameracustom.so` — LG's 8 MP + 5 MP sensors, not GC2145/GC0328
- `libaudiocustparam.so` — LG's amplifier, not the Mito's AW8155
- `mtk-ril.so` — LG modem configuration

Only `libGLES_mali.so` and `memtrack` have a realistic chance of being
interchangeable, and even those need testing.

## License

No proprietary code is distributed here. The extraction scripts and
makefiles are Apache 2.0. Blobs remain the property of their owners and are
your responsibility to use legally.
