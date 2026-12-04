#if fexists("../../Icons/Private/Perdition/Shafts/perdition_shaft_haze.dmi") || fexists("Icons/Private/Perdition/Shafts/perdition_shaft_haze.dmi")
#define PERDITION_SHAFT_ICON 'Icons/Private/Perdition/Shafts/perdition_shaft.dmi'
#define PERDITION_SHAFT_PATCH_ICON 'Icons/Private/Perdition/Shafts/perdition_shaft_patch.dmi'
#define PERDITION_SHAFT_HAZE_ICON 'Icons/Private/Perdition/Shafts/perdition_shaft_haze.dmi'
#define PERDITION_SHAFT_PATCH_HAZE_ICON 'Icons/Private/Perdition/Shafts/perdition_shaft_patch_haze.dmi'
#else
#define PERDITION_SHAFT_ICON 'Icons/CharacterRig/blank.dmi'
#define PERDITION_SHAFT_PATCH_ICON 'Icons/CharacterRig/blank.dmi'
#define PERDITION_SHAFT_HAZE_ICON 'Icons/CharacterRig/blank.dmi'
#define PERDITION_SHAFT_PATCH_HAZE_ICON 'Icons/CharacterRig/blank.dmi'
#endif
#define PERDITION_SHAFT_PLANE -44
#define PERDITION_SHAFT_PATCH_PLANE -45
#define PERDITION_SHAFT_RELAY_LAYER 6.54
#define PERDITION_SHAFT_PATCH_LAYER 6.58
#define PERDITION_SHAFT_ART_W 128
#define PERDITION_SHAFT_ART_H 512
#define PERDITION_SHAFT_ART_FOOT 23
#define PERDITION_SHAFT_PATCH_W 192
#define PERDITION_SHAFT_PATCH_H 96
#define PERDITION_SHAFT_RAY_KEYS 24
#define PERDITION_SHAFT_RAY_KEY_DS 3.56
#define PERDITION_SHAFT_HAZE_SPAN 731.429
#define PERDITION_SHAFT_WINDOW_SPAN 640
#define PERDITION_SHAFT_WINDOW_DS 960
#define PERDITION_SHAFT_WINDOW_CUT_ROW 215
#define PERDITION_SHAFT_ROOFED 1
#define PERDITION_SHAFT_RECEIVER 2
#define PERDITION_SHAFT_WINDOW 4

globalTracker
	var/tmp
		PERDITION_SHAFT_CAP = 3
		PERDITION_SHAFT_SPACING = 5
		PERDITION_SHAFT_LEAN_MIN = 15
		PERDITION_SHAFT_LEAN_MAX = 35
		PERDITION_SHAFT_NOON_FADE_LO = 6
		PERDITION_SHAFT_NOON_FADE_HI = 13
		PERDITION_SHAFT_ART_SHARE = 0.62
		PERDITION_SHAFT_REACH = 1.2
		PERDITION_SHAFT_WINDOW_HEIGHT = 1.3
		PERDITION_SHAFT_WINDOW_SPREAD = 0.9
		PERDITION_SHAFT_WINDOW_PATH = 7
		PERDITION_SHAFT_WINDOW_WIDTH = 0.75
		PERDITION_SHAFT_HIGH_ALPHA = 165
		PERDITION_SHAFT_LOW_ALPHA = 255
		PERDITION_SHAFT_MOON_ALPHA = 170
		PERDITION_SHAFT_INDOOR_BOOST = 1
		PERDITION_SHAFT_PATCH_ALPHA = 30
		PERDITION_SHAFT_PATCH_LOW_ALPHA = 45
		PERDITION_SHAFT_PATCH_STRETCH = 2
		PERDITION_SHAFT_FOOT_SHARE = 0.22
		PERDITION_SHAFT_MOTES = 14
		PERDITION_SHAFT_BELOW = 3
		PERDITION_SHAFT_FADE_DS = 25
		PERDITION_SHAFT_GLIDE_DS = 30
		PERDITION_SHAFT_SKY_SHARE = 0.7
		list/PERDITION_SHAFT_SKY_BEAMS = list(list(-0.2, -0.08, 2.6, "a"), list(0.18, -0.22, 2, "b"))

client/var/tmp
	obj/perdition_shaft_master/perdition_shaft_master
	obj/perdition_shaft_patch_master/perdition_shaft_patch_master
	obj/perdition_shaft_relay/perdition_shaft_relay
	obj/perdition_shaft_patch_relay/perdition_shaft_patch_relay
	perdition_shaft_key
	list/perdition_shaft_picks
	list/perdition_shaft_vt
	list/perdition_shaft_sky
	perdition_shaft_sky_look

/obj/perdition_shaft_master
	plane = PERDITION_SHAFT_PLANE
	appearance_flags = PLANE_MASTER | PIXEL_SCALE
	screen_loc = "LEFT,BOTTOM"
	mouse_opacity = 0
	layer = BACKGROUND_LAYER
	render_target = "*perditionshafts"

/obj/perdition_shaft_patch_master
	plane = PERDITION_SHAFT_PATCH_PLANE
	appearance_flags = PLANE_MASTER | PIXEL_SCALE
	screen_loc = "LEFT,BOTTOM"
	mouse_opacity = 0
	layer = BACKGROUND_LAYER
	render_target = "*perditionshaftpatch"

/obj/perdition_shaft_relay
	plane = 0
	screen_loc = "SOUTHWEST"
	layer = PERDITION_SHAFT_RELAY_LAYER
	mouse_opacity = 0
	blend_mode = BLEND_ADD
	render_source = "*perditionshafts"

/obj/perdition_shaft_patch_relay
	plane = BASE_LIGHTING_PLANE
	screen_loc = "SOUTHWEST"
	layer = PERDITION_SHAFT_PATCH_LAYER
	mouse_opacity = 0
	blend_mode = BLEND_ADD
	render_source = "*perditionshaftpatch"

