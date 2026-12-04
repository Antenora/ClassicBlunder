globalTracker
	var/tmp
		PERDITION_SKY_HIGH_ELEVATION = 46
		PERDITION_SKY_LOW_ELEVATION = 14
		PERDITION_SKY_TWILIGHT_PHASE = 0.08
		PERDITION_SKY_GOLDEN = "#e28c48"
		PERDITION_SKY_SUNSET = "#c86c3c"
		PERDITION_SKY_DUSK = "#6a5a7c"
		PERDITION_SKY_MORNING = "#c8ab98"
		PERDITION_SKY_SUNRISE = "#b88466"
		PERDITION_SKY_DAWN = "#62668a"
		PERDITION_SKY_NIGHT = "#3c4357"
		PERDITION_SKY_FULL_MOON = "#4a5678"
		PERDITION_SKY_INDOOR_DAY = 0.78
		PERDITION_SKY_INDOOR_NIGHT = 0.95
		PERDITION_SKY_INDOOR_TINT = "#ffe2c4"
		PERDITION_SKY_INDOOR_WARMTH_DAY = 0.4
		PERDITION_SKY_INDOOR_WARMTH_NIGHT = 1
		PERDITION_SKY_CANOPY_SKY = 0.55
		PERDITION_SKY_BOUNCE = "#7f854f"
		PERDITION_SKY_CANOPY_SPREAD = 0.95
		PERDITION_SKY_CANOPY_FLAT = 0.5
		PERDITION_SKY_CANOPY_MIN_PX = 40
		PERDITION_SKY_ADAPT_DARK_DS = 25
		PERDITION_SKY_ADAPT_BRIGHT_DS = 15
		PERDITION_SKY_ADAPT_MIN = 0.6
		PERDITION_SKY_GLARE_GAIN = 0.12
		PERDITION_SKY_GLARE_MAX = 1.25
		PERDITION_SKY_ADAPT_GAP_DS = 15
		PERDITION_SKY_TERRAIN_REACH = 5
		PERDITION_SKY_TERRAIN_FLOOR = 0.5
		PERDITION_SKY_TERRAIN_STEP = 0.04
		PERDITION_SKY_GAP_HEIGHT = 3
		PERDITION_SKY_GAP_SPREAD = 3
		PERDITION_SKY_GAP_GAIN = 1.6
		PERDITION_SKY_GAP_ENCLOSED = 0.6
		PERDITION_SKY_GAP_MAX_TILES = 400
		PERDITION_SKY_FAR_FILL = 0.17
		PERDITION_SKY_FAR_NEAR = 2.5
		PERDITION_SKY_FAR_FULL = 4.5
		PERDITION_SKY_PRIME_FOLLOW_DS = 40

var/perdition_sky_serial = 0
var/perdition_sky_cache_key
var/perdition_sky_cache_col
var/perdition_sky_loop_on = 0
var/perdition_sky_ticks = 0
var/list/perdition_sky_feathers = list()
var/list/perdition_sky_feathered = list()
var/perdition_sky_feather_pass = 0
var/perdition_sky_feather_dirty = 0
var/perdition_sky_feather_busy = 0
var/list/perdition_sky_occluders = list()
var/list/perdition_sky_occluded = list()
var/perdition_sky_feather_ms = 0
var/perdition_sky_feather_turfs = 0
var/list/perdition_sky_terrain_chunks = list()
var/list/perdition_sky_terrain_objs = list()
var/perdition_sky_terrain_ms = 0
var/perdition_sky_terrain_turfs = 0
var/list/perdition_sky_skylights = list()
var/list/perdition_sky_gap_objs = list()
var/list/perdition_sky_gap_turfs = list()
var/list/perdition_sky_far_chunks = list()
var/list/perdition_sky_far_objs = list()
var/perdition_sky_far_ver = -1
var/perdition_sky_far_color
var/perdition_sky_dirty_zs_at = -1
var/perdition_sky_dirty_zs_len = -1
var/list/perdition_sky_dirty_zs = list()
var/perdition_sky_boot = PerditionSkyBoot()

client/var/tmp
	obj/screen/perdition_sky_exposure/perdition_sky_exposure
	perdition_sky_space
	perdition_sky_space_y = -1
	perdition_sky_adapt_at = 0
	perdition_sky_glare = 1
	perdition_sky_glare_until = 0

/obj/perdition_sky_feather
	plane = BASE_LIGHTING_PLANE
	layer = PERDITION_SKY_FEATHER_LAYER
	icon = PERDITION_SKY_FEATHER_ICON
	mouse_opacity = 0
	density = 0
	Savable = 0
	gfx_transient_visual = 1
	appearance_flags = RESET_COLOR | RESET_ALPHA | RESET_TRANSFORM | KEEP_APART
	var/tmp/area/src_area

/obj/perdition_sky_feather/New()
	..(null)
	loc = null

/obj/perdition_sky_occluder
	plane = BASE_LIGHTING_PLANE
	layer = PERDITION_SKY_OCCLUDE_LAYER
	icon = PERDITION_SKY_OCCLUDE_ICON
	icon_state = "canopy"
	blend_mode = BLEND_MULTIPLY
	mouse_opacity = 0
	density = 0
	Savable = 0
	gfx_transient_visual = 1
	appearance_flags = RESET_COLOR | RESET_ALPHA | RESET_TRANSFORM | KEEP_APART | PIXEL_SCALE

/obj/perdition_sky_gap
	plane = BASE_LIGHTING_PLANE
	layer = PERDITION_SKY_GAP_LAYER
	icon = PERDITION_SKY_OCCLUDE_ICON
	icon_state = "tenta"
	mouse_opacity = 0
	density = 0
	Savable = 0
	gfx_transient_visual = 1
	appearance_flags = RESET_COLOR | RESET_ALPHA | RESET_TRANSFORM | KEEP_APART
	var/tmp/area/src_area

