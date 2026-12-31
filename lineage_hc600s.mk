#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

# Inherit from those products. Most specific first.
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base_telephony.mk)

# Inherit from HC600S device
$(call inherit-product, device/hc/hc600s/device.mk)

# Inherit some common Lineage stuff.
$(call inherit-product, vendor/lineage/config/common_full_phone.mk)

PRODUCT_DEVICE := hc600s
PRODUCT_NAME := lineage_hc600s
PRODUCT_BRAND := HC600S
PRODUCT_MODEL := HC600S
PRODUCT_MANUFACTURER := HC600S
