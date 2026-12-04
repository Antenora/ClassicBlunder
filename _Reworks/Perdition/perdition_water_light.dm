globalTracker
	var/tmp
		PERDITION_WATER_LIGHT_GAIN = 1.4
		PERDITION_WATER_HALO = 1
		PERDITION_WATER_STREAK = 1
		PERDITION_WATER_STREAK_WIDTH = 0.3
		PERDITION_WATER_STREAK_WIDTH_PER_HEAD = 0.08
		PERDITION_WATER_STREAK_LENGTH = 0.85
		PERDITION_WATER_CREST_CONTRAST = 3
		PERDITION_WATER_CREST_CUT = 0.38
		list/PERDITION_WATER_CREST_SCALE = list(0.08, 0.12)
		PERDITION_WATER_RIPPLE_CONTRAST = 3
		PERDITION_WATER_RIPPLE_CUT = 0.38
		list/PERDITION_WATER_RIPPLE_SCALE = list(0.1294, 0.1694)
		PERDITION_WATER_HALO_RANGE = 0.45
		PERDITION_WATER_DRIFT_PX = 40
		PERDITION_WATER_DRIFT_DS = 90
		PERDITION_WATER_GLITTER_SUN = 1.2
		PERDITION_WATER_GLITTER_MOON = 0.2
		PERDITION_WATER_GLITTER_CONTRAST = 3
		PERDITION_WATER_GLITTER_CUT = 0.68
		list/PERDITION_WATER_GLITTER_SCALE = list(0.0391, 0.0254)
		PERDITION_WATER_BREAK_CONTRAST = 3
		PERDITION_WATER_BREAK_CUT = 0.68
		list/PERDITION_WATER_BREAK_SCALE = list(0.0625, 0.0391)
		PERDITION_WATER_GLITTER_BLUR = 0
		PERDITION_WATER_PATCH_CONTRAST = 2.2
		PERDITION_WATER_PATCH_CUT = 0.4
		list/PERDITION_WATER_PATCH_SCALE = list(1, 0.625)
		PERDITION_WATER_GLITTER_LOW = 0.3
		PERDITION_WATER_GLITTER_TTL = 300
		PERDITION_WATER_GLITTER_RECHECK = 20

/datum/perdition_light/var/tmp
	obj/perdition_water_light/water_light
	water_key

client/var/tmp
	obj/perdition_water_light_master/perdition_water_light_master
	obj/perdition_water_light_relay/perdition_water_light_relay
	obj/perdition_water_glint_master/perdition_water_glint_master
	obj/perdition_water_glint_relay/perdition_water_glint_relay
	perdition_water_wave_key

/obj/perdition_water_light_master
	plane = PERDITION_WATER_LIGHT_PLANE
	appearance_flags = PLANE_MASTER
	screen_loc = "LEFT,BOTTOM"
	mouse_opacity = 0
	layer = BACKGROUND_LAYER
	render_target = "*perditionwaterlight"

/obj/perdition_water_light_relay
	plane = 0
	screen_loc = "SOUTHWEST"
	layer = PERDITION_WATER_LIGHT_LAYER
	mouse_opacity = 0
	blend_mode = BLEND_ADD
	render_source = "*perditionwaterlight"

/obj/perdition_water_glint_master
	plane = PERDITION_WATER_GLINT_PLANE
	appearance_flags = PLANE_MASTER
	screen_loc = "LEFT,BOTTOM"
	mouse_opacity = 0
	layer = BACKGROUND_LAYER
	render_target = "*perditionwaterglint"

/obj/perdition_water_glint_relay
	plane = 0
	screen_loc = "SOUTHWEST"
	layer = PERDITION_WATER_GLINT_LAYER
	mouse_opacity = 0
	blend_mode = BLEND_ADD
	render_source = "*perditionwaterglint"

/obj/perdition_water_light
	plane = PERDITION_WATER_LIGHT_PLANE
	layer = 1
	blend_mode = BLEND_ADD
	mouse_opacity = 0
	density = 0
	Savable = 0
	gfx_transient_visual = 1
	appearance_flags = KEEP_TOGETHER | KEEP_APART

/obj/perdition_water_layer
	mouse_opacity = 0
	density = 0
	Savable = 0
	gfx_transient_visual = 1
	plane = FLOAT_PLANE
	appearance_flags = KEEP_TOGETHER | RESET_COLOR | RESET_ALPHA

