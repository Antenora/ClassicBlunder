globalTracker
	var/tmp
		WORLD_SHADOWS = TRUE //master switch (sun + lights)
		LIGHT_SHADOWS = TRUE //point-light shadows on top of the sun shadow
		SHADOW_MAX_LIGHTS = 2 //most point-light shadows a single mob casts at once
		SHADOW_SHEAR_MAX = 1.2 //max horizontal lean
		SHADOW_LEN_MIN = 0.35 //vertical foreshorten at noon / near a light (short)
		SHADOW_LEN_MAX = 1.5 //vertical foreshorten at dawn/dusk / far from a light (long)
		SHADOW_SUN_ALPHA = 115 //daytime sun-shadow strength
		SHADOW_LIGHT_ALPHA = 95 //point-light shadow strength at the source
		SHADOW_WIDTH = 0.9 //point-light shadow width perpendicular to the fall - stops the E/W collapse
		SHADOW_MOON_TINT = "#7f8fbf"
		SHADOW_SUN_TINT = "#161b34"
		LIGHT_SHADOW_RADIUS = 6 //tiles a registered light casts shadows over
		SHADOW_INTERVAL = 3 //process cadence in ds (mob follows via vis_contents; only re-angles)
		SHADOW_VIEW_MARGIN = 12
		//full-moon event overrides (ramp driven by MoonEventK in daynight.dm)
		MOON_EVENT_TINT = "#141c30" //cold near-black; the pale #7f8fbf reads as haze, not shadow
		//altitude (pixel_z): shadow shrinks + fades as the mob rises - flight, lofts, juggles
		SHADOW_ALT_REF = 48 //full-flight height; response saturates here
		SHADOW_ALT_SHRINK = 0.45 //silhouette size lost at full altitude
		SHADOW_ALT_FADE = 0.55 //alpha lost at full altitude

#define SHADOW_LIGHT_PLANE 65
#define SHADOW_LEVEL_OFF 0
#define SHADOW_LEVEL_CONTACT 1
#define SHADOW_LEVEL_SUN 2
#define SHADOW_LEVEL_FULL 3
#define SHADOW_RANGE_LIMIT 35

var/datum/perdition_sun_hook

globalTracker
	var/tmp
		SHADOW_LEVEL = SHADOW_LEVEL_FULL

client/var/tmp
	gfx_shadow_level
	gfx_shadow_tint
	obj/gfx_shadow_light_master/gfx_shadow_light_master
	obj/gfx_shadow_light_relay/gfx_shadow_light_relay

/obj/gfx_shadow_light_master
	plane = SHADOW_LIGHT_PLANE
	appearance_flags = PLANE_MASTER | PIXEL_SCALE
	screen_loc = "LEFT,BOTTOM"
	mouse_opacity = 0
	layer = BACKGROUND_LAYER
	render_target = "*gfxshadowlight"

/obj/gfx_shadow_light_relay
	plane = 0
	screen_loc = "SOUTHWEST"
	layer = MOB_LAYER - 0.0302
	mouse_opacity = 0
	render_source = "*gfxshadowlight"

proc/ShadowLevelFor(client/C)
	if(!C || !GfxShadowEnabled(C))
		return SHADOW_LEVEL_OFF
	var/l = isnull(C.gfx_shadow_level) ? (glob ? glob.SHADOW_LEVEL : SHADOW_LEVEL_FULL) : C.gfx_shadow_level
	return clamp(round(l), SHADOW_LEVEL_OFF, SHADOW_LEVEL_FULL)

proc/ShadowEnsureClassPlanes(client/C)
	if(!C)
		return
	var/flags = C.gfx_shadow_master ? C.gfx_shadow_master.appearance_flags : 0
	if(!C.gfx_shadow_light_master)
		C.gfx_shadow_light_master = new()
		if(flags)
			C.gfx_shadow_light_master.appearance_flags = flags
		C.screen += C.gfx_shadow_light_master
	if(!C.gfx_shadow_light_relay)
		C.gfx_shadow_light_relay = new()
		C.screen += C.gfx_shadow_light_relay
	if(flags && C.gfx_shadow_light_master.appearance_flags != flags)
		C.gfx_shadow_light_master.appearance_flags = flags
	PerditionSunEnsureClient(C)