/obj/perdition_shaft
	plane = PERDITION_SHAFT_PLANE
	layer = 1
	blend_mode = BLEND_ADD
	icon = PERDITION_SHAFT_ICON
	icon_state = "none"
	mouse_opacity = 0
	density = 0
	Savable = 0
	gfx_transient_visual = 1
	alpha = 0
	var/tmp
		list/shimmer_keys
		shimmer_kind
		key
		datum/perdition_shaft_spot/spot
		obj/perdition_shaft_patch/patch
		dying_until = 0
		mark = 0
		look
		particles/perdition_shaft_motes/motes

/obj/perdition_shaft_patch
	plane = PERDITION_SHAFT_PATCH_PLANE
	layer = 1
	blend_mode = BLEND_ADD
	icon = PERDITION_SHAFT_PATCH_ICON
	icon_state = "none"
	mouse_opacity = 0
	density = 0
	Savable = 0
	gfx_transient_visual = 1
	alpha = 0
	var/tmp
		list/shimmer_keys
		shimmer_kind

/obj/perdition_shaft_key
	plane = FLOAT_PLANE
	layer = FLOAT_LAYER
	blend_mode = BLEND_ADD
	mouse_opacity = 0
	density = 0
	Savable = 0
	gfx_transient_visual = 1

/particles/perdition_shaft_motes
	icon = HD2D_ATMOS_MOTE_ICON
	icon_state = list("dot" = 3, "glint" = 1)
	width = 256
	height = 640
	count = 14
	spawning = 0.25
	lifespan = 60
	fade = 18
	fadein = 18
	velocity = generator("box", list(-0.05, -0.1, 0), list(0.05, 0.02, 0))
	drift = generator("sphere", 0, 0.02)

/datum/perdition_shaft_sun
	var
		step = -1
		datum/perdition_sun/sun
		lean = 0
		phys = 0
		fade = 0
		alpha_k = 0
		patch_k = 0
		elong = 1
		color = "#ffffff"
		key

/datum/perdition_shaft_chunk
	var
		at = 0
		serial = 0
		list/flags
		list/passes

/datum/perdition_shaft_spot
	var
		key
		z = 0
		lx = 0
		ly = 0
		width = 1.5
		score = 0
		src_tiles = 0
		size = 0
		top = 0

var/list/perdition_shaft_chunks = list()
var/list/perdition_shaft_live = list()
var/list/perdition_shaft_pool = list()
var/list/perdition_shaft_patch_pool = list()
var/list/perdition_shaft_window_ids
var/perdition_shaft_haze_mask
var/perdition_shaft_window_mask
var/perdition_shaft_cut_mask
var/list/perdition_shaft_window_glass
var/list/perdition_shaft_vt_chunks = list()
var/datum/perdition_shaft_sun/perdition_shaft_sun_now
var/datum/perdition_shaft_chunk/perdition_shaft_last_chunk
var/perdition_shaft_last_cx = -1
var/perdition_shaft_last_cy = -1
var/perdition_shaft_last_z = -1
var/perdition_shaft_epoch = 0
var/perdition_shaft_on = 0
var/perdition_shaft_vt_request
var/perdition_shaft_vt_release
var/perdition_shaft_vt_client
var/perdition_shaft_vt_looked = 0
var/perdition_shaft_scans = 0
var/perdition_shaft_picks_run = 0
var/perdition_shaft_boot = PerditionShaftsBoot()

/proc/PerditionShaftsBoot()
	spawn(130)
		_PerditionShaftsLoop()
	return 1

/proc/_PerditionShaftsLoop()
	set waitfor = 0
	set background = 1
	while(1)
		if(glob && !WorldLoading && world.tick_usage < 85)
			PerditionShaftsSweep()
		sleep(10)

/proc/PerditionShaftsWanted()
	return glob && glob.LIGHT_SHAFTS && glob.GOD_RAYS

/proc/PerditionShaftVisibleTiles()
	if(!perdition_shaft_vt_looked)
		perdition_shaft_vt_looked = 1
		perdition_shaft_vt_request = text2path("/proc/VisibleTilesRequest")
		perdition_shaft_vt_release = text2path("/proc/VisibleTilesRelease")
		perdition_shaft_vt_client = text2path("/proc/VisibleTilesClient")
	return perdition_shaft_vt_request && perdition_shaft_vt_release && perdition_shaft_vt_client

/proc/PerditionShaftIsWindow(atom/A)
	if(!perdition_shaft_window_ids)
		perdition_shaft_window_ids = PerditionShaftWindowIds()
	if(isturf(A))
		var/turf/T = A
		return length(T.m48_id) && perdition_shaft_window_ids[T.m48_id]
	if(istype(A, /obj))
		var/obj/O = A
		return length(O.m48_id) && perdition_shaft_window_ids[O.m48_id]
	return 0

/proc/PerditionShaftSunNow()
	var/st = PerditionSunStepOf(world.time)
	var/datum/perdition_shaft_sun/H = perdition_shaft_sun_now
	var/ext = "[glob.PERDITION_SHAFT_LEAN_MIN]:[glob.PERDITION_SHAFT_LEAN_MAX]:[glob.PERDITION_SHAFT_NOON_FADE_LO]:[glob.PERDITION_SHAFT_NOON_FADE_HI]:[glob.MOON_SHAFTS]:[round(MoonEventK(), 0.1)]"
	if(H && H.step == st && H.key && findtext(H.key, ext))
		return H
	H = new
	H.step = st
	var/datum/perdition_sun/S = PerditionSunAt(PerditionSunPhaseAt(world.time))
	H.sun = S
	var/el = S.elevation
	var/vx = cos(el) * S.dir_x
	var/vy = cos(el) * S.dir_y - sin(el)
	H.phys = arctan(abs(vy), abs(vx))
	var/side = vx >= 0 ? 1 : -1
	H.lean = side * clamp(H.phys, glob.PERDITION_SHAFT_LEAN_MIN, glob.PERDITION_SHAFT_LEAN_MAX)
	var/f = clamp((H.phys - glob.PERDITION_SHAFT_NOON_FADE_LO) / max(0.1, glob.PERDITION_SHAFT_NOON_FADE_HI - glob.PERDITION_SHAFT_NOON_FADE_LO), 0, 1)
	H.fade = f * f * (3 - 2 * f)
	var/low = 1 - S.elev01
	if(S.is_moon)
		var/mk = glob.MOON_SHAFTS ? S.moon_k : 0
		H.alpha_k = glob.PERDITION_SHAFT_MOON_ALPHA * S.elev01 * mk / 255
		H.patch_k = 0
	else
		var/hz = glob.PERDITION_SUN_STRENGTH > 0 ? clamp(S.strength / glob.PERDITION_SUN_STRENGTH, 0, 1) : 1
		H.alpha_k = (glob.PERDITION_SHAFT_HIGH_ALPHA * (1 - low) + glob.PERDITION_SHAFT_LOW_ALPHA * low) * hz / 255
		H.patch_k = (glob.PERDITION_SHAFT_PATCH_ALPHA * (1 - low) + glob.PERDITION_SHAFT_PATCH_LOW_ALPHA * low) * hz / 255
	H.elong = clamp(1 / max(0.2, sin(max(1, el))), 1, glob.PERDITION_SHAFT_PATCH_STRETCH)
	H.color = S.sun_color
	H.key = "[round(H.lean)]:[S.is_moon]:[ext]"
	perdition_shaft_sun_now = H
	return H

