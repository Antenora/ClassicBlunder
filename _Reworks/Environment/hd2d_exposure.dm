globalTracker
	var/tmp
		GRADE_COOL_LIFT = 0.004
		GRADE_DAY_WARM_LOSS = 0.5
		GRADE_DAY_BLACK_LOSS = 0.4
		DAY_EXPOSURE_COLOR = "#cac4b8"

proc/Hd2dSplitGradeMatrix(gain, black, warm, dayness)
	var/soften = clamp(glob.GRADE_DAY_SOFTEN * dayness, 0, 1)
	var/g = 1 + (gain - 1) * (1 - soften)
	var/w = warm * (1 - soften * glob.GRADE_DAY_WARM_LOSS)
	var/bl = black * g * (1 - soften * glob.GRADE_DAY_BLACK_LOSS)
	return list(\
		g * (1 + w * 0.55), 0, 0, 0,\
		0, g * (1 + w * 0.1), 0, 0,\
		0, 0, g * (1 - w * 0.65), 0,\
		0, 0, 0, 1,\
		-bl * 1.15, -bl * 0.92, glob.GRADE_COOL_LIFT - bl * 0.42, 0)

proc/DnAreaManaged(area/A)
	if(!A) return 0
	if(A.dark_cave) return 1
	return (A.sees_sky || A.dn_indoor) && A.icon == EnvWhiteIcon()
