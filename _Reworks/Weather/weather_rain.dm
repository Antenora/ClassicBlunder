#define WX_RAIN_FAR_PLANE 90
#define WX_RAIN_MID_PLANE 82
#define WX_RAIN_NEAR_PLANE 83
#define WX_GUST_MID_PLANE 84
#define WX_GUST_NEAR_PLANE 85
#if (fexists("../../Icons/Private/HD2DWeather/wx_rain_far_c.dmi") || fexists("Icons/Private/HD2DWeather/wx_rain_far_c.dmi")) && (fexists("../../Icons/Private/HD2DWeather/wx_rain_mid_c.dmi") || fexists("Icons/Private/HD2DWeather/wx_rain_mid_c.dmi")) && (fexists("../../Icons/Private/HD2DWeather/wx_rain_near.dmi") || fexists("Icons/Private/HD2DWeather/wx_rain_near.dmi")) && (fexists("../../Icons/Private/HD2DWeather/wx_lightning.dmi") || fexists("Icons/Private/HD2DWeather/wx_lightning.dmi")) && (fexists("../../Icons/Private/HD2DWeather/wx_gust_mask.dmi") || fexists("Icons/Private/HD2DWeather/wx_gust_mask.dmi"))
#define WX_RAIN_ART 1
#define WX_RAIN_FAR_ICON 'Icons/Private/HD2DWeather/wx_rain_far_c.dmi'
#define WX_RAIN_MID_ICON 'Icons/Private/HD2DWeather/wx_rain_mid_c.dmi'
#define WX_RAIN_NEAR_ICON 'Icons/Private/HD2DWeather/wx_rain_near.dmi'
#define WX_LIGHTNING_ICON 'Icons/Private/HD2DWeather/wx_lightning.dmi'
#define WX_GUST_ICON 'Icons/Private/HD2DWeather/wx_gust_mask.dmi'
#else
#define WX_RAIN_ART 0
#define WX_RAIN_FAR_ICON 'Icons/Effects/Weather Rain Light.dmi'
#define WX_RAIN_MID_ICON 'Icons/Effects/Weather Rain Light.dmi'
#define WX_RAIN_NEAR_ICON 'Icons/Effects/Weather Rain Heavy.dmi'
#define WX_LIGHTNING_ICON 'Icons/CharacterRig/blank.dmi'
#define WX_GUST_ICON 'Icons/CharacterRig/blank.dmi'
#endif

globalTracker
	var/tmp
		WX_RAIN_LAYER = 6.7
		WX_RAIN_RAMP_DS = 200
		WX_RAIN_FILL_DS = 10
		WX_RAIN_SLANT_BASE = 0
		WX_RAIN_SLANT_MIN = 0
		WX_RAIN_SLANT_MAX = 12
		WX_RAIN_SLANT_PER_WIND = 2
		WX_RAIN_SLANT_REST = 4
		WX_RAIN_DENSITY = 1
		WX_RAIN_GUST_PERIOD_PX = 2048
		WX_RAIN_GUST_DS = 50
		WX_RAIN_GUST_STORM_DS = 30
		WX_RAIN_MID_FLOOR = 0.6
		WX_RAIN_NEAR_FLOOR = 0.2
		WX_RAIN_RGB = 1.2
		WX_RAIN_LIFT = 0.06
		WX_RAIN_ALPHA_GAIN = 1.35
		WX_RAIN_R = 0.92
		WX_RAIN_G = 1
		WX_RAIN_B = 1.14
		WX_BOLT_MIN_DS = 70
		WX_BOLT_MAX_DS = 220
		WX_BOLT_CHANCE = 55
		WX_FLASH_ALPHA = 110

var/list/_wx_rain_layers

var/list/_wx_next_bolt
var/_wx_strikes = 0
var/_wx_lightning_bolts = 0

var/list/_wx_rain_states
var/list/_wx_rain_since

