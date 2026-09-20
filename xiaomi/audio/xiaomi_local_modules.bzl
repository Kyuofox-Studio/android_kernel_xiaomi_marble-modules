load("//vendor/xiaomi/marble:configs/waipio_defconfig.bzl", "waipio_module_config")
load(":xiaomi_modules_dist.bzl", "define_xiaomi_dist")
load(":xiaomi_modules_define.bzl", "define_xiaomi_ddk_module")
load(":repo_paths.bzl", "modules_label")

def define_xiaomi_local_modules():
    define_xiaomi_ddk_module(
        name = "aw882xx_dlkm",
        srcs = native.glob(["aw882xx/src/*.c", "aw882xx/inc/*.h"]),
        includes = ["aw882xx/inc"],
        copts = ["-DCONFIG_SND_SOC_AW882XX"],
        deps = [modules_label("qcom/opensource/audio-kernel:audio_headers")],
    )
    define_xiaomi_dist(waipio_module_config, package = "audio")
