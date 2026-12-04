#define WATER_MIRROR_PLANE -30
#define WATER_OCCLUDER_PLANE -31

globalTracker
	var/tmp
		WATER_REFLECTIONS = TRUE
		MIRROR_MOBS = TRUE
		MIRROR_SCENERY = TRUE
		MIRROR_STRENGTH = 1
		MIRROR_MOB_SQUASH = 0.72
		MIRROR_MOB_ALPHA = 175
		MIRROR_SCENE_SQUASH = 0.65
		MIRROR_SCENE_ALPHA = 160
		MIRROR_TINT = "#dbe7f1"
		MIRROR_SCENE_ROWS = 6
		MIRROR_PROP_REACH = 4
		MIRROR_MOB_CAP = 80
		MIRROR_MOB_REACH = 2

client
	var/tmp
		obj/gfx_mirror_master/gfx_mirror_master
		obj/gfx_mirror_relay/gfx_mirror_relay
		obj/gfx_occluder_master/gfx_occluder_master
		gfx_reflection_strength = 1

mob
	var/tmp/obj/gfx_water_mirror/gfx_water_mirror

/obj/gfx_mirror_master
	plane = WATER_MIRROR_PLANE
	appearance_flags = PLANE_MASTER | PIXEL_SCALE
	screen_loc = "LEFT,BOTTOM"
	mouse_opacity = 0
	layer = BACKGROUND_LAYER
	render_target = "*gfxwatermirror"

/obj/gfx_mirror_relay
	plane = REFLECTION_PLANE
	screen_loc = "SOUTHWEST"
	layer = 1
	mouse_opacity = 0
	alpha = 0
	render_source = "*gfxwatermirror"

/obj/gfx_occluder_master
	plane = WATER_OCCLUDER_PLANE
	appearance_flags = PLANE_MASTER | PIXEL_SCALE
	screen_loc = "LEFT,BOTTOM"
	mouse_opacity = 0
	layer = BACKGROUND_LAYER
	render_target = "*gfxwateroccl"

/obj/gfx_water_occluder
	plane = WATER_OCCLUDER_PLANE
	layer = 1
	mouse_opacity = 0
	density = 0
	appearance_flags = KEEP_APART | KEEP_TOGETHER | PIXEL_SCALE
	vis_flags = VIS_INHERIT_ICON | VIS_INHERIT_ICON_STATE | VIS_INHERIT_DIR
	Savable = 0
	gfx_transient_visual = 1

/obj/gfx_water_mirror
	plane = WATER_MIRROR_PLANE
	layer = 1
	mouse_opacity = 0
	density = 0
	appearance_flags = KEEP_APART | KEEP_TOGETHER | PIXEL_SCALE
	vis_flags = VIS_INHERIT_ICON | VIS_INHERIT_ICON_STATE | VIS_INHERIT_DIR
	Savable = 0
	gfx_transient_visual = 1
	var/tmp
		mob/owner
		src_app
		synced_at = 0
		obj/gfx_water_occluder/occl
		obj/gfx_mirror_piece_holder/holder
		obj/gfx_mirror_piece_view/piece_view

/obj/gfx_mirror_piece_holder
	plane = 0
	layer = 1
	appearance_flags = KEEP_APART | KEEP_TOGETHER | PIXEL_SCALE
	mouse_opacity = 0
	density = 0
	Savable = 0
	gfx_transient_visual = 1

/obj/gfx_mirror_piece_view
	plane = FLOAT_PLANE
	layer = FLOAT_LAYER - 1
	appearance_flags = PIXEL_SCALE
	mouse_opacity = 0
	density = 0
	Savable = 0
	gfx_transient_visual = 1

/obj/gfx_water_mirror/proc/Sync(mob/M)
	src_app = M.appearance
	synced_at = world.time
	var/list/flat = GfxMirrorFlat(M.overlays)
	if(occl)
		occl.overlays = flat
	overlays = flat
	underlays = GfxMirrorFlat(M.underlays)
	var/s = glob.MIRROR_MOB_SQUASH
	var/cy = GfxIconHeight(M.icon) / 2
	transform = matrix(1, 0, 0, 0, -s, -(1 + s) * (cy + M.pixel_y + M.pixel_z))
	alpha = glob.MIRROR_MOB_ALPHA
	color = glob.MIRROR_TINT
	GfxMirrorPieces(src, M)

