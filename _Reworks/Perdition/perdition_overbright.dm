#define PERDITION_OVERBRIGHT_PLANE -46
#define PERDITION_OVERBRIGHT_GAIN_PLANE -43
#define PERDITION_OVERBRIGHT_BLOOM_PLANE -42
#define PERDITION_OVERBRIGHT_GAIN_LAYER 99
#define PERDITION_OVERBRIGHT_BLOOM_LAYER 99.5

globalTracker
	var/tmp
		PERDITION_OVERBRIGHT_KNEE = 0
		PERDITION_OVERBRIGHT_GAIN = 1.5
		PERDITION_OVERBRIGHT_WHITE = 0.5
		PERDITION_OVERBRIGHT_SHARE_MIN = 0.1
		PERDITION_OVERBRIGHT_FACE_K = 0.5
		PERDITION_OVERBRIGHT_WALL_K = 1.2
		PERDITION_OVERBRIGHT_GREEN_EASE = 1.6
		PERDITION_OVERBRIGHT_GREEN_FLOOR = 0.5
		PERDITION_OVERBRIGHT_BLOOM_KNEE = 0.3
		PERDITION_OVERBRIGHT_BLOOM_SIZE = 16
		PERDITION_OVERBRIGHT_BLOOM_GAIN = 0.35
		list/PERDITION_OVERBRIGHT_KIND = list("torch" = 1, "campfire" = 1, "candle" = 0.6, "lava" = 1, "lamp" = 0.8, "streetlamp" = 1.5, "window" = 0)

/datum/perdition_light/var/tmp
	obj/perdition_overbright_core/overbright_core
	overbright_key
	overbright_k = -1
	list/overbright_face_raw
	list/overbright_face_turfs

var/global/list/perdition_overbright_ground_ease = list()
var/global/list/perdition_overbright_faces = list()
var/global/list/perdition_overbright_face_objs = list()

client/var/tmp
	perdition_bloom_scale = 1
	perdition_overbright_applied = 0
	perdition_overbright_bloom_key
	obj/perdition_overbright_master/perdition_overbright_master
	obj/perdition_overbright_gain_master/perdition_overbright_gain_master
	obj/perdition_overbright_gain_inner/perdition_overbright_gain_inner
	obj/perdition_overbright_gain_relay/perdition_overbright_gain_relay
	obj/perdition_overbright_bloom_master/perdition_overbright_bloom_master
	obj/perdition_overbright_bloom_inner/perdition_overbright_bloom_inner
	obj/perdition_overbright_bloom_relay/perdition_overbright_bloom_relay

/obj/perdition_overbright_master
	plane = PERDITION_OVERBRIGHT_PLANE
	appearance_flags = PLANE_MASTER | PIXEL_SCALE
	screen_loc = "LEFT,BOTTOM"
	mouse_opacity = 0
	layer = BACKGROUND_LAYER
	render_target = "*perditionoverbright"
	color = list(1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 1)

/obj/perdition_overbright_gain_master
	plane = PERDITION_OVERBRIGHT_GAIN_PLANE
	appearance_flags = PLANE_MASTER | PIXEL_SCALE
	screen_loc = "LEFT,BOTTOM"
	mouse_opacity = 0
	layer = BACKGROUND_LAYER
	render_target = "*perditiongain"
	color = list(0.5, 0, 0, 0, 0, 0.5, 0, 0, 0, 0, 0.5, 0, 0, 0, 0, 0, 0.50196, 0.50196, 0.50196, 1)

/obj/perdition_overbright_gain_inner
	plane = PERDITION_OVERBRIGHT_GAIN_PLANE
	screen_loc = "SOUTHWEST"
	layer = 1
	mouse_opacity = 0
	render_source = "*perditionoverbright"

/obj/perdition_overbright_gain_relay
	screen_loc = "SOUTHWEST"
	plane = 0
	layer = PERDITION_OVERBRIGHT_GAIN_LAYER
	mouse_opacity = 0
	blend_mode = BLEND_MULTIPLY
	render_source = "*perditiongain"

/obj/perdition_overbright_bloom_master
	plane = PERDITION_OVERBRIGHT_BLOOM_PLANE
	appearance_flags = PLANE_MASTER | PIXEL_SCALE
	screen_loc = "LEFT,BOTTOM"
	mouse_opacity = 0
	layer = BACKGROUND_LAYER
	render_target = "*perditionbloom"