/proc/PerditionShaftChunkKey(z, cx, cy)
	return "[z]:[cx]:[cy]"

/proc/PerditionShaftChunk(z, cx, cy)
	var/ck = PerditionShaftChunkKey(z, cx, cy)
	var/datum/perdition_shaft_chunk/K = perdition_shaft_chunks[ck]
	if(K && K.serial == _hd2d_atmos_seed_serial && world.time - K.at < 600)
		return K
	K = new
	K.at = world.time
	K.serial = _hd2d_atmos_seed_serial
	K.passes = list()
	K.flags = new /list(HD2D_CHUNK * HD2D_CHUNK)
	perdition_shaft_scans++
	var/x0 = cx * HD2D_CHUNK + 1
	var/y0 = cy * HD2D_CHUNK + 1
	for(var/ty = y0, ty < y0 + HD2D_CHUNK, ty++)
		for(var/tx = x0, tx < x0 + HD2D_CHUNK, tx++)
			var/i = (ty - y0) * HD2D_CHUNK + (tx - x0) + 1
			K.flags[i] = 0
			var/turf/T = locate(tx, ty, z)
			if(!T)
				continue
			var/area/A = T.loc
			var/f = (A && A.sees_sky) ? 0 : PERDITION_SHAFT_ROOFED
			if(!T.density && !T.opacity)
				f |= PERDITION_SHAFT_RECEIVER
			if(PerditionShaftIsWindow(T))
				f |= PERDITION_SHAFT_WINDOW
			else
				for(var/obj/O in T)
					if(O.icon && !O.invisibility && !O.gfx_transient_visual && PerditionShaftIsWindow(O))
						f |= PERDITION_SHAFT_WINDOW
						break
			K.flags[i] = f
		if(world.tick_usage >= 70)
			sleep(world.tick_lag)
	perdition_shaft_chunks[ck] = K
	return K

/proc/PerditionShaftChunkFor(z, x, y)
	var/cx = floor((x - 1) / HD2D_CHUNK)
	var/cy = floor((y - 1) / HD2D_CHUNK)
	var/datum/perdition_shaft_chunk/L = perdition_shaft_last_chunk
	if(L && cx == perdition_shaft_last_cx && cy == perdition_shaft_last_cy && z == perdition_shaft_last_z && L.serial == _hd2d_atmos_seed_serial && world.time - L.at < 600)
		return L
	perdition_shaft_last_chunk = PerditionShaftChunk(z, cx, cy)
	perdition_shaft_last_cx = cx
	perdition_shaft_last_cy = cy
	perdition_shaft_last_z = z
	return perdition_shaft_last_chunk

/proc/PerditionShaftTileAt(z, x, y)
	if(x < 1 || y < 1 || x > world.maxx || y > world.maxy)
		return 0
	var/datum/perdition_shaft_chunk/K = PerditionShaftChunkFor(z, x, y)
	return K.flags[((y - 1) % HD2D_CHUNK) * HD2D_CHUNK + ((x - 1) % HD2D_CHUNK) + 1]

/proc/PerditionShaftOvercast(turf/T)
	if(!T || !glob || !glob.WEATHER)
		return 0
	var/area/A = T.loc
	if(A && A.sees_sky)
		return PerditionSunOvercastAt(T)
	var/datum/wx_zlevel/ZL = WxZLevelAt(T)
	if(!ZL || !ZL.wx_kind)
		return 0
	var/v = glob.PERDITION_OVERCAST[ZL.wx_kind]
	return isnum(v) ? v : 0

/proc/PerditionShaftPasses(z, cx, cy, datum/perdition_shaft_sun/H)
	var/datum/perdition_shaft_chunk/K = PerditionShaftChunk(z, cx, cy)
	var/list/P = K.passes[H.key]
	if(P)
		return P
	P = list()
	var/rx = -sin(H.lean)
	var/ry = cos(H.lean)
	var/x0 = cx * HD2D_CHUNK + 1
	var/y0 = cy * HD2D_CHUNK + 1
	var/lk = H.sun ? H.sun.length_k : 1
	var/dyk = H.sun ? abs(H.sun.dir_y) : 1
	var/drop = (1 + lk * dyk) / max(0.5, cos(H.lean))
	var/wk = glob.PERDITION_SHAFT_WINDOW_HEIGHT * drop
	var/spread = glob.PERDITION_SHAFT_WINDOW_SPREAD
	for(var/i = 1 to K.flags.len)
		var/f = K.flags[i]
		if(!(f & PERDITION_SHAFT_RECEIVER) || !(f & PERDITION_SHAFT_ROOFED))
			continue
		var/gx = x0 + (i - 1) % HD2D_CHUNK
		var/gy = y0 + floor((i - 1) / HD2D_CHUNK)
		for(var/k = 1 to max(2, glob.PERDITION_SHAFT_WINDOW_PATH))
			if(k > wk + spread)
				break
			var/wx = round(gx + k * rx, 1)
			var/wy = round(gy + k * ry, 1)
			if(wx < 1 || wy < 1 || wx > world.maxx || wy > world.maxy)
				break
			if(PerditionShaftTileAt(z, wx, wy) & PERDITION_SHAFT_WINDOW)
				if(abs(k - wk) <= spread)
					P += list(list(gx, gy, 1, k, "[wx],[wy]"))
				break
	K.passes[H.key] = P
	return P

