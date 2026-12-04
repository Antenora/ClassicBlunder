globalTracker
	var/tmp
		PERDITION_LIGHT_EXPOSURE = 8
		PERDITION_LIGHT_POOL_EXPOSURE = 4
		list/PERDITION_LIGHT_POOL_EXPOSURE_KIND = list("streetlamp" = 2)
		list/PERDITION_LIGHT_POOL_HEIGHT_SCALE = list("streetlamp" = 0.6)
		PERDITION_LIGHT_PEAK = 0.74
		PERDITION_LIGHT_SKIRT = 0.6
		PERDITION_LIGHT_SKIRT_RANGE = 2
		PERDITION_LIGHT_HOLE = 5
		PERDITION_LIGHT_HOLE_SOFT = 6
		PERDITION_LIGHT_WALL_FLOOR = 0.6
		PERDITION_WINDOW_SHARE = 0.7
		PERDITION_WINDOW_RANGE = 3
		PERDITION_LIGHT_CLUSTER_MIN = 0.2
		PERDITION_LIGHT_RANGE_SCALE = 1.35
		PERDITION_LIGHT_RANGE_MIN = 3
		PERDITION_LIGHT_RANGE_MAX = 10
		PERDITION_LIGHT_HEAD_MIN = 0.35
		PERDITION_LIGHT_HEAD_DEFAULT = 1
		PERDITION_LIGHT_WALL_STANDOFF = 0.3
		PERDITION_LIGHT_GRAZE = 0.05
		PERDITION_LIGHT_PENUMBRA_PX = 14
		PERDITION_LIGHT_BLUR_MIN = 1
		PERDITION_LIGHT_BLUR_MAX = 8
		PERDITION_LIGHT_FACE_GAIN = 1.8
		PERDITION_LIGHT_ROOF_GAIN = 0.5
		PERDITION_LIGHT_EAVE_CLEAR = 0.25
		PERDITION_LIGHT_ROOF_PITCH = 45
		PERDITION_LIGHT_ROOF_RISE = 0.5
		PERDITION_LIGHT_COLD_KELVIN = 6500
		PERDITION_LIGHT_LEGACY_EDGES = TRUE
		PERDITION_LIGHT_SOURCE_GLOW = 2.5
		PERDITION_LIGHT_SOURCE_GLOW_MIN = 0.35
		PERDITION_SHADE_LIGHTS = 3
		PERDITION_SHADE_RELATIVE = 0.35
		PERDITION_SHADE_MARGIN = 6
		list/PERDITION_SHADE_WALL_GLOW = list("lamp", "window")
		PERDITION_SHADE_LENGTH_CAP = 3
		PERDITION_SHADE_MIN_PAINT = 4
		list/PERDITION_LIGHT_KELVIN = list("torch" = 1900, "campfire" = 1850, "candle" = 1850, "lava" = 1500, "lamp" = 2000, "streetlamp" = 2100, "window" = 2400)
		list/PERDITION_LIGHT_POWER = list("torch" = 0.17, "campfire" = 0.48, "candle" = 0.08, "lava" = 0.3, "lamp" = 0.22, "streetlamp" = 0.48, "window" = 0.14)
		list/PERDITION_LIGHT_SPREAD = list("torch" = 0.68, "campfire" = 0.8, "candle" = 0.4, "lava" = 0.8, "lamp" = 0.54, "streetlamp" = 0.8, "window" = 0.61)
		list/PERDITION_LIGHT_SOURCE = list("torch" = 0.18, "campfire" = 0.35, "candle" = 0.05, "lava" = 0.4, "lamp" = 0.12, "streetlamp" = 0.15, "window" = 0.3)
		list/PERDITION_LIGHT_TINT = list()

var/datum/perdition_local_lights/perdition_local_lights_driver
var/list/perdition_light_exposures = list(0.75, 1.5, 3, 6, 12, 24)
var/list/perdition_light_heights = list(0.03, 0.06, 0.1, 0.15, 0.22, 0.32)
var/perdition_light_computes = 0
var/perdition_light_retints = 0
var/perdition_light_ground_reach = 0

/datum/lightsource/var/tmp/datum/perdition_light/perdition_model

mob/var/tmp/list/perdition_light_shades
mob/var/tmp/perdition_shade_pos
mob/var/tmp/perdition_shade_look
mob/var/tmp/perdition_shade_ver

client/var/tmp
	obj/perdition_light_shade_master/perdition_light_shade_master
	obj/perdition_light_unshade_master/perdition_light_unshade_master
	obj/perdition_light_unshade_inner/perdition_light_unshade_inner
	obj/perdition_light_unshade_relay/perdition_light_unshade_relay

/obj/perdition_light_shade_master
	plane = PERDITION_LIGHT_SHADE_PLANE
	appearance_flags = PLANE_MASTER | PIXEL_SCALE
	screen_loc = "LEFT,BOTTOM"
	mouse_opacity = 0
	layer = BACKGROUND_LAYER
	render_target = "*perditionlightshade"

/obj/perdition_light_unshade_master
	plane = PERDITION_LIGHT_UNSHADE_PLANE
	appearance_flags = PLANE_MASTER | PIXEL_SCALE
	screen_loc = "LEFT,BOTTOM"
	mouse_opacity = 0
	layer = BACKGROUND_LAYER
	render_target = "*perditionlightunshade"

/obj/perdition_light_unshade_inner
	plane = PERDITION_LIGHT_UNSHADE_PLANE
	screen_loc = "SOUTHWEST"
	layer = 1
	mouse_opacity = 0
	render_source = "*perditionlightshade"

/obj/perdition_light_unshade_relay
	plane = BASE_LIGHTING_PLANE
	screen_loc = "SOUTHWEST"
	layer = PERDITION_LIGHT_UNSHADE_LAYER
	mouse_opacity = 0
	blend_mode = BLEND_SUBTRACT
	render_source = "*perditionlightunshade"

/obj/perdition_light_shade
	plane = PERDITION_LIGHT_SHADE_PLANE
	layer = 1
	blend_mode = BLEND_ADD
	mouse_opacity = 0
	density = 0
	Savable = 0
	gfx_transient_visual = 1
	appearance_flags = KEEP_TOGETHER | KEEP_APART

/obj/perdition_light_field
	mouse_opacity = 0
	density = 0
	Savable = 0
	gfx_transient_visual = 1

/obj/perdition_light_actor_shade
	mouse_opacity = 0
	density = 0
	Savable = 0
	gfx_transient_visual = 1
	layer = 1
	var/tmp
		mob/owner
		datum/lightsource/light
		cached
		shown_dir
		list/aim

/datum/perdition_light
	var/tmp
		turf/host
		turf/ground
		gx = 0
		gy = 0
		ax = 0
		ay = 0
		head = 1
		level = 0
		zl = 1
		range = 6
		kind = "lamp"
		win = 0
		kelvin = 2300
		lcolor = "#ffffff"
		list/unit = list(1, 1, 1)
		power = 1
		source = 0.15
		x0 = 1
		hn = 0.1
		pool_x0 = 1
		pool_hn = 0.1
		pool_k = 1
		state = "x0_h0"
		budget = 0
		strength = 0
		cluster = 1
		alpha = 0
		wall = 0
		blur = 2
		list/visible
		list/vis_set
		list/quads
		geom_key
		model_key
		paint_key
		obj/gfx_uni_light/pool
		obj/perdition_light_shade/shade
		list/statics
		list/actors = list()

/datum/perdition_local_lights
	var/tmp
		list/face_cache
		list/level_cache

var/list/perdition_light_shaded_mobs = list()
var/perdition_lights_boot = PerditionLightsBoot()

/proc/PerditionLightsDriver()
	if(!perdition_local_lights_driver)
		perdition_local_lights_driver = new
	return perdition_local_lights_driver

/proc/PerditionLightsBoot()
	spawn(110)
		_PerditionLightsLoop()
	return 1

