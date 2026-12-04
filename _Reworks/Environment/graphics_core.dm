//graphics policy + client-owned render plumbing: decides which passes a client gets

globalTracker
	var/tmp
		GRAPHICS_ADAPTIVE = TRUE
		GRAPHICS_BUDGET_SCALE = 1.0
		GRAPHICS_MIN_BUDGET = 0.55
		DEPTH_SORTING = TRUE
		DBG_NO_HIGHLIGHT = FALSE
		DBG_NO_EMISSIVE = FALSE
		DBG_NO_CONTACT = FALSE
		DBG_NO_GLINT = FALSE
		AUTO_PROFILE = FALSE
		PROFILE_WINDOW = 600
		PROFILE_JSON_MIN = 30
		PROFILE_DUMP_GAP = 300
		ADAPTIVE_AMBIENT = FALSE
		ADAPTIVE_AMBIENT_T1 = 16
		ADAPTIVE_AMBIENT_T2 = 40

client
	var/tmp
		obj/gfx_shadow_master/gfx_shadow_master
		obj/gfx_shadow_relay/gfx_shadow_relay
		obj/gfx_reflection_master/gfx_reflection_master
		obj/gfx_reflection_relay/gfx_reflection_relay
		obj/gfx_water_mask_master/gfx_water_mask_master
		list/gfx_water_mask_images
		gfx_water_mask_key
		list/gfx_water_mask_box
		gfx_water_mask_check_at = 0
		obj/gfx_material_light_master/gfx_material_light_master
		obj/gfx_material_light_relay/gfx_material_light_relay
		obj/screen/gfx_env_grade/gfx_env_grade
		obj/screen/gfx_wet_sheen/gfx_wet_sheen
		obj/screen/gfx_moon_fill/gfx_moon_fill
		obj/screen/gfx_haze_grade/gfx_haze_grade
		obj/screen/gfx_haze_emitter/gfx_haze_emitter
		gfx_env_profile_id
		gfx_env_preview_id
		gfx_env_bloom_bias = 0
		gfx_env_wind_x = 0
		gfx_env_wind_y = 0
		gfx_env_wetness = 0
		gfx_screen_cover_w = 0
		gfx_screen_cover_h = 0
		gfx_haze_key
		gfx_reflection_filter_key
		gfx_initialized = FALSE

//shared base-world plane master; other systems hang filters off it
/obj/client_plane_master
	plane = FLOAT_PLANE
	appearance_flags = PLANE_MASTER | PIXEL_SCALE
	screen_loc = "LEFT,BOTTOM"
	mouse_opacity = 1
	layer = BACKGROUND_LAYER

//shadows flatten here then show once through the relay, so overlaps don't stack
/obj/gfx_shadow_master
	plane = SHADOW_PLANE
	appearance_flags = PLANE_MASTER | PIXEL_SCALE
	screen_loc = "LEFT,BOTTOM"
	mouse_opacity = 0
	layer = BACKGROUND_LAYER
	render_target = "*gfxshadows"

/obj/gfx_shadow_relay
	plane = 0
	screen_loc = "SOUTHWEST"
	layer = MOB_LAYER - 0.03
	mouse_opacity = 0
	render_source = "*gfxshadows"

//the relay carries the wave, so the whole plane shares one filter set
/obj/gfx_reflection_master
	plane = REFLECTION_PLANE
	appearance_flags = PLANE_MASTER | PIXEL_SCALE
	screen_loc = "LEFT,BOTTOM"
	mouse_opacity = 0
	layer = BACKGROUND_LAYER
	render_target = "*gfxreflections"

/obj/gfx_reflection_relay
	plane = 0
	screen_loc = "SOUTHWEST"
	layer = MOB_LAYER - 0.02
	mouse_opacity = 0
	render_source = "*gfxreflections"

//white over water; the reflection relay alpha-clips against this so nothing paints on land
/obj/gfx_water_mask_master
	plane = WATER_MASK_PLANE
	appearance_flags = PLANE_MASTER | PIXEL_SCALE
	screen_loc = "LEFT,BOTTOM"
	mouse_opacity = 0
	layer = BACKGROUND_LAYER
	render_target = "*gfxwatermask"

//own plane so low-quality clients can just hide the relay
/obj/gfx_material_light_master
	plane = MATERIAL_LIGHT_PLANE
	appearance_flags = PLANE_MASTER | PIXEL_SCALE
	screen_loc = "LEFT,BOTTOM"
	mouse_opacity = 0
	layer = BACKGROUND_LAYER
	render_target = "*gfxmateriallight"

/obj/gfx_material_light_relay
	plane = 0
	screen_loc = "SOUTHWEST"
	layer = MOB_LAYER + 0.025
	mouse_opacity = 0
	render_source = "*gfxmateriallight"

//area grade multiplies here, NOT client.color - legacy combat/cutscene effects still own that
/obj/screen/gfx_env_grade
	screen_loc = "CENTER"
	plane = 0
	layer = 6.42
	mouse_opacity = 0
	appearance_flags = PIXEL_SCALE
	blend_mode = BLEND_MULTIPLY
	alpha = 0
	New()
		..()
		icon = EnvWhiteIcon()

/obj/screen/gfx_wet_sheen
	screen_loc = "CENTER"
	plane = 0
	layer = 6.43
	mouse_opacity = 0
	appearance_flags = PIXEL_SCALE
	blend_mode = BLEND_ADD
	color = "#78aee8"
	alpha = 0
	New()
		..()
		icon = EnvWhiteIcon()

//additive fill so the full moon glows instead of just darkening
/obj/screen/gfx_moon_fill
	screen_loc = "CENTER"
	plane = 0
	layer = 6.56
	mouse_opacity = 0
	appearance_flags = PIXEL_SCALE
	blend_mode = BLEND_ADD
	color = "#8fb9ff"
	alpha = 0
	New()
		..()
		icon = EnvWhiteIcon()

//haze sits under the day/night blanket so fog stays in the scene
/obj/screen/gfx_haze_grade
	screen_loc = "CENTER"
	plane = 0
	layer = 6.44
	mouse_opacity = 0
	appearance_flags = PIXEL_SCALE
	alpha = 0
	New()
		..()
		icon = EnvWhiteIcon()

