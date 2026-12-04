globalTracker
	var/tmp
		PERDITION_GRADE_TICK_DS = 20
		PERDITION_GRADE_SCAN_STEP = 2
		PERDITION_GRADE_TOWN_FULL = 0.22
		PERDITION_GRADE_FOREST_FULL = 0.3
		PERDITION_GRADE_WATER_FULL = 0.35
		PERDITION_GRADE_DARK_FULL = 0.4
		PERDITION_GRADE_AMBIENT_MIN = 0.2
		PERDITION_GRADE_AMBIENT_MAX = 1.2
		PERDITION_GRADE_STEPS = 16
		list/PERDITION_GRADE_FOREST_WALLS = list("A4_k38", "A4_k39", "A4_k46", "A4_k47")
		list/PERDITION_GRADE_ROCK_WALLS = list("A4_k22", "A4_k30")
		list/PERDITION_GRADE_SCENES = list(
			"open" = list("contrast" = 1.5, "pivot" = 0.32, "sat" = 0.68, "hi_warm" = 0.14, "sh_warm" = 0.02),
			"town" = list("contrast" = 1.7, "pivot" = 0.28, "sat" = 0.62, "hi_warm" = 0.12, "sh_warm" = 0),
			"forest" = list("contrast" = 1.5, "pivot" = 0.3, "sat" = 0.62, "hi_warm" = 0.16, "sh_warm" = 0.025),
			"water" = list("contrast" = 1.4, "pivot" = 0.36, "sat" = 0.68, "hi_warm" = 0.16, "sh_warm" = 0.015),
			"interior" = list("contrast" = 1.5, "pivot" = 0.28, "sat" = 0.68, "hi_warm" = 0.06, "sh_warm" = -0.005),
			"cave" = list("contrast" = 1.25, "pivot" = 1, "sat" = 0.75, "hi_warm" = 0.06, "sh_warm" = 0.005))
		list/PERDITION_GRADE_HOURS = list(
			"noon" = list("contrast" = 1, "pivot" = 1, "sat" = 1, "hi_warm" = 0, "sh_warm" = 0, "haze" = 1, "room_pivot" = 1, "cave_pivot" = 1, "cave_contrast" = 1),
			"golden" = list("contrast" = 1.05, "pivot" = 1, "sat" = 0.78, "hi_warm" = 0.06, "sh_warm" = -0.015, "haze" = 1.2, "room_pivot" = 1, "cave_pivot" = 1, "cave_contrast" = 1),
			"dusk" = list("contrast" = 1, "pivot" = 1.05, "sat" = 0.85, "hi_warm" = 0.06, "sh_warm" = -0.025, "haze" = 0.6, "room_pivot" = 1, "cave_pivot" = 1, "cave_contrast" = 1),
			"night" = list("contrast" = 0.88, "pivot" = 0.45, "sat" = 1.1, "hi_warm" = 0, "sh_warm" = 0, "haze" = 0, "room_pivot" = 0.55, "cave_pivot" = 0.11, "cave_contrast" = 1.12),
			"dawn" = list("contrast" = 1.05, "pivot" = 1.1, "sat" = 1, "hi_warm" = 0.05, "sh_warm" = 0, "haze" = 1.1, "room_pivot" = 1, "cave_pivot" = 1, "cave_contrast" = 1),
			"moon" = list("contrast" = 0.9, "pivot" = 0.98, "sat" = 0.85, "hi_warm" = -0.02, "sh_warm" = 0, "haze" = 0, "room_pivot" = 0.55, "cave_pivot" = 0.11, "cave_contrast" = 1.12))
		list/PERDITION_GRADE_WEATHER = list(
			"rain" = list("contrast" = 0.95, "sat" = 0.85, "hi_warm" = -0.03, "sh_warm" = 0, "haze" = 1.1),
			"storm" = list("contrast" = 0.9, "sat" = 0.75, "hi_warm" = -0.05, "sh_warm" = 0, "haze" = 1.2),
			"snow" = list("contrast" = 1, "sat" = 0.8, "hi_warm" = -0.04, "sh_warm" = -0.004, "haze" = 1.15),
			"blizzard" = list("contrast" = 0.85, "sat" = 0.7, "hi_warm" = -0.05, "sh_warm" = 0, "haze" = 1.35),
			"dust" = list("contrast" = 0.95, "sat" = 0.85, "hi_warm" = 0.06, "sh_warm" = 0.006, "haze" = 1.3))
		PERDITION_HAZE_ALPHA = 0.45
		PERDITION_HAZE_DEPTH = 0.46
		PERDITION_HAZE_OPEN_MIN = 0.4
		PERDITION_HAZE_OPEN_FULL = 0.85
		PERDITION_HAZE_FOREST_SHARE = 0.7
		PERDITION_HAZE_SKY_SHARE = 0.35
		PERDITION_HAZE_SUN_SHARE = 0.4
		PERDITION_HAZE_CHUNK_MARGIN = 4
		PERDITION_HAZE_GLIDE_DS = 40
		PERDITION_GRADE_GLIDE_DS = 100
		PERDITION_HAZE_TOWN = 0.7
		PERDITION_HAZE_SHADE_GAIN = 2.2
		PERDITION_HAZE_STANDING_SHARE = 1