proc/ShadowBaseTint(client/C)
	var/want = glob ? glob.SHADOW_SUN_TINT : null
	if(C.gfx_shadow_tint == want)
		return
	C.gfx_shadow_tint = want
	if(!C.gfx_shadow_master)
		return
	if(!want)
		C.gfx_shadow_master.color = null
		return
	var/list/rgb = rgb2num(want)
	C.gfx_shadow_master.color = list(1,0,0,0, 0,1,0,0, 0,0,1,0, 0,0,0,1, rgb[1] / 255, rgb[2] / 255, rgb[3] / 255, 0)

proc/ShadowBlurFilter(size)
	return size > 0 ? filter(type = "blur", size = size) : null

proc/ShadowApplyClassPasses(client/C, level, blur, rank)
	ShadowEnsureClassPlanes(C)
	C.gfx_shadow_light_relay.alpha = level >= SHADOW_LEVEL_FULL ? 255 : 0
	PerditionSunApplyClient(C, level, rank)
	if(!level)
		C.gfx_shadow_master.filters = null
		C.gfx_shadow_light_master.filters = null
		return
	C.gfx_shadow_master.filters = ShadowBlurFilter(blur)
	C.gfx_shadow_light_master.filters = ShadowBlurFilter(blur)

mob/var/tmp/list/shadow_pool //reusable /obj/fx_worldshadow, [1..N] for sun + light shadows
mob/var/tmp/shadow_seen_at = 0
mob/var/tmp/shadow_scanned_at = 0
mob/var/tmp/list/shadow_excl

mob/proc/ShadowExclude(image/I)
	if(!I) return
	if(!shadow_excl) shadow_excl = list()
	shadow_excl[I.appearance] = 1
	AuraLightSync()

mob/proc/ShadowExcludeDiff(list/po, list/pu)
	for(var/o in overlays)
		if(po && (o in po)) continue
		if(!shadow_excl) shadow_excl = list()
		shadow_excl[o] = 1
	for(var/u in underlays)
		if(pu && (u in pu)) continue
		if(!shadow_excl) shadow_excl = list()
		shadow_excl[u] = 1
	AuraLightSync()

var/list/_shadow_objs = list() //every live shadow obj; swept for orphans
var/_shadow_reap_at = 0
var/_ws_boot = _WsBoot()

proc/ShadowDisplayedCardinal(d, prev)
	switch(d)
		if(NORTHEAST, SOUTHEAST) return EAST
		if(NORTHWEST, SOUTHWEST) return WEST
		if(NORTH, SOUTH, EAST, WEST) return d
	return prev || SOUTH

//sun/moon state -> list(shear, lenK, alpha, isMoon, tint)
proc/SunShadowParams()
	return PerditionSunShadowParams()

//nearest point lights -> list of "rad" fall configs for Configure
proc/ComputeLightShadows(mob/M)
	var/list/out = list()
	if(!glob.LIGHT_SHADOWS) return out
	if(!_fx_lights.len && !(glob.LIGHTING && _light_sources.len)) return out
	var/list/cand = list()
	for(var/datum/fx_light/L in _fx_lights) //dynamic blast/pulse lights
		var/turf/lt = FxLightTurf(L)
		if(!lt || lt.z != M.z) continue
		if(L.src_atom == M) continue
		var/d = get_dist(M, lt)
		if(d > L.radius) continue
		if(!d) continue
		cand += list(list(d, M.x - lt.x, M.y - lt.y, L.radius, LightRenderStrength(lt)))
	var/datum/perdition_local_lights/D = PerditionLightsDriver()
	D.ActorShadows(M)
	if(ShadowSubmerged(M)) return out
	var/k = max(0, round(glob.SHADOW_MAX_LIGHTS * GfxBudgetScale()))
	while(out.len < k && cand.len)
		var/best = 1
		for(var/i in 2 to cand.len)
			if(cand[i][1] < cand[best][1]) best = i
		var/list/c = cand[best]
		cand.Cut(best, best + 1)
		var/d = c[1]
		var/dx = c[2] //mob - light (the away-from-light vector)
		var/dy = c[3]
		var/radius = c[4]
		var/light_strength = c[5]
		var/distF = radius > 0 ? clamp(d / radius, 0, 1) : 0
		var/mag = sqrt(dx * dx + dy * dy)
		var/ux = mag > 0 ? dx / mag : 0 //unit vector pointing away from the light
		var/uy = mag > 0 ? dy / mag : -1 //on the light tile: default straight down
		var/lenK = glob.SHADOW_LEN_MIN + (glob.SHADOW_LEN_MAX - glob.SHADOW_LEN_MIN) * distF
		var/a = round(glob.SHADOW_LIGHT_ALPHA * (1 - distF) * light_strength)
		if(a < 8) continue
		out += list(list("rad", ux, uy, lenK, a, glob.SHADOW_SUN_TINT))
	return out