proc/_WxRainGlobals()
	_wx_next_bolt = list()
	_wx_rain_since = list()
	_wx_rain_states = WX_RAIN_ART ? list("1", "2", "3", "4", "5", "6", "7", "8", "9", "10", "11", "12") : list("flow")
	_wx_rain_layers = list(\
		"far" = list("plane" = WX_RAIN_FAR_PLANE, "icon" = WX_RAIN_FAR_ICON, "per" = 18, "speed" = 110, "life" = 5, "rain" = 900, "storm" = 1500, "alpha" = 255, "smin" = 0.8, "smax" = 1.15, "order" = 0),\
		"mid" = list("plane" = WX_RAIN_MID_PLANE, "icon" = WX_RAIN_MID_ICON, "per" = 10, "speed" = 150, "life" = 4, "rain" = 420, "storm" = 850, "alpha" = 255, "smin" = 0.85, "smax" = 1.2, "order" = 1),\
		"near" = list("plane" = WX_RAIN_NEAR_PLANE, "icon" = WX_RAIN_NEAR_ICON, "per" = 1, "speed" = 200, "life" = 3, "rain" = 12, "storm" = 24, "alpha" = 255, "smin" = 0.85, "smax" = 1.25, "order" = 2))

client
	var/tmp
		list/wx_rain_objs
		list/wx_rain_emitters
		list/wx_rain_relays
		list/wx_rain_gusts
		wx_rain_kind
		wx_rain_started = 0
		wx_rain_attached_at = 0
		wx_rain_sig
		wx_rain_gust_sig
		obj/screen/wx_lightning_flash/wx_lightning_flash

/particles/wx_rain
	width = 2400
	height = 1600
	count = 100
	spawning = 10
	lifespan = 6
	fade = 2
	fadein = 1

/obj/screen/wx_rain_master
	appearance_flags = PLANE_MASTER | PIXEL_SCALE
	screen_loc = "LEFT,BOTTOM"
	mouse_opacity = 0
	layer = BACKGROUND_LAYER

/obj/screen/wx_rain_emitter
	screen_loc = "CENTER"
	mouse_opacity = 0
	layer = 1

/obj/screen/wx_rain_relay
	plane = 0
	screen_loc = "SOUTHWEST"
	mouse_opacity = 0

/obj/screen/wx_lightning_flash
	screen_loc = "CENTER"
	layer = 6.66
	mouse_opacity = 0
	blend_mode = BLEND_ADD
	color = "#c4d4ff"
	alpha = 0
	New()
		..()
		icon = EnvWhiteIcon()
		GfxFitSharedScreenOverlay(src)

/obj/wx_lightning_bolt
	icon = WX_LIGHTNING_ICON
	icon_state = "idle"
	plane = 1
	layer = 10
	blend_mode = BLEND_ADD
	mouse_opacity = 0
	pixel_x = -276
	pixel_y = 6

/obj/screen/wx_rain_gust
	icon = WX_GUST_ICON
	icon_state = "gust"
	screen_loc = "CENTER:-128,CENTER:-8"
	mouse_opacity = 0
	layer = 1

proc/WxRainKindFor(client/C)
	if(!C || !C.mob || !glob) return null
	var/atom/A = GfxViewAnchor(C)
	var/turf/T = A ? get_turf(A) : null
	var/k = T ? WxKindAt(T) : null
	if(!k && istype(C.mob, /mob/Players)) T = _WxNearbyWeatherTurf(C.mob)
	if(T) k = WxKindAt(T)
	if(k == "rain" || k == "storm") return k
	return null

proc/WxNightKeep(kind)
	var/list/N = wx_night_looks[kind]
	return N ? 1 - DnDarknessFrac() * (1 - N[3]) : 1

proc/_WxRainSince(client/C)
	var/atom/A = GfxViewAnchor(C)
	var/turf/T = A ? get_turf(A) : null
	if(T && !WxKindAt(T) && istype(C.mob, /mob/Players)) T = _WxNearbyWeatherTurf(C.mob)
	if(!T) return world.time
	var/datum/D = WxZLevelAt(T) || T.loc
	if(!_wx_rain_since[D]) _wx_rain_since[D] = world.time
	return _wx_rain_since[D]

proc/_WxRainSinceSweep()
	for(var/D in _wx_rain_since.Copy())
		var/k = istype(D, /datum/wx_zlevel) ? D:wx_kind : (istype(D, /area) ? D:wx_kind : null)
		if(k != "rain" && k != "storm") _wx_rain_since -= D