/obj/perdition_sky_gap/New()
	..(null)
	loc = null

/obj/perdition_sky_occluder/New()
	..(null)
	loc = null

/obj/screen/perdition_sky_exposure
	screen_loc = "CENTER"
	plane = BASE_LIGHTING_PLANE
	layer = PERDITION_SKY_EXPOSURE_LAYER
	mouse_opacity = 0
	appearance_flags = PIXEL_SCALE
	alpha = 0

/obj/screen/perdition_sky_exposure/New()
	..()
	icon = EnvWhiteIcon()

/proc/PerditionSkyBoot()
	spawn(60)
		while(!_dn_setup_done)
			sleep(10)
		PerditionSkyFeathersBuild()
		PerditionSkyOccludersBuild()
		PerditionSkyLoopStart()
	return 1

/proc/PerditionSkySmooth(t)
	t = clamp(t, 0, 1)
	return t * t * (3 - 2 * t)

/proc/PerditionSkyY(c)
	var/list/n = _FxRGB(c)
	if(!n)
		return 255
	return 0.299 * n[1] + 0.587 * n[2] + 0.114 * n[3]

/proc/PerditionSkyPhaseColor(p)
	var/key = "[perdition_sky_serial]:[round(p, 0.0005)]"
	if(key == perdition_sky_cache_key && perdition_sky_cache_col)
		return perdition_sky_cache_col
	. = PerditionSkyCompute(p)
	perdition_sky_cache_key = key
	perdition_sky_cache_col = .

/proc/PerditionSkyElevation(p)
	var/rise = glob.PERDITION_SUN_RISE_PHASE
	var/span = clamp(glob.PERDITION_SUN_DAY_SPAN, 0.05, 0.95)
	var/ps = p - rise
	ps -= floor(ps)
	if(ps <= span)
		return glob.PERDITION_SUN_NOON_ELEVATION * sin(ps / span * 180)
	return 0

/proc/PerditionSkyCompute(p)
	var/rise = glob.PERDITION_SUN_RISE_PHASE
	var/span = clamp(glob.PERDITION_SUN_DAY_SPAN, 0.05, 0.95)
	var/ps = p - rise
	ps -= floor(ps)
	var/day = glob.DAY_EXPOSURE_COLOR
	if(ps <= span)
		var/da = ps / span
		var/el = glob.PERDITION_SUN_NOON_ELEVATION * sin(da * 180)
		var/morning = da < 0.5
		var/hi = max(1, glob.PERDITION_SKY_HIGH_ELEVATION)
		var/lo = clamp(glob.PERDITION_SKY_LOW_ELEVATION, 0.5, hi - 0.5)
		if(el >= hi)
			return day
		var/low_key = morning ? glob.PERDITION_SKY_MORNING : glob.PERDITION_SKY_GOLDEN
		if(el >= lo)
			return DnLerp(low_key, day, PerditionSkySmooth((el - lo) / (hi - lo)))
		var/horizon = morning ? glob.PERDITION_SKY_SUNRISE : glob.PERDITION_SKY_SUNSET
		return DnLerp(horizon, low_key, PerditionSkySmooth(el / lo))
	var/tw = max(0.001, glob.PERDITION_SKY_TWILIGHT_PHASE)
	var/after = ps - span
	var/before = 1 - ps
	var/night = glob.PERDITION_SKY_NIGHT
	if(after < tw && after <= before)
		var/t = after / tw
		if(t < 0.5)
			return DnLerp(glob.PERDITION_SKY_SUNSET, glob.PERDITION_SKY_DUSK, PerditionSkySmooth(t * 2))
		return DnLerp(glob.PERDITION_SKY_DUSK, night, PerditionSkySmooth(t * 2 - 1))
	if(before < tw)
		var/t = before / tw
		if(t < 0.5)
			return DnLerp(glob.PERDITION_SKY_SUNRISE, glob.PERDITION_SKY_DAWN, PerditionSkySmooth(t * 2))
		return DnLerp(glob.PERDITION_SKY_DAWN, night, PerditionSkySmooth(t * 2 - 1))
	return night

/proc/PerditionSkyRetint(c, tint, w, k)
	var/list/n = _FxRGB(c)
	var/list/t = _FxRGB(tint)
	if(!n)
		return c
	if(!t)
		t = list(255, 255, 255)
	var/y = 0.299 * n[1] + 0.587 * n[2] + 0.114 * n[3]
	var/ty = max(1, 0.299 * t[1] + 0.587 * t[2] + 0.114 * t[3])
	var/list/o = list()
	for(var/i = 1 to 3)
		o += n[i] + (t[i] / ty * y - n[i]) * w
	var/oy = max(0.001, 0.299 * o[1] + 0.587 * o[2] + 0.114 * o[3])
	var/s = k * y / oy
	return rgb(clamp(round(o[1] * s), 0, 255), clamp(round(o[2] * s), 0, 255), clamp(round(o[3] * s), 0, 255))

/proc/PerditionSkyIndoorColor(skycol)
	var/dk = DnDarknessFrac()
	var/k = DnLerpNum(glob.PERDITION_SKY_INDOOR_DAY, glob.PERDITION_SKY_INDOOR_NIGHT, dk)
	var/w = DnLerpNum(glob.PERDITION_SKY_INDOOR_WARMTH_DAY, glob.PERDITION_SKY_INDOOR_WARMTH_NIGHT, dk)
	return PerditionSkyRetint(skycol, glob.PERDITION_SKY_INDOOR_TINT, w, k)

