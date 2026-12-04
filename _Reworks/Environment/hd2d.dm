// structure sun shadows, light shafts, fire embers, vignette, farblur, bloom, color grading

#define FARBLUR_PLANE 3

globalTracker
	var/tmp
		WALLSHADOW_MAX_ROWS = 4
		LIGHT_SHAFTS = TRUE //god rays, angle follows the sun; gated by the camera area's sees_sky
		MOON_SHAFTS = TRUE //full-moon nights only (MoonEventK gates the alpha)
		ATMOS_DENSITY = 1
		EMBERS = TRUE //drifting motes off placed fire lights, colored by the flame
		EMBER_RATE = 1.0
		FARBLUR = TRUE //world switch; the per-player pref defaults OFF (opt-in)
		VIGNETTE = TRUE
		TILTSHIFT_LEVEL = "standard"
		BOKEH_SIZE = 1.5
		BOKEH_OFFSET = 4
		BOKEH_ALPHA = 118
		BOKEH_THRESHOLD = 0.65
		BOKEH_GAIN = 1.5
		BOKEH_BLUR = 3.5
		list/TILT_LEVELS = list(\
			"subtle" = list("size" = list(0.45, 0.6, 0.75), "top" = list(0.40, 0.30, 0.20), "vista" = list(0.52, 0.42, 0.34), "bottom" = list(0.36, 0.27, 0.18), "bokeh" = 0.6), \
			"standard" = list("size" = list(0.6, 0.8, 1), "top" = list(0.50, 0.26, 0), "vista" = list(0.60, 0.42, 0), "bottom" = list(0.53, 0.41, 0.30), "bokeh" = 0.85), \
			"strong" = list("size" = list(1.2, 1.6, 1.9), "top" = list(0.54, 0.44, 0.36), "vista" = list(0.62, 0.53, 0.46), "bottom" = list(0.52, 0.43, 0.35), "bokeh" = 1))
		AMBIENT_FX = TRUE //zone ambience: fireflies/leaves/motes/ash/dust/bubbles per env profile
		AMBIENT_DENSITY = 1 //global multiplier on ambient particle counts
		FIREFLY_SEED_MOD = 11 //1 in N open tiles hosts fireflies in firefly zones; higher = sparser
		FIREFLY_ALPHA = 235
		RIM_LIGHT = TRUE //lit edge on actors near placed lights, colored by the flame
		RIM_ALPHA = 110
		RIM_RANGE = 7 //tiles a light can rim from
		//no aerial haze here - screen-space haze paints over LoS blackness. don't re-add it.
		WORLD_BLOOM = TRUE //whole-scene bloom so placed fires blossom - skill-FX bloom never touches them
		WORLD_BLOOM_THRESHOLD = 205 //high: only genuinely bright pixels
		//night-gated (dark > 0.35): daylight sand crosses ANY workable threshold and halos
		COLOR_GRADE = TRUE //HD-2D grade on the world plane; the HUD (plane 100) stays clean
		GRADE_GAIN = 1.22 //contrast gain
		GRADE_BLACK = 0.03 //black floor subtracted after gain
		GRADE_WARM = 0.1 //R-over-B tilt
		GRADE_DAY_SOFTEN = 0.65 //day pulls gain+warm toward neutral; 0 = full grade all day, 1 = neutral at noon
		GRADE_CONST_SCALE = 1 //FILTER const row is NORMALIZED - 255 here blacks out the world; x255 belongs to icon MapColors


var/icon/_hd2d_ember_icon = BAKED_HD2D_EMBER
var/icon/_hd2d_leaf_icon = BAKED_HD2D_LEAF
var/icon/_hd2d_bubble_icon = BAKED_HD2D_BUBBLE

//per-turf cache: 0 = not a front edge, N = stacked rows. ver gates staleness
turf/var/tmp/_hd2d_wall = 0
turf/var/tmp/_hd2d_wall_ver = 0
var/_hd2d_cache_ver = 1
#define HD2D_CHUNK 16

var/_hd2d_grade_bucket = -1 //clock bucket; a change rebuilds the world-plane filters

//front edge = full-occluder turf whose south neighbor is open; rows counted north
proc/Hd2dWallRows(turf/T)
	if(!T) return 0
	if(T._hd2d_wall_ver == _hd2d_cache_ver) return T._hd2d_wall
	var/baked = LightBakeWallRows(T)
	if(baked >= 0)
		T._hd2d_wall = baked
		T._hd2d_wall_ver = _hd2d_cache_ver
		return baked
	. = 0
	if(isturf(T) && !istype(T, /turf/swapmap_border) && SurfaceOcclusion(T) == OCCLUDE_FULL && !Hd2dWallTop(T))
		var/turf/S = T.y > 1 ? locate(T.x, T.y - 1, T.z) : null
		if(S && SurfaceOcclusion(S) != OCCLUDE_FULL)
			. = 1
			var/turf/N = locate(T.x, T.y + 1, T.z)
			while(. < glob.WALLSHADOW_MAX_ROWS && N && SurfaceOcclusion(N) == OCCLUDE_FULL && !Hd2dWallTop(N))
				.++
				N = T.y + . <= world.maxy ? locate(T.x, T.y + ., T.z) : null
	T._hd2d_wall = .
	T._hd2d_wall_ver = _hd2d_cache_ver

//turf edits go stale a whole column at a time; AO invalidation calls this
proc/Hd2dInvalidateColumn(turf/T)
	if(!T) return
	for(var/i = 0, i <= 4, i++)
		var/turf/S = T.y - i >= 1 ? locate(T.x, T.y - i, T.z) : null
		if(S) S._hd2d_wall_ver = 0
	for(var/j = 1, j <= 4, j++)
		var/turf/N = T.y + j <= world.maxy ? locate(T.x, T.y + j, T.z) : null
		if(N) N._hd2d_wall_ver = 0
	LightBakeWallColumnChanged(T)

var/list/_hd2d_seed_chunks = list()
var/list/_hd2d_seed_chunks_at = list()

proc/Hd2dSeedChunkInvalidate(turf/T)
	if(!T) return
	_hd2d_seed_chunks -= "[T.z]:[floor((T.x - 1) / HD2D_CHUNK)]:[floor((T.y - 1) / HD2D_CHUNK)]"
	Hd2dFogChunkInvalidate(T)
	_hd2d_atmos_seed_serial++
	Hd2dFgInvalidateTurf(T)