proc/_WxRainEnsure(client/C)
	if(C.wx_rain_objs) return
	C.wx_rain_objs = list()
	C.wx_rain_emitters = list()
	C.wx_rain_relays = list()
	C.wx_rain_gusts = list()
	for(var/name in _wx_rain_layers)
		var/list/L = _wx_rain_layers[name]
		var/obj/screen/wx_rain_master/M = new
		M.plane = L["plane"]
		M.render_target = "*wxrain[name]"
		var/obj/screen/wx_rain_emitter/E = new
		E.plane = L["plane"]
		E.particles = new /particles/wx_rain
		E.particles.icon = L["icon"]
		E.particles.icon_state = _wx_rain_states
		var/obj/screen/wx_rain_relay/R = new
		R.render_source = "*wxrain[name]"
		R.layer = glob.WX_RAIN_LAYER + L["order"] * 0.001
		R.color = list(1,0,0,0, 0,1,0,0, 0,0,1,0, 0,0,0,0, 0,0,0,0)
		var/list/F = list(filter(type = "alpha", render_source = "*wxoutdoormask"))
		if(name == "mid") F += filter(type = "alpha", render_source = "*wxgustmid")
		if(name == "near") F += filter(type = "alpha", render_source = "*wxgustnear")
		R.filters = F
		C.wx_rain_emitters[name] = E
		C.wx_rain_relays[name] = R
		C.wx_rain_objs += list(M, E, R)
	for(var/g in list("mid", "near"))
		var/fl = g == "mid" ? glob.WX_RAIN_MID_FLOOR : glob.WX_RAIN_NEAR_FLOOR
		var/obj/screen/wx_rain_master/GM = new
		GM.plane = g == "mid" ? WX_GUST_MID_PLANE : WX_GUST_NEAR_PLANE
		GM.render_target = "*wxgust[g]"
		GM.appearance_flags = PLANE_MASTER
		GM.color = list(1,0,0,0, 0,1,0,0, 0,0,1,0, 0,0,0,1 - fl, 0,0,0,fl)
		var/obj/screen/wx_rain_gust/G = new
		G.plane = GM.plane
		C.wx_rain_gusts[g] = G
		C.wx_rain_objs += list(GM, G)
	C.screen += C.wx_rain_objs
	C.wx_rain_attached_at = world.time
	C.wx_rain_sig = null
	C.wx_rain_gust_sig = null

proc/WxRainSettled(client/C)
	var/kind = WxRainKindFor(C)
	if(!kind) return 1
	return C.wx_rain_kind == kind && C.wx_rain_objs && world.time - C.wx_rain_attached_at >= glob.WX_RAIN_FILL_DS

proc/WxPrimeClient(client/C)
	if(!C || !C.mob || !glob) return
	WxRainTick(C)
	WxSnowTick(C)

proc/_WxRainDrop(client/C)
	if(!C || !C.wx_rain_objs) return
	C.screen -= C.wx_rain_objs
	if(C.wx_lightning_flash)
		C.screen -= C.wx_lightning_flash
		C.wx_lightning_flash = null
	for(var/obj/screen/wx_rain_emitter/E in C.wx_rain_objs)
		E.particles = null
	C.wx_rain_objs = null
	C.wx_rain_emitters = null
	C.wx_rain_relays = null
	C.wx_rain_gusts = null
	C.wx_rain_kind = null
	C.wx_rain_sig = null
	C.wx_rain_gust_sig = null

proc/_WxLightningFlash(client/C, k, bolt)
	if(!C || !C.mob || GfxReducedFlashes(C)) return
	if(!C.wx_lightning_flash)
		C.wx_lightning_flash = new
		C.screen += C.wx_lightning_flash
	var/peak = glob.WX_FLASH_ALPHA * (0.45 + 0.55 * DnDarknessFrac()) * (bolt ? 1 : 0.5) * k
	var/obj/screen/wx_lightning_flash/F = C.wx_lightning_flash
	animate(F, alpha = round(peak), time = 0.5)
	animate(alpha = round(peak * 0.2), time = 1)
	animate(alpha = round(peak * 0.8), time = 0.5)
	animate(alpha = round(peak * 0.15), time = 1.5)
	animate(alpha = round(peak * 0.5), time = 0.5)
	animate(alpha = 0, time = 6)

proc/_WxStrikeSpot(turf/center)
	if(!center) return null
	var/turf/any
	for(var/i = 1 to 16)
		var/turf/U = locate(clamp(center.x + rand(-9, 9), 1, world.maxx), clamp(center.y + rand(-3, 6), 1, world.maxy), center.z)
		if(!U || WxKindAt(U) != "storm") continue
		if(WxPrecipSurface(U)) return U
		if(!any) any = U
	return any

