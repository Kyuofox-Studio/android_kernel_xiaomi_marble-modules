load(":repo_paths.bzl", "soc_label")
load("//build/kernel/kleaf:kernel.bzl", "ddk_headers", "ddk_module")
load(":xiaomi_modules_variant.bzl", "WAIPIO_VARIANTS")

def define_xiaomi_ddk_module(name, srcs, deps, soc_deps = [], **kwargs):
    for tv in WAIPIO_VARIANTS:
        ddk_module(
            name = tv + "_" + name,
            out = name + ".ko",
            kernel_build = soc_label(tv + "_base_kernel"),
            srcs = srcs,
            deps = deps + [soc_label("all_headers")] + [soc_label(tv + "/" + dep) for dep in soc_deps],
            **kwargs
        )

# These extensions use private symbols in the parent camera or DRM module.
def define_xiaomi_extension(directory):
    native.filegroup(
        name = "sources",
        srcs = native.glob([directory + "/*.c"], allow_empty = False),
    )
    ddk_headers(
        name = "headers",
        hdrs = native.glob([directory + "/*.h"], allow_empty = False),
        includes = [directory],
    )
