#define WX_SPLASH_PLANE 86
#if fexists("../../Icons/Private/HD2DWeather/wx_rain_splash_life_b.dmi") || fexists("Icons/Private/HD2DWeather/wx_rain_splash_life_b.dmi")
#define WX_SPLASH_ICON 'Icons/Private/HD2DWeather/wx_rain_splash_life_b.dmi'
#define WX_SPLASH_HALF_W 23
#define WX_SPLASH_HALF_H 15
#define WX_SPLASH_STATES list("", "2", "3", "4", "5", "6")
#else
#define WX_SPLASH_ICON 'Icons/Effects/Rain Impact.dmi'
#define WX_SPLASH_HALF_W 8
#define WX_SPLASH_HALF_H 4
#define WX_SPLASH_STATES list("")
#endif

globalTracker
	var/tmp
		WX_SPLASH_RELAY_LAYER = 6.69
		WX_SPLASH_RGB = 1
		WX_SPLASH_RATE = 0.06
		WX_SPLASH_STORM_RATE = 0.12
		WX_SPLASH_ALPHA = 235
		WX_SPLASH_LIFE = 5.5
		WX_SPLASH_CAP = 150

client
	var/tmp
		wx_splash_sig

var/_wx_splash_live = 0
var/_wx_splash_total = 0
var/list/_wx_splash_recent
var/list/_wx_splash_states

/obj/wx_splash
	plane = 0
	mouse_opacity = 0
	density = 0
	Savable = 0
	gfx_transient_visual = 1

proc/WxPrecipSurface(turf/T)
	if(!T || !GfxTurfWeatherExposed(T) || GfxPrecipitationImpactBlocked(T)) return 0
	if(T.density || T.m48_class == MAP48_WALL || T.m48_class == MAP48_FALL) return 0
	var/water = GfxSupportsWaterRipple(T)
	if(!water)
		var/tp = SurfaceProfileOf(T)
		if(tp != "floor" && tp != "flat_decal") return 0
	for(var/obj/O in T)
		if(istype(O, /obj/wx_splash)) continue
		if(istype(O, /obj/Map48Above)) return 0
		if(istype(O, /obj/Map48Flat))
			var/obj/Map48Flat/F = O
			if(F.m48_class == MAP48_WALL || F.m48_class == MAP48_FALL) return 0
			continue
		if(O.gfx_transient_visual || O.invisibility || (!O.icon && !length(O.overlays))) continue
		if(_GfxMapStanding(O) || O.density || O.opacity || O.foreground_occluder) return 0
		var/p = SurfaceProfileOf(O)
		if(p == "floor" || p == "ground_flat" || p == "flat_decal" || p == "wall_decor" || p == "water") continue
		return 0
	return water ? 2 : 1

proc/_WxSplashSpot(turf/T, want, hw, up, down)
	var/S = world.icon_size
	var/ix = rand(0, S - 1)
	var/iy = rand(0, S - 1)
	if(ix - hw < 0 && WxPrecipSurface(get_step(T, WEST)) != want) ix = hw
	if(ix + hw > S && WxPrecipSurface(get_step(T, EAST)) != want) ix = S - hw
	if(iy - down < 0 && WxPrecipSurface(get_step(T, SOUTH)) != want) iy = down
	if(iy + up > S && WxPrecipSurface(get_step(T, NORTH)) != want) iy = S - up
	return list(ix, iy)

proc/_WxSplashClaim(turf/T)
	if(_wx_splash_live >= glob.WX_SPLASH_CAP) return 0
	if(_wx_splash_recent[T] && world.time - _wx_splash_recent[T] < 4) return 0
	_wx_splash_recent[T] = world.time
	_wx_splash_live++
	return 1

proc/_WxSpawnSplash(turf/T, strength)
	if(!_WxSplashClaim(T)) return
	var/list/P = _WxSplashSpot(T, 1, 18, 19, 11)
	var/obj/wx_splash/S = new(T)
	S.icon = WX_SPLASH_ICON
	S.icon_state = pick(_wx_splash_states)
	S.plane = WX_SPLASH_PLANE
	S.layer = 1
	S.alpha = round(glob.WX_SPLASH_ALPHA * strength)
	S.pixel_x = P[1] - WX_SPLASH_HALF_W
	S.pixel_y = P[2] - WX_SPLASH_HALF_H
	if(prob(50)) S.transform = matrix(-1, 0, 0, 0, 1, 0)
	_wx_splash_total++
	spawn(glob.WX_SPLASH_LIFE)
		if(S) S.loc = null
		_wx_splash_live = max(0, _wx_splash_live - 1)