/obj/gfx_scene_mirror
	plane = WATER_MIRROR_PLANE
	layer = 0.5
	mouse_opacity = 0
	density = 0
	appearance_flags = KEEP_TOGETHER | PIXEL_SCALE
	Savable = 0
	gfx_transient_visual = 1
	var/tmp
		atom/src_atom
		src_app
		src_loc
		obj/src_crown

var/list/_gfx_mirrors = list()
var/list/_gfx_mirror_pool = list()
var/list/_gfx_scene_mirror_chunks = list()
var/_gfx_scene_mirror_count = 0
var/list/_gfx_icon_heights = list()
var/list/_gfx_icon_widths = list()
var/_gfx_mirror_ticks = 0
var/_gfx_mirror_cost_sum = 0
var/_gfx_mirror_cost_n = 0
var/_gfx_mirror_cost_peak = 0
var/_gfx_mirror_boot = _GfxMirrorBoot()

proc/_GfxMirrorBoot()
	spawn(120)
		_GfxMirrorLoop()
	return 1

proc/_GfxMirrorLoop()
	set waitfor = 0
	set background = 1
	while(1)
		if(!WorldLoading)
			_GfxMirrorTick()
		sleep(10 * (1 + GfxAdaptiveTier()))

proc/GfxIconHeight(ic)
	if(!ic) return world.icon_size
	var/h = _gfx_icon_heights[ic]
	if(h) return h
	var/icon/I = new(ic)
	h = I ? I.Height() : 0
	if(!h) h = world.icon_size
	if(_gfx_icon_heights.len > 512) _gfx_icon_heights.Cut()
	_gfx_icon_heights[ic] = h
	return h

proc/GfxIconWidth(ic)
	if(!ic) return world.icon_size
	var/w = _gfx_icon_widths[ic]
	if(w) return w
	var/icon/I = new(ic)
	w = I ? I.Width() : 0
	if(!w) w = world.icon_size
	if(_gfx_icon_widths.len > 512) _gfx_icon_widths.Cut()
	_gfx_icon_widths[ic] = w
	return w

proc/GfxMirrorFlat(list/L)
	if(!L || !L.len) return null
	var/list/out = list()
	for(var/O in L)
		if(O:maptext) continue
		if(O:plane < 0 && O:plane != FLOAT_PLANE) continue
		if(O:plane != FLOAT_PLANE || (O:appearance_flags & KEEP_APART))
			var/mutable_appearance/MA = new(O)
			MA.plane = FLOAT_PLANE
			MA.appearance_flags &= ~KEEP_APART
			out += MA
		else
			out += O
	return out

proc/GfxMirrorClientPass(client/C, live)
	if(!C) return
	if(!C.gfx_mirror_master || !C.gfx_mirror_relay || !C.gfx_occluder_master)
		GfxEnsureClient(C)
		if(!C.gfx_mirror_master)
			C.gfx_mirror_master = new
			C.screen += C.gfx_mirror_master
		if(!C.gfx_mirror_relay)
			C.gfx_mirror_relay = new
			C.screen += C.gfx_mirror_relay
		if(!C.gfx_occluder_master)
			C.gfx_occluder_master = new
			C.gfx_occluder_master.filters = filter(type = "color", color = list(1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 4, 0, 0, 0, -3))
			C.screen += C.gfx_occluder_master
	var/a = live ? round(255 * clamp(C.gfx_reflection_strength * glob.MIRROR_STRENGTH, 0, 1)) : 0
	if(C.gfx_mirror_relay.alpha != a)
		C.gfx_mirror_relay.alpha = a

proc/GfxSetReflectionStrength(client/C, k)
	if(!C) return
	C.gfx_reflection_strength = clamp(k, 0, 1)
	GfxMirrorClientPass(C, glob && glob.WATER_REFLECTIONS && GfxReflectionEnabled(C))

