#!/system/bin/sh
echo "aera_vendor_hal_init: starting on slot $(getprop ro.boot.slot_suffix)" > /dev/kmsg
SLOT="$(getprop ro.boot.slot_suffix)"
[ -z "$SLOT" ] && SLOT="_a"

for i in $(seq 1 20); do
    [ -e "/dev/block/by-name/vendor" ] || [ -e "/dev/block/mapper/vendor${SLOT}" ] || [ -e "/dev/block/by-name/super" ] && break
    sleep 0.5
done

if [ ! -e "/dev/block/by-name/vendor" ] && [ ! -e "/dev/block/mapper/vendor${SLOT}" ] && [ -x /system/bin/lptools ]; then
    /system/bin/lptools map "vendor${SLOT}" >/dev/null 2>&1 || true
    /system/bin/lptools map "vendor_dlkm${SLOT}" >/dev/null 2>&1 || true
fi

for i in $(seq 1 10); do
    [ -e "/dev/block/by-name/vendor" ] || [ -e "/dev/block/mapper/vendor${SLOT}" ] && break
    sleep 0.5
done

VDEV=""
for cand in "/dev/block/by-name/vendor" "/dev/block/bootdevice/by-name/vendor" "/dev/block/mapper/vendor${SLOT}" "/dev/block/mapper/vendor"; do
    [ -e "$cand" ] && VDEV="$cand" && break
done

DDEV=""
for cand in "/dev/block/by-name/vendor_dlkm" "/dev/block/bootdevice/by-name/vendor_dlkm" "/dev/block/mapper/vendor_dlkm${SLOT}" "/dev/block/mapper/vendor_dlkm"; do
    [ -e "$cand" ] && DDEV="$cand" && break
done

VSRC="/tmp/vend_src"
DSRC="/tmp/vdlkm_src"
VRAM="/tmp/vend"

mkdir -p "$VSRC" "$DSRC" "$VRAM/bin/hw" "$VRAM/lib64/egl" "$VRAM/lib64/hw" \
    /tmp/mlib /tmp/ss /tmp/tee_ss /tmp/prodnv_ss /mnt/vendor/persist /mnt/vendor/productinfo \
    /vendor/bin/hw /vendor/lib64/egl /vendor/lib64/hw /vendor/firmware /vendor/etc/vintf/manifest /data/vendor/gpu

VEND_MOUNTED=0
VDLKM_MOUNTED=0
[ -n "$VDEV" ] && ! grep -q " $VSRC " /proc/mounts && mount -o ro "$VDEV" "$VSRC" 2>/dev/null && VEND_MOUNTED=1
[ -n "$DDEV" ] && ! grep -q " $DSRC " /proc/mounts && mount -o ro "$DDEV" "$DSRC" 2>/dev/null && VDLKM_MOUNTED=1

if [ -d "$VSRC/firmware" ]; then
    for f in "$VSRC"/firmware/mali_csffw*.bin; do
        [ -f "$f" ] || continue
        b="$(basename "$f")"
        [ -e "/vendor/firmware/$b" ] || cp -f "$f" "/vendor/firmware/$b" 2>/dev/null || true
    done
fi

