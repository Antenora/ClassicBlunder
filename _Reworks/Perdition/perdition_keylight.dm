#define PERDITION_KEY_SHAPE_PLANE -36
#define PERDITION_KEY_FORM_PLANE -35
#define PERDITION_KEY_PLANE -34
#define PERDITION_KEY_BUFFER_PLANE -33

globalTracker
	var/tmp
		PERDITION_KEY_LEVEL = 0.5
		PERDITION_KEY_TINT = "#ffffff"
		PERDITION_KEY_SCENE_HUE = 0.5
		PERDITION_KEY_ROOM = 1
		PERDITION_KEY_CAVE = 1
		PERDITION_KEY_FORM = 0.3
		PERDITION_KEY_FORM_REACH = 4
		PERDITION_KEY_FORM_SOFT = 3
		PERDITION_KEY_ANGLE = 120
		PERDITION_KEY_GLIDE = 10
		PERDITION_KEY_FADE = 0.2

var/datum/perdition_sun_driver/key_light/perdition_key_driver
var/list/perdition_key_actors = list()
var/list/perdition_key_blocked = list()
var/perdition_key_ticks = 0
var/perdition_key_boot = PerditionKeyBoot()

client/var/tmp
	obj/perdition_key_shape_master/perdition_key_shape_master
	obj/perdition_key_master/perdition_key_master
	obj/perdition_key_base/perdition_key_base
	obj/perdition_key_fade/perdition_key_fade
	obj/perdition_key_fade_green/perdition_key_fade_green
	obj/perdition_key_fade_blue/perdition_key_fade_blue
	obj/perdition_key_form/perdition_key_form
	obj/perdition_key_form_master/perdition_key_form_master
	obj/perdition_key_form_inner/perdition_key_form_inner
	obj/perdition_key_buffer_master/perdition_key_buffer_master
	obj/perdition_key_buffer_base/perdition_key_buffer_base
	obj/perdition_key_buffer_add/perdition_key_buffer_add
	perdition_key_on = 0
	perdition_key_tone
	perdition_key_fade_key
	perdition_key_form_key
	perdition_key_scene

atom/movable/var/tmp/obj/perdition_key_copy/perdition_key_copy

/obj/perdition_key_shape_master
	plane = PERDITION_KEY_SHAPE_PLANE
	appearance_flags = PLANE_MASTER | PIXEL_SCALE
	screen_loc = "LEFT,BOTTOM"
	mouse_opacity = 0
	layer = BACKGROUND_LAYER
	render_target = "*perditionkeyshape"
	color = list(85, 85, 85, 0, 85, 85, 85, 0, 85, 85, 85, 0, 0, 0, 0, 1, 0, 0, 0, 0)

/obj/perdition_key_master
	plane = PERDITION_KEY_PLANE
	appearance_flags = PLANE_MASTER | PIXEL_SCALE
	screen_loc = "LEFT,BOTTOM"
	mouse_opacity = 0
	layer = BACKGROUND_LAYER
	render_target = "*perditionkey"

/obj/perdition_key_base
	plane = PERDITION_KEY_PLANE
	screen_loc = "SOUTHWEST"
	layer = 1
	mouse_opacity = 0
	render_source = "*perditionkeyshape"

/obj/perdition_key_fade
	plane = PERDITION_KEY_PLANE
	screen_loc = "SOUTHWEST"
	layer = 2
	mouse_opacity = 0
	blend_mode = BLEND_SUBTRACT
	render_source = "*fxbase"

/obj/perdition_key_fade_green
	parent_type = /obj/perdition_key_fade
	layer = 2.1

/obj/perdition_key_fade_blue
	parent_type = /obj/perdition_key_fade
	layer = 2.2

/obj/perdition_key_form
	plane = PERDITION_KEY_PLANE
	screen_loc = "SOUTHWEST"
	layer = 3
	mouse_opacity = 0
	blend_mode = BLEND_MULTIPLY
	render_source = "*perditionkeyform"