proc/Hd2dSeedChunk(z, cx, cy)
	var/ckey = "[z]:[cx]:[cy]"
	var/list/flies = _hd2d_seed_chunks[ckey]
	if(flies && world.time - _hd2d_seed_chunks_at[ckey] < 600) return flies
	flies = list()
	var/fmod = max(2, glob.FIREFLY_SEED_MOD)
	var/x0 = cx * HD2D_CHUNK + 1
	var/y0 = cy * HD2D_CHUNK + 1
	var/x1 = min(world.maxx, x0 + HD2D_CHUNK - 1)
	var/y1 = min(world.maxy, y0 + HD2D_CHUNK - 1)
	for(var/ty = y0, ty <= y1, ty++)
		for(var/tx = x0, tx <= x1, tx++)
			var/turf/T = locate(tx, ty, z)
			if(!T) continue
			if(!T.density && !((tx * 89 + ty * 41 + z * 23) % fmod)) //open ground and water both host; walls do not
				flies += T
	_hd2d_seed_chunks[ckey] = flies
	_hd2d_seed_chunks_at[ckey] = world.time
	return flies

//non-star capture: plane 0 draws normally AND exports, so the world stays clickable
//(a starred capture killed right-click on every world atom); HUD lives on HUD_PLANE, never blurred

/obj/hd2d_farblur_relay
	plane = FARBLUR_PLANE
	screen_loc = "SOUTHWEST"
	mouse_opacity = 0
	render_source = "hd2dworld"

//top-only gradient: opaque cap, smoothstep to clear by fade_end of the screen height
var/list/_hd2d_farblur_masks = list()

proc/_Hd2dFarblurMask(wpx, hpx, fade_end, bottom_end = 0)
	var/mkey = "[wpx]x[hpx]-[fade_end]-[bottom_end]"
	var/res = _hd2d_farblur_masks[mkey]
	if(res) return res
	var/list/P = list("N\t0\t[wpx]\t[hpx]")
	var/full = round(hpx * 0.06)
	var/fade = max(1, round(hpx * fade_end) - full)
	var/bfull = round(hpx * 0.03)
	var/bfade = max(1, round(hpx * bottom_end) - bfull)
	for(var/ry = 1, ry <= hpx, ry++)
		var/from_top = hpx - ry
		var/ma = 0
		if(fade_end > 0)
			ma = 255
			if(from_top > full)
				var/u = (from_top - full) / fade
				ma = u >= 1 ? 0 : round(255 * (1 - u * u * (3 - 2 * u)))
		if(bottom_end > 0)
			var/from_bot = ry - 1
			var/mb = 255
			if(from_bot > bfull)
				var/v = (from_bot - bfull) / bfade
				mb = v >= 1 ? 0 : round(255 * (1 - v * v * (3 - 2 * v)))
			ma = max(ma, mb)
		if(ma <= 0) continue
		P += "D\t0\t[rgb(255, 255, 255, ma)]\t1\t[ry]\t[wpx]\t[ry]"
	res = IconNativeWriteIcon(P, 0)
	if(res) _hd2d_farblur_masks[mkey] = res
	return res

client/var/tmp
	hd2d_tilt_level
	list/hd2d_lens_under
	hd2d_lens_bokeh = -1
	hd2d_lens_vista = 0
	obj/hd2d_bokeh_relay/hd2d_fb_bokeh

/obj/hd2d_bokeh_relay
	plane = FARBLUR_PLANE
	layer = 4
	screen_loc = "SOUTHWEST"
	mouse_opacity = 0
	blend_mode = BLEND_ADD
	render_source = "*perditionoverbright"

proc/Hd2dTiltLevel(client/C)
	if(!glob) return "off"
	var/lv = (C && C.hd2d_tilt_level) ? C.hd2d_tilt_level : glob.TILTSHIFT_LEVEL
	if(!islist(glob.TILT_LEVELS) || !(lv in glob.TILT_LEVELS)) return "off"
	return lv

proc/Hd2dLensRank(client/C)
	switch(Hd2dTiltLevel(C))
		if("subtle") return 1
		if("standard") return 2
		if("strong") return 3
	return 0

proc/_Hd2dLensUnder(client/C)
	var/list/fl = list()
	if(!C || !islist(C.hd2d_lens_under)) return fl
	for(var/i = C.hd2d_lens_under.len, i >= 1, i--)
		var/rs = C.hd2d_lens_under[i]
		if(istext(rs) && length(rs)) fl += filter(type = "layer", render_source = rs, flags = FILTER_UNDERLAY)
	return fl

proc/Hd2dLensWorldOwner(client/C, obj/client_plane_master/owner)
	for(var/obj/client_plane_master/M in C.screen)
		if(M != owner && M.render_target == "hd2dworld") M.render_target = null
	if(owner) owner.render_target = "hd2dworld"

proc/Hd2dLensApply(client/C, vw, vh)
	if(!C) return
	if(!C.client_plane_master) CpmApply(C)
	Hd2dLensWorldOwner(C, C.client_plane_master)
	if(!C.hd2d_fb_soft)
		C.hd2d_fb_soft = new
		C.screen += C.hd2d_fb_soft
	if(!C.hd2d_fb_mild)
		C.hd2d_fb_mild = new
		C.screen += C.hd2d_fb_mild
	if(!C.hd2d_fb_heavy)
		C.hd2d_fb_heavy = new
		C.screen += C.hd2d_fb_heavy
	C.hd2d_fb_soft.layer = 1
	C.hd2d_fb_mild.layer = 2
	C.hd2d_fb_heavy.layer = 3
	C.hd2d_lens_vista = C.horizon_vista_shown ? 1 : 0
	var/list/under = Hd2dLensVistaUnder(C) + _Hd2dLensUnder(C)
	var/lv = Hd2dTiltLevel(C)
	C.hd2d_lens_bokeh = GfxBloomEnabled(C) ? 1 : 0
	var/list/T = (lv && islist(glob.TILT_LEVELS)) ? glob.TILT_LEVELS[lv] : null
	if(!islist(T)) return
	var/list/sizes = T["size"]
	var/list/tops = (C.hd2d_lens_vista && islist(T["vista"])) ? T["vista"] : T["top"]
	var/list/bots = T["bottom"]
	var/list/tiers = list(C.hd2d_fb_soft, C.hd2d_fb_mild, C.hd2d_fb_heavy)
	for(var/i = 1, i <= 3, i++)
		var/obj/R = tiers[i]
		var/list/fl = list()
		fl += under
		fl += filter(type = "blur", size = sizes[i])
		fl += filter(type = "alpha", icon = _Hd2dFarblurMask(vw, vh, tops[i], bots[i]))
		R.filters = fl
	if(C.hd2d_lens_bokeh && T["bokeh"] > 0)
		if(!C.hd2d_fb_bokeh)
			C.hd2d_fb_bokeh = new
			C.screen += C.hd2d_fb_bokeh
		var/t = glob.BOKEH_THRESHOLD
		var/g = glob.BOKEH_GAIN
		C.hd2d_fb_bokeh.filters = list(\
			filter(type = "color", color = list(g, 0, 0, 0, 0, g, 0, 0, 0, 0, g, 0, 0, 0, 0, 1, -t * g, -t * g, -t * g, 0)), \
			filter(type = "bloom", threshold = rgb(2, 2, 2), size = glob.BOKEH_SIZE, offset = glob.BOKEH_OFFSET, alpha = round(clamp(glob.BOKEH_ALPHA * T["bokeh"], 0, 255))), \
			filter(type = "blur", size = glob.BOKEH_BLUR), \
			filter(type = "alpha", icon = _Hd2dFarblurMask(vw, vh, tops[3] > 0 ? tops[3] : tops[2], bots[3])))
		C.hd2d_fb_bokeh.transform = C.WorldMagMatrix()
	else
		Hd2dLensBokehDrop(C)

