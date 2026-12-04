#define PERDITION_SHADOW_PLANE 66
#define PERDITION_STANDING_PLANE 63
#define PERDITION_COVER_PLANE 64
#define PERDITION_SHADOW_COMPOSE_PLANE 62
#define PERDITION_SUN_BUCKET 8
#define PERDITION_SUN_GRID 4
#define PERDITION_CUT_MASK_SIZE 1024
#define PERDITION_SHADOW_INK list(0,0,0,0, 0,0,0,0, 0,0,0,0, 0,0,0,1, 0,0,0,0)
#define PERDITION_STANDING_INK list(0,0,0,0, 0,0,0,0, 0,0,0,0, 0,0,0,1, 1,1,1,0)

globalTracker
	var/tmp
		PERDITION_SUN_STEP_DS = 600
		PERDITION_SUN_RISE_PHASE = 0.9
		PERDITION_SUN_DAY_SPAN = 0.58
		PERDITION_SUN_NOON_ELEVATION = 58
		PERDITION_SUN_NOON_AZIMUTH = 0
		PERDITION_MOON_HIGH_ELEVATION = 46
		PERDITION_SUN_LENGTH_CAP = 1
		PERDITION_SUN_FADE_ELEVATION = 7
		PERDITION_SUN_STRENGTH = 0.5
		PERDITION_MOON_STRENGTH = 0.2
		PERDITION_FULL_MOON_STRENGTH = 0.52
		PERDITION_SKY_RATIO_HIGH = 0.22
		PERDITION_SKY_RATIO_LOW = 0.85
		PERDITION_MOON_SKY_RATIO = 0.5
		PERDITION_SUN_KELVIN_HIGH = 5800
		PERDITION_SUN_KELVIN_LOW = 2000
		PERDITION_SKY_HIGH_COLOR = "#8db4ff"
		PERDITION_SKY_LOW_COLOR = "#9c8fd6"
		PERDITION_SKY_NIGHT_COLOR = "#4f66c4"
		PERDITION_MOON_COLOR = "#cdd9ff"
		PERDITION_SOFT_HIGH = 0.5
		PERDITION_SOFT_ULTRA = 0.8
		PERDITION_SOFT_LOW_SUN = 1.2
		PERDITION_SOFT_HAZE = 1
		PERDITION_CONTACT_SPREAD = 0.012
		PERDITION_CONTACT_CRISP = 0.12
		PERDITION_ROUNDNESS = 0.3
		PERDITION_RECEIVE_GLIDE = 4
		PERDITION_WEATHER_GLIDE = 40
		list/PERDITION_OVERCAST = list("rain" = 0.9, "storm" = 1, "snow" = 0.85, "blizzard" = 1, "dust" = 0.45)
		list/PERDITION_HAZE = list("rain" = 0.5, "storm" = 0.6, "snow" = 0.5, "blizzard" = 0.8, "dust" = 1)

/datum/perdition_sun
	var
		step = -1
		phase = 0
		is_moon = 0
		azimuth = 0
		elevation = 0
		elev01 = 0
		dir_x = 0
		dir_y = -1
		length_k = 1
		strength = 0
		list/fill = list(1, 1, 1)
		soft_px = 0
		sun_color = "#ffffff"
		sky_color = "#ffffff"
		moon_k = 0

/datum/perdition_sun_shape
	var
		src_file
		src_state
		src_dir = SOUTH
		w = 0
		h = 0
		base = 0
		top = 0
		foot_cx = 0
		foot_w = 0
		bottom = 0
		empty = 1
		list/grid
		grid_w = 0
		grid_h = 0

/datum/perdition_sun_driver

var/datum/perdition_sun/perdition_sun_now
var/datum/perdition_sun_driver/perdition_sun_driver
var/perdition_sun_step = -1
var/perdition_sun_glide_until = 0
var/perdition_sun_pass = 0
var/perdition_sun_ticks = 0
var/list/perdition_sun_listeners = list()
var/list/perdition_sun_casters = list()
var/list/perdition_sun_canopies = list()
var/list/perdition_sun_flat_emitters = list()
var/list/perdition_sun_shapes = list()
var/list/perdition_sun_icon_sizes = list()
var/list/perdition_shade_buckets = list()
var/list/perdition_actor_shadows = list()
var/list/perdition_masked_mobs = list()
var/perdition_cut_mask
var/perdition_ext_ready = 0
var/perdition_ext_terrain_shade
var/perdition_ext_terrain_edge
var/perdition_sun_boot = PerditionSunBoot()

client/var/tmp
	obj/perdition_shadow_master/perdition_shadow_master
	obj/perdition_compose_master/perdition_compose_master
	obj/perdition_shadow_inner/perdition_shadow_inner
	obj/perdition_shadow_relay/perdition_shadow_relay
	obj/perdition_standing_master/perdition_standing_master
	obj/perdition_cover_master/perdition_cover_master
	perdition_client_key
	perdition_client_step = -1
	perdition_client_weather_until = 0
	perdition_overcast = 0
	perdition_haze = 0

atom/movable/var/tmp
	obj/perdition_standing_mask/perdition_mask
	obj/perdition_cover_mask/perdition_cover
	perdition_shade_key
	perdition_receive_key
	perdition_receive_shade = 0

obj/MapProp/var/tmp
	obj/perdition_sun_shadow/perdition_shadow
	obj/perdition_sun_shadow/perdition_shadow_far

mob/var/tmp
	list/perdition_edge
	perdition_edge_key

/obj/fx_worldshadow/var/tmp
	perdition_key
	perdition_step = -1
	perdition_w = 0
	list/perdition_aim
	perdition_cut_y
	perdition_far = 0

/obj/perdition_shadow_master
	plane = PERDITION_SHADOW_PLANE
	appearance_flags = PLANE_MASTER | PIXEL_SCALE
	screen_loc = "LEFT,BOTTOM"
	mouse_opacity = 0
	layer = BACKGROUND_LAYER
	render_target = "*perditionshadow"

/obj/perdition_standing_master
	plane = PERDITION_STANDING_PLANE
	appearance_flags = PLANE_MASTER | PIXEL_SCALE
	screen_loc = "LEFT,BOTTOM"
	mouse_opacity = 0
	layer = BACKGROUND_LAYER
	render_target = "*perditionstanding"

/obj/perdition_cover_master
	plane = PERDITION_COVER_PLANE
	appearance_flags = PLANE_MASTER | PIXEL_SCALE
	screen_loc = "LEFT,BOTTOM"
	mouse_opacity = 0
	layer = BACKGROUND_LAYER
	render_target = "*perditioncover"

/obj/perdition_cover_mask
	parent_type = /obj/perdition_standing_mask
	plane = PERDITION_COVER_PLANE

/obj/perdition_compose_master
	plane = PERDITION_SHADOW_COMPOSE_PLANE
	appearance_flags = PLANE_MASTER | PIXEL_SCALE
	screen_loc = "LEFT,BOTTOM"
	mouse_opacity = 0
	layer = BACKGROUND_LAYER
	render_target = "*perditioncompose"

/obj/perdition_shadow_inner
	plane = PERDITION_SHADOW_COMPOSE_PLANE
	screen_loc = "SOUTHWEST"
	layer = 1
	mouse_opacity = 0
	render_source = "*perditionshadow"

/obj/perdition_shadow_relay
	plane = 0
	screen_loc = "SOUTHWEST"
	layer = MOB_LAYER - 0.025
	mouse_opacity = 0
	blend_mode = BLEND_MULTIPLY
	render_source = "*perditioncompose"