proc/WxStrikeAt(turf/T, bolt)
	if(!T) return
	_wx_strikes++
	if(bolt)
		_wx_lightning_bolts++
		var/obj/wx_lightning_bolt/B = new(T)
		B.icon_state = "strike"
		FxLightPulse(T, 1.6, "#cfdcff", 0.35)
		spawn(7)
			if(B) B.loc = null
	for(var/client/C)
		if(C.wx_rain_kind != "storm" || !C.mob) continue
		var/atom/A = GfxViewAnchor(C)
		var/turf/c = A ? get_turf(A) : null
		if(!c || c.z != T.z) continue
		var/k = clamp(1.15 - get_dist(c, T) / 60, 0.3, 1)
		spawn() _WxLightningFlash(C, k, bolt)

proc/_WxStorms()
	var/list/byz = list()
	for(var/client/C)
		if(C.wx_rain_kind != "storm" || !C.mob) continue
		var/atom/A = GfxViewAnchor(C)
		var/turf/c = A ? get_turf(A) : null
		if(!c) continue
		var/zk = "[c.z]"
		if(!byz[zk]) byz[zk] = list()
		var/list/Z = byz[zk]
		Z += c
	for(var/zk in _wx_next_bolt.Copy())
		if(!byz[zk]) _wx_next_bolt -= zk
	for(var/zk in byz)
		var/t = _wx_next_bolt[zk]
		if(!t)
			_wx_next_bolt[zk] = world.time + rand(20, 60)
			continue
		if(world.time < t) continue
		_wx_next_bolt[zk] = world.time + rand(glob.WX_BOLT_MIN_DS, glob.WX_BOLT_MAX_DS)
		var/turf/center = pick(byz[zk])
		var/bolt = prob(glob.WX_BOLT_CHANCE)
		var/turf/T = bolt ? _WxStrikeSpot(center) : center
		WxStrikeAt(T ? T : center, T ? bolt : 0)

proc/_WxRainSlant(client/C, kind)
	var/atom/A = GfxViewAnchor(C)
	var/turf/T = A ? get_turf(A) : null
	var/list/W = T ? EnvWindAt(T) : list(0, 0)
	var/wx = W[1]
	var/dir = wx < 0 ? -1 : 1
	var/base = abs(wx) > 0.01 ? glob.WX_RAIN_SLANT_REST + abs(wx) * glob.WX_RAIN_SLANT_PER_WIND : glob.WX_RAIN_SLANT_REST
	if(kind == "storm") base += 3
	return list(dir, clamp(base, glob.WX_RAIN_SLANT_MIN, glob.WX_RAIN_SLANT_MAX))

proc/_WxRainLayerFrac(name, frac)
	switch(name)
		if("far") return clamp(frac * 1.7, 0, 1)
		if("mid") return clamp((frac - 0.2) * 1.6, 0, 1)
		if("near") return clamp((frac - 0.5) * 2, 0, 1)
	return 1

proc/_WxRainApply(client/C, kind, frac, list/S)
	var/list/dims = GfxCameraViewTiles(C)
	var/pw = max(dims[1], C.gfx_screen_cover_w) * world.icon_size
	var/ph = max(dims[2], C.gfx_screen_cover_h) * world.icon_size
	var/area_k = clamp((pw * ph) / (1920 * 1080), 0.5, 3)
	var/q = GfxQualityRank(C)
	var/qk = (q <= GFX_QUALITY_LOW ? 0.35 : (q == GFX_QUALITY_MEDIUM ? 0.65 : 1)) * Hd2dParticleDensity(C)
	var/dir = S[1]
	var/slant = S[2]
	for(var/name in _wx_rain_layers)
		var/list/L = _wx_rain_layers[name]
		var/obj/screen/wx_rain_emitter/E = C.wx_rain_emitters[name]
		var/obj/screen/wx_rain_relay/R = C.wx_rain_relays[name]
		var/particles/P = E.particles
		var/lf = _WxRainLayerFrac(name, frac)
		var/v = L["speed"] * (kind == "storm" ? 1.15 : 1)
		var/life = L["life"]
		var/travel = v * life
		var/hw = pw / 2 + 96
		var/hh = ph / 2 + 96
		var/n = max(0, round(L[kind] * area_k * qk * glob.WX_RAIN_DENSITY * lf / max(1, L["per"])))
		P.width = pw
		P.height = ph
		P.lifespan = life
		P.count = max(1, round(n * 1.4))
		P.spawning = n / life
		P.position = generator("box", list(-hw, -hh + travel / 3, 0), list(hw, hh + travel * 2 / 3, 0))
		P.velocity = generator("box", list(0, -v * 1.1, 0), list(0, -v * 0.9, 0))
		P.scale = generator("num", L["smin"], L["smax"])
		var/matrix/M = matrix()
		M.Turn(dir > 0 ? -(slant - glob.WX_RAIN_SLANT_BASE) : (slant - glob.WX_RAIN_SLANT_BASE))
		P.transform = M
		var/ak = glob.WX_RAIN_ALPHA_GAIN * (L["alpha"] / 255) * min(1, lf * 1.5)
		var/dk = WxNightKeep(kind)
		var/g = glob.WX_RAIN_RGB * dk
		var/lift = glob.WX_RAIN_LIFT * dk
		var/list/CM = list(g * glob.WX_RAIN_R,0,0,0, 0,g * glob.WX_RAIN_G,0,0, 0,0,g * glob.WX_RAIN_B,0, 0,0,0,ak, lift * glob.WX_RAIN_R,lift * glob.WX_RAIN_G,lift * glob.WX_RAIN_B,0)
		animate(R, color = CM, time = 10)
		R.layer = glob.WX_RAIN_LAYER + L["order"] * 0.001