client/var/tmp
	perdition_grade_key
	perdition_grade_scan_key
	list/perdition_grade_scene
	list/perdition_grade_params
	list/perdition_haze_screen
	list/perdition_haze_chunks
	perdition_haze_fit
	perdition_haze_look
	perdition_haze_glide_until = 0
	perdition_grade_glide_until = 0

var/global/datum/perdition_grade_driver/perdition_grade_driver
var/global/perdition_grade_boot = PerditionGradeBoot()
var/global/list/perdition_haze_holders = list()
var/global/perdition_grade_sun_step = -1
var/global/datum/perdition_sun/perdition_grade_sun

/datum/perdition_grade_driver/proc/Over(client/C, list/M)
	if(!C || !islist(M) || M.len < 20)
		return M
	var/list/P = C.perdition_grade_params
	if(!P)
		P = PerditionGradeParamsFor(C)
		C.perdition_grade_params = P
	return PerditionMatrixCompose(M, PerditionWeatherGradeMatrix(PerditionGradeMatrixOf(P), P))

/obj/perdition_haze_master
	appearance_flags = PLANE_MASTER | PIXEL_SCALE
	plane = PERDITION_HAZE_PLANE
	render_target = "*perditionhaze"
	screen_loc = "LEFT,BOTTOM"
	mouse_opacity = 0
	layer = BACKGROUND_LAYER

/obj/perdition_haze_band
	plane = PERDITION_HAZE_PLANE
	icon = PERDITION_HAZE_ICON
	screen_loc = "1,1"
	mouse_opacity = 0
	alpha = 0
	appearance_flags = PIXEL_SCALE

/obj/perdition_haze_relay
	plane = 0
	layer = PERDITION_HAZE_LAYER
	screen_loc = "SOUTHWEST"
	render_source = "*perditionhaze"
	mouse_opacity = 0

/obj/perdition_haze_shade_master
	appearance_flags = PLANE_MASTER | PIXEL_SCALE
	plane = PERDITION_HAZE_SHADE_PLANE
	render_target = "*perditionhazeshade"
	screen_loc = "LEFT,BOTTOM"
	mouse_opacity = 0
	layer = BACKGROUND_LAYER
	color = list(0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 0)

/obj/perdition_haze_shade_inner
	plane = PERDITION_HAZE_SHADE_PLANE
	screen_loc = "SOUTHWEST"
	layer = 1
	mouse_opacity = 0
	render_source = "*perditioncompose"

/obj/perdition_haze_shade_inner/standing
	layer = 2
	render_source = "*perditionstanding"

/proc/PerditionHazeShadeFilter(k)
	return filter(type = "color", color = list(0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, max(0, k), 1, 1, 1, 0))

