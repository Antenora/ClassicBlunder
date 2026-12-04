#define PERDITION_TERRAIN_FALL_PLANE -64
#define PERDITION_TERRAIN_FACELIFT_PLANE -67
#define PERDITION_TERRAIN_CLIFF_PLANE -68
#define PERDITION_TERRAIN_FACELIFT_LAYER 4

globalTracker
	var/tmp
		PERDITION_TERRAIN_FACE_FALL = 0.5
		PERDITION_TERRAIN_ARCH_SHADE = 0.6
		PERDITION_TERRAIN_ARCH_NIGHT = 0.2
		PERDITION_TERRAIN_ARCH_PAD = 0.25
		PERDITION_TERRAIN_ARCH_RISE = 0.25
		PERDITION_TERRAIN_ARCH_SPILL = 0.4
		PERDITION_TERRAIN_FACE_LIFT = 2
		PERDITION_TERRAIN_FACE_LIFT_DEPTH = 0.75
		PERDITION_TERRAIN_FACE_LIFT_RISE = 0.35

client/var/tmp
	list/perdition_terrain_relief
	list/perdition_terrain_falls
	list/perdition_terrain_cliff_shades
	perdition_terrain_cliff_key
	obj/perdition_terrain_relay/perdition_terrain_arch
	perdition_terrain_arch_key
	obj/perdition_terrain_master/perdition_terrain_flift_master
	obj/perdition_terrain_flift_relay/perdition_terrain_flift_relay
	perdition_terrain_flift_key

/obj/perdition_terrain_flift_relay
	plane = PERDITION_OVERBRIGHT_GAIN_PLANE
	screen_loc = "SOUTHWEST"
	layer = PERDITION_TERRAIN_FACELIFT_LAYER
	mouse_opacity = 0
	blend_mode = BLEND_ADD
	render_source = "*pdt_flift"

/proc/PerditionTerrainShown(client/C)
	return C && GfxQualityRank(C) >= GFX_QUALITY_MEDIUM && ShadowLevelFor(C) >= SHADOW_LEVEL_SUN

/proc/PerditionTerrainFaceLipOk(datum/perdition_terrain_lip/L)
	if(!L.sky || L.ny > -0.3 || L.dface <= 0 || L.dpx)
		return 0
	var/t = world.icon_size
	var/turf/U = locate(floor((L.x0 + L.x1) / 2 / t) + 1, floor(((L.y0 + L.y1) / 2 - t * 0.25) / t) + 1, L.home.z)
	return !(U && PerditionTerrainStairs(U))

/proc/PerditionTerrainFaceLips(datum/perdition_terrain_chunk/C)
	var/list/E = list()
	for(var/datum/perdition_terrain_lip/L in C.lips)
		if(PerditionTerrainFaceLipOk(L))
			E += L
	var/x0 = C.cx * PERDITION_TERRAIN_CHUNK + 1
	var/x1 = x0 + PERDITION_TERRAIN_CHUNK - 1
	var/y0 = C.cy * PERDITION_TERRAIN_CHUNK + 1
	var/y1 = min(world.maxy, y0 + PERDITION_TERRAIN_CHUNK - 1)
	var/list/raw = list()
	for(var/ty = y0 to y1)
		for(var/tx in list(x0 - 1, x1 + 1))
			var/turf/T = locate(tx, ty, C.z)
			if(T && PerditionTerrainLevel(T) > 0)
				PerditionTerrainLipsOf(T, raw)
	for(var/datum/perdition_terrain_lip/M in raw)
		if(PerditionTerrainFaceLipOk(M))
			E += M
	return E

/proc/PerditionTerrainLipYAt(datum/perdition_terrain_lip/L, x)
	if(L.x1 == L.x0)
		return (L.y0 + L.y1) / 2
	return L.y0 + (L.y1 - L.y0) * (x - L.x0) / (L.x1 - L.x0)

/proc/PerditionTerrainSmoothY(list/E, datum/perdition_terrain_lip/L, x)
	var/t = world.icon_size
	var/w = t / 2
	var/own = PerditionTerrainLipYAt(L, x)
	var/sum = 0
	var/wt = 0
	for(var/datum/perdition_terrain_lip/M in E)
		if(M.h != L.h || M.dface != L.dface || M.home.z != L.home.z)
			continue
		var/lo = max(min(M.x0, M.x1), x - w)
		var/hi = min(max(M.x0, M.x1), x + w)
		if(hi <= lo)
			continue
		var/ym = PerditionTerrainLipYAt(M, (lo + hi) / 2)
		if(abs(ym - own) > t / 2)
			continue
		sum += (hi - lo) * ym
		wt += hi - lo
	return wt > 0 ? sum / wt : own