/proc/_PerditionLightsLoop()
	set waitfor = 0
	set background = 1
	while(1)
		for(var/client/C)
			PerditionLightsClient(C, 1)
		PerditionLightsPrune()
		sleep(10)

/proc/PerditionLightsClient(client/C, on)
	if(!C)
		return
	var/want = on && ShadowLevelFor(C) >= SHADOW_LEVEL_FULL
	if(on)
		if(!C.perdition_light_shade_master)
			C.perdition_light_shade_master = new
			C.screen += C.perdition_light_shade_master
		if(!C.perdition_light_unshade_master)
			C.perdition_light_unshade_master = new
			C.screen += C.perdition_light_unshade_master
	if(want)
		if(!C.perdition_light_unshade_inner)
			C.perdition_light_unshade_inner = new
			C.perdition_light_unshade_inner.filters = list(PerditionStandingFilter(), PerditionCoverFilter())
			C.screen += C.perdition_light_unshade_inner
		if(!C.perdition_light_unshade_relay)
			C.perdition_light_unshade_relay = new
			C.screen += C.perdition_light_unshade_relay
	else
		if(C.perdition_light_unshade_relay)
			C.screen -= C.perdition_light_unshade_relay
			C.perdition_light_unshade_relay = null
		if(C.perdition_light_unshade_inner)
			C.screen -= C.perdition_light_unshade_inner
			C.perdition_light_unshade_inner = null
	if(!on)
		if(C.perdition_light_unshade_master)
			C.screen -= C.perdition_light_unshade_master
			C.perdition_light_unshade_master = null
		if(C.perdition_light_shade_master)
			C.screen -= C.perdition_light_shade_master
			C.perdition_light_shade_master = null

/proc/PerditionLightsPrune()
	for(var/mob/M in perdition_light_shaded_mobs.Copy())
		if(!M || !M.loc || !M.perdition_light_shades || !M.perdition_light_shades.len)
			if(M)
				PerditionLightsDropActor(M)
			perdition_light_shaded_mobs -= M
			continue
		var/turf/mt = get_turf(M)
		for(var/datum/lightsource/L in M.perdition_light_shades.Copy())
			var/datum/perdition_light/P = L.perdition_model
			if(!P || !P.ground || !mt || mt.z != P.ground.z || get_dist(mt, P.ground) > P.range + 2 || !ShadowCastable(M))
				PerditionLightsDropShade(M, L)

/proc/PerditionLightsDropShade(mob/M, datum/lightsource/L)
	if(!M || !M.perdition_light_shades)
		return
	var/obj/perdition_light_actor_shade/A = M.perdition_light_shades[L]
	M.perdition_light_shades -= L
	var/datum/perdition_light/P = L ? L.perdition_model : null
	if(P)
		P.actors -= M
		if(P.shade && A)
			P.shade.vis_contents -= A
	if(A)
		A.owner = null
		A.light = null
		A.loc = null

/proc/PerditionLightsDropActor(mob/M)
	if(!M || !M.perdition_light_shades)
		return
	for(var/datum/lightsource/L in M.perdition_light_shades.Copy())
		PerditionLightsDropShade(M, L)
	M.perdition_light_shades = null

/proc/PerditionLightLevel(turf/T)
	if(!T)
		return 0
#ifdef PERDITION_TERRAIN_CHUNK
	var/was = perdition_terrain_light_read
	perdition_terrain_light_read = 1
	var/lv = PerditionTerrainLevel(T)
	perdition_terrain_light_read = was
	return lv
#endif

/proc/PerditionLightDenseTop(turf/T)
	if(!T || !T.density)
		return 0
	if(T.m48_roof)
		return 1
	if(Hd2dWallTop(T))
		return 1
#ifdef PERDITION_TERRAIN_CHUNK
	return PerditionTerrainDenseTop(T)
#else
	return 0
#endif

/proc/PerditionLightKind(datum/lightsource/L)
	var/atom/movable/O = L.src_obj
	var/k = O ? O.sp_light_type : null
	if(L.cookie)
		k = "window"
	if(!k)
		k = L.flicker ? "torch" : "lamp"
	if(!(k in glob.PERDITION_LIGHT_KELVIN))
		k = L.flicker ? "torch" : "lamp"
	return k

/proc/PerditionLightKelvinUnit(k)
	var/list/u = PerditionKelvinRGB(k)
	var/m = max(u[1], u[2], u[3], 0.001)
	return list(u[1] / m, u[2] / m, u[3] / m)

/proc/PerditionLightColor(datum/lightsource/L, datum/perdition_light/P)
	var/list/c = rgb2num(L.lcolor || "#ffffff")
	var/cold = c[3] > c[1] || c[2] > c[1]
	P.kelvin = cold ? glob.PERDITION_LIGHT_COLD_KELVIN : (glob.PERDITION_LIGHT_KELVIN[P.kind] || 2300)
	var/list/u = PerditionLightKelvinUnit(P.kelvin)
	if(!u || cold)
		var/m = max(c[1], c[2], c[3], 1)
		u = list(c[1] / m, c[2] / m, c[3] / m)
	var/tint = glob.PERDITION_LIGHT_TINT[P.kind]
	if(tint)
		var/list/t = rgb2num(tint)
		u = list(u[1] * t[1] / 255, u[2] * t[2] / 255, u[3] * t[3] / 255)
	P.unit = u
	P.lcolor = rgb(round(clamp(u[1], 0, 1) * 255, 1), round(clamp(u[2], 0, 1) * 255, 1), round(clamp(u[3], 0, 1) * 255, 1))

/proc/PerditionLightShoulder(x)
	return 1 - 2.718281828 ** (-x)

/proc/PerditionLightWindow(dn)
	if(dn >= 1)
		return 0
	var/w = 1 - dn ** 4
	return w * w

/proc/PerditionLightProfile(datum/perdition_light/P, d)
	var/dn = d / max(0.01, P.range)
	var/e = P.pool_hn ** 3 / (dn * dn + P.pool_hn * P.pool_hn) ** 1.5
	return P.pool_k * PerditionLightShoulder(P.pool_x0 * e * PerditionLightWindow(dn)) / PerditionLightShoulder(P.pool_x0)

/proc/PerditionLightReceive(datum/perdition_light/P, e, r, gain = 1)
	var/v = PerditionLightShoulder(P.x0 * e * PerditionLightWindow(r / max(0.01, P.range))) / PerditionLightShoulder(P.x0)
	return clamp(v * gain, 0, 1)

/proc/PerditionLightNearest(list/grid, v, logscale)
	var/best = 1
	var/bd = 1e9
	for(var/i = 1 to grid.len)
		var/d = logscale ? abs(log(grid[i]) - log(max(v, 0.0001))) : abs(grid[i] - v)
		if(d < bd)
			bd = d
			best = i
	return best

/datum/perdition_local_lights/proc/Level(turf/T)
	if(!T)
		return 0
	if(level_cache)
		var/v = level_cache[T]
		if(!isnull(v))
			return v
		v = PerditionLightLevel(T)
		level_cache[T] = v
		return v
	return PerditionLightLevel(T)

/datum/perdition_local_lights/proc/FaceInfo(turf/T)
	if(face_cache)
		var/list/hit = face_cache[T]
		if(hit)
			return hit
	var/turf/c = T
	var/n = 0
	while(c && n < 16 && Level(c) < 0)
		c = get_step(c, SOUTH)
		n++
	var/turf/top = T
	var/k = 0
	while(top && k < 16 && Level(top) < 0)
		top = get_step(top, NORTH)
		k++
	var/lg = c ? max(0, Level(c)) : 0
	var/topdense = top ? PerditionLightDenseTop(top) : 1
	var/toplv = top ? Level(top) : 99
	var/building = topdense || toplv < 1 || !top || !top.density && toplv <= lg
	var/list/info = list(c, c ? c.y + 1 : T.y, lg, toplv, building)
	if(face_cache)
		face_cache[T] = info
	return info