/proc/PerditionShaftGlassAt(z, wx, wy)
	if(!perdition_shaft_window_glass)
		perdition_shaft_window_glass = PerditionShaftWindowGlass()
	var/turf/T = locate(wx, wy, z)
	if(!T)
		return null
	for(var/obj/O in T)
		if(length(O.m48_id) && perdition_shaft_window_glass[O.m48_id])
			return perdition_shaft_window_glass[O.m48_id]
	return null

/proc/PerditionShaftPick(turf/center, hw, hh, datum/perdition_shaft_sun/H)
	perdition_shaft_picks_run++
	var/z = center.z
	var/x0 = max(1, center.x - hw)
	var/x1 = min(world.maxx, center.x + hw)
	var/y0 = max(1, center.y - hh - glob.PERDITION_SHAFT_BELOW)
	var/y1 = min(world.maxy, center.y + hh)
	var/m = 4
	var/list/tiles = list()
	for(var/cy = floor((max(1, y0 - m) - 1) / HD2D_CHUNK), cy <= floor((min(world.maxy, y1 + m) - 1) / HD2D_CHUNK), cy++)
		for(var/cx = floor((max(1, x0 - m) - 1) / HD2D_CHUNK), cx <= floor((min(world.maxx, x1 + m) - 1) / HD2D_CHUNK), cx++)
			for(var/list/p in PerditionShaftPasses(z, cx, cy, H))
				tiles["[p[1]],[p[2]]"] = p
	var/rx = -sin(H.lean)
	var/ry = cos(H.lean)
	var/list/seen = list()
	var/list/blobs = list()
	for(var/k in tiles)
		if(seen[k])
			continue
		var/list/first = tiles[k]
		var/list/stack = list(first)
		seen[k] = 1
		var/ss = 0
		var/srcs = 0
		var/n = 0
		while(stack.len)
			var/list/p = stack[stack.len]
			stack.len--
			n++
			ss += p[3]
			srcs += p[4]
			for(var/dx = -1 to 1)
				for(var/dy = -1 to 1)
					var/nk = "[p[1] + dx],[p[2] + dy]"
					if(seen[nk])
						continue
					var/list/q = tiles[nk]
					if(q && q[5] == first[5])
						seen[nk] = 1
						stack += list(q)
		if(!n)
			continue
		var/list/wp = splittext(first[5], ",")
		var/gwx = text2num(wp[1])
		var/gwy = text2num(wp[2])
		var/ly = gwy - srcs / n * ry
		var/lx = gwx - srcs / n * rx
		var/glass_top = 0
		var/glass_w = glob.PERDITION_SHAFT_WINDOW_WIDTH
		var/list/glass = PerditionShaftGlassAt(z, gwx, gwy)
		if(glass)
			glass_top = gwy + glass[2] - ly
			glass_w = glass[4]
			lx = gwx + glass[1] - (gwy + (glass[2] + glass[3]) / 2 - ly) * rx / ry
		if(lx < x0 || lx > x1 + 1 || ly < y0 || ly > y1 + 1)
			continue
		var/datum/perdition_shaft_spot/B = new
		B.z = z
		B.lx = lx
		B.ly = ly
		B.size = n
		B.width = glass_w
		B.top = glass_top
		B.score = (ss / n) * min(1, n / 3)
		B.src_tiles = srcs / n
		B.key = "[z]:[round(lx * 2)]:[round(ly * 2)]"
		blobs += B
	var/list/sorted = list()
	while(blobs.len)
		var/datum/perdition_shaft_spot/best
		for(var/datum/perdition_shaft_spot/B in blobs)
			if(!best || B.score > best.score)
				best = B
		blobs -= best
		sorted += best
	var/list/picks = list()
	var/sp = glob.PERDITION_SHAFT_SPACING
	for(var/datum/perdition_shaft_spot/B in sorted)
		if(picks.len >= glob.PERDITION_SHAFT_CAP)
			break
		var/ok = 1
		for(var/datum/perdition_shaft_spot/Q in picks)
			if(abs(Q.lx - B.lx) < sp && abs(Q.ly - B.ly) < sp)
				ok = 0
				break
		if(ok)
			picks += B
	return picks

/proc/PerditionShaftsClient(client/C, on)
	if(!C)
		return
	if(on)
		if(!C.perdition_shaft_master)
			C.perdition_shaft_master = new
			C.screen += C.perdition_shaft_master
		if(!C.perdition_shaft_patch_master)
			C.perdition_shaft_patch_master = new
			C.screen += C.perdition_shaft_patch_master
	var/want = on && C.mob && istype(C.prefs, /Options) && Hd2dShaftEnabled(C)
	if(want)
		var/vt = PerditionShaftVisibleTiles()
		if(vt)
			call(perdition_shaft_vt_client)(C)
		if(!C.perdition_shaft_relay)
			C.perdition_shaft_relay = new
			C.screen += C.perdition_shaft_relay
		var/masked = C.perdition_shaft_relay.filters.len > 0
		if(vt && !masked)
			C.perdition_shaft_relay.filters = filter(type = "alpha", render_source = "*visibletiles")
		else if(!vt && masked)
			C.perdition_shaft_relay.filters = null
		if(!C.perdition_shaft_patch_relay)
			C.perdition_shaft_patch_relay = new
			C.screen += C.perdition_shaft_patch_relay
	else
		if(C.perdition_shaft_relay)
			C.screen -= C.perdition_shaft_relay
			C.perdition_shaft_relay = null
		if(C.perdition_shaft_patch_relay)
			C.screen -= C.perdition_shaft_patch_relay
			C.perdition_shaft_patch_relay = null
		PerditionShaftSkyDrop(C)
	if(!on)
		if(C.perdition_shaft_master)
			C.screen -= C.perdition_shaft_master
			C.perdition_shaft_master = null
		if(C.perdition_shaft_patch_master)
			C.screen -= C.perdition_shaft_patch_master
			C.perdition_shaft_patch_master = null
		C.perdition_shaft_key = null
		C.perdition_shaft_picks = null