/obj/screen/gfx_haze_emitter
	screen_loc = "CENTER"
	plane = 0
	layer = 6.47
	mouse_opacity = 0
	appearance_flags = PIXEL_SCALE
	alpha = 0
	Savable = 0
	gfx_transient_visual = 1

var/_gfx_shared_screen_cover_w = 42
var/_gfx_shared_screen_cover_h = 32

proc/GfxScaleScreenOverlay(obj/screen/O, cover_w, cover_h)
	if(!O) return
	var/matrix/M = matrix()
	M.Scale(max(1, cover_w), max(1, cover_h))
	O.transform = M

//area tints show on many view sizes at once, so the shared cover only ever grows
proc/GfxFitSharedScreenOverlay(obj/screen/O)
	GfxScaleScreenOverlay(O, _gfx_shared_screen_cover_w, _gfx_shared_screen_cover_h)

//cover follows the map control's real pixel size; the spare edge tile hides rounding seams
proc/GfxResizeScreenOverlays(client/C, pixel_width = 0, pixel_height = 0)
	if(!C) return
	if(pixel_width <= 0 || pixel_height <= 0)
		var/list/parts = splittext(winget(C, "mapwindow.map", "size"), "x")
		if(!C) return
		if(parts.len >= 2)
			pixel_width = text2num(parts[1])
			pixel_height = text2num(parts[2])
	if(pixel_width <= 0 || pixel_height <= 0) return
	var/cover_w = max(1, round(pixel_width / world.icon_size))
	var/cover_h = max(1, round(pixel_height / world.icon_size))
	if(cover_w * world.icon_size < pixel_width) cover_w++
	if(cover_h * world.icon_size < pixel_height) cover_h++
	cover_w += 2
	cover_h += 2
	var/client_changed = C.gfx_screen_cover_w != cover_w || C.gfx_screen_cover_h != cover_h
	var/shared_grew = cover_w > _gfx_shared_screen_cover_w || cover_h > _gfx_shared_screen_cover_h
	if(!client_changed && !shared_grew) return
	if(client_changed)
		C.gfx_screen_cover_w = cover_w
		C.gfx_screen_cover_h = cover_h
		for(var/obj/screen/O in list(C.gfx_env_grade, C.gfx_wet_sheen, C.gfx_moon_fill, C.gfx_haze_grade))
			GfxScaleScreenOverlay(O, cover_w, cover_h)
		for(var/obj/screen/sandstorm_tint/S in C.screen)
			GfxScaleScreenOverlay(S, cover_w, cover_h)
	if(shared_grew)
		_gfx_shared_screen_cover_w = max(_gfx_shared_screen_cover_w, cover_w)
		_gfx_shared_screen_cover_h = max(_gfx_shared_screen_cover_h, cover_h)
		for(var/area/A in world)
			GfxFitSharedScreenOverlay(A.wx_tint)
		for(var/datum/wx_zlevel/ZL in _wx_zlevels)
			GfxFitSharedScreenOverlay(ZL.wx_tint)

proc/GfxQualityRank(client/C)
	var/Options/P = C ? C.prefs : null
	if(!istype(P, /Options)) return GFX_QUALITY_HIGH
	switch(lowertext("[P.graphicsQuality]"))
		if("low") return GFX_QUALITY_LOW
		if("medium") return GFX_QUALITY_MEDIUM
		if("ultra", "experimental") return GFX_QUALITY_ULTRA
	return GFX_QUALITY_HIGH

proc/GfxReducedMotion(client/C)
	var/Options/P = C ? C.prefs : null
	return istype(P, /Options) && P.reducedMotion

proc/GfxReducedFlashes(client/C)
	var/Options/P = C ? C.prefs : null
	return istype(P, /Options) && P.reducedFlashes

proc/GfxBloomEnabled(client/C)
	if(C && C.cutscene_active) return FALSE
	return GfxQualityRank(C) >= GFX_QUALITY_MEDIUM

proc/GfxDistortEnabled(client/C)
	return GfxQualityRank(C) >= GFX_QUALITY_HIGH && !GfxReducedMotion(C)

proc/GfxWeatherTier(client/C)
	return clamp(GfxQualityRank(C), GFX_QUALITY_LOW, GFX_QUALITY_HIGH)

proc/GfxCloudFactor(client/C)
	switch(GfxQualityRank(C))
		//shared sky: low presets dim the clouds, never delete them
		if(GFX_QUALITY_LOW) return 0.45
		if(GFX_QUALITY_MEDIUM) return 0.75
	return 1

proc/GfxShadowEnabled(client/C)
	return GfxQualityRank(C) >= GFX_QUALITY_MEDIUM

proc/GfxReflectionEnabled(client/C)
	var/Options/P = C ? C.prefs : null
	return istype(P, /Options) && P.reflections && GfxQualityRank(C) >= GFX_QUALITY_HIGH

proc/GfxBudgetScale()
	if(!glob || !glob.GRAPHICS_ADAPTIVE) return 1
	return clamp(glob.GRAPHICS_BUDGET_SCALE, glob.GRAPHICS_MIN_BUDGET, 1)

proc/GfxEnsureClient(client/C)
	if(!C) return
	var/needs_screen_fit = FALSE
	if(!C.gfx_shadow_master)
		C.gfx_shadow_master = new()
		C.screen += C.gfx_shadow_master
	if(!C.gfx_shadow_relay)
		C.gfx_shadow_relay = new()
		C.screen += C.gfx_shadow_relay
	if(!C.gfx_reflection_master)
		C.gfx_reflection_master = new()
		C.screen += C.gfx_reflection_master
	if(!C.gfx_reflection_relay)
		C.gfx_reflection_relay = new()
		C.screen += C.gfx_reflection_relay
	if(!C.gfx_water_mask_master)
		C.gfx_water_mask_master = new()
		C.screen += C.gfx_water_mask_master
	if(!C.gfx_material_light_master)
		C.gfx_material_light_master = new()
		C.screen += C.gfx_material_light_master
	if(!C.gfx_material_light_relay)
		C.gfx_material_light_relay = new()
		C.screen += C.gfx_material_light_relay
	if(!C.gfx_env_grade)
		C.gfx_env_grade = new()
		C.screen += C.gfx_env_grade
		needs_screen_fit = TRUE
	if(!C.gfx_wet_sheen)
		C.gfx_wet_sheen = new()
		C.screen += C.gfx_wet_sheen
		needs_screen_fit = TRUE
	if(!C.gfx_moon_fill)
		C.gfx_moon_fill = new()
		C.screen += C.gfx_moon_fill
		needs_screen_fit = TRUE
	if(!C.gfx_haze_grade)
		C.gfx_haze_grade = new()
		C.screen += C.gfx_haze_grade
		needs_screen_fit = TRUE
	if(!C.gfx_haze_emitter)
		C.gfx_haze_emitter = new()
		C.screen += C.gfx_haze_emitter
	if(needs_screen_fit)
		//the first fit ran before these overlays existed - force a refit
		C.gfx_screen_cover_w = 0
		C.gfx_screen_cover_h = 0
		GfxResizeScreenOverlays(C)