/datum/perdition_local_lights/proc/Opaque(turf/T, zl)
	if(!T)
		return 1
	if(T.opacity || T.blocks_light)
		return 1
	var/lv = Level(T)
	if(lv < 0)
		var/list/fi = FaceInfo(T)
		if(fi[5])
			return 1
		return fi[4] > zl + glob.PERDITION_LIGHT_GRAZE
	if(PerditionLightDenseTop(T))
		return 1
	if(lv > zl + glob.PERDITION_LIGHT_GRAZE)
		return 1
	if(lv == 0 && SurfaceOcclusion(T) >= OCCLUDE_FULL && !length(T.m48_id))
		return 1
	return 0

/datum/perdition_local_lights/proc/Octant(turf/s, radius, row, start_slope, end_slope, xx, xy, yx, yy, list/visible, zl)
	if(!s || start_slope < end_slope)
		return
	var/new_start = start_slope
	for(var/distance = row, distance <= radius, distance++)
		var/blocked = FALSE
		var/dy = -distance
		for(var/dx = -distance, dx <= 0, dx++)
			var/map_x = s.x + dx * xx + dy * xy
			var/map_y = s.y + dx * yx + dy * yy
			var/left_slope = (dx - 0.5) / (dy + 0.5)
			var/right_slope = (dx + 0.5) / (dy - 0.5)
			if(start_slope < right_slope)
				continue
			if(end_slope > left_slope)
				break
			var/turf/T = locate(map_x, map_y, s.z)
			if(T && dx * dx + dy * dy <= radius * radius)
				visible[T] = 1
			var/opaque = Opaque(T, zl)
			if(blocked)
				if(opaque)
					new_start = right_slope
				else
					blocked = FALSE
					start_slope = new_start
			else if(opaque && distance < radius)
				blocked = TRUE
				Octant(s, radius, distance + 1, start_slope, left_slope, xx, xy, yx, yy, visible, zl)
				new_start = right_slope
		if(blocked)
			break

/datum/perdition_local_lights/proc/Visible(datum/lightsource/L, datum/perdition_light/P)
	var/turf/s = P.ground
	var/rad = ceil(P.range)
	var/key = "p[s.x],[s.y],[s.z],[rad],[round(P.zl, 0.05)]"
#ifdef PERDITION_TERRAIN_CHUNK
	key += ",[perditionTerrainLevelVer]"
#endif
	if(L.visible_turfs && L.geometry_key == key)
		if(!P.vis_set)
			P.vis_set = list()
			for(var/turf/T in L.visible_turfs)
				P.vis_set[T] = 1
		return L.visible_turfs
	var/list/visible = list()
	visible[s] = 1
	for(var/list/O in list(list(1, 0, 0, 1), list(0, 1, 1, 0), list(0, -1, 1, 0), list(-1, 0, 0, 1), list(-1, 0, 0, -1), list(0, -1, -1, 0), list(0, 1, -1, 0), list(1, 0, 0, -1)))
		Octant(s, rad, 1, 1, 0, O[1], O[2], O[3], O[4], visible, P.zl)
	L.geometry_key = key
	L.visible_turfs = list()
	P.vis_set = visible
	for(var/turf/T in visible)
		L.visible_turfs += T
	_light_fov_builds++
	_light_fov_cells += L.visible_turfs.len
	P.geom_key = null
	return L.visible_turfs

/datum/perdition_local_lights/proc/Model(datum/lightsource/L)
	var/turf/host = LightSrcTurf(L)
	if(!host)
		return null
	var/datum/perdition_light/P = L.perdition_model
	if(!P)
		P = new
		L.perdition_model = P
	var/atom/movable/O = L.src_obj
	var/win = O && PerditionShaftIsWindow(O)
	if(win)
		L.cookie = "panes"
		L.cookie_dir = SOUTH
	var/key = "[host.x],[host.y],[host.z],[L.off_x],[L.off_y],[L.radius],[L.lcolor],[L.cookie],[O ? "[O.icon_state],[O.pixel_x],[O.pixel_y]" : ""]"
#ifdef PERDITION_TERRAIN_CHUNK
	key += ",[perditionTerrainLevelVer]"
#endif
	if(P.model_key == key && P.ground)
		return P
	P.model_key = key
	P.geom_key = null
	P.host = host
	P.kind = PerditionLightKind(L)
	P.win = win ? 1 : 0
	var/t = world.icon_size
	var/ax = host.x + 0.5 + L.off_x / t
	var/ay = host.y + 0.5 + L.off_y / t
	P.ax = ax
	P.ay = ay
	P.wall = 0
	var/hl = Level(host)
	if(hl < 0 || IsLightOccluder(host) || PerditionLightDenseTop(host))
		var/turf/c = host
		var/n = 0
		while(c && n < 16 && (Level(c) < 0 || IsLightOccluder(c) || PerditionLightDenseTop(c)))
			c = get_step(c, SOUTH)
			n++
		if(!c)
			c = host
		P.ground = c
		P.wall = 1
		P.gx = ax
		P.gy = c.y + 1 - glob.PERDITION_LIGHT_WALL_STANDOFF
		P.head = ay - (c.y + 1)
	else
		P.ground = host
		P.gx = ax
		var/base = host.y + 0.5
		if(O && O.icon)
			var/datum/perdition_shape/S = PerditionShapeOf(O.icon, O.icon_state, O.dir)
			if(S && S.by2 >= 0)
				base = host.y + (O.pixel_y + S.baseline) / t
		P.gy = base
		P.head = O ? ay - base : glob.PERDITION_LIGHT_HEAD_DEFAULT
		if(P.gy < host.y)
			P.gy = host.y + 0.02
		if(P.gy >= host.y + 1)
			P.gy = host.y + 0.98
	P.head = max(P.head, glob.PERDITION_LIGHT_HEAD_MIN)
	P.level = max(0, Level(P.ground))
	perdition_light_ground_reach = max(perdition_light_ground_reach, get_dist(host, P.ground))
	P.zl = P.level + P.head
	P.range = clamp(L.radius * glob.PERDITION_LIGHT_RANGE_SCALE, glob.PERDITION_LIGHT_RANGE_MIN, glob.PERDITION_LIGHT_RANGE_MAX)
	if(P.win)
		P.range = glob.PERDITION_WINDOW_RANGE
	P.power = glob.PERDITION_LIGHT_POWER[P.kind] || 1
	P.source = glob.PERDITION_LIGHT_SOURCE[P.kind] || 0.15
	PerditionLightColor(L, P)
	var/sp = max(0.1, glob.PERDITION_LIGHT_SPREAD[P.kind] || P.head)
	var/xi = PerditionLightNearest(perdition_light_exposures, glob.PERDITION_LIGHT_EXPOSURE * P.power / (sp * sp), 1)
	var/hi = PerditionLightNearest(perdition_light_heights, sp / P.range, 1)
	P.x0 = perdition_light_exposures[xi]
	P.hn = perdition_light_heights[hi]
	P.state = "x[xi - 1]_h[hi - 1]"
	P.pool_x0 = P.x0
	P.pool_hn = P.hn
	P.pool_k = 1
	if(!L.cookie)
		var/pe = glob.PERDITION_LIGHT_POOL_EXPOSURE_KIND[P.kind] || glob.PERDITION_LIGHT_POOL_EXPOSURE
		var/pxf = PerditionLightNearest(perdition_light_exposures, pe * P.power / (sp * sp), 1)
		var/phf = hi
		var/hs = glob.PERDITION_LIGHT_POOL_HEIGHT_SCALE[P.kind]
		if(hs)
			phf = PerditionLightNearest(perdition_light_heights, P.hn * hs, 1)
		P.pool_x0 = perdition_light_exposures[pxf]
		P.pool_hn = perdition_light_heights[phf]
		P.state = "x[pxf - 1]_h[phf - 1]"
	if(P.wall && !L.cookie)
		var/h = max(sp, P.head)
		var/xh = glob.PERDITION_LIGHT_EXPOSURE * P.power / (h * h)
		var/pxi = PerditionLightNearest(perdition_light_exposures, xh, 1)
		var/phi = PerditionLightNearest(perdition_light_heights, h / P.range, 1)
		P.pool_x0 = perdition_light_exposures[pxi]
		P.pool_hn = perdition_light_heights[phi]
		P.pool_k = max(glob.PERDITION_LIGHT_WALL_FLOOR, PerditionLightShoulder(xh) / PerditionLightShoulder(glob.PERDITION_LIGHT_EXPOSURE * P.power / (sp * sp)))
		P.state = "x[pxi - 1]_h[phi - 1]"
	P.blur = clamp(round(P.source * glob.PERDITION_LIGHT_PENUMBRA_PX, 1), glob.PERDITION_LIGHT_BLUR_MIN, glob.PERDITION_LIGHT_BLUR_MAX)
	return P

