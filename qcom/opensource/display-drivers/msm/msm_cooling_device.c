// SPDX-License-Identifier: GPL-2.0-only
/*
 * Copyright (c) 2020-2021 The Linux Foundation. All rights reserved.
 */
#include <linux/err.h>
#include <linux/math.h>
#include <linux/of.h>
#include <linux/slab.h>
#include "msm_cooling_device.h"

#define BRIGHTNESS_CDEV_MAX 255
#define LEGACY_BRIGHTNESS_CDEV_MAX 200

static int sde_cdev_get_max_brightness(struct thermal_cooling_device *cdev,
					unsigned long *state)
{
	struct sde_cdev *disp_cdev = (struct sde_cdev *)cdev->devdata;

	if (disp_cdev->legacy_backlight_cooling)
		*state = LEGACY_BRIGHTNESS_CDEV_MAX;
	else
		*state = disp_cdev->bd->props.max_brightness / disp_cdev->cdev_sf;

	return 0;
}

static int sde_cdev_get_cur_brightness(struct thermal_cooling_device *cdev,
					unsigned long *state)
{
	struct sde_cdev *disp_cdev = (struct sde_cdev *)cdev->devdata;

	if (disp_cdev->legacy_backlight_cooling)
		*state = disp_cdev->thermal_state;
	else
		*state = (disp_cdev->bd->props.max_brightness -
			  disp_cdev->thermal_state) / disp_cdev->cdev_sf;

	return 0;
}

static int sde_cdev_set_cur_brightness(struct thermal_cooling_device *cdev,
					unsigned long state)
{
	struct sde_cdev *disp_cdev = (struct sde_cdev *)cdev->devdata;
	unsigned long max_brightness = disp_cdev->bd->props.max_brightness;
	unsigned long brightness_lvl, thermal_state;

	if (disp_cdev->legacy_backlight_cooling) {
		if (!state || state > LEGACY_BRIGHTNESS_CDEV_MAX)
			return -EINVAL;
		brightness_lvl = mult_frac(max_brightness, state,
					   LEGACY_BRIGHTNESS_CDEV_MAX);
		thermal_state = state;
	} else {
		if (state > max_brightness / disp_cdev->cdev_sf)
			return -EINVAL;
		brightness_lvl = max_brightness - state * disp_cdev->cdev_sf;
		thermal_state = brightness_lvl;
	}
	if (thermal_state == disp_cdev->thermal_state)
		return 0;
	disp_cdev->thermal_state = thermal_state;
	blocking_notifier_call_chain(&disp_cdev->notifier_head,
					brightness_lvl, (void *)disp_cdev->bd);

	return 0;
}

static struct thermal_cooling_device_ops sde_cdev_ops = {
	.get_max_state = sde_cdev_get_max_brightness,
	.get_cur_state = sde_cdev_get_cur_brightness,
	.set_cur_state = sde_cdev_set_cur_brightness,
};

struct sde_cdev *backlight_cdev_register(struct device *dev,
					struct backlight_device *bd,
					struct notifier_block *n)
{
	struct sde_cdev *disp_cdev = NULL;

	if (!dev || !bd || !n)
		return ERR_PTR(-EINVAL);
	if (!of_find_property(dev->of_node, "#cooling-cells", NULL))
		return ERR_PTR(-ENODEV);

	disp_cdev = devm_kzalloc(dev, sizeof(*disp_cdev), GFP_KERNEL);
	if (!disp_cdev)
		return ERR_PTR(-ENOMEM);
	disp_cdev->bd = bd;
	disp_cdev->legacy_backlight_cooling =
		of_property_read_bool(dev->of_node, "xiaomi,legacy-backlight-cooling");
	disp_cdev->thermal_state = disp_cdev->legacy_backlight_cooling ?
		LEGACY_BRIGHTNESS_CDEV_MAX : bd->props.max_brightness;

	if (bd->props.max_brightness > BRIGHTNESS_CDEV_MAX)
		disp_cdev->cdev_sf = (bd->props.max_brightness /
						BRIGHTNESS_CDEV_MAX);
	else
		disp_cdev->cdev_sf = 1;

	BLOCKING_INIT_NOTIFIER_HEAD(&disp_cdev->notifier_head);
	blocking_notifier_chain_register(&disp_cdev->notifier_head, n);

	disp_cdev->cdev = thermal_of_cooling_device_register(dev->of_node,
				(char *)dev_name(&bd->dev), disp_cdev,
				&sde_cdev_ops);
	if (IS_ERR_OR_NULL(disp_cdev->cdev)) {
		pr_err("cooling device register failed\n");
		return (void *)disp_cdev->cdev;
	}

	return disp_cdev;
}

void backlight_cdev_unregister(struct sde_cdev *cdev)
{
	if (!cdev)
		return;

	thermal_cooling_device_unregister(cdev->cdev);
}