/proc/PerditionMatrixCompose(list/A, list/B)
	var/list/O = new /list(20)
	for(var/i = 0 to 3)
		for(var/j = 1 to 4)
			O[i * 4 + j] = A[i * 4 + 1] * B[j] + A[i * 4 + 2] * B[4 + j] + A[i * 4 + 3] * B[8 + j] + A[i * 4 + 4] * B[12 + j]
	for(var/j = 1 to 4)
		O[16 + j] = A[17] * B[j] + A[18] * B[4 + j] + A[19] * B[8 + j] + A[20] * B[12 + j] + B[16 + j]
	return O

/proc/PerditionGradeMatrixOf(list/P)
	var/c = P["contrast"]
	var/p = P["pivot"]
	var/s = P["sat"]
	var/hw = P["hi_warm"]
	var/sw = P["sh_warm"]
	var/off = p - c * p
	var/list/M = list(c, 0, 0, 0, 0, c, 0, 0, 0, 0, c, 0, 0, 0, 0, 1, off, off, off, 0)
	var/q = 1 - s
	var/lr = 0.2126 * q
	var/lg = 0.7152 * q
	var/lb = 0.0722 * q
	M = PerditionMatrixCompose(M, list(lr + s, lr, lr, 0, lg, lg + s, lg, 0, lb, lb, lb + s, 0, 0, 0, 0, 1, 0, 0, 0, 0))
	return PerditionMatrixCompose(M, list(1 + hw, 0, 0, 0, 0, 1 + hw * 0.2, 0, 0, 0, 0, 1 - hw, 0, 0, 0, 0, 1, sw, sw * 0.3, -sw, 0))

/proc/PerditionGradeStep(t)
	var/n = max(1, glob.PERDITION_GRADE_STEPS)
	return round(clamp(t, 0, 1) * n) / n

/proc/PerditionGradeHourWeights(p, moonk)
	var/list/W = list("noon" = 0, "golden" = 0, "dusk" = 0, "night" = 0, "dawn" = 0, "moon" = 0)
	var/t
	if(p < 0.36)
		W["noon"] = 1
	else if(p < 0.42)
		t = PerditionGradeStep((p - 0.36) / 0.06)
		W["noon"] = 1 - t
		W["golden"] = t
	else if(p < 0.46)
		W["golden"] = 1
	else if(p < 0.5)
		t = PerditionGradeStep((p - 0.46) / 0.04)
		W["golden"] = 1 - t
		W["dusk"] = t
	else if(p < 0.58)
		t = PerditionGradeStep((p - 0.5) / 0.08)
		W["dusk"] = 1 - t
		W["night"] = t
	else if(p < 0.88)
		W["night"] = 1
	else if(p < 0.94)
		t = PerditionGradeStep((p - 0.88) / 0.06)
		W["night"] = 1 - t
		W["dawn"] = t
	else
		t = PerditionGradeStep((p - 0.94) / 0.06)
		W["dawn"] = 1 - t
		W["noon"] = t
	if(moonk > 0)
		var/m = W["night"] * PerditionGradeStep(moonk)
		W["moon"] = m
		W["night"] -= m
	return W

/proc/PerditionGradeAnchor(client/C)
	var/atom/anchor = C ? GfxViewAnchor(C) : null
	return anchor ? get_turf(anchor) : null

/proc/PerditionGradeIsTree(obj/O)
	var/pr = SurfaceProfileOf(O)
	return pr == "canopy" || pr == "tree"

/proc/PerditionGradeTurfKind(turf/V)
	if(V.m48_roof)
		return "struct"
	var/id = V.m48_id
	if(length(id))
		if(id in glob.PERDITION_GRADE_FOREST_WALLS)
			return "tree"
		if(id in glob.PERDITION_GRADE_ROCK_WALLS)
			return null
		if(findtext(id, "A3_") == 1 || findtext(id, "A4_") == 1)
			return "struct"
		return null
	if(V.density && SurfaceProfileOf(V) == "wall")
		return "struct"
	return null