/datum/perdition_local_lights/proc/Budget(datum/perdition_light/P)
	var/list/amb = LightAmbientRGB(P.ground)
	var/ceiling = LightPaintCeiling(amb)
	var/lim = 255
	for(var/i = 1 to 3)
		if(P.unit[i] <= 0)
			continue
		lim = min(lim, (ceiling - amb[i]) / P.unit[i])
	if(P.win)
		var/area/A = P.ground ? P.ground.loc : null
		if(!A || !A.sees_sky || A.dn_indoor)
			return 0
		lim *= glob.PERDITION_WINDOW_SHARE
	return max(0, lim)

/datum/perdition_local_lights/proc/PaintAt(datum/perdition_light/P, x, y)
	var/dx = x - P.gx
	var/dy = y - P.gy
	return P.strength * P.budget * glob.PERDITION_LIGHT_PEAK * PerditionLightProfile(P, sqrt(dx * dx + dy * dy))

/datum/perdition_local_lights/proc/Cluster(datum/lightsource/L, datum/perdition_light/P)
	var/own = P.strength * P.budget * glob.PERDITION_LIGHT_PEAK
	if(own <= 0)
		return 1
	var/list/amb = LightAmbientRGB(P.ground)
	var/ceiling = LightPaintCeiling(amb)
	var/list/near = list()
	for(var/datum/lightsource/M in LightsNearTurf(P.ground, 24))
		if(M == L)
			continue
		var/datum/perdition_light/Q = M.perdition_model
		if(!Q || !Q.ground || Q.ground.z != P.ground.z || Q.budget <= 0)
			continue
		if(Q.win && !P.win)
			continue
		var/ddx = Q.gx - P.gx
		var/ddy = Q.gy - P.gy
		if(ddx * ddx + ddy * ddy >= (Q.range + P.range) * (Q.range + P.range))
			continue
		near += Q
	if(!near.len)
		return 1
	var/k = 1
	var/list/samples = list(list(P.gx, P.gy, 1, null))
	for(var/datum/perdition_light/Q in near)
		samples += list(list((P.gx + Q.gx) / 2, (P.gy + Q.gy) / 2, 0, Q))
	for(var/list/s in samples)
		var/sx = s[1]
		var/sy = s[2]
		var/list/sum = list(0, 0, 0)
		var/mine = PaintAt(P, sx, sy)
		for(var/datum/perdition_light/Q in near)
			var/q = PaintAt(Q, sx, sy)
			if(q <= 0)
				continue
			for(var/c = 1 to 3)
				sum[c] += q * Q.unit[c]
		for(var/c = 1 to 3)
			var/m = mine * P.unit[c]
			if(m <= 0.5)
				continue
			var/room = ceiling - amb[c]
			var/tot = m + sum[c]
			if(tot > room)
				k = min(k, room / tot)
	return clamp(k, glob.PERDITION_LIGHT_CLUSTER_MIN, 1)

/datum/perdition_local_lights/proc/StaticPaintAt(turf/T)
	var/tot = 0
	for(var/datum/lightsource/L in LightsNearTurf(T, 24))
		var/datum/perdition_light/P = L.perdition_model
		if(!P || !P.ground || P.ground.z != T.z || P.alpha <= 0)
			continue
		if(P.vis_set && !P.vis_set[T])
			continue
		var/dx = T.x + 0.5 - P.gx
		var/dy = T.y + 0.5 - P.gy
		var/d = sqrt(dx * dx + dy * dy)
		if(d >= P.range)
			continue
		tot += P.alpha * PerditionLightProfile(P, d)
	return tot

/datum/perdition_local_lights/proc/Compute(datum/lightsource/L)
	if(!glob || !glob.LIGHTING || !L)
		LightClear(L)
		return
	var/turf/host = LightSrcTurf(L)
	if(!host)
		LightClear(L)
		return
	LightBucketRegister(L)
	level_cache = list()
	face_cache = list()
	var/datum/perdition_light/P = Model(L)
	if(!P)
		LightClear(L)
		return
	var/darkFrac = LightDarkFrac(host)
	P.strength = LightRenderStrength(host)
	P.budget = Budget(P)
	P.cluster = Cluster(L, P)
	var/a = round(P.strength * P.budget * glob.PERDITION_LIGHT_PEAK * P.cluster, 1)
	L.painted_dark = darkFrac
	L.painted_at = host
	var/fl = L.maxalpha > 0 ? a / L.maxalpha : 0
	UpdateFlameGlow(L, min(1, fl, P.strength))
	var/list/visible = Visible(L, P)
	var/pkey = "[P.model_key]|[L.geometry_key]|[P.state]|[P.lcolor]|[P.blur]"
	if(L.uni_objs && P.pool && P.pool.loc == P.ground && P.paint_key == pkey)
		if(P.alpha != a)
			P.alpha = a
			P.pool.alpha = a
			if(P.shade)
				var/k = a / 255
				P.shade.color = rgb(round(clamp(P.unit[1] * k, 0, 1) * 255, 1), round(clamp(P.unit[2] * k, 0, 1) * 255, 1), round(clamp(P.unit[3] * k, 0, 1) * 255, 1))
		perdition_light_retints++
		level_cache = null
		face_cache = null
		PerditionWaterLight(L)
		return
	LightClear(L)
	L.applied = list()
	P.alpha = a
	P.paint_key = pkey
	if(a >= 3)
		Paint(L, P, visible)
	GfxPaintLightReflections(L, visible, P.ground, P.strength * P.cluster)
	level_cache = null
	face_cache = null
	perdition_light_computes++
	PerditionWaterLight(L)

/datum/perdition_local_lights/proc/Px(datum/perdition_light/P, u)
	return (u - (P.ground.x + 0.5)) * world.icon_size

/datum/perdition_local_lights/proc/Py(datum/perdition_light/P, v)
	return (v - (P.ground.y + 0.5)) * world.icon_size

/datum/perdition_local_lights/proc/Quad(obj/U, datum/perdition_light/P, ax, ay, bx, by, a2x, a2y, b2x, b2y, strength = 1)
	var/a1x = Px(P, ax)
	var/a1y = Py(P, ay)
	var/b1x = Px(P, bx)
	var/b1y = Py(P, by)
	var/c2x = Px(P, b2x)
	var/c2y = Py(P, b2y)
	var/d2x = Px(P, a2x)
	var/d2y = Py(P, a2y)
	_UniShadowTri(U, a1x, a1y, b1x, b1y, c2x, c2y, strength, 0)
	_UniShadowTri(U, c2x, c2y, d2x, d2y, a1x, a1y, strength, 0)

/datum/perdition_local_lights/proc/Away(datum/perdition_light/P, x, y, far)
	var/dx = x - P.gx
	var/dy = y - P.gy
	var/d = sqrt(dx * dx + dy * dy)
	if(d < 0.05)
		return list(x, y)
	var/k = far / d
	return list(P.gx + dx * k, P.gy + dy * k)