/proc/PerditionSkyMaxColor(list/cols)
	var/r = 0
	var/g = 0
	var/b = 0
	for(var/c in cols)
		var/list/n = _FxRGB(c)
		if(!n)
			continue
		r = max(r, n[1])
		g = max(g, n[2])
		b = max(b, n[3])
	return rgb(r, g, b)

/proc/PerditionSkyBloomAmbient(client/C, area/A, sky)
	var/list/cols = list()
	var/skycol = (A && A.sees_sky) ? PerditionSkyOpenColor(A, sky) : sky
	if(A && A.dark_cave)
		cols += glob.LIGHT_CAVE_COLOR
		if(C && C.hd2d_indoor_seen)
			cols += DnIndoorColor(sky)
		if(C && C.hd2d_sky_seen)
			cols += sky
	else
		cols += skycol
		if(A && A.dn_indoor)
			cols += DnIndoorColor(sky)
	var/amb = PerditionSkyMaxColor(cols)
	if(C && C.perdition_sky_glare > 1 && world.time < C.perdition_sky_glare_until)
		var/list/n = _FxRGB(amb)
		var/g = C.perdition_sky_glare
		amb = rgb(clamp(round(n[1] * g), 0, 255), clamp(round(n[2] * g), 0, 255), clamp(round(n[3] * g), 0, 255))
	return amb

/proc/PerditionSkyKind(area/A)
	if(!A)
		return ""
	if(A.dark_cave)
		return "cave"
	if(A.dn_indoor)
		return "indoor"
	if(A.sees_sky && A.icon == EnvWhiteIcon())
		return "sky:[A.dn_fixed]:[A.zone_moon]"
	return ""

/proc/PerditionSkyFeather(area/B, state)
	var/key = "[ref(B)]:[state]"
	var/obj/perdition_sky_feather/F = perdition_sky_feathers[key]
	if(!F)
		F = new
		F.icon_state = state
		F.src_area = B
		F.color = B.color
		perdition_sky_feathers[key] = F
	return F

/proc/PerditionSkyFeatherAdd(turf/T, area/B, state)
	if(!T || !B)
		return
	var/obj/perdition_sky_feather/F = PerditionSkyFeather(B, state)
	var/list/L = perdition_sky_feathered[T]
	if(!L)
		L = list()
		perdition_sky_feathered[T] = L
	if(F in L)
		return
	L += F
	T.vis_contents += F

/proc/PerditionSkyDirState(d)
	switch(d)
		if(NORTH)
			return "n"
		if(SOUTH)
			return "s"
		if(EAST)
			return "e"
		if(WEST)
			return "w"
		if(NORTHEAST)
			return "ne"
		if(NORTHWEST)
			return "nw"
		if(SOUTHEAST)
			return "se"
		if(SOUTHWEST)
			return "sw"
	return null

/proc/PerditionSkyFeatherArea(area/A)
	if(!A)
		return
	var/ka = PerditionSkyKind(A)
	if(!ka)
		return
	var/list/cards = list(NORTH, SOUTH, EAST, WEST)
	var/list/diags = list(NORTHEAST, NORTHWEST, SOUTHEAST, SOUTHWEST)
	for(var/turf/T in A)
		for(var/d in cards)
			var/turf/N = get_step(T, d)
			if(!N)
				continue
			var/area/B = N.loc
			if(!B || B == A)
				continue
			var/kb = PerditionSkyKind(B)
			if(!kb || kb == ka)
				continue
			PerditionSkyFeatherAdd(T, B, PerditionSkyDirState(d))
			PerditionSkyFeatherAdd(N, A, PerditionSkyDirState(turn(d, 180)))
			perdition_sky_feather_turfs++
		for(var/d in diags)
			var/turf/D = get_step(T, d)
			if(!D)
				continue
			var/area/B = D.loc
			if(!B || B == A)
				continue
			var/kb = PerditionSkyKind(B)
			if(!kb || kb == ka)
				continue
			var/turf/O1 = get_step(T, d & (NORTH | SOUTH))
			var/turf/O2 = get_step(T, d & (EAST | WEST))
			var/area/A1 = O1 ? O1.loc : null
			var/area/A2 = O2 ? O2.loc : null
			if(A1 != B && A2 != B)
				PerditionSkyFeatherAdd(T, B, PerditionSkyDirState(d))
			if(A1 != A && A2 != A)
				PerditionSkyFeatherAdd(D, A, PerditionSkyDirState(turn(d, 180)))
		if(world.tick_usage > 60)
			sleep(world.tick_lag)

/proc/PerditionSkyFeathersBuild()
	if(!_dn_setup_done)
		return
	perdition_sky_feather_dirty = 1
	if(perdition_sky_feather_busy)
		return
	perdition_sky_feather_busy = 1
	spawn(5)
		while(perdition_sky_feather_dirty)
			perdition_sky_feather_dirty = 0
			PerditionSkyFeathersBuildNow()
		perdition_sky_feather_busy = 0

/proc/PerditionSkyFeathersBuildNow()
	PerditionSkyFeathersClear()
	var/pass = ++perdition_sky_feather_pass
	var/t0 = world.timeofday
	perdition_sky_feather_turfs = 0
	var/list/todo = list()
	todo |= _dn_indoor_areas
	todo |= _dn_cave_areas
	for(var/area/A in _dn_sky_areas)
		if(A.dn_fixed || A.zone_moon)
			todo |= A
	for(var/area/A in todo)
		if(pass != perdition_sky_feather_pass)
			return
		PerditionSkyFeatherArea(A)
	PerditionSkySkylightsBuild()
	PerditionSkyFeathersSync(0)
	perdition_sky_feather_ms = (world.timeofday - t0) * 100