/obj/perdition_sun_shadow
	plane = PERDITION_SHADOW_PLANE
	layer = 6
	mouse_opacity = 0
	density = 0
	Savable = 0
	gfx_transient_visual = 1
	gfx_wind_static = 1
	appearance_flags = RESET_COLOR | RESET_ALPHA | RESET_TRANSFORM | KEEP_APART | PIXEL_SCALE
	vis_flags = VIS_INHERIT_ICON | VIS_INHERIT_ICON_STATE | VIS_INHERIT_DIR
	var/tmp
		atom/movable/owner
		list/aim
		cut_y
		far = 0
		filter_key
		step = -1
		datum/perdition_sun_shape/shape
		cx = 0
		cy = 0

/obj/perdition_sun_shadow/New()
	..(null)
	loc = null
	color = PERDITION_SHADOW_INK
	alpha = 0

/obj/perdition_standing_mask
	plane = PERDITION_STANDING_PLANE
	layer = 1
	mouse_opacity = 0
	density = 0
	Savable = 0
	gfx_transient_visual = 1
	gfx_wind_static = 1
	appearance_flags = RESET_COLOR | KEEP_APART
	vis_flags = VIS_INHERIT_ICON | VIS_INHERIT_ICON_STATE | VIS_INHERIT_DIR
	var/tmp
		atom/movable/owner
		copied
		copied_transform
		copied_alpha = -1
		obj/crown

/obj/perdition_standing_mask/New()
	..(null)
	loc = null
	color = PERDITION_STANDING_INK

proc/PerditionSunBoot()
	spawn(120)
		_PerditionSunLoop()
	return 1

proc/_PerditionSunLoop()
	set waitfor = 0
	set background = 1
	while(1)
		PerditionSunTick()
		sleep(10)

proc/PerditionShadowBufferRefresh()
	if(perdition_sun_hook)
		return
	if(!perdition_sun_driver)
		perdition_sun_driver = new
	perdition_sun_hook = perdition_sun_driver
	perdition_sun_step = -1
	PerditionStandingAttachAll()
	for(var/client/C)
		if(!istype(C.mob, /mob/Players))
			continue
		GfxApplyShadowPass(C)

proc/PerditionSunListen(datum/D)
	if(D)
		perdition_sun_listeners |= D

proc/PerditionStandingWant(key, on)
	if(on)
		PerditionShadowBufferRefresh()

proc/PerditionSunState()
	if(!perdition_sun_now)
		perdition_sun_now = PerditionSunAt(PerditionSunPhaseAt(world.time))
	return perdition_sun_now

proc/PerditionSunCycleDs()
	return max(1, glob ? glob.DN_CYCLE_MINUTES : 120) * 600

proc/PerditionSunPhaseAt(t)
	if(!glob || !glob.DAY_NIGHT)
		return 0.2
	var/cyc = PerditionSunCycleDs()
	var/p = ((t + _dn_offset) % cyc) / cyc
	return p < 0 ? p + 1 : p

proc/PerditionSunStepOf(t)
	if(!glob || !glob.DAY_NIGHT)
		return 0
	return floor((t + _dn_offset) / max(10, glob.PERDITION_SUN_STEP_DS))

proc/PerditionSunStepStart(st)
	return st * max(10, glob.PERDITION_SUN_STEP_DS) - _dn_offset

proc/PerditionKelvinRGB(k)
	var/t = k / 100
	var/r
	var/g
	var/b
	if(t <= 66)
		r = 255
		g = 99.4708025861 * log(t) - 161.1195681661
	else
		r = 329.698727446 * ((t - 60) ** -0.1332047592)
		g = 288.1221695283 * ((t - 60) ** -0.0755148492)
	if(t >= 66)
		b = 255
	else if(t <= 19)
		b = 0
	else
		b = 138.5177312231 * log(t - 10) - 305.0447927307
	return list(clamp(r, 0, 255) / 255, clamp(g, 0, 255) / 255, clamp(b, 0, 255) / 255)

proc/PerditionColorUnit(c)
	var/list/n = rgb2num(c)
	return list(n[1] / 255, n[2] / 255, n[3] / 255)

proc/PerditionUnitLerp(list/a, list/b, t)
	t = clamp(t, 0, 1)
	return list(a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t, a[3] + (b[3] - a[3]) * t)

proc/PerditionUnitRGB(list/u)
	return rgb(round(clamp(u[1], 0, 1) * 255), round(clamp(u[2], 0, 1) * 255), round(clamp(u[3], 0, 1) * 255))

proc/PerditionSunAt(p)
	var/datum/perdition_sun/S = new
	S.phase = p
	var/ps = p - glob.PERDITION_SUN_RISE_PHASE
	ps -= floor(ps)
	var/span = clamp(glob.PERDITION_SUN_DAY_SPAN, 0.05, 0.95)
	var/da
	var/high
	if(ps <= span)
		da = ps / span
		high = glob.PERDITION_SUN_NOON_ELEVATION
	else
		da = (ps - span) / (1 - span)
		high = glob.PERDITION_MOON_HIGH_ELEVATION
		S.is_moon = 1
	var/arc = sin(da * 180)
	var/el = high * arc
	S.elevation = el
	S.elev01 = clamp(arc, 0, 1)
	S.azimuth = 90 + (glob.PERDITION_SUN_NOON_AZIMUTH - 90) * 2 * da
	S.dir_x = -sin(S.azimuth)
	S.dir_y = -cos(S.azimuth)
	S.length_k = min(glob.PERDITION_SUN_LENGTH_CAP, 1 / tan(max(1, el)))
	var/fade = clamp(el / max(0.1, glob.PERDITION_SUN_FADE_ELEVATION), 0, 1)
	fade = fade * fade * (3 - 2 * fade)
	var/list/lit
	var/list/sky
	var/ratio
	var/low = 1 - S.elev01
	if(!S.is_moon)
		var/warm = clamp(el / 40, 0, 1)
		lit = PerditionKelvinRGB(glob.PERDITION_SUN_KELVIN_LOW + (glob.PERDITION_SUN_KELVIN_HIGH - glob.PERDITION_SUN_KELVIN_LOW) * sqrt(warm))
		sky = PerditionUnitLerp(PerditionColorUnit(glob.PERDITION_SKY_LOW_COLOR), PerditionColorUnit(glob.PERDITION_SKY_HIGH_COLOR), warm)
		ratio = glob.PERDITION_SKY_RATIO_HIGH + (glob.PERDITION_SKY_RATIO_LOW - glob.PERDITION_SKY_RATIO_HIGH) * low * low
		S.strength = glob.PERDITION_SUN_STRENGTH * fade
	else
		var/mk = MoonEventK()
		S.moon_k = mk
		lit = PerditionColorUnit(glob.PERDITION_MOON_COLOR)
		sky = PerditionColorUnit(glob.PERDITION_SKY_NIGHT_COLOR)
		ratio = glob.PERDITION_MOON_SKY_RATIO
		S.strength = DnLerpNum(glob.PERDITION_MOON_STRENGTH, glob.PERDITION_FULL_MOON_STRENGTH, mk) * fade
	var/list/fill = list()
	for(var/i = 1 to 3)
		var/s = ratio * sky[i]
		fill += s / max(0.001, lit[i] + s)
	S.fill = fill
	S.soft_px = glob.PERDITION_SOFT_LOW_SUN * low
	S.sun_color = PerditionUnitRGB(lit)
	S.sky_color = PerditionUnitRGB(sky)
	return S

