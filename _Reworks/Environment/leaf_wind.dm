#if fexists("../../Icons/Private/Map48Wind/solid_mask.png") || fexists("Icons/Private/Map48Wind/solid_mask.png")
#define LEAFWIND_SOLID_MASK 'Icons/Private/Map48Wind/solid_mask.png'
#define LEAFWIND_SOLID_MASK_HALF 1024
#else
#define LEAFWIND_SOLID_MASK 'HUD/build_white.png'
#define LEAFWIND_SOLID_MASK_HALF 16
#endif
#define LEAFSWAY_STILL 0
#define LEAFSWAY_SPLIT 1
#define LEAFSWAY_BASE 2
#define LEAFSWAY_CLUSTER 3
#define LEAFSWAY_SIDE 4
#define LEAFSWAY_CLUSTER_SCAN 400

/obj/gfx_sway_crown
	gfx_transient_visual = 1
	appearance_flags = KEEP_APART | PIXEL_SCALE
	vis_flags = VIS_INHERIT_ICON | VIS_INHERIT_ICON_STATE | VIS_INHERIT_DIR | VIS_INHERIT_PLANE | VIS_INHERIT_LAYER | VIS_INHERIT_ID

atom/movable/var/tmp/obj/gfx_sway_crown/gfx_sway_crown_obj

/atom/movable/GfxLeafWind()
	return LeafSwayTake(src)

/atom/movable/GfxLeafWindRest()
	..()
	LeafSwayRest(src)

var/list/_leafsway_table
var/list/_leafsway_cells = list()
var/list/_leafsway_still = list(LEAFSWAY_STILL, 0, 0, 0)
var/list/_leafsway_dirs = list(NORTH, SOUTH, EAST, WEST, NORTHEAST, NORTHWEST, SOUTHEAST, SOUTHWEST)

proc/LeafSwayCell(atom/movable/A)
	if(!A || !A.icon)
		return null
	if(!_leafsway_table)
		_leafsway_table = LeafWindTable()
	var/key = "[A.icon]"
	var/t = _leafsway_table[key]
	if(!t)
		return null
	var/list/C = _leafsway_cells[key]
	if(!C)
		C = list()
		for(var/part in splittext(t, ";"))
			var/eq = findtext(part, "=")
			if(!eq)
				continue
			var/list/n = splittext(copytext(part, eq + 1), ",")
			C[copytext(part, 1, eq)] = list(text2num(n[1]), text2num(n[2]), text2num(n[3]), text2num(n[4]))
		_leafsway_cells[key] = C
	var/list/cell = C["[A.icon_state]"]
	if(cell)
		return cell
	var/pr = SurfaceProfileOf(A)
	if(pr == "tree" || pr == "canopy" || pr == "foliage")
		return _leafsway_still
	return null

proc/LeafSwayTake(atom/movable/A)
	var/list/cell = LeafSwayCell(A)
	if(!cell)
		return 0
	switch(cell[1])
		if(LEAFSWAY_BASE)
			LeafSwayClear(A)
			return 0
		if(LEAFSWAY_SPLIT)
			return LeafSwaySplit(A, cell[2], cell[3], cell[4])
		if(LEAFSWAY_CLUSTER)
			return LeafSwayCluster(A)
		if(LEAFSWAY_SIDE)
			return LeafSwaySide(A, cell[2], cell[3], cell[4])
	if(A.gfx_wind_loop_key != "sway:still")
		A.gfx_wind_loop_key = "sway:still"
		LeafSwayClear(A)
		LeafSwayStopShear(A)
	return 1

proc/LeafSwayTip(atom/movable/A, lever)
	var/list/W = EnvWindAt(get_turf(A))
	var/power = clamp(sqrt(W[1] * W[1] + W[2] * W[2]) / 2, 0, 1)
	var/amp = (glob && glob.WIND_AMPLITUDE) ? glob.WIND_AMPLITUDE : 9
	var/mn = (glob && glob.WIND_MIN_PX) ? glob.WIND_MIN_PX : 6
	var/mx = (glob && glob.WIND_MAX_PX) ? glob.WIND_MAX_PX : 24
	var/aamp = amp * A.gfx_wind_response * power
	if(aamp <= 0.01)
		return list(power, 0)
	var/t = tan(clamp(aamp, -35, 35))
	var/peak = abs(t) * lever
	var/gain = 1
	if(peak > 0.01)
		if(peak < mn)
			gain = mn / peak
		else if(peak > mx)
			gain = mx / peak
	return list(power, round(t * gain * lever, 0.01))

proc/LeafSwayStopShear(atom/movable/A)
	if(!A.gfx_wind_base_transform)
		return
	A.gfx_wind_loop_id++
	animate(A, transform = A.gfx_wind_base_transform, time = 5, flags = ANIMATION_END_NOW | ANIMATION_LINEAR_TRANSFORM)

proc/LeafSwayClear(atom/movable/A)
	if(!A)
		return
	if(A.gfx_sway_crown_obj)
		var/obj/gfx_sway_crown/K = A.gfx_sway_crown_obj
		K.gfx_wind_loop_id++
		A.vis_contents -= K
		K.loc = null
		A.gfx_sway_crown_obj = null
	if(A.filters)
		var/guard = 8
		while(guard-- > 0 && A.filters["leafsway_low"])
			A.filters -= "leafsway_low"

proc/LeafSwayRest(atom/movable/A)
	if(!A || (!A.gfx_sway_crown_obj && !(A.filters && A.filters["leafsway_low"])))
		return
	LeafSwayClear(A)
	A.gfx_wind_loop_key = null

