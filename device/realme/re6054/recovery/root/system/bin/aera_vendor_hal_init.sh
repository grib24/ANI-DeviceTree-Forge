#!/system/bin/sh
echo "aera_vendor_hal_init: starting on slot $(getprop ro.boot.slot_suffix)" > /dev/kmsg
SLOT="$(getprop ro.boot.slot_suffix)"
[ -z "$SLOT" ] && SLOT="_a"

setprop sys.usb.config adb 2>/dev/null || true
stop recovery 2>/dev/null || true

for i in $(seq 1 40); do
    [ -e "/dev/block/mapper/vendor${SLOT}" ] || [ -e "/dev/block/by-name/vendor" ] && break
    if [ -x /system/bin/lptools ] && [ $((i % 3)) -eq 1 ]; then
        for part in vendor vendor_dlkm system system_ext odm; do
            /system/bin/lptools map "${part}${SLOT}" >/dev/null 2>&1 || true
        done
    fi
    sleep 0.2
done

find_part() {
    p="$1"
    for cand in "/dev/block/mapper/${p}${SLOT}" "/dev/block/by-name/${p}" "/dev/block/bootdevice/by-name/${p}" "/dev/block/mapper/${p}"; do
        [ -e "$cand" ] && echo "$cand" && return 0
    done
    return 1
}

VDEV="$(find_part vendor)"
DDEV="$(find_part vendor_dlkm)"
SDEV="$(find_part system)"
SEDEV="$(find_part system_ext)"
ODEV="$(find_part odm)"

VSRC="/tmp/vend_src"
DSRC="/tmp/vdlkm_src"
SSRC="/tmp/sys_src"
SESRC="/tmp/se_src"
OSRC="/tmp/odm_src"
VNDK33="/tmp/vndk33"

mkdir -p "$VSRC" "$DSRC" "$SSRC" "$SESRC" "$OSRC" "$VNDK33" \
    /tmp/ss /tmp/tee_ss /mnt/vendor/productinfo/sprd_ss \
    /vendor/firmware /vendor/etc/vintf/manifest /system_ext/etc/vintf/manifest /data/vendor/gpu

[ -n "$VDEV" ] && ! grep -q " $VSRC " /proc/mounts && mount -o ro "$VDEV" "$VSRC" 2>/dev/null || true
[ -n "$DDEV" ] && ! grep -q " $DSRC " /proc/mounts && mount -o ro "$DDEV" "$DSRC" 2>/dev/null || true
[ -n "$SDEV" ] && ! grep -q " $SSRC " /proc/mounts && mount -o ro "$SDEV" "$SSRC" 2>/dev/null || true
[ -n "$SEDEV" ] && ! grep -q " $SESRC " /proc/mounts && mount -o ro "$SEDEV" "$SESRC" 2>/dev/null || true
[ -n "$ODEV" ] && ! grep -q " $OSRC " /proc/mounts && mount -o ro "$ODEV" "$OSRC" 2>/dev/null || true

if [ -d "$OSRC/firmware" ] && [ -d /odm ]; then
    ! grep -q " /odm " /proc/mounts && mount --bind "$OSRC" /odm 2>/dev/null || true
fi

if [ -f "$SESRC/apex/com.android.vndk.v33.apex" ] && ! grep -q " $VNDK33 " /proc/mounts; then
    unzip -p "$SESRC/apex/com.android.vndk.v33.apex" apex_payload.img > /tmp/vndk33.img 2>/dev/null || true
    [ -s /tmp/vndk33.img ] && mount -o loop,ro /tmp/vndk33.img "$VNDK33" 2>/dev/null || true
fi

