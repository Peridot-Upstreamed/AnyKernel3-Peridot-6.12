### AnyKernel3 script for peridot (POCO F6 / Redmi Turbo 3)
## AnyKernel3 by osm0sis @ xda-developers

properties() { '
kernel.string=Peridot @NAME@
do.devicecheck=1
do.modules=0
do.systemless=0
do.cleanup=1
do.cleanuponabort=0
device.name1=peridot
supported.versions=
supported.patchlevels=
supported.vendorpatchlevels=
'; } # end properties

BLOCK=boot;
IS_SLOT_DEVICE=1;
RAMDISK_COMPRESSION=auto;
PATCH_VBMETA_FLAG=auto;

. tools/ak3-core.sh;

# check every image before anything is written
cd $AKHOME;
for p in vendor_dlkm system_dlkm dtbo vendor_boot boot; do
  [ -f $p.img ] || abort "$p.img is missing. Nothing was flashed.";
done;
sha256sum -c SHA256SUMS >&2 || abort "Image checksum failed. Nothing was flashed.";

# an OTA that is still merging shares space in super
snap=$(snapshotupdater_static dump 2>/dev/null | grep "^Update state:" | awk "{print \$3}");
case $snap in
  ""|none) ;;
  *) abort "An OTA update is still being applied ($snap). Boot Android, let it finish, then try again. Nothing was flashed.";;
esac;

# the images carry no verity data, so verification has to be off already, as LineageOS ships it
flags=$(httools_static disable-flags) || abort "Cannot read vbmeta. Nothing was flashed.";
[ "$flags" != "enabled" ] || abort "dm-verity is enabled. Nothing was flashed.";

# read a partition back and compare it with its image
verify_part() {
  local dev d;
  for d in /dev/block/mapper/$1_ak3 /dev/block/mapper/$1$SLOT /dev/block/by-name/$1$SLOT /dev/block/bootdevice/by-name/$1$SLOT; do
    [ -e $d ] && dev=$d && break;
  done;
  [ "$dev" ] || abort "$1: cannot find the partition to verify. Do not reboot to system.";
  sync; echo 3 > /proc/sys/vm/drop_caches 2>/dev/null;
  cmp -n $(wc -c < $AKHOME/$1.img) $AKHOME/$1.img $dev >&2 || abort "$1: verification failed. Do not reboot to system.";
  ui_print "$1: verified";
}

# logical partitions first: they are the only step that can run out of space
for p in vendor_dlkm system_dlkm dtbo vendor_boot boot; do
  flash_generic $p;
  verify_part $p;
done;
