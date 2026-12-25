#!/system/bin/sh
# Unisoc ums9230 (eMMC) RAM-staged RO-/vendor GPU & Trusty FBE HAL bringup

SLOT="$(getprop ro.boot.slot_suffix)"
[ -z "$SLOT" ] && SLOT="_a"

if [ -x /system/bin/lptools ]; then
    [ -e "/dev/block/mapper/vendor${SLOT}" ] || /system/bin/lptools map "vendor${SLOT}" >/dev/null 2>&1 || true
    [ -e "/dev/block/mapper/vendor_dlkm${SLOT}" ] || /system/bin/lptools map "vendor_dlkm${SLOT}" >/dev/null 2>&1 || true
fi

VSRC="/tmp/vend_src"
DSRC="/tmp/vdlkm_src"
VRAM="/tmp/vend"

mkdir -p "$VSRC" "$DSRC" "$VRAM/bin/hw" "$VRAM/lib64/egl" "$VRAM/lib64/hw" \
    /tmp/mlib /tmp/ss /tmp/prodnv_ss /mnt/vendor/persist /mnt/vendor/productinfo \
    /vendor/bin/hw /vendor/lib64/egl /vendor/lib64/hw /vendor/firmware /vendor/etc/vintf/manifest /data/vendor/gpu

VEND_MOUNTED=0
VDLKM_MOUNTED=0
if [ -e "/dev/block/mapper/vendor${SLOT}" ] && ! grep -q " $VSRC " /proc/mounts; then
    mount -o ro "/dev/block/mapper/vendor${SLOT}" "$VSRC" 2>/dev/null && VEND_MOUNTED=1
fi
if [ -e "/dev/block/mapper/vendor_dlkm${SLOT}" ] && ! grep -q " $DSRC " /proc/mounts; then
    mount -o ro "/dev/block/mapper/vendor_dlkm${SLOT}" "$DSRC" 2>/dev/null && VDLKM_MOUNTED=1
fi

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
            if [ -f "$p" ]; then
                insmod "$p" 2>/dev/null || true
                break
            fi
        done
    done
fi

if [ -f "$VSRC/bin/sprdstorageproxyd" ]; then
    cp -f "$VSRC/bin/sprdstorageproxyd" "$VRAM/bin/sprdstorageproxyd" 2>/dev/null || true
    chmod 0755 "$VRAM/bin/sprdstorageproxyd" 2>/dev/null || true
fi

if [ -d "$VSRC/bin/hw" ]; then
    for hbin in \
        android.hardware.graphics.allocator-V2-service \
        android.hardware.security.keymint@2.0-unisoc.service.trusty \
        android.hardware.gatekeeper@1.0-service.trusty; do
        if [ -f "$VSRC/bin/hw/$hbin" ]; then
            cp -f "$VSRC/bin/hw/$hbin" "$VRAM/bin/hw/$hbin" 2>/dev/null || true
            chmod 0755 "$VRAM/bin/hw/$hbin" 2>/dev/null || true
        fi
    done
    for abin in "$VSRC"/bin/hw/*graphics.allocator* "$VSRC"/bin/hw/*display.allocator*; do
        [ -f "$abin" ] || continue
        abn="$(basename "$abin")"
        if [ ! -f "$VRAM/bin/hw/$abn" ]; then
            cp -f "$abin" "$VRAM/bin/hw/$abn" 2>/dev/null || true
            chmod 0755 "$VRAM/bin/hw/$abn" 2>/dev/null || true
        fi
    done
fi

for xml in \
    android.hardware.security.keymint@2.0-unisoc.service.trusty.xml \
    android.hardware.gatekeeper@1.0-service.trusty.xml; do
    if [ -f "$VSRC/etc/vintf/manifest/$xml" ]; then
        cp -f "$VSRC/etc/vintf/manifest/$xml" "/vendor/etc/vintf/manifest/$xml" 2>/dev/null || true
    fi
done

if [ -d "$VSRC/lib64" ]; then
    for f in "$VSRC"/lib64/*.so "$VSRC"/lib64/egl/*.so; do
        [ -f "$f" ] || continue
        rel="${f#$VSRC/lib64/}"
        cp -f "$f" "$VRAM/lib64/$rel" 2>/dev/null || true
    done
    for f in "$VSRC"/lib64/hw/*mapper*.so "$VSRC"/lib64/hw/*gralloc*.so "$VSRC"/lib64/hw/*allocator*.so "$VSRC"/lib64/hw/*gatekeeper*.so; do
        [ -f "$f" ] || continue
        cp -f "$f" "$VRAM/lib64/hw/$(basename "$f")" 2>/dev/null || true
    done
fi

if [ -f "$VSRC/build.prop" ] && [ -x /sbin/resetprop ]; then
    VREL="$(grep -m1 '^ro.vendor.build.version.release=' "$VSRC/build.prop" | cut -d= -f2)"
    VPATCH="$(grep -m1 '^ro.vendor.build.security_patch=' "$VSRC/build.prop" | cut -d= -f2)"
    [ -n "$VREL" ] && /sbin/resetprop ro.build.version.release "$VREL"
    if [ -n "$VPATCH" ]; then
        /sbin/resetprop ro.build.version.security_patch "$VPATCH"
        /sbin/resetprop ro.vendor.build.security_patch "$VPATCH"
    fi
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
    if [ ! -e "$VRAM/lib64/egl/libEGL_adreno.so" ] && [ -f "$VRAM/lib64/egl/libGLES_mali.so" ]; then
        ln -sf "$VRAM/lib64/egl/libGLES_mali.so" "$VRAM/lib64/egl/libEGL_adreno.so"
        [ -e "$VRAM/lib64/egl/libGLESv2_adreno.so" ] || ln -sf "$VRAM/lib64/egl/libGLES_mali.so" "$VRAM/lib64/egl/libGLESv2_adreno.so"
    fi
    for f in "$VRAM"/lib64/egl/*.so "$VRAM"/lib64/hw/*.so; do
        [ -e "$f" ] || continue
        rel="${f#$VRAM/lib64/}"
        [ -e "/vendor/lib64/$rel" ] || ln -sf "$f" "/vendor/lib64/$rel"
    done
fi

[ -x "$VRAM/bin/hw/android.hardware.graphics.allocator-V2-service" ] && start aera-allocator

if [ -e /dev/trusty-ipc-dev0 ] && [ -x "$VRAM/bin/sprdstorageproxyd" ]; then
    start aera-sprd-rpmb
    start aera-sprd-ns
    start aera-sprd-prodnv
    sleep 1
    [ -x "$VRAM/bin/hw/android.hardware.security.keymint@2.0-unisoc.service.trusty" ] && start aera-keymint-unisoc
    [ -x "$VRAM/bin/hw/android.hardware.gatekeeper@1.0-service.trusty" ] && start aera-gatekeeper-unisoc
    sleep 1
    restart keystore2 2>/dev/null || start keystore2 2>/dev/null || true
fi

exit 0
