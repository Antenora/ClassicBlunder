turf/var/tmp
	perdition_piece = ""
	obj/perdition_piece_obj
	obj/perdition_cover_obj
	perdition_llv = 0
	perdition_llv_ver = 0
	perdition_lrg = 0
	perdition_lrg_ver = 0
	perdition_lv = 0
	perdition_lv_ver = 0
	perdition_rg = 0
	perdition_rg_ver = 0
	perdition_rg_mark = 0

var/global/perditionTerrainLevelVer = 1
var/global/perdition_terrain_light_read = 0
var/global/list/perditionTerrainZVer = list()
var/global/perditionTerrainRegionId = 0

/datum/perdition_terrain_lip
	var/x0 = 0
	var/y0 = 0
	var/x1 = 0
	var/y1 = 0
	var/nx = 0
	var/ny = 0
	var/h = 0
	var/dface = 0
	var/dpx = 0
	var/turf/home
	var/sky = 0
	var/free = 0

/proc/PerditionTerrainCaster(turf/T)
	if(!T)
		return null
	var/datum/perdition_caster/C = PerditionCasterOf(T)
	if(C && C.kind == PERDITION_CASTER_TERRAIN && C.shape && !C.shape.stand_in)
		return C
	return null

/proc/PerditionTerrainRole(turf/T)
	var/datum/perdition_caster/C = PerditionTerrainCaster(T)
	return C ? C.role : ""

/proc/PerditionTerrainHighSide(turf/T)
	var/datum/perdition_caster/C = PerditionTerrainCaster(T)
	return C ? C.high_side : 0

/proc/PerditionTerrainDenseTop(turf/T)
	if(!T || !T.density)
		return 0
	if(T.m48_roof || Hd2dWallTop(T))
		return 1
	return PerditionTerrainRole(T) == "top"

/proc/PerditionTerrainStairs(turf/T)
	if(!T)
		return 0
	if(T.m48_mech == "stairs")
		return 1
	return PerditionStairsTurf(T)

atom/movable/var/tmp/perdition_piece_on = 0
atom/movable/var/tmp/perdition_piece_hid = 0

/proc/PerditionTerrainPieceTurfOk(turf/T)
	for(var/turf/U in range(1, T))
		if(U.density || U.m48_mech || PerditionTerrainRole(U))
			return 0
	return 1

/proc/PerditionTerrainPieceHangs(obj/O)
	var/turf/T = O.loc
	if(!isturf(T))
		return 0
	for(var/d in list(NORTH, NORTHWEST, NORTHEAST, WEST, EAST))
		var/turf/U = get_step(T, d)
		if(!U)
			continue
		for(var/obj/W in U)
			if(W != O && W.icon == O.icon && SurfaceProfileOf(W) == "wall")
				return 1
	return 0

/proc/PerditionTerrainPieceRole(obj/O)
	if(!PERDITION_PIECE_ROCK_ART)
		return ""
	if(!istype(O, /obj/Map48Above) && !istype(O, /obj/Map48Flat) && !istype(O, /obj/MapProp/Map48))
		return ""
	var/p = SurfaceProfileOf(O)
	if(p == "wall")
		return PerditionTerrainPieceRockKey(O) ? "face" : ""
	if(p == "flat_decal" && PerditionTerrainPieceHangs(O))
		return PerditionTerrainPieceRockKey(O) ? "hang" : ""
	if(p == "edge_tile" || p == "cliff_cover")
		return istype(O, /obj/Map48Above) ? "cover" : "top"
	return ""

/proc/PerditionTerrainPieceTurfs(obj/O)
	var/list/out = list()
	var/turf/T = O ? O.loc : null
	if(!isturf(T))
		return out
	var/t = world.icon_size
	var/datum/perdition_shape/S = PerditionShapeOf(O.icon, O.icon_state, O.dir)
	if(!S || S.bx1 < 0)
		out += T
		return out
	var/x0 = max(1, T.x + floor((O.pixel_x + S.bx1) / t))
	var/x1 = min(world.maxx, T.x + floor((O.pixel_x + S.bx2) / t))
	var/y0 = max(1, T.y + floor((O.pixel_y + S.by1) / t))
	var/y1 = min(world.maxy, T.y + floor((O.pixel_y + S.by2) / t))
	for(var/y = y0 to y1)
		for(var/x = x0 to x1)
			var/turf/U = locate(x, y, T.z)
			if(U)
				out += U
	return out

