#
# Copyright (C) 2026 The Android Open Source Project
# Copyright (C) 2026 SebaUbuntu's TWRP device tree generator
#
# SPDX-License-Identifier: Apache-2.0
#

export OF_MAINTAINER=ArticPolarDEV
export FOX_AB_DEVICE=1
export FOX_VANILLA_BUILD=1
export FOX_DELETE_AROMAFM=1
export FOX_ENABLE_APP_MANAGER=0
export FOX_USE_BASH_SHELL=0
export FOX_USE_ZIP_BINARY=0
export FOX_USE_NANO_EDITOR=0
export FOX_USE_TAR_BINARY=0
export FOX_USE_XZ_UTILS=0
export FOX_USE_LZMA_COMPRESSION=0
export FOX_VIRTUAL_AB_DEVICE=1
export FOX_REMOVE_BASH=1
export FOX_REMOVE_ZIP=1
export FOX_REMOVE_AAPT=1
export FOX_DELETE_MAGISK_ADDON=1

export OF_DISABLE_EXTRA_ZIP_TOOLS=1
export FOX_USE_SED_BINARY=0
export FOX_USE_GREP_BINARY=0
export FOX_USE_ZSTD_BINARY=0
export OF_CLASSIC_HOLO_THEME=0
export OF_DISABLE_MIUI_SPECIFIC_FEATURES=1
export OF_NO_ADDITIONAL_MIUI_PROPS_CHECK=1
export OF_NO_MIUI_PATCH_WARNING=1

add_lunch_combo omni_ML_SO0V_M8_4G-user
add_lunch_combo omni_ML_SO0V_M8_4G-userdebug
add_lunch_combo omni_ML_SO0V_M8_4G-eng