/obj/fx_worldshadow
	mouse_opacity = 0
	density = 0
	plane = SHADOW_LIGHT_PLANE
	layer = 1 //flattened and placed under mobs by gfx_shadow_relay
	Savable = 0
	gfx_transient_visual = 1
	var/tmp
		mob/owner
		cached_owner_appearance //exact look snapshot; detects same-length gear replacements too
		measure_key //base icon/state/cardinal used for the feet-pivot measurement
		display_dir = SOUTH //sticky 4-dir facing while the mob travels diagonally
		cached_h = 32
		cached_gap = 0
		snap_next = 1 //snap (not animate) the next Configure - set on create + on silhouette rebuild
		last_ux = 0 //last radial away-direction; a hard swing snaps (a matrix lerp through ~180 collapses)
		last_uy = -1

	New(mob/o)
		..(null)
		loc = null
		owner = o
		appearance_flags |= KEEP_TOGETHER

	//refresh only when the mob's look or shown facing changes
	proc/RebuildSilhouette()
		if(!owner) return
		var/shown_dir = ShadowDisplayedCardinal(owner.dir, display_dir)
		var/current_appearance = owner.appearance
		if(current_appearance == cached_owner_appearance && shown_dir == display_dir) return
		cached_owner_appearance = current_appearance
		display_dir = shown_dir
		//VIS_INHERIT_ICON/STATE picks up the engine moving flag so walk frames animate
		//never reset color/alpha/transform here - Move() calls this mid-step and a raw copy flashes through
		icon = owner.icon
		icon_state = owner.icon_state
		dir = shown_dir
		var/list/excl = owner.shadow_excl
		var/list/keepo = list()
		for(var/o in owner.overlays)
			if(excl && excl[o]) continue
			if(PerditionEmissiveAppearance(o) || WaterlineCopyExcluded(o)) continue
			keepo += o
		overlays = keepo
		var/list/keepu = list()
		for(var/u in owner.underlays)
			if(excl && excl[u]) continue
			if(PerditionEmissiveAppearance(u) || WaterlineCopyExcluded(u)) continue
			keepu += u
		underlays = keepu
		appearance_flags = KEEP_TOGETHER
		vis_flags = VIS_INHERIT_ICON | VIS_INHERIT_ICON_STATE
		var/new_measure_key = "[owner.icon]-[owner.icon_state]-[shown_dir]"
		if(new_measure_key != measure_key)
			measure_key = new_measure_key
			var/icon/I = icon(owner.icon, owner.icon_state, shown_dir, 1)
			var/h = I.Height()
			if(!h) h = world.icon_size
			var/w = I.Width()
			var/gap = 0
			for(var/y = 1 to h)
				var/found = 0
				for(var/x = 1 to w)
					if(I.GetPixel(x, y))
						gap = y - 1
						found = 1
						break
				if(found) break
			cached_h = h
			cached_gap = gap

	//feet-pinned projection: "sun" = shear flip, "rad" = radial away from a point light
	//mob scale rides in as sx/sy - vis children inherit pixel offsets but not transform
	proc/Configure(list/c, sx, sy, opz)
		if(c[1] == "psun")
			PerditionSunConfigure(src, c, sx, sy, opz)
			return
		PerditionSunRelease(src)
		var/altK = 0
		if(opz > 0 && glob.SHADOW_ALT_REF > 0)
			altK = min(opz / glob.SHADOW_ALT_REF, 1)
			var/shrink = 1 - glob.SHADOW_ALT_SHRINK * altK
			sx *= shrink
			sy *= shrink
		if(plane != SHADOW_LIGHT_PLANE)
			plane = SHADOW_LIGHT_PLANE
		var/ux = c[2]
		var/uy = c[3]
		var/ln = c[4]
		var/a = c[5]
		var/col = c[6]
		var/ws = glob.SHADOW_WIDTH
		//height axis -> ln*(ux,uy); width axis -> ws*perp, perp=(-uy,ux); then mob scale
		var/mb = sy * ln * ux
		var/me = sy * ln * uy
		var/matrix/Mx = matrix(sx * ws * -uy, mb, 0, sx * ws * ux, me, 0)
		var/px = mb * (cached_h / 2 - cached_gap)
		var/py = (cached_gap - cached_h / 2) * (sy - me) - opz
		if(!snap_next && (ux * last_ux + uy * last_uy) < -0.2) //hard swing (>~100 deg): snap, don't lerp the matrix through a collapse
			snap_next = 1
		last_ux = ux
		last_uy = uy
		if(altK) a = round(a * (1 - glob.SHADOW_ALT_FADE * altK))
		var/matrix/M = Mx
		if(snap_next) //fresh shadow / just rebuilt: set instantly (no grow-in from identity)
			snap_next = 0
			transform = M
			pixel_x = px
			pixel_y = py
			color = col
			alpha = a
		else //glide to the new angle/length so light-driven moves are smooth, not jerky
			animate(src, transform = M, pixel_x = px, pixel_y = py, color = col, alpha = a, time = glob.SHADOW_INTERVAL)