/proc/PerditionTerrainPieceAdd(obj/O)
	var/r = PerditionTerrainPieceRole(O)
	if(!r)
		return 0
	var/list/L = PerditionTerrainPieceTurfs(O)
	for(var/turf/T in L)
		if(!PerditionTerrainPieceTurfOk(T))
			return 0
	if(r == "cover")
		perdition_sun_canopies |= O
		PerditionCoverAttach(O)
		var/turf/CT = O.loc
		CT.perdition_cover_obj = O
		perditionTerrainDirty += CT
		return 1
	O.perdition_piece_on = 1
	if(r == "top")
		return 1
	for(var/turf/T in L)
		T.perdition_piece = r
		T.perdition_piece_obj = O
		perditionTerrainDirty += T
	return 1

/proc/PerditionTerrainPieceFace(turf/T)
	return T && (T.perdition_piece == "face" || T.perdition_piece == "hang")

/proc/PerditionTerrainPieceDrop(obj/O)
	if(O.perdition_cover)
		PerditionCoverDetach(O)
		perdition_sun_canopies -= O
		var/turf/CT = O.loc
		if(isturf(CT) && CT.perdition_cover_obj == O)
			CT.perdition_cover_obj = null
			perditionTerrainDirty += CT
		return
	if(!O.perdition_piece_on)
		return
	O.perdition_piece_on = 0
	for(var/turf/T in PerditionTerrainPieceTurfs(O))
		if(T.perdition_piece_obj == O)
			T.perdition_piece = ""
			T.perdition_piece_obj = null
		perditionTerrainDirty += T

/proc/PerditionTerrainHandFace(turf/T)
	if(!T || istype(T, /turf/swapmap_border))
		return 0
	if(T.perdition_piece == "face" && !perdition_terrain_light_read)
		return 1
	var/r = PerditionTerrainRole(T)
	if(r == "foot")
		return 1
	if(!T.density || r == "top" || r == "stairs")
		return 0
	if(T.m48_mech == "stairs")
		return 0
	if(T.m48_roof || Hd2dWallTop(T))
		return 0
	return SurfaceOcclusion(T) == OCCLUDE_FULL

/proc/PerditionTerrainExplicitTop(turf/T)
	if(T.density || T.m48_side || T.m48_roof)
		return 1
	return PerditionTerrainRole(T) == "top"

/proc/PerditionTerrainLevel(turf/T)
	if(!T)
		return 0
	if(perdition_terrain_light_read)
		if(T.perdition_llv_ver == perditionTerrainLevelVer)
			return T.perdition_llv
		T.perdition_llv_ver = perditionTerrainLevelVer
		T.perdition_llv = 0
		var/lv = _PerditionTerrainLevelCalc(T)
		T.perdition_llv = lv
		return lv
	if(T.perdition_lv_ver == perditionTerrainLevelVer)
		return T.perdition_lv
	T.perdition_lv_ver = perditionTerrainLevelVer
	T.perdition_lv = 0
	var/v = _PerditionTerrainLevelCalc(T)
	T.perdition_lv = v
	return v

/proc/_PerditionTerrainRunTop(turf/S)
	var/n = 0
	var/turf/cur = S
	while(cur && n < PERDITION_TERRAIN_FACE_MAX && PerditionTerrainHandFace(cur))
		n++
		cur = get_step(cur, SOUTH)
	return n + max(0, PerditionTerrainLevel(cur))