/proc/PerditionSkyOpenColor(area/A, skycol)
	if(!A || !glob || !glob.DAY_NIGHT)
		return skycol
	if(A.dn_fixed == "indoor")
		return glob.DAY_EXPOSURE_COLOR
	if(A.zone_moon)
		return glob.PERDITION_SKY_FULL_MOON
	var/p = DnFixedPhase(A.dn_fixed)
	return (p < 0) ? skycol : PerditionSkyPhaseColor(p)

/proc/PerditionSkySkylightHost(area/B)
	if(!B || !B.sees_sky || B.dark_cave || B.dn_indoor)
		return null
	if(length(B.contents) > glob.PERDITION_SKY_GAP_MAX_TILES * 2)
		return null
	var/n = 0
	var/list/hosts = list()
	var/edges = 0
	for(var/turf/T in B)
		n++
		if(n > glob.PERDITION_SKY_GAP_MAX_TILES)
			return null
		for(var/d in list(NORTH, SOUTH, EAST, WEST))
			var/turf/N = get_step(T, d)
			if(!N || N.loc == B)
				continue
			edges++
			var/area/I = N.loc
			if(I && I.dn_indoor)
				hosts[I] = hosts[I] + 1
	if(!edges)
		return null
	var/area/best
	var/bn = 0
	for(var/area/I in hosts)
		if(hosts[I] > bn)
			bn = hosts[I]
			best = I
	if(bn < edges * glob.PERDITION_SKY_GAP_ENCLOSED)
		return null
	return best

/proc/PerditionSkyGapObj(area/B, a)
	var/step = 0.05
	var/q = clamp(round(a / step) * step, step, 1)
	var/key = "[ref(B)]:[q]"
	var/obj/perdition_sky_gap/G = perdition_sky_gap_objs[key]
	if(!G)
		G = new
		G.src_area = B
		G.alpha = round(q * 255)
		G.color = PerditionSkyOpenColor(B, DnColorNow())
		var/half = PERDITION_SKY_OCCLUDE_PX / 2
		var/sc = world.icon_size * 2 / PERDITION_SKY_OCCLUDE_PX
		G.transform = matrix(sc, 0, world.icon_size / 2 - half, 0, sc, world.icon_size / 2 - half)
		perdition_sky_gap_objs[key] = G
	return G

/proc/PerditionSkySkylightLight(area/B, area/I)
	var/list/opening = list()
	var/x1 = 1e9
	var/y1 = 1e9
	var/x2 = -1
	var/y2 = -1
	var/z = 0
	for(var/turf/T in B)
		opening += T
		x1 = min(x1, T.x)
		y1 = min(y1, T.y)
		x2 = max(x2, T.x)
		y2 = max(y2, T.y)
		z = T.z
	if(!opening.len)
		return
	var/h = max(0.5, glob.PERDITION_SKY_GAP_HEIGHT)
	var/R = glob.PERDITION_SKY_GAP_SPREAD
	for(var/y = y1 - R, y <= y2 + R, y++)
		for(var/x = x1 - R, x <= x2 + R, x++)
			var/turf/T = locate(x, y, z)
			if(!T || (T.loc != B && T.loc != I))
				continue
			var/v = 0
			for(var/turf/O in opening)
				var/r2 = (O.x - x) * (O.x - x) + (O.y - y) * (O.y - y)
				v += h * h / (3.14159 * (r2 + h * h) * (r2 + h * h))
			var/a = min(1, v * glob.PERDITION_SKY_GAP_GAIN)
			if(a < 0.03)
				continue
			var/obj/perdition_sky_gap/G = PerditionSkyGapObj(B, a)
			T.vis_contents += G
			perdition_sky_gap_turfs[T] = G

/proc/PerditionSkySkylightsBuild()
	var/list/cands = list()
	for(var/area/I in _dn_indoor_areas)
		for(var/turf/T in I)
			for(var/d in list(NORTH, SOUTH, EAST, WEST))
				var/turf/N = get_step(T, d)
				var/area/B = N ? N.loc : null
				if(B && B != I && B.sees_sky)
					cands |= B
			if(world.tick_usage > 60)
				sleep(world.tick_lag)
	for(var/area/B in cands)
		var/area/I = PerditionSkySkylightHost(B)
		if(!I)
			continue
		perdition_sky_skylights[B] = I
		B.color = DnAreaSkyColor(B, DnColorNow())
		PerditionSkySkylightLight(B, I)

/proc/PerditionSkySkylightsClear()
	for(var/turf/T in perdition_sky_gap_turfs)
		T.vis_contents -= perdition_sky_gap_turfs[T]
	perdition_sky_gap_turfs = list()
	for(var/k in perdition_sky_gap_objs)
		var/obj/perdition_sky_gap/G = perdition_sky_gap_objs[k]
		if(G)
			G.src_area = null
	perdition_sky_gap_objs = list()
	perdition_sky_skylights = list()

/proc/PerditionSkyFeathersClear()
	PerditionSkySkylightsClear()
	for(var/turf/T in perdition_sky_feathered)
		var/list/L = perdition_sky_feathered[T]
		if(L)
			T.vis_contents -= L
	perdition_sky_feathered = list()
	for(var/k in perdition_sky_feathers)
		var/obj/perdition_sky_feather/F = perdition_sky_feathers[k]
		if(F)
			F.src_area = null
	perdition_sky_feathers = list()