proc/_GfxMirrorWants(mob/M)
	if(!M || !M.icon || !isturf(M.loc)) return FALSE
	var/turf/T = GfxGroundTurf(M)
	if(!T) return FALSE
	for(var/dy = 0, dy <= glob.MIRROR_MOB_REACH, dy++)
		for(var/dx = -1, dx <= 1, dx++)
			if(GfxWaterOpen(locate(T.x + dx, T.y - dy, T.z))) return TRUE
	return FALSE

proc/GfxEnsureWaterMirror(mob/M)
	if(!M) return
	var/obj/gfx_water_mirror/R = M.gfx_water_mirror
	for(var/obj/gfx_water_mirror/X in M.vis_contents)
		if(X != R)
			M.vis_contents -= X
			if(X.owner == M) X.owner = null
	for(var/obj/gfx_water_occluder/XO in M.vis_contents)
		if(!R || XO != R.occl)
			M.vis_contents -= XO
	if(!R)
		if(_gfx_mirror_pool.len)
			R = _gfx_mirror_pool[_gfx_mirror_pool.len]
			_gfx_mirror_pool.len--
		else
			R = new
		R.owner = M
		R.src_app = null
		M.gfx_water_mirror = R
		_gfx_mirrors |= R
	if(!R.occl)
		R.occl = new
		R.src_app = null
	if(!(R in M.vis_contents))
		M.vis_contents += R
	if(!(R.occl in M.vis_contents))
		M.vis_contents += R.occl
	if(R.src_app != M.appearance)
		R.Sync(M)
	else
		GfxMirrorPieces(R, M)

proc/GfxMirrorPieceOk(atom/movable/V, mob/M)
	if(!istype(V, /obj/aurafx) || V.invisibility) return FALSE
	if(V.appearance_flags & (RESET_TRANSFORM | KEEP_APART)) return FALSE
	return V.plane == FLOAT_PLANE || V.plane == M.plane

proc/GfxMirrorPiecesDrop(obj/gfx_water_mirror/R, mob/M)
	if(R.holder)
		if(M) M.vis_contents -= R.holder
		R.holder.vis_contents.Cut()
		R.holder = null
	if(R.piece_view)
		R.vis_contents -= R.piece_view
		R.piece_view = null

proc/GfxMirrorPieces(obj/gfx_water_mirror/R, mob/M)
	if(!R) return
	var/list/want = list()
	if(M && R.alpha)
		for(var/atom/movable/V in M.vis_contents)
			if(GfxMirrorPieceOk(V, M)) want += V
	if(!want.len)
		GfxMirrorPiecesDrop(R, M)
		return
	var/rt = "*gfxwmp\ref[M]"
	if(!R.holder)
		R.holder = new
		R.holder.render_target = rt
	if(!(R.holder in M.vis_contents)) M.vis_contents += R.holder
	var/list/have = R.holder.vis_contents
	if(have.len != want.len || length(want - have))
		R.holder.vis_contents.Cut()
		R.holder.vis_contents += want
	if(!R.piece_view)
		R.piece_view = new
		R.piece_view.render_source = rt
	if(!(R.piece_view in R.vis_contents)) R.vis_contents += R.piece_view

/datum/aurafx_rig/Put(obj/aurafx/O)
	..()
	if(M && M.gfx_water_mirror) GfxMirrorPieces(M.gfx_water_mirror, M)

/datum/aurafx_rig/Take(obj/aurafx/O)
	..()
	if(M && M.gfx_water_mirror) GfxMirrorPieces(M.gfx_water_mirror, M)

proc/GfxClearWaterMirror(obj/gfx_water_mirror/R)
	if(!R) return
	var/mob/M = R.owner
	if(M)
		M.vis_contents -= R
		if(R.occl) M.vis_contents -= R.occl
		if(M.gfx_water_mirror == R) M.gfx_water_mirror = null
	GfxMirrorPiecesDrop(R, M)
	if(R.occl) R.occl.overlays = null
	R.owner = null
	R.src_app = null
	R.overlays = null
	R.underlays = null
	_gfx_mirrors -= R
	if(_gfx_mirror_pool.len < 200) _gfx_mirror_pool += R

proc/GfxClearAllWaterMirrors()
	for(var/obj/gfx_water_mirror/R in _gfx_mirrors.Copy())
		GfxClearWaterMirror(R)