/proc/PerditionGradeScan(client/C)
	var/turf/T = PerditionGradeAnchor(C)
	if(!T)
		return list("open" = 1, "town" = 0, "forest" = 0, "water" = 0, "interior" = 0, "cave" = 0, "haze_open" = 0, "haze_town" = 0)
	var/list/vt = GfxCameraViewTiles(C)
	var/hw = round(vt[1] / 2)
	var/hh = round(vt[2] / 2)
	var/key = PerditionGradeScanKey(T, vt)
	if(key == C.perdition_grade_scan_key && C.perdition_grade_scene)
		return C.perdition_grade_scene
	C.perdition_grade_scan_key = key
	var/list/S = list("open" = 0, "town" = 0, "forest" = 0, "water" = 0, "interior" = 0, "cave" = 0, "haze_open" = 0, "haze_town" = 0)
	C.perdition_grade_scene = S
	var/area/A = T.loc
	if(A && A.dark_cave)
		S["cave"] = 1
		return S
	if(A && !A.sees_sky)
		S["interior"] = 1
		return S
	var/st = max(1, glob.PERDITION_GRADE_SCAN_STEP)
	var/n = 0
	var/nstruct = 0
	var/ntree = 0
	var/nwater = 0
	var/ndark = 0
	for(var/ty = max(1, T.y - hh), ty <= min(world.maxy, T.y + hh), ty += st)
		for(var/tx = max(1, T.x - hw), tx <= min(world.maxx, T.x + hw), tx += st)
			var/turf/V = locate(tx, ty, T.z)
			if(!V)
				continue
			n++
			var/area/VA = V.loc
			if(VA && VA.dark_cave)
				ndark++
				continue
			if(VA && !VA.sees_sky)
				nstruct++
				continue
			var/kind = PerditionGradeTurfKind(V)
			if(kind == "struct")
				nstruct++
				continue
			if(kind == "tree")
				ntree++
				continue
			if(SurfaceProfileOf(V) == "water")
				nwater++
				continue
			for(var/obj/O in V)
				if(PerditionGradeIsTree(O))
					ntree++
					break
	if(!n)
		S["open"] = 1
		return S
	var/cave = PerditionGradeStep(ndark / n / max(0.01, glob.PERDITION_GRADE_DARK_FULL))
	var/rest = 1 - cave
	var/town = rest * PerditionGradeStep(nstruct / n / max(0.01, glob.PERDITION_GRADE_TOWN_FULL))
	var/forest = (rest - town) * PerditionGradeStep(ntree / n / max(0.01, glob.PERDITION_GRADE_FOREST_FULL))
	var/water = max(0, rest - town - forest) * PerditionGradeStep(nwater / n / max(0.01, glob.PERDITION_GRADE_WATER_FULL))
	S["cave"] = cave
	S["town"] = town
	S["forest"] = forest
	S["water"] = water
	S["open"] = max(0, rest - town - forest - water)
	if(rest > 0)
		S["haze_open"] = (S["open"] + water + forest * glob.PERDITION_HAZE_FOREST_SHARE) / rest
		S["haze_town"] = town / rest
	return S

/proc/PerditionGradeScanKey(turf/T, list/vt)
	return "[T.x],[T.y],[T.z]-[round(vt[1] / 2)]x[round(vt[2] / 2)]"

/proc/PerditionGradeClientSettled(client/C)
	if(!C || isnull(C.perdition_grade_key))
		return TRUE
	var/turf/T = PerditionGradeAnchor(C)
	if(!T)
		return TRUE
	if(C.perdition_grade_scan_key != PerditionGradeScanKey(T, GfxCameraViewTiles(C)))
		return FALSE
	return world.time >= C.perdition_haze_glide_until && world.time >= C.perdition_grade_glide_until

/proc/PerditionGradeHourFor(client/C)
	var/turf/T = PerditionGradeAnchor(C)
	var/area/A = T ? T.loc : null
	var/p = (glob && glob.DAY_NIGHT) ? DnPhase() : 0.2
	var/mk = MoonEventK()
	if(A)
		if(A.zone_moon && glob && glob.DAY_NIGHT)
			p = 0.7
			mk = 1
		else if(A.dn_fixed == "indoor")
			p = 0.2
		else if(A.dn_fixed)
			var/fp = DnFixedPhase(A.dn_fixed)
			if(fp >= 0)
				p = fp
	return PerditionGradeHourWeights(p, mk)