/proc/PerditionSkyFeathersSync(time = 0)
	PerditionSkyFarSync(time)
	for(var/k in perdition_sky_feathers)
		var/obj/perdition_sky_feather/F = perdition_sky_feathers[k]
		if(!F || !F.src_area)
			continue
		var/c = F.src_area.color
		if(!c)
			c = "#ffffff"
		if(F.color == c)
			continue
		if(time > 0)
			animate(F, color = c, time = time)
		else
			animate(F)
			F.color = c
	var/sky = DnColorNow()
	for(var/k in perdition_sky_gap_objs)
		var/obj/perdition_sky_gap/G = perdition_sky_gap_objs[k]
		if(!G || !G.src_area)
			continue
		var/c = PerditionSkyOpenColor(G.src_area, sky)
		if(G.color == c)
			continue
		if(time > 0)
			animate(G, color = c, time = time)
		else
			animate(G)
			G.color = c

/proc/PerditionSkyShadeMatrix(v)
	var/list/b = _FxRGB(glob.PERDITION_SKY_BOUNCE)
	if(!b)
		b = list(128, 128, 128)
	v = clamp(v, 0, 1)
	var/vr = min(1, v + (1 - v) * b[1] / 255)
	var/vg = min(1, v + (1 - v) * b[2] / 255)
	var/vb = min(1, v + (1 - v) * b[3] / 255)
	return list(1 - vr, 0, 0, 0, 0, 1 - vg, 0, 0, 0, 0, 1 - vb, 0, 0, 0, 0, 1, vr, vg, vb, 0)

/proc/PerditionSkyCanopyWanted(obj/O)
	if(!O || !isturf(O.loc) || O.gfx_transient_visual)
		return 0
	var/area/A = O.loc.loc
	if(!A || !A.sees_sky)
		return 0
	var/pr = SurfaceProfileOf(O)
	return pr == "tree" || pr == "canopy"

/proc/PerditionSkyOccluderFor(obj/O)
	var/datum/perdition_caster/C = PerditionCasterOf(O)
	if(!C || !C.shape || C.shape.no_cast)
		return null
	var/datum/perdition_shape/S = C.shape
	if(S.bx1 < 0 || S.bx2 < S.bx1)
		return null
	var/hw = (S.bx2 - S.bx1 + 1) / 2
	if(hw * 2 < glob.PERDITION_SKY_CANOPY_MIN_PX)
		return null
	var/rx = hw * glob.PERDITION_SKY_CANOPY_SPREAD
	var/ry = rx * glob.PERDITION_SKY_CANOPY_FLAT
	var/cx = (C.foot_x1 + C.foot_x2) / 2 - O.pixel_x
	var/cy = C.baseline - O.pixel_y - ry * 0.25
	var/half = PERDITION_SKY_OCCLUDE_PX / 2
	var/key = "[round(rx)]:[round(ry)]:[round(cx)]:[round(cy)]"
	var/obj/perdition_sky_occluder/K = perdition_sky_occluders[key]
	if(!K)
		K = new
		K.color = PerditionSkyShadeMatrix(glob.PERDITION_SKY_CANOPY_SKY)
		K.transform = matrix(rx / half, 0, cx - half, 0, ry / half, cy - half)
		perdition_sky_occluders[key] = K
	return K

/proc/PerditionSkyOccluderAttach(obj/O)
	if(!O || perdition_sky_occluded[O])
		return
	if(!PerditionSkyCanopyWanted(O))
		if(isturf(O.loc))
			perdition_sky_occluded[O] = 1
		return
	var/obj/perdition_sky_occluder/K = PerditionSkyOccluderFor(O)
	if(!K)
		perdition_sky_occluded[O] = 1
		return
	perdition_sky_occluded[O] = K
	O.vis_contents += K

/proc/PerditionSkyOccludersBuild()
	set waitfor = 0
	for(var/obj/O in perdition_sun_casters)
		PerditionSkyOccluderAttach(O)
		if(world.tick_usage > 60)
			sleep(world.tick_lag)

/proc/PerditionSkyOpenness(turf/T)
	var/lt = PerditionTerrainLevel(T)
	if(lt < 0)
		return 1
	var/R = max(1, glob.PERDITION_SKY_TERRAIN_REACH)
	var/list/best = list(0, 0, 0, 0, 0, 0, 0, 0)
	var/any = 0
	for(var/dy = -R, dy <= R + 4, dy++)
		for(var/dx = -R, dx <= R, dx++)
			if(!dx && !dy)
				continue
			var/turf/N = locate(T.x + dx, T.y + dy, T.z)
			if(!N)
				continue
			var/ln = PerditionTerrainLevel(N)
			if(ln <= lt)
				continue
			var/h = ln - lt
			var/wy = dy - h
			var/d = max(0.5, sqrt(dx * dx + wy * wy))
			if(d > R)
				continue
			var/s = h / sqrt(h * h + d * d)
			var/sec = (round(arctan(dx, wy) / 45) % 8 + 8) % 8 + 1
			if(s > best[sec])
				best[sec] = s
				any = 1
	if(!any)
		return 1
	var/o = 0
	for(var/s in best)
		o += s * s
	return max(glob.PERDITION_SKY_TERRAIN_FLOOR, 1 - o / 8)

/proc/PerditionSkyTerrainObj(v)
	var/step = max(0.01, glob.PERDITION_SKY_TERRAIN_STEP)
	var/q = round(v / step) * step
	var/key = "[q]"
	var/obj/perdition_sky_occluder/K = perdition_sky_terrain_objs[key]
	if(!K)
		K = new
		K.icon_state = "tent"
		K.color = PerditionSkyShadeMatrix(q)
		var/half = PERDITION_SKY_OCCLUDE_PX / 2
		var/sc = world.icon_size * 2 / PERDITION_SKY_OCCLUDE_PX
		K.transform = matrix(sc, 0, world.icon_size / 2 - half, 0, sc, world.icon_size / 2 - half)
		perdition_sky_terrain_objs[key] = K
	return K

