globalTracker
	var/tmp
		PERDITION_MOON_SAT = 1.5
		PERDITION_MOON_WARM = -0.16
		PERDITION_MOON_TINT = 0.18
		PERDITION_MOON_SEPARATION = 0.8
		PERDITION_MOON_WATER_EASE = 0.4
		list/PERDITION_MOON_YIELDS_TO = list("snow", "blizzard")

/proc/PerditionCoolTintMatrix(t)
	var/lr = 0.2126
	var/lg = 0.7152
	var/lb = 0.0722
	var/ur = -0.3 * t
	var/ug = ((lr * 0.3 - lb) / lg) * t
	var/ub = t
	return list(1 + lr * ur, lr * ug, lr * ub, 0, lg * ur, 1 + lg * ug, lg * ub, 0, lb * ur, lb * ug, 1 + lb * ub, 0, 0, 0, 0, 1, 0, 0, 0, 0)

/proc/PerditionWarmCoolSplitMatrix(a)
	var/ur = -0.3
	var/ug = (0.2126 * 0.3 - 0.0722) / 0.7152
	var/ub = 1
	return list(1 - a * ur, -a * ug, -a * ub, 0, 0, 1, 0, 0, a * ur, a * ug, 1 + a * ub, 0, 0, 0, 0, 1, 0, 0, 0, 0)

/proc/PerditionCoolStage(list/M, w, sat, warm, tint, split)
	if(w <= 0.001)
		return M
	var/s = 1 + (sat - 1) * w
	var/q = 1 - s
	var/lr = 0.2126 * q
	var/lg = 0.7152 * q
	var/lb = 0.0722 * q
	M = PerditionMatrixCompose(M, list(lr + s, lr, lr, 0, lg, lg + s, lg, 0, lb, lb, lb + s, 0, 0, 0, 0, 1, 0, 0, 0, 0))
	var/hw = warm * w
	var/gw = (0.0722 - 0.2126) / 0.7152
	M = PerditionMatrixCompose(M, list(1 + hw, 0, 0, 0, 0, 1 + gw * hw, 0, 0, 0, 0, 1 - hw, 0, 0, 0, 0, 1, 0, 0, 0, 0))
	M = PerditionMatrixCompose(M, PerditionCoolTintMatrix(tint * w))
	return PerditionMatrixCompose(M, PerditionWarmCoolSplitMatrix(split * w))

/proc/PerditionWeatherGradeMatrix(list/M, list/P)
	var/list/H = P["hours"]
	var/list/S = P["scene"]
	if(!islist(H) || !islist(S) || (P["weather"] in glob.PERDITION_MOON_YIELDS_TO))
		return M
	var/w = H["moon"] * max(0, 1 - S["interior"] - S["cave"])
	var/e = 1 - glob.PERDITION_MOON_WATER_EASE * S["water"]
	return PerditionCoolStage(M, w, glob.PERDITION_MOON_SAT, glob.PERDITION_MOON_WARM, glob.PERDITION_MOON_TINT * e, glob.PERDITION_MOON_SEPARATION * e)