proc/Hd2dLensBokehDrop(client/C)
	if(!C || !C.hd2d_fb_bokeh) return
	C.screen -= C.hd2d_fb_bokeh
	C.hd2d_fb_bokeh = null

proc/Hd2dLensRefresh(client/C)
	if(!C || !C.hd2d_fb_heavy) return
	if(C.hd2d_lens_bokeh != (GfxBloomEnabled(C) ? 1 : 0) || C.hd2d_lens_vista != (C.horizon_vista_shown ? 1 : 0) || !C.client_plane_master || C.client_plane_master.render_target != "hd2dworld")
		var/list/vd = GfxCameraViewTiles(C)
		Hd2dLensApply(C, max(1, vd[1]) * world.icon_size, max(1, vd[2]) * world.icon_size)


//canopy blur + parallax are dead ends here; the own-plane -> starred master -> relay chain makes content vanish

//corner darkening: black radial, normal blend, above every world plane, below the HUD
/obj/screen/hd2d_vignette
	plane = VIGNETTE_PLANE
	screen_loc = "1,1" //big-icon anchor rule (see the shaft canvas)
	mouse_opacity = 0
	alpha = 0 //ClientTick owns strength - night breathes darker


client
	var/tmp
		obj/hd2d_farblur_relay/hd2d_fb_soft
		obj/hd2d_farblur_relay/hd2d_fb_mild
		obj/hd2d_farblur_relay/hd2d_fb_heavy
		obj/screen/hd2d_vignette/hd2d_vignette
		obj/screen/hd2d_ambient/hd2d_ambient
		hd2d_firefly_key
		list/hd2d_firefly_marks
		hd2d_ambient_key
		hd2d_lightclass //sky/cave/bright - a change means indoor/outdoor crossing: CpmApply cut
		hd2d_bloom_t = 0
		hd2d_indoor_seen = 0 
		hd2d_sky_seen = 0 
		hd2d_scan_key

proc/Hd2dShaftEnabled(client/C)
	return glob && glob.LIGHT_SHAFTS && C && C.prefs && C.prefs.lightShafts && GfxQualityRank(C) >= GFX_QUALITY_MEDIUM

var/_hd2d_atmos_seed_serial = 1
client/var/tmp/hd2d_particle_density = 1

proc/Hd2dParticleDensity(client/C)
	return C ? clamp(C.hd2d_particle_density, 0, 1.5) : 1

proc/Hd2dSharedDensity()
	return glob ? clamp(glob.ATMOS_DENSITY, 0, 1.5) : 1

proc/Hd2dFarblurEnabled(client/C)
	if(!glob || !glob.FARBLUR || !C || !C.prefs || !C.prefs.farFieldBlur || GfxQualityRank(C) < GFX_QUALITY_HIGH) return FALSE
	return Hd2dTiltLevel(C) != "off"

proc/Hd2dVignetteEnabled(client/C)
	return glob && glob.VIGNETTE && C && C.prefs && C.prefs.vignette && GfxQualityRank(C) >= GFX_QUALITY_MEDIUM

//color-matrix grade from the gain/black/warm knobs
//input-major rows; const row NORMALIZED (0..1) - GRADE_BLACK 0.03 = a ~9-level floor
//taste knob = GRADE_BLACK, never GRADE_CONST_SCALE
//the clock darkens only sky zones; interiors get the day treatment, caves are always night
proc/_Hd2dLocalDark(client/C)
	var/atom/anchor = C ? GfxViewAnchor(C) : null
	var/turf/T = anchor ? get_turf(anchor) : null
	var/area/A = T ? T.loc : null
	if(!A) return DnDarknessFrac()
	if(A.sees_sky) return DnAreaDark(A)
	if(A.dark_cave) return 1
	if(A.dn_indoor) return DnDarknessFrac() * (glob ? glob.INDOOR_DIM : 0.6)
	return 0

var/datum/perdition_grade_hook

//per-zone grade: the camera's profile overrides the global knobs (null = global)
proc/_Hd2dGradeMatrix(client/C)
	var/gain = glob.GRADE_GAIN
	var/black = glob.GRADE_BLACK
	var/warm = glob.GRADE_WARM
	if(C && C.mob)
		var/atom/anchor = GfxViewAnchor(C) 
		var/turf/T = anchor ? get_turf(anchor) : null
		var/datum/environment_profile/P = EnvProfileForClient(C, T ? T.loc : null)
		if(P)
			if(!isnull(P.grade_gain)) gain = P.grade_gain
			if(!isnull(P.grade_black)) black = P.grade_black
			if(!isnull(P.grade_warm)) warm = P.grade_warm
	//night = full zone grade; day lerps gain+warm toward neutral. local darkness, bucketed 1/8ths
	var/dayness = round((1 - _Hd2dLocalDark(C)) * 8) / 8
	var/list/M = Hd2dSplitGradeMatrix(gain, black, warm, dayness)
	return perdition_grade_hook ? call(perdition_grade_hook, "Over")(C, M) : M