proc/LeafSwayCrown(atom/movable/A, mask_x, my)
	LeafSwayClear(A)
	A.filters += filter(type = "alpha", name = "leafsway_low", icon = LEAFWIND_SOLID_MASK, x = mask_x, y = my)
	var/obj/gfx_sway_crown/K = new
	K.filters = filter(type = "alpha", icon = LEAFWIND_SOLID_MASK, x = mask_x, y = my, flags = MASK_INVERSE)
	A.vis_contents += K
	A.gfx_sway_crown_obj = K
	return K

proc/LeafSwaySplit(atom/movable/A, c, still, mask_x)
	var/h = SurfaceIconHeight(A)
	var/list/T = LeafSwayTip(A, h)
	var/key = "split:[round(T[1], 0.02)]:[T[2]]:[c]:[still]:[mask_x]:[A.icon_state]"
	if(A.gfx_wind_loop_key == key)
		return 1
	A.gfx_wind_loop_key = key
	LeafSwayStopShear(A)
	if(!T[2])
		LeafSwayClear(A)
		return 1
	var/obj/gfx_sway_crown/K = LeafSwayCrown(A, mask_x, still - h / 2 - LEAFWIND_SOLID_MASK_HALF)
	K.gfx_wind_loop_id++
	var/k = T[2] / max(1, h - c)
	var/yc = c - h / 2
	var/matrix/ID = matrix()
	var/list/keys = list(matrix(1, k, -k * yc, 0, 1, 0), ID, matrix(1, -k, k * yc, 0, 1, 0), ID)
	GfxWindLoop(K, keys, 2.4 + T[1] * 2.2, A.gfx_wind_phase, K.gfx_wind_loop_id, null, null)
	return 1

proc/LeafSwayClusterOf(atom/movable/A)
	var/turf/T0 = get_turf(A)
	if(!T0)
		return null
	var/list/seen = list()
	var/list/queue = list(T0)
	seen[T0] = 1
	var/low = 1e9
	var/high = -1e9
	var/left = T0.x
	var/i = 1
	while(i <= queue.len && i <= LEAFSWAY_CLUSTER_SCAN)
		var/turf/T = queue[i]
		i++
		var/member = 0
		for(var/obj/O in T)
			if(O.layer != A.layer)
				continue
			var/list/cell = LeafSwayCell(O)
			if(!cell || cell[1] != LEAFSWAY_CLUSTER)
				continue
			member = 1
			var/b = (O.y - 1) * world.icon_size + O.pixel_y
			low = min(low, b)
			high = max(high, b + SurfaceIconHeight(O))
			left = min(left, O.x)
		if(!member)
			continue
		for(var/d in _leafsway_dirs)
			var/turf/N = get_step(T, d)
			if(N && !seen[N])
				seen[N] = 1
				queue += N
	if(high <= low)
		return null
	return list(low, high, left)

proc/LeafSwayCluster(atom/movable/A)
	var/list/cl = LeafSwayClusterOf(A)
	if(!cl)
		return 1
	var/lever = max(1, cl[2] - cl[1])
	var/list/T = LeafSwayTip(A, lever)
	var/key = "cluster:[round(T[1], 0.02)]:[T[2]]:[cl[1]]:[lever]:[A.icon_state]"
	if(A.gfx_wind_loop_key == key)
		return 1
	A.gfx_wind_loop_key = key
	LeafSwayClear(A)
	if(!A.gfx_wind_base_transform)
		A.gfx_wind_base_transform = A.transform ? new/matrix(A.transform) : matrix()
	A.gfx_wind_loop_id++
	if(!T[2])
		animate(A, transform = A.gfx_wind_base_transform, time = 10, flags = ANIMATION_END_NOW | ANIMATION_LINEAR_TRANSFORM)
		return 1
	var/k = T[2] / lever
	var/center = (A.y - 1) * world.icon_size + A.pixel_y + SurfaceIconHeight(A) / 2
	var/off = k * (center - cl[1])
	var/matrix/B = A.gfx_wind_base_transform
	var/list/keys = list(B * matrix(1, k, off, 0, 1, 0), B, B * matrix(1, -k, -off, 0, 1, 0), B)
	var/phase = (cl[3] * 37 + round(cl[1] / world.icon_size) * 101) % 360
	GfxWindLoop(A, keys, 2.4 + T[1] * 2.2, phase, A.gfx_wind_loop_id, null, null)
	return 1

proc/LeafSwaySide(atom/movable/A, xc, lever, mask_x)
	var/list/T = LeafSwayTip(A, lever)
	var/key = "side:[round(T[1], 0.02)]:[T[2]]:[xc]:[lever]:[A.icon_state]"
	if(A.gfx_wind_loop_key == key)
		return 1
	A.gfx_wind_loop_key = key
	LeafSwayStopShear(A)
	if(!T[2])
		LeafSwayClear(A)
		return 1
	var/obj/gfx_sway_crown/K = LeafSwayCrown(A, mask_x, 0)
	K.gfx_wind_loop_id++
	var/k = T[2] / max(1, lever)
	var/matrix/ID = matrix()
	var/list/keys = list(matrix(1, 0, 0, k, 1, -k * xc), ID, matrix(1, 0, 0, -k, 1, k * xc), ID)
	GfxWindLoop(K, keys, 2.4 + T[1] * 2.2, A.gfx_wind_phase, K.gfx_wind_loop_id, null, null)
	return 1