/proc/_PerditionTerrainLevelCalc(turf/T)
	if(PerditionTerrainStairs(T))
		var/turf/sc = get_step(T, SOUTH)
		var/k = 0
		while(sc && k < PERDITION_TERRAIN_FACE_MAX + 2 && (PerditionTerrainStairs(sc) || PerditionTerrainHandFace(sc)))
			sc = get_step(sc, SOUTH)
			k++
		return sc ? max(0, PerditionTerrainLevel(sc)) : 0
	if(PerditionTerrainHandFace(T))
		return -1
	var/turf/S = get_step(T, SOUTH)
	if(!S)
		return 0
	if(PerditionTerrainHandFace(S) && PerditionTerrainExplicitTop(T))
		return _PerditionTerrainRunTop(S)
	if(PerditionTerrainDenseTop(T))
		var/turf/dc = T
		for(var/k = 1 to PERDITION_TERRAIN_WALK)
			var/turf/DN = get_step(dc, SOUTH)
			if(!DN)
				break
			if(PerditionTerrainHandFace(DN))
				return _PerditionTerrainRunTop(DN)
			if(!PerditionTerrainDenseTop(DN))
				break
			dc = DN
		return 0
	if(T.density)
		return 0
	return _PerditionTerrainRegion(T)

/proc/_PerditionTerrainRegion(turf/T)
	if(perdition_terrain_light_read)
		if(T.perdition_lrg_ver == perditionTerrainLevelVer)
			return T.perdition_lrg
	else if(T.perdition_rg_ver == perditionTerrainLevelVer)
		return T.perdition_rg
	var/id = ++perditionTerrainRegionId
	var/list/q = list(T)
	T.perdition_rg_mark = id
	var/i = 1
	var/leak = 0
	var/best = 0
	while(i <= q.len)
		var/turf/C = q[i]
		i++
		if(q.len > PERDITION_TERRAIN_REGION_CAP)
			leak = 1
			break
		var/turf/CS = get_step(C, SOUTH)
		if(PerditionTerrainHandFace(CS))
			best = max(best, _PerditionTerrainRunTop(CS))
		for(var/d in list(NORTH, SOUTH, EAST, WEST))
			var/turf/N = get_step(C, d)
			if(!N)
				leak = 1
				continue
			if(N.perdition_rg_mark == id)
				continue
			if((C.m48_side & d) || (N.m48_side & turn(d, 180)))
				continue
			if(N.density || PerditionTerrainHandFace(N))
				var/hs = PerditionTerrainHighSide(N)
				if(hs && (turn(d, 180) & hs) && PerditionTerrainRole(N) == "top")
					best = max(best, PerditionTerrainLevel(N))
				continue
			N.perdition_rg_mark = id
			q += N
	var/v = leak ? 0 : best
	for(var/turf/R in q)
		if(perdition_terrain_light_read)
			R.perdition_lrg = v
			R.perdition_lrg_ver = perditionTerrainLevelVer
		else
			R.perdition_rg = v
			R.perdition_rg_ver = perditionTerrainLevelVer
	return v

/proc/PerditionTerrainTopShapes(turf/T)
	var/datum/perdition_caster/C = PerditionTerrainCaster(T)
	if(C && length(C.outlines))
		if(C.stairs)
			return list(C.outlines, C.lips_of, null, max(1, C.step_height))
		if(C.shape.top)
			return list(C.outlines, C.lips_of, C.face_outlines, 0)
	if(PerditionTerrainStairs(T))
		return list(list(), list(), null, 0)
	var/t = world.icon_size
	return list(list(list(0, 0, t, 0, t, t, 0, t)), list(null), null, 0)

/proc/PerditionTerrainFootY(turf/T, x)
	var/datum/perdition_caster/C = PerditionTerrainCaster(T)
	if(!C || !length(C.ground_outlines))
		return 0
	var/best = 0
	for(var/list/p in C.ground_outlines)
		var/n = p.len / 2
		for(var/i = 0, i < n, i++)
			var/j = (i + 1) % n
			var/ax = p[i * 2 + 1]
			var/ay = p[i * 2 + 2]
			var/bx = p[j * 2 + 1]
			var/by = p[j * 2 + 2]
			if(ax == bx || x < min(ax, bx) || x > max(ax, bx))
				continue
			best = max(best, ay + (by - ay) * (x - ax) / (bx - ax))
	return best

