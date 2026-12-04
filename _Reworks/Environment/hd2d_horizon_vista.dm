#define HORIZON_VISTA_PLANE -3

client
	var/tmp
		horizon_vista_on = TRUE
		horizon_vista_edge = 0
		horizon_vista_scan_t = 0
		horizon_vista_scan_key
		horizon_vista_shown = 0
		horizon_vista_tint
		horizon_vista_frame_key
		horizon_vista_persp_written = -1
		list/horizon_vista_objs

var/global/list/HORIZON_VISTA_LAYERS = list(
	list("sky", 0.02, 1.10),
	list("far_mountains", 0.10, 1.11),
	list("middle_mountains", 0.25, 1.12),
	list("myst", 0.45, 1.13),
	list("far_trees", 0.65, 1.14))

var/global/HORIZON_VISTA_SCALE = 2
var/global/HORIZON_VISTA_OVERLAP = 24
var/global/HORIZON_VISTA_LAYER_W = 320
var/global/HORIZON_VISTA_LAYER_H = 240
var/global/HORIZON_VISTA_COPIES = 5

/obj/horizon_vista_layer
	plane = HORIZON_VISTA_PLANE
	screen_loc = "1,1"
	mouse_opacity = 0
	appearance_flags = PIXEL_SCALE | KEEP_APART | RESET_COLOR
	icon = OUGI_BD_MOUNTAIN_DUSK_ART
	var/tmp
		depth = 0
		copy_n = 0
		last_tx = -99999
		last_key

var/_horizon_vista_boot = _HorizonVistaBoot()

proc/_HorizonVistaBoot()
	spawn(110)
		_HorizonVistaLoop()
	return 1

proc/_HorizonVistaLoop()
	set waitfor = 0
	set background = 1
	while(1)
		for(var/client/C)
			HorizonVistaUpdate(C)
		sleep(world.tick_lag)

proc/HorizonVistaSet(client/C, on)
	if(!C) return
	C.horizon_vista_on = on ? TRUE : FALSE
	HorizonVistaUpdate(C)

proc/HorizonVistaViewInfo(client/C)
	var/list/vt = GfxCameraViewTiles(C)
	var/mag = (C.world_mag > 0) ? C.world_mag : 1
	return list(vt[1] * world.icon_size, vt[2] * world.icon_size, mag, (vt[1] % 2) ? 0 : world.icon_size / 2, (vt[2] % 2) ? 0 : world.icon_size / 2)

proc/HorizonVistaVoidTurf(turf/T)
	if(!T) return 1
	if(istype(T, /turf/Special/Blank)) return 1
	if(istype(T, /turf/Map48/winlu_fantasy_exterior/A5_t0_0)) return 1
	if(T.surface_profile == "sky_void") return 1
	return 0

proc/HorizonVistaEdgeRow(client/C, atom/eye)
	var/turf/E = get_turf(eye)
	if(!E) return 0
	var/turf/MT = get_turf(C.mob)
	var/area/A = MT ? MT.loc : null
	if(!A || !A.sees_sky) return 0
	var/list/vi = HorizonVistaViewInfo(C)
	var/reach = -round(-(vi[2] / world.icon_size / (2 * vi[3]))) + 2
	for(var/yy = E.y + 1, yy <= E.y + reach, yy++)
		if(yy > world.maxy) return yy
		var/hits = 0
		for(var/dx in list(-3, 0, 3))
			if(HorizonVistaVoidTurf(locate(clamp(E.x + dx, 1, world.maxx), yy, E.z))) hits++
		if(hits >= 2) return yy
	return 0

proc/HorizonVistaShow(client/C, on)
	if(on && !C.horizon_vista_objs)
		C.horizon_vista_objs = list()
		for(var/list/L in HORIZON_VISTA_LAYERS)
			for(var/k = 1 to HORIZON_VISTA_COPIES)
				var/obj/horizon_vista_layer/O = new
				O.icon_state = L[1]
				O.depth = L[2]
				O.layer = L[3]
				O.copy_n = k
				C.horizon_vista_objs += O
	if(on == C.horizon_vista_shown) return
	C.horizon_vista_shown = on
	C.horizon_vista_frame_key = null
	if(!C.horizon_vista_objs) return
	if(on) C.screen += C.horizon_vista_objs
	else C.screen -= C.horizon_vista_objs
	for(var/obj/horizon_vista_layer/O in C.horizon_vista_objs)
		O.last_tx = -99999
		O.last_key = null