/datum/perdition_local_lights/proc/Paint(datum/lightsource/L, datum/perdition_light/P, list/visible)
	var/t = world.icon_size
	var/obj/gfx_uni_light/U = new(P.ground)
	U.color = P.lcolor
	U.alpha = P.alpha
	U.filters = filter(type = "blur", size = P.blur)
	P.pool = U
	L.uni_objs = list(U)
	var/rr = P.range
	var/cx = Px(P, P.gx)
	var/cy = Py(P, P.gy)
	var/image/R
	if(L.cookie)
		R = image('light_cookies.dmi')
		R.icon_state = L.cookie
		var/matrix/CM = matrix() * (rr * 2 * t / 128)
		var/ca = _LightCookieAngle(L.cookie_dir)
		if(ca)
			CM.Turn(ca)
		R.transform = CM
		R.pixel_x = round(t / 2 - 64 + cx, 1)
		R.pixel_y = round(t / 2 - 64 + cy, 1)
	else if(PERDITION_LIGHT_FALLOFF_ART)
		R = image(PERDITION_LIGHT_FALLOFF_ICON, P.state)
		R.transform = matrix() * (rr * 2 * t / PERDITION_LIGHT_FALLOFF_PX)
		R.pixel_x = round(t / 2 - PERDITION_LIGHT_FALLOFF_PX / 2 + cx, 1)
		R.pixel_y = round(t / 2 - PERDITION_LIGHT_FALLOFF_PX / 2 + cy, 1)
	else
		R = image(_fx_glow_icon)
		R.transform = matrix() * (rr * 2 * t / 64)
		R.pixel_x = round(t / 2 - 32 + cx, 1)
		R.pixel_y = round(t / 2 - 32 + cy, 1)
	var/pk = P.pool_k
	R.color = list(0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, pk, pk, pk, 0, 0, 0, 0, 1)
	R.layer = 1
	R.appearance_flags = RESET_COLOR | RESET_ALPHA
	U.overlays += R
	if(PERDITION_LIGHT_FALLOFF_ART && !L.cookie)
		var/image/K = image(PERDITION_LIGHT_FALLOFF_ICON, P.state)
		K.transform = matrix() * (rr * glob.PERDITION_LIGHT_SKIRT_RANGE * 2 * t / PERDITION_LIGHT_FALLOFF_PX)
		K.pixel_x = R.pixel_x
		K.pixel_y = R.pixel_y
		var/sk = glob.PERDITION_LIGHT_SKIRT * pk
		K.color = list(0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, sk, sk, sk, 0, 0, 0, 0, 1)
		K.layer = 1
		K.appearance_flags = RESET_COLOR | RESET_ALPHA
		var/image/D = image(PERDITION_LIGHT_FALLOFF_ICON, "x[PerditionLightNearest(perdition_light_exposures, glob.PERDITION_LIGHT_HOLE_SOFT, 1) - 1]_h[perdition_light_heights.len - 1]")
		D.transform = matrix() * (max(0.5, glob.PERDITION_LIGHT_HOLE * P.pool_hn * rr) * 2 * t / PERDITION_LIGHT_FALLOFF_PX)
		D.pixel_x = R.pixel_x
		D.pixel_y = R.pixel_y
		D.color = list(0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, -1, -1, 0, 1, 1, 1, 1)
		D.layer = 2
		D.blend_mode = BLEND_MULTIPLY
		D.appearance_flags = RESET_COLOR | RESET_ALPHA
		var/image/S = new
		S.appearance_flags = KEEP_TOGETHER | RESET_COLOR | RESET_ALPHA
		S.blend_mode = BLEND_ADD
		S.layer = 1
		S.overlays += K
		S.overlays += D
		U.overlays += S
	var/far = (rr + 2) * 2
	for(var/turf/T in visible)
		if(T == P.ground)
			continue
		if(!Opaque(T, P.zl))
			if(glob.PERDITION_LIGHT_LEGACY_EDGES && !length(T.m48_id))
				LegacyEdge(U, P, T, far)
			continue
		var/lv = Level(T)
		if(lv < 0)
			var/list/fi = FaceInfo(T)
			if(!fi[5])
				continue
		TileQuad(U, P, T, far)
	Lips(U, P, visible, far)
	Faces(U, P, visible)
	if(_fx_glow_icon && glob.PERDITION_LIGHT_SOURCE_GLOW > 0)
		var/list/gd = _Hd2dLensDims(_fx_glow_icon)
		var/gr = max(glob.PERDITION_LIGHT_SOURCE_GLOW_MIN, P.source * glob.PERDITION_LIGHT_SOURCE_GLOW)
		var/image/G = image(_fx_glow_icon)
		G.color = list(0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 1)
		G.blend_mode = BLEND_ADD
		G.transform = matrix() * (gr * 2 * t / max(1, gd[1]))
		G.pixel_x = round(t / 2 - gd[1] / 2 + Px(P, P.ax), 1)
		G.pixel_y = round(t / 2 - gd[2] / 2 + Py(P, P.ay), 1)
		G.layer = 4
		G.appearance_flags = RESET_COLOR | RESET_ALPHA
		U.overlays += G
	P.shade = null
	P.statics = StaticCasters(L, P, visible)
	if(P.statics.len || P.actors.len)
		BuildShade(L, P)

/datum/perdition_local_lights/proc/BuildShade(datum/lightsource/L, datum/perdition_light/P)
	var/obj/gfx_uni_light/U = P.pool
	if(!U || !U.loc)
		return null
	var/t = world.icon_size
	var/obj/perdition_light_shade/S = new(P.ground)
	var/k = P.alpha / 255
	S.color = rgb(round(clamp(P.unit[1] * k, 0, 1) * 255, 1), round(clamp(P.unit[2] * k, 0, 1) * 255, 1), round(clamp(P.unit[3] * k, 0, 1) * 255, 1))
	S.filters = filter(type = "blur", size = P.blur)
	var/list/ed = _Hd2dLensDims(EnvWhiteIcon())
	var/m = glob.PERDITION_SHADE_MARGIN
	var/obj/perdition_light_field/B = new
	B.icon = EnvWhiteIcon()
	B.color = "#000000"
	B.transform = matrix() * ((P.range + m) * 2 * t / max(1, ed[1]))
	B.pixel_x = round(t / 2 - ed[1] / 2 + Px(P, P.gx), 1)
	B.pixel_y = round(t / 2 - ed[2] / 2 + Py(P, P.gy), 1)
	B.plane = FLOAT_PLANE
	B.layer = 0.5
	B.appearance_flags = RESET_COLOR | RESET_ALPHA
	S.vis_contents += B
	var/obj/perdition_light_field/F = new
	var/span = (P.range + m) * 2 * t
	var/inner = P.range * 2 * t
	for(var/list/r in list(list(-1, 0), list(1, 0), list(0, -1), list(0, 1)))
		var/image/E = image(EnvWhiteIcon())
		E.color = "#000000"
		var/w = r[1] ? m * t : inner
		var/h = r[2] ? m * t : inner
		if(r[1])
			h = span
		E.transform = matrix(w / max(1, ed[1]), 0, r[1] * (inner + m * t) / 2, 0, h / max(1, ed[2]), r[2] * (inner + m * t) / 2)
		E.pixel_x = round(t / 2 - ed[1] / 2 + Px(P, P.gx), 1)
		E.pixel_y = round(t / 2 - ed[2] / 2 + Py(P, P.gy), 1)
		E.appearance_flags = RESET_COLOR | RESET_ALPHA
		F.overlays += E
	F.plane = FLOAT_PLANE
	F.layer = 6
	F.appearance_flags = KEEP_TOGETHER | RESET_COLOR | RESET_ALPHA
	S.vis_contents += F
	if(P.statics.len)
		var/obj/perdition_light_field/Q = new
		for(var/list/s in P.statics)
			var/image/I = image(s[1], s[2])
			I.dir = s[3]
			I.color = hd2dFlatWhite
			I.transform = matrix(s[4], s[5], s[6], s[7], s[8], s[9])
			I.layer = 1
			I.appearance_flags = RESET_COLOR | RESET_ALPHA
			Q.overlays += I
		Q.plane = FLOAT_PLANE
		Q.layer = 1
		Q.appearance_flags = KEEP_TOGETHER | RESET_COLOR | RESET_ALPHA
		S.vis_contents += Q
	var/obj/perdition_light_field/X = new
	X.appearance = U.appearance
	X.filters = null
	X.color = null
	X.alpha = 255
	X.blend_mode = BLEND_MULTIPLY
	X.plane = FLOAT_PLANE
	X.layer = 5
	X.appearance_flags = KEEP_TOGETHER | RESET_COLOR | RESET_ALPHA
	S.vis_contents += X
	for(var/mob/M in P.actors)
		var/obj/perdition_light_actor_shade/A = P.actors[M]
		if(A)
			S.vis_contents += A
	P.shade = S
	L.uni_objs += S
	return S

