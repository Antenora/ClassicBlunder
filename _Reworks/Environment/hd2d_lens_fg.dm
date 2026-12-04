#if fexists("../../Icons/Private/HD2DLens/hd2d_fg.dmi") || fexists("Icons/Private/HD2DLens/hd2d_fg.dmi")
#define HD2D_FG_ICON 'Icons/Private/HD2DLens/hd2d_fg.dmi'
#define HD2D_FG_ART 1
#else
#define HD2D_FG_ICON 'Icons/CharacterRig/blank.dmi'
#define HD2D_FG_ART 0
#endif

#define HD2D_FG_TOP_PLANE 19
#define HD2D_FG_LOW_PLANE 5

globalTracker
	var/tmp
		FG_SILHOUETTES = FALSE
		FG_QUALITY = GFX_QUALITY_HIGH
		FG_PARALLAX_TOP = 1.25
		FG_PARALLAX_LOW = 1.35
		FG_TOP_BAND = 0.44
		FG_LOW_BAND = 0.34
		FG_SIDE_FADE = 0.1
		FG_LOW_CLEAR = 0.3
		FG_LOW_FULL = 0.72
		FG_ALPHA = 235
		FG_SCALE_MIN = 1.35
		FG_SCALE_STEP = 0.06
		list/FG_MATERIALS = list(\
			"leaf" = list("color" = "#9cc850", "mid" = 0.82, "gain" = 3.5), \
			"grass" = list("color" = "#9cc850", "mid" = 0.69, "gain" = 3), \
			"rock" = list("color" = "#a09890", "mid" = 0.6, "gain" = 1.2), \
			"wood" = list("color" = "#a07c58", "mid" = 0.62, "gain" = 1.2))
		FG_CAVE_LIGHT = "#3c3438"
		FG_SEED_MOD = 4
		FG_PER_CHUNK = 3
		FG_SPACING = 4
		FG_POOL_CAP = 300
		FG_EVICT_DS = 600

/obj/hd2d_fg_master
	appearance_flags = PLANE_MASTER
	screen_loc = "LEFT,BOTTOM"
	mouse_opacity = 0
	layer = BACKGROUND_LAYER
	alpha = 0

/obj/hd2d_fg_master/top
	plane = HD2D_FG_TOP_PLANE

/obj/hd2d_fg_master/low
	plane = HD2D_FG_LOW_PLANE

/obj/hd2d_fg_sil
	icon = HD2D_FG_ICON
	mouse_opacity = 0
	appearance_flags = KEEP_APART
	gfx_transient_visual = 1
	Savable = 0
	var/tmp/turf/anchor

/obj/hd2d_vista_lens_master
	plane = HORIZON_VISTA_PLANE
	appearance_flags = PLANE_MASTER
	screen_loc = "LEFT,BOTTOM"
	mouse_opacity = 0
	render_target = "hd2dvista"

client/var/tmp
	obj/hd2d_fg_master/top/hd2d_fg_top
	obj/hd2d_fg_master/low/hd2d_fg_low
	obj/hd2d_vista_lens_master/hd2d_vista_lens_master
	hd2d_fg_tint
	hd2d_fg_mask_key

var/list/_hd2d_fg_chunks = list()
var/list/_hd2d_fg_seen = list()
var/list/_hd2d_fg_pool = list()
var/list/_hd2d_fg_masks = list()
var/list/_hd2d_fg_dirty = list()
var/_hd2d_fg_live = 0

proc/Hd2dLensVistaUnder(client/C)
	if(!C || !C.hd2d_lens_vista) return list()
	if(!C.hd2d_vista_lens_master)
		C.hd2d_vista_lens_master = new
		C.screen += C.hd2d_vista_lens_master
	return list(filter(type = "layer", render_source = "hd2dvista", flags = FILTER_UNDERLAY))

proc/Hd2dLensVistaDrop(client/C)
	if(!C || !C.hd2d_vista_lens_master) return
	C.screen -= C.hd2d_vista_lens_master
	C.hd2d_vista_lens_master = null

proc/Hd2dFgEnabled(client/C)
	return HD2D_FG_ART && glob && glob.FG_SILHOUETTES && C && !C.cutscene_active && GfxQualityRank(C) >= glob.FG_QUALITY && Hd2dLensRank(C) >= 2