if [ -d "$VSRC/firmware" ]; then
    for f in "$VSRC"/firmware/mali_csffw*.bin "$VSRC"/firmware/*.elf; do
        [ -f "$f" ] || continue
        b="$(basename "$f")"
        [ -e "/vendor/firmware/$b" ] || cp -f "$f" "/vendor/firmware/$b" 2>/dev/null || true
    done
fi
if [ -d "$OSRC/firmware" ]; then
    for f in "$OSRC"/firmware/*.elf; do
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

rm -f /system/etc/vintf/manifest/android.hardware.boot-service.default.xml \
      /system/etc/vintf/manifest/vendor.sprd.hardware.boot-service.default.xml 2>/dev/null || true

[ -d "$OSRC/etc/vintf" ] && cp -rf "$OSRC"/etc/vintf/* /vendor/etc/vintf/ 2>/dev/null || true
[ -d "$VSRC/etc/vintf" ] && cp -rf "$VSRC"/etc/vintf/* /vendor/etc/vintf/ 2>/dev/null || true
[ -d "$SESRC/etc/vintf" ] && cp -rf "$SESRC"/etc/vintf/* /system_ext/etc/vintf/ 2>/dev/null || true
chmod 0755 /vendor/etc/vintf /vendor/etc/vintf/manifest /system_ext/etc/vintf /system_ext/etc/vintf/manifest 2>/dev/null || true
chmod 0644 /vendor/etc/vintf/*.xml /vendor/etc/vintf/manifest/*.xml /system_ext/etc/vintf/*.xml /system_ext/etc/vintf/manifest/*.xml 2>/dev/null || true

if [ -d "$VSRC/lib64" ]; then
    for f in "$VSRC"/lib64/*.so; do
        [ -f "$f" ] || continue
        b="$(basename "$f")"
        [ -e "/system/lib64/$b" ] || [ -e "/vendor/lib64/$b" ] || ln -sf "$f" "/vendor/lib64/$b"
    done
    mkdir -p /vendor/lib64/hw /vendor/lib64/egl
    for f in "$VSRC"/lib64/egl/*.so "$VSRC"/lib64/hw/*.so; do
        [ -f "$f" ] || continue
        rel="${f#$VSRC/lib64/}"
        [ -e "/vendor/lib64/$rel" ] || ln -sf "$f" "/vendor/lib64/$rel"
    done
fi

if [ -f "$VSRC/build.prop" ] && [ -x /system/bin/resetprop ]; then
    VREL="$(grep -m1 '^ro.vendor.build.version.release=' "$VSRC/build.prop" | cut -d= -f2)"
    VPATCH="$(grep -m1 '^ro.vendor.build.security_patch=' "$VSRC/build.prop" | cut -d= -f2)"
    [ -n "$VREL" ] && /system/bin/resetprop ro.build.version.release "$VREL"
    [ -n "$VPATCH" ] && /system/bin/resetprop ro.build.version.security_patch "$VPATCH" && /system/bin/resetprop ro.vendor.build.security_patch "$VPATCH"
fi

if [ -e /dev/block/by-name/metadata ]; then
    grep -q " /metadata " /proc/mounts || mount -t f2fs -o nodev,noatime,nosuid /dev/block/by-name/metadata /metadata 2>/dev/null || true
fi

chmod 0777 /mnt/vendor /mnt/vendor/productinfo /mnt/vendor/productinfo/sprd_ss /tmp/ss /tmp/tee_ss 2>/dev/null || true
chmod 0666 /dev/trusty-ipc-dev0 /dev/mmcblk0rpmb /dev/hwbinder 2>/dev/null || true

setprop ctl.restart servicemanager 2>/dev/null || true
setprop ctl.restart hwservicemanager 2>/dev/null || true
sleep 0.2

[ -x "$VSRC/bin/hw/android.hardware.graphics.allocator@4.0-service" ] && start aera-allocator
chmod 0666 /dev/input/event* 2>/dev/null || true
[ -x "$VSRC/bin/hw/vendor.sprd.hardware.vibrator-service" ] && start aera-vibrator

if [ -e /dev/trusty-ipc-dev0 ] && [ -x "$VSRC/bin/sprdstorageproxyd" ]; then
    [ -x "$VSRC/bin/tsupplicant" ] && start aera-tsupplicant
    sleep 0.3
    start aera-sprd-rpmb
    start aera-sprd-ns
    start aera-sprd-prodnv
    start aera-sprd-teens
    sleep 0.3
    [ -x "$VSRC/bin/hw/vendor.sprd.hardware.trusty-service" ] && start aera-trusty-service
    sleep 0.2
    [ -x "$VSRC/bin/hw/android.hardware.security.keymint@2.0-unisoc.service.trusty" ] && start aera-keymint-unisoc
    [ -x "$VSRC/bin/hw/android.hardware.gatekeeper@1.0-service.trusty" ] && start aera-gatekeeper-unisoc
    sleep 0.2
    [ -x /system/bin/android.hardware.gatekeeper-service.aera ] && start aera-gatekeeper-bridge
    sleep 0.2
    setprop crypto.ready 1
    setprop sys.boot_completed 1
    setprop ctl.restart keystore2 2>/dev/null || start keystore2 2>/dev/null || true
    sleep 0.2
fi

start recovery 2>/dev/null || true

for i in $(seq 1 50); do
    if [ -f /data/misc/keystore/persistent.sqlite ]; then
        cp -f /data/misc/keystore/persistent.sqlite /tmp/misc/keystore/persistent.sqlite 2>/dev/null || true
        chown 1017:1017 /tmp/misc/keystore/persistent.sqlite 2>/dev/null || true
        chmod 0600 /tmp/misc/keystore/persistent.sqlite 2>/dev/null || true
        echo "aera_vendor_hal_init: copied /data/misc/keystore/persistent.sqlite, restarting keystore2" > /dev/kmsg
        setprop ctl.restart keystore2 2>/dev/null || true
        break
    fi
    sleep 0.2
done

sleep 1.5
[ "$(getprop sys.usb.config)" != "adb" ] && setprop sys.usb.config adb 2>/dev/null || true

echo "aera_vendor_hal_init: finished (VDEV=$VDEV SDEV=$SDEV SEDEV=$SEDEV)" > /dev/kmsg
exit 0