/datum/perdition_local_lights/proc/Rank(turf/T, fx, fy, lev, atom/movable/self)
	var/list/best = list()
	var/list/score = list()
	var/n = max(1, glob.PERDITION_SHADE_LIGHTS)
	for(var/datum/lightsource/M in LightsNearTurf(T, glob.PERDITION_LIGHT_RANGE_MAX + perdition_light_ground_reach + 1))
		if(self && M.src_obj == self)
			continue
		var/datum/perdition_light/Q = M.perdition_model
		if(!Q || !Q.ground || Q.ground.z != T.z || Q.alpha < 3 || !Q.vis_set || !Q.vis_set[T])
			continue
		if(Q.wall && (Q.kind in glob.PERDITION_SHADE_WALL_GLOW))
			continue
		if(Q.zl - max(0, lev) < 0.1)
			continue
		var/dx = fx - Q.gx
		var/dy = fy - Q.gy
		var/d = sqrt(dx * dx + dy * dy)
		if(d > Q.range || d < 0.15)
			continue
		var/p = Q.alpha * PerditionLightProfile(Q, d)
		if(p < glob.PERDITION_SHADE_MIN_PAINT)
			continue
		var/at = best.len + 1
		for(var/i = 1 to best.len)
			if(p > score[i])
				at = i
				break
		if(at > n)
			continue
		best.Insert(at, M)
		score.Insert(at, p)
		if(best.len > n)
			best.Cut(n + 1)
			score.Cut(n + 1)
	if(best.len > 1)
		var/floor = score[1] * glob.PERDITION_SHADE_RELATIVE
		for(var/i = best.len, i >= 2, i--)
			if(score[i] < floor)
				best.Cut(i, i + 1)
	return best

/datum/perdition_local_lights/proc/ShadeMatrix(datum/perdition_light/P, fx, fy, hc, lev, w, h, fcx, base)
	var/t = world.icon_size
	var/dx = fx - P.gx
	var/dy = fy - P.gy
	var/d = sqrt(dx * dx + dy * dy)
	if(d < 0.15)
		return null
	var/ux = dx / d
	var/uy = dy / d
	var/vx = uy
	var/vy = -ux
	var/hrel = P.zl - max(0, lev)
	var/hct = max(0.05, hc / t)
	var/ls = P.range
	if(hrel > hct + 0.05)
		ls = d * hct / (hrel - hct)
	ls = min(ls, glob.PERDITION_SHADE_LENGTH_CAP * hct, max(0.2, P.range - d + 1))
	var/k = ls / hct
	var/Fx = (fx - P.ground.x) * t
	var/Fy = (fy - P.ground.y) * t
	var/cxi = w / 2
	var/cyi = h / 2
	var/c = Fx + vx * (cxi - fcx) + ux * k * (cyi - base) - cxi
	var/f = Fy + vy * (cxi - fcx) + uy * k * (cyi - base) - cyi
	return list(vx, ux * k, c, vy, uy * k, f)

/datum/perdition_local_lights/proc/StaticCasters(datum/lightsource/L, datum/perdition_light/P, list/visible)
	var/list/out = list()
	var/t = world.icon_size
	for(var/turf/T in visible)
		if(!T.contents.len)
			continue
		var/lev = Level(T)
		if(lev < 0 || IsLightOccluder(T) || PerditionLightDenseTop(T))
			continue
		for(var/obj/O in T)
			if(O == L.src_obj || O.invisibility || O.gfx_transient_visual)
				continue
			if(istype(O, /obj/Map48Flat) || istype(O, /obj/Map48Above))
				continue
			var/datum/perdition_caster/C = PerditionCasterOf(O)
			if(!C || C.kind != PERDITION_CASTER_SPRITE || !C.casts_shadow || !C.mask_icon || !C.shape)
				continue
			var/fpx = (C.foot_x1 + C.foot_x2 + 1) / 2
			var/fx = T.x + fpx / t
			var/fy = T.y + C.baseline / t
			var/list/top = Rank(T, fx, fy, lev, O)
			if(!(L in top))
				continue
			var/list/m = ShadeMatrix(P, fx, fy, C.height, lev, C.shape.width, C.shape.height, fpx - C.mask_x, C.baseline - C.mask_y)
			if(!m)
				continue
			out += list(list(C.mask_icon, C.mask_state, C.mask_dir) + m)
	return out

/datum/perdition_local_lights/proc/TileQuad(obj/U, datum/perdition_light/P, turf/T, far)
	var/base = arctan(T.x + 0.5 - P.gx, T.y + 0.5 - P.gy)
	var/lo = 999
	var/hi = -999
	var/ax
	var/ay
	var/bx
	var/by
	for(var/ci = 0, ci <= 3, ci++)
		var/qx = T.x + (ci & 1)
		var/qy = T.y + (ci >> 1)
		var/rel = arctan(qx - P.gx, qy - P.gy) - base
		while(rel <= -180)
			rel += 360
		while(rel > 180)
			rel -= 360
		if(rel < lo)
			lo = rel
			ax = qx
			ay = qy
		if(rel > hi)
			hi = rel
			bx = qx
			by = qy
	var/list/A2 = Away(P, ax, ay, far)
	var/list/B2 = Away(P, bx, by, far)
	Quad(U, P, ax, ay, bx, by, A2[1], A2[2], B2[1], B2[2], 1)

/datum/perdition_local_lights/proc/LegacyEdge(obj/U, datum/perdition_light/P, turf/T, far)
	var/edir = SurfaceEdgeDir(T)
	if(!edir)
		return
	var/sstr = SurfaceShadowStrength(T)
	if(sstr <= 0)
		return
	var/list/EC = SurfaceEdgeCorners(T.x, T.y, edir)
	if(!EC)
		return
	var/mx = (EC[1] + EC[3]) / 2
	var/my = (EC[2] + EC[4]) / 2
	var/nx = (edir == EAST) ? 1 : (edir == WEST) ? -1 : 0
	var/ny = (edir == NORTH) ? 1 : (edir == SOUTH) ? -1 : 0
	var/slen = SurfaceShadowLen(T)
	if((P.gx - mx) * nx + (P.gy - my) * ny >= 0)
		sstr = 1
		slen = SHADOW_INFINITE
	var/ax = EC[1]
	var/ay = EC[2]
	var/bx = EC[3]
	var/by = EC[4]
	var/da = sqrt((ax - P.gx) ** 2 + (ay - P.gy) ** 2)
	var/db = sqrt((bx - P.gx) ** 2 + (by - P.gy) ** 2)
	if(da < 0.1 || db < 0.1)
		return
	var/list/A2 = Away(P, ax, ay, slen == SHADOW_INFINITE ? far : da + slen)
	var/list/B2 = Away(P, bx, by, slen == SHADOW_INFINITE ? far : db + slen)
	Quad(U, P, ax, ay, bx, by, A2[1], A2[2], B2[1], B2[2], sstr)