proc/_Hd2dFgLocalBand(screen_frac, k)
	return clamp(0.5 - (0.5 - screen_frac) / max(1, k), 0.02, 0.5)

proc/_Hd2dFgMask(wpx, hpx, frac, from_top)
	var/mkey = "[wpx]x[hpx]-[frac]-[from_top]"
	var/res = _hd2d_fg_masks[mkey]
	if(res) return res
	var/list/P = list("N\t0\t[wpx]\t[hpx]")
	var/full = round(hpx * 0.04)
	var/fade = max(1, round(hpx * frac) - full)
	for(var/ry = 1, ry <= hpx, ry++)
		var/d = from_top ? (hpx - ry) : (ry - 1)
		var/ma = 255
		if(d > full)
			var/u = (d - full) / fade
			ma = u >= 1 ? 0 : round(255 * (1 - u * u * (3 - 2 * u)))
		if(ma <= 0) continue
		P += "D\t0\t[rgb(255, 255, 255, ma)]\t1\t[ry]\t[wpx]\t[ry]"
	res = IconNativeWriteIcon(P, 0)
	if(res) _hd2d_fg_masks[mkey] = res
	return res

proc/_Hd2dFgSideMask(wpx, hpx, frac)
	var/mkey = "side-[wpx]x[hpx]-[frac]"
	var/res = _hd2d_fg_masks[mkey]
	if(res) return res
	var/list/P = list("N\t0\t[wpx]\t[hpx]")
	var/fade = max(1, round(wpx * frac))
	for(var/cx = 1, cx <= wpx, cx++)
		var/d = min(cx - 1, wpx - cx)
		var/ma = 255
		if(d < fade)
			var/u = d / fade
			ma = round(255 * u * u * (3 - 2 * u))
		if(ma <= 0) continue
		P += "D\t0\t[rgb(255, 255, 255, ma)]\t[cx]\t1\t[cx]\t[hpx]"
	res = IconNativeWriteIcon(P, 0)
	if(res) _hd2d_fg_masks[mkey] = res
	return res

proc/_Hd2dFgCornerMask(wpx, hpx, clear, full)
	var/mkey = "corner-[wpx]x[hpx]-[clear]-[full]"
	var/res = _hd2d_fg_masks[mkey]
	if(res) return res
	var/list/P = list("N\t0\t[wpx]\t[hpx]")
	var/half = max(1, wpx / 2)
	var/span = max(0.01, full - clear)
	for(var/cx = 1, cx <= wpx, cx++)
		var/u = clamp((abs(cx - 0.5 - half) / half - clear) / span, 0, 1)
		var/ma = round(255 * u * u * (3 - 2 * u))
		if(ma <= 0) continue
		P += "D\t0\t[rgb(255, 255, 255, ma)]\t[cx]\t1\t[cx]\t[hpx]"
	res = IconNativeWriteIcon(P, 0)
	if(res) _hd2d_fg_masks[mkey] = res
	return res

proc/Hd2dFgApply(client/C)
	if(!C || !glob) return
	if(!glob.FG_SILHOUETTES && !C.hd2d_fg_top) return
	if(!C.hd2d_fg_top)
		C.hd2d_fg_top = new
		C.screen += C.hd2d_fg_top
	if(!C.hd2d_fg_low)
		C.hd2d_fg_low = new
		C.screen += C.hd2d_fg_low
	var/on = Hd2dFgEnabled(C)
	C.hd2d_fg_top.alpha = on ? glob.FG_ALPHA : 0
	C.hd2d_fg_low.alpha = on ? glob.FG_ALPHA : 0
	Hd2dFgFit(C)
	C.hd2d_fg_tint = null
	if(on) _Hd2dFgClientStep(C)