proc/GfxApplyShadowPass(client/C)
	if(!C) return
	GfxEnsureClient(C)
	var/level = ShadowLevelFor(C)
	C.gfx_shadow_relay.alpha = level ? 255 : 0
	var/rank = GfxQualityRank(C)
	var/blur = 0
	if(rank >= GFX_QUALITY_ULTRA)
		blur = 1.25
	else if(rank >= GFX_QUALITY_HIGH)
		blur = 0.65
	ShadowApplyClassPasses(C, level, blur, rank)

proc/GfxApplyMaterialLightPass(client/C)
	if(!C) return
	GfxEnsureClient(C)
	if(GfxQualityRank(C) < GFX_QUALITY_MEDIUM)
		C.gfx_material_light_relay.alpha = 0
		return
	C.gfx_material_light_relay.alpha = GfxQualityRank(C) >= GFX_QUALITY_ULTRA ? 255 : 225

proc/GfxApplyReflectionPass(client/C, turf/T = null)
	if(!C) return
	GfxEnsureClient(C)
	if(!GfxReflectionEnabled(C))
		C.gfx_reflection_relay.alpha = 0
		C.gfx_reflection_relay.filters = null
		C.gfx_reflection_filter_key = null
		GfxClearWaterMask(C)
		return
	C.gfx_reflection_relay.alpha = 255
	if(!T && C.mob)
		T = get_turf(C.mob)
	var/wind_mag = sqrt(C.gfx_env_wind_x*C.gfx_env_wind_x + C.gfx_env_wind_y*C.gfx_env_wind_y)
	var/wetness = C.gfx_env_wetness
	var/key = "q[GfxQualityRank(C)]-w[round(wind_mag,0.2)]-wet[round(wetness,0.1)]-[WxKindAt(T)]"
	if(C.gfx_reflection_filter_key == key) return
	C.gfx_reflection_filter_key = key
	var/list/fl = list()
	var/base_size = clamp(0.38 + wetness*0.24 + wind_mag*0.07, 0.38, 1.15)
	var/wavelength = clamp(22 - round(wind_mag*1.5), 13, 24)
	fl += filter(type = "wave", x = wavelength, y = 3, size = base_size, offset = 0)
	fl += filter(type = "blur", size = GfxQualityRank(C) >= GFX_QUALITY_ULTRA ? 0.45 : 0.25)
	if(GfxQualityRank(C) >= GFX_QUALITY_ULTRA)
		fl += filter(type = "wave", x = -(wavelength + 8), y = 4, size = base_size*0.48, offset = 0.4)
	//water clip LAST so wave/blur wobble inside the water; an empty mask blanks the plane
	fl += filter(type = "alpha", render_source = "*gfxwatermask")
	fl += filter(type = "alpha", render_source = "*gfxwateroccl", flags = MASK_INVERSE)
	C.gfx_reflection_relay.filters = fl
	for(var/i = 1, i <= C.gfx_reflection_relay.filters.len, i++)
		var/f = C.gfx_reflection_relay.filters[i]
		if(f:type != "wave") continue
		animate(f, offset = f:offset, time = 0, loop = -1, flags = ANIMATION_PARALLEL)
		animate(offset = f:offset - 1, time = 35 + i * 9)

proc/GfxClearWaterMask(client/C)
	if(!C) return
	if(C.gfx_water_mask_images)
		for(var/image/I in C.gfx_water_mask_images)
			C.images -= I
	C.gfx_water_mask_images = null
	C.gfx_water_mask_key = null
	C.gfx_water_mask_box = null

#define GFX_WATER_CHUNK 16
#define GFX_WATER_CHUNK_TTL 300
#define GFX_WATER_MASK_BUCKET 4
var/list/_gfx_water_runs = list()
var/list/_gfx_water_runs_at = list()
var/list/_gfx_water_dirty = list()
var/list/_gfx_water_stale = list()
var/list/_gfx_water_changed = list()
var/_gfx_water_flush_at = -1

proc/GfxWaterIndexInvalidate(turf/T)
	if(!T) return
	for(var/rx in list(-1, 1))
		for(var/ry in list(-1, 1))
			var/rkey = "[T.z]:[floor((clamp(T.x + rx, 1, world.maxx) - 1) / GFX_WATER_CHUNK)]:[floor((clamp(T.y + ry, 1, world.maxy) - 1) / GFX_WATER_CHUNK)]"
			if(_gfx_water_runs[rkey])
				_gfx_water_runs_at[rkey] = -GFX_WATER_CHUNK_TTL
				_gfx_water_stale[rkey] = 1
	if(_gfx_water_dirty.len > 4096) _gfx_water_dirty.Cut()
	var/reach = glob ? glob.MIRROR_PROP_REACH : 4
	var/rows = glob ? glob.MIRROR_SCENE_ROWS : 6
	for(var/dx in list(-reach, 0, reach))
		for(var/dy in list(-rows, 0))
			_gfx_water_dirty |= "[T.z]:[floor((clamp(T.x + dx, 1, world.maxx) - 1) / GFX_WATER_CHUNK)]:[floor((clamp(T.y + dy, 1, world.maxy) - 1) / GFX_WATER_CHUNK)]"

proc/GfxWaterIndexClear()
	_gfx_water_runs = list()
	_gfx_water_runs_at = list()
	_gfx_water_stale = list()
	_gfx_water_changed = list()
	for(var/client/C)
		C.gfx_water_mask_key = null

proc/_GfxWaterRunsSame(list/a, list/b)
	if(a == b) return 1
	if(!a || !b || a.len != b.len) return 0
	for(var/i = 1, i <= a.len, i++)
		var/list/x = a[i]
		var/list/y = b[i]
		if(x.len != y.len) return 0
		for(var/j = 1, j <= x.len, j++)
			if(x[j] != y[j]) return 0
	return 1