proc/_WxRainGusts(client/C, kind, list/S)
	var/list/dims = GfxCameraViewTiles(C)
	var/pw = max(dims[1], C.gfx_screen_cover_w) * world.icon_size
	var/ph = max(dims[2], C.gfx_screen_cover_h) * world.icon_size
	var/period = max(glob.WX_RAIN_GUST_PERIOD_PX, pw + 256)
	var/dir = S[1]
	var/ds = kind == "storm" ? glob.WX_RAIN_GUST_STORM_DS : glob.WX_RAIN_GUST_DS
	var/sig = "[pw]x[ph]:[period]:[dir]:[ds]:[round(S[2])]"
	if(C.wx_rain_gust_sig == sig) return
	C.wx_rain_gust_sig = sig
	var/sx = period / 128
	var/sy = ph / 16 + 2
	var/sh = -tan(S[2]) * dir * sy
	var/matrix/A = matrix(sx, sh, -dir * period / 2, 0, sy, 0)
	var/matrix/B = matrix(sx, sh, dir * period / 2, 0, sy, 0)
	for(var/g in C.wx_rain_gusts)
		var/obj/screen/wx_rain_gust/G = C.wx_rain_gusts[g]
		animate(G, transform = A, time = 0, loop = -1)
		animate(transform = B, time = g == "near" ? round(ds * 0.73) : ds)

proc/WxRainTick(client/C)
	var/kind = WxRainKindFor(C)
	if(!kind)
		if(C.wx_rain_objs) _WxRainDrop(C)
		return
	_WxRainEnsure(C)
	C.wx_rain_started = _WxRainSince(C)
	C.wx_rain_kind = kind
	var/frac = clamp((world.time - C.wx_rain_started) / max(1, glob.WX_RAIN_RAMP_DS), 0, 1)
	var/list/S = _WxRainSlant(C, kind)
	var/sig = "[kind]:[round(frac, 0.05)]:[S[1]]:[round(S[2], 0.5)]:[glob.WX_RAIN_DENSITY]:[C.view]:[GfxQualityRank(C)]:[Hd2dParticleDensity(C)]:[round(DnDarknessFrac(), 0.05)]:[glob.WX_RAIN_RGB]:[glob.WX_RAIN_ALPHA_GAIN]:[glob.WX_RAIN_LAYER]:[glob.WX_RAIN_LIFT]:[glob.WX_RAIN_R]:[glob.WX_RAIN_G]:[glob.WX_RAIN_B]"
	if(sig != C.wx_rain_sig)
		C.wx_rain_sig = sig
		_WxRainApply(C, kind, frac, S)
	_WxRainGusts(C, kind, list(S[1], S[2]))

var/_wx_rain_boot = _WxRainBoot()

proc/_WxRainBoot()
	_WxRainGlobals()
	spawn(80) _WxRainLoop()
	return 1

proc/_WxRainLoop()
	set waitfor = 0
	set background = 1
	while(1)
		if(glob)
			_WxRainSinceSweep()
			for(var/client/C)
				WxRainTick(C)
				if(C.wx_rain_kind && C.mob) _WxSplashPass(C)
			_WxStorms()
		sleep(5)
