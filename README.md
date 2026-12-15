# proprietary_vendor_mito

Vendor blobs for the **Mito T10** (MediaTek MT6582, non-Treble — everything
goes into `/system`, there is no vendor partition).

## Where these came from

Extracted from this device's own stock firmware, not downloaded from a
third-party blob repo:

```
gaoke_MITOT10_MR1018H6CW1_VX_4.4.2_DDR3.1024MB.2x16BIT_20141118/system.img
```

The image is a **sparse** file (magic `3aff26ed`, not a bare ext4), so the
chain was:

1. `unsparse.py` — pure-Python Android sparse -> raw converter
   (`3aff26ed` header, RAW/FILL/DONT_CARE/CRC32 chunks). 723 MB on disk ->
   1024 MB raw.
2. Verify the raw file is ext4 (`magic 53ef` at offset 1080) — confirmed.
3. `7z x` to pull the wanted paths out of the ext4 filesystem without
   mounting, which matters if you have no Linux box or no root.

Result: **104 files, 21 MB**, all with the names that are actually in that
image.

## What is here

```
proprietary/lib/hw/      24 HAL modules  (gralloc, hwcomposer, audio, camera, ...)
proprietary/lib/egl/      5 files        (libEGL_mali, libGLESv1_CM_mali, libGLESv2_mali, libGLES_android, egl.cfg)
proprietary/lib/         74 .so          (Mali driver, camera stack, audio, OMX, NVRAM, RIL)
```

`mito-vendor-blobs.mk` copies them into `/system`. `mito-vendor.mk` is the
entry point inherited by `lineage_MITOT10.mk`.

## ⚠️ These are Android 4.4.2 blobs, and that is a real limitation

Stock firmware is KitKat. Its file naming does not match what a Pie port
expects. Measured differences, not guesses:

| Pie expects | Stock 4.4.2 actually has |
|---|---|
| `lib/hw/gralloc.mt6582.so` | present ✅ |
| `lib/hw/hwcomposer.mt6582.so` | present ✅ |
| `lib/hw/audio.primary.mt6582.so` | only `audio.primary.default.so` (renamed on copy) |
| `lib/hw/camera.mt6582.so` | only `camera.default.so` |
| `lib/egl/libGLES_mali.so` | `libEGL_mali.so` + `libGLESv2_mali.so` + `libMali.so` |
| `libui_ext.so`, `libgui_ext.so`, `libgralloc_extra.so` | **absent** |
| `libgralloc_extra`-backed gralloc0 | plain KitKat gralloc0 |

The last two rows matter. Android 9's graphics stack talks to gralloc through
the HIDL `allocator@2.0` / `mapper@2.0` shims over gralloc0, and MTK's display
extensions (`libui_ext`, `libgui_ext`, `libgralloc_extra`) are what let an old
gralloc0 blob behave on a newer framework. **This firmware does not contain
them.**

So: these blobs are genuinely from the device, and they are what any locally
built ROM must start from. But do not expect graphics to come up on Pie with
only what is in this repo. Getting display working will need those MTK
extension libraries from a newer MT6582 firmware (e.g. a 5.1 or 6.0 MT6582
build) or shim work in the device tree.

For TWRP this does not matter: recovery uses minui, not SurfaceFlinger, and
does not load these HALs. The TWRP build is unaffected.

## Extraction, if you want to redo it

```bash
# 1. unsparse
python3 unsparse.py system.img system-raw.img

# 2. confirm ext4
python3 -c "d=open('system-raw.img','rb').read(2048); print(d[1080:1082].hex())"
# -> 53ef

# 3. pull files without mounting
7z x system-raw.img -o./out "lib/hw/*" "lib/egl/*" "lib/*.so" -y
```

Re-run `check_paths.py` after editing the makefile — it verifies every path
referenced by `mito-vendor-blobs.mk` exists on disk and reports anything
missing:

```bash
python3 check_paths.py
# paths referenced : 22
# missing on disk  : 0
```

That check caught a real mistake: the makefile originally named
`camera.mt6582.so`, which does not exist in KitKat firmware. That would have
failed the build at copy time, not at configure time.

## Licensing

Blobs are proprietary MediaTek / MITO code. They are committed here because
the build has to be reproducible from repos alone; use them only with hardware
you own.