/proc/PerditionSkyChunkKey(z, cx, cy)
	return "[z]:[cx]:[cy]"

/proc/PerditionSkyNearChunks(client/C)
	var/list/out = list()
	var/turf/T = PerditionSkyAnchorTurf(C)
	if(!T)
		return out
	var/cx = floor((T.x - 1) / HD2D_CHUNK)
	var/cy = floor((T.y - 1) / HD2D_CHUNK)
	for(var/dy = -1 to 1)
		for(var/dx = -1 to 1)
			if(cx + dx >= 0 && cy + dy >= 0)
				out += list(list(T.z, cx + dx, cy + dy))
	return out

/proc/PerditionSkyTerrainVer(z)
	var/v = perditionTerrainZVer["[z]"]
	return v ? v : 0

/proc/PerditionSkyTerrainChunk(z, cx, cy)
	var/key = PerditionSkyChunkKey(z, cx, cy)
	var/zv = PerditionSkyTerrainVer(z)
	var/list/have = perdition_sky_terrain_chunks[key]
	if(have && have["ver"] == zv)
		return
	if(have)
		PerditionSkyTerrainDrop(key)
	var/t0 = world.timeofday
	var/list/touched = list()
	var/list/rec = list("ver" = zv, "turfs" = touched)
	perdition_sky_terrain_chunks[key] = rec
	var/x0 = cx * HD2D_CHUNK + 1
	var/y0 = cy * HD2D_CHUNK + 1
	for(var/y = y0, y < y0 + HD2D_CHUNK, y++)
		for(var/x = x0, x < x0 + HD2D_CHUNK, x++)
			var/turf/T = locate(x, y, z)
			if(!T)
				continue
			var/area/A = T.loc
			if(!A || !A.sees_sky || T.density)
				continue
			var/v = PerditionSkyOpenness(T)
			if(v >= 1 - glob.PERDITION_SKY_TERRAIN_STEP / 2)
				continue
			var/obj/perdition_sky_occluder/K = PerditionSkyTerrainObj(v)
			T.vis_contents += K
			touched[T] = K
		if(world.tick_usage > 60)
			sleep(world.tick_lag)
			if(perdition_sky_terrain_chunks[key] != rec)
				return
	rec["done"] = 1
	perdition_sky_terrain_turfs += touched.len
	perdition_sky_terrain_ms += (world.timeofday - t0) * 100

/proc/PerditionSkyTerrainDrop(key)
	var/list/rec = perdition_sky_terrain_chunks[key]
	if(rec)
		var/list/touched = rec["turfs"]
		for(var/turf/T in touched)
			T.vis_contents -= touched[T]
	perdition_sky_terrain_chunks -= key

/proc/PerditionSkyTerrainNear(client/C)
	for(var/list/k in PerditionSkyNearChunks(C))
		PerditionSkyTerrainChunk(k[1], k[2], k[3])

/proc/PerditionSkyFarColor()
	if(!glob || !glob.DAY_NIGHT)
		return "#000000"
	var/dk = DnDarknessFrac()
	var/k = max(0, glob.PERDITION_SKY_FAR_FILL) * dk * (1 - clamp(MoonEventK() / max(0.01, dk), 0, 1))
	var/list/n = _FxRGB(glob.PERDITION_SKY_NIGHT)
	if(!n || k <= 0)
		return "#000000"
	return rgb(clamp(round(n[1] * k), 0, 255), clamp(round(n[2] * k), 0, 255), clamp(round(n[3] * k), 0, 255))

/proc/PerditionSkyFarScale(c, q)
	var/list/n = _FxRGB(c)
	if(!n)
		return "#000000"
	return rgb(round(n[1] * q), round(n[2] * q), round(n[3] * q))

/proc/PerditionSkyFarObj(q)
	var/key = "[q]"
	var/obj/perdition_sky_gap/G = perdition_sky_far_objs[key]
	if(!G)
		G = new
		G.blend_mode = BLEND_ADD
		G.layer = PERDITION_SKY_FAR_LAYER
		G.color = PerditionSkyFarScale(perdition_sky_far_color ? perdition_sky_far_color : PerditionSkyFarColor(), q)
		var/half = PERDITION_SKY_OCCLUDE_PX / 2
		var/sc = world.icon_size * 2 / PERDITION_SKY_OCCLUDE_PX
		G.transform = matrix(sc, 0, world.icon_size / 2 - half, 0, sc, world.icon_size / 2 - half)
		perdition_sky_far_objs[key] = G
	return G

/proc/PerditionSkyFarSync(time = 0)
	var/c = PerditionSkyFarColor()
	if(c == perdition_sky_far_color)
		return
	perdition_sky_far_color = c
	for(var/k in perdition_sky_far_objs)
		var/obj/perdition_sky_gap/G = perdition_sky_far_objs[k]
		if(!G)
			continue
		var/to_col = PerditionSkyFarScale(c, text2num(k))
		if(time > 0)
			animate(G, color = to_col, time = time)
		else
			animate(G)
			G.color = to_col

/proc/PerditionSkyFarPoints(z, x1, y1, x2, y2)
	var/list/pts = list()
	for(var/datum/lightsource/L in _light_sources)
		var/turf/s = LightSrcTurf(L)
		if(!s || s.z != z || s.x < x1 || s.x > x2 || s.y < y1 || s.y > y2)
			continue
		var/datum/perdition_light/P = L.perdition_model
		if(istype(P) && P.ground)
			pts += list(list(P.gx, P.gy))
		else
			pts += list(list(s.x + 0.5 + L.off_x / world.icon_size, s.y + 0.5))
	return pts

/proc/PerditionSkyFarVer()
	return "[length(_light_sources)]:[glob.PERDITION_SKY_FAR_NEAR]:[glob.PERDITION_SKY_FAR_FULL]"