/proc/PerditionGradeLuma(c)
	var/list/n = rgb2num(c)
	return 0.2126 * n[1] + 0.7152 * n[2] + 0.0722 * n[3]

/proc/PerditionGradeFactorOf(c)
	var/day = max(1, PerditionGradeLuma(glob.DAY_EXPOSURE_COLOR))
	return clamp(round(PerditionGradeLuma(c) / day, 0.02), glob.PERDITION_GRADE_AMBIENT_MIN, glob.PERDITION_GRADE_AMBIENT_MAX)

/proc/PerditionGradeAmbientFactors(client/C)
	var/turf/T = PerditionGradeAnchor(C)
	var/area/A = T ? T.loc : null
	var/sky = (glob && glob.DAY_NIGHT) ? DnColorNow() : "#ffffff"
	var/outside = sky
	if(A && A.sees_sky)
		outside = DnAreaManaged(A) ? DnAreaSkyColor(A, sky) : "#ffffff"
	var/indoor = (glob && glob.DAY_NIGHT && glob.INDOOR_DIM > 0) ? DnIndoorColor(sky) : glob.DAY_EXPOSURE_COLOR
	return list("outdoor" = PerditionGradeFactorOf(outside), "interior" = PerditionGradeFactorOf(indoor), "cave" = PerditionGradeFactorOf(glob.LIGHT_CAVE_COLOR))

/proc/PerditionGradeParamsFor(client/C)
	var/list/S = PerditionGradeScan(C)
	var/list/H = PerditionGradeHourFor(C)
	var/list/SC = glob.PERDITION_GRADE_SCENES
	var/list/HO = glob.PERDITION_GRADE_HOURS
	var/list/keys = list("contrast", "pivot", "sat", "hi_warm", "sh_warm")
	var/list/outdoor = list("contrast" = 0, "pivot" = 0, "sat" = 0, "hi_warm" = 0, "sh_warm" = 0)
	var/wout = 0
	for(var/sk in list("open", "town", "forest", "water"))
		var/w = S[sk]
		if(w <= 0)
			continue
		wout += w
		var/list/E = SC[sk]
		for(var/k in keys)
			outdoor[k] += w * E[k]
	var/list/hour = list("contrast" = 0, "pivot" = 0, "sat" = 0, "hi_warm" = 0, "sh_warm" = 0, "haze" = 0, "room_pivot" = 0, "cave_pivot" = 0, "cave_contrast" = 0)
	for(var/hk in H)
		var/w = H[hk]
		if(w <= 0)
			continue
		var/list/E = HO[hk]
		for(var/k in hour)
			hour[k] += w * E[k]
	var/list/P = list("contrast" = 1, "pivot" = 0.3, "sat" = 1, "hi_warm" = 0, "sh_warm" = 0, "haze" = 0)
	var/list/F = PerditionGradeAmbientFactors(C)
	if(wout > 0)
		for(var/k in keys)
			outdoor[k] /= wout
		outdoor["contrast"] *= hour["contrast"]
		outdoor["pivot"] *= hour["pivot"] * F["outdoor"]
		outdoor["sat"] *= hour["sat"]
		outdoor["hi_warm"] += hour["hi_warm"]
		outdoor["sh_warm"] += hour["sh_warm"]
		var/turf/T = PerditionGradeAnchor(C)
		var/wx = T ? WxKindAt(T) : null
		var/haze = max(PerditionGradeSmooth(glob.PERDITION_HAZE_OPEN_MIN, glob.PERDITION_HAZE_OPEN_FULL, S["haze_open"]), S["haze_town"] * glob.PERDITION_HAZE_TOWN) * hour["haze"]
		if(wx && wx != "clear")
			var/list/WE = glob.PERDITION_GRADE_WEATHER[wx]
			if(WE)
				outdoor["contrast"] *= WE["contrast"]
				outdoor["sat"] *= WE["sat"]
				outdoor["hi_warm"] += WE["hi_warm"]
				outdoor["sh_warm"] += WE["sh_warm"]
				haze *= WE["haze"]
		outdoor["haze"] = haze
	else
		outdoor["haze"] = 0
	var/wi = S["interior"]
	var/wc = S["cave"]
	var/list/EI = SC["interior"]
	var/list/EC = SC["cave"]
	var/wsum = wout + wi + wc
	for(var/k in P)
		var/v = outdoor[k] * wout
		if(k == "pivot")
			v += EI[k] * F["interior"] * hour["room_pivot"] * wi + EC[k] * F["cave"] * hour["cave_pivot"] * wc
		else if(k == "contrast")
			v += EI[k] * wi + EC[k] * hour["cave_contrast"] * wc
		else if(k != "haze")
			v += EI[k] * wi + EC[k] * wc
		if(wsum > 0)
			P[k] = v / wsum
	P["ambient"] = F
	P["scene"] = S
	P["hours"] = H
	var/turf/WT = PerditionGradeAnchor(C)
	P["weather"] = WT ? WxKindAt(WT) : null
	return P