proc/_GfxWaterFlush()
	if(_gfx_water_flush_at == world.time) return
	_gfx_water_flush_at = world.time
	if(_gfx_water_stale.len)
		var/list/stale = _gfx_water_stale
		_gfx_water_stale = list()
		for(var/skey in stale)
			var/list/sp = splittext(skey, ":")
			GfxWaterChunkRuns(text2num(sp[1]), text2num(sp[2]), text2num(sp[3]))
	if(!_gfx_water_changed.len) return
	var/list/hit = _gfx_water_changed
	_gfx_water_changed = list()
	var/n = GFX_WATER_CHUNK
	for(var/client/C)
		var/list/B = C.gfx_water_mask_box
		if(!B) continue
		for(var/hkey in hit)
			var/list/hp = splittext(hkey, ":")
			if(text2num(hp[1]) != B[1]) continue
			var/hx = text2num(hp[2]) * n + 1
			var/hy = text2num(hp[3]) * n + 1
			if(hx > B[4] || hx + n - 1 < B[2] || hy > B[5] || hy + n - 1 < B[3]) continue
			C.gfx_water_mask_key = null
			break
	for(var/hkey in hit)
		_gfx_water_dirty |= hkey

proc/_GfxWaterRecheckBox(client/C)
	var/list/B = C.gfx_water_mask_box
	if(!B) return
	var/n = GFX_WATER_CHUNK
	for(var/cy = floor((B[3] - 1) / n), cy <= floor((B[5] - 1) / n), cy++)
		for(var/cx = floor((B[2] - 1) / n), cx <= floor((B[4] - 1) / n), cx++)
			GfxWaterChunkRuns(B[1], cx, cy)

proc/GfxWaterCovered(turf/T)
	for(var/obj/O in T)
		if(O.gfx_structure_role == GFX_STRUCTURE_DECK || O.gfx_structure_role == GFX_STRUCTURE_RAIL || O.gfx_walk_elevation > 0 || O.m48_mech == "bridge") return TRUE
	return FALSE

proc/GfxWaterOpen(turf/T)
	if(!T || T.density || !GfxIsWaterSurface(T) || T.Lava || T.gfx_reflectivity == 0) return FALSE
	return !GfxWaterCovered(T)

var/list/_gfx_water_mask_states

proc/GfxWaterMaskStates()
	if(!_gfx_water_mask_states)
		_gfx_water_mask_states = list()
		for(var/s in icon_states(GFX_WATER_MASK_ICON))
			_gfx_water_mask_states[s] = 1
	return _gfx_water_mask_states

proc/GfxWaterArtState(turf/T)
	var/k = T.m48_kind
	var/p = length(k) ? findtext(k, "/") : 0
	if(!p) return null
	var/s = "[copytext(k, 1, p)]/[T.icon_state]"
	var/list/L = GfxWaterMaskStates()
	return L[s] ? s : null

proc/GfxWaterShoreState(turf/T)
	if(!T || T.m48_mech != "shore" || GfxWaterCovered(T)) return null
	var/turf/W = Map48ShoreWater(T)
	if(!GfxWaterOpen(W)) return null
	var/list/tp = splittext("[T.type]", "/")
	if(tp.len < 4) return null
	var/s = "[tp[4]]/shore_[initial(T.icon_state)]"
	var/list/L = GfxWaterMaskStates()
	return L[s] ? s : null

proc/GfxWaterChunkRuns(z, cx, cy)
	var/ckey = "[z]:[cx]:[cy]"
	var/list/old = _gfx_water_runs[ckey]
	if(old && world.time - _gfx_water_runs_at[ckey] < GFX_WATER_CHUNK_TTL) return old
	var/list/runs = list()
	var/x0 = cx * GFX_WATER_CHUNK + 1
	var/y0 = cy * GFX_WATER_CHUNK + 1
	var/x1 = min(world.maxx, x0 + GFX_WATER_CHUNK - 1)
	var/y1 = min(world.maxy, y0 + GFX_WATER_CHUNK - 1)
	for(var/ty = y0, ty <= y1, ty++)
		var/tx = x0
		while(tx <= x1)
			var/turf/T = locate(tx, ty, z)
			tx++
			if(!GfxWaterOpen(T))
				var/shore = GfxWaterShoreState(T)
				if(shore) runs += list(list(T, 0, shore))
				continue
			var/art = GfxWaterArtState(T)
			if(art)
				runs += list(list(T, 1, art))
				continue
			var/run_len = 1
			while(tx <= x1)
				var/turf/N = locate(tx, ty, z)
				if(!GfxWaterOpen(N) || GfxWaterArtState(N)) break
				run_len++
				tx++
			runs += list(list(T, run_len))
	_gfx_water_runs[ckey] = runs
	_gfx_water_runs_at[ckey] = world.time
	_gfx_water_stale -= ckey
	if(old && !_GfxWaterRunsSame(old, runs)) _gfx_water_changed[ckey] = 1
	return runs

proc/_GfxWaterMaskFrame(client/C)
	var/atom/anchor = GfxViewAnchor(C)
	var/turf/center = anchor ? get_turf(anchor) : null
	if(!center) return null
	var/list/dims = GfxCameraViewTiles(C)
	return list(center, max(dims[1], C.gfx_screen_cover_w), max(dims[2], C.gfx_screen_cover_h))

proc/_GfxWaterMaskKeyFor(turf/center, view_w, view_h)
	return "[center.z]-[floor((center.x - 1) / GFX_WATER_MASK_BUCKET)]-[floor((center.y - 1) / GFX_WATER_MASK_BUCKET)]-[view_w]x[view_h]"

proc/GfxWaterMaskSettled(client/C)
	if(!C || !GfxReflectionEnabled(C)) return 1
	_GfxWaterFlush()
	var/list/F = _GfxWaterMaskFrame(C)
	if(!F) return 1
	return C.gfx_water_mask_key == _GfxWaterMaskKeyFor(F[1], F[2], F[3])


