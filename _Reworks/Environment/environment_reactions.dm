//footprints, rain/snow impacts and water ripples - hard-capped, spawned around active views
#if (fexists("../../Icons/Private/HD2DRipples/ripple_step.dmi") || fexists("Icons/Private/HD2DRipples/ripple_step.dmi")) && (fexists("../../Icons/Private/HD2DRipples/ripple_drop.dmi") || fexists("Icons/Private/HD2DRipples/ripple_drop.dmi"))
#define GFX_RIPPLE_ART 1
#define GFX_RIPPLE_STEP_ICON 'Icons/Private/HD2DRipples/ripple_step.dmi'
#define GFX_RIPPLE_DROP_ICON 'Icons/Private/HD2DRipples/ripple_drop.dmi'
#else
#define GFX_RIPPLE_ART 0
#define GFX_RIPPLE_STEP_ICON 'Icons/CharacterRig/blank.dmi'
#define GFX_RIPPLE_DROP_ICON 'Icons/CharacterRig/blank.dmi'
#endif
#define GFX_REACTION_PASS_DS 5
#define GFX_RIPPLE_STEP_HALF_W 48
#define GFX_RIPPLE_STEP_HALF_H 24
#define GFX_RAIN_RING_ART_HALF_W 24
#define GFX_RAIN_RING_ART_HALF_H 16
#define GFX_RAIN_RING_REACH_W 18
#define GFX_RAIN_RING_REACH_H 9

globalTracker
	var/tmp
		RIPPLE_NIGHT_RGB = 1.7
		RIPPLE_NIGHT_ALPHA = 2.2
		RAIN_RING_RATE = 0.35
		RAIN_RING_STORM_RATE = 0.7

mob/Players
	var/tmp
		turf/_gfx_reaction_turf
		_gfx_last_footprint = 0
		_gfx_last_water_ripple = 0
		_gfx_wet_until = 0
		_gfx_snow_until = 0

obj/Skills/Projectile/_Projectile
	var/tmp
		turf/_gfx_water_center_turf
		_gfx_last_water_ripple = 0

client
	var/tmp
		list/gfx_rain_water
		gfx_rain_water_key

var/icon/_gfx_footprint_icon = BAKED_REACT_FOOTPRINT
var/_gfx_footprint_count = 0
var/_gfx_splash_count = 0
var/_gfx_water_ripple_count = 0
var/_gfx_water_ripple_spawns = 0
var/list/_gfx_ripple_night_color
var/_gfx_ripple_night_at = -100
var/list/_gfx_splash_recent = list()
var/list/_gfx_water_ripple_recent = list()

/obj/gfx_footprint
	plane = SHADOW_PLANE
	layer = 0.7
	mouse_opacity = 0
	density = 0
	Savable = 0
	gfx_transient_visual = 1

/obj/gfx_water_ripple
	icon = GFX_RIPPLE_STEP_ICON
	plane = 0
	layer = MOB_LAYER - 0.05
	mouse_opacity = 0
	density = 0
	blend_mode = BLEND_DEFAULT
	appearance_flags = KEEP_APART | RESET_COLOR | RESET_ALPHA | RESET_TRANSFORM | PIXEL_SCALE
	animate_movement = NO_STEPS
	Savable = 0
	gfx_transient_visual = 1

proc/GfxTurfWeatherExposed(turf/T)
	if(!T) return FALSE
	var/area/A = T.loc
	return A && A.sees_sky

proc/GfxPrecipitationImpactBlocked(turf/T)
	if(!T || IsLightOccluder(T)) return TRUE
	if(istype(T, /turf/CustomTurf) && T:Roof) return TRUE
	//impacts belong on the ground, not on top of a canopy, bridge or roof
	for(var/atom/movable/O in T)
		if(O.foreground_occluder || O.opacity || istype(O, /obj/LifeSkills/Tree)) return TRUE
	return FALSE