/obj/perdition_overbright_bloom_inner
	plane = PERDITION_OVERBRIGHT_BLOOM_PLANE
	screen_loc = "SOUTHWEST"
	layer = 1
	mouse_opacity = 0
	render_source = "*perditionoverbright"

/obj/perdition_overbright_bloom_relay
	screen_loc = "SOUTHWEST"
	plane = 0
	layer = PERDITION_OVERBRIGHT_BLOOM_LAYER
	mouse_opacity = 0
	blend_mode = BLEND_ADD
	render_source = "*perditionbloom"

/obj/perdition_overbright_core
	plane = PERDITION_OVERBRIGHT_PLANE
	layer = 1
	blend_mode = BLEND_ADD
	appearance_flags = KEEP_TOGETHER | KEEP_APART
	mouse_opacity = 0
	density = 0
	Savable = 0
	gfx_transient_visual = 1
	var/tmp/strength = -1

/obj/perdition_overbright_face
	plane = PERDITION_OVERBRIGHT_PLANE
	layer = 1
	blend_mode = BLEND_ADD
	appearance_flags = KEEP_TOGETHER | KEEP_APART
	mouse_opacity = 0
	density = 0
	Savable = 0
	gfx_transient_visual = 1

/proc/PerditionOverbrightClientOn(client/C)
	return C && GfxQualityRank(C) >= GFX_QUALITY_MEDIUM

/proc/PerditionOverbrightShare(datum/perdition_light/P)
	var/list/amb = LightAmbientRGB(P.ground)
	var/am = amb ? max(amb[1], amb[2], amb[3]) : 255
	var/a = max(0, P.alpha)
	if(a + am <= 0)
		return 0
	return a / (a + am)

/proc/PerditionOverbrightStrength(datum/perdition_light/P)
	if(!P || !P.ground)
		return 0
	var/kk = glob.PERDITION_OVERBRIGHT_KIND[P.kind]
	if(isnull(kk))
		kk = 1
	if(P.wall)
		kk *= glob.PERDITION_OVERBRIGHT_WALL_K
	var/s = PerditionOverbrightShare(P)
	if(s < glob.PERDITION_OVERBRIGHT_SHARE_MIN)
		return 0
	return round(kk * s, 0.01)

/proc/PerditionOverbrightTint(datum/perdition_light/P)
	var/w = glob.PERDITION_OVERBRIGHT_WHITE
	var/list/u0 = P.unit
	return list(u0[1] + (1 - u0[1]) * w, u0[2] + (1 - u0[2]) * w, u0[3] + (1 - u0[3]) * w)

/proc/PerditionOverbrightGroundEase(turf/T)
	if(!T || !T.icon)
		return 1
	var/key = "[T.icon]|[T.icon_state]"
	var/v = perdition_overbright_ground_ease[key]
	if(!isnull(v))
		return v
	v = 1
	var/r = 0
	var/g = 0
	var/b = 0
	var/n = 0
	try
		var/icon/I = icon(T.icon, T.icon_state, SOUTH, 1)
		for(var/py = 1, py <= I.Height(), py += 2)
			for(var/qx = 1, qx <= I.Width(), qx += 2)
				var/c = I.GetPixel(qx, py)
				if(!c)
					continue
				var/list/p = rgb2num(c)
				if(p.len >= 4 && p[4] < 128)
					continue
				r += p[1]
				g += p[2]
				b += p[3]
				n++
	catch
		n = 0
	if(n >= 8 && g > 0)
		v = clamp(1 - glob.PERDITION_OVERBRIGHT_GREEN_EASE * max(0, g - max(r, b)) / g, glob.PERDITION_OVERBRIGHT_GREEN_FLOOR, 1)
	perdition_overbright_ground_ease[key] = v
	return v

/proc/PerditionOverbrightMatrix(datum/perdition_light/P, k)
	var/list/u = PerditionOverbrightTint(P)
	var/g = glob.PERDITION_OVERBRIGHT_GAIN * k
	var/kn = glob.PERDITION_OVERBRIGHT_KNEE
	return list(g * u[1], g * u[2], g * u[3], 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, -kn * g * u[1], -kn * g * u[2], -kn * g * u[3], 0)