//white runs over water near the view, rebuilt on 4-tile movement buckets
proc/GfxUpdateWaterMask(client/C)
	if(!C) return
	_GfxWaterFlush()
	if(!GfxReflectionEnabled(C))
		if(C.gfx_water_mask_images) GfxClearWaterMask(C)
		return
	var/list/F = _GfxWaterMaskFrame(C)
	if(!F)
		GfxClearWaterMask(C)
		return
	var/turf/center = F[1]
	var/view_w = F[2]
	var/view_h = F[3]
	var/key = _GfxWaterMaskKeyFor(center, view_w, view_h)
	if(C.gfx_water_mask_key == key)
		if(world.time >= C.gfx_water_mask_check_at)
			C.gfx_water_mask_check_at = world.time + GFX_WATER_CHUNK_TTL
			_GfxWaterRecheckBox(C)
		return
	C.gfx_water_mask_key = key
	C.gfx_water_mask_check_at = world.time + GFX_WATER_CHUNK_TTL
	var/mask_center_x = floor((center.x - 1) / GFX_WATER_MASK_BUCKET) * GFX_WATER_MASK_BUCKET + GFX_WATER_MASK_BUCKET / 2
	var/mask_center_y = floor((center.y - 1) / GFX_WATER_MASK_BUCKET) * GFX_WATER_MASK_BUCKET + GFX_WATER_MASK_BUCKET / 2
	var/half_w = round(view_w / 2) + 8
	var/half_h = round(view_h / 2) + 8
	var/x0 = max(1, mask_center_x - half_w)
	var/x1 = min(world.maxx, mask_center_x + half_w)
	var/y0 = max(1, mask_center_y - half_h)
	var/y1 = min(world.maxy, mask_center_y + half_h)
	C.gfx_water_mask_box = list(center.z, x0, y0, x1, y1)
	var/list/fresh = list()
	for(var/cy = floor((y0 - 1) / GFX_WATER_CHUNK), cy <= floor((y1 - 1) / GFX_WATER_CHUNK), cy++)
		for(var/cx = floor((x0 - 1) / GFX_WATER_CHUNK), cx <= floor((x1 - 1) / GFX_WATER_CHUNK), cx++)
			for(var/list/run in GfxWaterChunkRuns(center.z, cx, cy))
				var/turf/rs = run[1]
				if(rs.y < y0 || rs.y > y1) continue
				if(run.len >= 3)
					if(rs.x < x0 || rs.x > x1) continue
					var/image/A = image(GFX_WATER_MASK_ICON, rs, run[3])
					A.plane = WATER_MASK_PLANE
					A.layer = 1
					A.appearance_flags = RESET_ALPHA | RESET_COLOR | PIXEL_SCALE
					fresh += A
					continue
				var/sx = rs.x
				var/ex = sx + run[2] - 1
				var/cs = max(sx, x0)
				var/ce = min(ex, x1)
				if(cs > ce) continue
				var/turf/run_start = (cs == sx) ? rs : locate(cs, rs.y, center.z)
				var/run_len = ce - cs + 1
				var/S = world.icon_size
				var/image/I = image(EnvWhiteIcon(), run_start)
				I.plane = WATER_MASK_PLANE
				I.layer = 1
				I.appearance_flags = RESET_ALPHA | RESET_COLOR | PIXEL_SCALE
				var/turf/WN = locate(cs - 1, rs.y, center.z)
				var/turf/EN = locate(ce + 1, rs.y, center.z)
				var/el = (WN && (GfxWaterOpen(WN) || GfxWaterShoreState(WN))) ? 1 : 0
				var/er = (EN && (GfxWaterOpen(EN) || GfxWaterShoreState(EN))) ? 1 : 0
				var/mw = run_len * S + el + er
				if(mw != S)
					//transforms expand around the icon center; shift east so the west edge holds
					I.transform = matrix(mw / S, 0, mw / 2 - S / 2 - el, 0, 1, 0)
				fresh += I
	if(C.gfx_water_mask_images)
		for(var/image/I in C.gfx_water_mask_images)
			C.images -= I
	C.gfx_water_mask_images = fresh
	for(var/image/I in fresh)
		C.images += I

client/proc/ApplyGraphicsPreferences()
	GfxEnsureClient(src)
	FxEnsureMasters(src)
	CpmApply(src)
	FxApplyLightBlur(src)
	GfxApplyShadowPass(src)
	GfxApplyMaterialLightPass(src)
	GfxApplyReflectionPass(src)
	Hd2dApplyClient(src)
	EnvUpdateClient(src, TRUE)
	if(mob)
		mob._wx_key = null
		mob._wx_tier = 0
	_WxSyncPass()
	_EnvCloudUpdateRelays(1 - DnDarknessFrac())
	GfxCameraSync(src)
	gfx_initialized = TRUE

client/proc/InitializeGraphics()
	if(!mob) return
	GfxSettingsLoad(src)
	ApplyGraphicsPreferences()

/mob/verb/Graphics_Settings()
	set category = "Other"
	set name = "Graphics Settings"
	set hidden = 1
	if(client) client.GameUIOptionsOpen("graphics")


