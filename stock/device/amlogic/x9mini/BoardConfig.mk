DEVICE_PATH := device/amlogic/x9mini

# ---- Arsitektur (TERBUKTI dari getprop: armeabi-v7a, 4 core, S905W = Cortex-A53) ----
TARGET_ARCH := arm
TARGET_ARCH_VARIANT := armv7-a-neon
TARGET_CPU_ABI := armeabi-v7a
TARGET_CPU_ABI2 := armeabi
TARGET_CPU_VARIANT := cortex-a53
TARGET_CPU_SMP := true

# ---- Board (TERBUKTI: board A95X_R2, platform gxl, dtb id gxl_p212_1g) ----
TARGET_BOARD_PLATFORM := gxl
TARGET_BOOTLOADER_BOARD_NAME := p212
TARGET_NO_BOOTLOADER := true
TARGET_NO_RADIOIMAGE := true

# ---- Kernel: pakai kernel stock (diekstrak workflow dari stock/recovery.img) ----
# Image akhir DI-REPACK ke recovery stock (kernel/dtb/header asli), jadi nilai di bawah
# cuma biar build lolos.
TARGET_NO_KERNEL := false
TARGET_PREBUILT_KERNEL := $(DEVICE_PATH)/prebuilt/kernel
BOARD_KERNEL_PAGESIZE := 2048
BOARD_FLASH_BLOCK_SIZE := 131072

# ---- Ukuran partisi (TERBUKTI: recovery.img 32 MB, system.img 2147483648 byte) ----
BOARD_BOOTIMAGE_PARTITION_SIZE := 33554432
BOARD_RECOVERYIMAGE_PARTITION_SIZE := 33554432
BOARD_SYSTEMIMAGE_PARTITION_SIZE := 2147483648
BOARD_SYSTEMIMAGE_FILE_SYSTEM_TYPE := ext4
TARGET_USERIMAGES_USE_EXT4 := true
BOARD_HAS_LARGE_FILESYSTEM := true

# ---- Recovery / TWRP ----
TARGET_RECOVERY_FSTAB := $(DEVICE_PATH)/recovery.fstab
BOARD_HAS_NO_SELECT_BUTTON := true
RECOVERY_SDCARD_ON_DATA := true
BOARD_SUPPRESS_SECURE_ERASE := true
TW_DEVICE_VERSION := x9mini-ci

# ---- Layar (TERBUKTI: cmdline 1080p60hz). TV box: landscape, tanpa touchscreen ----
TARGET_SCREEN_WIDTH := 1920
TARGET_SCREEN_HEIGHT := 1080
TW_THEME := landscape_hdpi
# DUGAAN: format pixel. Kalau layar hitam / warna kebalik, ganti: BGRA_8888 / RGB_565 / ABGR_8888
TARGET_RECOVERY_PIXEL_FORMAT := "RGBX_8888"
TW_NO_SCREEN_BLANK := true
TW_NO_SCREEN_TIMEOUT := true

# ---- Fitur ----
TW_NO_USB_STORAGE := true
TW_INCLUDE_NTFS_3G := true
TW_EXCLUDE_SUPERSU := true