if [ ! -e /dev/mali0 ] && [ -d "$DSRC/lib/modules" ]; then
    for m in mali_kbase.ko bifrost_kbase.ko; do
        for p in "$DSRC"/lib/modules/"$m" "$DSRC"/lib/modules/*/"$m"; do
            [ -f "$p" ] && insmod "$p" 2>/dev/null && break
        done
    done
fi

if [ -f "$VSRC/bin/sprdstorageproxyd" ]; then
    cp -f "$VSRC/bin/sprdstorageproxyd" "$VRAM/bin/sprdstorageproxyd" 2>/dev/null || true
    chmod 0755 "$VRAM/bin/sprdstorageproxyd" 2>/dev/null || true
fi

if [ -d "$VSRC/bin/hw" ]; then
    for hbin in android.hardware.graphics.allocator@4.0-service android.hardware.health-service.example vendor.sprd.hardware.boot@1.2-service vendor.sprd.hardware.trusty-service android.hardware.security.keymint@2.0-unisoc.service.trusty android.hardware.gatekeeper@1.0-service.trusty; do
        if [ -f "$VSRC/bin/hw/$hbin" ]; then
            cp -f "$VSRC/bin/hw/$hbin" "$VRAM/bin/hw/$hbin" 2>/dev/null || true
            chmod 0755 "$VRAM/bin/hw/$hbin" 2>/dev/null || true
        fi
    done
fi

for xml in android.hardware.health-service.example.xml trusty-default.xml vendor.sprd.hardware.boot@1.2.xml android.hardware.security.keymint@2.0-unisoc.service.trusty.xml android.hardware.gatekeeper@1.0-service.trusty.xml; do
    [ -f "$VSRC/etc/vintf/manifest/$xml" ] && cp -f "$VSRC/etc/vintf/manifest/$xml" "/vendor/etc/vintf/manifest/$xml" 2>/dev/null || true
done

if [ -d "$VSRC/lib64" ]; then
    for f in "$VSRC"/lib64/*.so "$VSRC"/lib64/egl/*.so; do
        [ -f "$f" ] || continue
        cp -f "$f" "$VRAM/lib64/${f#$VSRC/lib64/}" 2>/dev/null || true
    done
    for f in "$VSRC"/lib64/hw/*mapper*.so "$VSRC"/lib64/hw/*gralloc*.so "$VSRC"/lib64/hw/*allocator*.so "$VSRC"/lib64/hw/*gatekeeper*.so "$VSRC"/lib64/hw/*trusty*.so "$VSRC"/lib64/hw/*bootctrl*.so; do
        [ -f "$f" ] || continue
        cp -f "$f" "$VRAM/lib64/hw/$(basename "$f")" 2>/dev/null || true
    done
fi

if [ -f "$VSRC/build.prop" ] && [ -x /system/bin/resetprop ]; then
    VREL="$(grep -m1 '^ro.vendor.build.version.release=' "$VSRC/build.prop" | cut -d= -f2)"
    VPATCH="$(grep -m1 '^ro.vendor.build.security_patch=' "$VSRC/build.prop" | cut -d= -f2)"
    [ -n "$VREL" ] && /system/bin/resetprop ro.build.version.release "$VREL"
    [ -n "$VPATCH" ] && /system/bin/resetprop ro.build.version.security_patch "$VPATCH" && /system/bin/resetprop ro.vendor.build.security_patch "$VPATCH"
fi

[ "$VDLKM_MOUNTED" = "1" ] && (umount "$DSRC" 2>/dev/null || umount -l "$DSRC" 2>/dev/null || true)
[ "$VEND_MOUNTED" = "1" ] && (umount "$VSRC" 2>/dev/null || umount -l "$VSRC" 2>/dev/null || true)
rmdir "$DSRC" "$VSRC" 2>/dev/null || true

if [ -d "$VRAM/lib64" ]; then
    [ -f "$VRAM/lib64/libc++.so" ] && ln -sf "$VRAM/lib64/libc++.so" /tmp/mlib/libc++.so
    [ -f /system/lib64/libbinder.so ] && ln -sf /system/lib64/libbinder.so /tmp/mlib/libbinder.so
    [ -f /system/lib64/libbinder_ndk.so ] && ln -sf /system/lib64/libbinder_ndk.so /tmp/mlib/libbinder_ndk.so
    [ -f /system/lib64/libnativewindow.so ] && ln -sf /system/lib64/libnativewindow.so /tmp/mlib/libnativewindow.so
    [ -f /system/lib64/libnativewindow.so ] && ln -sf /system/lib64/libnativewindow.so /vendor/lib64/libnativewindow.so
    for f in "$VRAM"/lib64/*.so; do
        [ -f "$f" ] || continue
        b="$(basename "$f")"
        [ -e "/system/lib64/$b" ] || [ -e "/vendor/lib64/$b" ] || ln -sf "$f" "/vendor/lib64/$b"
    done
    for f in "$VRAM"/lib64/egl/*.so "$VRAM"/lib64/hw/*.so; do
        [ -e "$f" ] || continue
        rel="${f#$VRAM/lib64/}"
        [ -e "/vendor/lib64/$rel" ] || ln -sf "$f" "/vendor/lib64/$rel"
    done
fi

if [ -e /dev/block/by-name/metadata ]; then
    grep -q " /metadata " /proc/mounts || mount -t f2fs -o nodev,noatime,nosuid /dev/block/by-name/metadata /metadata 2>/dev/null || true
    if [ -d /metadata/vold/metadata_encryption ]; then
        mkdir -p /metadata/vold/metadata_encryption/default
        chmod 0700 /metadata/vold/metadata_encryption/default
        [ -e /metadata/vold/metadata_encryption/key ] && ln -sf /metadata/vold/metadata_encryption/key /metadata/vold/metadata_encryption/default/key
    fi
fi

[ -x "$VRAM/bin/hw/android.hardware.graphics.allocator@4.0-service" ] && start aera-allocator
[ -x "$VRAM/bin/hw/android.hardware.health-service.example" ] && start aera-health-service
[ -x "$VRAM/bin/hw/vendor.sprd.hardware.boot@1.2-service" ] && start aera-boot-hal

if [ -e /dev/trusty-ipc-dev0 ] && [ -x "$VRAM/bin/sprdstorageproxyd" ]; then
    start aera-sprd-rpmb
    start aera-sprd-ns
    start aera-sprd-prodnv
    start aera-sprd-teens
    sleep 1
    [ -x "$VRAM/bin/hw/vendor.sprd.hardware.trusty-service" ] && start aera-trusty-service
    sleep 1
    [ -x "$VRAM/bin/hw/android.hardware.security.keymint@2.0-unisoc.service.trusty" ] && start aera-keymint-unisoc
    [ -x "$VRAM/bin/hw/android.hardware.gatekeeper@1.0-service.trusty" ] && start aera-gatekeeper-unisoc
    sleep 1
    setprop crypto.ready 1
    restart keystore2 2>/dev/null || start keystore2 2>/dev/null || true
fi

echo "aera_vendor_hal_init: finished (VEND_MOUNTED=$VEND_MOUNTED VDEV=$VDEV)" > /dev/kmsg
exit 0