//no sees_sky gate here - that's per-config, point lights still work in caves
proc/ShadowCastable(mob/M)
	if(!M || !M.icon) return 0
	if(M.AdminInviso || M.invisibility > 0) return 0
	if(!get_turf(M)) return 0
	if(istype(M, /mob/Players))
		var/mob/Players/P = M
		if(P.ShadowbringerShadowObj) return 0
	return 1

proc/ShadowSubmerged(mob/M)
	if(!M || !M.wl_key)
		return 0
	var/turf/G = M.wl_ground
	if(!G || WaterlineIsLava(G) || WaterlineDeluge(G) || G.Shallow || WaterlineIsPuddle(G))
		return 0
	return 1

//ensure one pooled shadow per config, then aim each
mob/proc/EnsureMobShadows(list/configs)
	if(!shadow_pool) shadow_pool = list()
	//saves serialize vis_contents, so a reloaded mob carries baked-in stale shadows - scrub them
	var/list/stale = list()
	for(var/obj/fx_worldshadow/s in vis_contents)
		if(!(s in shadow_pool)) stale += s
	for(var/obj/fx_worldshadow/s in stale)
		vis_contents -= s
		_shadow_objs -= s
		s.owner = null //ref-drop, never del (del scans the whole world)
		s.loc = null
	for(var/obj/fx_worldshadow/s in shadow_pool)
		if(!(s in vis_contents)) vis_contents += s
	var/sx = 1
	var/sy = 1
	var/matrix/ot = transform
	if(ot)
		sx = ot.a
		sy = ot.e
	var/opz = pixel_z
	var/n = configs.len
	while(shadow_pool.len < n)
		var/obj/fx_worldshadow/s = new(src)
		vis_contents += s
		shadow_pool += s
		_shadow_objs |= s
	for(var/i = 1, i <= shadow_pool.len, i++)
		var/obj/fx_worldshadow/s = shadow_pool[i]
		if(i <= n)
			s.RebuildSilhouette()
			s.Configure(configs[i], sx, sy, opz)
		else
			s.alpha = 0 //spare (fewer lights this tick); kept for reuse, cheap

mob/proc/ClearMobShadows()
	if(shadow_pool)
		for(var/obj/fx_worldshadow/s in shadow_pool)
			_shadow_objs -= s
			vis_contents -= s
			s.owner = null //ref-drop, never del
			s.loc = null
		shadow_pool = null

mob/proc/HideMobShadows()
	if(!shadow_pool) return
	for(var/obj/fx_worldshadow/s in shadow_pool)
		if(!s.alpha && s.snap_next) continue
		animate(s)
		s.alpha = 0
		s.snap_next = 1