proc/_GfxMapStanding(atom/A)
	if(istype(A, /obj/MapProp)) return TRUE
	if(!isobj(A) || istype(A, /obj/Map48Flat) || istype(A, /obj/Map48Above)) return FALSE
	var/obj/O = A
	return length(O.m48_id) > 0

proc/_GfxSceneMirrorProp(obj/O)
	if(!O || O.gfx_transient_visual || O.invisibility || (!O.icon && !O.overlays.len)) return FALSE
	if(istype(O, /obj/Items)) return FALSE
	if(_GfxMapStanding(O)) return TRUE
	if(O.gfx_material_id == "foliage" || O.foreground_occluder || O.gfx_occlusion_height >= 1 || O.gfx_structure_role == GFX_STRUCTURE_EDGE) return TRUE
	var/p = SurfaceProfileOf(O)
	return p == "tree" || p == "foliage" || p == "fence"

proc/_GfxSceneMirrorAttached(obj/O)
	if(!O || O.gfx_transient_visual || O.invisibility || (!O.icon && !O.overlays.len)) return FALSE
	return !istype(O, /obj/Items)

proc/_GfxSceneMirrorPiece(obj/O)
	if(!O || O.gfx_transient_visual || O.invisibility || !O.icon) return 0
	if(istype(O, /obj/Map48Above)) return 2
	if(istype(O, /obj/Map48Flat))
		var/p = SurfaceProfileOf(O)
		if(p == "floor" || p == "water" || p == "ground_flat") return 0
		return 1
	return 0

proc/_GfxSceneMirrorWater(turf/T)
	return GfxWaterOpen(T) || GfxWaterShoreState(T)

proc/_GfxSceneMirrorHome(obj/O, row, z)
	var/S = world.icon_size
	var/ax = (O.x - 1) * S + O.step_x + O.pixel_x + O.pixel_w
	var/tx0 = max(1, floor(ax / S) + 1)
	var/tx1 = min(world.maxx, floor((ax + GfxIconWidth(O.icon) - 1) / S) + 1)
	for(var/tx = tx0, tx <= tx1, tx++)
		var/turf/W = locate(tx, row, z)
		var/turf/N = locate(tx, row + 1, z)
		if(N && _GfxSceneMirrorWater(W) && !_GfxSceneMirrorWater(N)) return W
	return null

proc/GfxMirrorBase(atom/A)
	if(_GfxMapStanding(A))
		var/obj/P = A
		return P.step_y + P.bound_y
	var/lo = A.icon ? 0 : 1e9
	for(var/O in A.overlays)
		lo = min(lo, O:pixel_y + O:pixel_z)
	for(var/U in A.underlays)
		lo = min(lo, U:pixel_y + U:pixel_z)
	if(lo > 1e8) lo = 0
	return A.pixel_y + A.pixel_z + lo

proc/_GfxSceneMirrorMake(atom/A, turf/W, m, axis)
	var/mutable_appearance/MA = new(A.appearance)
	MA.overlays = GfxMirrorFlat(A.overlays)
	MA.underlays = GfxMirrorFlat(A.underlays)
	if(length(MA.filters))
		var/list/keep = list()
		for(var/f in MA.filters)
			if(f:name != "leafsway_low") keep += f
		MA.filters = keep
	MA.plane = WATER_MIRROR_PLANE
	MA.layer = 0.5 - m * 0.01
	MA.appearance_flags = KEEP_TOGETHER | PIXEL_SCALE
	MA.mouse_opacity = 0
	MA.maptext = null
	MA.blend_mode = BLEND_DEFAULT
	MA.render_target = null
	MA.render_source = null
	MA.invisibility = 0
	MA.density = 0
	MA.opacity = 0
	MA.luminosity = 0
	MA.alpha = glob.MIRROR_SCENE_ALPHA
	if(!A.color)
		MA.color = glob.MIRROR_TINT
	var/sx = 0
	var/sy = 0
	var/obj/K
	if(ismovable(A))
		var/atom/movable/AM = A
		sx = AM.step_x
		sy = AM.step_y
		K = AM.gfx_sway_crown_obj
	var/S = world.icon_size
	var/s = glob.MIRROR_SCENE_SQUASH
	var/py = A.pixel_y + A.pixel_z
	var/cy = GfxIconHeight(A.icon) / 2
	var/matrix/F = matrix(1, 0, sx, 0, -s, axis - py - cy - s * (m * S + sy + py + cy - axis))
	MA.transform = A.transform ? matrix(A.transform) * F : F
	var/obj/gfx_scene_mirror/H = new
	H.appearance = MA
	H.density = 0
	H.opacity = 0
	H.src_atom = A
	H.src_app = A.appearance
	H.src_loc = A.loc
	H.src_crown = K
	if(K) H.vis_contents += K
	H.loc = W
	_gfx_scene_mirror_count++
	return H