/proc/PerditionTerrainCliffFace(datum/perdition_terrain_lip/L)
	var/t = world.icon_size
	var/turf/F = locate(floor((L.x0 + L.x1) / 2 / t) + 1, floor(((L.y0 + L.y1) / 2 - t * 0.5) / t) + 1, L.home.z)
	return F && (findtext("[F.icon]", "/A5.dmi") || PerditionTerrainPieceFace(F))

/proc/PerditionTerrainPieceFoot(z, tx, ty)
	var/t = world.icon_size
	var/turf/T = locate(tx, ty, z)
	if(!PerditionTerrainPieceFace(T))
		return null
	var/foot = null
	for(var/i = 1 to 12)
		var/obj/O = T.perdition_piece_obj
		if(O && isturf(O.loc))
			var/datum/perdition_shape/S = PerditionShapeOf(O.icon, O.icon_state, O.dir)
			var/b = (O.y - 1) * t + O.pixel_y + ((S && S.by1 >= 0) ? S.by1 : 0)
			foot = isnull(foot) ? b : min(foot, b)
		T = locate(T.x, T.y - 1, T.z)
		if(!PerditionTerrainPieceFace(T))
			break
	return foot

/proc/PerditionTerrainPieceFall(datum/perdition_terrain_chunk/C, datum/perdition_terrain_lip/L, dh, s0, s1)
	var/t = world.icon_size
	if(L.x1 == L.x0)
		return 0
	var/z = L.home.z
	var/xa = min(L.x0, L.x1)
	var/xb = max(L.x0, L.x1)
	var/ca = floor(xa / t) + 1
	var/cb = floor((xb - 0.01) / t) + 1
	var/list/fl = list()
	var/any = 0
	for(var/cx = ca to cb)
		var/ly = PerditionTerrainLipYAt(L, clamp((cx - 0.5) * t, xa, xb))
		var/f = PerditionTerrainPieceFoot(z, cx, floor((ly - t * 0.5) / t) + 1)
		if(isnull(f))
			fl += dh
		else
			any = 1
			fl += max(t / 4, ly - f)
	if(!any)
		return 0
	var/w = 4
	for(var/x = xa, x < xb, x += w)
		var/xe = min(xb, x + w)
		var/c = clamp((x + xe) / 2 / t + 0.5 - ca, 0, cb - ca)
		var/k = min(floor(c), cb - ca - 1)
		var/h = fl[1]
		if(k >= 0)
			h = fl[k + 1] + (fl[k + 2] - fl[k + 1]) * (c - k)
		var/ya = s0 + (s1 - s0) * (x - L.x0) / (L.x1 - L.x0)
		var/ye = s0 + (s1 - s0) * (xe - L.x0) / (L.x1 - L.x0)
		PerditionTerrainReliefImage(C, z, "fall", x, ya - h, xe, ye - h, x, ya, PERDITION_TERRAIN_FALL_PLANE)
	return 1

/proc/PerditionTerrainReliefChunk(datum/perdition_terrain_chunk/C)
	var/t = world.icon_size
	var/list/E = PerditionTerrainFaceLips(C)
	for(var/datum/perdition_terrain_lip/L in C.lips)
		if(!(L in E))
			continue
		var/dh = L.dface * t
		var/s0 = PerditionTerrainSmoothY(E, L, L.x0)
		var/s1 = PerditionTerrainSmoothY(E, L, L.x1)
		if(!PerditionTerrainPieceFall(C, L, dh, s0, s1))
			PerditionTerrainReliefImage(C, L.home.z, "fall", L.x0, s0 - dh, L.x1, s1 - dh, L.x0, s0, PERDITION_TERRAIN_FALL_PLANE)
		if(PerditionTerrainCliffFace(L))
			var/depth = dh * clamp(glob.PERDITION_TERRAIN_FACE_LIFT_DEPTH, 0.1, 1)
			var/rise = clamp(glob.PERDITION_TERRAIN_FACE_LIFT_RISE * t, 1, depth / 2)
			PerditionTerrainReliefImage(C, L.home.z, "band", L.x0, s0 - rise, L.x1, s1 - rise, L.x0, s0, PERDITION_TERRAIN_FACELIFT_PLANE)
			PerditionTerrainReliefImage(C, L.home.z, "band", L.x0, s0 - rise, L.x1, s1 - rise, L.x0, s0 - depth, PERDITION_TERRAIN_FACELIFT_PLANE)
			PerditionTerrainReliefImage(C, L.home.z, "solid", L.x0, L.y0 - dh, L.x1, L.y1 - dh, L.x0, L.y0 + t / 6, PERDITION_TERRAIN_CLIFF_PLANE)

