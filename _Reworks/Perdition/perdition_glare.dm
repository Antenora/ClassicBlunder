#if fexists("../../Icons/Private/Perdition/Glare/perdition_glare_wide.dmi") || fexists("Icons/Private/Perdition/Glare/perdition_glare_wide.dmi")
#define PERDITION_GLARE_WIDE_ICON 'Icons/Private/Perdition/Glare/perdition_glare_wide.dmi'
#define PERDITION_GLARE_SOFT_ICON 'Icons/Private/Perdition/Glare/perdition_glare_soft.dmi'
#else
#define PERDITION_GLARE_WIDE_ICON 'Icons/CharacterRig/blank.dmi'
#define PERDITION_GLARE_SOFT_ICON 'Icons/CharacterRig/blank.dmi'
#endif
#define PERDITION_GLARE_PLANE 81

globalTracker
	var/tmp
		PERDITION_GLARE_EL_IN = 3
		PERDITION_GLARE_EL_OUT_LO = 26
		PERDITION_GLARE_EL_OUT_HI = 42
		PERDITION_GLARE_MORNING_AZ = 15
		PERDITION_GLARE_MARGIN = 0.05
		PERDITION_GLARE_CEIL = 236
		PERDITION_GLARE_GLIDE_DS = 40
		list/PERDITION_GLARE_PARTS = list(\
			list("art" = "soft", "state" = "haze", "along" = 2.3, "across" = 1.5, "alpha" = 0.26, "white" = 0, "warmer" = 1500, "dawn_alpha" = 0, "dawn_across" = 1),\
			list("art" = "wide", "state" = "veil", "along" = 2.1, "across" = 0.95, "alpha" = 0.52, "white" = 0.25, "dawn_alpha" = 1.92, "dawn_across" = 0.55),\
			list("art" = "wide", "state" = "streaks", "along" = 1.7, "across" = 1.7, "alpha" = 0.28, "white" = 0.45, "dawn_alpha" = 0.4, "dawn_across" = 1),\
			list("art" = "soft", "state" = "core", "along" = 0.6, "across" = 0.3, "alpha" = 0.4, "white" = 0.6, "dawn_alpha" = 2.5, "dawn_across" = 1))

client/var/tmp
	list/perdition_glare_parts
	perdition_glare_look
	perdition_glare_view
	perdition_glare_drop_at = 0
	perdition_glare_glide_until = 0

/obj/perdition_glare_part
	plane = PERDITION_GLARE_PLANE
	screen_loc = "1,1"
	mouse_opacity = 0
	alpha = 0

/proc/PerditionGlareArt(kind)
	return kind == "wide" ? PERDITION_GLARE_WIDE_ICON : PERDITION_GLARE_SOFT_ICON

/proc/PerditionGlareSunFor(area/A)
	if(A && A.dn_fixed && glob.DAY_NIGHT)
		var/fp = DnFixedPhase(A.dn_fixed)
		if(fp >= 0)
			return PerditionSunAt(fp)
	return PerditionSunState()

/proc/PerditionGlareElevationK(el)
	return PerditionGradeSmooth(0, glob.PERDITION_GLARE_EL_IN, el) * (1 - PerditionGradeSmooth(glob.PERDITION_GLARE_EL_OUT_LO, glob.PERDITION_GLARE_EL_OUT_HI, el))

/proc/PerditionGlareMorning(az)
	return PerditionGradeSmooth(-glob.PERDITION_GLARE_MORNING_AZ, glob.PERDITION_GLARE_MORNING_AZ, az)

/proc/PerditionGlareState(client/C)
	var/turf/T = PerditionGradeAnchor(C)
	var/area/A = T ? T.loc : null
	if(!A || !A.sees_sky || A.dark_cave || A.zone_moon || A.dn_fixed == "indoor")
		return null
	if(glob.WEATHER)
		var/wk = WxKindAt(T)
		if(wk && wk != "clear")
			return null
	var/datum/perdition_sun/S = PerditionGlareSunFor(A)
	if(!S || S.is_moon)
		return null
	var/k = PerditionGlareElevationK(S.elevation)
	if(k < 0.01)
		return null
	var/list/sc = PerditionGradeScan(C)
	k *= clamp(1 - sc["interior"] - sc["cave"], 0, 1)
	if(k < 0.01)
		return null
	return list(S, k)

/proc/PerditionGlareDir(datum/perdition_sun/S)
	var/x = -S.dir_x * cos(S.elevation)
	var/y = -S.dir_y * cos(S.elevation) + sin(S.elevation)
	var/n = sqrt(x * x + y * y)
	if(n < 0.001)
		return list(0, 1)
	return list(x / n, y / n)

/proc/PerditionGlareTint(list/u, white)
	var/c = glob.PERDITION_GLARE_CEIL
	return rgb(round(c * (u[1] + (1 - u[1]) * white)), round(c * (u[2] + (1 - u[2]) * white)), round(c * (u[3] + (1 - u[3]) * white)))

/proc/PerditionGlareColorOf(list/E, datum/perdition_sun/S)
	var/list/u = PerditionColorUnit(S.sun_color)
	if(E["warmer"])
		var/kel = glob.PERDITION_SUN_KELVIN_LOW + (glob.PERDITION_SUN_KELVIN_HIGH - glob.PERDITION_SUN_KELVIN_LOW) * sqrt(clamp(S.elevation / 40, 0, 1))
		u = PerditionKelvinRGB(max(1200, kel - E["warmer"]))
	return PerditionGlareTint(u, E["white"])

/proc/PerditionGlareDrop(client/C)
	if(C.perdition_glare_parts)
		C.screen -= C.perdition_glare_parts
	C.perdition_glare_parts = null
	C.perdition_glare_look = null
	C.perdition_glare_view = null
	C.perdition_glare_drop_at = 0
	C.perdition_glare_glide_until = 0