/obj/perdition_water_glitter
	plane = PERDITION_WATER_GLINT_PLANE
	layer = 1
	blend_mode = BLEND_ADD
	mouse_opacity = 0
	density = 0
	Savable = 0
	gfx_transient_visual = 1
	appearance_flags = KEEP_TOGETHER | KEEP_APART
	alpha = 0
	var/tmp
		seen_at = 0
		sky = 1
		checked_at = 0

var/list/perdition_water_glitters = list()
var/list/perdition_water_glitter_dry = list()
var/perdition_water_glitter_k = 0
var/perdition_water_glitter_color = "#ffffff"
var/perdition_water_boot = PerditionWaterBoot()

/proc/PerditionWaterBoot()
	spawn(140)
		_PerditionWaterLoop()
	return 1

/proc/_PerditionWaterLoop()
	set waitfor = 0
	set background = 1
	while(1)
		if(glob && !WorldLoading)
			PerditionWaterSunTick()
			for(var/client/C)
				PerditionWaterClient(C)
			PerditionWaterGlitterSweep()
		sleep(10)

/proc/PerditionWaterWants(client/C)
	return C && GfxReflectionEnabled(C) && PERDITION_WATER_LIGHT_ART

/proc/PerditionWaterClient(client/C)
	if(!C)
		return
	if(!PerditionWaterWants(C))
		if(C.perdition_water_light_relay)
			C.screen -= C.perdition_water_light_relay
			C.perdition_water_light_relay = null
		if(C.perdition_water_light_master)
			C.screen -= C.perdition_water_light_master
			C.perdition_water_light_master = null
		if(C.perdition_water_glint_relay)
			C.screen -= C.perdition_water_glint_relay
			C.perdition_water_glint_relay = null
		if(C.perdition_water_glint_master)
			C.screen -= C.perdition_water_glint_master
			C.perdition_water_glint_master = null
		C.perdition_water_wave_key = null
		return
	if(!C.perdition_water_light_master)
		C.perdition_water_light_master = new
		C.screen += C.perdition_water_light_master
	if(!C.perdition_water_light_relay)
		C.perdition_water_light_relay = new
		C.screen += C.perdition_water_light_relay
		C.perdition_water_wave_key = null
	if(!C.perdition_water_glint_master)
		C.perdition_water_glint_master = new
		C.screen += C.perdition_water_glint_master
	if(!C.perdition_water_glint_relay)
		C.perdition_water_glint_relay = new
		C.perdition_water_glint_relay.filters = list(filter(type = "alpha", render_source = "*gfxwatermask"), filter(type = "alpha", render_source = "*gfxwateroccl", flags = MASK_INVERSE), filter(type = "alpha", render_source = "*perditionshadow", flags = MASK_INVERSE), PerditionStandingFilter())
		C.screen += C.perdition_water_glint_relay
	var/wind_mag = sqrt(C.gfx_env_wind_x * C.gfx_env_wind_x + C.gfx_env_wind_y * C.gfx_env_wind_y)
	var/wetness = C.gfx_env_wetness
	var/key = "q[GfxQualityRank(C)]-w[round(wind_mag, 0.2)]-wet[round(wetness, 0.1)]"
	if(C.perdition_water_wave_key != key)
		C.perdition_water_wave_key = key
		var/base_size = clamp(0.38 + wetness * 0.24 + wind_mag * 0.07, 0.38, 1.15)
		var/wavelength = clamp(22 - round(wind_mag * 1.5), 13, 24)
		var/list/fl = list()
		fl += filter(type = "wave", x = wavelength, y = 3, size = base_size, offset = 0)
		if(GfxQualityRank(C) >= GFX_QUALITY_ULTRA)
			fl += filter(type = "wave", x = -(wavelength + 8), y = 4, size = base_size * 0.48, offset = 0.4)
		fl += filter(type = "alpha", render_source = "*gfxwatermask")
		fl += filter(type = "alpha", render_source = "*gfxwateroccl", flags = MASK_INVERSE)
		fl += PerditionStandingFilter()
		var/obj/perdition_water_light_relay/R = C.perdition_water_light_relay
		R.filters = fl
		for(var/i = 1, i <= R.filters.len, i++)
			var/f = R.filters[i]
			if(f:type != "wave")
				continue
			animate(f, offset = f:offset, time = 0, loop = -1, flags = ANIMATION_PARALLEL)
			animate(offset = f:offset - 1, time = 35 + i * 9)
	if(C.mob)
		PerditionWaterGlitterNear(C)

