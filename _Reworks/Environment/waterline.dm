#if fexists("../../Icons/Private/HD2DRipples/ripples_swim.dmi") || fexists("Icons/Private/HD2DRipples/ripples_swim.dmi")
#define WATERLINE_RING_ICON 'Icons/Private/HD2DRipples/ripples_swim.dmi'
#else
#define WATERLINE_RING_ICON 'Icons/CharacterRig/blank.dmi'
#endif
#if fexists("../../Icons/Private/HD2DWaterline/waterline.dmi") || fexists("Icons/Private/HD2DWaterline/waterline.dmi")
#define WATERLINE_LAVA_RING_ICON 'Icons/Private/HD2DWaterline/waterline.dmi'
#else
#define WATERLINE_LAVA_RING_ICON 'Icons/CharacterRig/blank.dmi'
#endif
#define WATERLINE_TAG "waterline"
#define WL_RING_BACK_PLANE -24
#define WL_RING_FRONT_PLANE -23

globalTracker
	var/tmp
		WATERLINE_PUDDLE = 0.10
		WATERLINE_SHALLOW = 0.22
		WATERLINE_DEEP = 0.45
		WATERLINE_LAVA = 0.26
		WATERLINE_DELUGE = 0.3
		WATERLINE_PUDDLE_WIDTH = 0.65
		WATERLINE_SHALLOW_WIDTH = 0.75
		WATERLINE_DEEP_WIDTH = 1
		WATERLINE_LAVA_WIDTH = 0.8
		WATERLINE_TINT = 232
		WATERLINE_LAVA_TINT = 235
		WATERLINE_TEX_SHADE = "#b9c6cf"
		WATERLINE_LAVA_SHADE = "#ffffff"
		WATERLINE_RING_COLOR = null
		WATERLINE_RING_ALPHA = 175
		WATERLINE_LAVA_RING_COLOR = "#ffc460"
		WATERLINE_LAVA_RING_ALPHA = 220
		WATERLINE_LAYER = FLOAT_LAYER
		WATERLINE_RIPPLES = TRUE
		WATERLINE_WAKE_RISE = 2

mob
	var/tmp
		list/wl_parts
		list/wl_rings
		wl_key
		turf/wl_ground
		list/wl_wake

client
	var/tmp
		obj/wl_ring_back_master/wl_ring_back_master
		obj/wl_ring_back_relay/wl_ring_back_relay
		obj/wl_ring_front_master/wl_ring_front_master
		obj/wl_ring_front_relay/wl_ring_front_relay

/obj/wl_ring_back_master
	plane = WL_RING_BACK_PLANE
	appearance_flags = PLANE_MASTER | PIXEL_SCALE
	screen_loc = "LEFT,BOTTOM"
	mouse_opacity = 0
	layer = BACKGROUND_LAYER
	render_target = "*wlringback"

/obj/wl_ring_back_relay
	plane = 0
	screen_loc = "SOUTHWEST"
	layer = MOB_LAYER - 0.01
	mouse_opacity = 0
	render_source = "*wlringback"

/obj/wl_ring_front_master
	plane = WL_RING_FRONT_PLANE
	appearance_flags = PLANE_MASTER | PIXEL_SCALE
	screen_loc = "LEFT,BOTTOM"
	mouse_opacity = 0
	layer = BACKGROUND_LAYER
	render_target = "*wlringfront"

/obj/wl_ring_front_relay
	plane = 0
	screen_loc = "SOUTHWEST"
	layer = MOB_LAYER + 0.006
	mouse_opacity = 0
	render_source = "*wlringfront"

var/wl_ring_awake = 0
var/wl_ring_wake_until = 0
var/list/wl_ring_mobs = list()

proc/WaterlineRingWake()
	wl_ring_wake_until = world.time + 300
	if(wl_ring_awake) return
	wl_ring_awake = 1
	for(var/client/C)
		WaterlineRingClipEnsure(C)
	spawn(0) WaterlineRingSleepLoop()

proc/WaterlineRingSleepLoop()
	while(wl_ring_awake)
		sleep(50)
		for(var/mob/M in wl_ring_mobs.Copy())
			if(!M.wl_rings || !M.z) wl_ring_mobs -= M
		wl_ring_mobs -= null
		if(wl_ring_mobs.len || world.time < wl_ring_wake_until) continue
		wl_ring_awake = 0
		for(var/client/C)
			C.screen -= list(C.wl_ring_back_master, C.wl_ring_back_relay, C.wl_ring_front_master, C.wl_ring_front_relay)

