load(":repo_paths.bzl", "soc_label")
# TODO
# Add ddk module definition for frpc-trusted driver

load(
    "//build/kernel/kleaf:kernel.bzl",
    "ddk_headers",
    "ddk_module",
    "kernel_module",
    "kernel_modules_install",
)
load("@rules_pkg//pkg:install.bzl", "pkg_install")
load("@rules_pkg//pkg:mappings.bzl", "pkg_files", "strip_prefix")

def define_modules(target, variant, load_cdsp):
    kernel_build_variant = "{}_{}".format(target, variant)

    data = [
        ":{}_frpc-adsprpc".format(kernel_build_variant),]
    if load_cdsp == "yes":
        data += [
        ":{}_cdsp-loader".format(kernel_build_variant),
        ]

    kernel_build = soc_label("{}_base_kernel").format(kernel_build_variant)
    ddk_deps = [
            soc_label("all_headers"),
            soc_label("{}/drivers/firmware/qcom/qcom-scm").format(kernel_build_variant),
            soc_label("{}/drivers/soc/qcom/mem_buf/mem_buf_dev").format(kernel_build_variant),
            soc_label("{}/drivers/soc/qcom/pdr_interface").format(kernel_build_variant),
        ]

    # Path to dsp folder from soc-repo/include/trace directory
    trace_include_path = "../../../{}/dsp".format(native.package_name())

    ddk_module(
        name = "{}_frpc-adsprpc".format(kernel_build_variant),
        kernel_build = kernel_build,
        deps = ddk_deps,
        srcs = [
            "dsp/fastrpc.c",
            "dsp/fastrpc_rpmsg.c",
            "dsp/fastrpc_shared.h",
            "dsp/fastrpc_trace.h"
        ],
        local_defines = ["DSP_TRACE_INCLUDE_PATH={}".format(trace_include_path)],
        out = "frpc-adsprpc.ko",
        hdrs = [
            "include/uapi/misc/fastrpc.h",
            "include/linux/fastrpc.h"
        ],
        includes = [
            "include/linux",
            "include/uapi",
        ],
    )

    if load_cdsp == "yes":
        ddk_module(
             name = "{}_cdsp-loader".format(kernel_build_variant),
             kernel_build = "//msm-kernel:{}".format(kernel_build_variant),
             deps = ["//msm-kernel:all_headers"],
             srcs = ["dsp/cdsp-loader.c"],
             out = "cdsp-loader.ko",
        )

    pkg_files(
        name = "{}_dsp-kernel_dist_files".format(kernel_build_variant),
        srcs = data,
        visibility = ["//visibility:private"],
        strip_prefix = strip_prefix.files_only(),
    )

    pkg_install(
        name = "{}_dsp-kernel_dist".format(kernel_build_variant),
        srcs = [":{}_dsp-kernel_dist_files".format(kernel_build_variant)],
        destdir = "out/target/product/{}/dlkm/lib/modules/".format(target),
    )