/proc/PerditionWaterCrestLayer(wx, wy, rx0, ry0, rx1, ry1, contrast, cut, flip, drift_dir, list/scale, lay = 1, blend = BLEND_DEFAULT, tex = PERDITION_WATER_CREST_ICON, tw = PERDITION_WATER_CREST_W, th = PERDITION_WATER_CREST_H)
	var/obj/perdition_water_layer/C = new
	C.layer = lay
	C.blend_mode = blend
	var/m = glob.PERDITION_WATER_DRIFT_PX
	var/sx = scale[1]
	var/sy = scale[2]
	var/cw = round(tw * sx)
	var/chh = round(th * sy)
	for(var/kx = floor((wx + rx0 - m) / cw), kx <= floor((wx + rx1 + m) / cw), kx++)
		for(var/ky = floor((wy + ry0 - m) / chh), ky <= floor((wy + ry1 + m) / chh), ky++)
			var/image/I = image(tex)
			var/tx = kx * cw - wx + cw / 2 - tw / 2
			var/ty = ky * chh - wy + chh / 2 - th / 2
			I.transform = matrix(flip ? -cw / tw : cw / tw, 0, tx, 0, chh / th, ty)
			I.color = list(contrast, 0, 0, 0, 0, contrast, 0, 0, 0, 0, contrast, 0, 0, 0, 0, 1, -cut * contrast, -cut * contrast, -cut * contrast, 0)
			I.appearance_flags = RESET_COLOR | RESET_ALPHA
			C.overlays += I
	var/dx = round(m * drift_dir * 0.8)
	var/dy = round(m * 0.35)
	animate(C, transform = matrix(1, 0, dx, 0, 1, dy), time = glob.PERDITION_WATER_DRIFT_DS, loop = -1, easing = SINE_EASING, flags = ANIMATION_LINEAR_TRANSFORM)
	animate(transform = matrix(1, 0, -dx, 0, 1, -dy), time = glob.PERDITION_WATER_DRIFT_DS, easing = SINE_EASING, flags = ANIMATION_LINEAR_TRANSFORM)
	return C

/proc/PerditionWaterBox(obj/O, cx, cy, w, h)
	var/list/ed = _Hd2dLensDims(EnvWhiteIcon())
	var/image/B = image(EnvWhiteIcon())
	B.color = "#000000"
	B.transform = matrix(w / max(1, ed[1]), 0, cx - ed[1] / 2, 0, h / max(1, ed[2]), cy - ed[2] / 2)
	B.layer = 1
	B.appearance_flags = RESET_COLOR | RESET_ALPHA
	O.overlays += B

/proc/PerditionWaterAny(z, tx0, ty0, tx1, ty1)
	for(var/turf/T in block(locate(max(1, tx0), max(1, ty0), z), locate(min(world.maxx, tx1), min(world.maxy, ty1), z)))
		if(GfxWaterOpen(T))
			return 1
	return 0

/proc/PerditionWaterDrop(datum/lightsource/L, datum/perdition_light/P)
	if(!P || !P.water_light)
		return
	if(L && L.uni_objs)
		L.uni_objs -= P.water_light
	P.water_light.vis_contents.Cut()
	P.water_light.loc = null
	P.water_light = null
	P.water_key = null

