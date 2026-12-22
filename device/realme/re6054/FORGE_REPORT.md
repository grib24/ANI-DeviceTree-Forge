# ANI-DeviceTree-Forge — Recovery Tree Report (`realme/re6054`)

| Property | Value |
| :--- | :--- |
| **Device** | realme RMX3930 (`re6054`) |
| **Vendor / Platform** | `realme` / `ums9230` |
| **Android / API** | Android 16 (SDK 36, Shipping API 34) |
| **Kernel** | `5.15.189-android13-8-00013-gaa2747a3794a-ab14413887` (GKI) |
| **Partition Layout** | Virtual A/B / Dynamic (`super`) |
| **Recovery Flavor** | `aera` (`twrp_re6054`) |
| **Build Target** | `vendorbootimage` |
| **Display** | `720x1600` (`portrait_hdpi`) |
| **Generator Engine** | `ANI Built-in Skeleton + Live Patcher` |
| **Bundled GKI `.ko` Modules** | `47` |

## Safety & Testing Instructions

> **ALWAYS test with `fastboot boot` before permanently flashing!**

```bash
# 1. Boot temporarily without modifying any partition (safe!)
fastboot boot vendorboot.img
```

- **Target Scope:** Boot + Touch + ADB + USB-OTG/SD + Flashing.
- **FBE `/data` Decryption:** Stock `fileencryption=` flags were preserved as comments inside `recovery/root/system/etc/recovery.fstab`. Adding full Android 13–16+ Keymint/Gatekeeper FBE decryption requires matching vendor crypto HAL blobs and is intentionally left as an optional manual post-bringup step so the recovery boots reliably first.
- **GKI `vendor_boot` Caution:** On Android 12–16+ devices where recovery lives inside `vendor_boot`, **never** flash an untested image directly over `vendor_boot_a`/`vendor_boot_b` without keeping a backup of your stock `vendor_boot.img` (already saved inside your ANI dump!).

## Bundled Kernel Modules (`recovery/root/vendor/lib/modules/`)

- `apsys-dvfs.ko`
- `cfg80211.ko`
- `core.ko`
- `extcon-usb-gpio.ko`
- `hardware_info.ko`
- `hardware_info_lux.ko`
- `kernel_fb.ko`
- `kts_sync.ko`
- `lcd_bias_adjust.ko`
- `musb_hdrc.ko`
- `phy-sprd-commonphy.ko`
- `pinctrl-sprd.ko`
- `spi-sprd.ko`
- `sprd-bc1p2.ko`
- `sprd_pmic_refout.ko`
- `sprd_pmic_syscon.ko`
- `sprd_pmic_wdt.ko`
- `sprd_tcpm.ko`
- `sprd_typec_displayport.ko`
- `sprd_usbpinmux.ko`
- `trusty.ko`
- `trusty-ipc.ko`
- `trusty-tui.ko`
- `unisoc-iommu.ko`
- `unisoc_mm_reclaim.ko`
- `gpio.ko`
- `pinctrl.ko`
- `omnivision_tcm-modules.ko`
- `pinctrl-sprd-qogirl6.ko`
- `phy-sprd-qogirl6.ko`
- `sc27xx_typec.ko`
- `unisoc_wcn_bsp.ko`
- `focaltech_ft8725_spi_ts.ko`
- `focaltech_ft8756_spi_ts.ko`
- `novatek_nt36528_spi_ts.ko`
- `nvt_nt36xxx_spi_ts.ko`
- `sprd-gsp.ko`
- `focaltech_touch-modules.ko`
- `himax_mmi-modules.ko`
- `ilitek_9883c-modules.ko`
- `jadard_touch-modules.ko`
- `omnivision_tcm_v2-modules.ko`
- `oplus_chg.ko`
- `sprd_wlan_combo.ko`
- `sprd-drm.ko`
- `musb_sprd.ko`
- `sy65153_wireless_charger.ko`