/mob/verb/Graphics_Diagnostics()
	set category = "Other"
	set name = "Graphics Diagnostics"
	if(!client) return
	var/turf/T = GfxGroundTurf(src)
	var/area/A = T ? T.loc : null
	var/wx = WxKindAt(T) || "clear"
	var/datum/environment_profile/P = EnvProfileForClient(client, A)
	var/list/reflection_solution = GfxFindActorReflectionTarget(src)
	var/turf/reflection_surface = reflection_solution ? reflection_solution["surface"] : null
	var/reflection_target = reflection_surface ? "[reflection_surface.x],[reflection_surface.y],[reflection_surface.z]" : "none"
	var/reflection_edge = reflection_solution ? GfxReflectionDirectionName(reflection_solution["dir"]) : "none"
	var/reflection_gap = reflection_solution ? reflection_solution["gap"] : 0
	var/highlights = 0
	for(var/atom/movable/O in _gfx_material_atoms)
		if(O.gfx_material_highlight) highlights++
	src << "<b>Graphics diagnostics</b>"
	src << "Preset: [client.prefs.graphicsQuality] | view: [client.view] | client FPS: [client.fps]"
	src << "Server CPU: [world.cpu]% | map send: [world.map_cpu]% | tick usage: [round(world.tick_usage, 0.1)] | adaptive budget: [round(GfxBudgetScale() * 100)]% | adaptive ambient: [glob.ADAPTIVE_AMBIENT ? "ON tier [GfxAdaptiveTier()]" : "off"]"
	src << "Static lights: [_light_sources.len] | dynamic light records: [_fx_lights.len] | shadow objects: [_shadow_objs.len] | shared cloud banks: [_cloud_banks.len] ([GfxCloudChunkCount()] pieces) | weather: [wx]"
	src << "Environment: [P ? P.display_name : "Neutral"] | haze particles: [client.gfx_haze_emitter && client.gfx_haze_emitter.particles ? client.gfx_haze_emitter.particles.count : 0] | material highlights: [highlights]"
	src << "Cached light FOV builds: [_light_fov_builds] | average visible cells: [_light_fov_builds ? round(_light_fov_cells / _light_fov_builds, 0.1) : 0] | actor reflections: SCRAPPED | reflection ticks: [_gfx_actor_reflection_ticks] | emissive reflections: [_gfx_emissive_reflection_objs.len] | water mask runs: [client.gfx_water_mask_images ? client.gfx_water_mask_images.len : 0]"
	src << "[LightBakeStatusText()] | water ripples: [_gfx_water_ripple_count] active / [_gfx_water_ripple_spawns] spawned"
	src << "HD-2D: light shafts [PerditionShaftsCount()] live | farblur [client.hd2d_fb_heavy ? "ON" : "off"] | embers [glob.EMBERS ? "on" : "off"]"
	//report the resolved kind, live particle count and emitter alpha
	var/amb_kind = "none"
	var/amb_alive = 0
	if(P)
		amb_kind = "[_Hd2dLocalDark(client) > 0.5 ? (P.ambient_night || "none") : (P.ambient_day || "none")] ([_Hd2dLocalDark(client) > 0.5 ? "night" : "day"] slot)"
	if(client.hd2d_ambient && client.hd2d_ambient.particles)
		var/particles/AP = client.hd2d_ambient.particles
		amb_alive = AP.count
	src << "Ambient: profile slot [amb_kind] | emitter [client.hd2d_ambient ? "attached a=[client.hd2d_ambient.alpha]" : "NOT attached"] | particle cap [amb_alive] | local darkness [round(_Hd2dLocalDark(client), 0.01)] | fireflies [_hd2d_fireflies_by_turf.len] tiles | area profile [A ? A.env_profile_id : "n/a"][client.gfx_env_preview_id ? " (PREVIEW [client.gfx_env_preview_id])" : ""]"
	src << "AMBIENT: emitter [client.hd2d_ambient ? "attached a=[client.hd2d_ambient.alpha] particles=[client.hd2d_ambient.particles ? "yes" : "NULL"]" : "none"] | key [client.hd2d_ambient_key] | lightclass [client.hd2d_lightclass] | localdark [round(_Hd2dLocalDark(client), 0.01)] | fireflies [_hd2d_fireflies_by_turf.len] homes | area profile [A ? A.env_profile_id : "none"] (resolved [P ? P.id : "?"])"
	src << "Watchdog: [_gfx_watchdog_sequence > 0 ? "ACTIVE" : "waiting for first sample"] | samples written: [_gfx_watchdog_sequence] | file: graphics_watchdog.log | profiler: [_gfx_profile_on ? "ON" : "off"] | profile dumps: [_gfx_profile_dumps]"
	src << "Standing surface: water [GfxIsWaterSurface(T) ? "YES" : "no"] | reflection edge: [reflection_edge] | target: [reflection_target] | gap: [round(reflection_gap)]px | actor strength [round(GfxActorReflectionStrength(src, reflection_surface, reflection_gap), 0.01)] | actor eligible [reflection_surface ? "YES" : "no"]"

var/_gfx_adaptive_boot = _GfxAdaptiveBoot()

proc/_GfxAdaptiveBoot()
	spawn(120)
		_GfxAdaptiveLoop()
	return 1

proc/_GfxAdaptiveLoop()
	set waitfor = 0
	set background = 1
	while(1)
		if(glob && glob.GRAPHICS_ADAPTIVE)
			if(world.tick_usage >= 92)
				glob.GRAPHICS_BUDGET_SCALE = max(glob.GRAPHICS_MIN_BUDGET, glob.GRAPHICS_BUDGET_SCALE - 0.08)
			else if(world.tick_usage <= 65)
				glob.GRAPHICS_BUDGET_SCALE = min(1, glob.GRAPHICS_BUDGET_SCALE + 0.025)
		sleep(20)

//globalTracker edits don't propagate - edit knobs, then run this to rebuild every client
/mob/Admin2/verb/Graphics_Reapply()
	set category = "Admin"
	set name = "Graphics Reapply"
	var/n = 0
	for(var/client/C)
		C.ApplyGraphicsPreferences()
		n++
	src << "Graphics pipeline reapplied for [n] client[n == 1 ? "" : "s"]."
	Log("Admin", "[ExtractInfo(src)] reapplied the graphics pipeline.")

/mob/Admin2/verb/World_Bloom_Toggle()
	set category = "Admin"
	set name = "World Bloom Toggle"
	glob.WORLD_BLOOM = !glob.WORLD_BLOOM
	for(var/client/C)
		CpmApply(C)
	src << "World bloom: [glob.WORLD_BLOOM ? "ON (night-gated)" : "OFF"]."
	Log("Admin", "[ExtractInfo(src)] set world bloom to [glob.WORLD_BLOOM].")

/mob/Admin2/verb/Graphics_Adaptive_Toggle()
	set category = "Admin"
	set name = "Graphics Adaptive Toggle"
	glob.GRAPHICS_ADAPTIVE = !glob.GRAPHICS_ADAPTIVE
	if(!glob.GRAPHICS_ADAPTIVE) glob.GRAPHICS_BUDGET_SCALE = 1
	src << "Adaptive graphics budget: [glob.GRAPHICS_ADAPTIVE ? "ON" : "OFF"]."
	Log("Admin", "[ExtractInfo(src)] set adaptive graphics to [glob.GRAPHICS_ADAPTIVE].")

proc/GfxReleaseAtom(atom/movable/A)
	if(!A) return
	GfxClearMaterialVisuals(A)
	GfxMaterialBucketUnregister(A)
	_gfx_material_atoms -= A
	SurfaceScreenGlowClear(A)
	if(isobj(A))
		var/obj/O = A
		LightPropDetach(O)
		FxEmissiveDetach(O)
	var/list/holders = A.vis_locs
	if(holders && holders.len)
		holders = holders.Copy()
		for(var/turf/t in holders)
			t.vis_contents -= A
		for(var/atom/movable/h in holders)
			h.vis_contents -= A
	A.loc = null

