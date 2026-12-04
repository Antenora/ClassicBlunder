var/global/list/map48_floor_shapes

/proc/Map48FloorShapes()
	if(!map48_floor_shapes)
		map48_floor_shapes = list()
		for(var/v in splittext("46,44,46,44,43,41,43,40,46,44,46,44,43,41,43,40,42,32,42,32,35,19,35,18,42,32,42,32,34,17,34,16,46,44,46,44,43,41,43,40,46,44,46,44,43,41,43,40,42,32,42,32,35,19,35,18,42,32,42,32,34,17,34,16,45,39,45,39,33,31,33,29,45,39,45,39,33,31,33,29,37,27,37,27,23,15,23,13,37,27,37,27,22,11,22,9,45,39,45,39,33,31,33,29,45,39,45,39,33,31,33,29,36,26,36,26,21,7,21,5,36,26,36,26,20,3,20,1,46,44,46,44,43,41,43,40,46,44,46,44,43,41,43,40,42,32,42,32,35,19,35,18,42,32,42,32,34,17,34,16,46,44,46,44,43,41,43,40,46,44,46,44,43,41,43,40,42,32,42,32,35,19,35,18,42,32,42,32,34,17,34,16,45,38,45,38,33,30,33,28,45,38,45,38,33,30,33,28,37,25,37,25,23,14,23,12,37,25,37,25,22,10,22,8,45,38,45,38,33,30,33,28,45,38,45,38,33,30,33,28,36,24,36,24,21,6,21,4,36,24,36,24,20,2,20,0", ","))
			map48_floor_shapes += text2num(v)
	return map48_floor_shapes

/proc/Map48ShapeFor(cls, mask)
	switch(cls)
		if(MAP48_FLOOR)
			var/list/F = map48_floor_shapes || Map48FloorShapes()
			return F[mask + 1]
		if(MAP48_WALL)
			return ((mask & 64) ? 0 : 1) | ((mask & 1) ? 0 : 2) | ((mask & 4) ? 0 : 4) | ((mask & 16) ? 0 : 8)
		if(MAP48_FALL)
			return ((mask & 64) ? 0 : 1) | ((mask & 4) ? 0 : 2)
	return 0

/proc/Map48RimSides(mask)
	. = 0
	if(!(mask & 1))
		. |= NORTH
	if(!(mask & 16))
		. |= SOUTH
	if(!(mask & 4))
		. |= EAST
	if(!(mask & 64))
		. |= WEST

/proc/Map48TurfSame(turf/N, k, j = "", fall = 0)
	if(!N || N.m48_kind == k)
		return 1
	if(length(j) && N.m48_join == j && (fall || N.m48_class == MAP48_FALL))
		return 1
	if(N.m48_mech == "shore")
		var/turf/W = Map48ShoreWater(N)
		return W && W.m48_kind == k
	return 0

/proc/Map48IsFall(turf/T)
	return T && T.m48_class == MAP48_FALL

/proc/Map48ShoreWater(turf/S)
	for(var/d in list(NORTH, SOUTH, EAST, WEST, NORTHEAST, NORTHWEST, SOUTHEAST, SOUTHWEST))
		var/turf/N = get_step(S, d)
		if(N && N.Water && !N.Lava && N.m48_class == MAP48_FLOOR)
			return N
	return null

/proc/Map48ShoreRefresh(turf/T)
	var/turf/W = Map48ShoreWater(T)
	var/wi = W ? W.icon : T.m48_shore_icon
	if(!wi)
		return
	var/ws = W ? "[W.m48_stem]0" : "[T.m48_shore_stem]0"
	if(!T.m48_shore_art)
		T.m48_shore_art = image(initial(T.icon), initial(T.icon_state))
	if(T.icon != wi)
		T.icon = wi
	if(T.icon_state != ws)
		T.icon_state = ws
	T.overlays -= T.m48_shore_art
	T.overlays += T.m48_shore_art

/turf/Map48/New()
	..()
	if(m48_mech == "shore")
		Map48ShoreRefresh(src)

/proc/Map48FlatSame(turf/N, k)
	if(!N)
		return 1
	for(var/obj/O in N)
		if(O.m48_kind == k)
			return 1
	return 0

/proc/Map48TurfMask(turf/T)
	var/k = T.m48_kind
	var/j = T.m48_join
	var/f = (T.m48_class == MAP48_FALL)
	var/x = T.x
	var/y = T.y
	var/z = T.z
	. = 0
	if(Map48TurfSame(locate(x, y + 1, z), k, j, f))
		. |= 1
	if(Map48TurfSame(locate(x + 1, y + 1, z), k, j, f))
		. |= 2
	if(Map48TurfSame(locate(x + 1, y, z), k, j, f))
		. |= 4
	if(Map48TurfSame(locate(x + 1, y - 1, z), k, j, f))
		. |= 8
	if(Map48TurfSame(locate(x, y - 1, z), k, j, f))
		. |= 16
	if(Map48TurfSame(locate(x - 1, y - 1, z), k, j, f))
		. |= 32
	if(Map48TurfSame(locate(x - 1, y, z), k, j, f))
		. |= 64
	if(Map48TurfSame(locate(x - 1, y + 1, z), k, j, f))
		. |= 128

/proc/Map48FlatMask(turf/T, k)
	var/x = T.x
	var/y = T.y
	var/z = T.z
	. = 0
	if(Map48FlatSame(locate(x, y + 1, z), k))
		. |= 1
	if(Map48FlatSame(locate(x + 1, y + 1, z), k))
		. |= 2
	if(Map48FlatSame(locate(x + 1, y, z), k))
		. |= 4
	if(Map48FlatSame(locate(x + 1, y - 1, z), k))
		. |= 8
	if(Map48FlatSame(locate(x, y - 1, z), k))
		. |= 16
	if(Map48FlatSame(locate(x - 1, y - 1, z), k))
		. |= 32
	if(Map48FlatSame(locate(x - 1, y, z), k))
		. |= 64
	if(Map48FlatSame(locate(x - 1, y + 1, z), k))
		. |= 128

