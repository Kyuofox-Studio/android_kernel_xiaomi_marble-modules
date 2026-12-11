load(":repo_paths.bzl", "soc_label")
# TODO
# Add ddk module definition for frpc-trusted driver
load("//build/bazel_common_rules/dist:dist.bzl", "copy_to_dist_dir")

load(
    "//build/kernel/kleaf:kernel.bzl",
    "ddk_headers",
    "ddk_module",
    "kernel_module",
    "kernel_modules_install",
)

def define_modules(target, variant, load_cdsp, legacy_abi = False):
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

    source_dir = "legacy/dsp" if legacy_abi else "dsp"
    header_dir = "legacy/include" if legacy_abi else "include"
    trace_include_path = "../../../{}/{}".format(native.package_name(), source_dir)
    if legacy_abi:
        ddk_deps += select({
            "//build/kernel/kleaf:socrepo_true": [
                "//soc-repo:{}/drivers/iommu/msm_dma_iommu_mapping".format(kernel_build_variant),
                "//soc-repo:{}/drivers/remoteproc/rproc_qcom_common".format(kernel_build_variant),
                "//soc-repo:{}/drivers/soc/qcom/minidump".format(kernel_build_variant),
                "//soc-repo:{}/drivers/soc/qcom/qcom_ramdump".format(kernel_build_variant),
                "//soc-repo:{}/drivers/soc/qcom/secure_buffer".format(kernel_build_variant),
                "//soc-repo:{}/drivers/soc/qcom/socinfo".format(kernel_build_variant),
                "//soc-repo:{}/kernel/trace/qcom_ipc_logging".format(kernel_build_variant),
            ],
            "//build/kernel/kleaf:socrepo_false": [],
        })

    ddk_module(
        name = "{}_frpc-adsprpc".format(kernel_build_variant),
        kernel_build = kernel_build,
        deps = ddk_deps,
        srcs = [
            "legacy/dsp/adsprpc.c",
            "legacy/dsp/adsprpc_compat.c",
            "legacy/dsp/adsprpc_compat.h",
            "legacy/dsp/adsprpc_rpmsg.c",
            "legacy/dsp/adsprpc_shared.h",
            "legacy/dsp/fastrpc_trace.h",
        ] if legacy_abi else [
            "dsp/fastrpc.c",
            "dsp/fastrpc_rpmsg.c",
            "dsp/fastrpc_shared.h",
            "dsp/fastrpc_trace.h",
        ],
        local_defines = ["DSP_TRACE_INCLUDE_PATH={}".format(trace_include_path)],
        out = "frpc-adsprpc.ko",
        hdrs = [
            header_dir + ("/uapi/fastrpc_shared.h" if legacy_abi else "/uapi/misc/fastrpc.h"),
            header_dir + "/linux/fastrpc.h",
        ],
        includes = [
            header_dir + "/linux",
            header_dir + "/uapi",
        ],
    )

    if load_cdsp == "yes":
        ddk_module(
             name = "{}_cdsp-loader".format(kernel_build_variant),
             kernel_build = kernel_build,
             deps = select({
                 "//build/kernel/kleaf:socrepo_true": ["//soc-repo:all_headers"],
                 "//build/kernel/kleaf:socrepo_false": ["//msm-kernel:all_headers"],
             }),
             srcs = ["dsp/cdsp-loader.c"],
             out = "cdsp-loader.ko",
        )

    copy_to_dist_dir(
        name = "{}_dsp-kernel_dist".format(kernel_build_variant),
        data = data,
        dist_dir = "out/target/product/{}/dlkm/lib/modules/".format(target),
        flat = True,
        wipe_dist_dir = False,
        allow_duplicate_filenames = False,
        mode_overrides = {"**/*": "644"},
    )
