load("@bazel_skylib//rules:write_file.bzl", "write_file")

common_configs = [
	"CONFIG_SPECTRA_ISP=y",
	"CONFIG_SPECTRA_ICP=y",
	"CONFIG_SPECTRA_SENSOR=y",
]

dependency_config = [
	"CONFIG_INTERCONNECT_QCOM=y",
]

project_configs = {
    # Project-specific configs
    "no_project": [],
    "marble": dependency_config + [
        "CONFIG_SPECTRA_JPEG=y",
        "CONFIG_SPECTRA_CUSTOM=y",
        "CONFIG_MSM_MMRM=y",
    ],
    "pineapple": dependency_config,
    "sun": dependency_config + [
       "CONFIG_SPECTRA_SECURE_DYN_PORT_CFG=y",
    ],
    "lahaina": [],
    "canoe": [],
    "parrot": [
	"CONFIG_SPECTRA_TFE=y",
	"CONFIG_SPECTRA_CRE=y",
    ],
    "taro": [
        "CONFIG_SPECTRA_JPEG=y",
        "CONFIG_SPECTRA_CUSTOM=y",
    ],
}

"""
Return a label which defines a project-specific defconfig snippet to be
applied on top of the platform defconfig.
"""

def get_project_defconfig(target, variant):
    rule_name = "{}_{}_project_defconfig".format(target, variant)

    project = target.split("-")[0]
    if project == "waipio":
        project = "taro"

    write_file(
        name = rule_name,
        out = "{}.generated".format(rule_name),
        content = common_configs + project_configs.get(project, project_configs["no_project"]) + [""],
    )

    return rule_name