/proc/Map48ApplyAutoBounds(obj/MapProp/Map48/P, mask)
	if(!P || !P.density || !P.m48_class)
		return
	var/x1 = 0
	var/x2 = TILE_PX
	var/y1 = 0
	var/y2 = TILE_PX
	if(P.surface_profile == "fence")
		x1 = (mask & 64) ? 0 : 18
		x2 = (mask & 4) ? TILE_PX : 30
		y1 = 0
		y2 = (mask & 1) ? TILE_PX : 20
	else if(P.surface_profile == "foliage")
		x1 = (mask & 64) ? 0 : 4
		x2 = (mask & 4) ? TILE_PX : 44
		y1 = (mask & 16) ? 0 : 6
		y2 = (mask & 1) ? TILE_PX : 28
	else
		return
	var/nw = x2 - x1
	var/nh = y2 - y1
	if(P.bound_x != x1 || P.bound_y != y1 || P.bound_width != nw || P.bound_height != nh)
		P.bound_x = x1
		P.bound_y = y1
		P.bound_width = nw
		P.bound_height = nh
		if(P.standing && isturf(P.loc))
			P.UpdateStandingLayer()

/proc/Map48RefreshTile(turf/T)
	if(!T)
		return
	if(T.m48_mech == "shore")
		Map48ShoreRefresh(T)
	if(T.m48_class)
		var/s = "[T.m48_stem][Map48ShapeFor(T.m48_class, Map48TurfMask(T))]"
		if(T.icon_state != s)
			T.icon_state = s
	var/e = T.m48_side
	for(var/obj/O in T)
		if(O.m48_side)
			e |= O.m48_side
		if(O.m48_class)
			var/m = Map48FlatMask(T, O.m48_kind)
			var/s2 = "[O.m48_stem][Map48ShapeFor(O.m48_class, m)]"
			if(O.icon_state != s2)
				O.icon_state = s2
			if(O.m48_rim)
				O.m48_rimside = Map48RimSides(m)
				e |= O.m48_rimside
			if(istype(O, /obj/MapProp/Map48))
				Map48ApplyAutoBounds(O, m)
	if(T.m48_edge != e)
		T.m48_edge = e

/proc/Map48RefreshAround(list/turfs)
	if(!turfs || !turfs.len)
		return
	var/list/done = list()
	var/n = 0
	for(var/turf/T in turfs)
		var/x = T.x
		var/y = T.y
		var/z = T.z
		for(var/dy = -1 to 1)
			for(var/dx = -1 to 1)
				var/turf/N = locate(x + dx, y + dy, z)
				if(!N || done[N])
					continue
				done[N] = 1
				Map48RefreshTile(N)
				if(++n % MAP48_REFRESH_CHUNK == 0)
					sleep(-1)

/proc/Map48RecTurfs(list/recs, from, list/out)
	for(var/i = from + 1 to recs.len)
		var/list/rec = recs[i]
		if(!islist(rec))
			continue
		var/turf/T = locate(rec["x"], rec["y"], rec["z"])
		if(T)
			out += T

/proc/Map48RefreshAction(datum/build_action/A, recFrom = 0, objFrom = 0)
	if(!A)
		return
	var/list/L = list()
	Map48RecTurfs(A.turfRecs, recFrom, L)
	Map48RecTurfs(A.createdObjs, objFrom, L)
	Map48RecTurfs(A.deletedObjs, 0, L)
	Map48RefreshAround(L)

/proc/Map48RefreshJournalText(t)
	if(!length(t))
		return
	var/list/L = list()
	for(var/line in splittext(t, "\n"))
		var/list/f = splittext(line, "\t")
		if(f.len < 5)
			continue
		if(f[1] != "TS" && f[1] != "OC" && f[1] != "OD")
			continue
		var/turf/T = locate(text2num(f[2]), text2num(f[3]), text2num(f[4]))
		if(T)
			L += T
	Map48RefreshAround(L)

/proc/Map48TileWantsBoot(turf/N)
	if(N.m48_class || N.m48_mech == "shore")
		return 1
	for(var/obj/O in N)
		if(O.m48_side || O.m48_class || istype(O, /obj/Map48Flat))
			return 1
	return 0

/proc/Map48BootPass()
	var/t0 = world.timeofday
	var/n = 0
	var/b = 0
	for(var/turf/T in Turfs)
		Map48RefreshTile(T)
		n++
		if(++b % 250 == 0)
			sleep(-1)
		var/x = T.x
		var/y = T.y
		var/z = T.z
		for(var/dy = -1 to 1)
			for(var/dx = -1 to 1)
				if(!dx && !dy)
					continue
				var/turf/N = locate(x + dx, y + dy, z)
				if(N && !N.Builder && Map48TileWantsBoot(N))
					Map48RefreshTile(N)
					n++
	var/list/objTurfs = list()
	var/c = 0
	for(var/obj/O in world)
		if(++c % 5000 == 0)
			sleep(-1)
		if(!length(O.m48_id) || (!O.m48_side && !O.m48_class && !istype(O, /obj/Map48Flat)))
			continue
		var/turf/T = O.loc
		if(isturf(T) && !T.Builder)
			objTurfs += T
	Map48RefreshAround(objTurfs)
	world.log << "BOOT map48 autotile pass: [n] built tiles and neighbors, [objTurfs.len] object tiles, [BootSeconds(t0)] s"