proc/Hd2dGradeFilter(client/C)
	return filter(name = "hd2dgrade", type = "color", color = _Hd2dGradeMatrix(C))


proc/_Hd2dScanIndoor(client/C)
	if(!C) return
	var/atom/anchor = GfxViewAnchor(C)
	var/turf/T = anchor ? get_turf(anchor) : null
	var/list/vt = GfxCameraViewTiles(C)
	var/hw = round(vt[1] / 2) + 1
	var/hh = round(vt[2] / 2) + 1
	var/key = T ? "[ref(T)]-[hw]x[hh]" : null
	if(key && key == C.hd2d_scan_key) return 
	C.hd2d_scan_key = key
	var/prev = C.hd2d_indoor_seen
	var/prevsky = C.hd2d_sky_seen
	C.hd2d_indoor_seen = 0
	C.hd2d_sky_seen = 0
	if(!T) return
	var/area/A = T.loc
	if(A && A.dn_indoor) return 
	var/cave = A && A.dark_cave ? 1 : 0
	var/turf/lo = locate(max(1, T.x - hw - 3), max(1, T.y - hh - 3), T.z)
	var/turf/hi = locate(min(world.maxx, T.x + hw + 3), min(world.maxy, T.y + hh + 3), T.z)
	var/outer = 0
	var/outersky = 0
	for(var/turf/V in block(lo, hi))
		var/area/VA = V.loc
		if(!VA) continue
		var/inner = abs(V.x - T.x) <= hw && abs(V.y - T.y) <= hh
		if(cave && VA.sees_sky)
			if(inner)
				C.hd2d_sky_seen = 1
			else
				outersky = 1
		if(VA.dn_indoor)
			if(inner)
				C.hd2d_indoor_seen = 1
			else
				outer = 1
		if(C.hd2d_indoor_seen && (!cave || C.hd2d_sky_seen)) return
	if(!C.hd2d_indoor_seen && outer) C.hd2d_indoor_seen = prev
	if(cave && !C.hd2d_sky_seen && outersky) C.hd2d_sky_seen = prevsky

proc/WorldBloomThreshold(client/C)
	var/atom/anchor = C ? GfxViewAnchor(C) : null
	var/turf/T = anchor ? get_turf(anchor) : null
	var/area/A = T ? T.loc : null
	var/sky = (glob && glob.DAY_NIGHT) ? DnColorNow() : "#ffffff"
	var/amb = PerditionSkyBloomAmbient(C, A, sky)
	if(A && !DnAreaManaged(A)) amb = "#ffffff"
	var/list/sk = _FxRGB(amb)
	if(!sk) sk = list(255, 255, 255)
	var/cr = sk[1]
	var/cg = sk[2]
	var/cb = sk[3]
	. = max(cr, max(cg, cb))
	if(glob.COLOR_GRADE && GfxQualityRank(C) >= GFX_QUALITY_MEDIUM) 
		var/list/M = _Hd2dGradeMatrix(C)
		. = max(cr * M[1] + cg * M[5] + cb * M[9] + 255 * M[17],\
		    max(cr * M[2] + cg * M[6] + cb * M[10] + 255 * M[18],\
		        cr * M[3] + cg * M[7] + cb * M[11] + 255 * M[19]))
	. = round(.) + 10
	if(. > 250) return 0 
	return clamp(max(glob.WORLD_BLOOM_THRESHOLD, .), 96, 250)

//zone crossings glide the grade ~4s instead of snapping; falls back to a full rebuild
proc/Hd2dGradeShift(client/C, time = 40)
	if(!C) return
	if(!glob || !glob.COLOR_GRADE || GfxQualityRank(C) < GFX_QUALITY_MEDIUM)
		CpmApply(C)
		return
	var/list/M = _Hd2dGradeMatrix(C)
	var/hit = 0
	for(var/obj/plate in list(C.client_plane_master, C.fxplane_master, C.fxnb_master))
		if(!plate || !plate.filters) continue
		var/F = plate.filters["hd2dgrade"]
		if(F)
			animate(F, color = M, time = time)
			hit++
	if(!hit) CpmApply(C)

proc/Hd2dWorldBloomOn(client/C)
	return glob && glob.WORLD_BLOOM && GfxBloomEnabled(C)

proc/Hd2dBloomRefresh(client/C, gradechanged = 0)
	if(!C || !glob) return
	var/wt = 0
	if(Hd2dWorldBloomOn(C))
		_Hd2dScanIndoor(C)
		wt = WorldBloomThreshold(C)
	else
		C.hd2d_scan_key = null 
		C.hd2d_indoor_seen = 0
		C.hd2d_sky_seen = 0
	if(abs(wt - C.hd2d_bloom_t) >= 5)
		CpmApply(C) 
	else if(gradechanged && glob.COLOR_GRADE)
		Hd2dGradeShift(C, 100) 

proc/Hd2dApplyClient(client/C)
	if(!C) return
	//sized off VIEW tiles - past-the-view screen_loc shifts the whole HUD
	var/list/vdims = GfxCameraViewTiles(C)
	var/vtw = max(1, vdims[1])
	var/vth = max(1, vdims[2])
	var/vw = vtw * world.icon_size
	var/vh = vth * world.icon_size
	if(Hd2dFarblurEnabled(C) && IconNativeReady())
		Hd2dLensApply(C, vw, vh)
	else
		Hd2dLensWorldOwner(C, null)
		if(C.hd2d_fb_soft)
			C.screen -= C.hd2d_fb_soft
			C.hd2d_fb_soft = null
		if(C.hd2d_fb_mild)
			C.screen -= C.hd2d_fb_mild
			C.hd2d_fb_mild = null
		if(C.hd2d_fb_heavy)
			C.screen -= C.hd2d_fb_heavy
			C.hd2d_fb_heavy = null
		C.hd2d_lens_bokeh = -1
		Hd2dLensBokehDrop(C)
		C.hd2d_lens_vista = 0
		Hd2dLensVistaDrop(C)
	if(Hd2dVignetteEnabled(C))
		if(!C.hd2d_vignette)
			C.hd2d_vignette = new
			C.screen += C.hd2d_vignette
		C.hd2d_vignette.icon = PerditionVignetteIcon()
		var/list/vgd = _Hd2dLensDims(C.hd2d_vignette.icon)
		//non-uniform stretch to the viewport, centered by translate (anchor stays 1,1)
		C.hd2d_vignette.transform = matrix(vw / vgd[1], 0, vw / 2 - vgd[1] / 2, 0, vh / vgd[2], vh / 2 - vgd[2] / 2)
	else
		if(C.hd2d_vignette)
			C.screen -= C.hd2d_vignette
			C.hd2d_vignette = null
	Hd2dClientTick(C, 1) //snap: apply-time geometry must land instantly, never glide