/proc/PerditionShaftsClientView(client/C, datum/perdition_shaft_sun/H)
	if(!istype(C.mob, /mob/Players))
		return null
	var/atom/anchor = GfxViewAnchor(C)
	var/turf/center = anchor ? get_turf(anchor) : null
	if(!center)
		return null
	var/list/dims = GfxCameraViewTiles(C)
	var/hw = round(max(dims[1], C.gfx_screen_cover_w) / 2) + 1
	var/hh = round(max(dims[2], C.gfx_screen_cover_h) / 2) + 1
	return list(center, hw, hh, "[center.x],[center.y],[center.z],[hw],[hh],[H.key],[_hd2d_atmos_seed_serial],[glob.PERDITION_SHAFT_CAP],[glob.PERDITION_SHAFT_SPACING]")

/proc/PerditionShaftsClientPicks(client/C, datum/perdition_shaft_sun/H, list/vt_want)
	var/list/V = PerditionShaftsClientView(C, H)
	if(!V)
		return null
	var/turf/center = V[1]
	var/hw = V[2]
	var/hh = V[3]
	if(vt_want)
		for(var/cy = floor((max(1, center.y - hh - 2) - 1) / HD2D_CHUNK), cy <= floor((min(world.maxy, center.y + hh + 2) - 1) / HD2D_CHUNK), cy++)
			for(var/cx = floor((max(1, center.x - hw - 2) - 1) / HD2D_CHUNK), cx <= floor((min(world.maxx, center.x + hw + 2) - 1) / HD2D_CHUNK), cx++)
				vt_want["[center.z]:[cx]:[cy]"] = list(center.z, cx, cy)
	if(H.alpha_k <= 0 || H.fade <= 0)
		C.perdition_shaft_picks = null
		return null
	if(C.perdition_shaft_key != V[4] || !C.perdition_shaft_picks)
		C.perdition_shaft_picks = PerditionShaftPick(center, hw, hh, H)
		C.perdition_shaft_key = V[4]
	return C.perdition_shaft_picks

/proc/PerditionShaftLook(datum/perdition_shaft_sun/H, datum/perdition_shaft_spot/B)
	return "[H.key]:[H.alpha_k]:[H.fade]:[H.color]:[glob.PERDITION_SHAFT_INDOOR_BOOST]:[glob.PERDITION_SHAFT_PATCH_ALPHA]:[glob.PERDITION_SHAFT_MOTES]:[glob.PERDITION_SHAFT_ART_SHARE]:[B.width]:[B.src_tiles]:[B.top]"

/proc/PerditionShaftHold(datum/perdition_shaft_spot/B)
	var/obj/perdition_shaft/O = perdition_shaft_live[B.key]
	if(!O)
		O = PerditionShaftEnsure(B)
	else
		if(O.spot != B)
			O.spot = B
			O.look = null
		if(O.dying_until)
			O.dying_until = 0
			O.look = null
	O.mark = perdition_shaft_epoch
	return O

/proc/PerditionShaftsPrimeClient(client/C)
	if(!C || !PerditionShaftsWanted())
		return
	PerditionShaftsClient(C, 1)
	var/datum/perdition_shaft_sun/H = PerditionShaftSunNow()
	PerditionShaftSky(C, H)
	var/list/vt_want = list()
	var/list/picks = PerditionShaftsClientPicks(C, H, vt_want)
	PerditionShaftVisibleSync(vt_want, 0)
	for(var/datum/perdition_shaft_spot/B in picks)
		var/obj/perdition_shaft/O = PerditionShaftHold(B)
		var/olook = PerditionShaftLook(H, B)
		if(O.look != olook)
			O.look = olook
			PerditionShaftApply(O, H, 0)

/proc/PerditionShaftsClientSettled(client/C)
	if(!C || !PerditionShaftsWanted())
		return 1
	var/datum/perdition_shaft_sun/H = PerditionShaftSunNow()
	if(H.alpha_k <= 0 || H.fade <= 0)
		return 1
	if(Hd2dShaftEnabled(C) && !C.perdition_shaft_sky && PerditionShaftSkyAlpha(H, PerditionShaftSkyTurf(C)) > 0)
		return 0
	var/list/V = PerditionShaftsClientView(C, H)
	if(!V)
		return 1
	if(C.perdition_shaft_key != V[4] || !C.perdition_shaft_picks)
		return 0
	for(var/datum/perdition_shaft_spot/B in C.perdition_shaft_picks)
		var/obj/perdition_shaft/O = perdition_shaft_live[B.key]
		if(!O || O.dying_until)
			return 0
	return 1

/proc/PerditionShaftsSweep()
	var/on = PerditionShaftsWanted()
	if(!on && !perdition_shaft_on && !perdition_shaft_live.len)
		return
	perdition_shaft_on = on
	if(!on)
		for(var/client/C)
			PerditionShaftsClient(C, 0)
		for(var/k in perdition_shaft_live.Copy())
			var/obj/perdition_shaft/O = perdition_shaft_live[k]
			if(O)
				PerditionShaftRelease(O)
			perdition_shaft_live -= k
		PerditionShaftVisibleSync(list())
		return
	perdition_shaft_epoch++
	var/list/wanted = list()
	var/list/vt_want = list()
	var/datum/perdition_shaft_sun/H = PerditionShaftSunNow()
	for(var/client/C)
		PerditionShaftsClient(C, on)
		PerditionShaftSky(C, H)
		for(var/datum/perdition_shaft_spot/B in PerditionShaftsClientPicks(C, H, vt_want))
			wanted[B.key] = B
	PerditionShaftVisibleSync(vt_want)
	for(var/k in wanted)
		PerditionShaftHold(wanted[k])
	for(var/k in perdition_shaft_live.Copy())
		var/obj/perdition_shaft/O = perdition_shaft_live[k]
		if(!O)
			perdition_shaft_live -= k
			continue
		if(O.mark == perdition_shaft_epoch)
			var/olook = PerditionShaftLook(H, O.spot)
			if(O.look != olook)
				O.look = olook
				PerditionShaftApply(O, H, 0)
			continue
		if(!O.dying_until)
			O.dying_until = world.time + glob.PERDITION_SHAFT_FADE_DS
			animate(O, alpha = 0, time = glob.PERDITION_SHAFT_FADE_DS)
			if(O.patch)
				animate(O.patch, alpha = 0, time = glob.PERDITION_SHAFT_FADE_DS)
		else if(world.time >= O.dying_until)
			PerditionShaftRelease(O)