/obj/perdition_key_form_master
	plane = PERDITION_KEY_FORM_PLANE
	appearance_flags = PLANE_MASTER | PIXEL_SCALE
	screen_loc = "LEFT,BOTTOM"
	mouse_opacity = 0
	layer = BACKGROUND_LAYER
	render_target = "*perditionkeyform"

/obj/perdition_key_form_inner
	plane = PERDITION_KEY_FORM_PLANE
	screen_loc = "SOUTHWEST"
	layer = 1
	mouse_opacity = 0
	appearance_flags = PIXEL_SCALE
	render_source = "*perditionkeyshape"

/obj/perdition_key_buffer_master
	plane = PERDITION_KEY_BUFFER_PLANE
	appearance_flags = PLANE_MASTER | PIXEL_SCALE
	screen_loc = "LEFT,BOTTOM"
	mouse_opacity = 0
	layer = BACKGROUND_LAYER
	render_target = "*perditionkeyed"

/obj/perdition_key_buffer_base
	plane = PERDITION_KEY_BUFFER_PLANE
	screen_loc = "SOUTHWEST"
	layer = 1
	mouse_opacity = 0
	render_source = "*fxbase"

/obj/perdition_key_buffer_add
	plane = PERDITION_KEY_BUFFER_PLANE
	screen_loc = "SOUTHWEST"
	layer = 2
	mouse_opacity = 0
	blend_mode = BLEND_ADD
	render_source = "*perditionkey"

/obj/perdition_key_copy
	plane = PERDITION_KEY_SHAPE_PLANE
	mouse_opacity = 0
	density = 0
	Savable = 0
	gfx_transient_visual = 1
	appearance_flags = RESET_COLOR | RESET_ALPHA | KEEP_APART
	vis_flags = VIS_INHERIT_ICON | VIS_INHERIT_ICON_STATE | VIS_INHERIT_DIR | VIS_INHERIT_LAYER
	var/tmp
		atom/movable/owner
		copied
		copied_alpha = -1

/obj/perdition_key_copy/New()
	..(null)
	loc = null

/obj/perdition_key_copy/block
	appearance_flags = RESET_COLOR | KEEP_APART
	vis_flags = VIS_INHERIT_ICON | VIS_INHERIT_ICON_STATE | VIS_INHERIT_DIR
	color = list(0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0)
	var/tmp/owner_layer

/datum/perdition_sun_driver/key_light/ScanMob(mob/M, area/MA, list/configs, list/sp)
	..()
	PerditionKeyActor(M)

/datum/perdition_sun_driver/key_light/Hide(mob/M)
	..()
	if(M && M.perdition_key_copy && M.perdition_key_copy.alpha)
		M.perdition_key_copy.alpha = 0
		M.perdition_key_copy.copied_alpha = -1

/proc/PerditionKeyOverlayKept(mob/M, x)
	if(!x)
		return 0
	if(M.shadow_excl && M.shadow_excl[x])
		return 0
	if(PerditionOverlayPlane(x) != FLOAT_PLANE)
		return 0
	var/b = x:blend_mode
	return b == BLEND_DEFAULT || b == BLEND_OVERLAY

/proc/PerditionKeyActor(mob/M)
	if(!M || !isturf(M.loc))
		return
	if(M.plane != 0 && M.plane != FLOAT_PLANE)
		return
	var/obj/perdition_key_copy/K = M.perdition_key_copy
	if(!K)
		K = new
		K.owner = M
		M.perdition_key_copy = K
		perdition_key_actors |= M
	if(!(K in M.vis_contents))
		M.vis_contents += K
	if(K.copied != M.appearance)
		K.copied = M.appearance
		var/list/o = list()
		for(var/x in M.overlays)
			if(PerditionKeyOverlayKept(M, x))
				o += x
		var/list/u = list()
		for(var/x in M.underlays)
			if(PerditionKeyOverlayKept(M, x))
				u += x
		K.overlays = o
		K.underlays = u
	if(K.copied_alpha != M.alpha)
		K.copied_alpha = M.alpha
		K.alpha = M.alpha
	var/obj/R = M.character_rig_active ? M.character_rig_visual : null
	for(var/obj/V in K.vis_contents)
		if(V != R)
			K.vis_contents -= V
	if(R && !(R in K.vis_contents))
		K.vis_contents += R