var/list/_gfx_occluder_solid = list()

proc/_GfxOccluderSource(obj/O)
	return O && !O.gfx_transient_visual && !O.invisibility && O.icon && O.plane == 0 && !istype(O, /obj/Items)

proc/_GfxOccluderSolid(obj/O)
	var/k = "[O.icon]|[O.icon_state]"
	if(!isnull(_gfx_occluder_solid[k])) return _gfx_occluder_solid[k]
	. = 0
	var/icon/I = icon(O.icon, O.icon_state, SOUTH, 1)
	var/w = I.Width()
	var/h = I.Height()
	for(var/y = 1, y <= h && !., y++)
		for(var/x = 1, x <= w, x++)
			var/c = I.GetPixel(x, y)
			if(c && length(c) < 9)
				. = 1
				break
	_gfx_occluder_solid[k] = .

proc/_GfxSceneOccluderMake(obj/A)
	var/mutable_appearance/MA = new(A.appearance)
	MA.overlays = GfxMirrorFlat(A.overlays)
	MA.underlays = null
	if(length(MA.filters))
		var/list/keep = list()
		for(var/f in MA.filters)
			if(f:name != "leafsway_low") keep += f
		MA.filters = keep
	MA.plane = WATER_OCCLUDER_PLANE
	MA.layer = 1
	MA.appearance_flags = KEEP_TOGETHER | PIXEL_SCALE
	MA.mouse_opacity = 0
	MA.maptext = null
	MA.blend_mode = BLEND_DEFAULT
	MA.render_target = null
	MA.render_source = null
	MA.invisibility = 0
	MA.density = 0
	MA.opacity = 0
	MA.luminosity = 0
	if(A.step_x || A.step_y)
		MA.transform = (A.transform ? matrix(A.transform) : matrix()) * matrix(1, 0, A.step_x, 0, 1, A.step_y)
	var/obj/gfx_scene_mirror/H = new
	H.appearance = MA
	H.density = 0
	H.opacity = 0
	H.src_atom = A
	H.src_app = A.appearance
	H.src_loc = A.loc
	H.src_crown = A.gfx_sway_crown_obj
	if(H.src_crown) H.vis_contents += H.src_crown
	H.loc = A.loc
	_gfx_scene_mirror_count++
	return H

proc/_GfxSceneOccluders(turf/W, list/hosts, list/oseen)
	for(var/obj/O in W)
		if(O.loc != W || oseen[O] || !_GfxOccluderSource(O)) continue
		if(istype(O, /obj/Map48Flat) && !_GfxOccluderSolid(O)) continue
		oseen[O] = 1
		hosts += _GfxSceneOccluderMake(O)