proc/PerditionSunOvercastAt(turf/T)
	if(!glob || !glob.WEATHER)
		return 0
	var/k = WxKindAt(T)
	if(!k)
		return 0
	var/v = glob.PERDITION_OVERCAST[k]
	return isnum(v) ? v : 0

proc/PerditionSunHazeAt(turf/T)
	if(!glob || !glob.WEATHER)
		return 0
	var/k = WxKindAt(T)
	if(!k)
		return 0
	var/v = glob.PERDITION_HAZE[k]
	return isnum(v) ? v : 0

proc/PerditionSunKeep(list/fill, s)
	return list(1 - s * (1 - fill[1]), 1 - s * (1 - fill[2]), 1 - s * (1 - fill[3]))

proc/PerditionSunMasterMatrix(datum/perdition_sun/S, s)
	var/kr = s * (1 - S.fill[1])
	var/kg = s * (1 - S.fill[2])
	var/kb = s * (1 - S.fill[3])
	return list(kr, 0, 0, 0, 0, kg, 0, 0, 0, 0, kb, 0, 0, 0, 0, 1, 1 - kr, 1 - kg, 1 - kb, 0)

proc/PerditionSunSoftness(datum/perdition_sun/S, rank, haze)
	var/base = 0
	if(rank >= GFX_QUALITY_ULTRA)
		base = glob.PERDITION_SOFT_ULTRA
	else if(rank >= GFX_QUALITY_HIGH)
		base = glob.PERDITION_SOFT_HIGH
	if(rank < GFX_QUALITY_HIGH)
		return 0
	return round(base + S.soft_px + haze * glob.PERDITION_SOFT_HAZE, 0.05)

proc/PerditionStandingFilter()
	return filter(type = "alpha", render_source = "*perditionstanding", flags = MASK_INVERSE)

proc/PerditionCoverFilter()
	return filter(type = "alpha", render_source = "*perditioncover", flags = MASK_INVERSE)

proc/PerditionSunEnsureClient(client/C)
	if(!C)
		return
	var/flags = C.gfx_shadow_master ? C.gfx_shadow_master.appearance_flags : 0
	if(!C.perdition_standing_master)
		C.perdition_standing_master = new
		C.perdition_standing_master.filters = PerditionCoverFilter()
		C.screen += C.perdition_standing_master
	if(!C.perdition_cover_master)
		C.perdition_cover_master = new
		C.screen += C.perdition_cover_master
	if(!C.perdition_shadow_master)
		C.perdition_shadow_master = new
		C.perdition_shadow_master.filters = PerditionCoverFilter()
		if(flags)
			C.perdition_shadow_master.appearance_flags = flags
		C.perdition_shadow_master.alpha = ShadowLevelFor(C) >= SHADOW_LEVEL_SUN ? 255 : 0
		C.screen += C.perdition_shadow_master
		C.perdition_client_key = null
	if(!C.perdition_compose_master)
		C.perdition_compose_master = new
		if(flags)
			C.perdition_compose_master.appearance_flags = flags
		C.perdition_compose_master.color = list(0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 0)
		C.screen += C.perdition_compose_master
		C.perdition_client_key = null
	if(!C.perdition_shadow_inner)
		C.perdition_shadow_inner = new
		C.perdition_shadow_inner.filters = PerditionStandingFilter()
		C.screen += C.perdition_shadow_inner
	if(!C.perdition_shadow_relay)
		C.perdition_shadow_relay = new
		C.screen += C.perdition_shadow_relay
	if(flags)
		if(C.perdition_shadow_master.appearance_flags != flags)
			C.perdition_shadow_master.appearance_flags = flags
		if(C.perdition_compose_master.appearance_flags != flags)
			C.perdition_compose_master.appearance_flags = flags

proc/PerditionSunMaskOldRelays(client/C, on)
	for(var/obj/O in list(C.gfx_shadow_relay, C.gfx_shadow_light_relay))
		if(on)
			if(!O.filters || !length(O.filters))
				O.filters = PerditionStandingFilter()
		else if(O.filters && length(O.filters))
			O.filters = null

proc/PerditionSunApplyClient(client/C, level, rank)
	if(!C)
		return
	PerditionSunEnsureClient(C)
	if(!C.perdition_shadow_relay)
		return
	var/on = level >= SHADOW_LEVEL_SUN
	C.perdition_shadow_relay.alpha = on ? 255 : 0
	C.perdition_shadow_master.alpha = on ? 255 : 0
	PerditionSunMaskOldRelays(C, level > SHADOW_LEVEL_OFF)
	C.perdition_client_key = null
	if(on)
		PerditionSunClientTick(C, PerditionSunState(), 0)

proc/PerditionSunClientWeather(client/C)
	var/oc = C.perdition_overcast
	var/hz = C.perdition_haze
	var/atom/anchor = GfxViewAnchor(C)
	var/turf/T = anchor ? get_turf(anchor) : null
	if(T)
		var/area/A = T.loc
		if(A && A.sees_sky)
			oc = PerditionSunOvercastAt(T)
			hz = PerditionSunHazeAt(T)
	return list(oc, hz)

proc/PerditionSunClientKey(datum/perdition_sun/S, oc, hz, rank)
	return "[S.step]-[round(oc, 0.05)]-[round(hz, 0.05)]-[rank]-[round(S.strength, 0.01)]"

proc/PerditionSunPrimeClient(client/C)
	if(!C)
		return
	PerditionSunEnsureClient(C)
	PerditionSunClientTick(C, PerditionSunState(), 0, TRUE)

proc/PerditionSunClientSettled(client/C)
	if(!C || !C.perdition_shadow_master || !C.perdition_compose_master)
		return 1
	if(world.time < C.perdition_client_weather_until)
		return 0
	var/list/w = PerditionSunClientWeather(C)
	return PerditionSunClientKey(PerditionSunState(), w[1], w[2], GfxQualityRank(C)) == C.perdition_client_key

proc/PerditionSunClientTick(client/C, datum/perdition_sun/S, glide, instant = FALSE)
	if(!C || !C.perdition_shadow_master || !C.perdition_compose_master || !S)
		return
	var/list/w = PerditionSunClientWeather(C)
	var/weathered = round(w[1], 0.05) != round(C.perdition_overcast, 0.05) || round(w[2], 0.05) != round(C.perdition_haze, 0.05)
	C.perdition_overcast = w[1]
	C.perdition_haze = w[2]
	var/rank = GfxQualityRank(C)
	var/key = PerditionSunClientKey(S, C.perdition_overcast, C.perdition_haze, rank)
	if(key == C.perdition_client_key && !instant)
		return
	var/stepped = C.perdition_client_step != S.step
	C.perdition_client_key = key
	C.perdition_client_step = S.step
	var/t = glob.PERDITION_WEATHER_GLIDE
	if(instant)
		t = 0
		C.perdition_client_weather_until = 0
	else if(stepped && !weathered)
		t = glide
		if(world.time < C.perdition_client_weather_until)
			t = min(t, C.perdition_client_weather_until - world.time)
	else
		C.perdition_client_weather_until = world.time + t
	var/list/M = PerditionSunMasterMatrix(S, S.strength * (1 - C.perdition_overcast))
	var/soft = PerditionSunSoftness(S, rank, C.perdition_haze)
	var/obj/perdition_compose_master/CM = C.perdition_compose_master
	if(t > 0)
		animate(CM, color = M, time = t)
	else
		animate(CM)
		CM.color = M
	var/obj/perdition_shadow_master/PM = C.perdition_shadow_master
	if(soft <= 0)
		if(length(PM.filters) != 1)
			PM.filters = PerditionCoverFilter()
	else if(length(PM.filters) != 2)
		PM.filters = list(filter(type = "blur", size = soft), PerditionCoverFilter())
	else if(t > 0)
		animate(PM.filters[1], size = soft, time = t)
	else
		PM.filters = list(filter(type = "blur", size = soft), PerditionCoverFilter())