proc/GfxReleaseImage(image/I)
	if(!I) return
	GfxBcRelease(I)

proc/GfxAdaptiveTier()
	if(!glob || !glob.ADAPTIVE_AMBIENT) return 0
	var/n = 0
	for(var/client/C) n++
	if(n >= glob.ADAPTIVE_AMBIENT_T2) return 2
	if(n >= glob.ADAPTIVE_AMBIENT_T1) return 1
	return 0

/mob/Admin2/verb/Adaptive_Ambient_Toggle()
	set category = "Admin"
	set name = "Adaptive Ambient Toggle"
	glob.ADAPTIVE_AMBIENT = !glob.ADAPTIVE_AMBIENT
	src << "Adaptive ambient: [glob.ADAPTIVE_AMBIENT ? "ON (tier 1 at [glob.ADAPTIVE_AMBIENT_T1] players, tier 2 at [glob.ADAPTIVE_AMBIENT_T2])" : "OFF"] - current tier [GfxAdaptiveTier()]."
	Log("Admin", "[ExtractInfo(src)] set adaptive ambient to [glob.ADAPTIVE_AMBIENT].")


//crash-forensics heartbeat log

#define GFX_WATCHDOG_FILE "graphics_watchdog.log"
var/_gfx_watchdog_sequence = 0
var/_gfx_watchdog_boot = _GfxWatchdogBoot()

proc/GfxWatchdogSnapshot(reason = "HEARTBEAT")
	var/client_count = 0
	var/client_image_count = 0
	var/client_screen_count = 0
	var/reflection_count = islist(_gfx_emissive_reflection_objs) ? _gfx_emissive_reflection_objs.len : 0 //just the emissive glints
	var/reflection_filter_count = 0 //the relay carries the wave, nothing per-image
	for(var/client/C)
		client_count++
		if(islist(C.images)) client_image_count += C.images.len
		if(islist(C.screen)) client_screen_count += C.screen.len
	var/stamp = time2text(world.realtime, "YYYY-MM-DD hh:mm:ss")
	var/player_count = islist(players) ? players.len : 0
	var/player_mob_count = 0
	for(var/mob/Players/PM in world)
		player_mob_count++
	var/skill_obj_count = 0
	for(var/obj/Skills/SK in world)
		skill_obj_count++
	var/line = "[stamp] seq=[++_gfx_watchdog_sequence] event=[reason] wt=[world.time] cpu=[world.cpu] tick=[round(world.tick_usage,0.1)] budget=[round(GfxBudgetScale()*100)] clients=[client_count] players=[player_count] pmobs=[player_mob_count] skills=[skill_obj_count] images=[client_image_count] screen=[client_screen_count] actor_ref=[reflection_count] ref_filters=[reflection_filter_count] ref_ticks=[_gfx_actor_reflection_ticks] ripples=[_gfx_water_ripple_count]/[_gfx_water_ripple_spawns] materials=[islist(_gfx_material_atoms) ? _gfx_material_atoms.len : 0] contact=[islist(_gfx_contact_objs) ? _gfx_contact_objs.len : 0] emissive_ref=[islist(_gfx_emissive_reflection_objs) ? _gfx_emissive_reflection_objs.len : 0] lights=[islist(_light_sources) ? _light_sources.len : 0] shadows=[islist(_shadow_objs) ? _shadow_objs.len : 0] clouds=[islist(_cloud_banks) ? _cloud_banks.len : 0] cloud_chunks=[GfxCloudChunkCount()]"
	if(!text2file("[line]\n", GFX_WATCHDOG_FILE))
		world.log << "GFX WATCHDOG: failed to append [GFX_WATCHDOG_FILE] ([reason])."

proc/_GfxWatchdogBoot()
	spawn(150)
		GfxWatchdogSnapshot("BOOT")
		world.log << "GFX WATCHDOG: active; writing [GFX_WATCHDOG_FILE]."
		_GfxProfileTick()
		_GfxSpikeLoop()
		_GfxWatchdogLoop()
	return 1

proc/_GfxWatchdogLoop()
	set waitfor = 0
	set background = 1
	while(1)
		sleep(200)
		GfxWatchdogSnapshot("HEARTBEAT")

proc/_GfxSpikeLoop()
	set waitfor = 0
	set background = 1
	var/last = world.timeofday
	while(1)
		sleep(1)
		var/now = world.timeofday
		var/drift = now - last
		last = now
		if(drift < 0) continue
		if(drift > 4)
			GfxWatchdogSnapshot("SPIKE_[drift]")
			GfxProfileDump("SPIKE_[drift]", drift)
		else
			_GfxProfileTick()

client/New()
	. = ..()
	GfxWatchdogSnapshot("CLIENT_NEW")

client/Del()
	GfxWatchdogSnapshot("CLIENT_DEL")
	GfxClearWaterMask(src)
	. = ..()

world/Del()
	GfxWatchdogSnapshot("WORLD_DEL")
	. = ..()

#define GFX_PROFILE_FILE "graphics_profile.log"
#define GFX_PROFILE_RAW_FILE "graphics_profile_raw.log"
#define GFX_PROFILE_TOP 20
#define GFX_PROFILE_MAX_DUMPS 500
#define GFX_PROFILE_MAX_RAW 40
var/_gfx_profile_on = 0
var/_gfx_profile_window_wt = 0
var/_gfx_profile_last_dump_wt = -1000000
var/_gfx_profile_dumps = 0
var/_gfx_profile_raw_dumps = 0

proc/GfxProfileStart()
	if(_gfx_profile_on) return
	world.Profile(PROFILE_RESTART)
	_gfx_profile_on = 1
	_gfx_profile_window_wt = world.time
	world.log << "GFX PROFILER: active; writing [GFX_PROFILE_FILE]."

proc/GfxProfileStop()
	if(!_gfx_profile_on) return
	world.Profile(PROFILE_STOP)
	_gfx_profile_on = 0

proc/_GfxProfileTick()
	if(!glob) return
	if(!glob.AUTO_PROFILE)
		GfxProfileStop()
		return
	if(!_gfx_profile_on)
		GfxProfileStart()
		return
	if(world.time - _gfx_profile_window_wt >= glob.PROFILE_WINDOW)
		world.Profile(PROFILE_RESTART)
		_gfx_profile_window_wt = world.time