/proc/PerditionTerrainReliefImage(datum/perdition_terrain_chunk/C, z, state, ox, oy, ux, uy, vx, vy, pl)
	var/t = world.icon_size
	var/turf/A = locate(floor((ux + vx) / 2 / t) + 1, floor((uy + vy) / 2 / t) + 1, z)
	if(!A)
		return
	var/ax = (A.x - 1) * t
	var/ay = (A.y - 1) * t
	PerditionTerrainAdd(C, A, PerditionTerrainImage(state, ox - ax, oy - ay, ux - ax, uy - ay, vx - ax, vy - ay, pl, 1, 255))

/proc/PerditionTerrainReliefEnsure(client/C)
	if(!C || C.perdition_terrain_relief)
		return
	var/list/L = list()
	L += PerditionTerrainNewMaster(PERDITION_TERRAIN_FALL_PLANE, "*pdt_ffall", null)
	L += PerditionTerrainNewMaster(PERDITION_TERRAIN_CLIFF_PLANE, "*pdt_cliff", perditionTerrainMaskColor)
	if(PERDITION_PIECE_ROCK_ART)
		L += PerditionTerrainNewMaster(PERDITION_TERRAIN_ARCH_PLANE, "*pdt_arch", null)
		C.perdition_terrain_arch = PerditionTerrainNewRelay(PerditionTerrainTargetPlane(), 1, "*pdt_arch")
		C.perdition_terrain_arch.alpha = 0
		C.perdition_terrain_arch_key = null
		L += C.perdition_terrain_arch
	var/list/falls = list()
	var/list/shades = list()
	for(var/rt in list("*pdt_fs", "*pdt_fse", "*pdt_fsw"))
		var/obj/perdition_terrain_relay/F = PerditionTerrainNewRelay(PerditionTerrainTargetPlane(), 1, "*pdt_ffall")
		F.filters = filter(type = "alpha", render_source = rt)
		falls += F
		L += F
		var/obj/perdition_terrain_relay/R = PerditionTerrainNewRelay(PerditionTerrainTargetPlane(), 1, rt)
		R.filters = filter(type = "alpha", render_source = "*pdt_cliff")
		shades += R
		L += R
	for(var/obj/perdition_terrain_relay/W in C.perdition_terrain_faces)
		W.filters = filter(type = "alpha", render_source = "*pdt_cliff", flags = MASK_INVERSE)
	C.perdition_terrain_relief = L
	C.perdition_terrain_falls = falls
	C.perdition_terrain_cliff_shades = shades
	C.perdition_terrain_cliff_key = null
	C.screen += L

/proc/PerditionTerrainReliefDrop(client/C)
	if(!C)
		return
	if(C.perdition_terrain_relief)
		C.screen -= C.perdition_terrain_relief
	C.perdition_terrain_relief = null
	C.perdition_terrain_falls = null
	C.perdition_terrain_cliff_shades = null
	C.perdition_terrain_arch = null
	C.perdition_terrain_arch_key = null
	C.perdition_terrain_cliff_key = null
	PerditionTerrainFaceLiftDrop(C)

/proc/PerditionTerrainReliefTick(client/C, list/sun)
	PerditionTerrainFaceLift(C)
	PerditionTerrainCliffShade(C, sun)
	PerditionTerrainArchShadeTick(C)

/proc/PerditionTerrainFaceStyle(client/C, list/sun)
	if(!C.perdition_terrain_faces || !C.perdition_terrain_falls)
		return
	var/show = PerditionTerrainShown(C)
	var/shade = glob.PERDITION_TERRAIN_FACE_SHADE
	var/fall = clamp(glob.PERDITION_TERRAIN_FACE_FALL, 0, 1)
	var/lip = shade * (1 - fall)
	var/foot = min(1, shade * (1 + fall))
	var/list/normals = list(list(0, -1), list(0.7071, -0.7071), list(-0.7071, -0.7071))
	for(var/i = 1 to C.perdition_terrain_faces.len)
		var/obj/perdition_terrain_relay/F = C.perdition_terrain_faces[i]
		var/obj/perdition_terrain_relay/D = C.perdition_terrain_falls[i]
		var/list/n = normals[i]
		var/miss = PerditionTerrainFaceMiss(sun, n[1], n[2])
		var/a = miss * lip
		var/b = miss * foot
		var/f = a < 0.999 ? clamp((b - a) / (1 - a), 0, 1) : 0
		F.color = PerditionTerrainInk(1, null)
		F.alpha = show ? round(255 * a) : 0
		D.color = PerditionTerrainInk(1, null)
		D.alpha = show ? round(255 * f) : 0
	C.perdition_terrain_cliff_key = null