proc/PerditionSunTick()
	if(WorldLoading || !glob)
		return
	PerditionShadowBufferRefresh()
	perdition_sun_ticks++
	var/st = PerditionSunStepOf(world.time)
	var/glide = 0
	var/stepped = 0
	if(st != perdition_sun_step || !perdition_sun_now)
		var/jump = perdition_sun_step < 0 || abs(st - perdition_sun_step) > 1
		perdition_sun_step = st
		var/next_t = (glob && glob.DAY_NIGHT) ? PerditionSunStepStart(st + 1) : world.time
		perdition_sun_glide_until = next_t
		var/datum/perdition_sun/S = PerditionSunAt(PerditionSunPhaseAt(next_t))
		S.step = st
		perdition_sun_now = S
		glide = jump ? 0 : max(1, next_t - world.time)
		stepped = 1
	for(var/client/C)
		if(C.perdition_shadow_master)
			PerditionSunClientTick(C, perdition_sun_now, glide)
	if(stepped)
		for(var/datum/D in perdition_sun_listeners)
			if(hascall(D, "PerditionSunStepped"))
				call(D, "PerditionSunStepped")(perdition_sun_now, glide)
		spawn(0)
			PerditionSunAimAll(perdition_sun_now, glide)
	if(perdition_sun_ticks % 10 == 1)
		PerditionStandingEmittersRefresh()

proc/PerditionSunGlideLeft()
	return max(0, perdition_sun_glide_until - world.time)

proc/PerditionSunIconSize(f)
	if(!f)
		return list(world.icon_size, world.icon_size)
	var/list/wh = perdition_sun_icon_sizes[f]
	if(!wh)
		var/icon/I = icon(f)
		wh = list(max(1, I.Width()), max(1, I.Height()))
		perdition_sun_icon_sizes[f] = wh
	return wh

proc/PerditionSunShapeFromCaster(datum/perdition_caster/C, d)
	var/datum/perdition_shape/P = C.shape
	if(!P)
		return null
	var/list/byp = perdition_sun_shapes[P]
	if(!byp)
		byp = list()
		perdition_sun_shapes[P] = byp
	var/key = "[d]"
	var/datum/perdition_sun_shape/H = byp[key]
	if(H)
		return H
	H = new
	byp[key] = H
	H.src_file = C.mask_icon
	H.src_state = C.mask_state
	H.src_dir = d
	H.w = P.width
	H.h = P.height
	if(!P.Silhouette())
		return H
	H.base = P.baseline
	H.top = P.by2
	H.foot_cx = (P.foot_x1 + P.foot_x2 + 1) / 2
	H.foot_w = P.foot_x2 - P.foot_x1 + 1
	H.bottom = P.by1
	H.empty = 0
	return H

proc/PerditionSunShapeGrid(datum/perdition_sun_shape/H)
	if(H.grid)
		return H.grid
	var/icon/I = icon(H.src_file, H.src_state, H.src_dir, 1)
	if(!I || !I.Width())
		I = icon(H.src_file, H.src_state)
	var/c = PERDITION_SUN_GRID
	var/gw = max(1, ceil(H.w / c))
	var/gh = max(1, ceil(H.h / c))
	var/list/g = new /list(gw * gh)
	for(var/gy = 0 to gh - 1)
		var/py = min(H.h, gy * c + c / 2 + 1)
		for(var/gx = 0 to gw - 1)
			var/px = min(H.w, gx * c + c / 2 + 1)
			var/p = I ? I.GetPixel(px, py) : null
			if(!p)
				g[gy * gw + gx + 1] = 0
				continue
			var/list/n = rgb2num(p)
			g[gy * gw + gx + 1] = n.len >= 4 ? n[4] / 255 : 1
	H.grid_w = gw
	H.grid_h = gh
	H.grid = g
	return g

proc/PerditionSunGridAt(datum/perdition_sun_shape/H, ix, iy)
	if(ix < 0 || iy < 0 || ix >= H.w || iy >= H.h)
		return 0
	var/list/g = PerditionSunShapeGrid(H)
	var/gx = floor(ix / PERDITION_SUN_GRID)
	var/gy = floor(iy / PERDITION_SUN_GRID)
	return g[gy * H.grid_w + gx + 1]

proc/PerditionSunCutMask()
	if(!perdition_cut_mask)
		var/icon/I = icon(EnvWhiteIcon())
		I.Scale(PERDITION_CUT_MASK_SIZE, PERDITION_CUT_MASK_SIZE)
		perdition_cut_mask = fcopy_rsc(I)
	return perdition_cut_mask

proc/PerditionSunRoundness(datum/perdition_sun_shape/H)
	var/R = clamp(glob.PERDITION_ROUNDNESS, 0, 1)
	if(!H || H.empty)
		return R
	var/aspect = H.foot_w / max(1, H.top - H.base + 1)
	return R * clamp(1.5 - aspect, 0, 1)

proc/PerditionSunMatrix(datum/perdition_sun/S, base_y, foot_x, sx, sy, lift, r)
	var/k = S.length_k
	var/vx = S.dir_x * k
	var/vy = S.dir_y * k
	r = clamp(r, 0, 1)
	var/px = -S.dir_y
	var/py = S.dir_x
	if(px < 0)
		px = -px
		py = -py
	var/wx = (1 - r) + r * px
	var/wy = r * py
	var/wl = sqrt(wx * wx + wy * wy)
	if(wl > 0.2)
		wx /= wl
		wy /= wl
	var/y0 = base_y * sy
	var/xc = foot_x * sx
	return list(wx * sx, vx * sy, xc - wx * xc - vx * y0, wy * sx, vy * sy, y0 - wy * xc - vy * y0 - lift)

proc/PerditionSunEdgeAlong(z, fx, fy, dx, dy, max_px)
	PerditionExtResolve()
	var/ext = perdition_ext_terrain_edge
	var/S = world.icon_size
	var/tx0 = floor(fx / S) + 1
	var/ty0 = floor(fy / S) + 1
	var/turf/T0 = locate(clamp(tx0, 1, world.maxx), clamp(ty0, 1, world.maxy), z)
	if(!T0)
		return null
	if(ext)
		return call(ext)(T0, fx - (T0.x - 1) * S, fy - (T0.y - 1) * S, dx, dy, max_px)
	return null

proc/PerditionSunShadowFilters(obj/D, base_y, foot_x, cut_y, far, root = FALSE)
	var/crisp = round(glob.PERDITION_CONTACT_CRISP * world.icon_size)
	var/key = "[base_y]|[foot_x]|[isnull(cut_y) ? "-" : round(cut_y, 1)]|[far]|[crisp]|[glob.PERDITION_CONTACT_SPREAD]|[root]"
	if(D:filter_key == key)
		return
	D:filter_key = key
	var/list/fl = PerditionDappleFilters(D)
	if(root)
		fl += filter(type = "alpha", icon = PerditionSunCutMask(), y = round(base_y) - PERDITION_CUT_MASK_SIZE / 2, flags = MASK_INVERSE)
	if(!isnull(cut_y))
		fl += filter(type = "alpha", icon = PerditionSunCutMask(), y = round(cut_y) - PERDITION_CUT_MASK_SIZE / 2, flags = far ? MASK_INVERSE : 0)
	if(glob.PERDITION_CONTACT_SPREAD > 0)
		fl += filter(type = "radial_blur", x = foot_x, y = base_y, size = glob.PERDITION_CONTACT_SPREAD, offset = crisp)
	D.filters = fl