//client.view can be a "WxH" string wider than world.view - cover what the player actually sees
proc/ClientViewRange(client/C)
	if(!C) return world.view
	var/v = C.view
	if(isnum(v)) return clamp(v, world.view, 33)
	var/list/parts = splittext("[v]", "x")
	if(parts.len >= 2)
		var/w = text2num(parts[1])
		var/h = text2num(parts[2])
		if(w && h) return clamp(round(max(w, h) / 2) + 1, world.view, 33) //radius that covers the wider dimension, small margin
	return world.view

proc/ShadowViewHalf(client/C)
	var/list/dims = GfxCameraViewTiles(C)
	var/mag = (C && C.world_mag > 0) ? C.world_mag : 1
	return list(ceil(dims[1] / (2 * mag)) + 1, ceil(dims[2] / (2 * mag)) + 1)

proc/ShadowScanBox(client/C)
	var/list/h = ShadowViewHalf(C)
	return list(h[1] + glob.SHADOW_VIEW_MARGIN, h[2] + glob.SHADOW_VIEW_MARGIN)

proc/ShadowScanRadius(client/C)
	var/list/b = ShadowScanBox(C)
	return max(b[1], b[2])

proc/ShadowRangeSpan(h, r)
	var/n = ceil((2 * h + 1) / (2 * r + 1))
	if(n <= 1)
		return list(0)
	var/list/c = list()
	for(var/i = 0 to n - 1)
		c += round(-h + r + i * (2 * (h - r)) / (n - 1))
	return c

proc/ShadowMobsInBox(atom/center, hx, hy)
	var/turf/T = get_turf(center)
	var/list/out = list()
	if(!T)
		return out
	var/r = min(SHADOW_RANGE_LIMIT, max(hx, hy))
	for(var/ox in ShadowRangeSpan(hx, r))
		for(var/oy in ShadowRangeSpan(hy, r))
			var/turf/P = locate(clamp(T.x + ox, 1, world.maxx), clamp(T.y + oy, 1, world.maxy), T.z)
			for(var/mob/M in range(r, P))
				if(abs(M.x - T.x) <= hx && abs(M.y - T.y) <= hy)
					out[M] = 1
	return out

proc/ShadowScanAround(atom/anchor, rng, list/sp, list/seen, lights = TRUE, rng_y = null)
	for(var/mob/M in ShadowMobsInBox(anchor, rng, isnull(rng_y) ? rng : rng_y))
		if(seen && seen[M]) continue
		if(seen) seen[M] = 1
		M.shadow_scanned_at = world.time
		if(!ShadowCastable(M))
			M.HideMobShadows()
			if(perdition_sun_hook)
				call(perdition_sun_hook, "Hide")(M)
			continue
		var/list/configs = list()
		var/turf/mt = get_turf(M)
		var/area/MA = mt ? mt.loc : null
		if(perdition_sun_hook)
			call(perdition_sun_hook, "ScanMob")(M, MA, configs, sp)
		if(lights)
			for(var/lc in ComputeLightShadows(M)) //point lights: anywhere (incl. caves)
				configs += list(lc)
		if(!configs.len)
			M.HideMobShadows()
			continue
		if(M.shadow_pool && world.time - M.shadow_seen_at > glob.SHADOW_INTERVAL * 2)
			for(var/obj/fx_worldshadow/s in M.shadow_pool)
				s.snap_next = 1
		M.shadow_seen_at = world.time
		M.EnsureMobShadows(configs)

proc/ShadowClientSettled(client/C, since)
	if(!C)
		return 1
	var/atom/anchor = GfxViewAnchor(C)
	var/turf/T = anchor ? get_turf(anchor) : null
	if(!T || ShadowLevelFor(C) < SHADOW_LEVEL_SUN)
		return 1
	var/list/h = ShadowViewHalf(C)
	for(var/mob/M in ShadowMobsInBox(T, h[1], h[2]))
		if(!M.shadow_pool || !ShadowCastable(M))
			continue
		if(M.shadow_scanned_at < since)
			return 0
	return 1

