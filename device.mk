#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

# Virtual A/B
$(call inherit-product, $(SRC_TARGET_DIR)/product/virtual_ab_ota.mk)

# fastbootd (recovery-as-boot)
PRODUCT_PACKAGES += \
    fastbootd \
    android.hardware.fastboot@1.1-impl-mock

# Recovery / first-stage fstab (recovery-as-boot: boot ramdisk is recovery/root)
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/rootdir/etc/fstab.mt6762:$(TARGET_COPY_OUT_RECOVERY)/root/first_stage_ramdisk/fstab.mt6762 \
    $(LOCAL_PATH)/rootdir/etc/fstab.mt6765:$(TARGET_COPY_OUT_RECOVERY)/root/first_stage_ramdisk/fstab.mt6765 \
    $(LOCAL_PATH)/rootdir/etc/init.recovery.mt6762.rc:$(TARGET_COPY_OUT_RECOVERY)/root/init.recovery.mt6762.rc \
    $(LOCAL_PATH)/rootdir/etc/init.recovery.mt6765.rc:$(TARGET_COPY_OUT_RECOVERY)/root/init.recovery.mt6765.rc

# HC600S barcode scanner / HC keyboard helper port
# - mtk-kpd.kl: Lineage Generic.kl + stock SCAN/PTT/SCAN_1/SCAN_2 key mappings
# - HCKeyboardHelper: stock preload com.hc.hckeyboardhelper (v2.3.5, code 53)
PRODUCT_PACKAGES += \
    HCKeyboardHelper \
    NfcNci

PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/rootdir/usr/keylayout/mtk-kpd.kl:$(TARGET_COPY_OUT_SYSTEM)/usr/keylayout/mtk-kpd.kl \
    $(LOCAL_PATH)/prebuilt/NlscanLibs/libNlscanHostDecodeJni.so:$(TARGET_COPY_OUT_PRODUCT)/lib64/libNlscanHostDecodeJni.so \
    $(LOCAL_PATH)/prebuilt/NlscanLibs/libNlscanCamera.so:$(TARGET_COPY_OUT_PRODUCT)/lib64/libNlscanCamera.so \
    $(LOCAL_PATH)/prebuilt/NlscanLibs/libNlscanCameraJava.so:$(TARGET_COPY_OUT_PRODUCT)/lib64/libNlscanCameraJava.so

# API levels
PRODUCT_SHIPPING_API_LEVEL := 30

# Product characteristics
PRODUCT_CHARACTERISTICS := tablet

# Dynamic partitions
PRODUCT_USE_DYNAMIC_PARTITIONS := true

# Soong namespaces
PRODUCT_SOONG_NAMESPACES += \
    $(LOCAL_PATH)