/proc/PerditionWaterLight(datum/lightsource/L)
	var/datum/perdition_light/P = L ? L.perdition_model : null
	if(!P)
		return
	if(!PERDITION_WATER_LIGHT_ART || !P.pool || !P.pool.loc || !L.uni_objs || P.alpha < 3 || !P.ground)
		PerditionWaterDrop(L, P)
		return
	var/t = world.icon_size
	var/sx = glob.PERDITION_WATER_STREAK_WIDTH + glob.PERDITION_WATER_STREAK_WIDTH_PER_HEAD * P.head
	var/sy = glob.PERDITION_WATER_STREAK_LENGTH * (P.head + 1)
	var/hx = 2.5 * sx
	var/hy = 2.5 * sy
	var/mx = P.gx
	var/my = P.gy - P.head
	var/rr = P.range
	var/hr = rr * glob.PERDITION_WATER_HALO_RANGE
	var/tx0 = floor(min(P.gx - hr, mx - hx))
	var/tx1 = floor(max(P.gx + hr, mx + hx))
	var/ty0 = floor(min(P.gy - hr, my - hy))
	var/ty1 = floor(max(P.gy + hr, my + hy))
	var/key = "[P.paint_key]|[round(sx, 0.01)]|[round(sy, 0.01)]|[glob.PERDITION_WATER_HALO]|[glob.PERDITION_WATER_STREAK]|[glob.PERDITION_WATER_CREST_CONTRAST]|[glob.PERDITION_WATER_CREST_CUT]|[jointext(glob.PERDITION_WATER_CREST_SCALE, ",")]|[glob.PERDITION_WATER_RIPPLE_CONTRAST]|[glob.PERDITION_WATER_RIPPLE_CUT]|[jointext(glob.PERDITION_WATER_RIPPLE_SCALE, ",")]|[glob.PERDITION_WATER_HALO_RANGE]"
	var/a = clamp(round(P.alpha * glob.PERDITION_WATER_LIGHT_GAIN), 0, 255)
	if(P.water_light && P.water_light.loc == P.ground && P.water_key == key && (P.water_light in L.uni_objs))
		P.water_light.alpha = a
		return
	PerditionWaterDrop(L, P)
	if(!PerditionWaterAny(P.ground.z, tx0, ty0, tx1, ty1))
		return
	var/obj/perdition_water_light/W = new(P.ground)
	W.color = P.lcolor
	W.alpha = a
	var/wx = (P.ground.x - 1) * t
	var/wy = (P.ground.y - 1) * t
	var/rx0 = (tx0 - P.ground.x) * t
	var/ry0 = (ty0 - P.ground.y) * t
	var/rx1 = (tx1 + 1 - P.ground.x) * t
	var/ry1 = (ty1 + 1 - P.ground.y) * t
	var/list/cs = glob.PERDITION_WATER_CREST_SCALE
	var/obj/perdition_water_layer/C = PerditionWaterCrestLayer(wx, wy, rx0, ry0, rx1, ry1, glob.PERDITION_WATER_CREST_CONTRAST, glob.PERDITION_WATER_CREST_CUT, 0, 1, cs)
	W.vis_contents += C
	var/list/rs = glob.PERDITION_WATER_RIPPLE_SCALE
	var/obj/perdition_water_layer/C2 = PerditionWaterCrestLayer(wx + 211, wy + 97, rx0, ry0, rx1, ry1, glob.PERDITION_WATER_RIPPLE_CONTRAST, glob.PERDITION_WATER_RIPPLE_CUT, 1, -1, rs, 1.5, BLEND_MULTIPLY)
	W.vis_contents += C2
	var/obj/perdition_water_layer/M = new
	M.layer = 2
	M.blend_mode = BLEND_MULTIPLY
	var/mx2 = glob.PERDITION_WATER_DRIFT_PX * 2 + round(PERDITION_WATER_CREST_W * max(cs[1], rs[1]))
	var/my2 = glob.PERDITION_WATER_DRIFT_PX * 2 + round(PERDITION_WATER_CREST_H * max(cs[2], rs[2]))
	PerditionWaterBox(M, (rx0 + rx1) / 2, (ry0 + ry1) / 2, rx1 - rx0 + 2 * mx2, ry1 - ry0 + 2 * my2)
	var/h = glob.PERDITION_WATER_HALO * P.pool_k
	if(h > 0 && PERDITION_LIGHT_FALLOFF_ART && !L.cookie)
		var/image/R = image(PERDITION_LIGHT_FALLOFF_ICON, P.state)
		R.transform = matrix() * (rr * glob.PERDITION_WATER_HALO_RANGE * 2 * t / PERDITION_LIGHT_FALLOFF_PX)
		R.pixel_x = round(t / 2 - PERDITION_LIGHT_FALLOFF_PX / 2 + (P.gx - (P.ground.x + 0.5)) * t, 1)
		R.pixel_y = round(t / 2 - PERDITION_LIGHT_FALLOFF_PX / 2 + (P.gy - (P.ground.y + 0.5)) * t, 1)
		R.color = list(0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, h, h, h, 0, 0, 0, 0, 1)
		R.blend_mode = BLEND_ADD
		R.layer = 2
		R.appearance_flags = RESET_COLOR | RESET_ALPHA
		M.overlays += R
	var/s = glob.PERDITION_WATER_STREAK
	if(s > 0)
		var/image/S = image(PERDITION_WATER_STREAK_ICON, "streak")
		var/ssx = sx * t / PERDITION_WATER_STREAK_SIGMA_U
		var/ssy = sy * t / PERDITION_WATER_STREAK_SIGMA_V
		S.transform = matrix(ssx, 0, 0, 0, ssy, 0)
		S.pixel_x = round(t / 2 - PERDITION_WATER_STREAK_W / 2 + (mx - (P.ground.x + 0.5)) * t, 1)
		S.pixel_y = round(t / 2 - PERDITION_WATER_STREAK_H / 2 + (my - (P.ground.y + 0.5)) * t, 1)
		S.color = list(0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, s, s, s, 0, 0, 0, 0, 1)
		S.blend_mode = BLEND_ADD
		S.layer = 3
		S.appearance_flags = RESET_COLOR | RESET_ALPHA
		M.overlays += S
	W.vis_contents += M
	P.water_light = W
	P.water_key = key
	L.uni_objs += W