/proc/PerditionGradeSmooth(e0, e1, x)
	var/t = clamp((x - e0) / max(0.001, e1 - e0), 0, 1)
	return t * t * (3 - 2 * t)

/proc/PerditionGradeKey(list/P)
	return "[round(P["contrast"], 0.01)]|[round(P["pivot"], 0.005)]|[round(P["sat"], 0.01)]|[round(P["hi_warm"], 0.005)]|[round(P["sh_warm"], 0.001)]|[P["weather"]]"

/proc/PerditionGradeBoot()
	spawn(10)
		if(!perdition_grade_driver)
			perdition_grade_driver = new
		perdition_grade_hook = perdition_grade_driver
		for(var/client/C)
			if(C.mob)
				CpmApply(C)
		PerditionGradeLoop()
	return 1

/proc/PerditionGradeLoop()
	set waitfor = 0
	while(perdition_grade_hook)
		if(glob)
			for(var/mob/Players/M in players)
				var/client/C = M.client
				if(C)
					PerditionGradeClientTick(C)
			PerditionHazeSweepHolders()
		sleep(max(5, glob ? glob.PERDITION_GRADE_TICK_DS : 20))

/proc/PerditionGradeClientTick(client/C, snap = FALSE)
	if(!C || !C.mob)
		return
	var/list/P = PerditionGradeParamsFor(C)
	var/key = PerditionGradeKey(P)
	C.perdition_grade_params = P
	var/first = isnull(C.perdition_grade_key)
	var/changed = key != C.perdition_grade_key
	C.perdition_grade_key = key
	if(first || (snap && (changed || world.time < C.perdition_grade_glide_until)))
		CpmApply(C)
		C.perdition_grade_glide_until = 0
	else if(changed)
		Hd2dBloomRefresh(C)
		if(glob.COLOR_GRADE)
			Hd2dGradeShift(C, glob.PERDITION_GRADE_GLIDE_DS)
			C.perdition_grade_glide_until = world.time + glob.PERDITION_GRADE_GLIDE_DS
	PerditionHazeClient(C, P)

/proc/PerditionGradePrimeClient(client/C)
	if(!C || !C.mob || !perdition_grade_hook)
		return
	C.perdition_haze_look = null
	PerditionGradeClientTick(C, TRUE)

/proc/PerditionGradeSunNow()
	var/st = PerditionSunStepOf(world.time)
	if(st != perdition_grade_sun_step || !perdition_grade_sun)
		perdition_grade_sun_step = st
		perdition_grade_sun = PerditionSunAt(PerditionSunPhaseAt(world.time))
	return perdition_grade_sun