/proc/PerditionOverbrightDrop(datum/lightsource/L, datum/perdition_light/P)
	if(!P)
		return
	var/obj/perdition_overbright_core/K = P.overbright_core
	if(K)
		if(L && L.uni_objs)
			L.uni_objs -= K
		K.vis_contents.Cut()
		K.loc = null
		P.overbright_core = null
	P.overbright_key = null
	P.overbright_k = -1
	P.overbright_face_raw = null
	PerditionOverbrightFacesSet(P, 0)

/proc/PerditionOverbrightGroundSet(datum/perdition_light/P, k)
	var/obj/perdition_overbright_core/K = P.overbright_core
	if(!K)
		return
	var/gk = round(k * PerditionOverbrightGroundEase(P.ground), 0.01)
	if(K.strength == gk)
		return
	K.strength = gk
	K.filters = list(filter(type = "color", color = PerditionOverbrightMatrix(P, gk)), filter(type = "blur", size = P.blur))

/proc/PerditionOverbrightFacesSet(datum/perdition_light/P, k)
	var/list/old = P.overbright_face_turfs
	var/list/now = list()
	if(k > 0 && P.overbright_face_raw)
		var/s = glob.PERDITION_OVERBRIGHT_GAIN * k
		var/kn = glob.PERDITION_OVERBRIGHT_KNEE
		var/list/u = PerditionOverbrightTint(P)
		for(var/turf/T in P.overbright_face_raw)
			var/list/c = P.overbright_face_raw[T]
			var/list/E = perdition_overbright_faces[T]
			if(!E)
				E = list()
				perdition_overbright_faces[T] = E
			E[P] = list(max(0, c[1] - kn) * s, max(0, c[2] - kn) * s, max(0, c[3] - kn) * s, max(0, c[4] - kn) * s, u[1], u[2], u[3], P.blur)
			now[T] = 1
	var/list/all = now.Copy()
	if(old)
		for(var/turf/T in old)
			if(!now[T])
				var/list/E = perdition_overbright_faces[T]
				if(E)
					E -= P
			all[T] = 1
	P.overbright_face_turfs = now.len ? now : null
	for(var/turf/T in all)
		PerditionOverbrightFaceRefresh(T)

/proc/PerditionOverbrightFaceRefresh(turf/T)
	var/list/E = perdition_overbright_faces[T]
	var/obj/perdition_overbright_face/F = perdition_overbright_face_objs[T]
	var/list/m = list(0, 0, 0, 0)
	var/list/top
	var/best = 0
	if(E)
		var/list/dead = list()
		for(var/datum/perdition_light/P in E)
			if(!P.pool || !P.pool.loc)
				dead += P
				continue
			var/list/v = E[P]
			for(var/i = 1 to 4)
				m[i] = max(m[i], v[i])
			var/pk = max(v[1], v[2], v[3], v[4])
			if(pk > best)
				best = pk
				top = v
		for(var/datum/perdition_light/P in dead)
			E -= P
		if(!E.len)
			perdition_overbright_faces -= T
	if(!top)
		if(F)
			F.loc = null
			perdition_overbright_face_objs -= T
		return
	if(!F)
		F = new(T)
		perdition_overbright_face_objs[T] = F
	else if(F.loc != T)
		F.loc = T
	var/sw = m[1]
	var/se = m[2]
	var/nw = m[3]
	var/ne = m[4]
	var/u1 = top[5]
	var/u2 = top[6]
	var/u3 = top[7]
	var/image/ov = image(CornerLightIcon())
	ov.color = list((nw - se) * u1, (nw - se) * u2, (nw - se) * u3, 0, (ne - se) * u1, (ne - se) * u2, (ne - se) * u3, 0, (sw - se) * u1, (sw - se) * u2, (sw - se) * u3, 0, 0, 0, 0, 1, se * u1, se * u2, se * u3, 0)
	var/list/cd = _Hd2dLensDims(CornerLightIcon())
	var/t = world.icon_size
	ov.transform = matrix(t / max(1, cd[1]), 0, (t - cd[1]) / 2, 0, t / max(1, cd[2]), (t - cd[2]) / 2)
	ov.layer = 3
	ov.appearance_flags = RESET_COLOR | RESET_ALPHA
	F.overlays = list(ov)
	F.filters = filter(type = "blur", size = top[8])