/proc/PerditionWaterSunTick()
	var/datum/perdition_sun/S = PerditionSunState()
	var/k = 0
	var/col = "#ffffff"
	if(S)
		var/front = 0.5 + 0.5 * cos(S.azimuth)
		if(S.is_moon)
			k = glob.PERDITION_WATER_GLITTER_MOON * S.moon_k * (0.4 + 0.6 * front) * sqrt(max(0, S.elev01))
		else
			var/st = glob.PERDITION_SUN_STRENGTH > 0 ? clamp(S.strength / glob.PERDITION_SUN_STRENGTH, 0, 1) : 0
			k = glob.PERDITION_WATER_GLITTER_SUN * st * (0.4 + 0.6 * front) * (glob.PERDITION_WATER_GLITTER_LOW + (1 - glob.PERDITION_WATER_GLITTER_LOW) * S.elev01)
		col = S.sun_color
	perdition_water_glitter_k = k
	perdition_water_glitter_color = col
	var/a = clamp(round(255 * k), 0, 255)
	for(var/ck in perdition_water_glitters)
		var/obj/perdition_water_glitter/G = perdition_water_glitters[ck]
		if(!G)
			continue
		var/ga = G.sky ? a : 0
		if(G.alpha != ga || G.color != col)
			animate(G, alpha = ga, color = col, time = 20)

/proc/PerditionWaterGlitterNear(client/C)
	var/turf/T = get_turf(C.mob)
	if(!T)
		return
	var/n = GFX_WATER_CHUNK
	var/cx0 = floor((T.x - 1 - 16) / n)
	var/cx1 = floor((T.x - 1 + 16) / n)
	var/cy0 = floor((T.y - 1 - 12) / n)
	var/cy1 = floor((T.y - 1 + 12) / n)
	for(var/cy = cy0, cy <= cy1, cy++)
		for(var/cx = cx0, cx <= cx1, cx++)
			var/ck = "[T.z]:[cx]:[cy]"
			var/obj/perdition_water_glitter/G = perdition_water_glitters[ck]
			if(G)
				G.seen_at = world.time
				if(world.time - G.checked_at < glob.PERDITION_WATER_GLITTER_RECHECK)
					continue
			else
				var/dry_at = perdition_water_glitter_dry[ck]
				if(!isnull(dry_at) && world.time - dry_at < glob.PERDITION_WATER_GLITTER_RECHECK)
					continue
			var/list/runs = GfxWaterChunkRuns(T.z, cx, cy)
			if(!runs || !runs.len)
				if(G)
					PerditionWaterGlitterDrop(ck)
				perdition_water_glitter_dry[ck] = world.time
				continue
			if(G)
				G.checked_at = world.time
				G.sky = PerditionWaterRunsSky(runs)
				continue
			G = PerditionWaterGlitterMake(T.z, cx, cy, runs)
			if(G)
				perdition_water_glitters[ck] = G
				perdition_water_glitter_dry -= ck
			else
				perdition_water_glitter_dry[ck] = world.time

