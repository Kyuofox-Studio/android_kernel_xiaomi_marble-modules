load("@rules_pkg//pkg:install.bzl", "pkg_install")
load("@rules_pkg//pkg:mappings.bzl", "pkg_files", "strip_prefix")
load(":xiaomi_modules.bzl", "get_xiaomi_modules")
load(":xiaomi_modules_variant.bzl", "WAIPIO_VARIANTS")

def define_xiaomi_dist(config, package = None):
    for tv in WAIPIO_VARIANTS:
        modules = get_xiaomi_modules(tv, config)
        if package:
            modules = [m for m in modules if "/xiaomi/" + package + ":" in m]
        if not modules:
            continue
        pkg_files(
            name = tv + "_dist_files",
            srcs = modules,
            strip_prefix = strip_prefix.files_only(),
        )
        pkg_install(
            name = tv + "_dist",
            srcs = [":" + tv + "_dist_files"],
            destdir = "out/msm-kernel-{}/dist".format(tv.replace("_", "-")),
        )
