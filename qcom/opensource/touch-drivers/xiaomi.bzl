load(":repo_paths.bzl", "modules_label", "soc_label")
load("//vendor/xiaomi/marble:configs/waipio_defconfig.bzl", "waipio_module_config")
load("//build/kernel/kleaf:kernel.bzl", "ddk_headers", "ddk_module")

def define_xiaomi_touch():
    ddk_headers(
        name = "xiaomi_touch_headers",
        hdrs = native.glob(["goodix_berlin_driver/*.h"]),
    )
    touchfeature = waipio_module_config.get("CONFIG_TOUCHSCREEN_XIAOMI_TOUCHFEATURE") == "m"
    qts = waipio_module_config.get("CONFIG_QTS_ENABLE") in ["y", "m"]
    for variant in ["perf", "consolidate"]:
        tv = "waipio_{}".format(variant)
        deps = [
            ":xiaomi_touch_headers",
            soc_label("all_headers"),
            soc_label("{}/drivers/soc/qcom/panel_event_notifier").format(tv),
        ]
        ddk_module(
            name = "{}_goodix_core".format(tv),
            out = "goodix_core.ko",
            kernel_build = soc_label("{}_base_kernel").format(tv),
            srcs = native.glob(
                ["goodix_berlin_driver/*.c"],
                exclude = ["goodix_berlin_driver/goodix_ts_tools.c"],
            ),
            deps = deps + [":qts_headers"] + (
                [":{}_qts".format(tv)] if qts else []
            ) + ([modules_label("xiaomi/touch:{}_xiaomi_touch".format(tv)), modules_label("xiaomi/touch:headers")] if touchfeature else []),
            copts = ["-DGOODIX_SUSPEND_GESTURE_ENABLE", "-DGOODIX_NO_TOOLS"] + (
                [] if qts else ["-DGOODIX_NO_QTS"]
            ) + (["-DCONFIG_TOUCHSCREEN_XIAOMI_TOUCHFEATURE_MODULE=1"] if touchfeature else []),
        )