//sun-facing state: shaft angle/color/strength, ~10s cadence via the daynight loop
//snap=1 runs every animate at time 0 - apply-time geometry must never glide into place
proc/Hd2dClientTick(client/C, snap = 0)
	if(!C) return
	if(C.hd2d_vignette)
		animate(C.hd2d_vignette, alpha = round(clamp(255 * PerditionVignetteStrength(C), 0, 255)), time = snap ? 0 : 100)
	if(!snap) Hd2dLensRefresh(C)

//called from the daynight loop every 10s: re-aim wall shadows on sun-bucket change, tick clients
proc/Hd2dSunTick()
	if(!glob) return
	//grade steps in 1/8 clock buckets; the bloom gate/threshold refreshes per client below
	var/gbucket = round((1 - DnDarknessFrac()) * 8) + round(MoonEventK() * 8) * 100
	var/gradechanged = gbucket != _hd2d_grade_bucket
	if(gradechanged) _hd2d_grade_bucket = gbucket
	if(glob.AMBIENT_FX && _hd2d_fireflies_by_turf.len)
		_Hd2dFireflyTick()
	for(var/mob/Players/P in players)
		if(!P.client) continue
		Hd2dClientTick(P.client) //refreshes hd2d_shaft_add before the bloom pass reads it
		Hd2dBloomRefresh(P.client, gradechanged)

//one per-client emitter, kind chosen by the camera's environment profile (day/night slots)
//glow kinds ride above the blanket additively; matter kinds sit under it and darken

//steady-state alive = spawning x lifespan - size against the proven gfx_haze emitter, not intuition
/particles/hd2d_amb_motes
	count = 60
	spawning = 0.85
	lifespan = 70
	fade = 25
	fadein = 25
	velocity = generator("box", list(-0.18, -0.3, 0), list(0.18, 0.08, 0))
	drift = generator("sphere", 0, 0.05)
	scale = generator("num", 0.9, 2.2)
	color = rgb(255, 252, 235, 195)

/particles/hd2d_amb_leaves
	count = 24
	spawning = 0.4
	lifespan = 60
	fade = 12
	fadein = 6
	velocity = generator("box", list(-0.5, -0.9, 0), list(0.7, -0.35, 0)) //falls; wind biases x at attach
	drift = generator("sphere", 0, 0.12)
	spin = generator("num", -4, 4)
	scale = generator("num", 1.6, 3.2)
	color = "#c9a94e"

/particles/hd2d_amb_ash
	count = 32
	spawning = 0.55
	lifespan = 60
	fade = 20
	fadein = 12
	velocity = generator("box", list(-0.25, 0.15, 0), list(0.25, 0.6, 0)) //rises off the heat
	drift = generator("sphere", 0, 0.1)
	spin = generator("num", -2, 2)
	scale = generator("num", 0.9, 2.1)
	color = "#96837a" //lighter than real ash: #5a5350 vanished against dark volcanic ground

/particles/hd2d_amb_dust
	count = 50
	spawning = 0.9
	lifespan = 55
	fade = 18
	fadein = 14
	velocity = generator("box", list(0.3, -0.15, 0), list(1.1, 0.15, 0)) //sideways haul; wind biases at attach
	drift = generator("sphere", 0, 0.08)
	scale = generator("num", 1, 2.4)
	color = rgb(230, 206, 158, 180)

/particles/hd2d_amb_bubbles
	count = 30
	spawning = 0.55
	lifespan = 55
	fade = 10
	fadein = 8
	velocity = generator("box", list(-0.12, 0.5, 0), list(0.12, 1.1, 0))
	drift = generator("sphere", 0, 0.12)
	scale = generator("num", 1, 2.4)
	color = rgb(225, 243, 255, 200)

/obj/screen/hd2d_ambient
	screen_loc = "CENTER"
	plane = 0
	layer = 6.52 //just OVER the blanket; glow kinds move to 6.56 + ADD at attach
	mouse_opacity = 0
	appearance_flags = PIXEL_SCALE //match the proven gfx_haze emitter exactly
	alpha = 0
	Savable = 0
	gfx_transient_visual = 1

var/list/_hd2d_amb_kinds

proc/Hd2dAmbientKinds()
	if(_hd2d_amb_kinds) return _hd2d_amb_kinds
	_hd2d_amb_kinds = list(\
		"motes" = list("path" = /particles/hd2d_amb_motes, "glow" = 0),\
		"leaves" = list("path" = /particles/hd2d_amb_leaves, "glow" = 0),\
		"ash" = list("path" = /particles/hd2d_amb_ash, "glow" = 0),\
		"dust" = list("path" = /particles/hd2d_amb_dust, "glow" = 0),\
		"bubbles" = list("path" = /particles/hd2d_amb_bubbles, "glow" = 0))
	return _hd2d_amb_kinds

