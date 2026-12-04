#if fexists("../../Icons/Private/Speedline/impact_ink_L.dmi") || fexists("Icons/Private/Speedline/impact_ink_L.dmi")
#define IMPACT_INK_L_ART 'Icons/Private/Speedline/impact_ink_L.dmi'
#else
#define IMPACT_INK_L_ART 'Icons/impact_frames.dmi'
#endif

#if fexists("../../Icons/Private/Speedline/impact_ink_S.dmi") || fexists("Icons/Private/Speedline/impact_ink_S.dmi")
#define IMPACT_INK_S_ART 'Icons/Private/Speedline/impact_ink_S.dmi'
#else
#define IMPACT_INK_S_ART 'Icons/impact_frames.dmi'
#endif

globalTracker
	var/tmp
		IMPACT_FRAMES = TRUE
		IMPACT_BURSTS = TRUE
		IMPACT_RIPPLES = TRUE
		IMPACT_FRAME_CD = 12

obj/Skills/var/ImpactFrame = 0
obj/AutoHitter/var/ImpactFrame = 0

client
	var/tmp
		_if_until = 0
		_zoom_until = 0
		_ripple_until = 0

var/_impact_tick = 0
var/_impact_n = 0

proc/FxHeavyImpact(atom/m, obj/Skills/Z = null, priority = 0)
	if(!glob || !m) return
	var/turf/T = get_turf(m)
	if(!T) return
	if(_impact_tick != world.time)
		_impact_tick = world.time
		_impact_n = 0
	if(++_impact_n > 3 && !priority) return
	if(glob.IMPACT_BURSTS) FxImpactBurst(T, Z)
	for(var/client/C)
		var/mob/CM = C.mob
		if(!CM || CM.z != T.z || get_dist(CM, T) > 15) continue
		if(glob.IMPACT_FRAMES) FxImpactInkClient(C, T)
		if(glob.IMPACT_RIPPLES) FxImpactRippleClient(C, T)

/obj/gfx_impact_ink
	plane = FX_RELAY_PLANE
	layer = 30
	mouse_opacity = 0
	Savable = 0
	gfx_transient_visual = 1
	screen_loc = "1,1"
	appearance_flags = KEEP_APART | RESET_COLOR

/obj/gfx_impact_ink/silhouette
	layer = 31
	appearance_flags = PIXEL_SCALE | KEEP_TOGETHER | KEEP_APART

proc/_ImpactScreenPx(client/C, turf/T)
	var/turf/E = get_turf(C.eye ? C.eye : C.mob)
	if(!E || E.z != T.z) return null
	var/list/vt = GfxCameraViewTiles(C)
	return list(vt[1] * world.icon_size / 2 + (T.x - E.x) * world.icon_size, vt[2] * world.icon_size / 2 + (T.y - E.y) * world.icon_size, vt[1] * world.icon_size, vt[2] * world.icon_size)

proc/_ImpactScreenPxMag(client/C, atom/A)
	var/atom/movable/V = C.eye ? C.eye : C.mob
	var/turf/E = get_turf(V)
	var/turf/T = get_turf(A)
	if(!E || !T || E.z != T.z) return null
	var/list/vt = GfxCameraViewTiles(C)
	var/mag = C.world_mag || 1
	var/vw = vt[1] * world.icon_size
	var/vh = vt[2] * world.icon_size
	var/ax = ismovable(A) ? GfxCameraWorldX(A) - world.icon_size / 2 + 16 : (T.x - 1) * world.icon_size + 16
	var/ay = ismovable(A) ? GfxCameraWorldY(A) - world.icon_size / 2 + 16 : (T.y - 1) * world.icon_size + 16
	return list(vw / 2 + (ax - GfxEyeCenterX(C)) * mag, vh / 2 + (ay - GfxEyeCenterY(C)) * mag, vw, vh, mag)

proc/FxImpactInkClient(client/C, turf/T)
	if(!C || world.time < C._if_until) return
	if(C.prefs && C.prefs.reducedFlashes) return
	var/list/sp = _ImpactScreenPxMag(C, T)
	if(!sp) return
	var/vw = sp[3]
	var/vh = sp[4]
	var/big = vw >= 768 && vh >= 432
	if(!big && (vw < 480 || vh < 270)) return
	C._if_until = world.time + max(4, glob.IMPACT_FRAME_CD)
	var/iw = big ? 768 : 480
	var/ih = big ? 432 : 270
	var/cx = clamp(sp[1], vw * 0.3, vw * 0.7)
	var/cy = clamp(sp[2], vh * 0.3, vh * 0.7)
	var/obj/gfx_impact_ink/K = new
	K.icon = big ? IMPACT_INK_L_ART : IMPACT_INK_S_ART
	var/matrix/M = matrix()
	M.Scale(max(1.6 * vw / iw, 1.45 * vh / ih))
	M.Translate(cx - iw / 2, cy - ih / 2)
	K.transform = M
	C.screen += K
	var/list/plates = list()
	for(var/mob/B in range(1, T))
		if(B.invisibility || !B.icon) continue
		var/list/bp = _ImpactScreenPxMag(C, B)
		if(!bp) continue
		var/obj/gfx_impact_ink/silhouette/P = new
		P.appearance = B.appearance
		P.plane = FX_RELAY_PLANE
		P.layer = 31
		P.mouse_opacity = 0
		P.pixel_x = 0
		P.pixel_y = 0
		P.pixel_z = 0
		P.color = list(0,0,0, 0,0,0, 0,0,0, 1,1,1)
		P.screen_loc = "1:[clamp(round(bp[1] - 16), 0, max(0, vw - 32))],1:[clamp(round(bp[2] - 16), 0, max(0, vh - 32))]"
		var/matrix/PM = matrix(B.transform)
		if(bp[5] != 1) PM.Scale(bp[5])
		PM.Translate(0, B.pixel_z * bp[5])
		P.transform = PM
		plates += P
		C.screen += P
	spawn(1)
		for(var/obj/O in plates)
			if(C) C.screen -= O
			del O
	spawn(4)
		if(C) C.screen -= K
		del K