/proc/PerditionTerrainFaceDrop(turf/T, h)
	var/turf/cur = get_step(T, SOUTH)
	var/n = 0
	while(cur && n < PERDITION_TERRAIN_FACE_MAX + 2 && PerditionTerrainLevel(cur) == -1)
		cur = get_step(cur, SOUTH)
		n++
	if(!n)
		return 0
	return clamp(h - max(0, PerditionTerrainLevel(cur)), 0, PERDITION_TERRAIN_FACE_MAX)

/proc/PerditionTerrainLipsOf(turf/T, list/out)
	var/h = PerditionTerrainLevel(T)
	var/stair = PerditionTerrainStairs(T)
	if(h <= 0 && !stair)
		return
	var/t = world.icon_size
	var/list/shapes = PerditionTerrainTopShapes(T)
	var/list/polys = shapes[1]
	var/list/lipsets = shapes[2]
	var/step = shapes[4]
	if(stair && !step)
		return
	var/bx = (T.x - 1) * t
	var/by = (T.y - 1) * t
	var/area/A = T.loc
	var/sky = (A && A.sees_sky) ? 1 : 0
	for(var/pi = 1 to polys.len)
		var/list/p = polys[pi]
		var/list/ls = pi <= lipsets.len ? lipsets[pi] : null
		var/n = p.len / 2
		for(var/i = 0, i < n, i++)
			var/ax = p[i * 2 + 1]
			var/ay = p[i * 2 + 2]
			var/j = (i + 1) % n
			var/cx = p[j * 2 + 1]
			var/cy = p[j * 2 + 2]
			var/ex = cx - ax
			var/ey = cy - ay
			var/len = sqrt(ex * ex + ey * ey)
			if(len < 0.5)
				continue
			var/nx = ey / len
			var/ny = -ex / len
			if(stair)
				if(ls && !(i in ls))
					continue
				var/datum/perdition_terrain_lip/SL = new
				SL.x0 = bx + ax
				SL.y0 = by + ay
				SL.x1 = bx + cx
				SL.y1 = by + cy
				SL.nx = nx
				SL.ny = ny
				SL.h = max(0, h)
				SL.dpx = step
				SL.home = T
				SL.sky = sky
				out += SL
				continue
			var/side = 0
			if(ay == 0 && cy == 0)
				side = SOUTH
			else if(ay == t && cy == t)
				side = NORTH
			else if(ax == 0 && cx == 0)
				side = WEST
			else if(ax == t && cx == t)
				side = EAST
			if(!side && ls && !(i in ls))
				continue
			if(side)
				var/turf/N = get_step(T, side)
				if(!N || PerditionTerrainStairs(N))
					continue
				var/ln = PerditionTerrainLevel(N)
				if(side == SOUTH)
					if(ln != -1 && !(ln >= 0 && ln < h))
						continue
				else if(!(ln >= 0 && ln < h))
					continue
			var/datum/perdition_terrain_lip/L = new
			L.x0 = bx + ax
			L.y0 = by + ay
			L.x1 = bx + cx
			L.y1 = by + cy
			L.nx = nx
			L.ny = ny
			L.h = h
			L.dface = L.ny < -0.3 ? PerditionTerrainFaceDrop(T, h) : 0
			L.home = T
			L.sky = sky
			out += L