//rides EnvUpdateClient (1s), self-keyed - zone/dusk/quality changes land within a second
proc/_Hd2dAmbientApply(client/C, datum/environment_profile/P, area/A)
	if(!C) return
	var/rank = GfxQualityRank(C)
	var/ldk = _Hd2dLocalDark(C)
	var/kind = null
	var/pdens = Hd2dParticleDensity(C)
	if(glob && glob.AMBIENT_FX && P && rank >= GFX_QUALITY_MEDIUM && pdens > 0)
		kind = ldk > 0.5 ? P.ambient_night : P.ambient_day
	if(kind == "fireflies") kind = null //the map-anchored firefly system owns that kind
	if(kind && !AmbientAllowed(OugiEnvTurf(C.mob, get_turf(C.mob)), kind)) kind = null
	var/cover_w = max(C.gfx_screen_cover_w, 34)
	var/cover_h = max(C.gfx_screen_cover_h, 26)
	var/wxr = round(C.gfx_env_wind_x, 0.2)
	var/key = "[kind]-[P ? P.id : null]-q[rank]-[cover_w]x[cover_h]-w[wxr]-b[round(GfxBudgetScale(), 0.1)]-d[round(ldk * 4)]-p[pdens]"
	if(C.hd2d_ambient_key == key) return
	C.hd2d_ambient_key = key
	if(!kind)
		if(C.hd2d_ambient)
			animate(C.hd2d_ambient, alpha = 0, time = 15)
			spawn(16) //let the fade finish, then stop simulating - unless a kind re-attached
				if(C && C.hd2d_ambient && C.hd2d_ambient_key == key)
					C.hd2d_ambient.particles = null
		return
	var/list/KD = Hd2dAmbientKinds()[kind]
	if(!KD) return
	if(!C.hd2d_ambient)
		C.hd2d_ambient = new
		C.screen += C.hd2d_ambient
	var/glow = KD["glow"]
	//matter kinds sit just over the blanket - fully multiplied motes vanish at night
	C.hd2d_ambient.layer = glow ? 6.56 : 6.52
	C.hd2d_ambient.blend_mode = glow ? BLEND_ADD : BLEND_DEFAULT
	var/path = KD["path"]
	var/particles/NP = new path
	NP.icon = (kind == "leaves") ? _hd2d_leaf_icon : (kind == "bubbles") ? _hd2d_bubble_icon : _hd2d_ember_icon
	var/pixel_w = max(1024, cover_w * world.icon_size)
	var/pixel_h = max(768, cover_h * world.icon_size)
	var/half_w = round(pixel_w / 2) + 96
	var/half_h = round(pixel_h / 2) + 96
	var/coverage = clamp((half_w * 2 * half_h * 2) / (1400 * 1000), 0.65, 3)
	var/pscale = rank >= GFX_QUALITY_ULTRA ? 1 : rank >= GFX_QUALITY_HIGH ? 0.8 : 0.5
	NP.width = half_w * 2
	NP.height = half_h * 2
	//uniform box on purpose: gaussian spread clumps full-screen coverage to the center
	NP.position = generator("box", list(-half_w, -half_h, -60), list(half_w, half_h, 60))
	NP.count = max(1, round(NP.count * coverage * pscale * glob.AMBIENT_DENSITY * pdens * GfxBudgetScale()))
	NP.spawning = NP.spawning * coverage * pscale * glob.AMBIENT_DENSITY * pdens
	if(kind == "leaves" || kind == "dust") //wind-following kinds
		var/wvx = C.gfx_env_wind_x * 0.25
		NP.velocity = kind == "leaves" \
			? generator("box", list(wvx - 0.5, -0.9, 0), list(wvx + 0.5, -0.35, 0)) \
			: generator("box", list(wvx + 0.2, -0.15, 0), list(wvx + 1, 0.15, 0))
	C.hd2d_ambient.particles = NP
	animate(C.hd2d_ambient, alpha = glow ? 255 : round(255 * (1 - ldk * 0.45)), time = 15)

//pooled world objs on hash-seeded home tiles - screen-space fireflies would pan with the camera

/obj/hd2d_firefly
	plane = 1
	layer = 6.56 //above both darkness paths (blanket 6.5, MR multiply 6.55) - bioluminescent
	blend_mode = BLEND_ADD
	mouse_opacity = 0
	Savable = 0
	gfx_transient_visual = 1
	var/tmp/gseed = 1
	var/tmp/tmax = -1
	var/tmp/mark = 0

var/list/_hd2d_fireflies_by_turf = list() //home turf -> list of firefly objs
var/list/_hd2d_firefly_pool = list()
var/_hd2d_firefly_epoch = 0

//a tile hosts fireflies when its zone's night slot says so and dusk has fallen
proc/_Hd2dFireflyWanted(turf/T, dk)
	if(dk < 0.35) return 0
	var/area/A = T.loc
	if(!A) return 0
	var/datum/environment_profile/P = _env_profiles[A.env_profile_id]
	return P && P.ambient_night == "fireflies" && AmbientAllowed(T, "fireflies")

//blink loop: full blink-out, hash periods; non-parallel = it owns the main track
proc/_Hd2dFireflyBlink(obj/hd2d_firefly/F, dk, onlychange = 0)
	if(!F) return
	var/amax = round(glob.FIREFLY_ALPHA * clamp((dk - 0.35) / 0.3, 0, 1))
	if(onlychange && F.tmax == amax) return
	F.tmax = amax
	F.alpha = amax
	var/per = 8 + F.gseed % 23
	var/t1 = 3 + F.gseed % max(2, round(per * 0.5))
	animate(F, alpha = 0, time = t1, loop = -1, easing = SINE_EASING)
	animate(alpha = amax, time = max(3, per - t1), easing = SINE_EASING)

//wander: slow 10s glides near home, parallel so it rides alongside the blink loop
proc/_Hd2dFireflyAim(obj/hd2d_firefly/F)
	if(!F) return
	var/sc = 0.5 + (F.gseed % 5) / 10
	var/matrix/M = matrix(sc, 0, rand(-14, 14), 0, sc, rand(-10, 12))
	animate(F, transform = M, time = 100, easing = SINE_EASING, flags = ANIMATION_PARALLEL)

proc/Hd2dFirefliesClear()
	for(var/client/C) C.hd2d_firefly_key = null
	for(var/turf/T in _hd2d_fireflies_by_turf)
		for(var/obj/hd2d_firefly/F in _hd2d_fireflies_by_turf[T])
			animate(F) //cancel loops before pooling
			F.loc = null
			if(_hd2d_firefly_pool.len < 160) _hd2d_firefly_pool += F
	_hd2d_fireflies_by_turf.Cut()