proc/Hd2dFgFit(client/C)
	if(!C || !C.hd2d_fg_top || !C.hd2d_fg_low) return
	var/matrix/MT = C.WorldMagMatrix()
	MT.Scale(glob.FG_PARALLAX_TOP)
	C.hd2d_fg_top.transform = MT
	var/matrix/ML = C.WorldMagMatrix()
	ML.Scale(glob.FG_PARALLAX_LOW)
	C.hd2d_fg_low.transform = ML
	if(!IconNativeReady()) return
	var/list/vd = GfxCameraViewTiles(C)
	var/vw = max(1, vd[1]) * world.icon_size
	var/vh = max(1, vd[2]) * world.icon_size
	var/key = "[vw]x[vh]-[glob.FG_TOP_BAND]-[glob.FG_LOW_BAND]-[glob.FG_SIDE_FADE]-[glob.FG_LOW_CLEAR]-[glob.FG_LOW_FULL]-[glob.FG_PARALLAX_TOP]-[glob.FG_PARALLAX_LOW]"
	if(C.hd2d_fg_mask_key == key) return
	C.hd2d_fg_mask_key = key
	var/side = _Hd2dFgSideMask(vw, vh, glob.FG_SIDE_FADE)
	C.hd2d_fg_top.filters = list(\
		filter(type = "alpha", icon = _Hd2dFgMask(vw, vh, _Hd2dFgLocalBand(glob.FG_TOP_BAND, glob.FG_PARALLAX_TOP), 1)), \
		filter(type = "alpha", icon = side))
	C.hd2d_fg_low.filters = list(\
		filter(type = "alpha", icon = _Hd2dFgMask(vw, vh, _Hd2dFgLocalBand(glob.FG_LOW_BAND, glob.FG_PARALLAX_LOW), 0)), \
		filter(type = "alpha", icon = _Hd2dFgCornerMask(vw, vh, glob.FG_LOW_CLEAR / max(1, glob.FG_PARALLAX_LOW), glob.FG_LOW_FULL / max(1, glob.FG_PARALLAX_LOW))))

client/ApplyWorldMag()
	..()
	if(hd2d_fg_top) Hd2dFgFit(src)
	if(hd2d_fb_bokeh) hd2d_fb_bokeh.transform = WorldMagMatrix()

client/ApplyGraphicsPreferences()
	..()
	Hd2dFgApply(src)

proc/_Hd2dFgGreenery(turf/T)
	var/list/out = list(0, 0)
	for(var/turf/Q in range(2, T))
		for(var/obj/O in Q)
			if(O.gfx_transient_visual) continue
			var/p = SurfaceProfileOf(O)
			if(p == "tree") out[1] += 2
			else if(p == "canopy") out[1] += 1
			else if(p == "foliage") out[2] += 1
	return out

proc/_Hd2dFgOpen(turf/T)
	return T && !T.density && !T.opacity && !istype(T, /turf/CustomTurf)

proc/_Hd2dFgWall(turf/T)
	return T && (T.opacity || (T.density && SurfaceOcclusion(T) == OCCLUDE_FULL))

proc/_Hd2dFgPick(turf/T, h)
	var/area/A = T.loc
	if(!_Hd2dFgOpen(T)) return null
	var/turf/N = get_step(T, NORTH)
	var/turf/S = get_step(T, SOUTH)
	if(A && A.dark_cave)
		if(_Hd2dFgWall(N)) return list(h % 2 ? "stalactite_a" : "stalactite_b", 1)
		if(_Hd2dFgWall(S)) return list(h % 2 ? "rock_a" : "rock_b", 0)
		return null
	if(A && !A.sees_sky && N && Hd2dWallRows(N) >= 2) return list("beam", 1)
	var/list/green = _Hd2dFgGreenery(T)
	if(green[1] >= 3)
		var/list/top = list("branch_a", "branch_b", "bough")
		return (h % 2) ? list(top[(h % 3) + 1], 1) : list("grass_a", 0)
	if(green[1] + green[2] >= 1) return list("grass_a", 0)
	return null

proc/_Hd2dFgMaterial(state)
	var/kind = "leaf"
	switch(state)
		if("rock_a", "rock_b", "stalactite_a", "stalactite_b") kind = "rock"
		if("beam") kind = "wood"
		if("grass_a") kind = "grass"
	var/list/M = islist(glob.FG_MATERIALS) ? glob.FG_MATERIALS[kind] : null
	if(!islist(M)) return null
	var/list/c = rgb2num(M["color"])
	var/k = M["gain"]
	var/off = 0.5 - M["mid"] * k
	var/r = c[1] / 255
	var/g = c[2] / 255
	var/b = c[3] / 255
	return list(k * r, k * g, k * b, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, off * r, off * g, off * b, 0)