/proc/PerditionTerrainJoins(list/lips, list/cache)
	var/t = world.icon_size
	var/list/out = list()
	for(var/datum/perdition_terrain_lip/L in lips)
		if(L.dpx || L.free || !L.home)
			continue
		var/turf/T = L.home
		var/bx = (T.x - 1) * t
		var/by = (T.y - 1) * t
		var/ex = L.x1 - bx
		var/ey = L.y1 - by
		var/side = 0
		if(ex == t && ey > 0 && ey < t)
			side = EAST
		else if(ex == 0 && ey > 0 && ey < t)
			side = WEST
		else if(ey == t && ex > 0 && ex < t)
			side = NORTH
		else if(ey == 0 && ex > 0 && ex < t)
			side = SOUTH
		if(!side)
			continue
		var/turf/N = get_step(T, side)
		if(!N || PerditionTerrainLevel(N) != L.h || PerditionTerrainStairs(N))
			continue
		var/list/nl = cache[N]
		if(!nl)
			nl = list()
			PerditionTerrainLipsOf(N, nl)
			cache[N] = nl
		var/datum/perdition_terrain_lip/best
		var/bestd = t / 2
		for(var/datum/perdition_terrain_lip/M in nl)
			if(M.dpx)
				continue
			var/gap
			if(side == EAST || side == WEST)
				if(abs(M.x0 - L.x1) > 0.5)
					continue
				gap = abs(M.y0 - L.y1)
			else
				if(abs(M.y0 - L.y1) > 0.5)
					continue
				gap = abs(M.x0 - L.x1)
			if(gap < bestd)
				bestd = gap
				best = M
		if(best && bestd >= 0.5)
			out += PerditionTerrainJoinLip(L, L.x1, L.y1, best.x0, best.y0)
			continue
		if(best)
			continue
		var/cxw = bx
		var/cyw = by
		if(side == NORTH || side == SOUTH)
			cxw = bx + (ex > t / 2 ? t : 0)
			cyw = by + (side == NORTH ? t : 0)
		else
			cxw = bx + (side == EAST ? t : 0)
			cyw = by + (ey > t / 2 ? t : 0)
		var/turf/D = locate(T.x + (cxw > bx ? 1 : -1), T.y + (cyw > by ? 1 : -1), T.z)
		if(!D || PerditionTerrainLevel(D) != L.h || PerditionTerrainStairs(D))
			continue
		var/list/dl = cache[D]
		if(!dl)
			dl = list()
			PerditionTerrainLipsOf(D, dl)
			cache[D] = dl
		var/datum/perdition_terrain_lip/dbest
		var/dd = t / 2
		for(var/datum/perdition_terrain_lip/M in dl)
			if(M.dpx)
				continue
			var/g
			if(abs(M.x0 - cxw) < 0.5)
				g = abs(M.y0 - cyw)
			else if(abs(M.y0 - cyw) < 0.5)
				g = abs(M.x0 - cxw)
			else
				continue
			if(g < dd)
				dd = g
				dbest = M
		if(!dbest)
			continue
		if(abs(cxw - L.x1) + abs(cyw - L.y1) >= 0.5)
			out += PerditionTerrainJoinLip(L, L.x1, L.y1, cxw, cyw)
		if(abs(dbest.x0 - cxw) + abs(dbest.y0 - cyw) >= 0.5)
			out += PerditionTerrainJoinLip(L, cxw, cyw, dbest.x0, dbest.y0)
	return out

/proc/PerditionTerrainJoinLip(datum/perdition_terrain_lip/L, x0, y0, x1, y1)
	var/dx = x1 - x0
	var/dy = y1 - y0
	var/len = max(0.01, sqrt(dx * dx + dy * dy))
	var/datum/perdition_terrain_lip/J = new
	J.x0 = x0
	J.y0 = y0
	J.x1 = x1
	J.y1 = y1
	J.nx = dy / len
	J.ny = -dx / len
	J.h = L.h
	J.dface = J.ny < -0.3 ? L.dface : 0
	J.home = L.home
	J.sky = L.sky
	return J

/proc/PerditionTerrainLipMerge(list/lips)
	var/list/out = list()
	var/list/groups = list()
	for(var/datum/perdition_terrain_lip/L in lips)
		var/k = "[round(L.nx, 0.001)],[round(L.ny, 0.001)],[L.h],[L.dface],[L.dpx],[L.sky],[L.free],[round(L.nx * L.x0 + L.ny * L.y0, 0.5)]"
		var/list/g = groups[k]
		if(!g)
			g = list()
			groups[k] = g
		g += L
	for(var/k in groups)
		var/list/g = groups[k]
		var/merged = 1
		while(merged && g.len > 1)
			merged = 0
			for(var/datum/perdition_terrain_lip/A in g)
				for(var/datum/perdition_terrain_lip/B in g)
					if(A == B)
						continue
					if(abs(A.x1 - B.x0) < 0.5 && abs(A.y1 - B.y0) < 0.5)
						A.x1 = B.x1
						A.y1 = B.y1
						g -= B
						merged = 1
						break
				if(merged)
					break
		out += g
	return out