proc/GfxMaybeLeaveFootprint(mob/Players/P)
	if(!P || !P.client) return
	var/turf/T = GfxGroundTurf(P)
	if(!T) return
	if(GfxSupportsWaterRipple(T))
		P._gfx_wet_until = max(P._gfx_wet_until, world.time + 120)
		//ten-tick idle cadence overlaps rings so treading water never dead-pauses
		var/ripple_interval = (T != P._gfx_reaction_turf) ? 5 : 10
		if(!P.Flying && world.time - P._gfx_last_water_ripple >= ripple_interval)
			GfxSpawnWaterRipple(T, P, P.Swim ? 1.1 : 0.95)
			P._gfx_last_water_ripple = world.time
		P._gfx_reaction_turf = T
		return
	if(world.time - P._gfx_last_footprint < 4 || T == P._gfx_reaction_turf) return
	P._gfx_reaction_turf = T
	var/kind = WxKindAt(T)
	var/exposed = GfxTurfWeatherExposed(T)
	if(exposed && (kind == "rain" || kind == "storm"))
		P._gfx_wet_until = world.time + (kind == "storm" ? 140 : 110)
	if(exposed && (kind == "snow" || kind == "blizzard"))
		P._gfx_snow_until = world.time + (kind == "blizzard" ? 90 : 65)
	var/snow = world.time < P._gfx_snow_until
	var/wet = world.time < P._gfx_wet_until
	if(!snow && !wet) return
	var/cap = max(24, round(120 * GfxBudgetScale()))
	if(_gfx_footprint_count >= cap) return
	var/obj/gfx_footprint/F = new(T)
	F.icon = _gfx_footprint_icon
	if(snow)
		F.plane = 0
		F.layer = 2.05
		F.color = "#d8e8f4"
		F.alpha = round(92 * clamp((P._gfx_snow_until - world.time) / 65, 0.3, 1))
	else
		F.color = "#16202a"
		F.alpha = round(48 * clamp((P._gfx_wet_until - world.time) / 110, 0.25, 1))
	F.dir = P.dir
	var/fhalf = world.icon_size / 2
	F.pixel_x = clamp(GfxGroundOffsetX(P, T), 6 - fhalf, fhalf - 6) + fhalf - 16
	F.pixel_y = clamp(GfxGroundOffsetY(P, T), 6 - fhalf, fhalf - 6) + fhalf - 16
	_gfx_footprint_count++
	P._gfx_last_footprint = world.time
	spawn(snow ? 450 : 180)
		if(F) animate(F, alpha = 0, time = 40)
		sleep(40)
		// Another cleanup path may release the effect while this delayed fade is asleep.
		if(F) F.loc = null
		_gfx_footprint_count = max(0, _gfx_footprint_count - 1)

proc/GfxSupportsWaterRipple(turf/T)
	return T && (GfxIsWaterSurface(T) || WaterlineIsPuddle(T)) && !T.Lava && !GfxWaterCovered(T) && !Map48IsFall(T)

//ring radius is 12x5px; only let it cross a tile edge when that neighbor is water too
proc/GfxWaterRippleOffsets(atom/movable/source, turf/T)
	var/half = world.icon_size / 2
	var/rx = half - 12
	var/ry = half - 5
	var/ox = source ? GfxGroundOffsetX(source, T) : 0
	var/oy = source ? GfxGroundOffsetY(source, T) : 0
	if(ox > rx && !GfxSupportsWaterRipple(get_step(T, EAST))) ox = rx
	if(ox < -rx && !GfxSupportsWaterRipple(get_step(T, WEST))) ox = -rx
	if(oy > ry && !GfxSupportsWaterRipple(get_step(T, NORTH))) oy = ry
	if(oy < -ry && !GfxSupportsWaterRipple(get_step(T, SOUTH))) oy = -ry
	//two water neighbors can meet around a dry diagonal corner - clamp one axis or the ellipse corners trespass
	var/diag
	if(ox > rx && oy > ry) diag = NORTHEAST
	else if(ox > rx && oy < -ry) diag = SOUTHEAST
	else if(ox < -rx && oy > ry) diag = NORTHWEST
	else if(ox < -rx && oy < -ry) diag = SOUTHWEST
	if(diag && !GfxSupportsWaterRipple(get_step(T, diag)))
		if(abs(ox) - rx >= abs(oy) - ry) ox = ox > 0 ? rx : -rx
		else oy = oy > 0 ? ry : -ry
	return list(clamp(ox, -half, half - 1) + half - 16, clamp(oy, -half, half - 1) + half - 16)

proc/GfxWaterRipplePoint(atom/movable/source, turf/T)
	if(ismob(source))
		var/mob/M = source
		var/list/W = M.WaterlineWakePoint()
		if(islist(W) && W.len >= 2) return W
	var/list/o = GfxWaterRippleOffsets(source, T)
	return list((T.x - 1) * world.icon_size + o[1] + 16, (T.y - 1) * world.icon_size + o[2] + 16)