/proc/PerditionSkyFarChunk(z, cx, cy)
	var/key = PerditionSkyChunkKey(z, cx, cy)
	var/list/have = perdition_sky_far_chunks[key]
	if(have && have["ver"] == perdition_sky_far_ver)
		return
	if(have)
		PerditionSkyFarDrop(key)
	var/list/touched = list()
	var/list/rec = list("ver" = perdition_sky_far_ver, "turfs" = touched)
	perdition_sky_far_chunks[key] = rec
	var/x0 = cx * HD2D_CHUNK + 1
	var/y0 = cy * HD2D_CHUNK + 1
	var/reach = ceil(max(glob.PERDITION_SKY_FAR_FULL, glob.PERDITION_SKY_FAR_NEAR)) + 1
	var/list/pts = PerditionSkyFarPoints(z, x0 - reach, y0 - reach, x0 + HD2D_CHUNK + reach, y0 + HD2D_CHUNK + reach)
	var/r0 = glob.PERDITION_SKY_FAR_NEAR
	var/r1 = max(r0 + 0.1, glob.PERDITION_SKY_FAR_FULL)
	for(var/y = y0, y < y0 + HD2D_CHUNK, y++)
		for(var/x = x0, x < x0 + HD2D_CHUNK, x++)
			var/turf/T = locate(x, y, z)
			if(!T)
				continue
			var/area/A = T.loc
			if(!A || !A.sees_sky || A.dn_fixed || A.zone_moon || A.icon != EnvWhiteIcon() || perdition_sky_skylights[A])
				continue
			var/d = 1e9
			for(var/list/p in pts)
				var/ddx = x + 0.5 - p[1]
				var/ddy = y + 0.5 - p[2]
				d = min(d, sqrt(ddx * ddx + ddy * ddy))
			var/w = PerditionSkySmooth((d - r0) / (r1 - r0))
			var/q = round(w * 10) / 10
			if(q < 0.1)
				continue
			var/obj/perdition_sky_gap/G = PerditionSkyFarObj(q)
			T.vis_contents += G
			touched[T] = G
		if(world.tick_usage > 60)
			sleep(world.tick_lag)
			if(perdition_sky_far_chunks[key] != rec)
				return
	rec["done"] = 1

/proc/PerditionSkyFarDrop(key)
	var/list/rec = perdition_sky_far_chunks[key]
	if(rec)
		var/list/touched = rec["turfs"]
		for(var/turf/T in touched)
			T.vis_contents -= touched[T]
	perdition_sky_far_chunks -= key

/proc/PerditionSkyFarNear(client/C)
	perdition_sky_far_ver = PerditionSkyFarVer()
	for(var/list/k in PerditionSkyNearChunks(C))
		PerditionSkyFarChunk(k[1], k[2], k[3])

/proc/PerditionSkyNearPending(client/C)
	. = 0
	var/fv = PerditionSkyFarVer()
	for(var/list/k in PerditionSkyNearChunks(C))
		var/key = PerditionSkyChunkKey(k[1], k[2], k[3])
		var/list/t = perdition_sky_terrain_chunks[key]
		if(!t || !t["done"] || t["ver"] != PerditionSkyTerrainVer(k[1]))
			.++
		var/list/f = perdition_sky_far_chunks[key]
		if(!f || !f["done"] || f["ver"] != fv)
			.++

/proc/PerditionSkyExposureEnsure(client/C)
	if(!C)
		return null
	if(!C.perdition_sky_exposure)
		C.perdition_sky_exposure = new
		C.screen += C.perdition_sky_exposure
	if(C.gfx_screen_cover_w > 0)
		GfxScaleScreenOverlay(C.perdition_sky_exposure, C.gfx_screen_cover_w, C.gfx_screen_cover_h)
	return C.perdition_sky_exposure

/proc/PerditionSkyAnchorTurf(client/C)
	var/atom/anchor = GfxViewAnchor(C)
	return anchor ? get_turf(anchor) : null

/proc/PerditionSkySpaceOf(client/C)
	var/turf/T = PerditionSkyAnchorTurf(C)
	return T ? T.loc : null

/proc/PerditionSkyTerrainQueuedOn(z)
	var/n = length(perditionTerrainDirty)
	if(!n)
		return 0
	if(perdition_sky_dirty_zs_at != world.time || perdition_sky_dirty_zs_len != n)
		perdition_sky_dirty_zs_at = world.time
		perdition_sky_dirty_zs_len = n
		perdition_sky_dirty_zs = list()
		for(var/turf/T in perditionTerrainDirty)
			perdition_sky_dirty_zs["[T.z]"] = 1
	return perdition_sky_dirty_zs["[z]"] ? 1 : 0

/proc/PerditionSkyClientState(client/C)
	var/area/A = PerditionSkySpaceOf(C)
	var/space = PerditionSkyKind(A)
	return list(A, space, space ? PerditionSkyY(A.color) : -1)

/proc/PerditionSkyClientSettled(client/C)
	if(!C || !C.mob)
		return 1
	var/list/s = PerditionSkyClientState(C)
	var/turf/E = PerditionSkyAnchorTurf(C)
	if(C.perdition_sky_space != s[2] || C.perdition_sky_exposure || perdition_sky_feather_busy || (E && PerditionSkyTerrainQueuedOn(E.z)))
		return 0
	return !PerditionSkyNearPending(C)

/proc/PerditionSkyPrimeClient(client/C)
	if(!C || !C.mob)
		return
	var/list/s = PerditionSkyClientState(C)
	C.perdition_sky_space = s[2]
	C.perdition_sky_space_y = s[3]
	var/obj/screen/perdition_sky_exposure/O = C.perdition_sky_exposure
	if(O)
		animate(O)
		C.screen -= O
		C.perdition_sky_exposure = null
	C.perdition_sky_glare = 1
	C.perdition_sky_glare_until = 0
	spawn()
		PerditionSkyPrimeFollow(C)