/obj/gfx_impact_burst
	mouse_opacity = 0
	Savable = 0
	gfx_transient_visual = 1
	plane = 0
	layer = 6.56
	blend_mode = BLEND_ADD

var/list/_impact_burst_pool = list()
var/_impact_burst_tick = 0
var/list/_impact_burst_turfs = list()

proc/FxImpactBurst(turf/T, obj/Skills/Z)
	if(!_hd2d_ember_icon) return
	if(_impact_burst_tick != world.time)
		_impact_burst_tick = world.time
		_impact_burst_turfs.Cut()
	if(_impact_burst_turfs[T]) return
	_impact_burst_turfs[T] = 1
	var/obj/gfx_impact_burst/B
	if(_impact_burst_pool.len)
		B = _impact_burst_pool[_impact_burst_pool.len]
		_impact_burst_pool.len--
	else
		B = new
	if(!B.particles)
		var/particles/P = new
		P.width = 192
		P.height = 192
		P.count = 60
		P.spawning = 0
		P.lifespan = generator("num", 4, 9)
		P.fade = 5
		P.icon = _hd2d_ember_icon
		P.position = generator("circle", 0, 6)
		P.velocity = generator("circle", 8, 26)
		P.gravity = list(0, -0.4)
		P.scale = generator("num", 0.5, 1.1)
		P.grow = -0.04
		B.particles = P
	var/col = Z ? FxIconPaint(Z.icon, Z.icon_state) : null
	B.color = col ? col : "#ffe6c0"
	B.loc = T
	B.particles.spawning = 55
	spawn(2)
		if(B && B.particles) B.particles.spawning = 0
	spawn(16)
		if(B)
			B.loc = null
			_impact_burst_pool += B

proc/FxZoomPunch(client/C, turf/T, mag = 1.05, hold = 2)
	if(!C || !C.client_plane_master || !T) return
	if(C.prefs && C.prefs.reducedFlashes) return
	if(world.time < C._zoom_until) return
	C._zoom_until = world.time + max(4, glob.IMPACT_FRAME_CD)
	var/list/sp = _ImpactScreenPx(C, T)
	if(!sp) return
	var/vw = sp[3]
	var/vh = sp[4]
	var/fx = clamp(sp[1], vw * 0.3, vw * 0.7) - vw / 2
	var/fy = clamp(sp[2], vh * 0.3, vh * 0.7) - vh / 2
	var/matrix/Z = matrix()
	Z.Translate(-fx, -fy)
	Z.Scale(mag)
	Z.Translate(fx, fy)
	if(C.world_mag != 1) Z.Scale(C.world_mag)
	animate(C.client_plane_master, transform = Z, time = 1, easing = QUAD_EASING|EASE_OUT)
	spawn(1 + max(hold, 0))
		if(C && C.client_plane_master)
			animate(C.client_plane_master, transform = C.WorldMagMatrix(), time = 3, easing = QUAD_EASING|EASE_OUT)

proc/FxImpactRippleClient(client/C, turf/T)
	if(!C || !C.client_plane_master || !C.mob) return
	if(world.time < C._ripple_until) return
	C._ripple_until = world.time + max(4, glob.IMPACT_FRAME_CD)
	var/obj/M = C.client_plane_master
	if(M.filters["fx_ripple"]) return
	var/list/sp = _ImpactScreenPx(C, T)
	if(!sp) return
	M.filters += filter(name = "fx_ripple", type = "ripple", x = sp[1], y = sp[2], size = 7, repeat = 24, radius = 4, falloff = 3, flags = WAVE_BOUNDED)
	animate(M.filters["fx_ripple"], radius = round(max(sp[3], sp[4]) * 0.65), size = 1, time = 5)
	spawn(6)
		var/obj/M2 = C ? C.client_plane_master : null
		if(M2)
			var/F = M2.filters["fx_ripple"]
			if(F) M2.filters -= F

/mob/Admin2/verb/Impact_Test()
	set category = "Admin"
	set name = "Impact Test"
	FxHeavyImpact(src)
	src << "Impact package fired on your tile."

/mob/Admin2/verb/Impact_Frames_Toggle()
	set category = "Admin"
	set name = "Impact Frames Toggle"
	glob.IMPACT_FRAMES = !glob.IMPACT_FRAMES
	src << "Impact frames: [glob.IMPACT_FRAMES ? "ON" : "OFF"]."
	Log("Admin", "[ExtractInfo(src)] set impact frames to [glob.IMPACT_FRAMES].")

/mob/Admin2/verb/Impact_Bursts_Toggle()
	set category = "Admin"
	set name = "Impact Bursts Toggle"
	glob.IMPACT_BURSTS = !glob.IMPACT_BURSTS
	src << "Impact bursts: [glob.IMPACT_BURSTS ? "ON" : "OFF"]."
	Log("Admin", "[ExtractInfo(src)] set impact bursts to [glob.IMPACT_BURSTS].")

/mob/Admin2/verb/Impact_Ripples_Toggle()
	set category = "Admin"
	set name = "Impact Ripples Toggle"
	glob.IMPACT_RIPPLES = !glob.IMPACT_RIPPLES
	src << "Impact ripples: [glob.IMPACT_RIPPLES ? "ON" : "OFF"]."
	Log("Admin", "[ExtractInfo(src)] set impact ripples to [glob.IMPACT_RIPPLES].")