proc/GfxRippleNightColor()
	if(world.time - _gfx_ripple_night_at < 10) return _gfx_ripple_night_color
	_gfx_ripple_night_at = world.time
	var/wn = _Hd2dFogNight()
	if(wn <= 0.01)
		_gfx_ripple_night_color = null
		return null
	var/kr = 1 + (glob.RIPPLE_NIGHT_RGB - 1) * wn
	var/ka = 1 + (glob.RIPPLE_NIGHT_ALPHA - 1) * wn
	_gfx_ripple_night_color = list(kr, 0, 0, 0, 0, kr, 0, 0, 0, 0, kr, 0, 0, 0, 0, ka, 0, 0, 0, 0)
	return _gfx_ripple_night_color

proc/GfxSpawnWaterRipple(turf/T, atom/movable/source, strength = 1)
	if(source)
		var/turf/ground = GfxGroundTurf(source)
		//under pixel movement the turf crossing can beat the visible center; the microstep hook will retry
		if(!GfxSupportsWaterRipple(ground)) return
		T = ground
	if(!GfxSupportsWaterRipple(T)) return
	if(_gfx_water_ripple_recent[T] && world.time - _gfx_water_ripple_recent[T] < 2) return
	var/cap = max(24, round(96 * GfxBudgetScale()))
	if(_gfx_water_ripple_count >= cap) return
	var/list/at = GfxWaterRipplePoint(source, T)
	var/IS = world.icon_size
	var/turf/RT = locate(floor(at[1] / IS) + 1, floor(at[2] / IS) + 1, T.z)
	if(!RT) return
	_gfx_water_ripple_recent[T] = world.time
	var/obj/gfx_water_ripple/R = new(RT)
	R.plane = WaterlineClipPlane(RT)
	if(R.plane) WaterlineRingWake()
	R.icon_state = "step[rand(1, 3)]"
	R.pixel_x = round(at[1] - (RT.x - 1) * IS - GFX_RIPPLE_STEP_HALF_W)
	R.pixel_y = round(at[2] - (RT.y - 1) * IS - GFX_RIPPLE_STEP_HALF_H)
	R.alpha = round(clamp(strength, 0.25, 1) * 230)
	R.color = GfxRippleNightColor()
	_gfx_water_ripple_count++
	_gfx_water_ripple_spawns++
	spawn(14)
		if(R) R.loc = null
		_gfx_water_ripple_count = max(0, _gfx_water_ripple_count - 1)

proc/GfxRainRingOpen(turf/T)
	if(!GfxSupportsWaterRipple(T) || !GfxTurfWeatherExposed(T) || GfxPrecipitationImpactBlocked(T)) return FALSE
	for(var/obj/O in T)
		if(O.gfx_transient_visual || O.invisibility || (!O.icon && !length(O.overlays))) continue
		if(istype(O, /obj/Map48Above)) return FALSE
		if(_GfxMapStanding(O) || O.density || O.opacity || O.foreground_occluder) return FALSE
		var/p = SurfaceProfileOf(O)
		if(p == "floor" || p == "ground_flat" || p == "flat_decal" || p == "wall_decor" || p == "water") continue
		return FALSE
	return TRUE

proc/GfxRainRingWater(client/C)
	var/atom/A = GfxViewAnchor(C)
	var/turf/center = A ? get_turf(A) : null
	if(!center) return null
	var/list/d = GfxCameraViewTiles(C)
	var/hw = round(max(d[1], C.gfx_screen_cover_w) / 2) + 1
	var/hh = round(max(d[2], C.gfx_screen_cover_h) / 2) + 1
	var/key = "[center.z]:[round(center.x / 2)]:[round(center.y / 2)]:[hw]:[hh]"
	if(C.gfx_rain_water_key == key) return C.gfx_rain_water
	C.gfx_rain_water_key = key
	var/list/W = list()
	for(var/ty = max(1, center.y - hh), ty <= min(world.maxy, center.y + hh), ty++)
		for(var/tx = max(1, center.x - hw), tx <= min(world.maxx, center.x + hw), tx++)
			var/turf/T = locate(tx, ty, center.z)
			if(T && GfxSupportsWaterRipple(T)) W += T
	C.gfx_rain_water = W
	return W

proc/GfxRainRingSpot(turf/T)
	var/S = world.icon_size
	var/ix = rand(0, S - 1)
	var/iy = rand(0, S - 1)
	if(ix < GFX_RAIN_RING_REACH_W && !GfxRainRingOpen(get_step(T, WEST))) ix = GFX_RAIN_RING_REACH_W
	if(ix + GFX_RAIN_RING_REACH_W > S && !GfxRainRingOpen(get_step(T, EAST))) ix = S - GFX_RAIN_RING_REACH_W
	if(iy < GFX_RAIN_RING_REACH_H && !GfxRainRingOpen(get_step(T, SOUTH))) iy = GFX_RAIN_RING_REACH_H
	if(iy + GFX_RAIN_RING_REACH_H > S && !GfxRainRingOpen(get_step(T, NORTH))) iy = S - GFX_RAIN_RING_REACH_H
	return list(ix, iy)