/proc/PerditionHazeColor(list/P)
	var/datum/perdition_sun/S = PerditionGradeSunNow()
	var/list/sky = PerditionColorUnit(S.sky_color)
	var/list/sun = PerditionColorUnit(S.sun_color)
	var/list/H = P["hours"]
	var/low = H ? H["golden"] + H["dusk"] + H["dawn"] : 0
	var/list/hz = PerditionUnitLerp(list(1, 1, 1), sky, glob.PERDITION_HAZE_SKY_SHARE)
	hz = PerditionUnitLerp(hz, sun, glob.PERDITION_HAZE_SUN_SHARE * low)
	return PerditionUnitRGB(hz)

/proc/PerditionHazeVisibleTiles()
	return text2path("/proc/VisibleTilesRequest") && text2path("/proc/VisibleTilesRelease") && text2path("/proc/VisibleTilesClient")

/proc/PerditionHazeClient(client/C, list/P)
	if(!C)
		return
	var/a = 0
	if(P && GfxQualityRank(C) >= GFX_QUALITY_MEDIUM && PerditionHazeVisibleTiles())
		a = round(clamp(P["haze"] * glob.PERDITION_HAZE_ALPHA, 0, 1) * 255)
	if(a < 3)
		if(C.perdition_haze_screen)
			C.screen -= C.perdition_haze_screen
			C.perdition_haze_screen = null
			C.perdition_haze_fit = null
			C.perdition_haze_look = null
		C.perdition_haze_glide_until = 0
		PerditionHazeRelease(C.ckey)
		return
	if(!C.perdition_haze_screen)
		call(text2path("/proc/VisibleTilesClient"))(C)
		var/obj/perdition_haze_relay/R = new
		R.filters = list(filter(type = "alpha", render_source = "*visibletiles"), filter(type = "alpha", render_source = "*perditionhazeshade", flags = MASK_INVERSE))
		var/obj/perdition_haze_shade_master/SM = new
		if(C.perdition_compose_master)
			SM.appearance_flags = C.perdition_compose_master.appearance_flags
		var/obj/perdition_haze_shade_inner/SI = new
		SI.filters = PerditionHazeShadeFilter(glob.PERDITION_HAZE_SHADE_GAIN)
		var/obj/perdition_haze_shade_inner/standing/SS = new
		SS.filters = PerditionHazeShadeFilter(glob.PERDITION_HAZE_STANDING_SHARE)
		C.perdition_haze_screen = list(new /obj/perdition_haze_master, new /obj/perdition_haze_band, R, SM, SI, SS)
		C.screen += C.perdition_haze_screen
	var/obj/perdition_haze_band/B = locate() in C.perdition_haze_screen
	if(!B)
		return
	var/list/vt = GfxCameraViewTiles(C)
	var/vw = vt[1] * world.icon_size
	var/vh = vt[2] * world.icon_size
	var/bh = max(1, vh * clamp(glob.PERDITION_HAZE_DEPTH, 0.05, 1))
	var/fit = "[vw]x[vh]x[bh]"
	if(fit != C.perdition_haze_fit)
		C.perdition_haze_fit = fit
		var/half = PERDITION_HAZE_ART_SIZE / 2
		B.transform = matrix(vw / PERDITION_HAZE_ART_SIZE, 0, vw / 2 - half, 0, bh / PERDITION_HAZE_ART_SIZE, vh - bh / 2 - half)
	var/col = PerditionHazeColor(P)
	var/look = "[col]|[a]"
	if(look != C.perdition_haze_look)
		var/first = isnull(C.perdition_haze_look)
		C.perdition_haze_look = look
		animate(B, color = col, alpha = a, time = first ? 0 : glob.PERDITION_HAZE_GLIDE_DS)
		C.perdition_haze_glide_until = world.time + (first ? 0 : glob.PERDITION_HAZE_GLIDE_DS)
	PerditionHazeRequest(C, vt, bh / world.icon_size)