/proc/PerditionKeyActorDrop(atom/movable/A)
	var/obj/perdition_key_copy/K = A ? A.perdition_key_copy : null
	if(!K)
		return
	A.vis_contents -= K
	K.owner = null
	A.perdition_key_copy = null

/proc/PerditionKeyBlock(obj/O)
	if(!O || O.perdition_key_copy || !isturf(O.loc))
		return
	var/obj/perdition_key_copy/block/K = new
	K.owner = O
	O.perdition_key_copy = K
	O.vis_contents += K
	perdition_key_blocked += O
	PerditionKeyBlockCrown(O)

/proc/PerditionKeyBlockCrown(obj/O)
	var/obj/perdition_key_copy/block/K = O.perdition_key_copy
	if(!istype(K))
		return
	if(K.owner_layer != O.layer)
		K.owner_layer = O.layer
		K.layer = O.layer + 0.0000005
	var/obj/C = O.gfx_sway_crown_obj
	if(K.copied == (C ? C : 0))
		return
	K.copied = C ? C : 0
	K.vis_contents.Cut()
	var/low = O.filters ? O.filters["leafsway_low"] : null
	if(C)
		K.vis_contents += C
	K.filters = low ? filter(type = "alpha", icon = low:icon, x = low:x, y = low:y) : null

/proc/PerditionKeyBlockSweep()
	set waitfor = 0
	for(var/obj/O in perdition_sun_casters)
		if(!O.perdition_key_copy)
			PerditionKeyBlock(O)
		if(world.tick_usage > 60)
			sleep(world.tick_lag)
	for(var/obj/O in perdition_sun_canopies)
		if(!O.perdition_key_copy)
			PerditionKeyBlock(O)
		if(world.tick_usage > 60)
			sleep(world.tick_lag)

/proc/PerditionKeyLum(list/c)
	return 0.299 * c[1] + 0.587 * c[2] + 0.114 * c[3]

/proc/PerditionKeyScene(client/C)
	var/atom/anchor = GfxViewAnchor(C)
	var/turf/T = anchor ? get_turf(anchor) : null
	var/area/A = T ? T.loc : null
	var/list/amb = LightAmbientRGB(T)
	var/k = 1
	if(A && A.dark_cave)
		k = glob.PERDITION_KEY_CAVE
	else if(A && A.dn_indoor)
		k = glob.PERDITION_KEY_ROOM
	return list(amb, clamp(glob.PERDITION_KEY_LEVEL * k, 0.05, 0.95))

/proc/PerditionKeyPeak(list/c)
	return max(c[1], c[2], c[3])

/proc/PerditionKeyTone(list/amb, level)
	var/list/t = _FxRGB(glob.PERDITION_KEY_TINT)
	if(!t)
		t = list(255, 255, 255)
	var/pt = max(1, PerditionKeyPeak(t))
	var/pa = max(1, PerditionKeyPeak(amb))
	var/m = clamp(glob.PERDITION_KEY_SCENE_HUE, 0, 1)
	var/list/f = list()
	for(var/i = 1 to 3)
		f += (1 - m) * t[i] / pt + m * amb[i] / pa
	var/pf = max(0.001, PerditionKeyPeak(f))
	var/fill = max(0, level - pa / 255)
	for(var/i = 1 to 3)
		f[i] = clamp(f[i] * fill / pf, 0, 1)
	return f

/proc/PerditionKeyFadeMatrices(list/amb)
	var/s = 1 / max(0.02, glob.PERDITION_KEY_FADE)
	var/r = amb[1] / 255
	var/g = (amb[2] - amb[1]) / 255
	var/b = (amb[3] - amb[1]) / 255
	return list(
		"perdition_key_fade" = list(s, s, s, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, -r * s, -r * s, -r * s, 0),
		"perdition_key_fade_green" = list(-s, -s, -s, 0, s, s, s, 0, 0, 0, 0, 0, 0, 0, 0, 1, -g * s, -g * s, -g * s, 0),
		"perdition_key_fade_blue" = list(-s, -s, -s, 0, 0, 0, 0, 0, s, s, s, 0, 0, 0, 0, 1, -b * s, -b * s, -b * s, 0))