proc/GfxSpawnRainRing(turf/T, strength)
	if(_gfx_splash_recent[T] && world.time - _gfx_splash_recent[T] < 4) return
	var/cap = max(12, round(60 * GfxBudgetScale()))
	if(_gfx_splash_count >= cap) return
	_gfx_splash_recent[T] = world.time
	var/list/P = GfxRainRingSpot(T)
	var/obj/gfx_water_ripple/R = new(T)
	R.plane = WaterlineClipPlane(T)
	if(R.plane) WaterlineRingWake()
	R.icon = GFX_RIPPLE_DROP_ICON
	R.icon_state = "drop[rand(1, 3)]"
	R.pixel_x = P[1] - GFX_RAIN_RING_ART_HALF_W
	R.pixel_y = P[2] - GFX_RAIN_RING_ART_HALF_H
	R.alpha = round(220 * strength)
	R.color = GfxRippleNightColor()
	_gfx_splash_count++
	spawn(8)
		if(R) R.loc = null
		_gfx_splash_count = max(0, _gfx_splash_count - 1)

proc/GfxRainRingPass(client/C, storm)
	if(!GFX_RIPPLE_ART || !C) return
	var/list/W = GfxRainRingWater(C)
	if(!length(W)) return
	var/n = length(W) * (storm ? glob.RAIN_RING_STORM_RATE : glob.RAIN_RING_RATE) * GFX_REACTION_PASS_DS / 10 * Hd2dParticleDensity(C) * GfxBudgetScale()
	var/m = round(n)
	if(prob((n - m) * 100)) m++
	var/ticks = max(1, round(GFX_REACTION_PASS_DS / world.tick_lag))
	for(var/i = 1 to m)
		var/turf/T = pick(W)
		spawn(round((i - 1) * ticks / m) * world.tick_lag)
			if(GfxRainRingOpen(T)) GfxSpawnRainRing(T, storm ? 1 : 0.85)

proc/GfxProjectileWaterMove(obj/Skills/Projectile/_Projectile/P, turf/before)
	if(!P) return
	var/turf/ground = GfxGroundTurf(P)
	if(GfxSupportsWaterRipple(ground) && ground != P._gfx_water_center_turf)
		GfxSpawnWaterRipple(ground, P, 0.9)
		P._gfx_last_water_ripple = world.time
	P._gfx_water_center_turf = ground

proc/GfxProjectileWaterPulse(obj/Skills/Projectile/_Projectile/P)
	if(!P || world.time - P._gfx_last_water_ripple < 10) return
	var/turf/ground = GfxGroundTurf(P)
	if(!GfxSupportsWaterRipple(ground)) return
	GfxSpawnWaterRipple(ground, P, 0.8)
	P._gfx_last_water_ripple = world.time

proc/_GfxReactionPass()
	var/list/pulsed_projectiles = list()
	for(var/mob/Players/P in players)
		if(!P.client) continue
		GfxMaybeLeaveFootprint(P)
		if(islist(P.active_projectiles))
			for(var/obj/Skills/Projectile/_Projectile/Q in P.active_projectiles)
				if(pulsed_projectiles[Q]) continue
				pulsed_projectiles[Q] = TRUE
				GfxProjectileWaterPulse(Q)
		var/turf/PT = GfxGroundTurf(P)
		var/kind = WxKindAt(PT)
		if(!(kind == "rain" || kind == "storm")) continue
		var/tier = GfxWeatherTier(P.client)
		var/storm = kind == "storm"
		if(tier <= GFX_QUALITY_LOW && !prob(storm ? 55 : 35)) continue
		if(tier == GFX_QUALITY_MEDIUM && !prob(storm ? 85 : 65)) continue
		GfxRainRingPass(P.client, storm)
	for(var/turf/T in _gfx_splash_recent.Copy())
		if(world.time - _gfx_splash_recent[T] > 20) _gfx_splash_recent -= T
	for(var/turf/T in _gfx_water_ripple_recent.Copy())
		if(world.time - _gfx_water_ripple_recent[T] > 20) _gfx_water_ripple_recent -= T

var/_gfx_reaction_boot = _GfxReactionBoot()

proc/_GfxReactionBoot()
	spawn(130)
		_GfxReactionLoop()
	return 1

proc/_GfxReactionLoop()
	set waitfor = 0
	set background = 1
	while(1)
		_GfxReactionPass()
		sleep(GFX_REACTION_PASS_DS)