/proc/PerditionHazeRequest(client/C, list/vt, band_tiles)
	var/turf/T = PerditionGradeAnchor(C)
	if(!T || !C.ckey)
		return
	var/m = glob.PERDITION_HAZE_CHUNK_MARGIN
	var/hw = round(vt[1] / 2)
	var/hh = round(vt[2] / 2)
	var/x1 = max(1, T.x - hw - m)
	var/x2 = min(world.maxx, T.x + hw + m)
	var/y1 = max(1, T.y + hh - round(band_tiles) - m)
	var/y2 = min(world.maxy, T.y + hh + m)
	var/list/want = list()
	for(var/cy = floor((y1 - 1) / HD2D_CHUNK), cy <= floor((y2 - 1) / HD2D_CHUNK), cy++)
		for(var/cx = floor((x1 - 1) / HD2D_CHUNK), cx <= floor((x2 - 1) / HD2D_CHUNK), cx++)
			want["[T.z]:[cx]:[cy]"] = 1
	var/list/have = perdition_haze_holders[C.ckey]
	if(!have)
		have = list()
		perdition_haze_holders[C.ckey] = have
	var/hk = "haze:[C.ckey]"
	var/rel = text2path("/proc/VisibleTilesRelease")
	var/req = text2path("/proc/VisibleTilesRequest")
	for(var/k in have.Copy())
		if(!want[k])
			var/list/kp = splittext(k, ":")
			call(rel)(text2num(kp[1]), text2num(kp[2]), text2num(kp[3]), hk)
			have -= k
	for(var/k in want)
		if(!have[k])
			var/list/kp = splittext(k, ":")
			call(req)(text2num(kp[1]), text2num(kp[2]), text2num(kp[3]), hk)
			have[k] = 1

/proc/PerditionHazeRelease(ckey)
	if(!ckey)
		return
	var/list/have = perdition_haze_holders[ckey]
	if(!have)
		return
	perdition_haze_holders -= ckey
	var/rel = text2path("/proc/VisibleTilesRelease")
	if(!rel)
		return
	for(var/k in have)
		var/list/kp = splittext(k, ":")
		call(rel)(text2num(kp[1]), text2num(kp[2]), text2num(kp[3]), "haze:[ckey]")

/proc/PerditionHazeSweepHolders()
	if(!perdition_haze_holders.len)
		return
	var/list/live = list()
	for(var/client/C)
		if(C.ckey && C.perdition_haze_screen)
			live[C.ckey] = 1
	for(var/k in perdition_haze_holders.Copy())
		if(!live[k])
			PerditionHazeRelease(k)

/proc/PerditionGradeInfo(mob/U)
	var/client/C = U ? U.client : null
	if(!C)
		return
	var/list/P = PerditionGradeParamsFor(C)
	var/list/S = P["scene"]
	var/list/H = P["hours"]
	var/list/parts = list()
	for(var/k in S)
		if(S[k] > 0)
			parts += "[k] [round(S[k], 0.01)]"
	var/list/hp = list()
	for(var/k in H)
		if(H[k] > 0)
			hp += "[k] [round(H[k], 0.01)]"
	U << "<b>Perdition Grade</b> on"
	U << "scene: [jointext(parts, ", ")] | hour: [jointext(hp, ", ")] | weather: [WxKindAt(PerditionGradeAnchor(C)) || "clear"]"
	U << "contrast [round(P["contrast"], 0.01)] around [round(P["pivot"] * 255)] | saturation [round(P["sat"], 0.01)] | highlight warmth [round(P["hi_warm"], 0.001)] | shade warmth [round(P["sh_warm"], 0.001)]"
	U << "depth haze [round(P["haze"], 0.01)] (alpha [round(clamp(P["haze"] * glob.PERDITION_HAZE_ALPHA, 0, 1) * 255)], color [PerditionHazeColor(P)])[PerditionHazeVisibleTiles() ? "" : ", off: the visible tiles mask is not in this build"] | mask chunks held [length(perdition_haze_holders[C.ckey])]"

/mob/Admin2/verb/Perdition_Grade_Info()
	set category = "Perdition Lighting Engine"
	set name = "Perdition Grade Info"
	PerditionGradeInfo(src)