/proc/PerditionTerrainDaylight(client/C)
	var/datum/perdition_sun/S = PerditionSunState()
	var/full = max(0.001, glob.PERDITION_SUNLIT_GAIN)
	return PerditionSunlitWanted(C) ? clamp(PerditionSunlitAmount(C, S) / full, 0, 1) : 0

/proc/PerditionTerrainCliffShade(client/C, list/sun)
	if(!C.perdition_terrain_cliff_shades)
		return
	var/show = PerditionTerrainShown(C)
	var/night = 1 - PerditionTerrainDaylight(C)
	var/lip = glob.PERDITION_TERRAIN_FACE_SHADE * (1 - clamp(glob.PERDITION_TERRAIN_FACE_FALL, 0, 1))
	var/key = "[show]|[round(night, 0.01)]|[round(sun[1], 0.02)]|[round(sun[2], 0.02)]|[lip]"
	if(key == C.perdition_terrain_cliff_key)
		return
	C.perdition_terrain_cliff_key = key
	var/list/normals = list(list(0, -1), list(0.7071, -0.7071), list(-0.7071, -0.7071))
	for(var/i = 1 to C.perdition_terrain_cliff_shades.len)
		var/obj/perdition_terrain_relay/R = C.perdition_terrain_cliff_shades[i]
		var/list/n = normals[i]
		var/miss = PerditionTerrainFaceMiss(sun, n[1], n[2])
		R.color = PerditionTerrainInk(1, null)
		R.alpha = show ? round(255 * miss * lip * night) : 0

/proc/PerditionTerrainArchShadeTick(client/C)
	var/obj/perdition_terrain_relay/R = C.perdition_terrain_arch
	if(!R)
		return
	var/lo = clamp(glob.PERDITION_TERRAIN_ARCH_NIGHT, 0, 1)
	var/k = PerditionTerrainShown(C) ? clamp(glob.PERDITION_TERRAIN_ARCH_SHADE, 0, 1) * (lo + (1 - lo) * PerditionTerrainDaylight(C)) : 0
	var/key = "[round(k, 0.01)]"
	if(key == C.perdition_terrain_arch_key)
		return
	C.perdition_terrain_arch_key = key
	R.color = PerditionTerrainInk(1, null)
	R.alpha = round(255 * k)

/proc/PerditionTerrainFaceLiftDrop(client/C)
	for(var/v in list("perdition_terrain_flift_relay", "perdition_terrain_flift_master"))
		var/obj/O = C.vars[v]
		if(O)
			C.screen -= O
			C.vars[v] = null
	C.perdition_terrain_flift_key = null

/proc/PerditionTerrainFaceLift(client/C)
	var/datum/perdition_sun/S = PerditionSunState()
	var/k = 0
	if(PerditionSunlitWanted(C) && PerditionTerrainShown(C))
		k = PerditionSunlitAmount(C, S) * max(0, glob.PERDITION_TERRAIN_FACE_LIFT)
	if(k < 0.005)
		if(C.perdition_terrain_flift_relay)
			PerditionTerrainFaceLiftDrop(C)
		return
	if(!C.perdition_terrain_flift_relay)
		C.perdition_terrain_flift_master = PerditionTerrainNewMaster(PERDITION_TERRAIN_FACELIFT_PLANE, "*pdt_flift", null)
		C.perdition_terrain_flift_relay = new
		C.perdition_terrain_flift_relay.filters = list(\
			filter(type = "alpha", render_source = "*perditionshadow", flags = MASK_INVERSE), \
			PerditionStandingFilter(), \
			filter(type = "alpha", render_source = "*perditionnosun", flags = MASK_INVERSE), \
			filter(type = "alpha", render_source = "*pdt_raised"))
		C.screen += list(C.perdition_terrain_flift_master, C.perdition_terrain_flift_relay)
	var/list/t = PerditionSunlitTint(S)
	var/key = "[round(k, 0.005)]|[perdition_sunlit_tint_key]"
	if(key == C.perdition_terrain_flift_key)
		return
	var/first = isnull(C.perdition_terrain_flift_key)
	C.perdition_terrain_flift_key = key
	var/list/M = list(0,0,0,0, 0,0,0,0, 0,0,0,0, 0,0,0,1, min(1, k * t[1]), min(1, k * t[2]), min(1, k * t[3]), 0)
	if(first)
		C.perdition_terrain_flift_relay.color = M
	else
		animate(C.perdition_terrain_flift_relay, color = M, time = max(0, glob.PERDITION_SUNLIT_GLIDE))