proc/_WxHasRenderTarget(client/C, rt)
	for(var/atom/movable/M in C.screen)
		if(M.render_target == rt) return 1
	return 0

proc/_WxSplashRelay(client/C)
	if(!C.wx_rain_objs) return
	var/obj/screen/wx_rain_relay/R = C.wx_rain_relays["splash"]
	if(!R)
		var/obj/screen/wx_rain_master/M = new
		M.plane = WX_SPLASH_PLANE
		M.render_target = "*wxsplash"
		R = new
		R.render_source = "*wxsplash"
		R.color = list(1,0,0,0, 0,1,0,0, 0,0,1,0, 0,0,0,0, 0,0,0,0)
		C.wx_rain_relays["splash"] = R
		C.wx_rain_objs += list(M, R)
		C.screen += list(M, R)
		C.wx_splash_sig = null
	var/standing = _WxHasRenderTarget(C, "*perditionstanding")
	var/dk = WxNightKeep(C.wx_rain_kind)
	var/sig = "[standing]:[round(dk, 0.05)]:[glob.WX_SPLASH_RGB]:[glob.WX_SPLASH_RELAY_LAYER]"
	if(C.wx_splash_sig == sig) return
	C.wx_splash_sig = sig
	var/list/F = list(filter(type = "alpha", render_source = "*wxoutdoormask"))
	if(standing) F += filter(type = "alpha", render_source = "*perditionstanding", flags = MASK_INVERSE)
	R.filters = F
	R.layer = glob.WX_SPLASH_RELAY_LAYER
	var/g = glob.WX_SPLASH_RGB * dk
	animate(R, color = list(g * 0.94,0,0,0, 0,g,0,0, 0,0,g * 1.06,0, 0,0,0,1, 0,0,0,0), time = 10)

proc/_WxSplashCount(n)
	var/k = round(n)
	if(prob((n - k) * 100)) k++
	return k

proc/_WxSplashPass(client/C)
	_WxSplashRelay(C)
	var/atom/A = GfxViewAnchor(C)
	var/turf/c = A ? get_turf(A) : null
	if(!c) return
	var/list/d = GfxCameraViewTiles(C)
	var/hw = round(max(d[1], C.gfx_screen_cover_w) / 2)
	var/hh = round(max(d[2], C.gfx_screen_cover_h) / 2)
	var/storm = C.wx_rain_kind == "storm"
	var/frac = clamp((world.time - C.wx_rain_started) / max(1, glob.WX_RAIN_RAMP_DS), 0, 1)
	var/glf = clamp((frac - 0.1) * 1.5, 0, 1)
	var/q = GfxQualityRank(C)
	var/qk = q <= GFX_QUALITY_LOW ? 0.35 : (q == GFX_QUALITY_MEDIUM ? 0.65 : 1)
	var/k = glf * qk * glob.WX_RAIN_DENSITY * Hd2dParticleDensity(C) * 0.5
	var/strength = storm ? 1 : 0.85
	var/n = _WxSplashCount((2 * hw + 1) * (2 * hh + 1) * (storm ? glob.WX_SPLASH_STORM_RATE : glob.WX_SPLASH_RATE) * k)
	var/ticks = max(1, round(5 / world.tick_lag))
	for(var/i = 1 to n)
		var/turf/T = locate(clamp(c.x + rand(-hw, hw), 1, world.maxx), clamp(c.y + rand(-hh, hh), 1, world.maxy), c.z)
		if(WxPrecipSurface(T) != 1) continue
		spawn(round((i - 1) * ticks / n) * world.tick_lag)
			_WxSpawnSplash(T, strength)

var/_wx_splash_boot = _WxSplashBoot()

proc/_WxSplashBoot()
	_wx_splash_recent = list()
	_wx_splash_states = WX_SPLASH_STATES
	spawn(120) _WxSplashSweep()
	return 1

proc/_WxSplashSweep()
	set waitfor = 0
	set background = 1
	while(1)
		for(var/turf/T in _wx_splash_recent.Copy())
			if(world.time - _wx_splash_recent[T] > 20) _wx_splash_recent -= T
		sleep(20)