proc/WaterlineRingClipEnsure(client/C)
	if(!C) return
	if(!C.wl_ring_back_master) C.wl_ring_back_master = new()
	if(!C.wl_ring_back_relay) C.wl_ring_back_relay = new()
	if(!C.wl_ring_front_master) C.wl_ring_front_master = new()
	if(!C.wl_ring_front_relay) C.wl_ring_front_relay = new()
	if(wl_ring_awake)
		for(var/obj/O in list(C.wl_ring_back_master, C.wl_ring_back_relay, C.wl_ring_front_master, C.wl_ring_front_relay))
			if(!(O in C.screen)) C.screen += O
	if(GfxReflectionEnabled(C))
		C.wl_ring_back_relay.filters = list(filter(type = "alpha", render_source = "*gfxwatermask"))
		C.wl_ring_front_relay.filters = list(filter(type = "alpha", render_source = "*gfxwatermask"))
	else
		C.wl_ring_back_relay.filters = null
		C.wl_ring_front_relay.filters = null

client/ApplyGraphicsPreferences()
	..()
	WaterlineRingClipEnsure(src)

proc/WaterlineClipPlane(turf/T)
	if(!T || WaterlineIsLava(T)) return 0
	return GfxWaterOpen(T) ? WL_RING_BACK_PLANE : 0

var/list/_waterline_widths
var/_waterline_shows = 0
var/_waterline_clears = 0

proc/WaterlinePuddleObj(turf/T)
	if(!T) return null
	for(var/obj/Map48Flat/O in T)
		if(O.m48_puddle) return O
	return null

proc/WaterlineIsPuddle(turf/T)
	if(!T) return FALSE
	if(T.Deluged || istype(T, /turf/Waters) || istype(T, /turf/Special/Ichor_Water) || istype(T, /turf/Special/Midgar_Ichor)) return FALSE
	return WaterlinePuddleObj(T) ? TRUE : FALSE

proc/WaterlineTurf(turf/T)
	if(!T) return FALSE
	if(!(T.Deluged || istype(T, /turf/Waters) || istype(T, /turf/Special/Ichor_Water) || istype(T, /turf/Special/Midgar_Ichor) || WaterlinePuddleObj(T))) return FALSE
	return !BuildBridgeAt(T)

proc/WaterlineIsLava(turf/T)
	return istype(T, /turf/Waters/Water7) || T.Lava

proc/WaterlineDeluge(turf/T)
	return T.Deluged && !istype(T, /turf/Waters)

proc/WaterlineTexture(turf/T)
	if(WaterlineDeluge(T) && T.effects)
		for(var/image/I in T.effects)
			if(I.icon) return list(I.icon, I.icon_state)
	if(WaterlineIsPuddle(T))
		var/obj/P = WaterlinePuddleObj(T)
		if(P)
			if(length(P.m48_stem)) return list(P.icon, "[P.m48_stem]0")
			return list(P.icon, P.icon_state)
	if(length(T.m48_stem)) return list(T.icon, "[T.m48_stem]0")
	return list(T.icon, T.icon_state)

proc/WaterlineWidths()
	if(_waterline_widths) return _waterline_widths
	_waterline_widths = list()
	for(var/s in icon_states(WATERLINE_RING_ICON))
		if(copytext(s, 1, 2) != "f") continue
		var/n = text2num(copytext(s, 2))
		if(n) _waterline_widths += n
	return _waterline_widths

proc/WaterlineBodyRect(ic)
	if(!ic) return null
	var/list/r = GetBakedHitbox(ic)
	if(!r) r = GetRuntimeRect(ic)
	return r

proc/WaterlineAppearance(ic, st, px, py, a, col, lay, blend)
	var/mutable_appearance/MA = new
	MA.icon = ic
	MA.icon_state = st
	MA.pixel_x = px
	MA.pixel_y = py
	MA.alpha = a
	MA.color = col
	MA.layer = lay
	MA.plane = FLOAT_PLANE
	MA.blend_mode = blend
	MA.appearance_flags = RESET_COLOR | PIXEL_SCALE
	MA.mouse_opacity = 0
	MA.name = WATERLINE_TAG
	return MA

proc/WaterlineCopyExcluded(a)
	if(!a)
		return FALSE
	var/image/I = a
	return I.name == WATERLINE_TAG

/obj/waterline_ring
	mouse_opacity = 0
	density = 0
	Savable = 0
	gfx_transient_visual = 1