proc/PerditionSunPlace(obj/D, list/m, glide, a = 255)
	var/matrix/M = matrix(m[1], m[2], m[3], m[4], m[5], m[6])
	if(!D.alpha || glide <= 0)
		animate(D)
		D.transform = M
		D.alpha = a
	else
		animate(D, transform = M, alpha = a, time = glide)

proc/PerditionSunHide(obj/perdition_sun_shadow/D)
	if(!D)
		return
	if(D.alpha)
		animate(D)
		D.alpha = 0
	D.aim = null

proc/PerditionSunCasterFor(obj/O)
	var/datum/perdition_caster/C = PerditionCasterOf(O)
	if(!C || C.kind != PERDITION_CASTER_SPRITE || !C.casts_shadow || !C.mask_icon || !C.shape || !C.shape.Silhouette())
		return null
	return C

proc/PerditionSunAttachProp(obj/MapProp/O)
	if(!O || !isturf(O.loc))
		return
	if(!O.perdition_shadow)
		var/obj/perdition_sun_shadow/D = new
		D.owner = O
		O.perdition_shadow = D
	if(!(O.perdition_shadow in O.vis_contents))
		O.vis_contents += O.perdition_shadow

proc/PerditionSunDetachProp(obj/MapProp/O)
	if(!O)
		return
	for(var/obj/perdition_sun_shadow/D in list(O.perdition_shadow, O.perdition_shadow_far))
		O.vis_contents -= D
		D.owner = null
	O.perdition_shadow = null
	O.perdition_shadow_far = null
	PerditionReceiverClear(O)

proc/PerditionSunIndexShadow(obj/perdition_sun_shadow/D, z, cx, cy, list/m, datum/perdition_sun_shape/H, list/into)
	var/list/xs = list()
	var/list/ys = list()
	for(var/list/p in list(list(-H.w / 2, -H.h / 2), list(H.w / 2, -H.h / 2), list(-H.w / 2, H.h / 2), list(H.w / 2, H.h / 2)))
		xs += cx + m[1] * p[1] + m[2] * p[2] + m[3]
		ys += cy + m[4] * p[1] + m[5] * p[2] + m[6]
	var/b = PERDITION_SUN_BUCKET * world.icon_size
	var/bx1 = floor(min(xs) / b)
	var/bx2 = floor(max(xs) / b)
	var/by1 = floor(min(ys) / b)
	var/by2 = floor(max(ys) / b)
	for(var/bx = bx1 to bx2)
		for(var/by = by1 to by2)
			var/k = "[z]:[bx]:[by]"
			var/list/L = into[k]
			if(!L)
				L = list()
				into[k] = L
			L |= D

proc/PerditionSunAimProp(obj/MapProp/O, datum/perdition_sun/S, list/into)
	var/obj/perdition_sun_shadow/D = O.perdition_shadow
	if(!D || !isturf(O.loc))
		return
	var/turf/T = O.loc
	var/area/A = T.loc
	var/datum/perdition_caster/C = (A && A.sees_sky && S.strength > 0.003) ? PerditionSunCasterFor(O) : null
	if(!C)
		PerditionSunHide(D)
		PerditionSunHide(O.perdition_shadow_far)
		return
	var/inherit = C.mask_icon == O.icon && C.mask_state == O.icon_state
	var/datum/perdition_sun_shape/H = PerditionSunShapeFromCaster(C, inherit ? O.dir : C.mask_dir)
	if(!H || H.empty)
		PerditionSunHide(D)
		PerditionSunHide(O.perdition_shadow_far)
		return
	if(!inherit)
		D.vis_flags = 0
		D.icon = C.mask_icon
		D.icon_state = C.mask_state
		D.dir = C.mask_dir
	else if(D.vis_flags != (VIS_INHERIT_ICON | VIS_INHERIT_ICON_STATE | VIS_INHERIT_DIR))
		D.vis_flags = VIS_INHERIT_ICON | VIS_INHERIT_ICON_STATE | VIS_INHERIT_DIR
		D.icon = null
	var/glide = D.step == S.step - 1 ? PerditionSunGlideLeft() : 0
	D.step = S.step
	var/base_y = H.base - H.h / 2
	var/foot_x = H.foot_cx - H.w / 2
	var/IS = world.icon_size
	var/cx = (T.x - 1) * IS + C.mask_x + H.w / 2
	var/cy = (T.y - 1) * IS + C.mask_y + H.h / 2
	var/list/m = PerditionSunMatrix(S, base_y, foot_x, 1, 1, 0, PerditionSunRoundness(H))
	var/reach = max(1, H.top - H.base) * S.length_k
	var/list/edge = PerditionSunEdgeAlong(T.z, cx + foot_x, cy + base_y, S.dir_x, S.dir_y, reach)
	var/cut_y = null
	if(edge)
		cut_y = base_y + edge[1] / max(0.01, S.length_k)
	D.cut_y = cut_y
	D.far = 0
	PerditionSunShadowFilters(D, base_y, foot_x, cut_y, 0, H.bottom < H.base)
	D.aim = m
	D.shape = H
	D.cx = cx
	D.cy = cy
	PerditionSunPlace(D, m, glide)
	PerditionSunIndexShadow(D, T.z, cx, cy, m, H, into)
	if(edge && edge[2] > 0)
		var/obj/perdition_sun_shadow/F = O.perdition_shadow_far
		if(!F)
			F = new
			F.owner = O
			O.perdition_shadow_far = F
		if(!(F in O.vis_contents))
			O.vis_contents += F
		F.vis_flags = D.vis_flags
		F.icon = D.icon
		F.icon_state = D.icon_state
		F.dir = D.dir
		var/fglide = F.step == S.step - 1 ? glide : 0
		F.step = S.step
		var/list/fm = m.Copy()
		fm[3] += S.dir_x * edge[2] * S.length_k
		fm[6] += S.dir_y * edge[2] * S.length_k - edge[2]
		F.cut_y = cut_y
		F.far = 1
		PerditionSunShadowFilters(F, base_y, foot_x, cut_y, 1, H.bottom < H.base)
		F.aim = fm
		F.shape = H
		F.cx = cx
		F.cy = cy
		PerditionSunPlace(F, fm, fglide)
		PerditionSunIndexShadow(F, T.z, cx, cy, fm, H, into)
	else if(O.perdition_shadow_far)
		PerditionSunHide(O.perdition_shadow_far)

proc/PerditionSunAimAll(datum/perdition_sun/S, glide = 0)
	var/pass = ++perdition_sun_pass
	var/list/into = list()
	var/list/drop = list()
	for(var/obj/MapProp/O in perdition_sun_casters)
		if(pass != perdition_sun_pass)
			return
		if(!isturf(O.loc))
			drop += O
			continue
		PerditionSunAttachProp(O)
		PerditionSunAimProp(O, S, into)
		if(world.tick_usage > 60)
			sleep(world.tick_lag)
	perdition_sun_casters -= drop
	perdition_shade_buckets = into
	for(var/obj/MapProp/O in perdition_sun_casters)
		if(pass != perdition_sun_pass)
			return
		PerditionPropReceive(O, S, glide)
		if(world.tick_usage > 60)
			sleep(world.tick_lag)