/proc/PerditionOverbrightPrune()
	var/list/stale = list()
	for(var/turf/T in perdition_overbright_faces)
		var/list/E = perdition_overbright_faces[T]
		for(var/datum/perdition_light/P in E)
			if(!P.pool || !P.pool.loc)
				stale += T
				break
	for(var/turf/T in stale)
		PerditionOverbrightFaceRefresh(T)

/proc/PerditionOverbrightCore(datum/lightsource/L)
	var/datum/perdition_light/P = L ? L.perdition_model : null
	if(!P)
		return
	var/obj/gfx_uni_light/U = P.pool
	var/k = PerditionOverbrightStrength(P)
	if(k <= 0 || !U || !U.loc || !L.uni_objs || P.alpha < 3)
		PerditionOverbrightDrop(L, P)
		return
	var/obj/perdition_overbright_core/K = P.overbright_core
	if(P.overbright_key == P.paint_key && P.overbright_face_raw && (P.wall || (K && K.loc == P.ground && (K in L.uni_objs))))
		if(P.overbright_k != k)
			P.overbright_k = k
			PerditionOverbrightGroundSet(P, k)
			PerditionOverbrightFacesSet(P, k)
		return
	PerditionOverbrightDrop(L, P)
	var/list/raw = list()
	var/face = CornerLightIcon()
	var/fk = glob.PERDITION_OVERBRIGHT_FACE_K
	var/t = world.icon_size
	var/list/keep = list()
	for(var/O in U.overlays)
		if(O:icon != face)
			keep += O
			continue
		var/list/c = O:color
		if(!islist(c) || c.len < 20)
			continue
		var/turf/T = locate(P.ground.x + round(O:pixel_x / t), P.ground.y + round(O:pixel_y / t), P.ground.z)
		if(!T)
			continue
		var/se = c[17]
		var/list/v = list((c[9] + se) * fk, se * fk, (c[1] + se) * fk, (c[5] + se) * fk)
		var/list/had = raw[T]
		if(had)
			for(var/i = 1 to 4)
				had[i] = max(had[i], v[i])
		else
			raw[T] = v
	P.overbright_face_raw = raw
	P.overbright_key = P.paint_key
	P.overbright_k = k
	if(!P.wall)
		var/obj/perdition_light_field/X = new
		X.appearance = U.appearance
		X.filters = null
		X.color = null
		X.alpha = 255
		X.blend_mode = BLEND_DEFAULT
		X.plane = FLOAT_PLANE
		X.layer = 1
		X.appearance_flags = KEEP_TOGETHER | RESET_COLOR | RESET_ALPHA
		X.overlays = keep
		K = new(P.ground)
		K.vis_contents += X
		P.overbright_core = K
		L.uni_objs += K
	PerditionOverbrightGroundSet(P, k)
	PerditionOverbrightFacesSet(P, k)

/proc/PerditionOverbrightClient(client/C)
	if(!C)
		return
	var/want = PerditionOverbrightClientOn(C) ? 1 : 0
	var/bloom = PerditionOverbrightBloomWanted(C)
	if(want)
		for(var/v in list("perdition_overbright_master", "perdition_overbright_gain_master", "perdition_overbright_gain_inner", "perdition_overbright_gain_relay"))
			if(!C.vars[v])
				var/p = text2path("/obj/[v]")
				C.vars[v] = new p
			if(!(C.vars[v] in C.screen))
				C.screen += C.vars[v]
		if(!length(C.perdition_overbright_gain_inner.filters))
			C.perdition_overbright_gain_inner.filters = filter(type = "alpha", render_source = "*perditionstanding", flags = MASK_INVERSE)
	else
		for(var/v in list("perdition_overbright_gain_relay", "perdition_overbright_gain_inner", "perdition_overbright_gain_master", "perdition_overbright_master"))
			var/obj/O = C.vars[v]
			if(O)
				C.screen -= O
				C.vars[v] = null
	if(bloom)
		var/key = PerditionOverbrightBloomKey(C)
		if(!C.perdition_overbright_bloom_master)
			C.perdition_overbright_bloom_master = new
			C.perdition_overbright_bloom_key = null
		if(C.perdition_overbright_bloom_key != key)
			C.perdition_overbright_bloom_key = key
			C.perdition_overbright_bloom_master.filters = PerditionOverbrightBloomChain(C)
		for(var/v in list("perdition_overbright_bloom_master", "perdition_overbright_bloom_inner", "perdition_overbright_bloom_relay"))
			if(!C.vars[v])
				var/p = text2path("/obj/[v]")
				C.vars[v] = new p
			if(!(C.vars[v] in C.screen))
				C.screen += C.vars[v]
	else
		for(var/v in list("perdition_overbright_bloom_relay", "perdition_overbright_bloom_inner", "perdition_overbright_bloom_master"))
			var/obj/O = C.vars[v]
			if(O)
				C.screen -= O
				C.vars[v] = null
		C.perdition_overbright_bloom_key = null
	if(want != C.perdition_overbright_applied)
		C.perdition_overbright_applied = want
		CpmApply(C)