/proc/PerditionShaftVisibleSync(list/want, release = 1)
	if(!PerditionShaftVisibleTiles())
		return
	for(var/k in want)
		if(!perdition_shaft_vt_chunks[k])
			var/list/c = want[k]
			call(perdition_shaft_vt_request)(c[1], c[2], c[3], "shafts")
			perdition_shaft_vt_chunks[k] = c
	if(!release)
		return
	for(var/k in perdition_shaft_vt_chunks.Copy())
		if(!want[k])
			var/list/c = perdition_shaft_vt_chunks[k]
			call(perdition_shaft_vt_release)(c[1], c[2], c[3], "shafts")
			perdition_shaft_vt_chunks -= k

/proc/PerditionShaftEnsure(datum/perdition_shaft_spot/B)
	var/obj/perdition_shaft/O
	while(!O && perdition_shaft_pool.len)
		O = perdition_shaft_pool[perdition_shaft_pool.len]
		perdition_shaft_pool.len--
	if(!O)
		O = new
	var/obj/perdition_shaft_patch/P
	while(!P && perdition_shaft_patch_pool.len)
		P = perdition_shaft_patch_pool[perdition_shaft_patch_pool.len]
		perdition_shaft_patch_pool.len--
	if(!P)
		P = new
	O.key = B.key
	O.spot = B
	O.patch = P
	O.dying_until = 0
	O.tag = null
	O.alpha = 0
	P.alpha = 0
	var/turf/T = locate(clamp(round(B.lx, 1), 1, world.maxx), clamp(round(B.ly, 1), 1, world.maxy), B.z)
	O.loc = T
	P.loc = T
	PerditionShaftKeysBeam(O, (round(B.lx * 7 + B.ly * 3) % 2) ? "a" : "b", 1)
	PerditionShaftKeysPatch(P)
	perdition_shaft_live[B.key] = O
	PerditionShaftApply(O, PerditionShaftSunNow(), 1)
	return O

/proc/PerditionShaftRelease(obj/perdition_shaft/O)
	perdition_shaft_live -= O.key
	animate(O)
	O.particles = null
	O.loc = null
	O.spot = null
	O.dying_until = 0
	var/obj/perdition_shaft_patch/P = O.patch
	O.patch = null
	if(P)
		animate(P)
		P.loc = null
		if(perdition_shaft_patch_pool.len < 60)
			perdition_shaft_patch_pool += P
	if(perdition_shaft_pool.len < 60)
		perdition_shaft_pool += O

/proc/PerditionShaftMasks()
	if(isnull(perdition_shaft_haze_mask))
		perdition_shaft_haze_mask = ("haze" in icon_states(PERDITION_SHAFT_HAZE_ICON)) ? icon(PERDITION_SHAFT_HAZE_ICON, "haze") : 0
		perdition_shaft_window_mask = ("window" in icon_states(PERDITION_SHAFT_PATCH_HAZE_ICON)) ? icon(PERDITION_SHAFT_PATCH_HAZE_ICON, "window") : 0
		perdition_shaft_cut_mask = 0
		if(perdition_shaft_haze_mask)
			var/icon/I = icon(PERDITION_SHAFT_HAZE_ICON, "haze")
			var/w = I.Width()
			var/h = I.Height() / 2
			I.DrawBox(null, 1, 1, w, I.Height())
			I.DrawBox(rgb(255, 255, 255), 1, 1, w, h - 4)
			for(var/i = 1 to 4)
				I.DrawBox(rgb(255, 255, 255, 255 - i * 51), 1, h - 4 + i, w, h - 4 + i)
			perdition_shaft_cut_mask = I

/proc/PerditionShaftKeyChain(obj/A, obj/B, pfx, n, d)
	var/h = 0.1
	var/r = d - h
	A.icon_state = "[pfx]0"
	A.alpha = 255
	B.icon_state = "[pfx]1"
	B.alpha = 0
	for(var/j = 0, j < n / 2, j++)
		if(j)
			animate(alpha = 0, time = r)
		else
			animate(A, alpha = 0, time = r, loop = -1)
		animate(icon_state = "[pfx][(2 * j + 2) % n]", alpha = 0, time = h, easing = JUMP_EASING)
		animate(alpha = 255, time = r)
		animate(alpha = 255, time = h)
	for(var/j = 0, j < n / 2, j++)
		if(j)
			animate(alpha = 255, time = r)
		else
			animate(B, alpha = 255, time = r, loop = -1)
		animate(alpha = 255, time = h)
		animate(alpha = 0, time = r)
		animate(icon_state = "[pfx][(2 * j + 3) % n]", alpha = 0, time = h, easing = JUMP_EASING)

/proc/PerditionShaftScroll(obj/K, mask, dx, dy)
	if(!mask)
		K.filters = null
		return
	K.filters = filter(type = "alpha", icon = mask, x = dx / 2, y = dy / 2)

/proc/PerditionShaftScrollRun(obj/K, dx, dy, t)
	if(!length(K.filters))
		return
	animate(K.filters[1], x = -dx / 2, y = -dy / 2, time = t, loop = -1, flags = ANIMATION_PARALLEL)
	animate(x = dx / 2, y = dy / 2, time = 0.1, easing = JUMP_EASING)

/proc/PerditionShaftKeyPair(atom/movable/O, list/keys, icon_file)
	if(!keys)
		keys = list(new /obj/perdition_shaft_key, new /obj/perdition_shaft_key)
	for(var/obj/K in keys)
		animate(K)
		K.icon = icon_file
	return keys