proc/PerditionSunRegister(obj/MapProp/O)
	if(!O || !isturf(O.loc) || O.gfx_transient_visual || !O.standing)
		return
	perdition_sun_casters |= O
	PerditionStandingAttach(O)
	if(perdition_sun_now)
		PerditionSunAttachProp(O)
		PerditionSunAimProp(O, perdition_sun_now, perdition_shade_buckets)

proc/PerditionSunCastPiece(obj/MapProp/O)
	if(!O || !isturf(O.loc) || O.gfx_transient_visual || !O.standing)
		return
	perdition_sun_casters |= O
	if(perdition_sun_now)
		PerditionSunAttachProp(O)
		PerditionSunAimProp(O, perdition_sun_now, perdition_shade_buckets)

/obj/MapProp/New()
	. = ..()
	spawn(5)
		if(!PerditionTerrainPieceAdd(src))
			PerditionSunRegister(src)
		else
			PerditionSunCastPiece(src)

/obj/MapProp/Del()
	PerditionTerrainPieceDrop(src)
	perdition_sun_casters -= src
	PerditionSunDetachProp(src)
	. = ..()

/obj/Map48Above/New()
	. = ..()
	spawn(5)
		if(isturf(loc) && !PerditionTerrainPieceAdd(src))
			perdition_sun_canopies |= src
			PerditionStandingAttach(src)

/obj/Map48Above/Del()
	PerditionTerrainPieceDrop(src)
	. = ..()

/obj/Map48Flat/New()
	. = ..()
	spawn(6)
		if(!PerditionTerrainPieceAdd(src))
			PerditionSunRegisterFlat(src)

/obj/Map48Flat/Del()
	PerditionTerrainPieceDrop(src)
	. = ..()

proc/PerditionSunRegisterFlat(obj/O)
	if(!O || !isturf(O.loc) || O.gfx_transient_visual)
		return
	var/datum/perdition_shape/P = PerditionShapeOf(O.icon, O.icon_state, O.dir)
	if(!O.sp_light_type && !(P && P.emissive))
		return
	perdition_sun_flat_emitters |= O
	PerditionStandingAttach(O)

proc/PerditionStandingAttach(atom/movable/A)
	if(!A)
		return
	if(!A.perdition_mask)
		var/obj/perdition_standing_mask/K = new
		K.owner = A
		A.perdition_mask = K
	if(!(A.perdition_mask in A.vis_contents))
		A.vis_contents += A.perdition_mask
	PerditionStandingCrown(A)

proc/PerditionCoverAttach(atom/movable/A)
	if(!A)
		return
	if(!A.perdition_cover)
		var/obj/perdition_cover_mask/K = new
		K.owner = A
		A.perdition_cover = K
	if(!(A.perdition_cover in A.vis_contents))
		A.vis_contents += A.perdition_cover

proc/PerditionCoverDetach(atom/movable/A)
	if(!A || !A.perdition_cover)
		return
	A.vis_contents -= A.perdition_cover
	A.perdition_cover.owner = null
	A.perdition_cover = null

proc/PerditionStandingDetach(atom/movable/A)
	if(!A || !A.perdition_mask)
		return
	var/obj/perdition_standing_mask/K = A.perdition_mask
	A.vis_contents -= K
	K.vis_contents.Cut()
	K.crown = null
	K.owner = null
	A.perdition_mask = null

proc/PerditionStandingCrown(atom/movable/A)
	var/obj/perdition_standing_mask/K = A ? A.perdition_mask : null
	if(!K)
		return
	var/obj/C = A.gfx_sway_crown_obj
	if(K.crown == C)
		return
	K.crown = C
	K.vis_contents.Cut()
	var/low = (C && A.filters) ? A.filters["leafsway_low"] : null
	if(C)
		K.vis_contents += C
	K.filters = low ? filter(type = "alpha", icon = low:icon, x = low:x, y = low:y) : null

/obj/GfxLeafWind()
	. = ..()
	PerditionStandingCrown(src)

/obj/GfxLeafWindRest()
	..()
	PerditionStandingCrown(src)

proc/PerditionStandingAttachAll()
	spawn(0)
		for(var/atom/movable/A in perdition_sun_casters)
			if(isturf(A.loc) && !A.perdition_piece_on)
				PerditionStandingAttach(A)
			if(world.tick_usage > 60)
				sleep(world.tick_lag)
		for(var/atom/movable/A in perdition_sun_canopies)
			if(isturf(A.loc) && !A.perdition_cover)
				PerditionStandingAttach(A)
			if(world.tick_usage > 60)
				sleep(world.tick_lag)
		for(var/atom/movable/A in perdition_sun_flat_emitters)
			if(isturf(A.loc))
				PerditionStandingAttach(A)
		PerditionStandingEmittersRefresh()

proc/PerditionStandingEmittersRefresh()
	for(var/obj/O in perdition_sun_flat_emitters)
		if(!isturf(O.loc))
			PerditionStandingDetach(O)
			perdition_sun_flat_emitters -= O
	for(var/datum/lightsource/L in _light_sources)
		var/obj/O = L.src_obj
		if(!istype(O) || !isturf(O.loc) || O.perdition_mask)
			continue
		if(O.layer >= MOB_LAYER - 0.03)
			continue
		perdition_sun_flat_emitters |= O
		PerditionStandingAttach(O)

proc/PerditionOverlayPlane(x)
	try
		return x:plane
	catch
		return FLOAT_PLANE

proc/PerditionStandingMaskMob(mob/M)
	var/obj/perdition_standing_mask/K = M.perdition_mask
	if(!K)
		K = new
		K.owner = M
		K.appearance_flags = RESET_COLOR | RESET_ALPHA | RESET_TRANSFORM | KEEP_APART
		M.perdition_mask = K
		perdition_masked_mobs |= M
	if(!(K in M.vis_contents))
		M.vis_contents += K
	if(K.copied != M.appearance)
		K.copied = M.appearance
		var/list/excl = M.shadow_excl
		var/list/o = list()
		for(var/x in M.overlays)
			if(excl && excl[x])
				continue
			if(PerditionOverlayPlane(x) != FLOAT_PLANE)
				continue
			o += x
		var/list/u = list()
		for(var/x in M.underlays)
			if(excl && excl[x])
				continue
			if(PerditionOverlayPlane(x) != FLOAT_PLANE)
				continue
			u += x
		K.overlays = o
		K.underlays = u
	if(K.copied_transform != M.transform)
		K.copied_transform = M.transform
		K.transform = M.transform
	if(K.copied_alpha != M.alpha)
		K.copied_alpha = M.alpha
		K.alpha = M.alpha

proc/PerditionShadowHit(obj/D, cx, cy, list/m, datum/perdition_sun_shape/H, px, py)
	var/det = m[1] * m[5] - m[2] * m[4]
	if(abs(det) < 0.0001)
		return 0
	var/X = px - cx - m[3]
	var/Y = py - cy - m[6]
	var/lx = (m[5] * X - m[2] * Y) / det
	var/ly = (m[1] * Y - m[4] * X) / det
	if(!isnull(D:cut_y))
		if(D:far ? ly < D:cut_y : ly >= D:cut_y)
			return 0
	var/iy = ly + H.h / 2
	if(iy < H.base)
		return 0
	return PerditionSunGridAt(H, floor(lx + H.w / 2), floor(iy))