proc/WaterlineRingCarrier(mutable_appearance/A, vflags)
	var/obj/waterline_ring/R = new
	R.icon = A.icon
	R.icon_state = A.icon_state
	R.pixel_x = A.pixel_x
	R.pixel_y = A.pixel_y
	R.alpha = A.alpha
	R.color = A.color
	R.plane = A.plane
	R.layer = A.layer
	R.blend_mode = A.blend_mode
	R.appearance_flags = A.appearance_flags
	R.name = A.name
	R.vis_flags = vflags
	return R

mob/proc/RemoveWaterOverlay()
	underlays -= image('The Ripple.dmi', pixel_x=-32, pixel_y=-32)
	WaterlineClear()

mob/proc/WaterlineShow(turf/T)
	var/turf/G = GfxGroundTurf(src)
	if(G) T = G
	underlays -= image('The Ripple.dmi', pixel_x=-32, pixel_y=-32)
	if(!icon || !WaterlineTurf(T))
		WaterlineClear()
		return
	var/guess = 0
	var/list/r = WaterlineBodyRect(icon)
	var/list/cell = IconCellDims(icon)
	if(!r)
		guess = 1
		r = list(round(cell[1] / 4), 0, round(cell[1] / 2), round(cell[2] * 0.85))
	var/lava = WaterlineIsLava(T)
	var/puddle = WaterlineIsPuddle(T)
	var/frac = glob.WATERLINE_DEEP
	var/wk = glob.WATERLINE_DEEP_WIDTH
	if(lava)
		frac = glob.WATERLINE_LAVA
		wk = glob.WATERLINE_LAVA_WIDTH
	else if(puddle)
		frac = glob.WATERLINE_PUDDLE
		wk = glob.WATERLINE_PUDDLE_WIDTH
	else if(WaterlineDeluge(T))
		frac = glob.WATERLINE_DELUGE
		wk = glob.WATERLINE_SHALLOW_WIDTH
	else if(T.Shallow)
		frac = glob.WATERLINE_SHALLOW
		wk = glob.WATERLINE_SHALLOW_WIDTH
	var/L = round(r[2] + r[4] * frac)
	var/list/tex = WaterlineTexture(T)
	var/clip = lava ? 0 : WaterlineClipPlane(T)
	var/key = "[tex[1]]|[tex[2]]|[lava]|[L]|[r[1]]|[r[3]]|[wk]|[guess]|[glob.WATERLINE_RIPPLES]|[clip]"
	if(key == wl_key && wl_parts) return
	WaterlineClear()
	var/list/parts = list()
	var/cx = r[1] + r[3] / 2
	var/list/tc = IconCellDims(tex[1])
	var/tw = max(1, tc[1])
	var/th = max(1, tc[2])
	var/nx = max(1, -round(-(r[3] + 4) / tw))
	var/ny = max(1, -round(-(L - r[2] + 2) / th))
	var/x0 = round(cx - nx * tw / 2)
	var/tint = lava ? glob.WATERLINE_LAVA_TINT : glob.WATERLINE_TINT
	var/shade = lava ? glob.WATERLINE_LAVA_SHADE : glob.WATERLINE_TEX_SHADE
	for(var/j = 1 to ny)
		for(var/i = 0 to nx - 1)
			parts += WaterlineAppearance(tex[1], tex[2], x0 + i * tw, L - j * th, tint, shade, glob.WATERLINE_LAYER, BLEND_INSET_OVERLAY)
	var/list/W = WaterlineWidths()
	var/list/rings
	if(W.len)
		var/want = r[3] * wk
		var/bw = W[1]
		for(var/n in W)
			if(abs(n - want) < abs(bw - want)) bw = n
		var/ring = lava ? WATERLINE_LAVA_RING_ICON : WATERLINE_RING_ICON
		var/list/rc = IconCellDims(ring)
		var/rx = round(cx - rc[1] / 2)
		var/ry = L - round(rc[2] / 2)
		var/rcol = lava ? glob.WATERLINE_LAVA_RING_COLOR : glob.WATERLINE_RING_COLOR
		var/ra = lava ? glob.WATERLINE_LAVA_RING_ALPHA : glob.WATERLINE_RING_ALPHA
		var/pre = glob.WATERLINE_RIPPLES ? "" : "c"
		var/mutable_appearance/back = WaterlineAppearance(ring, "[pre]b[bw]", rx, ry, ra, rcol, FLOAT_LAYER, BLEND_DEFAULT)
		var/mutable_appearance/front = WaterlineAppearance(ring, "[pre]f[bw]", rx, ry, ra, rcol, glob.WATERLINE_LAYER, BLEND_DEFAULT)
		front.appearance_flags |= KEEP_APART
		if(clip)
			back.plane = WL_RING_BACK_PLANE
			back.appearance_flags |= KEEP_APART
			front.plane = WL_RING_FRONT_PLANE
			wl_ring_mobs |= src
			WaterlineRingWake()
		rings = list(WaterlineRingCarrier(back, VIS_UNDERLAY), WaterlineRingCarrier(front, 0))
	if(rings)
		vis_contents += rings
		wl_rings = rings
	overlays += parts
	wl_parts = parts
	wl_key = key
	wl_wake = list(cx, L + glob.WATERLINE_WAKE_RISE)
	_waterline_shows++
	if(gfx_water_mirror) gfx_water_mirror.Sync(src)

