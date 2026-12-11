load(":securemsm_kernel.bzl", "define_target_variant_modules")

def define_marble():
    for variant in ["perf", "consolidate"]:
        define_target_variant_modules(
            target = "marble",
            variant = variant,
            modules = [
                "qseecom_dlkm",
                "smcinvoke_dlkm",
                "qce50_dlkm",
                "qcedev-mod_dlkm",
            ],
            # Omitting CONFIG_QCOM_SI_CORE selects the SCM compatibility sources.
            extra_options = [
                "CONFIG_QCOM_SMCINVOKE",
                "CONFIG_QSEECOM",
                "CONFIG_MARBLE_LEGACY_SECUREMSM",
            ],
        )
