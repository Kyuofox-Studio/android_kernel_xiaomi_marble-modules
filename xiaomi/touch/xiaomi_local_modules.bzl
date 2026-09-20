load("//vendor/xiaomi/marble:configs/waipio_defconfig.bzl", "waipio_module_config")
load(":xiaomi_modules_dist.bzl", "define_xiaomi_dist")
load(":xiaomi_modules_define.bzl", "define_xiaomi_ddk_module")
load("//build/kernel/kleaf:kernel.bzl", "ddk_headers")

def define_xiaomi_local_modules():
    native.exports_files(["include/uapi/linux/xiaomi_touch.h"])

    ddk_headers(
        name = "headers",
        hdrs = ["xiaomi_touch.h", "include/uapi/linux/xiaomi_touch.h"],
        includes = [".", "include/uapi"],
    )

    define_xiaomi_ddk_module(
        name = "xiaomi_touch",
        srcs = ["xiaomi_touch.c"],
        deps = [":headers"],
        soc_deps = ["drivers/soc/qcom/panel_event_notifier"],
    )
    define_xiaomi_dist(waipio_module_config, package = "touch")