proc/PerditionPropShadeHit(obj/perdition_sun_shadow/D, px, py)
	if(!D.owner || !D.aim || !D.alpha || !D.shape)
		return 0
	return PerditionShadowHit(D, D.cx, D.cy, D.aim, D.shape, px, py)

proc/PerditionActorShadeHit(obj/fx_worldshadow/W, px, py)
	var/mob/M = W.owner
	if(!M || !W.perdition_aim || !W.alpha || W.plane != PERDITION_SHADOW_PLANE)
		return 0
	var/list/m = W.perdition_aim
	var/IS = world.icon_size
	var/w = W.perdition_w || IS
	var/cx = (M.x - 1) * IS + M.step_x + M.pixel_x + w / 2
	var/cy = (M.y - 1) * IS + M.step_y + M.pixel_y + W.cached_h / 2
	var/det = m[1] * m[5] - m[2] * m[4]
	if(abs(det) < 0.0001)
		return 0
	var/X = px - cx - m[3]
	var/Y = py - cy - m[6]
	var/lx = (m[5] * X - m[2] * Y) / det
	var/ly = (m[1] * Y - m[4] * X) / det
	if(!isnull(W.perdition_cut_y))
		if(W.perdition_far ? ly < W.perdition_cut_y : ly >= W.perdition_cut_y)
			return 0
	var/y0 = W.cached_gap - W.cached_h / 2
	if(ly < y0 || ly > W.cached_h / 2 - 2)
		return 0
	return abs(lx) <= w * 0.22 ? 1 : 0

proc/PerditionExtResolve()
	if(perdition_ext_ready)
		return
	perdition_ext_ready = 1
	perdition_ext_terrain_shade = text2path("/proc/PerditionTerrainShadeAt")
	perdition_ext_terrain_edge = text2path("/proc/PerditionTerrainEdgeAlong")

proc/PerditionSpriteShadeAt(turf/T, list/pts, atom/movable/self, actors = TRUE)
	if(!T || !pts || !pts.len || !perdition_sun_now || perdition_sun_now.strength <= 0.003)
		return 0
	PerditionExtResolve()
	var/IS = world.icon_size
	var/b = PERDITION_SUN_BUCKET * IS
	var/n = pts.len
	var/list/wxs = new /list(n)
	var/list/wys = new /list(n)
	var/list/hit = new /list(n)
	var/list/cands = list()
	for(var/i = 1 to n)
		var/list/p = pts[i]
		wxs[i] = (T.x - 1) * IS + p[1]
		wys[i] = (T.y - 1) * IS + p[2]
		hit[i] = 0
		var/list/L = perdition_shade_buckets["[T.z]:[floor(wxs[i] / b)]:[floor(wys[i] / b)]"]
		if(L)
			cands |= L
	for(var/obj/perdition_sun_shadow/D in cands)
		if(D.owner == self)
			continue
		for(var/i = 1 to n)
			if(hit[i] >= 1)
				continue
			hit[i] = max(hit[i], PerditionPropShadeHit(D, wxs[i], wys[i]))
	if(actors)
		for(var/obj/fx_worldshadow/W in perdition_actor_shadows)
			var/mob/M = W.owner
			if(!M || M == self || M.z != T.z || abs(M.x - T.x) > 12 || abs(M.y - T.y) > 12)
				continue
			for(var/i = 1 to n)
				if(hit[i] < 1 && PerditionActorShadeHit(W, wxs[i], wys[i]))
					hit[i] = 1
	if(perdition_ext_terrain_shade)
		for(var/i = 1 to n)
			if(hit[i] < 1)
				var/list/p = pts[i]
				hit[i] = max(hit[i], call(perdition_ext_terrain_shade)(T, p[1], p[2]))
	var/sum = 0
	for(var/i = 1 to n)
		sum += clamp(hit[i], 0, 1)
	return sum / n

proc/PerditionReceiverApply(atom/movable/A, shade, glide)
	var/datum/perdition_sun/S = perdition_sun_now
	if(!A || !S)
		return
	var/turf/T = get_turf(A)
	var/s = S.strength * (1 - (T ? PerditionSunOvercastAt(T) : 0)) * clamp(shade, 0, 1)
	var/list/keep = PerditionSunKeep(S.fill, s)
	var/key = "[round(keep[1], 0.02)]-[round(keep[2], 0.02)]-[round(keep[3], 0.02)]"
	var/f = A.filters["perdition_shade"]
	if(!f)
		if(s <= 0.005)
			A.perdition_shade_key = key
			return
		A.filters += filter(type = "color", color = list(1, 0, 0, 0, 1, 0, 0, 0, 1), name = "perdition_shade")
		f = A.filters["perdition_shade"]
		A.perdition_shade_key = null
	if(key == A.perdition_shade_key)
		return
	A.perdition_shade_key = key
	var/list/M = list(keep[1], 0, 0, 0, keep[2], 0, 0, 0, keep[3])
	if(glide > 0)
		animate(f, color = M, time = glide)
	else
		f:color = M

proc/PerditionReceiverClear(atom/movable/A)
	if(!A)
		return
	var/f = A.filters["perdition_shade"]
	if(f)
		A.filters -= f
	A.perdition_shade_key = null
	A.perdition_receive_key = null
	A.perdition_receive_shade = 0

proc/PerditionPropReceive(obj/MapProp/O, datum/perdition_sun/S, glide = 0)
	if(!isturf(O.loc))
		return
	var/turf/T = O.loc
	var/area/A = T.loc
	if(!A || !A.sees_sky)
		return
	var/datum/perdition_caster/C = PerditionCasterOf(O)
	if(!C || C.kind != PERDITION_CASTER_SPRITE)
		return
	var/px = (C.foot_x1 + C.foot_x2 + 1) / 2
	var/py = C.baseline + 2
	var/shade = PerditionSpriteShadeAt(T, list(list(px, py)), O, FALSE)
	O.perdition_receive_shade = shade
	PerditionReceiverApply(O, shade, glide ? PerditionSunGlideLeft() : 0)

proc/PerditionActorReceive(mob/M)
	var/datum/perdition_sun/S = perdition_sun_now
	if(!S)
		return
	var/turf/T = get_turf(M)
	if(!T)
		return
	var/key = "[M.x],[M.y],[M.z],[M.step_x],[M.step_y],[S.step]"
	if(key == M.perdition_receive_key)
		if(M.perdition_receive_shade > 0 && !M.filters["perdition_shade"])
			M.perdition_shade_key = null
			PerditionReceiverApply(M, M.perdition_receive_shade, 0)
		return
	M.perdition_receive_key = key
	var/bw = M.bound_width || world.icon_size
	var/bx = M.step_x + M.bound_x + bw / 2
	var/by = M.step_y + M.bound_y + 2
	var/shade = PerditionSpriteShadeAt(T, list(list(bx - 0.3 * bw, by), list(bx, by), list(bx + 0.3 * bw, by)), M)
	M.perdition_receive_shade = shade
	PerditionReceiverApply(M, shade, glob.PERDITION_RECEIVE_GLIDE)