proc/_Hd2dFireflySweep()
	_hd2d_firefly_epoch++
	var/dk = DnDarknessFrac()
	for(var/mob/Players/P in players)
		var/client/C = P.client
		if(!C) continue
		var/atom/anchor = GfxViewAnchor(C)
		var/turf/center = anchor ? get_turf(anchor) : null
		if(!center) continue
		var/list/dims = GfxCameraViewTiles(C)
		var/hw = round(max(dims[1], C.gfx_screen_cover_w) / 2) + 2
		var/hh = round(max(dims[2], C.gfx_screen_cover_h) / 2) + 2
		var/fkey = "[center.x],[center.y],[center.z],[hw],[hh],[round(dk * 20)]"
		if(C.hd2d_firefly_key == fkey && C.hd2d_firefly_marks)
			for(var/obj/hd2d_firefly/MF in C.hd2d_firefly_marks)
				MF.mark = _hd2d_firefly_epoch
			continue
		var/list/marks = list()
		var/x0 = max(1, center.x - hw)
		var/x1 = min(world.maxx, center.x + hw)
		var/y0 = max(1, center.y - hh)
		var/y1 = min(world.maxy, center.y + hh)
		for(var/cy = floor((y0 - 1) / HD2D_CHUNK), cy <= floor((y1 - 1) / HD2D_CHUNK), cy++)
			for(var/cx = floor((x0 - 1) / HD2D_CHUNK), cx <= floor((x1 - 1) / HD2D_CHUNK), cx++)
				for(var/turf/T in Hd2dSeedChunk(center.z, cx, cy))
					if(T.x < x0 || T.x > x1 || T.y < y0 || T.y > y1) continue
					if(!_Hd2dFireflyWanted(T, dk)) continue
					if((T.x * 31 + T.y * 17) % 100 >= round(Hd2dSharedDensity() * 100)) continue
					var/list/fl = _hd2d_fireflies_by_turf[T]
					if(!fl)
						fl = list()
						var/n = 1 + ((T.x * 7 + T.y * 3) % 5 == 0 ? 1 : 0) //mostly singles, odd pair
						for(var/i = 1, i <= n, i++)
							var/obj/hd2d_firefly/F
							if(_hd2d_firefly_pool.len)
								F = _hd2d_firefly_pool[_hd2d_firefly_pool.len]
								_hd2d_firefly_pool.len--
							else
								F = new
							var/h1 = T.x * 19 + T.y * 11 + i * 37
							F.icon = _hd2d_ember_icon
							F.gseed = h1
							F.color = DnLerp("#d8f0a0", "#ffd890", (h1 % 3) / 2) //green-gold spread
							F.pixel_x = 12 + (h1 % 17) - 8
							F.pixel_y = 12 + ((h1 * 3) % 15) - 7
							F.transform = null
							F.tmax = -1
							F.loc = T
							_Hd2dFireflyBlink(F, dk)
							_Hd2dFireflyAim(F)
							fl += F
						_hd2d_fireflies_by_turf[T] = fl
					for(var/obj/hd2d_firefly/F in fl)
						F.mark = _hd2d_firefly_epoch
						marks += F
		C.hd2d_firefly_key = fkey
		C.hd2d_firefly_marks = marks
	var/list/drop = list()
	for(var/turf/DT in _hd2d_fireflies_by_turf)
		var/list/dfl = _hd2d_fireflies_by_turf[DT]
		var/obj/hd2d_firefly/DF = dfl.len ? dfl[1] : null
		if(!DF || DF.mark != _hd2d_firefly_epoch) drop += DT
	for(var/turf/RT in drop)
		for(var/obj/hd2d_firefly/RF in _hd2d_fireflies_by_turf[RT])
			animate(RF)
			RF.loc = null
			if(_hd2d_firefly_pool.len < 160) _hd2d_firefly_pool += RF
		_hd2d_fireflies_by_turf -= RT

//sun-tick pass: dusk/dawn ramp re-issues blinks (change-gated), every tick re-aims wander
proc/_Hd2dFireflyTick()
	var/dk = DnDarknessFrac()
	for(var/turf/T in _hd2d_fireflies_by_turf)
		for(var/obj/hd2d_firefly/F in _hd2d_fireflies_by_turf[T])
			_Hd2dFireflyBlink(F, dk, 1)
			_Hd2dFireflyAim(F)

//drop_shadow offset toward the light peeks past the silhouette on the lit side only
//(outline rings all sides and reads as a sticker); buff filter rebuilds re-add within a second

mob/var/tmp/_hd2d_rim_key

proc/_Hd2dRimSweep()
	for(var/mob/Players/P in players)
		if(!P.client) continue
		var/atom/anchor = GfxViewAnchor(P.client)
		var/turf/center = anchor ? get_turf(anchor) : null
		if(!center) continue
		for(var/mob/M in range(9, center))
			if(!M.icon) continue
			var/rimkey
			var/rx = 0
			var/ry = 0
			var/rcol
			if(glob.RIM_LIGHT && ShadowCastable(M))
				var/turf/mt = get_turf(M)
				var/best = 1000
				var/datum/lightsource/bestL
				var/turf/bestT
				for(var/datum/lightsource/L in LightsNearTurf(mt, glob.RIM_RANGE))
					var/turf/lt = LightSrcTurf(L)
					if(!lt || lt.z != mt.z) continue
					var/d = get_dist(mt, lt)
					if(d > min(L.radius, glob.RIM_RANGE) || d >= best) continue
					if(mt != lt && !LightClearLine(lt, mt)) continue //a wall between = no rim
					best = d
					bestL = L
					bestT = lt
				if(bestL)
					var/str = LightRenderStrength(bestT)
					if(str > 0.05)
						rx = clamp(bestT.x - mt.x, -1, 1) * 2
						ry = clamp(bestT.y - mt.y, -1, 1) * 2
						if(!rx && !ry) ry = -2 //standing ON the light: lit from below reads best
						var/falloff = 1 - best / max(1, min(bestL.radius, glob.RIM_RANGE))
						var/ra = round(glob.RIM_ALPHA * str * (0.35 + 0.65 * falloff))
						if(ra > 12)
							var/wcol = DnLerp(bestL.lcolor, "#ffffff", 0.3)
							rcol = rgb(text2num(copytext(wcol, 2, 4), 16), text2num(copytext(wcol, 4, 6), 16), \
								text2num(copytext(wcol, 6, 8), 16), min(ra, 255))
							rimkey = "[rx],[ry],[rcol]"
			if(M._hd2d_rim_key == rimkey && (!rimkey || (M.filters && M.filters["hd2drim"]))) continue
			M._hd2d_rim_key = rimkey
			M.filters -= "hd2drim"
			if(rimkey) M.filters += filter(name = "hd2drim", type = "drop_shadow", x = rx, y = ry, size = 1, color = rcol)


/particles/hd2d_ember
	width = 160
	height = 200
	count = 14
	spawning = 0.2
	lifespan = 26
	fade = 12
	fadein = 3
	position = generator("box", list(-7, -2, 0), list(7, 3, 0))
	velocity = generator("box", list(-0.3, 0.5, 0), list(0.3, 1.1, 0))
	drift = generator("sphere", 0, 0.06)
	friction = 0.03
	scale = generator("num", 0.7, 1.15)
	grow = -0.012