proc/_Hd2dFgSpaced(turf/T, list/placed)
	for(var/obj/hd2d_fg_sil/O in placed)
		if(O.anchor && get_dist(O.anchor, T) < glob.FG_SPACING) return 0
	return 1

proc/_Hd2dFgSeedChunk(z, cx, cy)
	var/key = "[z]:[cx]:[cy]"
	if(_hd2d_fg_chunks[key]) return
	var/list/placed = list()
	_hd2d_fg_chunks[key] = placed
	var/x0 = cx * HD2D_CHUNK + 1
	var/y0 = cy * HD2D_CHUNK + 1
	var/x1 = min(world.maxx, x0 + HD2D_CHUNK - 1)
	var/y1 = min(world.maxy, y0 + HD2D_CHUNK - 1)
	var/ntop = 0
	var/nlow = 0
	var/smod = max(1, round(glob.FG_SEED_MOD))
	for(var/ty = y0, ty <= y1, ty++)
		for(var/tx = x0, tx <= x1, tx++)
			var/h = tx * 73 + ty * 131 + z * 57
			if(h % smod) continue
			var/turf/T = locate(tx, ty, z)
			if(!T) continue
			var/v = round(h / smod)
			var/list/pick = _Hd2dFgPick(T, v)
			if(!pick) continue
			var/istop = pick[2]
			if(istop && ntop >= glob.FG_PER_CHUNK) continue
			if(!istop && nlow >= glob.FG_PER_CHUNK) continue
			if(!_Hd2dFgSpaced(T, placed)) continue
			var/obj/hd2d_fg_sil/S = _hd2d_fg_pool.len ? _hd2d_fg_pool[_hd2d_fg_pool.len] : null
			if(S) _hd2d_fg_pool.len--
			else S = new
			S.icon_state = pick[1]
			S.color = _Hd2dFgMaterial(pick[1])
			S.plane = istop ? HD2D_FG_TOP_PLANE : HD2D_FG_LOW_PLANE
			var/list/sd = _Hd2dLensDims(S.icon)
			var/jx = ((v * 7) % 9) - 4
			S.pixel_x = round((world.icon_size - sd[1]) / 2 + jx * world.icon_size / 4)
			S.pixel_y = istop ? 0 : world.icon_size - sd[2]
			var/sc = glob.FG_SCALE_MIN + ((v * 13) % 7) * glob.FG_SCALE_STEP
			S.transform = matrix(((v * 5) % 2) ? -sc : sc, 0, 0, 0, sc, istop ? sd[2] * (sc - 1) / 2 : -sd[2] * (sc - 1) / 2)
			S.anchor = T
			T.vis_contents += S
			placed += S
			_hd2d_fg_live++
			if(istop) ntop++
			else nlow++
		if(world.tick_usage > 70) sleep(world.tick_lag)

proc/_Hd2dFgDropChunk(key)
	var/list/placed = _hd2d_fg_chunks[key]
	_hd2d_fg_chunks -= key
	_hd2d_fg_seen -= key
	if(!islist(placed)) return
	for(var/obj/hd2d_fg_sil/S in placed)
		if(S.anchor) S.anchor.vis_contents -= S
		S.anchor = null
		_hd2d_fg_live--
		if(_hd2d_fg_pool.len < glob.FG_POOL_CAP) _hd2d_fg_pool += S

proc/Hd2dFgDropAll()
	for(var/key in _hd2d_fg_chunks.Copy())
		_Hd2dFgDropChunk(key)
	_hd2d_fg_dirty.Cut()

proc/Hd2dFgInvalidateTurf(turf/T)
	if(!T) return
	var/key = "[T.z]:[floor((T.x - 1) / HD2D_CHUNK)]:[floor((T.y - 1) / HD2D_CHUNK)]"
	if(_hd2d_fg_chunks[key]) _hd2d_fg_dirty[key] = 1