/proc/PerditionTerrainClipRect(list/poly, rx0, ry0, rx1, ry1)
	var/list/cur = poly
	for(var/edge = 1 to 4)
		if(cur.len < 6)
			return list()
		var/list/nxt = list()
		var/n = cur.len / 2
		for(var/i = 0, i < n, i++)
			var/px = cur[i * 2 + 1]
			var/py = cur[i * 2 + 2]
			var/j = (i + 1) % n
			var/qx = cur[j * 2 + 1]
			var/qy = cur[j * 2 + 2]
			var/pin
			var/qin
			var/t
			switch(edge)
				if(1)
					pin = px >= rx0
					qin = qx >= rx0
					t = (qx != px) ? (rx0 - px) / (qx - px) : 0
				if(2)
					pin = px <= rx1
					qin = qx <= rx1
					t = (qx != px) ? (rx1 - px) / (qx - px) : 0
				if(3)
					pin = py >= ry0
					qin = qy >= ry0
					t = (qy != py) ? (ry0 - py) / (qy - py) : 0
				if(4)
					pin = py <= ry1
					qin = qy <= ry1
					t = (qy != py) ? (ry1 - py) / (qy - py) : 0
			if(pin)
				nxt += px
				nxt += py
				if(!qin)
					nxt += px + (qx - px) * t
					nxt += py + (qy - py) * t
			else if(qin)
				nxt += px + (qx - px) * t
				nxt += py + (qy - py) * t
		cur = nxt
	return cur

/proc/PerditionTerrainInTri(px, py, ax, ay, bx, by, cx, cy)
	var/d1 = (px - bx) * (ay - by) - (ax - bx) * (py - by)
	var/d2 = (px - cx) * (by - cy) - (bx - cx) * (py - cy)
	var/d3 = (px - ax) * (cy - ay) - (cx - ax) * (py - ay)
	var/neg = (d1 < 0) || (d2 < 0) || (d3 < 0)
	var/pos = (d1 > 0) || (d2 > 0) || (d3 > 0)
	return !(neg && pos)

/proc/PerditionTerrainTriangulate(list/p)
	var/list/out = list()
	var/n = p.len / 2
	if(n < 3)
		return out
	var/a2 = 0
	for(var/i = 0, i < n, i++)
		var/j = (i + 1) % n
		a2 += p[i * 2 + 1] * p[j * 2 + 2] - p[j * 2 + 1] * p[i * 2 + 2]
	var/sgn = a2 >= 0 ? 1 : -1
	var/list/idx = list()
	for(var/i = 0, i < n, i++)
		idx += i
	var/guard = 0
	while(idx.len > 3 && guard < 400)
		guard++
		var/found = 0
		for(var/k = 1 to idx.len)
			var/ia = idx[(k + idx.len - 2) % idx.len + 1]
			var/ib = idx[k]
			var/ic = idx[k % idx.len + 1]
			var/ax = p[ia * 2 + 1]
			var/ay = p[ia * 2 + 2]
			var/bx = p[ib * 2 + 1]
			var/by = p[ib * 2 + 2]
			var/cx = p[ic * 2 + 1]
			var/cy = p[ic * 2 + 2]
			var/cr = (bx - ax) * (cy - by) - (by - ay) * (cx - bx)
			if(cr * sgn <= 0)
				continue
			var/ear = 1
			for(var/q in idx)
				if(q == ia || q == ib || q == ic)
					continue
				if(PerditionTerrainInTri(p[q * 2 + 1], p[q * 2 + 2], ax, ay, bx, by, cx, cy))
					ear = 0
					break
			if(!ear)
				continue
			out += list(ax, ay, bx, by, cx, cy)
			idx.Cut(k, k + 1)
			found = 1
			break
		if(!found)
			break
	if(idx.len == 3)
		out += list(p[idx[1] * 2 + 1], p[idx[1] * 2 + 2], p[idx[2] * 2 + 1], p[idx[2] * 2 + 2], p[idx[3] * 2 + 1], p[idx[3] * 2 + 2])
	return out