proc/_GfxSceneStandingOccluders(z, cx, cy, list/water, list/hosts, list/oseen)
	var/S = world.icon_size
	var/reach = glob.MIRROR_PROP_REACH
	var/n = GFX_WATER_CHUNK
	var/x0 = max(1, cx * n + 1 - reach)
	var/x1 = min(world.maxx, cx * n + n + reach)
	var/y0 = max(1, cy * n + 1 - glob.MIRROR_SCENE_ROWS)
	var/y1 = min(world.maxy, cy * n + n)
	for(var/ty = y0, ty <= y1, ty++)
		for(var/tx = x0, tx <= x1, tx++)
			var/turf/LT = locate(tx, ty, z)
			if(!LT) continue
			for(var/obj/O in LT)
				if(O.loc != LT || oseen[O] || !_GfxOccluderSource(O)) continue
				if(!_GfxMapStanding(O) && !istype(O, /obj/Map48Above)) continue
				var/ax = (O.x - 1) * S + O.step_x + O.pixel_x + O.pixel_w
				var/ay = (O.y - 1) * S + O.step_y + O.pixel_y + O.pixel_z
				var/hx0 = floor(ax / S) + 1
				var/hx1 = floor((ax + GfxIconWidth(O.icon) - 1) / S) + 1
				var/hy0 = max(O.y, floor(ay / S) + 1)
				var/hy1 = floor((ay + GfxIconHeight(O.icon) - 1) / S) + 1
				var/hit = 0
				for(var/hy = hy0, hy <= hy1 && !hit, hy++)
					for(var/hx = hx0, hx <= hx1, hx++)
						if(water["[hx]:[hy]"])
							hit = 1
							break
				if(!hit) continue
				oseen[O] = 1
				hosts += _GfxSceneOccluderMake(O)

proc/_GfxSceneMirrorDrop(ckey)
	var/list/old = _gfx_scene_mirror_chunks[ckey]
	if(!old) return
	for(var/obj/gfx_scene_mirror/OH in old)
		OH.src_atom = null
		OH.src_crown = null
		OH.vis_contents.Cut()
		OH.loc = null
	_gfx_scene_mirror_count -= old.len
	_gfx_scene_mirror_chunks -= ckey

proc/_GfxSceneMirrorStale(ckey)
	var/list/hosts = _gfx_scene_mirror_chunks[ckey]
	if(!hosts) return
	for(var/obj/gfx_scene_mirror/H in hosts)
		var/atom/A = H.src_atom
		if(!A || A.appearance != H.src_app || A.loc != H.src_loc || (ismovable(A) && A:gfx_sway_crown_obj != H.src_crown))
			_GfxSceneMirrorDrop(ckey)
			return

proc/_GfxSceneMirrorChunk(z, cx, cy)
	var/ckey = "[z]:[cx]:[cy]"
	if(_gfx_scene_mirror_chunks[ckey]) return
	var/list/hosts = list()
	var/list/seen = list()
	var/list/oseen = list()
	var/S = world.icon_size
	var/reach = glob.MIRROR_PROP_REACH
	var/list/water = list()
	for(var/list/run in GfxWaterChunkRuns(z, cx, cy))
		var/turf/rs = run[1]
		water["[rs.x]:[rs.y]"] = 1
		for(var/i = 0, i < run[2], i++)
			water["[rs.x + i]:[rs.y]"] = 1
	if(water.len) _GfxSceneStandingOccluders(z, cx, cy, water, hosts, oseen)
	for(var/list/run in GfxWaterChunkRuns(z, cx, cy))
		var/turf/rs = run[1]
		for(var/i = 0, i < max(1, run[2]), i++)
			var/turf/W = locate(rs.x + i, rs.y, z)
			if(W) _GfxSceneOccluders(W, hosts, oseen)
			var/turf/N = W ? locate(W.x, W.y + 1, z) : null
			if(!N || _GfxSceneMirrorWater(N)) continue
			var/rows = Hd2dWallRows(N)
			if(rows >= 1)
				var/top = min(rows + 1, glob.MIRROR_SCENE_ROWS)
				for(var/k = 0, k < top, k++)
					var/turf/RT = locate(N.x, N.y + k, z)
					if(!RT || (k >= rows && SurfaceProfileOf(RT) == "floor")) break
					hosts += _GfxSceneMirrorMake(RT, W, k + 1, S)
					for(var/obj/AO in RT)
						if(AO.loc != RT || seen[AO] || !_GfxSceneMirrorAttached(AO)) continue
						seen[AO] = 1
						hosts += _GfxSceneMirrorMake(AO, W, k + 1, S)
			for(var/up = 1, up <= 2, up++)
				for(var/dx = -reach, dx <= reach, dx++)
					var/turf/OT = locate(W.x + dx, W.y + up, z)
					if(!OT) continue
					for(var/obj/O in OT)
						if(seen[O] || O.loc != OT || !_GfxSceneMirrorProp(O)) continue
						var/b = GfxMirrorBase(O)
						if(O.y + floor(b / S) != N.y || _GfxSceneMirrorHome(O, W.y, z) != W) continue
						seen[O] = 1
						hosts += _GfxSceneMirrorMake(O, locate(O.x, W.y, z), up, up * S + b)
			var/list/stack = list()
			var/tall = 0
			for(var/k = 0, k < glob.MIRROR_SCENE_ROWS, k++)
				var/turf/ST = locate(N.x, N.y + k, z)
				if(!ST) break
				var/found = 0
				for(var/obj/P in ST)
					if(P.loc != ST || seen[P]) continue
					var/pc = _GfxSceneMirrorPiece(P)
					if(!pc) continue
					found = 1
					if(pc > 1) tall = 1
					stack[P] = k + 1
				if(!found && k > 0) break
			if(tall)
				for(var/obj/P in stack)
					seen[P] = 1
					hosts += _GfxSceneMirrorMake(P, W, stack[P], S)
	_gfx_scene_mirror_chunks[ckey] = hosts