/proc/PerditionGlareFade(client/C)
	C.perdition_glare_look = null
	if(!C.perdition_glare_parts)
		return
	if(!C.perdition_glare_drop_at)
		C.perdition_glare_drop_at = world.time + glob.PERDITION_GLARE_GLIDE_DS
		C.perdition_glare_glide_until = C.perdition_glare_drop_at
		for(var/obj/perdition_glare_part/O in C.perdition_glare_parts)
			animate(O, alpha = 0, time = glob.PERDITION_GLARE_GLIDE_DS)
		return
	if(world.time < C.perdition_glare_drop_at)
		return
	PerditionGlareDrop(C)

/proc/PerditionGlareFrame(client/C)
	var/list/G = GfxQualityRank(C) >= GFX_QUALITY_MEDIUM && C.perdition_bloom_scale > 0 ? PerditionGlareState(C) : null
	if(!G)
		return null
	var/datum/perdition_sun/S = G[1]
	var/k = G[2]
	var/list/vt = GfxCameraViewTiles(C)
	var/vw = vt[1] * world.icon_size
	var/vh = vt[2] * world.icon_size
	var/list/u = PerditionGlareDir(S)
	var/mw = PerditionGlareMorning(S.azimuth)
	var/view = "[vw]x[vh]"
	var/look = "[view]|[round(k, 0.02)]|[round(mw, 0.02)]|[S.sun_color]|[round(u[1], 0.005)],[round(u[2], 0.005)]"
	return list("look" = look, "view" = view, "sun" = S, "k" = k, "mw" = mw, "u" = u, "vw" = vw, "vh" = vh)

/proc/PerditionGlareClientSettled(client/C)
	if(!C)
		return 1
	var/list/F = PerditionGlareFrame(C)
	if(!F)
		return C.perdition_glare_parts ? 0 : 1
	return F["look"] == C.perdition_glare_look && world.time >= C.perdition_glare_glide_until

/proc/PerditionGlarePrimeClient(client/C)
	PerditionGlareClient(C, 1)

/proc/PerditionGlareClient(client/C, prime = 0)
	if(!C || !C.mob)
		return
	var/list/F = PerditionGlareFrame(C)
	if(!F)
		if(prime)
			PerditionGlareDrop(C)
		else
			PerditionGlareFade(C)
		return
	var/datum/perdition_sun/S = F["sun"]
	var/k = F["k"]
	var/vw = F["vw"]
	var/vh = F["vh"]
	var/list/u = F["u"]
	var/mw = F["mw"]
	var/view = F["view"]
	var/look = F["look"]
	var/list/parts = C.perdition_glare_parts
	var/n = length(glob.PERDITION_GLARE_PARTS)
	if(!prime && look == C.perdition_glare_look && parts && parts.len == n)
		for(var/obj/O in parts)
			if(!(O in C.screen))
				C.screen += O
		return
	var/snap = prime || !parts || parts.len != n || view != C.perdition_glare_view
	if(!parts || parts.len != n)
		if(parts)
			C.screen -= parts
		parts = list()
		for(var/i = 1 to n)
			var/obj/perdition_glare_part/O = new
			O.layer = i
			parts += O
		C.perdition_glare_parts = parts
	C.perdition_glare_look = look
	C.perdition_glare_view = view
	C.perdition_glare_drop_at = 0
	var/ux = u[1]
	var/uy = u[2]
	var/cx = vw / 2
	var/cy = vh / 2
	var/te = min(cx / max(0.000001, abs(ux)), cy / max(0.000001, abs(uy)))
	var/m = glob.PERDITION_GLARE_MARGIN * min(vw, vh)
	var/px = cx + ux * (te + m)
	var/py = cy + uy * (te + m)
	var/R = 0.5 * sqrt(vw * vw + vh * vh)
	var/glide = snap ? 0 : glob.PERDITION_GLARE_GLIDE_DS
	C.perdition_glare_glide_until = world.time + glide
	for(var/i = 1 to n)
		var/list/E = glob.PERDITION_GLARE_PARTS[i]
		var/obj/perdition_glare_part/O = parts[i]
		var/ic = PerditionGlareArt(E["art"])
		if(O.icon != ic || O.icon_state != E["state"])
			O.icon = ic
			O.icon_state = E["state"]
		var/list/dims = _Hd2dLensDims(ic)
		var/sz = dims[1]
		var/sa = 2 * E["along"] * R / sz
		var/sc = 2 * E["across"] * (1 + (E["dawn_across"] - 1) * mw) * R / sz
		var/matrix/M = matrix(-uy * sa, ux * sc, px - sz / 2, ux * sa, uy * sc, py - sz / 2)
		var/a = round(clamp(255 * E["alpha"] * (1 + (E["dawn_alpha"] - 1) * mw) * k, 0, 255))
		var/col = PerditionGlareColorOf(E, S)
		if(snap)
			animate(O)
			O.transform = M
			O.color = col
			O.alpha = a
		else
			animate(O, transform = M, color = col, alpha = a, time = glide)
		if(!(O in C.screen))
			C.screen += O

/proc/PerditionGlareRefresh()
	for(var/client/C)
		C.perdition_glare_look = null
		PerditionGlareClient(C)

var/perdition_glare_boot = PerditionGlareBoot()

/proc/PerditionGlareBoot()
	spawn(120)
		_PerditionGlareLoop()
	return 1

/proc/_PerditionGlareLoop()
	set waitfor = 0
	set background = 1
	while(1)
		for(var/client/C)
			PerditionGlareClient(C)
		sleep(10)