proc/ShadowPrewarm(mob/M)
	if(WorldLoading) return
	if(!glob || !glob.WORLD_SHADOWS) return
	if(!M || !M.client) return
	var/client/C = M.client
	var/level = ShadowLevelFor(C)
	if(level < SHADOW_LEVEL_SUN) return
	var/list/box = ShadowScanBox(C)
	var/atom/view_anchor = GfxViewAnchor(C)
	var/turf/vt = get_turf(view_anchor)
	var/turf/mt = get_turf(M)
	if(!vt || (mt && !C.cutscene_active && GfxClientEyeIsMob(C, M) && (vt.z != mt.z || get_dist(vt, mt) > glob.SHADOW_VIEW_MARGIN)))
		view_anchor = M
		vt = mt
	ShadowScanAround(view_anchor, box[1], SunShadowParams(), null, level >= SHADOW_LEVEL_FULL, box[2])
	if(vt)
		for(var/atom/movable/A in GfxMaterialsNear(vt, ShadowScanRadius(C) + 2))
			if(A.z == vt.z && A.gfx_wind_response > 0) GfxApplyMaterialWind(A)

proc/WorldShadow_Process()
	if(WorldLoading) return
	var/lights = FALSE
	for(var/client/C)
		if(!C.gfx_shadow_light_master || !C.perdition_shadow_master)
			ShadowEnsureClassPlanes(C)
		ShadowBaseTint(C)
		if(!lights && ShadowLevelFor(C) >= SHADOW_LEVEL_FULL)
			lights = TRUE
	if(!glob || !glob.WORLD_SHADOWS)
		if(_shadow_objs.len)
			var/list/clear = list()
			for(var/obj/fx_worldshadow/sh in _shadow_objs)
				if(sh.owner) clear[sh.owner] = 1
				else sh.loc = null
			_shadow_objs.Cut()
			for(var/mob/o in clear)
				o.ClearMobShadows()
		if(_fx_lights.len) _fx_lights.Cut() //master off: stop tracking lights (nothing prunes them here)
		return
	FxPruneLights()
	var/list/sp = SunShadowParams()
	var/list/seen = list()
	for(var/mob/Players/P in players)
		if(!P.client) continue
		if(ShadowLevelFor(P.client) < SHADOW_LEVEL_SUN) continue
		var/atom/view_anchor = GfxViewAnchor(P.client)
		if(!get_turf(view_anchor)) view_anchor = P
		var/list/box = ShadowScanBox(P.client)
		ShadowScanAround(view_anchor, box[1], sp, seen, lights, box[2]) //scan the fitted view around the actual camera center
	if(world.time >= _shadow_reap_at)
		_shadow_reap_at = world.time + 300
		_ShadowReapOrphans()

proc/_ShadowReapOrphans()
	var/list/reap = list()
	for(var/obj/fx_worldshadow/sh in _shadow_objs)
		if(!sh.owner) reap += sh
	if(!reap.len) return
	_shadow_objs -= reap
	for(var/obj/fx_worldshadow/sh in reap)
		sh.loc = null

proc/_WsBoot()
	spawn(90)
		_WsLoop()
	return 1

proc/_WsLoop()
	set waitfor = 0
	set background = 1
	while(1)
		WorldShadow_Process()
		sleep(max(1, glob ? glob.SHADOW_INTERVAL : 3))

/mob/Admin2/verb/Shadows_Toggle()
	set category = "Admin"
	set name = "Shadows Toggle"
	glob.WORLD_SHADOWS = !glob.WORLD_SHADOWS
	src << "World shadows: [glob.WORLD_SHADOWS ? "ON" : "OFF"]."
	Log("Admin", "[ExtractInfo(src)] set world shadows to [glob.WORLD_SHADOWS].")

/mob/Admin2/verb/Light_Shadows_Toggle()
	set category = "Admin"
	set name = "Light Shadows Toggle"
	glob.LIGHT_SHADOWS = !glob.LIGHT_SHADOWS
	if(!glob.LIGHT_SHADOWS) _fx_lights.Cut()
	src << "Point-light shadows: [glob.LIGHT_SHADOWS ? "ON" : "OFF"]."
	Log("Admin", "[ExtractInfo(src)] set light shadows to [glob.LIGHT_SHADOWS].")