proc/HorizonVistaEdgeRules(client/C, live)
	if(live)
		if(C.perspective & EDGE_PERSPECTIVE)
			C.perspective &= ~EDGE_PERSPECTIVE
			C.horizon_vista_persp_written = C.perspective
	else if(C.horizon_vista_persp_written >= 0)
		if(C.perspective == C.horizon_vista_persp_written)
			C.perspective |= EDGE_PERSPECTIVE
		C.horizon_vista_persp_written = -1
	var/slack = 0
	if(live)
		var/list/vi = HorizonVistaViewInfo(C)
		slack = vi[2] / (2 * vi[3])
	if(C.gfx_camera_north_slack != slack) C.gfx_camera_north_slack = slack

proc/HorizonVistaUpdate(client/C)
	if(!C) return
	var/atom/eye = (C.horizon_vista_on && !C.ougi_in_display && GfxCameraInUse(C)) ? GfxViewAnchor(C) : null
	var/turf/ET = eye ? get_turf(eye) : null
	if(!ET)
		C.horizon_vista_edge = 0
		C.horizon_vista_scan_key = null
	else
		var/key = "[ET.x],[ET.y],[ET.z],[C.view],[C.world_mag]"
		if(key != C.horizon_vista_scan_key || world.time >= C.horizon_vista_scan_t)
			C.horizon_vista_scan_key = key
			C.horizon_vista_scan_t = world.time + 10
			C.horizon_vista_edge = HorizonVistaEdgeRow(C, eye)
	HorizonVistaEdgeRules(C, C.horizon_vista_edge)
	if(!C.horizon_vista_edge)
		HorizonVistaShow(C, 0)
		return
	HorizonVistaShow(C, 1)
	var/turf/MT = get_turf(C.mob)
	var/tint = DnAreaSkyColor(MT ? MT.loc : null, DnColorNow())
	if(tint != C.horizon_vista_tint)
		C.horizon_vista_tint = tint
		for(var/obj/horizon_vista_layer/TO in C.horizon_vista_objs)
			TO.color = tint
	var/list/vi = HorizonVistaViewInfo(C)
	var/W = vi[1]
	var/H = vi[2]
	var/mag = vi[3]
	var/cam_wx = GfxEyeCenterX(C)
	var/cam_wy = GfxEyeCenterY(C)
	var/frame_key = "[cam_wx]|[cam_wy]|[W]|[H]|[mag]|[C.horizon_vista_edge]"
	if(frame_key == C.horizon_vista_frame_key) return
	C.horizon_vista_frame_key = frame_key
	var/edge_sy = H / 2 + (vi[5] + (C.horizon_vista_edge - 1) * world.icon_size - cam_wy) * mag
	var/lw = HORIZON_VISTA_LAYER_W
	var/lh = HORIZON_VISTA_LAYER_H
	var/t = world.tick_lag
	for(var/obj/horizon_vista_layer/O in C.horizon_vista_objs)
		var/s = HORIZON_VISTA_SCALE * (1 + (mag - 1) * O.depth)
		var/tile_w = lw * s
		var/bottom = H / 2 + (edge_sy - H / 2) * O.depth - HORIZON_VISTA_OVERLAP * mag
		var/raw = cam_wx * O.depth * mag
		var/off = -(raw - round(raw / tile_w) * tile_w)
		var/x0 = W / 2 + off + (O.copy_n - (HORIZON_VISTA_COPIES + 1) / 2) * tile_w - tile_w / 2
		var/sy = s
		if(O.icon_state == "sky") sy = max(s, (H - bottom) / lh + 0.05)
		var/place_key = "[round(x0, 0.25)]|[round(bottom, 0.25)]|[round(sy, 0.001)]|[s]"
		if(place_key == O.last_key) continue
		O.last_key = place_key
		var/matrix/M = matrix(s, 0, x0 + tile_w / 2 - lw / 2, 0, sy, bottom + lh * sy / 2 - lh / 2)
		if(O.last_tx != -99999 && abs(x0 - O.last_tx) < tile_w * 0.4)
			animate(O, transform = M, time = t, easing = LINEAR_EASING)
		else
			animate(O)
			O.transform = M
		O.last_tx = x0