proc/_GfxProfileTopN(list/rows, col, n)
	var/list/out = list()
	for(var/list/r in rows)
		var/v = r[col]
		if(!isnum(v) || v <= 0) continue
		if(out.len >= n)
			var/list/tail = out[out.len]
			if(v <= tail[col]) continue
		var/pos = out.len + 1
		while(pos > 1)
			var/list/prev = out[pos - 1]
			if(prev[col] >= v) break
			pos--
		out.Insert(pos, list(r))
		if(out.len > n) out.Cut(n + 1)
	return out

proc/GfxProfileDump(reason, stall = 0, force = 0)
	if(!_gfx_profile_on || !glob) return
	if(_gfx_profile_dumps >= GFX_PROFILE_MAX_DUMPS) return
	var/big = stall >= glob.PROFILE_JSON_MIN
	if(!force && !big && world.time - _gfx_profile_last_dump_wt < glob.PROFILE_DUMP_GAP) return
	var/window = (world.time - _gfx_profile_window_wt) / 10
	var/list/P = world.Profile(PROFILE_REFRESH)
	if(!islist(P) || P.len < 12)
		world.Profile(PROFILE_RESTART)
		_gfx_profile_window_wt = world.time
		return
	var/list/rows = list()
	for(var/i = 7, i + 5 <= P.len, i += 6)
		rows += list(list(P[i], P[i + 1], P[i + 2], P[i + 3], P[i + 4], P[i + 5]))
	var/client_count = 0
	for(var/client/C) client_count++
	var/player_count = islist(players) ? players.len : 0
	var/stamp = time2text(world.realtime, "YYYY-MM-DD hh:mm:ss")
	var/head = "[stamp] seq=[_gfx_watchdog_sequence] event=[reason] wt=[world.time] stall=[stall / 10]s window=[round(window, 0.1)]s rows=[rows.len] clients=[client_count] players=[player_count]"
	var/out = "[head]\n"
	var/rank = 0
	for(var/list/r in _GfxProfileTopN(rows, 5, GFX_PROFILE_TOP))
		out += " over [++rank] [r[1]] self=[r[2]] total=[r[3]] real=[r[4]] over=[r[5]] calls=[r[6]]\n"
	rank = 0
	for(var/list/r in _GfxProfileTopN(rows, 2, GFX_PROFILE_TOP))
		out += " self [++rank] [r[1]] self=[r[2]] total=[r[3]] real=[r[4]] over=[r[5]] calls=[r[6]]\n"
	if(!text2file(out, GFX_PROFILE_FILE))
		world.log << "GFX PROFILER: failed to append [GFX_PROFILE_FILE] ([reason])."
	_gfx_profile_dumps++
	_gfx_profile_last_dump_wt = world.time
	if(big && _gfx_profile_raw_dumps < GFX_PROFILE_MAX_RAW)
		var/json = world.Profile(PROFILE_REFRESH, "json")
		if(istext(json) && length(json))
			text2file("[head]\n[json]\n", GFX_PROFILE_RAW_FILE)
			_gfx_profile_raw_dumps++
	world.Profile(PROFILE_RESTART)
	_gfx_profile_window_wt = world.time

/mob/Admin2/verb/Auto_Profile_Toggle()
	set category = "Admin"
	set name = "Auto Profile Toggle"
	glob.AUTO_PROFILE = !glob.AUTO_PROFILE
	_GfxProfileTick()
	src << "Auto profiler: [glob.AUTO_PROFILE ? "ON" : "OFF"] (dumps this boot: [_gfx_profile_dumps])."
	Log("Admin", "[ExtractInfo(src)] set auto profiling to [glob.AUTO_PROFILE].")

/mob/Admin2/verb/Profile_Dump_Now()
	set category = "Admin"
	set name = "Profile Dump Now"
	if(!_gfx_profile_on)
		src << "Auto profiler is off."
		return
	GfxProfileDump("MANUAL", 0, 1)
	src << "Profile window written to [GFX_PROFILE_FILE] (dump #[_gfx_profile_dumps])."
	Log("Admin", "[ExtractInfo(src)] dumped the profiler window.")

#define GFX_SENDMAPS_FILE "graphics_sendmaps.log"
var/_gfx_sendmaps_dumps = 0

/mob/Admin2/verb/Sendmaps_Profile_Start()
	set category = "Admin"
	set name = "Sendmaps Profile Start"
	world.Profile(PROFILE_RESTART, "sendmaps", null)
	src << "Sendmaps profiler started; run the scenario, then Sendmaps Dump Now."
	Log("Admin", "[ExtractInfo(src)] started the sendmaps profiler.")

/mob/Admin2/verb/Sendmaps_Dump_Now()
	set category = "Admin"
	set name = "Sendmaps Dump Now"
	var/j = world.Profile(PROFILE_REFRESH, "sendmaps", "json")
	if(!j)
		src << "The sendmaps profiler returned nothing; start it first and run a scenario with clients connected."
		return
	var/n = 0
	for(var/client/C) n++
	var/stamp = time2text(world.realtime, "YYYY-MM-DD hh:mm:ss")
	text2file("[stamp] seq=[++_gfx_sendmaps_dumps] wt=[world.time] cpu=[world.cpu] clients=[n]\n[j]\n", GFX_SENDMAPS_FILE)
	src << "Sendmaps profile written to [GFX_SENDMAPS_FILE] (dump #[_gfx_sendmaps_dumps])."
	Log("Admin", "[ExtractInfo(src)] dumped the sendmaps profile.")

/mob/Admin2/verb/Sendmaps_Profile_Stop()
	set category = "Admin"
	set name = "Sendmaps Profile Stop"
	world.Profile(PROFILE_STOP, "sendmaps", null)
	src << "Sendmaps profiler stopped."
	Log("Admin", "[ExtractInfo(src)] stopped the sendmaps profiler.")

#undef GFX_SENDMAPS_FILE
#undef GFX_PROFILE_FILE
#undef GFX_PROFILE_RAW_FILE
#undef GFX_PROFILE_TOP
#undef GFX_PROFILE_MAX_DUMPS
#undef GFX_PROFILE_MAX_RAW

#undef GFX_WATCHDOG_FILE