proc/_Hd2dFgFlushDirty()
	if(!_hd2d_fg_dirty.len) return
	var/list/keys = _hd2d_fg_dirty
	_hd2d_fg_dirty = list()
	for(var/key in keys)
		var/seen = _hd2d_fg_seen[key]
		_Hd2dFgDropChunk(key)
		if(isnull(seen)) continue
		var/list/parts = splittext(key, ":")
		_Hd2dFgSeedChunk(text2num(parts[1]), text2num(parts[2]), text2num(parts[3]))
		_hd2d_fg_seen[key] = seen

proc/_Hd2dFgTint(client/C)
	var/atom/anchor = GfxViewAnchor(C)
	var/turf/T = anchor ? get_turf(anchor) : null
	var/area/A = T ? T.loc : null
	if(A && A.dark_cave) return glob.FG_CAVE_LIGHT
	var/sky = DnAreaSkyColor(A, DnColorNow())
	if(A && !A.sees_sky) return DnIndoorColor(sky)
	return sky

proc/_Hd2dFgClientStep(client/C)
	var/atom/anchor = GfxViewAnchor(C)
	var/turf/T = anchor ? get_turf(anchor) : null
	if(!T) return
	var/list/vd = GfxCameraViewTiles(C)
	var/rx = ceil(max(1, vd[1]) / (2 * HD2D_CHUNK))
	var/ry = ceil(max(1, vd[2]) / (2 * HD2D_CHUNK))
	var/cx = floor((T.x - 1) / HD2D_CHUNK)
	var/cy = floor((T.y - 1) / HD2D_CHUNK)
	for(var/dy = -ry, dy <= ry, dy++)
		for(var/dx = -rx, dx <= rx, dx++)
			var/kx = cx + dx
			var/ky = cy + dy
			if(kx < 0 || ky < 0 || kx * HD2D_CHUNK >= world.maxx || ky * HD2D_CHUNK >= world.maxy) continue
			var/key = "[T.z]:[kx]:[ky]"
			if(!_hd2d_fg_chunks[key]) _Hd2dFgSeedChunk(T.z, kx, ky)
			_hd2d_fg_seen[key] = world.time
	var/col = _Hd2dFgTint(C)
	if(col != C.hd2d_fg_tint)
		var/first = isnull(C.hd2d_fg_tint)
		C.hd2d_fg_tint = col
		animate(C.hd2d_fg_top, color = col, time = first ? 0 : 20)
		animate(C.hd2d_fg_low, color = col, time = first ? 0 : 20)

proc/_Hd2dLensLoop()
	set waitfor = 0
	set background = 1
	while(1)
		for(var/client/LC)
			Hd2dLensRefresh(LC)
		if(glob && glob.FG_SILHOUETTES && HD2D_FG_ART)
			_Hd2dFgFlushDirty()
			for(var/client/C)
				if(!C.hd2d_fg_top) continue
				var/on = Hd2dFgEnabled(C)
				var/want = on ? glob.FG_ALPHA : 0
				if(C.hd2d_fg_top.alpha != want)
					C.hd2d_fg_top.alpha = want
					if(C.hd2d_fg_low) C.hd2d_fg_low.alpha = want
				if(on) _Hd2dFgClientStep(C)
			for(var/key in _hd2d_fg_seen.Copy())
				if(world.time - _hd2d_fg_seen[key] > glob.FG_EVICT_DS) _Hd2dFgDropChunk(key)
		else if(_hd2d_fg_chunks.len)
			Hd2dFgDropAll()
		sleep(10)

proc/_Hd2dLensBoot()
	spawn(120)
		_Hd2dLensLoop()
	return 1

var/_hd2d_lens_boot = _Hd2dLensBoot()

/mob/Admin2/verb/Foreground_Silhouettes_Toggle()
	set category = "Admin"
	set name = "Foreground Silhouettes Toggle"
	glob.FG_SILHOUETTES = !glob.FG_SILHOUETTES
	if(!glob.FG_SILHOUETTES) Hd2dFgDropAll()
	for(var/client/C)
		Hd2dFgApply(C)
	src << "Foreground silhouettes: [glob.FG_SILHOUETTES ? "ON" : "OFF"] (quality [glob.FG_QUALITY] and up). Live: [_hd2d_fg_live], pooled: [_hd2d_fg_pool.len]."
	Log("Admin", "[ExtractInfo(src)] set foreground silhouettes to [glob.FG_SILHOUETTES].")