#ifdef PERDITION_TERRAIN_CHUNK
/datum/perdition_local_lights/proc/LipLow(datum/perdition_terrain_lip/Lp, mx, my)
	if(Lp.ny < -0.3 && Lp.dface > 0)
		return max(0, Lp.h - Lp.dface)
	var/turf/N = locate(floor(mx + Lp.nx * 0.55), floor(my + Lp.ny * 0.55), Lp.home ? Lp.home.z : 1)
	if(!N)
		return 0
	var/lv = Level(N)
	if(lv < 0)
		var/list/fi = FaceInfo(N)
		lv = fi[3]
	return clamp(lv, 0, Lp.h)
#endif

/datum/perdition_local_lights/proc/Lips(obj/U, datum/perdition_light/P, list/visible, far)
#ifdef PERDITION_TERRAIN_CHUNK
	var/t = world.icon_size
	var/list/lips = list()
	var/list/seen = list()
	for(var/turf/T in visible)
		for(var/turf/N in range(1, T))
			if(seen[N])
				continue
			seen[N] = 1
			if(Level(N) <= 0)
				continue
			if(PerditionLightDenseTop(N))
				continue
			var/was = perdition_terrain_light_read
			perdition_terrain_light_read = 1
			PerditionTerrainLipsOf(N, lips)
			perdition_terrain_light_read = was
	for(var/datum/perdition_terrain_lip/Lp in lips)
		if(Lp.dpx)
			continue
		var/ax = Lp.x0 / t + 1
		var/ay = Lp.y0 / t + 1
		var/bx = Lp.x1 / t + 1
		var/by = Lp.y1 / t + 1
		var/mx = (ax + bx) / 2
		var/my = (ay + by) / 2
		if((mx - P.gx) ** 2 + (my - P.gy) ** 2 > (P.range + 1) ** 2)
			continue
		var/H = Lp.h
		if(P.level >= H)
			if((mx - P.gx) * Lp.nx + (my - P.gy) * Lp.ny <= 0)
				continue
			var/low = LipLow(Lp, mx, my)
			if(low >= H)
				continue
			var/list/A2
			var/list/B2
			if(P.zl <= H + glob.PERDITION_LIGHT_GRAZE)
				A2 = Away(P, ax, ay, far)
				B2 = Away(P, bx, by, far)
			else
				var/ts = (P.zl - low) / (P.zl - H)
				var/py = P.gy - P.level
				A2 = list(P.gx + (ax - P.gx) * ts, py + (ay - H - py) * ts + low)
				B2 = list(P.gx + (bx - P.gx) * ts, py + (by - H - py) * ts + low)
				if(Lp.ny > 0.3 && A2[2] <= ay && B2[2] <= by)
					continue
			Quad(U, P, ax, ay, bx, by, A2[1], A2[2], B2[1], B2[2], 1)
		else
			if(P.zl > H + glob.PERDITION_LIGHT_GRAZE)
				continue
			var/list/A2 = Away(P, ax, ay, far)
			var/list/B2 = Away(P, bx, by, far)
			Quad(U, P, ax, ay, bx, by, A2[1], A2[2], B2[1], B2[2], 1)
#endif

/datum/perdition_local_lights/proc/FaceValue(datum/perdition_light/P, px, py, pz, nx, ny, nz, gain = 1)
	var/lx = P.gx - px
	var/ly = (P.gy - P.level) - py
	var/lz = P.zl - pz
	var/r2 = lx * lx + ly * ly + lz * lz
	if(r2 < 0.0004)
		r2 = 0.0004
	var/r = sqrt(r2)
	var/cosv = (nx * lx + ny * ly + nz * lz) / r
	if(cosv <= 0)
		return 0
	var/hh = P.hn * P.range
	return PerditionLightReceive(P, hh * hh * cosv / r2, r, gain)

/datum/perdition_local_lights/proc/Faces(obj/U, datum/perdition_light/P, list/visible)
	var/list/cols = list()
	for(var/turf/T in visible)
		var/lv = Level(T)
		if(lv < 0)
			cols[T] = 1
		else if(PerditionLightDenseTop(T) || T.m48_roof)
			cols[T] = 1
	var/list/done = list()
	for(var/turf/T in cols)
		var/turf/c = T
		var/k = 0
		while(c && k < 16 && (Level(c) < 0 || PerditionLightDenseTop(c) || c.m48_roof))
			if(!done[c])
				done[c] = 1
				FaceTile(U, P, c)
			c = get_step(c, NORTH)
			k++

/datum/perdition_local_lights/proc/FaceTile(obj/U, datum/perdition_light/P, turf/T)
	var/list/corner = list()
	var/lv = Level(T)
	var/rows = 0
	var/turf/c = T
	var/k = 0
	while(c && k < 16 && Level(c) >= 0 && (PerditionLightDenseTop(c) || c.m48_roof))
		c = get_step(c, SOUTH)
		k++
		rows++
	if(lv >= 0 && (!c || Level(c) >= 0))
		var/lt = max(0, lv)
		for(var/ci = 0, ci <= 3, ci++)
			var/qx = T.x + (ci & 1)
			var/qy = T.y + (ci >> 1)
			corner += FaceValue(P, qx, qy - lt, lt, 0, 0, 1)
	else if(lv < 0)
		var/list/fi = FaceInfo(T)
		var/yedge = fi[2]
		var/lg = fi[3]
		var/yplane = yedge - lg
		for(var/ci = 0, ci <= 3, ci++)
			var/qx = T.x + (ci & 1)
			var/qy = T.y + (ci >> 1)
			corner += FaceValue(P, qx, yplane, lg + (qy - yedge), 0, -1, 0, glob.PERDITION_LIGHT_FACE_GAIN)
	else
		var/list/fi = FaceInfo(c)
		var/yedge = fi[2]
		var/lg = fi[3]
		var/yplane = yedge - lg
		var/eaveY = T.y - rows + 1
		var/eave = lg + (eaveY - yedge)
		var/pitched = T.m48_roof ? 1 : 0
		var/rise = pitched ? glob.PERDITION_LIGHT_ROOF_RISE : 0
		var/sn = pitched ? sin(glob.PERDITION_LIGHT_ROOF_PITCH) : 0
		var/cn = pitched ? cos(glob.PERDITION_LIGHT_ROOF_PITCH) : 1
		var/lpy = P.gy - P.level
		for(var/ci = 0, ci <= 3, ci++)
			var/qx = T.x + (ci & 1)
			var/qy = T.y + (ci >> 1)
			var/kk = qy - eaveY
			var/py = yplane + kk * (pitched ? rise : 1)
			var/pz = eave + kk * rise
			var/v = 0
			if(lpy >= yplane)
				v = FaceValue(P, qx, py, pz, 0, -sn, cn, glob.PERDITION_LIGHT_ROOF_GAIN)
			else if(py > yplane)
				var/zc = P.zl + (pz - P.zl) * (yplane - lpy) / (py - lpy)
				if(zc >= eave + glob.PERDITION_LIGHT_EAVE_CLEAR)
					v = FaceValue(P, qx, py, pz, 0, -sn, cn, glob.PERDITION_LIGHT_ROOF_GAIN)
			corner += v
	var/iSW = corner[1]
	var/iSE = corner[2]
	var/iNW = corner[3]
	var/iNE = corner[4]
	var/image/ov = image(CornerLightIcon())
	ov.color = list(iNW - iSE, iNW - iSE, iNW - iSE, 0, iNE - iSE, iNE - iSE, iNE - iSE, 0, iSW - iSE, iSW - iSE, iSW - iSE, 0, 0, 0, 0, 1, iSE, iSE, iSE, 0)
	ov.layer = 3
	var/list/cd = _Hd2dLensDims(CornerLightIcon())
	var/t = world.icon_size
	var/sx = t / max(1, cd[1])
	var/sy = t / max(1, cd[2])
	ov.transform = matrix(sx, 0, (t - cd[1]) / 2, 0, sy, (t - cd[2]) / 2)
	ov.pixel_x = (T.x - P.ground.x) * t
	ov.pixel_y = (T.y - P.ground.y) * t
	ov.appearance_flags = RESET_COLOR | RESET_ALPHA
	U.overlays += ov