/proc/PerditionSkyPrimeFollow(client/C)
	var/until = world.time + glob.PERDITION_SKY_PRIME_FOLLOW_DS
	while(C && C.mob && world.time <= until)
		var/turf/E = PerditionSkyAnchorTurf(C)
		if(PerditionSkyNearPending(C))
			PerditionSkyTerrainNear(C)
			PerditionSkyFarNear(C)
		else if(!perdition_sky_feather_busy && !(E && PerditionSkyTerrainQueuedOn(E.z)))
			return
		sleep(1)

/proc/PerditionSkyClientTick(client/C)
	if(!C || !C.mob)
		return
	var/list/s = PerditionSkyClientState(C)
	var/area/A = s[1]
	var/space = s[2]
	var/y = s[3]
	if(isnull(C.perdition_sky_space))
		C.perdition_sky_space = space
		C.perdition_sky_space_y = y
		return
	if(space == C.perdition_sky_space)
		if(y > 0)
			C.perdition_sky_space_y = y
		return
	var/old = C.perdition_sky_space_y
	C.perdition_sky_space = space
	C.perdition_sky_space_y = y
	if(old <= 0 || y <= 0)
		return
	if(world.time < C.perdition_sky_adapt_at + glob.PERDITION_SKY_ADAPT_GAP_DS)
		return
	C.perdition_sky_adapt_at = world.time
	PerditionSkyAdapt(C, y / old, A)

/proc/PerditionSkyAdapt(client/C, r, area/A)
	var/obj/screen/perdition_sky_exposure/O = PerditionSkyExposureEnsure(C)
	if(!O)
		return
	var/start = world.time
	var/span = 0
	if(r < 0.92)
		var/e = clamp(sqrt(r), glob.PERDITION_SKY_ADAPT_MIN, 1)
		var/v = round(e * 255)
		span = glob.PERDITION_SKY_ADAPT_DARK_DS
		animate(O)
		O.blend_mode = BLEND_MULTIPLY
		O.color = rgb(v, v, v)
		O.alpha = 255
		animate(O, color = "#ffffff", time = span, easing = SINE_EASING)
		C.perdition_sky_glare = 1
	else if(r > 1.08)
		var/g = clamp(1 + (r - 1) * glob.PERDITION_SKY_GLARE_GAIN, 1, glob.PERDITION_SKY_GLARE_MAX)
		var/list/n = _FxRGB(A ? A.color : null)
		if(!n)
			n = list(255, 255, 255)
		span = glob.PERDITION_SKY_ADAPT_BRIGHT_DS
		animate(O)
		O.blend_mode = BLEND_ADD
		O.color = rgb(round(n[1] * (g - 1)), round(n[2] * (g - 1)), round(n[3] * (g - 1)))
		O.alpha = 255
		animate(O, color = "#000000", time = span, easing = SINE_EASING)
		C.perdition_sky_glare = g
		C.perdition_sky_glare_until = world.time + span
	else
		return
	C.perdition_sky_adapt_at = start
	spawn(span + 2)
		if(C && C.perdition_sky_adapt_at == start && C.perdition_sky_exposure)
			C.screen -= C.perdition_sky_exposure
			C.perdition_sky_exposure = null

/proc/PerditionSkyLoopStart()
	if(perdition_sky_loop_on)
		return
	perdition_sky_loop_on = 1
	spawn(0)
		_PerditionSkyLoop()

/proc/_PerditionSkyLoop()
	set background = 1
	while(1)
		perdition_sky_ticks++
		for(var/client/C)
			PerditionSkyClientTick(C)
		if(!(perdition_sky_ticks % 5))
			PerditionSkyFeathersSync(15)
		if(!(perdition_sky_ticks % 25))
			for(var/obj/O in perdition_sun_casters)
				if(!perdition_sky_occluded[O])
					PerditionSkyOccluderAttach(O)
		if(perdition_sky_ticks % 10 == 1)
			for(var/client/C)
				if(C.mob)
					spawn(0)
						PerditionSkyTerrainNear(C)
						PerditionSkyFarNear(C)
		sleep(4)

/mob/Admin2/verb/Perdition_Sky_Info()
	set category = "Perdition Lighting Engine"
	set name = "Perdition Sky Info"
	var/turf/T = get_turf(src)
	var/area/A = T ? T.loc : null
	var/p = DnPhase()
	src << "Perdition Sky: phase [round(p, 0.001)], sun elevation [round(PerditionSkyElevation(p), 0.1)], clock sky [DnColorNow()], here [A ? "[A.type] ([PerditionSkyKind(A)]) [A.color]" : "none"], indoor [DnIndoorColor(DnColorNow())], cave [glob.LIGHT_CAVE_COLOR], moon k [round(MoonEventK(), 0.01)], light dark [round(LightDarkFrac(T), 0.01)], paint ceiling [LightPaintCeiling(LightAmbientRGB(T))], bloom [client ? client.hd2d_bloom_t : 0], feathers [perdition_sky_feathers.len] on [perdition_sky_feathered.len] turfs ([round(perdition_sky_feather_ms)] ms), occluders [perdition_sky_occluders.len] on [perdition_sky_occluded.len] props, terrain sky shade [perdition_sky_terrain_turfs] turfs in [perdition_sky_terrain_chunks.len] chunks ([round(perdition_sky_terrain_ms)] ms), openness here [T ? round(PerditionSkyOpenness(T), 0.01) : "-"]."
