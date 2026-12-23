# AnyKernel3 for peridot, Linux 6.12

Recovery zip template for the POCO F6 / Redmi Turbo 3 (peridot). It flashes the full image set of a 6.12 kernel from recovery: `boot`, `vendor_boot`, `dtbo`, `vendor_dlkm` and `system_dlkm`.

Based on [AnyKernel3](https://github.com/osm0sis/AnyKernel3) by osm0sis.

## Differences from AnyKernel3

- The tools are 64-bit builds, because LineageOS on peridot runs 64-bit programs only.
- All images are checked before anything is written. The zip stops if an image is damaged, an OTA update is still being applied, or dm-verity is enabled.
- `vendor_dlkm` and `system_dlkm` are written first, because they are the only step that can run out of space.
- Every partition is read back and compared with its image.

Only the active slot is written.

## Making a zip

```
./make_zip.sh <folder with the five images> <name>
```

The result is `peridot-<name>-recovery.zip` in the current folder. The images are not part of this repository.

## Flashing

Install the zip from recovery, or with `adb sideload`. Reboot afterwards, and do not flash another zip that changes logical partitions before that.

Keep the images of a working kernel at hand. If a step fails after writing has started, do not boot Android. Flash a complete image set with fastboot instead.

## Credits

- [osm0sis](https://github.com/osm0sis/AnyKernel3): AnyKernel3
- [Pzqqt](https://github.com/Pzqqt/AnyKernel3): 64-bit tool builds and the OTA snapshot check
- [capntrips](https://github.com/capntrips): lptools, httools and snapshotupdater
- [topjohnwu](https://github.com/topjohnwu/Magisk): magiskboot and busybox