/datum/perdition_local_lights/proc/ClearLine(turf/A, turf/B)
	if(!A || !B || A.z != B.z)
		return 0
	var/za = max(0, PerditionLightLevel(A)) + glob.PERDITION_LIGHT_HEAD_DEFAULT
	var/zb = max(0, PerditionLightLevel(B)) + glob.PERDITION_LIGHT_HEAD_DEFAULT
	var/x0 = A.x
	var/y0 = A.y
	var/x1 = B.x
	var/y1 = B.y
	var/z = A.z
	var/dx = abs(x1 - x0)
	var/dy = abs(y1 - y0)
	var/n = max(dx, dy)
	var/sx = (x0 < x1) ? 1 : -1
	var/sy = (y0 < y1) ? 1 : -1
	var/err = dx - dy
	var/cx = x0
	var/cy = y0
	var/guard = 0
	var/st = 0
	while(guard++ < 512)
		var/e2 = 2 * err
		var/stepx = 0
		var/stepy = 0
		if(e2 > -dy)
			err -= dy
			stepx = sx
		if(e2 < dx)
			err += dx
			stepy = sy
		if(stepx && stepy)
			if(IsLightOccluder(locate(cx + stepx, cy, z)) && IsLightOccluder(locate(cx, cy + stepy, z)))
				return 0
		cx += stepx
		cy += stepy
		st++
		if(cx == x1 && cy == y1)
			return 1
		var/turf/T = locate(cx, cy, z)
		if(!T)
			return 0
		var/zr = za + (zb - za) * st / max(1, n)
		var/lv = PerditionLightLevel(T)
		if(lv < 0)
			if(IsLightOccluder(T))
				var/turf/top = T
				var/k = 0
				while(top && k < 16 && PerditionLightLevel(top) < 0)
					top = get_step(top, NORTH)
					k++
				if(!top || PerditionLightDenseTop(top) || PerditionLightLevel(top) < 1 || PerditionLightLevel(top) > zr)
					return 0
			continue
		if(lv > zr || PerditionLightDenseTop(T))
			return 0
		if(lv == 0 && IsLightOccluder(T))
			return 0
	return 1

/datum/perdition_local_lights/proc/ActorShadows(mob/M)
	var/sub = ShadowSubmerged(M)
	var/turf/mt = get_turf(M)
	if(mt)
		var/pos = "[mt.x],[mt.y],[mt.z],[M.pixel_x + M.step_x],[M.pixel_y + M.step_y],[M.dir],[ShadowCastable(M)],[sub]"
		var/ver = "[perdition_light_computes]:[perdition_light_retints]"
		if(M.perdition_shade_pos == pos && M.perdition_shade_look == M.appearance && M.perdition_shade_ver == ver)
			return
		M.perdition_shade_pos = pos
		M.perdition_shade_look = M.appearance
		M.perdition_shade_ver = ver
	var/list/want = list()
	if(mt && M.icon && ShadowCastable(M) && !sub)
		var/t = world.icon_size
		var/list/dims = _Hd2dLensDims(M.icon)
		var/w = dims[1]
		var/h = dims[2]
		var/datum/perdition_shape/S = PerditionShapeOf(M.icon, M.icon_state, SOUTH)
		var/ok = S && S.by2 >= 0
		var/base = ok ? S.baseline : 0
		var/hc = ok ? max(8, S.by2 - S.baseline + 1) : h
		var/fcx = ok ? (S.foot_x1 + S.foot_x2 + 1) / 2 : w / 2
		var/fx = mt.x + (M.pixel_x + M.step_x + fcx) / t
		var/fy = mt.y + (M.pixel_y + M.step_y + base) / t
		var/lev = PerditionLightLevel(mt)
		for(var/datum/lightsource/L in Rank(mt, fx, fy, lev, M))
			var/list/m = ShadeMatrix(L.perdition_model, fx, fy, hc, lev, w, h, fcx, base)
			if(m)
				want[L] = m
	if(M.perdition_light_shades)
		for(var/datum/lightsource/L in M.perdition_light_shades.Copy())
			if(!want[L])
				PerditionLightsDropShade(M, L)
	if(!want.len)
		return
	if(!M.perdition_light_shades)
		M.perdition_light_shades = list()
	perdition_light_shaded_mobs |= M
	for(var/datum/lightsource/L in want)
		var/datum/perdition_light/P = L.perdition_model
		var/list/m = want[L]
		var/obj/perdition_light_actor_shade/A = M.perdition_light_shades[L]
		var/fresh = 0
		if(!A)
			A = new
			A.owner = M
			A.light = L
			M.perdition_light_shades[L] = A
			fresh = 1
		if(A.cached != M.appearance || A.shown_dir != M.dir)
			A.cached = M.appearance
			A.shown_dir = M.dir
			A.icon = M.icon
			A.icon_state = M.icon_state
			A.dir = M.dir
			var/list/keepo = list()
			for(var/o in M.overlays)
				if(!PerditionEmissiveAppearance(o) && !WaterlineCopyExcluded(o))
					keepo += o
			A.overlays = keepo
			var/list/keepu = list()
			for(var/u in M.underlays)
				if(!PerditionEmissiveAppearance(u) && !WaterlineCopyExcluded(u))
					keepu += u
			A.underlays = keepu
			A.appearance_flags = KEEP_TOGETHER | RESET_COLOR | RESET_ALPHA
			A.plane = FLOAT_PLANE
			A.layer = 1
			A.filters = filter(type = "color", color = hd2dFlatWhite)
		var/matrix/X = matrix(m[1], m[2], m[3], m[4], m[5], m[6])
		if(fresh || !A.aim)
			A.transform = X
		else
			animate(A, transform = X, time = glob.SHADOW_INTERVAL)
		A.aim = m
		P.actors[M] = A
		if(!P.shade || !P.shade.loc)
			BuildShade(L, P)
		else if(!(A in P.shade.vis_contents))
			P.shade.vis_contents += A

/mob/Admin2/verb/Perdition_Light_Info()
	set category = "Perdition Lighting Engine"
	set name = "Perdition Light Info"
	var/turf/C = get_turf(src)
	var/n = 0
	src << "Perdition Local Lights: lights [length(_light_sources)], repaints [perdition_light_computes], retints [perdition_light_retints], exposure [glob.PERDITION_LIGHT_EXPOSURE], peak [glob.PERDITION_LIGHT_PEAK]."
	for(var/datum/lightsource/L in _light_sources)
		var/turf/s = LightSrcTurf(L)
		if(!s || !C || s.z != C.z || get_dist(s, C) > 12)
			continue
		n++
		var/datum/perdition_light/P = L.perdition_model
		if(P)
			src << "  [L.src_obj ? L.src_obj.name : "light"] at [s.x],[s.y]: [P.kind] [P.kelvin] K [P.lcolor], ground [P.ground ? "[P.ground.x],[P.ground.y]" : "-"] head [round(P.head, 0.01)] level [P.level] range [round(P.range, 0.1)] [P.state] floor [round(P.pool_k, 0.01)] budget [round(P.budget)] strength [round(P.strength, 0.01)] cluster [round(P.cluster, 0.01)] alpha [P.alpha] wall [P.wall] blur [P.blur]"
		else
			src << "  [L.src_obj ? L.src_obj.name : "light"] at [s.x],[s.y]: not painted yet, radius [L.radius] [L.lcolor] alpha [L.maxalpha]"
	if(!n)
		src << "  no lights within 12 tiles."