/proc/PerditionWaterRunsSky(list/runs)
	var/list/r1 = runs[1]
	var/turf/W = r1[1]
	var/area/A = W ? W.loc : null
	return (A && A.sees_sky && !A.dn_indoor && !A.dark_cave) ? 1 : 0

/proc/PerditionWaterGlitterDrop(ck)
	var/obj/perdition_water_glitter/G = perdition_water_glitters[ck]
	if(G)
		G.vis_contents.Cut()
		G.loc = null
	perdition_water_glitters -= ck

/proc/PerditionWaterGlitterMake(z, cx, cy, list/runs)
	var/n = GFX_WATER_CHUNK
	var/turf/B = locate(cx * n + 1, cy * n + 1, z)
	if(!B)
		return null
	var/t = world.icon_size
	var/obj/perdition_water_glitter/G = new(B)
	G.seen_at = world.time
	G.checked_at = world.time
	G.sky = PerditionWaterRunsSky(runs)
	var/wx = (B.x - 1) * t
	var/wy = (B.y - 1) * t
	var/span = n * t
	var/obj/perdition_water_layer/L1 = PerditionWaterCrestLayer(wx, wy, 0, 0, span, span, glob.PERDITION_WATER_GLITTER_CONTRAST, glob.PERDITION_WATER_GLITTER_CUT, 0, 1, glob.PERDITION_WATER_GLITTER_SCALE, 1, BLEND_DEFAULT, PERDITION_WATER_GLINT_ICON, PERDITION_WATER_GLINT_W, PERDITION_WATER_GLINT_H)
	G.vis_contents += L1
	var/obj/perdition_water_layer/L2 = PerditionWaterCrestLayer(wx + 211, wy + 97, 0, 0, span, span, glob.PERDITION_WATER_BREAK_CONTRAST, glob.PERDITION_WATER_BREAK_CUT, 1, -1, glob.PERDITION_WATER_BREAK_SCALE, 2, BLEND_MULTIPLY, PERDITION_WATER_GLINT_ICON, PERDITION_WATER_GLINT_W, PERDITION_WATER_GLINT_H)
	G.vis_contents += L2
	var/obj/perdition_water_layer/L3 = PerditionWaterCrestLayer(wx + 517, wy + 301, 0, 0, span, span, glob.PERDITION_WATER_PATCH_CONTRAST, glob.PERDITION_WATER_PATCH_CUT, 0, 1, glob.PERDITION_WATER_PATCH_SCALE, 2.5, BLEND_MULTIPLY, PERDITION_WATER_GLINT_ICON, PERDITION_WATER_GLINT_W, PERDITION_WATER_GLINT_H)
	G.vis_contents += L3
	var/obj/perdition_water_layer/K = new
	K.layer = 3
	K.blend_mode = BLEND_MULTIPLY
	PerditionWaterBox(K, span / 2, span / 2, span * 3, span * 3)
	var/list/ed = _Hd2dLensDims(EnvWhiteIcon())
	var/image/WB = image(EnvWhiteIcon())
	WB.color = "#ffffff"
	WB.transform = matrix(span / max(1, ed[1]), 0, span / 2 - ed[1] / 2, 0, span / max(1, ed[2]), span / 2 - ed[2] / 2)
	WB.layer = 2
	WB.appearance_flags = RESET_COLOR | RESET_ALPHA
	K.overlays += WB
	G.vis_contents += K
	if(glob.PERDITION_WATER_GLITTER_BLUR > 0)
		G.filters = filter(type = "blur", size = glob.PERDITION_WATER_GLITTER_BLUR)
	G.color = perdition_water_glitter_color
	G.alpha = G.sky ? clamp(round(255 * perdition_water_glitter_k), 0, 255) : 0
	return G

/proc/PerditionWaterGlitterSweep()
	for(var/ck in perdition_water_glitters.Copy())
		var/obj/perdition_water_glitter/G = perdition_water_glitters[ck]
		if(!G || world.time - G.seen_at > glob.PERDITION_WATER_GLITTER_TTL)
			PerditionWaterGlitterDrop(ck)
	for(var/ck in perdition_water_glitter_dry.Copy())
		if(world.time - perdition_water_glitter_dry[ck] > glob.PERDITION_WATER_GLITTER_TTL)
			perdition_water_glitter_dry -= ck