//carrier rides the fx plane: bloom + heat shimmer for free
/obj/hd2d_ember_carrier
	plane = 1
	layer = 6.4
	mouse_opacity = 0
	blend_mode = BLEND_ADD
	Savable = 0
	gfx_transient_visual = 1

obj/var/tmp/obj/hd2d_ember_carrier/hd2d_embers

proc/Hd2dEmberAttach(obj/O, datum/lightsource/L)
	if(!glob || !glob.EMBERS || !O || !L || !L.flicker) return //flicker flag = fire-type light
	if(O.hd2d_embers) return
	//old saves can carry stale carriers baked into vis_contents - scrub them first
	for(var/obj/hd2d_ember_carrier/S in O.vis_contents)
		O.vis_contents -= S
		S.particles = null
		S.loc = null
	var/obj/hd2d_ember_carrier/E = new
	var/particles/hd2d_ember/PT = new
	PT.icon = _hd2d_ember_icon
	PT.color = DnLerp(L.lcolor, "#ffffff", 0.25) //the flame's own color, warmed toward a hot core
	PT.spawning = (0.08 + L.radius * 0.02) * max(0.1, glob.EMBER_RATE)
	PT.count = round(5 + L.radius * 1.6)
	E.particles = PT
	E.pixel_x = L.off_x - O.pixel_x
	E.pixel_y = L.off_y - O.pixel_y
	O.vis_contents += E
	O.hd2d_embers = E

proc/Hd2dEmberClear(obj/O)
	if(!O || !O.hd2d_embers) return
	O.vis_contents -= O.hd2d_embers
	O.hd2d_embers.particles = null
	O.hd2d_embers.loc = null
	O.hd2d_embers = null


var/_hd2d_boot = _Hd2dBoot()

proc/_Hd2dBoot()
	spawn(90)
		_Hd2dLoop()
	return 1

proc/_Hd2dLoop()
	set waitfor = 0
	set background = 1
	var/flip = 0
	while(1)
		var/tier = GfxAdaptiveTier()
		if(world.tick_usage < 85)
			flip = !flip
			if(flip && glob && glob.RIM_LIGHT)
				_Hd2dRimSweep()
			if(!flip && glob && glob.AMBIENT_FX && tier < 2)
				_Hd2dFireflySweep()
			if((!glob || !glob.AMBIENT_FX || tier >= 2) && _hd2d_fireflies_by_turf.len)
				Hd2dFirefliesClear()
		sleep(5 * (1 + tier))


/mob/Admin2/verb/Light_Shafts_Toggle()
	set category = "Admin"
	set name = "Light Shafts Toggle"
	glob.LIGHT_SHAFTS = !glob.LIGHT_SHAFTS
	for(var/client/C)
		Hd2dApplyClient(C)
	src << "Light shafts: [glob.LIGHT_SHAFTS ? "ON" : "OFF"]."
	Log("Admin", "[ExtractInfo(src)] set light shafts to [glob.LIGHT_SHAFTS].")

/mob/Admin2/verb/Ambient_FX_Toggle()
	set category = "Admin"
	set name = "Ambient FX Toggle"
	glob.AMBIENT_FX = !glob.AMBIENT_FX
	if(!glob.AMBIENT_FX) Hd2dFirefliesClear()
	for(var/client/C)
		C.hd2d_ambient_key = null //self-keyed: the next env pass (<=1s) re-resolves
	src << "Ambient zone particles: [glob.AMBIENT_FX ? "ON" : "OFF"]."
	Log("Admin", "[ExtractInfo(src)] set ambient fx to [glob.AMBIENT_FX].")

/mob/Admin2/verb/Rim_Light_Toggle()
	set category = "Admin"
	set name = "Rim Light Toggle"
	glob.RIM_LIGHT = !glob.RIM_LIGHT
	if(!glob.RIM_LIGHT)
		for(var/mob/M in world)
			if(M._hd2d_rim_key)
				M._hd2d_rim_key = null
				M.filters -= "hd2drim"
	src << "Rim light: [glob.RIM_LIGHT ? "ON" : "OFF"]."
	Log("Admin", "[ExtractInfo(src)] set rim light to [glob.RIM_LIGHT].")

/mob/Admin2/verb/Color_Grade_Toggle()
	set category = "Admin"
	set name = "Color Grade Toggle"
	glob.COLOR_GRADE = !glob.COLOR_GRADE
	for(var/client/C)
		CpmApply(C) //rebuilds the world-plane filters + both fx-plate mirrors
	src << "Color grade: [glob.COLOR_GRADE ? "ON" : "OFF"]."
	Log("Admin", "[ExtractInfo(src)] set color grade to [glob.COLOR_GRADE].")

/mob/Admin2/verb/Farblur_Toggle()
	set category = "Admin"
	set name = "Farblur Toggle"
	glob.FARBLUR = !glob.FARBLUR
	for(var/client/C)
		Hd2dApplyClient(C)
	src << "Far-field blur (world switch): [glob.FARBLUR ? "ON" : "OFF"]. Players still need the pref on."
	Log("Admin", "[ExtractInfo(src)] set farblur to [glob.FARBLUR].")

/mob/Admin2/verb/Embers_Toggle()
	set category = "Admin"
	set name = "Embers Toggle"
	glob.EMBERS = !glob.EMBERS
	if(glob.EMBERS)
		for(var/datum/lightsource/L in _light_sources)
			if(L.flicker && L.src_obj) Hd2dEmberAttach(L.src_obj, L)
	else
		for(var/datum/lightsource/EL in _light_sources)
			if(EL.src_obj) Hd2dEmberClear(EL.src_obj)
	src << "Fire embers: [glob.EMBERS ? "ON" : "OFF"]."
	Log("Admin", "[ExtractInfo(src)] set embers to [glob.EMBERS].")

/mob/Admin2/verb/Vignette_Toggle()
	set category = "Admin"
	set name = "Vignette Toggle"
	glob.VIGNETTE = !glob.VIGNETTE
	for(var/client/C)
		Hd2dApplyClient(C)
	src << "Vignette: [glob.VIGNETTE ? "ON" : "OFF"]."
	Log("Admin", "[ExtractInfo(src)] set vignette to [glob.VIGNETTE].")