/proc/PerditionTerrainSnapEdge(list/p)
	var/t = world.icon_size
	var/list/q = p.Copy()
	for(var/i = 1 to q.len)
		if(q[i] > 0 && q[i] <= 2)
			q[i] = 0
		else if(q[i] < t && q[i] >= t - 2)
			q[i] = t
	return q

/proc/PerditionTerrainPolyArea(list/p)
	var/a = 0
	var/n = p.len / 2
	for(var/i = 0, i < n, i++)
		var/j = (i + 1) % n
		a += p[i * 2 + 1] * p[j * 2 + 2] - p[j * 2 + 1] * p[i * 2 + 2]
	return abs(a) / 2

/proc/PerditionTerrainShadeAt(turf/T, px, py)
	if(!T)
		return 0
	var/l = PerditionTerrainLevel(T)
	if(l < 0)
		return 0
	var/list/sun = PerditionTerrainSun()
	var/t = world.icon_size
	var/wx = (T.x - 1) * t + px
	var/wy = (T.y - 1) * t + py
	var/best = 0
	for(var/cy = floor((T.y - 1) / PERDITION_TERRAIN_CHUNK) - 1 to floor((T.y - 1) / PERDITION_TERRAIN_CHUNK) + 2)
		for(var/cx = floor((T.x - 1) / PERDITION_TERRAIN_CHUNK) - 1 to floor((T.x - 1) / PERDITION_TERRAIN_CHUNK) + 1)
			var/datum/perdition_terrain_chunk/C = PerditionTerrainChunkAt(T.z, cx, cy)
			if(!C || !C.built)
				continue
			for(var/datum/perdition_terrain_lip/L in C.lips)
				if(!L.sky || (L.free && !L.dpx))
					continue
				if(L.dpx ? L.h != l : L.h <= l)
					continue
				var/d = L.dpx ? L.dpx : (L.h - l) * t
				var/ox = L.x0
				var/oy = L.y0 - d
				var/ux = L.x1 - L.x0
				var/uy = L.y1 - L.y0
				var/vx = sun[1] * d
				var/vy = sun[2] * d
				var/den = ux * vy - uy * vx
				if(abs(den) < 0.001)
					continue
				var/rx = wx - ox
				var/ry = wy - oy
				var/s = (rx * vy - ry * vx) / den
				var/r = (ux * ry - uy * rx) / den
				if(s < 0 || s > 1 || r < 0 || r > 1)
					continue
				var/cov = r <= glob.PERDITION_TERRAIN_TIP ? 1 : 1 - (r - glob.PERDITION_TERRAIN_TIP) / max(0.01, 1 - glob.PERDITION_TERRAIN_TIP)
				best = max(best, cov)
				if(best >= 1)
					return 1
	return best

/proc/PerditionTerrainEdgeAlong(turf/T, fx, fy, dx, dy, max_px)
	if(!T)
		return null
	var/t = world.icon_size
	var/l0 = PerditionTerrainLevel(T)
	if(l0 < 0)
		return null
	var/dl = sqrt(dx * dx + dy * dy)
	if(dl <= 0)
		return null
	dx /= dl
	dy /= dl
	var/wx = (T.x - 1) * t + fx
	var/wy = (T.y - 1) * t + fy
	var/step = max(2, t / 8)
	for(var/s = step, s <= max_px, s += step)
		var/qx = wx + dx * s
		var/qy = wy + dy * s
		var/turf/Q = locate(floor(qx / t) + 1, floor(qy / t) + 1, T.z)
		if(!Q)
			return list(s, 0)
		var/lq = PerditionTerrainLevel(Q)
		if(lq == l0)
			continue
		if(lq < 0)
			return list(s, -t)
		return list(s, (l0 - lq) * t)
	return null