proc/_GfxSceneMirrorArea(z, x0, y0, x1, y1)
	x0 = max(1, x0)
	y0 = max(1, y0)
	x1 = min(world.maxx, x1)
	y1 = min(world.maxy, y1)
	for(var/cy = floor((y0 - 1) / GFX_WATER_CHUNK), cy <= floor((y1 - 1) / GFX_WATER_CHUNK), cy++)
		for(var/cx = floor((x0 - 1) / GFX_WATER_CHUNK), cx <= floor((x1 - 1) / GFX_WATER_CHUNK), cx++)
			_GfxSceneMirrorStale("[z]:[cx]:[cy]")
			_GfxSceneMirrorChunk(z, cx, cy)

proc/GfxSceneMirrorsClear()
	for(var/ckey in _gfx_scene_mirror_chunks)
		for(var/obj/gfx_scene_mirror/H in _gfx_scene_mirror_chunks[ckey])
			H.src_atom = null
			H.src_crown = null
			H.vis_contents.Cut()
			H.loc = null
	_gfx_scene_mirror_chunks = list()
	_gfx_scene_mirror_count = 0

proc/_GfxMirrorWindow(client/C)
	var/atom/anchor = GfxViewAnchor(C)
	var/turf/center = anchor ? get_turf(anchor) : null
	if(!center) return null
	var/list/dims = GfxCameraViewTiles(C)
	return list(center, round(max(dims[1], C.gfx_screen_cover_w) / 2) + 2, round(max(dims[2], C.gfx_screen_cover_h) / 2) + 3)

proc/_GfxMirrorWindowMobs(turf/center, hw, hh, list/want)
	for(var/mob/M in range("[hw * 2 + 1]x[hh * 2 + 1]", center))
		if(want[M] || !_GfxMirrorWants(M)) continue
		want[M] = 1
		if(want.len >= glob.MIRROR_MOB_CAP) break

proc/GfxMirrorPrimeClient(client/C)
	if(!C) return
	GfxUpdateWaterMask(C)
	var/live = glob && glob.WATER_REFLECTIONS && GfxReflectionEnabled(C)
	GfxMirrorClientPass(C, live)
	if(!live || !C.gfx_water_mask_images || !C.gfx_water_mask_images.len) return
	var/list/W = _GfxMirrorWindow(C)
	if(!W) return
	var/turf/center = W[1]
	var/hw = W[2]
	var/hh = W[3]
	if(glob.MIRROR_SCENERY)
		_GfxSceneMirrorArea(center.z, center.x - hw, center.y - hh, center.x + hw, center.y + hh)
	if(glob.MIRROR_MOBS && _gfx_mirrors.len < glob.MIRROR_MOB_CAP)
		var/list/want = list()
		for(var/obj/gfx_water_mirror/R in _gfx_mirrors)
			if(R.owner) want[R.owner] = 1
		_GfxMirrorWindowMobs(center, hw, hh, want)
		for(var/mob/M in want)
			GfxEnsureWaterMirror(M)

