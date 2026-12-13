load(":repo_paths.bzl", "modules_label")

def get_xiaomi_modules(tv, config):
    return [
        modules_label("xiaomi/{}:{}_{}".format(package, tv, module))
        for option, package, module in [
        ]
        if config.get(option) in ["m", "y"]
    ]