/proc/PerditionKeyFormFilters()
	var/k = clamp(glob.PERDITION_KEY_FORM, 0, 1)
	var/list/fl = list()
	if(glob.PERDITION_KEY_FORM_SOFT > 0)
		fl += filter(type = "blur", size = glob.PERDITION_KEY_FORM_SOFT)
	fl += filter(type = "color", color = list(k, k, k, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1 - k, 1 - k, 1 - k, 1))
	return fl

/proc/PerditionKeyFormOffset()
	var/r = glob.PERDITION_KEY_FORM_REACH
	var/a = glob.PERDITION_KEY_ANGLE
	return list(round(r * cos(a)), round(r * sin(a)))

/proc/PerditionKeyClientWants(client/C)
	if(!C || !glob || !glob.MULTIPLY_REVEAL || !glob.LIGHTING)
		return 0
	if(GfxQualityRank(C) < GFX_QUALITY_MEDIUM || !C.fxlight_relay)
		return 0
	return 1

/proc/PerditionKeyPut(client/C, v)
	var/obj/O = C.vars[v]
	if(!O)
		var/p = text2path("/obj/[v]")
		O = new p
		C.vars[v] = O
		C.screen += O
	else if(!(O in C.screen))
		C.screen += O
	return O

/proc/PerditionKeyTake(client/C, v)
	var/obj/O = C.vars[v]
	if(O)
		C.screen -= O
		C.vars[v] = null

/proc/PerditionKeyRelease(client/C)
	if(!C)
		return
	C.perdition_key_on = 0
	FxApplyRelayBlend(C)
	for(var/v in list("perdition_key_buffer_add", "perdition_key_buffer_base", "perdition_key_buffer_master", "perdition_key_form", "perdition_key_form_inner", "perdition_key_form_master", "perdition_key_fade_blue", "perdition_key_fade_green", "perdition_key_fade", "perdition_key_base", "perdition_key_master"))
		PerditionKeyTake(C, v)
	C.perdition_key_tone = null
	C.perdition_key_fade_key = null
	C.perdition_key_form_key = null
	C.perdition_key_scene = null