proc/PerditionActorEdge(mob/M, datum/perdition_sun/S, h, gap)
	var/key = "[M.x],[M.y],[M.z],[M.step_x],[M.step_y],[S.step],[h],[gap]"
	if(key == M.perdition_edge_key)
		return M.perdition_edge
	M.perdition_edge_key = key
	var/IS = world.icon_size
	var/list/wh = PerditionSunIconSize(M.icon)
	var/fx = (M.x - 1) * IS + M.step_x + M.pixel_x + wh[1] / 2
	var/fy = (M.y - 1) * IS + M.step_y + M.pixel_y + gap
	M.perdition_edge = PerditionSunEdgeAlong(M.z, fx, fy, S.dir_x, S.dir_y, max(8, h - gap) * S.length_k)
	return M.perdition_edge

proc/PerditionSunShadowParams()
	var/datum/perdition_sun/S = PerditionSunState()
	var/shear = clamp(S.dir_x * S.length_k, -glob.SHADOW_SHEAR_MAX, glob.SHADOW_SHEAR_MAX)
	var/lenK = glob.SHADOW_LEN_MIN + (glob.SHADOW_LEN_MAX - glob.SHADOW_LEN_MIN) * (1 - S.elev01)
	var/alpha
	var/tint
	if(S.is_moon)
		alpha = 255 * S.strength
		tint = DnLerp(glob.SHADOW_MOON_TINT, glob.MOON_EVENT_TINT, S.moon_k)
	else
		alpha = glob.SHADOW_SUN_ALPHA * S.strength / max(0.01, glob.PERDITION_SUN_STRENGTH) * (1 - DnDarknessFrac())
		tint = glob.SHADOW_SUN_TINT
	return list(shear, lenK, round(alpha), S.is_moon, tint, S.elev01)

/datum/perdition_sun_driver/proc/ScanMob(mob/M, area/MA, list/configs, list/sp)
	PerditionStandingMaskMob(M)
	var/datum/perdition_sun/S = PerditionSunState()
	PerditionActorReceive(M)
	if(!MA || !MA.sees_sky || S.strength <= 0.003 || ShadowSubmerged(M))
		return
	configs += list(list("psun", 0))
	var/h = world.icon_size
	var/gap = 0
	if(M.shadow_pool && M.shadow_pool.len)
		var/obj/fx_worldshadow/W = M.shadow_pool[1]
		h = W.cached_h
		gap = W.cached_gap
	var/list/edge = PerditionActorEdge(M, S, h, gap)
	if(edge && edge[2] > 0)
		configs += list(list("psun", 1))

/datum/perdition_sun_driver/proc/Hide(mob/M)
	if(M && M.perdition_mask && M.perdition_mask.alpha)
		M.perdition_mask.alpha = 0
		M.perdition_mask.copied_alpha = -1
	if(M && M.shadow_pool)
		perdition_actor_shadows -= M.shadow_pool

proc/PerditionSunRelease(obj/fx_worldshadow/W)
	if(!W.perdition_key)
		return
	W.perdition_key = null
	W.perdition_aim = null
	W.perdition_step = -1
	perdition_actor_shadows -= W
	W.filters = null
	W.snap_next = 1

proc/PerditionSunConfigure(obj/fx_worldshadow/W, list/c, sx, sy, opz)
	var/datum/perdition_sun/S = PerditionSunState()
	var/mob/M = W.owner
	if(!M)
		return
	var/far = c[2]
	if(W.plane != PERDITION_SHADOW_PLANE)
		W.plane = PERDITION_SHADOW_PLANE
		W.perdition_key = null
	if(W.color != PERDITION_SHADOW_INK)
		W.color = PERDITION_SHADOW_INK
	var/list/edge = M.perdition_edge
	if(far && (!edge || edge[2] <= 0))
		if(W.alpha)
			animate(W)
			W.alpha = 0
		W.perdition_aim = null
		W.perdition_key = null
		perdition_actor_shadows -= W
		return
	var/altK = 0
	if(opz > 0 && glob.SHADOW_ALT_REF > 0)
		altK = min(opz / glob.SHADOW_ALT_REF, 1)
		var/shrink = 1 - glob.SHADOW_ALT_SHRINK * altK
		sx *= shrink
		sy *= shrink
	var/key = "[S.step]|[sx]|[sy]|[opz]|[W.cached_h]|[W.cached_gap]|[far]|[edge ? "[edge[1]]:[edge[2]]" : "-"]|[W.measure_key]"
	if(key == W.perdition_key && !W.snap_next)
		return
	W.perdition_key = key
	var/list/wh = PerditionSunIconSize(M.icon)
	W.perdition_w = wh[1]
	var/base_y = W.cached_gap - W.cached_h / 2
	var/list/m = PerditionSunMatrix(S, base_y, 0, sx, sy, opz, glob.PERDITION_ROUNDNESS)
	var/cut_y = null
	if(edge)
		cut_y = base_y + edge[1] / max(0.01, S.length_k * max(0.05, sy))
	if(far)
		m[3] += S.dir_x * edge[2] * S.length_k
		m[6] += S.dir_y * edge[2] * S.length_k - edge[2]
	W.perdition_cut_y = cut_y
	W.perdition_far = far
	W.perdition_aim = m
	PerditionSunWorldShadowFilters(W, base_y, cut_y, far)
	var/a = round(255 * (1 - glob.SHADOW_ALT_FADE * altK))
	var/glide = 0
	if(!W.snap_next && W.perdition_step == S.step - 1)
		glide = PerditionSunGlideLeft()
	W.perdition_step = S.step
	W.snap_next = 0
	if(W.pixel_x || W.pixel_y)
		W.pixel_x = 0
		W.pixel_y = 0
		glide = 0
	PerditionSunPlace(W, m, glide, a)
	perdition_actor_shadows |= W

proc/PerditionSunWorldShadowFilters(obj/fx_worldshadow/W, base_y, cut_y, far)
	var/crisp = round(glob.PERDITION_CONTACT_CRISP * world.icon_size)
	var/list/fl = list()
	if(!isnull(cut_y))
		fl += filter(type = "alpha", icon = PerditionSunCutMask(), y = round(cut_y) - PERDITION_CUT_MASK_SIZE / 2, flags = far ? MASK_INVERSE : 0)
	if(glob.PERDITION_CONTACT_SPREAD > 0)
		fl += filter(type = "radial_blur", x = 0, y = base_y, size = glob.PERDITION_CONTACT_SPREAD, offset = crisp)
	W.filters = fl

/mob/Admin2/verb/Perdition_Sun_Info()
	set category = "Perdition Lighting Engine"
	set name = "Perdition Sun Info"
	var/datum/perdition_sun/S = PerditionSunState()
	var/live = 0
	for(var/obj/MapProp/O in perdition_sun_casters)
		if(O.perdition_shadow && O.perdition_shadow.alpha)
			live++
	src << "Perdition sun: step [S.step], phase [round(S.phase, 0.001)], [S.is_moon ? "moon" : "sun"] azimuth [round(S.azimuth, 0.1)] elevation [round(S.elevation, 0.1)], length x[round(S.length_k, 0.01)], strength [round(S.strength, 0.01)], fill [round(S.fill[1], 0.01)] [round(S.fill[2], 0.01)] [round(S.fill[3], 0.01)], sun [S.sun_color], sky [S.sky_color], moon [round(S.moon_k, 0.01)]. Props [perdition_sun_casters.len] ([live] casting), canopies [perdition_sun_canopies.len], flat emitters [perdition_sun_flat_emitters.len], actors casting [perdition_actor_shadows.len], masked mobs [perdition_masked_mobs.len]."
	if(client)
		src << "Your view: overcast [round(client.perdition_overcast, 0.01)], haze [round(client.perdition_haze, 0.01)], softness [PerditionSunSoftness(S, GfxQualityRank(client), client.perdition_haze)] px."