/proc/PerditionShaftKeysBeam(obj/perdition_shaft/O, kind, cut)
	PerditionShaftMasks()
	O.shimmer_kind = kind
	O.icon_state = "none"
	O.shimmer_keys = PerditionShaftKeyPair(O, O.shimmer_keys, PERDITION_SHAFT_ICON)
	var/obj/A = O.shimmer_keys[1]
	var/obj/B = O.shimmer_keys[2]
	for(var/obj/K in O.shimmer_keys)
		PerditionShaftScroll(K, perdition_shaft_haze_mask, 0, PERDITION_SHAFT_HAZE_SPAN)
		if(cut && perdition_shaft_cut_mask)
			K.filters += filter(type = "alpha", icon = perdition_shaft_cut_mask, y = PERDITION_SHAFT_ART_H / 2 - PERDITION_SHAFT_WINDOW_CUT_ROW)
		if(!(K in O.vis_contents))
			O.vis_contents += K
	PerditionShaftKeyChain(A, B, kind, PERDITION_SHAFT_RAY_KEYS, PERDITION_SHAFT_RAY_KEY_DS)
	var/drift = kind == "b" ? 2 : 1
	var/t = PERDITION_SHAFT_RAY_KEYS * PERDITION_SHAFT_RAY_KEY_DS / drift
	PerditionShaftScrollRun(A, 0, PERDITION_SHAFT_HAZE_SPAN, t)
	PerditionShaftScrollRun(B, 0, PERDITION_SHAFT_HAZE_SPAN, t)

/proc/PerditionShaftKeysPatch(obj/perdition_shaft_patch/P)
	PerditionShaftMasks()
	P.shimmer_kind = "window"
	P.icon_state = "none"
	P.shimmer_keys = PerditionShaftKeyPair(P, P.shimmer_keys, PERDITION_SHAFT_PATCH_ICON)
	var/obj/A = P.shimmer_keys[1]
	var/obj/B = P.shimmer_keys[2]
	if(!(A in P.vis_contents))
		P.vis_contents += A
	P.vis_contents -= B
	B.filters = null
	A.icon_state = "window"
	A.alpha = 255
	PerditionShaftScroll(A, perdition_shaft_window_mask, PERDITION_SHAFT_WINDOW_SPAN, 0)
	PerditionShaftScrollRun(A, PERDITION_SHAFT_WINDOW_SPAN, 0, PERDITION_SHAFT_WINDOW_DS)

/proc/PerditionShaftAlphaAt(datum/perdition_shaft_spot/B, datum/perdition_shaft_sun/H, turf/T)
	if(!H || !T)
		return 0
	var/area/sun_area = T.loc
	var/turf/W = locate(clamp(round(B.lx - sin(H.lean) * B.src_tiles, 1), 1, world.maxx), clamp(round(B.ly + cos(H.lean) * B.src_tiles, 1), 1, world.maxy), B.z)
	if(W && W.loc)
		sun_area = W.loc
	if(sun_area && DnAreaSunMismatch(sun_area, H.sun.is_moon))
		return 0
	return max(0, H.fade * (1 - PerditionShaftOvercast(T)) * glob.PERDITION_SHAFT_INDOOR_BOOST)

/proc/PerditionShaftPatchBudget(datum/perdition_shaft_spot/B, datum/perdition_shaft_sun/H, want)
	if(want <= 0 || !B || !H)
		return 0
	var/across = B.width * 0.55
	var/along = B.width * 0.31 * H.elong
	var/rx = -sin(H.lean)
	var/ry = cos(H.lean)
	var/nx = -ry
	var/ny = rx
	var/best = want
	for(var/list/o in list(list(0, 0), list(across, 0), list(-across, 0), list(0, along), list(0, -along)))
		var/turf/T = locate(clamp(round(B.lx + o[1] * nx + o[2] * rx, 1), 1, world.maxx), clamp(round(B.ly + o[1] * ny + o[2] * ry, 1), 1, world.maxy), B.z)
		if(T)
			best = min(best, LightGlowBudget(T, H.color, best))
	return max(0, best)

/proc/PerditionShaftApply(obj/perdition_shaft/O, datum/perdition_shaft_sun/H, snap)
	var/datum/perdition_shaft_spot/B = O.spot
	if(!B || !H)
		return
	var/obj/perdition_shaft_patch/P = O.patch
	var/tw = world.icon_size
	var/turf/T = O.loc
	var/k = PerditionShaftAlphaAt(B, H, T)
	var/lxr = (B.lx - T.x) * tw + tw / 2
	var/lyr = (B.ly - T.y) * tw + tw / 2
	var/W = PERDITION_SHAFT_ART_W
	var/Hh = PERDITION_SHAFT_ART_H
	var/foot = PERDITION_SHAFT_ART_FOOT
	O.pixel_x = round(lxr - W / 2)
	O.pixel_y = round(lyr - foot)
	var/yb = -Hh / 2 + foot
	var/wpx = B.width * tw
	var/sx = wpx / (W * glob.PERDITION_SHAFT_ART_SHARE)
	var/span = (B.top > 0 ? B.top : B.src_tiles * cos(H.lean) + 0.5) * tw / (Hh - foot - PERDITION_SHAFT_WINDOW_CUT_ROW)
	var/s = -tan(H.lean)
	var/matrix/M = matrix(sx, s * span, -s * span * yb, 0, span, yb * (1 - span))
	var/a = round(clamp(255 * H.alpha_k * k * (0.88 + (round(B.lx * 5 + B.ly * 11) % 5) / 20), 0, 255))
	PerditionShaftMotes(O, a, W, Hh, yb, sx, span, s)
	var/spent = round(a * glob.PERDITION_SHAFT_FOOT_SHARE)
	var/pa = max(0, PerditionShaftPatchBudget(B, H, round(clamp(255 * H.patch_k * k, 0, 255)) + spent) - spent)
	var/across = wpx * 1.1
	var/along = wpx * 0.62 * H.elong
	var/matrix/PM = matrix(across / (PERDITION_SHAFT_PATCH_W * 0.8), 0, 0, 0, along / (PERDITION_SHAFT_PATCH_H * 0.8), 0)
	PM.Turn(-H.lean)
	if(P)
		P.pixel_x = round(lxr - PERDITION_SHAFT_PATCH_W / 2)
		P.pixel_y = round(lyr - PERDITION_SHAFT_PATCH_H / 2)
	if(snap)
		O.transform = M
		O.color = H.color
		animate(O, alpha = a, time = glob.PERDITION_SHAFT_FADE_DS)
		if(P)
			P.transform = PM
			P.color = H.color
			animate(P, alpha = pa, time = glob.PERDITION_SHAFT_FADE_DS)
	else
		animate(O, transform = M, color = H.color, alpha = a, time = glob.PERDITION_SHAFT_GLIDE_DS, flags = ANIMATION_LINEAR_TRANSFORM)
		if(P)
			animate(P, transform = PM, color = H.color, alpha = pa, time = glob.PERDITION_SHAFT_GLIDE_DS)

