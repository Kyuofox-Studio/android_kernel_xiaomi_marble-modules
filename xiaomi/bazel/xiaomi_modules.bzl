load(":repo_paths.bzl", "modules_label")

def get_xiaomi_modules(tv, config):
    return [
        modules_label("xiaomi/{}:{}_{}".format(package, tv, module))
        for option, package, module in [
            ("CONFIG_MI_HARDWARE_ID", "hwid", "hwid"),
            ("CONFIG_TOUCHSCREEN_XIAOMI_TOUCHFEATURE", "touch", "xiaomi_touch"),
            ("CONFIG_SND_SOC_AW882XX", "audio", "aw882xx_dlkm"),
        ]
        if config.get(option) in ["m", "y"]
    ]