/proc/PerditionOverbrightBloomWanted(client/C)
	return PerditionOverbrightClientOn(C) && GfxBloomEnabled(C) && glob.PERDITION_OVERBRIGHT_BLOOM_GAIN * C.perdition_bloom_scale > 0

/proc/PerditionOverbrightBloomKey(client/C)
	return "[glob.PERDITION_OVERBRIGHT_BLOOM_SIZE]|[glob.PERDITION_OVERBRIGHT_BLOOM_GAIN]|[glob.PERDITION_OVERBRIGHT_BLOOM_KNEE]|[GfxQualityRank(C)]|[C.perdition_bloom_scale]"

/proc/PerditionOverbrightClientSettled(client/C)
	if(!C)
		return 1
	var/want = PerditionOverbrightClientOn(C) ? 1 : 0
	if(C.perdition_overbright_applied != want)
		return 0
	for(var/v in list("perdition_overbright_master", "perdition_overbright_gain_master", "perdition_overbright_gain_inner", "perdition_overbright_gain_relay"))
		var/obj/O = C.vars[v]
		var/shown = (O && (O in C.screen)) ? 1 : 0
		if(shown != want)
			return 0
	var/bloom = PerditionOverbrightBloomWanted(C) ? 1 : 0
	var/obj/R = C.perdition_overbright_bloom_relay
	var/glows = (R && (R in C.screen)) ? 1 : 0
	if(glows != bloom)
		return 0
	if(bloom && C.perdition_overbright_bloom_key != PerditionOverbrightBloomKey(C))
		return 0
	return 1

/proc/PerditionOverbrightBloomChain(client/C)
	var/sz = glob.PERDITION_OVERBRIGHT_BLOOM_SIZE
	if(GfxQualityRank(C) < GFX_QUALITY_HIGH)
		sz = max(2, round(sz * 0.6))
	var/g = glob.PERDITION_OVERBRIGHT_BLOOM_GAIN * C.perdition_bloom_scale / 2
	var/bk = clamp(glob.PERDITION_OVERBRIGHT_BLOOM_KNEE, 0, 0.95)
	var/s = 1 / (1 - bk)
	return list(filter(type = "color", color = list(s, 0, 0, 0, 0, s, 0, 0, 0, 0, s, 0, 0, 0, 0, 1, -bk * s, -bk * s, -bk * s, 0)), filter(type = "blur", size = sz), filter(type = "color", color = list(g, 0, 0, 0, 0, g, 0, 0, 0, 0, g, 0, 0, 0, 0, 1, 0, 0, 0, 0)), filter(type = "color", color = list(1, 0, 0, 255, 0, 1, 0, 255, 0, 0, 1, 255, 0, 0, 0, 0, 0, 0, 0, 0)))

/proc/PerditionOverbrightGainFilters(client/C)
	if(!C || !C.perdition_overbright_applied)
		return list()
	var/k = 255 / 128
	return list(filter(name = "perditiongain", type = "color", color = list(k, 0, 0, 0, 0, k, 0, 0, 0, 0, k, 0, 0, 0, 0, 1, 0, 0, 0, 0)))

/datum/perdition_local_lights/Compute(datum/lightsource/L)
	..()
	if(L)
		PerditionOverbrightCore(L)

var/perdition_overbright_boot = PerditionOverbrightBoot()

/proc/PerditionOverbrightBoot()
	spawn(120)
		_PerditionOverbrightLoop()
	return 1

/proc/_PerditionOverbrightLoop()
	set waitfor = 0
	set background = 1
	while(1)
		for(var/client/C)
			PerditionOverbrightClient(C)
		PerditionOverbrightPrune()
		sleep(10)