/proc/PerditionKeyClient(client/C)
	if(!C)
		return
	PerditionKeyPut(C, "perdition_key_shape_master")
	var/list/sc = PerditionKeyScene(C)
	var/list/amb = sc[1]
	var/level = sc[2]
	var/dark = PerditionKeyPeak(amb) / 255 < level - 0.01
	if(!PerditionKeyClientWants(C) || !dark)
		if(C.perdition_key_on)
			PerditionKeyRelease(C)
		return
	var/sk = "[amb[1]],[amb[2]],[amb[3]]|[level]|[GfxQualityRank(C)]|[glob.PERDITION_KEY_FADE]|[glob.PERDITION_KEY_FORM]|[glob.PERDITION_KEY_FORM_SOFT]|[glob.PERDITION_KEY_FORM_REACH]|[glob.PERDITION_KEY_ANGLE]|[glob.PERDITION_KEY_SCENE_HUE]|[glob.PERDITION_KEY_TINT]"
	if(C.perdition_key_on && sk == C.perdition_key_scene && (perdition_key_ticks % 5) && (C.perdition_key_buffer_master in C.screen))
		return
	C.perdition_key_scene = sk
	var/first = !C.perdition_key_on
	C.perdition_key_on = 1
	var/obj/perdition_key_master/KM = PerditionKeyPut(C, "perdition_key_master")
	PerditionKeyPut(C, "perdition_key_base")
	var/list/fades = PerditionKeyFadeMatrices(amb)
	for(var/v in fades)
		PerditionKeyPut(C, v)
	PerditionKeyPut(C, "perdition_key_buffer_master")
	PerditionKeyPut(C, "perdition_key_buffer_base")
	PerditionKeyPut(C, "perdition_key_buffer_add")
	var/list/f = PerditionKeyTone(amb, level)
	var/tone = "[round(f[1], 0.01)],[round(f[2], 0.01)],[round(f[3], 0.01)]"
	if(tone != C.perdition_key_tone)
		var/list/m = list(f[1], 0, 0, 85, 0, f[2], 0, 85, 0, 0, f[3], 85, 0, 0, 0, 0, 0, 0, 0, 0)
		if(first || !C.perdition_key_tone)
			animate(KM)
			KM.color = m
		else
			animate(KM, color = m, time = glob.PERDITION_KEY_GLIDE)
		C.perdition_key_tone = tone
	var/fk = "[glob.PERDITION_KEY_FADE]|[amb[1]],[amb[2]],[amb[3]]"
	if(fk != C.perdition_key_fade_key)
		for(var/v in fades)
			var/obj/O = C.vars[v]
			if(first || !C.perdition_key_fade_key)
				animate(O)
				O.color = fades[v]
			else
				animate(O, color = fades[v], time = glob.PERDITION_KEY_GLIDE)
		C.perdition_key_fade_key = fk
	var/want_form = glob.PERDITION_KEY_FORM > 0 && GfxQualityRank(C) >= GFX_QUALITY_HIGH
	if(want_form)
		var/obj/perdition_key_form_master/FM = PerditionKeyPut(C, "perdition_key_form_master")
		var/obj/perdition_key_form_inner/FI = PerditionKeyPut(C, "perdition_key_form_inner")
		PerditionKeyPut(C, "perdition_key_form")
		var/list/off = PerditionKeyFormOffset()
		var/ok = "[glob.PERDITION_KEY_FORM]|[glob.PERDITION_KEY_FORM_SOFT]|[off[1]],[off[2]]"
		if(ok != C.perdition_key_form_key)
			C.perdition_key_form_key = ok
			FM.filters = PerditionKeyFormFilters()
			FI.transform = matrix(1, 0, off[1], 0, 1, off[2])
	else
		for(var/v in list("perdition_key_form", "perdition_key_form_inner", "perdition_key_form_master"))
			PerditionKeyTake(C, v)
		C.perdition_key_form_key = null
	if(first)
		FxApplyRelayBlend(C)

/proc/PerditionKeyBoot()
	spawn(130)
		_PerditionKeyLoop()
	return 1

/proc/_PerditionKeyLoop()
	set waitfor = 0
	set background = 1
	while(1)
		if(glob)
			perdition_key_ticks++
			PerditionKeyDriverEnsure()
			for(var/client/C)
				PerditionKeyClient(C)
			for(var/obj/O in perdition_key_blocked)
				PerditionKeyBlockCrown(O)
			if(perdition_key_ticks % 5 == 1)
				PerditionKeyPrune()
				PerditionKeyBlockSweep()
		sleep(10)

/proc/PerditionKeyPrune()
	for(var/atom/movable/A in perdition_key_actors)
		if(!A.loc)
			PerditionKeyActorDrop(A)
			perdition_key_actors -= A
	for(var/atom/movable/A in perdition_key_blocked)
		if(!A.loc)
			PerditionKeyActorDrop(A)
			perdition_key_blocked -= A
	perdition_key_actors -= null
	perdition_key_blocked -= null

/proc/PerditionKeyDriverEnsure()
	if(istype(perdition_sun_driver, /datum/perdition_sun_driver/key_light))
		return
	if(!perdition_key_driver)
		perdition_key_driver = new
	var/was = perdition_sun_hook && perdition_sun_hook == perdition_sun_driver
	perdition_sun_driver = perdition_key_driver
	if(was)
		perdition_sun_hook = perdition_key_driver

/mob/Admin2/verb/Perdition_Key_Light_Info()
	set category = "Perdition Lighting Engine"
	set name = "Perdition Key Light Info"
	var/list/sc = client ? PerditionKeyScene(client) : list(list(255, 255, 255), glob.PERDITION_KEY_LEVEL)
	src << "Perdition Key Light: here [client && client.perdition_key_on ? "lit" : "idle"], level [round(sc[2], 0.01)], scene ambient peak [round(PerditionKeyPeak(sc[1]))], stage light [client ? client.perdition_key_tone : "-"], actors [perdition_key_actors.len], occluders [perdition_key_blocked.len]."