proc/_GfxMirrorTick()
	var/t0 = world.tick_usage
	var/w0 = world.time
	_gfx_mirror_ticks++
	var/on = glob && glob.WATER_REFLECTIONS
	if(_gfx_water_dirty.len)
		for(var/dkey in _gfx_water_dirty)
			_GfxSceneMirrorDrop(dkey)
		_gfx_water_dirty.Cut()
	var/list/want = list()
	for(var/mob/Players/P in players)
		var/client/C = P.client
		if(!C) continue
		var/live = on && GfxReflectionEnabled(C)
		GfxMirrorClientPass(C, live)
		if(!live || !C.gfx_water_mask_images || !C.gfx_water_mask_images.len) continue
		var/list/W = _GfxMirrorWindow(C)
		if(!W) continue
		var/turf/center = W[1]
		var/hw = W[2]
		var/hh = W[3]
		if(glob.MIRROR_SCENERY)
			_GfxSceneMirrorArea(center.z, center.x - hw, center.y - hh, center.x + hw, center.y + hh)
		if(glob.MIRROR_MOBS && want.len < glob.MIRROR_MOB_CAP)
			_GfxMirrorWindowMobs(center, hw, hh, want)
	for(var/mob/M in want)
		GfxEnsureWaterMirror(M)
	for(var/obj/gfx_water_mirror/R in _gfx_mirrors.Copy())
		if(!R.owner || !want[R.owner])
			GfxClearWaterMirror(R)
	if(!on && _gfx_scene_mirror_count)
		GfxSceneMirrorsClear()
	if(world.time == w0)
		var/ms = max(0, world.tick_usage - t0) * world.tick_lag
		_gfx_mirror_cost_sum += ms
		_gfx_mirror_cost_n++
		_gfx_mirror_cost_peak = max(_gfx_mirror_cost_peak, ms)

/mob/Admin2/verb/Water_Reflections_Toggle()
	set category = "Admin"
	set name = "Water Reflections Toggle"
	glob.WATER_REFLECTIONS = !glob.WATER_REFLECTIONS
	if(!glob.WATER_REFLECTIONS)
		GfxClearAllWaterMirrors()
		GfxSceneMirrorsClear()
	for(var/client/C)
		GfxMirrorClientPass(C, glob.WATER_REFLECTIONS && GfxReflectionEnabled(C))
	src << "Water reflections: [glob.WATER_REFLECTIONS ? "ON" : "OFF"]."
	Log("Admin", "[ExtractInfo(src)] set water reflections to [glob.WATER_REFLECTIONS].")

/mob/Admin2/verb/Water_Reflections_Rebuild()
	set category = "Admin"
	set name = "Water Reflections Rebuild"
	GfxClearAllWaterMirrors()
	GfxSceneMirrorsClear()
	GfxWaterIndexClear()
	_gfx_icon_heights = list()
	_gfx_icon_widths = list()
	_gfx_mirror_cost_sum = 0
	_gfx_mirror_cost_n = 0
	_gfx_mirror_cost_peak = 0
	src << "Water reflection caches flushed."

/mob/Admin2/verb/Water_Reflections_Info()
	set category = "Admin"
	set name = "Water Reflections Info"
	var/avg = _gfx_mirror_cost_n ? round(_gfx_mirror_cost_sum / _gfx_mirror_cost_n, 0.001) : 0
	src << "Water reflections [glob.WATER_REFLECTIONS ? "ON" : "OFF"] | mob mirrors [_gfx_mirrors.len] (pool [_gfx_mirror_pool.len]) | scenery mirrors [_gfx_scene_mirror_count] in [_gfx_scene_mirror_chunks.len] chunks | ticks [_gfx_mirror_ticks] | server ms per pass avg [avg] peak [round(_gfx_mirror_cost_peak, 0.001)] over [_gfx_mirror_cost_n]"
	if(client)
		src << "This client: reflections [GfxReflectionEnabled(client) ? "enabled" : "disabled"] | strength [client.gfx_reflection_strength] | mirror relay alpha [client.gfx_mirror_relay ? client.gfx_mirror_relay.alpha : "none"] | water mask runs [client.gfx_water_mask_images ? client.gfx_water_mask_images.len : 0] | own mirror [gfx_water_mirror ? "yes" : "no"]"