/proc/PerditionShaftMotes(obj/perdition_shaft/O, a, W, Hh, yb, sx, span, s)
	if(a > 0 && glob.PERDITION_SHAFT_MOTES > 0)
		if(!O.motes)
			O.motes = new
		O.motes.count = glob.PERDITION_SHAFT_MOTES
		O.motes.spawning = glob.PERDITION_SHAFT_MOTES / 50
		O.motes.position = generator("box", list(-W * 0.3, yb, 0), list(W * 0.3, yb + Hh * 0.5, 0))
		O.motes.transform = matrix(1 / sx, -s / sx, 0, 0, 1 / span, 0)
		if(O.particles != O.motes)
			O.particles = O.motes
	else if(O.particles)
		O.particles = null

/proc/PerditionShaftSkyTurf(client/C)
	if(!C || !istype(C.mob, /mob/Players))
		return null
	var/atom/anchor = GfxViewAnchor(C)
	var/turf/T = anchor ? get_turf(anchor) : null
	var/area/A = T ? T.loc : null
	return (A && A.sees_sky) ? T : null

/proc/PerditionShaftSkyAlpha(datum/perdition_shaft_sun/H, turf/T)
	if(!T || !H || H.alpha_k <= 0 || H.fade <= 0)
		return 0
	var/area/A = T.loc
	if(A && DnAreaSunMismatch(A, H.sun.is_moon))
		return 0
	return round(clamp(255 * H.alpha_k * H.fade * glob.PERDITION_SHAFT_SKY_SHARE * (1 - PerditionShaftOvercast(T)), 0, 255))

/proc/PerditionShaftSkyDrop(client/C)
	if(!C)
		return
	if(C.perdition_shaft_sky)
		C.screen -= C.perdition_shaft_sky
		for(var/obj/perdition_shaft/O in C.perdition_shaft_sky)
			animate(O)
			O.particles = null
	C.perdition_shaft_sky = null
	C.perdition_shaft_sky_look = null

/proc/PerditionShaftSkyApply(obj/perdition_shaft/O, list/L, datum/perdition_shaft_sun/H, a, cols, rows, snap)
	var/tw = world.icon_size
	var/W = PERDITION_SHAFT_ART_W
	var/Hh = PERDITION_SHAFT_ART_H
	var/foot = PERDITION_SHAFT_ART_FOOT
	var/s = -tan(H.lean)
	var/side = s >= 0 ? 1 : -1
	O.screen_loc = "SOUTHWEST"
	O.pixel_x = round((0.5 + L[1] * side) * cols * tw - W / 2)
	O.pixel_y = round((0.5 + L[2]) * rows * tw - foot)
	var/yb = -Hh / 2 + foot
	var/sx = L[3] * tw / (W * glob.PERDITION_SHAFT_ART_SHARE)
	var/span = max(rows, 10) * tw * glob.PERDITION_SHAFT_REACH / (Hh - foot)
	var/matrix/M = matrix(sx, s * span, -s * span * yb, 0, span, yb * (1 - span))
	PerditionShaftMotes(O, a, W, Hh, yb, sx, span, s)
	if(snap)
		O.transform = M
		O.color = H.color
		animate(O, alpha = a, time = glob.PERDITION_SHAFT_FADE_DS)
	else
		animate(O, transform = M, color = H.color, alpha = a, time = glob.PERDITION_SHAFT_FADE_DS, flags = ANIMATION_LINEAR_TRANSFORM)

/proc/PerditionShaftSky(client/C, datum/perdition_shaft_sun/H)
	if(!C || !H || !Hd2dShaftEnabled(C) || !istype(C.mob, /mob/Players))
		PerditionShaftSkyDrop(C)
		return
	var/list/layout = glob.PERDITION_SHAFT_SKY_BEAMS
	var/list/dims = GfxCameraViewTiles(C)
	var/a = PerditionShaftSkyAlpha(H, PerditionShaftSkyTurf(C))
	var/snap = 0
	if(C.perdition_shaft_sky && C.perdition_shaft_sky.len != length(layout))
		PerditionShaftSkyDrop(C)
	if(!C.perdition_shaft_sky)
		if(!a || !length(layout))
			return
		C.perdition_shaft_sky = list()
		for(var/list/L in layout)
			var/obj/perdition_shaft/O = new
			O.alpha = 0
			O.screen_loc = "SOUTHWEST"
			PerditionShaftKeysBeam(O, L[4], 0)
			C.perdition_shaft_sky += O
		C.screen += C.perdition_shaft_sky
		snap = 1
	var/look = "[H.key]:[H.color]:[H.alpha_k]:[a]:[dims[1]]:[dims[2]]:[glob.PERDITION_SHAFT_MOTES]:[glob.PERDITION_SHAFT_REACH]:[glob.PERDITION_SHAFT_ART_SHARE]"
	if(look == C.perdition_shaft_sky_look)
		return
	C.perdition_shaft_sky_look = look
	for(var/i = 1 to C.perdition_shaft_sky.len)
		PerditionShaftSkyApply(C.perdition_shaft_sky[i], layout[i], H, a, dims[1], dims[2], snap)

/proc/PerditionShaftsCount()
	return perdition_shaft_live.len
