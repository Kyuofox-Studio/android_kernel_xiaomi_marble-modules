load("//build/kernel/kleaf:kernel.bzl", "ddk_headers", "ddk_module", "kernel_module_group")

def define_marble_touch():
    ddk_headers(
        name = "marble_touch_headers",
        hdrs = native.glob(["marble/**/*.h"]),
        includes = ["marble/include/uapi"],
    )
    for variant in ["perf", "consolidate"]:
        tv = "marble_{}".format(variant)
        deps = [
            ":marble_touch_headers",
            "//soc-repo:all_headers",
            "//soc-repo:{}/drivers/soc/qcom/panel_event_notifier".format(tv),
        ]
        ddk_module(
            name = "{}_xiaomi_touch".format(tv),
            out = "xiaomi_touch.ko",
            kernel_build = "//soc-repo:{}_base_kernel".format(tv),
            srcs = ["marble/xiaomi/xiaomi_touch.c"],
            deps = deps,
        )
        ddk_module(
            name = "{}_goodix_core".format(tv),
            out = "goodix_core.ko",
            kernel_build = "//soc-repo:{}_base_kernel".format(tv),
            srcs = native.glob(
                ["marble/goodix_berlin_driver/*.c"],
                exclude = ["marble/goodix_berlin_driver/goodix_ts_tools.c"],
            ),
            deps = deps + [":{}_xiaomi_touch".format(tv)],
        )
        kernel_module_group(
            name = "{}_marble_touch".format(tv),
            srcs = [":{}_xiaomi_touch".format(tv), ":{}_goodix_core".format(tv)],
        )