mob/proc/WaterlineClear()
	if(!wl_parts && !wl_rings && !wl_key) return
	if(wl_parts) overlays -= wl_parts
	if(wl_rings) vis_contents -= wl_rings
	wl_parts = null
	wl_rings = null
	wl_key = null
	wl_wake = null
	_waterline_clears++
	if(gfx_water_mirror) gfx_water_mirror.Sync(src)

mob/proc/WaterlineSurface()
	if(Flying || is_dashing) return TRUE
	if(passive_handler && passive_handler.Get("Skimming")) return TRUE
	if(HasWaterWalk() || HasGodspeed() >= 2) return TRUE
	if(Secret == "Hamon" && (PoseEnhancement || (SlotlessBuffs && SlotlessBuffs["Sparkling Ripple"]))) return TRUE
	for(var/mob/P in range(1, src))
		if(P.Grab == src) return TRUE
	return FALSE

mob/proc/WaterlineGroundChanged(turf/T)
	if(!WaterlineTurf(T))
		if(wl_key) WaterlineClear()
		return
	if(wl_key)
		WaterlineShow(T)
		return
	if(WaterlineSurface()) return
	WaterlineShow(T)

mob/proc/WaterlineKeep(turf/T)
	var/turf/G = GfxGroundTurf(src)
	if(G != wl_ground)
		wl_ground = G
		WaterlineGroundChanged(G)
	else if(!wl_key && WaterlineTurf(G) && !WaterlineSurface())
		WaterlineShow(G)

mob/Move()
	. = ..()
	if(z && glob)
		var/turf/T = GfxGroundTurf(src)
		if(T != wl_ground)
			wl_ground = T
			WaterlineGroundChanged(T)

mob/proc/WaterlinePurge()
	var/list/o = list()
	for(var/O in overlays)
		if(O:name == WATERLINE_TAG) o += O
	if(o.len) overlays -= o
	var/list/u = list()
	for(var/U in underlays)
		if(U:name == WATERLINE_TAG) u += U
	if(u.len) underlays -= u
	var/list/c = list()
	for(var/obj/waterline_ring/R in vis_contents)
		c += R
	if(c.len) vis_contents -= c
	wl_parts = null
	wl_rings = null
	wl_key = null
	wl_wake = null

mob/proc/WaterlineWakePoint()
	if(!wl_key || !wl_wake || !z) return null
	return list((x - 1) * world.icon_size + step_x + pixel_x + wl_wake[1], (y - 1) * world.icon_size + step_y + pixel_y + wl_wake[2])

mob/Write(savefile/F)
	var/list/P = wl_parts
	var/list/R = wl_rings
	if(P) overlays -= P
	if(R) vis_contents -= R
	. = ..()
	if(P) overlays += P
	if(R) vis_contents += R

mob/Read(savefile/F)
	. = ..()
	WaterlinePurge()

/obj/gfx_water_mirror/Sync(mob/M)
	..()
	if(M && M.wl_key)
		overlays = null
		underlays = null
		alpha = 0

/mob/Admin2/verb/Waterline_Info()
	set category = "Admin"
	set name = "Waterline Info"
	var/n = 0
	for(var/mob/M in world)
		if(M.wl_key) n++
	src << "Waterline | mobs showing [n] | shows [_waterline_shows] | clears [_waterline_clears] | ring widths [json_encode(WaterlineWidths())]"
	if(wl_key)
		src << "You: [wl_key] | parts [wl_parts ? wl_parts.len : 0]"
