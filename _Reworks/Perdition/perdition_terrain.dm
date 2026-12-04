globalTracker
	var/tmp
		PERDITION_TERRAIN_FACE_SHADE = 0.6
		PERDITION_TERRAIN_AO_ALPHA = 150
		PERDITION_TERRAIN_AO_LEN = 0.45
		PERDITION_TERRAIN_MAX_LEN = 3.5
		PERDITION_TERRAIN_TIP = 0.78
		PERDITION_TERRAIN_GLIDE = 100
		PERDITION_TERRAIN_BUILDS_PER_SWEEP = 8
		PERDITION_TERRAIN_PRIME_BUILDS = 24
		PERDITION_TERRAIN_SEAM = 1.5

client/var/tmp
	list/perdition_terrain_screen
	list/perdition_terrain_faces
	list/perdition_terrain_strips
	perdition_terrain_style

/datum/perdition_terrain_chunk
	var/z = 0
	var/cx = 0
	var/cy = 0
	var/built = 0
	var/levels = 0
	var/levels_ver = 0
	var/wanted = 0
	var/list/lips
	var/list/ovs
	var/list/strips
	var/list/pieces
	var/list/hid

/obj/perdition_terrain_shadow
	icon = PERDITION_TERRAIN_ICON
	icon_state = "strip"
	layer = 1
	density = 0
	mouse_opacity = 0
	Savable = 0
	gfx_transient_visual = 1
	surface_profile = "floor"
	var/tmp/datum/perdition_terrain_lip/lip
	var/tmp/recv = 0

/obj/perdition_terrain_master
	appearance_flags = PLANE_MASTER | PIXEL_SCALE
	screen_loc = "LEFT,BOTTOM"
	mouse_opacity = 0
	layer = BACKGROUND_LAYER

/obj/perdition_terrain_relay
	screen_loc = "SOUTHWEST"
	mouse_opacity = 0

var/global/list/perditionTerrainChunks = list()
var/global/list/perditionTerrainLive = list()
var/global/list/perditionTerrainPool = list()
var/global/perditionTerrainEpoch = 0
var/global/perditionTerrainSunKey
var/global/perditionTerrainBuildMs = 0
var/global/perditionTerrainBuilds = 0
var/global/perditionTerrainAimMs = 0
var/global/perditionTerrainAims = 0
var/global/list/perditionTerrainMaskColor = list(1,0,0,0, 0,1,0,0, 0,0,1,0, 0,0,0,255, 0,0,0,0)
var/global/perditionTerrainBoot = _PerditionTerrainBoot()

/proc/PerditionTerrainTargetPlane()
	return PERDITION_SHADOW_PLANE

/proc/PerditionTerrainBuffered()
	return 1

/proc/PerditionTerrainSun()
	var/vx
	var/vy
	var/a = 0
	var/tint
	var/elev = 0
	var/moon = 0
	var/datum/perdition_sun/S = PerditionSunState()
	if(S)
		vx = S.dir_x * S.length_k
		vy = S.dir_y * S.length_k
		a = round(255 * clamp(S.strength, 0, 1))
		elev = clamp(sin(S.elevation), 0, 1)
		moon = S.is_moon
	var/m = sqrt(vx * vx + vy * vy)
	if(m > glob.PERDITION_TERRAIN_MAX_LEN)
		vx *= glob.PERDITION_TERRAIN_MAX_LEN / m
		vy *= glob.PERDITION_TERRAIN_MAX_LEN / m
	return list(vx, vy, a, tint, elev, moon)

/proc/PerditionTerrainFaceMiss(list/sun, nx, ny)
	var/ratio = max(0, -(nx * sun[1] + ny * sun[2]))
	return 1 - min(1, ratio)

/proc/PerditionTerrainChunkAt(z, cx, cy, make = FALSE)
	if(cx < 0 || cy < 0 || z < 1 || z > world.maxz)
		return null
	if(cx * PERDITION_TERRAIN_CHUNK >= world.maxx || cy * PERDITION_TERRAIN_CHUNK >= world.maxy)
		return null
	var/k = "[z]:[cx]:[cy]"
	var/datum/perdition_terrain_chunk/C = perditionTerrainChunks[k]
	if(!C && make)
		C = new
		C.z = z
		C.cx = cx
		C.cy = cy
		perditionTerrainChunks[k] = C
	return C

/proc/PerditionTerrainChunkLevels(datum/perdition_terrain_chunk/C)
	if(!C)
		return 0
	if(C.levels_ver == perditionTerrainLevelVer)
		return C.levels
	var/m = 0
	var/x0 = C.cx * PERDITION_TERRAIN_CHUNK + 1
	var/y0 = C.cy * PERDITION_TERRAIN_CHUNK + 1
	for(var/ty = y0 to min(world.maxy, y0 + PERDITION_TERRAIN_CHUNK - 1))
		for(var/tx = x0 to min(world.maxx, x0 + PERDITION_TERRAIN_CHUNK - 1))
			var/l = PerditionTerrainLevel(locate(tx, ty, C.z))
			if(l >= 0)
				m |= (1 << min(l, 8))
	C.levels = m
	C.levels_ver = perditionTerrainLevelVer
	return m

/proc/PerditionTerrainImage(state, ox, oy, ux, uy, vx, vy, pl, lay, a)
	var/w = PERDITION_TERRAIN_ART_PX
	var/image/I = image(PERDITION_TERRAIN_ICON, null, state)
	I.transform = matrix((ux - ox) / w, (vx - ox) / w, (ux + vx) / 2 - w / 2, (uy - oy) / w, (vy - oy) / w, (uy + vy) / 2 - w / 2)
	I.plane = pl
	I.layer = lay
	I.alpha = a
	I.appearance_flags = RESET_COLOR | RESET_ALPHA | RESET_TRANSFORM | KEEP_APART
	return I

/proc/PerditionTerrainAdd(datum/perdition_terrain_chunk/C, turf/T, image/I)
	T.overlays += I
	C.ovs += T
	C.ovs += I

/proc/PerditionTerrainPolyImages(list/p, pl, lay, a)
	var/list/out = list()
	var/n = p.len / 2
	if(n < 3)
		return out
	if(n == 4)
		var/rect = 1
		for(var/i = 0, i < 4, i++)
			var/j = (i + 1) % 4
			if(p[i * 2 + 1] != p[j * 2 + 1] && p[i * 2 + 2] != p[j * 2 + 2])
				rect = 0
				break
		if(rect)
			var/mnx = min(p[1], p[3], p[5], p[7])
			var/mxx = max(p[1], p[3], p[5], p[7])
			var/mny = min(p[2], p[4], p[6], p[8])
			var/mxy = max(p[2], p[4], p[6], p[8])
			out += PerditionTerrainImage("solid", mnx, mny, mxx, mny, mnx, mxy, pl, lay, a)
			return out
	var/list/tri = PerditionTerrainTriangulate(p)
	for(var/i = 1, i + 5 <= tri.len, i += 6)
		out += PerditionTerrainImage("tri", tri[i], tri[i + 1], tri[i + 2], tri[i + 3], tri[i + 4], tri[i + 5], pl, lay, a)
	return out

/proc/PerditionTerrainTopMask(datum/perdition_terrain_chunk/C, turf/T, h)
	var/pl = PERDITION_TERRAIN_RAISED_PLANE
	if(h == 1)
		pl = PERDITION_TERRAIN_TOP1_PLANE
	else if(h == 2)
		pl = PERDITION_TERRAIN_TOP2_PLANE
	var/list/shapes = PerditionTerrainTopShapes(T)
	for(var/list/p in shapes[1])
		for(var/image/I in PerditionTerrainPolyImages(PerditionTerrainSnapEdge(p), pl, 1, 1))
			PerditionTerrainAdd(C, T, I)
	var/list/bands = shapes[3]
	if(!length(bands))
		return
	var/area/A = T.loc
	if(!A || !A.sees_sky)
		return
	var/t = world.icon_size
	for(var/list/f in bands)
		var/n = f.len / 2
		if(n < 3)
			continue
		var/sx = 0
		var/sy = 0
		for(var/i = 0, i < n, i++)
			sx += f[i * 2 + 1]
			sy += f[i * 2 + 2]
		sx /= n
		sy /= n
		var/fp = PERDITION_TERRAIN_FACE_S_PLANE
		if(sy > t * 0.35)
			fp = sx > t / 2 ? PERDITION_TERRAIN_FACE_SE_PLANE : PERDITION_TERRAIN_FACE_SW_PLANE
		for(var/image/I in PerditionTerrainPolyImages(f, fp, 1, 1))
			PerditionTerrainAdd(C, T, I)

/proc/PerditionTerrainFacePlane(datum/perdition_terrain_lip/L)
	if(L.nx > 0.38)
		return PERDITION_TERRAIN_FACE_SE_PLANE
	if(L.nx < -0.38)
		return PERDITION_TERRAIN_FACE_SW_PLANE
	return PERDITION_TERRAIN_FACE_S_PLANE

/proc/PerditionTerrainFaceMask(datum/perdition_terrain_chunk/C, datum/perdition_terrain_lip/L)
	if(!L.sky || L.ny > -0.3 || L.dface <= 0 || L.dpx || L.free)
		return
	var/t = world.icon_size
	var/dh = L.dface * t
	var/list/par = list(L.x0, L.y0, L.x1, L.y1, L.x1, L.y1 - dh, L.x0, L.y0 - dh)
	var/pl = PerditionTerrainFacePlane(L)
	var/z = L.home.z
	var/tx0 = floor(min(L.x0, L.x1) / t) + 1
	var/tx1 = floor((max(L.x0, L.x1) - 0.01) / t) + 1
	var/ty0 = floor((min(L.y0, L.y1) - dh) / t) + 1
	var/ty1 = floor((max(L.y0, L.y1) - 0.01) / t) + 1
	for(var/ty = ty0 to ty1)
		for(var/tx = tx0 to tx1)
			var/turf/T = locate(tx, ty, z)
			if(!T)
				continue
			if(PerditionTerrainPieceFace(T) && T.perdition_piece_obj)
				PerditionTerrainPieceMask(C, T.perdition_piece_obj)
				continue
			var/bx = (tx - 1) * t
			var/by = (ty - 1) * t
			var/list/q = PerditionTerrainClipRect(par, bx, by, bx + t, by + t)
			if(q.len < 6 || PerditionTerrainPolyArea(q) < 2)
				continue
			for(var/i = 1, i <= q.len, i += 2)
				q[i] -= bx
				q[i + 1] -= by
			for(var/image/I in PerditionTerrainPolyImages(q, pl, 1, 1))
				PerditionTerrainAdd(C, T, I)

/proc/PerditionTerrainAO(datum/perdition_terrain_chunk/C, datum/perdition_terrain_lip/L)
	if(L.ny > 0.3 || L.dpx || L.free)
		return
	var/t = world.icon_size
	var/z = L.home.z
	var/d = 0
	if(L.dface > 0)
		d = L.dface
	else
		var/mx = (L.x0 + L.x1) / 2 + L.nx * 4
		for(var/k = L.h - 1, k >= 0, k--)
			var/my = (L.y0 + L.y1) / 2 - (L.h - k) * t + L.ny * 4
			var/turf/P = locate(floor(mx / t) + 1, floor(my / t) + 1, z)
			if(P && PerditionTerrainLevel(P) == k)
				d = L.h - k
				break
	if(d <= 0)
		return
	var/len = glob.PERDITION_TERRAIN_AO_LEN * t
	var/b0x = L.x0
	var/b0y = L.y0 - d * t
	var/b1x = L.x1
	var/b1y = L.y1 - d * t
	var/turf/A = locate(floor(((b0x + b1x) / 2 + L.nx * 2) / t) + 1, floor(((b0y + b1y) / 2 + L.ny * 2) / t) + 1, z)
	if(!A)
		return
	var/ax = (A.x - 1) * t
	var/ay = (A.y - 1) * t
	var/image/I = PerditionTerrainImage("ao", b0x - ax, b0y - ay, b1x - ax, b1y - ay, b0x + L.nx * len - ax, b0y + L.ny * len - ay, SHADOW_PLANE, 0.5, glob.PERDITION_TERRAIN_AO_ALPHA)
	PerditionTerrainAdd(C, A, I)

/proc/PerditionTerrainChunkClear(datum/perdition_terrain_chunk/C)
	if(C.ovs)
		for(var/i = 1, i < C.ovs.len, i += 2)
			var/turf/T = C.ovs[i]
			T.overlays -= C.ovs[i + 1]
	C.ovs = null
	C.pieces = null
	for(var/obj/O in C.hid)
		if(O.perdition_piece_hid)
			O.alpha = O.perdition_piece_hid
			O.perdition_piece_hid = 0
	C.hid = null
	PerditionTerrainChunkDropStrips(C)
	C.lips = null
	C.built = 0

#if fexists("../../Icons/Private/Perdition/perdition_piece_rock.dmi") || fexists("Icons/Private/Perdition/perdition_piece_rock.dmi")
#define PERDITION_PIECE_ROCK_ART 1
#define PERDITION_PIECE_ROCK 'Icons/Private/Perdition/perdition_piece_rock.dmi'
#else
#define PERDITION_PIECE_ROCK_ART 0
#define PERDITION_PIECE_ROCK 'Icons/CharacterRig/blank.dmi'
#endif

var/list/perdition_piece_rock_states

/proc/PerditionTerrainPieceRockStates()
	if(isnull(perdition_piece_rock_states))
		perdition_piece_rock_states = list()
		if(PERDITION_PIECE_ROCK_ART)
			for(var/s in icon_states(PERDITION_PIECE_ROCK))
				perdition_piece_rock_states[s] = 1
	return perdition_piece_rock_states

/proc/PerditionTerrainPieceRockKey(obj/O)
	var/list/R = PerditionTerrainPieceRockStates()
	if(!R.len)
		return null
	var/k = PerditionTerrainPieceKeyOf(O)
	return (k && R["[k]_0_0"]) ? k : null

#define PERDITION_TERRAIN_ARCH_PLANE -62

/proc/PerditionTerrainPieceKeyOf(obj/O)
	var/f = "[O.icon]"
	var/i = findtext(f, "Map48/")
	if(!i)
		return null
	var/list/p = splittext(copytext(f, i + 6), "/")
	if(p.len < 3 || !findtext(p[3], ".dmi"))
		return null
	return "[p[1]]_[p[2]]_[copytext(p[3], 1, findtext(p[3], ".dmi"))]_[O.icon_state]"

/proc/PerditionTerrainPieceShadeKey(obj/O)
	var/list/R = PerditionTerrainPieceRockStates()
	if(!R.len)
		return null
	var/k = PerditionTerrainPieceKeyOf(O)
	return (k && R["[k]_shade"]) ? k : null

/proc/PerditionTerrainLegEdge(z, tx, ty, east)
	var/t = world.icon_size
	var/turf/T = locate(tx, ty, z)
	var/edge = null
	for(var/i = 1 to 12)
		if(!PerditionTerrainPieceFace(T))
			break
		var/obj/O = T.perdition_piece_obj
		if(O && isturf(O.loc))
			var/datum/perdition_shape/S = PerditionShapeOf(O.icon, O.icon_state, O.dir)
			if(S && S.bx1 >= 0)
				edge = (O.x - 1) * t + O.pixel_x + (east ? S.foot_x1 : S.foot_x2 + 1)
		T = locate(T.x, T.y - 1, T.z)
	return edge

/proc/PerditionTerrainArchShade(datum/perdition_terrain_chunk/C, turf/T)
	if(!PERDITION_PIECE_ROCK_ART || PerditionTerrainPieceFace(T) || !PerditionTerrainPieceFace(get_step(T, WEST)))
		return
	var/turf/E = T
	var/n = 0
	while(E && E.perdition_cover_obj && !PerditionTerrainPieceFace(E) && n < 6)
		E = get_step(E, EAST)
		n++
	if(!PerditionTerrainPieceFace(E))
		return
	for(var/x = T.x to E.x - 1)
		var/turf/G = locate(x, T.y - 1, T.z)
		var/k = 0
		while(G && G.perdition_cover_obj && !PerditionTerrainPieceFace(G) && k < 3)
			G = get_step(G, SOUTH)
			k++
		if(!G || PerditionTerrainPieceFace(G))
			return
	var/t = world.icon_size
	var/top = null
	for(var/x = T.x to E.x - 1)
		var/turf/U = locate(x, T.y, T.z)
		var/obj/O = U.perdition_cover_obj
		var/datum/perdition_shape/S = PerditionShapeOf(O.icon, O.icon_state, O.dir)
		var/b = (O.y - 1) * t + O.pixel_y + ((S && S.by1 >= 0) ? S.by1 : 0)
		top = isnull(top) ? b : max(top, b)
	var/wf = PerditionTerrainPieceFoot(T.z, T.x - 1, T.y)
	var/ef = PerditionTerrainPieceFoot(T.z, E.x, E.y)
	var/foot = (T.y - 1) * t
	if(!isnull(wf) || !isnull(ef))
		foot = min(isnull(wf) ? ef : wf, isnull(ef) ? wf : ef)
	var/wx = PerditionTerrainLegEdge(T.z, T.x - 1, T.y, 0)
	var/ex = PerditionTerrainLegEdge(T.z, E.x, E.y, 1)
	if(isnull(wx))
		wx = (T.x - 1) * t - t * glob.PERDITION_TERRAIN_ARCH_PAD
	if(isnull(ex))
		ex = (E.x - 1) * t + t * glob.PERDITION_TERRAIN_ARCH_PAD
	if(ex - wx < t / 4)
		return
	var/x0 = wx
	var/x1 = ex
	var/y1 = top + t * glob.PERDITION_TERRAIN_ARCH_RISE
	var/y0 = foot - t * glob.PERDITION_TERRAIN_ARCH_SPILL
	if(y1 - y0 < t / 2)
		return
	var/cx = (x0 + x1) / 2
	var/cy = (y0 + y1) / 2
	var/turf/A = locate(floor(cx / t) + 1, floor(cy / t) + 1, T.z)
	if(!A)
		return
	var/image/I = image(PERDITION_PIECE_ROCK, null, "engine_arch_shade")
	I.transform = matrix((x1 - x0) / t, 0, cx - ((A.x - 1) * t + t / 2), 0, (y1 - y0) / t, cy - ((A.y - 1) * t + t / 2))
	I.plane = PERDITION_TERRAIN_ARCH_PLANE
	I.layer = 1
	I.appearance_flags = RESET_COLOR | RESET_ALPHA | RESET_TRANSFORM | KEEP_APART
	PerditionTerrainAdd(C, A, I)
	for(var/x = T.x to E.x - 1)
		for(var/y = T.y, y >= floor(foot / t) + 1, y--)
			var/turf/U = locate(x, y, T.z)
			if(!U)
				continue
			for(var/obj/O in U)
				if(!O.perdition_piece_hid && PerditionTerrainPieceShadeKey(O))
					O.perdition_piece_hid = O.alpha || 255
					O.alpha = 0
					if(!C.hid)
						C.hid = list()
					C.hid += O

/proc/PerditionTerrainPieceMask(datum/perdition_terrain_chunk/C, obj/O, pl = PERDITION_TERRAIN_FACE_S_PLANE)
	if(!C.pieces)
		C.pieces = list()
	var/k = "\ref[O]|[pl]"
	if(k in C.pieces)
		return
	C.pieces += k
	var/turf/A = O.loc
	var/r = PerditionTerrainPieceRockKey(O)
	if(!isturf(A) || !r)
		return
	var/list/R = PerditionTerrainPieceRockStates()
	var/t = world.icon_size
	var/rows = 0
	while(R["[r]_0_[rows]"])
		rows++
	for(var/y = 0 to rows - 1)
		var/x = 0
		while(R["[r]_[x]_[y]"])
			var/image/I = image(PERDITION_PIECE_ROCK, null, "[r]_[x]_[y]")
			I.pixel_x = O.pixel_x + x * t
			I.pixel_y = O.pixel_y + (rows - 1 - y) * t
			I.plane = pl
			I.layer = 1
			I.appearance_flags = RESET_COLOR | RESET_ALPHA | RESET_TRANSFORM | KEEP_APART
			PerditionTerrainAdd(C, A, I)
			x++

/proc/PerditionTerrainFaceArt(datum/perdition_terrain_chunk/C, turf/F)
	if(PerditionTerrainPieceFace(F) && F.perdition_piece_obj)
		PerditionTerrainPieceMask(C, F.perdition_piece_obj)
		return
	var/t = world.icon_size
	var/datum/perdition_caster/K = PerditionTerrainCaster(F)
	var/list/polys = (K && length(K.face_outlines)) ? K.face_outlines : list(list(0, 0, t, 0, t, t, 0, t))
	for(var/list/p in polys)
		for(var/image/I in PerditionTerrainPolyImages(p, PERDITION_TERRAIN_FACE_S_PLANE, 1, 1))
			PerditionTerrainAdd(C, F, I)

/proc/PerditionTerrainFreeLip(turf/T, x0, y0, x1, y1, h, dpx, dface, sky)
	var/datum/perdition_terrain_lip/L = new
	var/len = max(0.01, sqrt((x1 - x0) ** 2 + (y1 - y0) ** 2))
	L.x0 = x0
	L.y0 = y0
	L.x1 = x1
	L.y1 = y1
	L.nx = (y1 - y0) / len
	L.ny = -(x1 - x0) / len
	L.h = h
	L.dpx = dpx
	L.dface = dface
	L.home = T
	L.sky = sky
	L.free = 1
	return L

/proc/PerditionTerrainFreeFace(datum/perdition_terrain_chunk/C, turf/T, list/out)
	var/turf/N = get_step(T, NORTH)
	if(!N || PerditionTerrainLevel(N) == -1 || N.perdition_piece == "hang" || PerditionTerrainStairs(N))
		return
	var/n = 0
	var/turf/B
	var/turf/cur = T
	while(cur && n < PERDITION_TERRAIN_FACE_MAX && (PerditionTerrainHandFace(cur) || cur.perdition_piece == "hang"))
		n++
		B = cur
		cur = get_step(cur, SOUTH)
	if(!n || !cur)
		return
	var/g = max(0, PerditionTerrainLevel(cur))
	if(PerditionTerrainLevel(N) > g)
		return
	var/area/A = T.loc
	var/sky = (A && A.sees_sky) ? 1 : 0
	var/t = world.icon_size
	var/bx = (T.x - 1) * t
	var/top = T.y * t
	for(var/k = 0 to n - 1)
		PerditionTerrainFaceArt(C, locate(T.x, T.y - k, T.z))
	out += PerditionTerrainFreeLip(T, bx, top, bx + t, top, g + n, 0, n, sky)
	if(T.perdition_piece_obj)
		return
	var/fy = (B.y - 1) * t
	var/w = PERDITION_TERRAIN_FOOT_STEP
	var/flat0 = -1
	var/flatd = 0
	for(var/x = 0, x < t, x += w)
		var/xe = min(t, x + w)
		var/fa = PerditionTerrainFootY(B, x)
		var/fe = PerditionTerrainFootY(B, xe)
		var/d = round(n * t - (fa + fe) / 2)
		if(fa == 0 && fe == 0 && d == n * t)
			if(flat0 < 0)
				flat0 = x
				flatd = d
			continue
		if(flat0 >= 0)
			out += PerditionTerrainFreeLip(T, bx + flat0, top, bx + x, top, g, flatd, 0, sky)
			flat0 = -1
		if(d > 0)
			out += PerditionTerrainFreeLip(T, bx + x, fy + fa + d, bx + xe, fy + fe + d, g, d, 0, sky)
	if(flat0 >= 0)
		out += PerditionTerrainFreeLip(T, bx + flat0, top, bx + t, top, g, flatd, 0, sky)

/proc/PerditionTerrainChunkBuild(datum/perdition_terrain_chunk/C)
	var/t0 = world.timeofday
	PerditionTerrainChunkClear(C)
	C.ovs = list()
	var/list/raw = list()
	var/x0 = C.cx * PERDITION_TERRAIN_CHUNK + 1
	var/y0 = C.cy * PERDITION_TERRAIN_CHUNK + 1
	for(var/ty = y0 to min(world.maxy, y0 + PERDITION_TERRAIN_CHUNK - 1))
		for(var/tx = x0 to min(world.maxx, x0 + PERDITION_TERRAIN_CHUNK - 1))
			var/turf/T = locate(tx, ty, C.z)
			if(T && T.perdition_cover_obj)
				PerditionTerrainArchShade(C, T)
			if(PerditionTerrainStairs(T))
				PerditionTerrainLipsOf(T, raw)
				continue
			var/h = PerditionTerrainLevel(T)
			if(h == -1 || T.perdition_piece == "hang")
				PerditionTerrainFreeFace(C, T, raw)
				continue
			if(h <= 0)
				continue
			PerditionTerrainTopMask(C, T, h)
			PerditionTerrainLipsOf(T, raw)
	raw += PerditionTerrainJoins(raw, list())
	C.lips = PerditionTerrainLipMerge(raw)
	for(var/datum/perdition_terrain_lip/L in C.lips)
		PerditionTerrainFaceMask(C, L)
		PerditionTerrainAO(C, L)
	PerditionTerrainReliefChunk(C)
	C.built = 1
	var/dt = world.timeofday - t0
	if(dt < 0)
		dt += 864000
	perditionTerrainBuildMs += dt * 100
	perditionTerrainBuilds++

/proc/PerditionTerrainAim(obj/perdition_terrain_shadow/S, list/sun, glide)
	var/datum/perdition_terrain_lip/L = S.lip
	var/turf/B = S.loc
	if(!L || !isturf(B))
		return
	var/t = world.icon_size
	var/d = L.dpx ? L.dpx : (L.h - S.recv) * t
	var/bx = (B.x - 1) * t
	var/by = (B.y - 1) * t
	var/lx = L.x1 - L.x0
	var/ly = L.y1 - L.y0
	var/px = -sun[2]
	var/py = sun[1]
	var/pl = sqrt(px * px + py * py)
	if(pl < 0.01)
		px = lx
		py = ly
		pl = max(0.01, sqrt(lx * lx + ly * ly))
	if(px * lx + py * ly < 0)
		px = -px
		py = -py
	var/ex = px / pl * glob.PERDITION_TERRAIN_SEAM
	var/ey = py / pl * glob.PERDITION_TERRAIN_SEAM
	var/ox = L.x0 - ex - bx
	var/oy = L.y0 - ey - d - by
	var/ux = L.x1 + ex - bx
	var/uy = L.y1 + ey - d - by
	var/vx = ox + sun[1] * d
	var/vy = oy + sun[2] * d
	var/w = PERDITION_TERRAIN_ART_PX
	var/matrix/M = matrix((ux - ox) / w, (vx - ox) / w, (ux + vx) / 2 - w / 2, (uy - oy) / w, (vy - oy) / w, (uy + vy) / 2 - w / 2)
	if(glide > 0)
		animate(S, transform = M, time = glide, flags = ANIMATION_LINEAR_TRANSFORM)
	else
		S.transform = M

/proc/PerditionTerrainChunkStrips(datum/perdition_terrain_chunk/C, list/sun)
	if(C.strips)
		return
	C.strips = list()
	var/lv = 0
	for(var/dy = -1 to 1)
		for(var/dx = -1 to 1)
			lv |= PerditionTerrainChunkLevels(PerditionTerrainChunkAt(C.z, C.cx + dx, C.cy + dy))
	var/t = world.icon_size
	for(var/datum/perdition_terrain_lip/L in C.lips)
		if(!L.sky || (L.free && !L.dpx))
			continue
		var/lo = 0
		var/hi = min(L.h - 1, PERDITION_TERRAIN_RECEIVERS - 1)
		if(L.dpx)
			if(L.h >= PERDITION_TERRAIN_RECEIVERS)
				continue
			lo = L.h
			hi = L.h
		for(var/l = lo to hi)
			if(!L.dpx && !(lv & (1 << l)))
				continue
			var/d = L.dpx ? L.dpx : (L.h - l) * t
			var/turf/B = locate(floor(((L.x0 + L.x1) / 2) / t) + 1, floor(((L.y0 + L.y1) / 2 - d) / t) + 1, C.z)
			if(!B)
				continue
			var/obj/perdition_terrain_shadow/S
			if(perditionTerrainPool.len)
				S = perditionTerrainPool[perditionTerrainPool.len]
				perditionTerrainPool.len--
			else
				S = new
			S.lip = L
			S.recv = l
			S.plane = PERDITION_TERRAIN_STRIP0_PLANE + l
			S.loc = B
			PerditionTerrainAim(S, sun, 0)
			C.strips += S

/proc/PerditionTerrainChunkDropStrips(datum/perdition_terrain_chunk/C)
	if(!C.strips)
		return
	for(var/obj/perdition_terrain_shadow/S in C.strips)
		animate(S)
		S.loc = null
		S.lip = null
		S.transform = null
		if(perditionTerrainPool.len < 600)
			perditionTerrainPool += S
	C.strips = null
	perditionTerrainLive -= C

/proc/PerditionTerrainNewMaster(pl, rt, list/col)
	var/obj/perdition_terrain_master/M = new
	M.plane = pl
	M.render_target = rt
	M.color = col
	return M

/proc/PerditionTerrainNewRelay(pl, lay, rs)
	var/obj/perdition_terrain_relay/R = new
	R.plane = pl
	R.layer = lay
	R.render_source = rs
	return R

/proc/PerditionTerrainClientEnsure(client/C, list/sun)
	if(!C || C.perdition_terrain_screen)
		return
	var/list/L = list()
	var/list/masks = list("*pdt_t1" = PERDITION_TERRAIN_TOP1_PLANE, "*pdt_t2" = PERDITION_TERRAIN_TOP2_PLANE, "*pdt_fs" = PERDITION_TERRAIN_FACE_S_PLANE, "*pdt_fse" = PERDITION_TERRAIN_FACE_SE_PLANE, "*pdt_fsw" = PERDITION_TERRAIN_FACE_SW_PLANE)
	for(var/rt in masks)
		L += PerditionTerrainNewMaster(masks[rt], rt, perditionTerrainMaskColor)
		L += PerditionTerrainNewRelay(PERDITION_TERRAIN_RAISED_PLANE, 1, rt)
	L += PerditionTerrainNewMaster(PERDITION_TERRAIN_RAISED_PLANE, "*pdt_raised", perditionTerrainMaskColor)
	var/target = PerditionTerrainTargetPlane()
	var/list/strips = list()
	for(var/l = 0 to PERDITION_TERRAIN_RECEIVERS - 1)
		L += PerditionTerrainNewMaster(PERDITION_TERRAIN_STRIP0_PLANE + l, "*pdt_s[l]", null)
		var/obj/perdition_terrain_relay/R = PerditionTerrainNewRelay(target, 2, "*pdt_s[l]")
		if(l == 0)
			R.filters = filter(type = "alpha", render_source = "*pdt_raised", flags = MASK_INVERSE)
		else
			R.filters = filter(type = "alpha", render_source = "*pdt_t[l]")
		strips += R
		L += R
	var/list/faces = list()
	for(var/rt in list("*pdt_fs", "*pdt_fse", "*pdt_fsw"))
		var/obj/perdition_terrain_relay/F = PerditionTerrainNewRelay(target, 1, rt)
		faces += F
		L += F
	C.perdition_terrain_screen = L
	C.perdition_terrain_strips = strips
	C.perdition_terrain_faces = faces
	C.perdition_terrain_style = null
	C.screen += L
	PerditionTerrainReliefEnsure(C)
	PerditionTerrainClientStyle(C, sun || PerditionTerrainSun())

/proc/PerditionTerrainClientDrop(client/C)
	if(!C || !C.perdition_terrain_screen)
		return
	C.screen -= C.perdition_terrain_screen
	C.perdition_terrain_screen = null
	C.perdition_terrain_strips = null
	C.perdition_terrain_faces = null
	C.perdition_terrain_style = null
	PerditionTerrainReliefDrop(C)

/proc/PerditionTerrainInk(k, tint)
	var/r = 0
	var/g = 0
	var/b = 0
	if(tint)
		var/list/c = rgb2num(tint)
		r = c[1] / 255
		g = c[2] / 255
		b = c[3] / 255
	return list(0,0,0,0, 0,0,0,0, 0,0,0,0, 0,0,0,k, r,g,b,0)

/proc/PerditionTerrainClientStyle(client/C, list/sun)
	if(!C || !C.perdition_terrain_screen)
		return
	var/show = PerditionTerrainShown(C)
	var/buf = PerditionTerrainBuffered()
	var/k = buf ? 1 : sun[3] / 255
	var/tint = buf ? null : sun[4]
	var/key = "[show]|[round(k, 0.004)]|[tint]|[round(sun[1], 0.02)]|[round(sun[2], 0.02)]|[glob.PERDITION_TERRAIN_FACE_SHADE]|[glob.PERDITION_TERRAIN_FACE_FALL]"
	if(C.perdition_terrain_style == key)
		return
	C.perdition_terrain_style = key
	for(var/obj/perdition_terrain_relay/R in C.perdition_terrain_strips)
		R.color = buf ? null : PerditionTerrainInk(1, tint)
		R.alpha = show ? round(255 * k) : 0
	PerditionTerrainFaceStyle(C, sun)

/proc/PerditionTerrainRestyleAll(list/sun)
	for(var/client/K)
		PerditionTerrainClientStyle(K, sun)

/proc/_PerditionTerrainBoot()
	spawn(120)
		_PerditionTerrainLoop()
	return 1

/proc/_PerditionTerrainLoop()
	set waitfor = FALSE
	set background = TRUE
	while(1)
		if(!WorldLoading && world.tick_usage < 85)
			try
				_PerditionTerrainSweep()
			catch(var/exception/e)
				world.log << "PERDITION terrain sweep runtime: [e] on [e.file]:[e.line]"
		sleep(10)

/proc/PerditionTerrainConsumeDirty()
	if(!perditionTerrainDirty.len)
		return
	var/list/D = perditionTerrainDirty
	perditionTerrainDirty = list()
	perditionTerrainLevelVer++
	var/list/touched = list()
	for(var/turf/T in D)
		perditionTerrainZVer["[T.z]"] = perditionTerrainLevelVer
		for(var/cy = floor((T.y - 1 - PERDITION_TERRAIN_FACE_MAX - 2) / PERDITION_TERRAIN_CHUNK) to floor((T.y - 1 + PERDITION_TERRAIN_WALK + 2) / PERDITION_TERRAIN_CHUNK))
			for(var/cx = floor((T.x - 3) / PERDITION_TERRAIN_CHUNK) to floor((T.x + 1) / PERDITION_TERRAIN_CHUNK))
				var/datum/perdition_terrain_chunk/C = PerditionTerrainChunkAt(T.z, cx, cy)
				if(C && C.built)
					touched[C] = 1
	for(var/datum/perdition_terrain_chunk/C in touched)
		PerditionTerrainChunkClear(C)

/proc/_PerditionTerrainSweep()
	perditionTerrainEpoch++
	var/list/sun = PerditionTerrainSun()
	for(var/client/K)
		PerditionTerrainClientEnsure(K, sun)
	PerditionTerrainConsumeDirty()
	var/key = "[round(sun[1], 0.02)],[round(sun[2], 0.02)],[round(sun[3], 3)],[sun[4]],[sun[6]],[glob.PERDITION_TERRAIN_FACE_SHADE]"
	if(key != perditionTerrainSunKey)
		var/first = isnull(perditionTerrainSunKey)
		perditionTerrainSunKey = key
		var/t0 = world.timeofday
		var/n = 0
		for(var/datum/perdition_terrain_chunk/LC in perditionTerrainLive)
			for(var/obj/perdition_terrain_shadow/S in LC.strips)
				PerditionTerrainAim(S, sun, first ? 0 : glob.PERDITION_TERRAIN_GLIDE)
				n++
		var/dt = world.timeofday - t0
		if(dt < 0)
			dt += 864000
		if(n)
			perditionTerrainAimMs += dt * 100
			perditionTerrainAims += n
		PerditionTerrainRestyleAll(sun)
	var/builds = 0
	for(var/mob/Players/P in players)
		var/client/C = P.client
		if(!C)
			continue
		builds += PerditionTerrainClientPass(C, sun, glob.PERDITION_TERRAIN_BUILDS_PER_SWEEP - builds)
	for(var/datum/perdition_terrain_chunk/OC in perditionTerrainLive.Copy())
		if(perditionTerrainEpoch - OC.wanted > 5)
			PerditionTerrainChunkDropStrips(OC)

/proc/PerditionTerrainClientWindow(client/C)
	if(!C)
		return null
	var/atom/anchor = GfxViewAnchor(C)
	var/turf/center = anchor ? get_turf(anchor) : null
	if(!center)
		return null
	var/margin = ceil(glob.PERDITION_TERRAIN_MAX_LEN * 2) + 4
	var/list/dims = GfxCameraViewTiles(C)
	var/hw = round(max(dims[1], C.gfx_screen_cover_w) / 2) + margin
	var/hh = round(max(dims[2], C.gfx_screen_cover_h) / 2) + margin
	return list(center.z, floor((max(1, center.x - hw) - 1) / PERDITION_TERRAIN_CHUNK), floor((min(world.maxx, center.x + hw) - 1) / PERDITION_TERRAIN_CHUNK), floor((max(1, center.y - hh) - 1) / PERDITION_TERRAIN_CHUNK), floor((min(world.maxy, center.y + hh) - 1) / PERDITION_TERRAIN_CHUNK))

/proc/PerditionTerrainClientPass(client/C, list/sun, budget)
	PerditionTerrainClientStyle(C, sun)
	PerditionTerrainReliefTick(C, sun)
	var/list/W = PerditionTerrainClientWindow(C)
	if(!W)
		return 0
	var/builds = 0
	for(var/cy = W[4] to W[5])
		for(var/cx = W[2] to W[3])
			var/datum/perdition_terrain_chunk/CH = PerditionTerrainChunkAt(W[1], cx, cy, TRUE)
			if(!CH)
				continue
			CH.wanted = perditionTerrainEpoch
			if(!CH.built)
				if(builds >= budget)
					continue
				builds++
				PerditionTerrainChunkBuild(CH)
			if(!CH.strips)
				PerditionTerrainChunkStrips(CH, sun)
				perditionTerrainLive |= CH
			if(world.tick_usage > 70)
				sleep(world.tick_lag)
	return builds

/proc/PerditionTerrainPrimeClient(client/C)
	if(!C)
		return
	var/list/sun = PerditionTerrainSun()
	PerditionTerrainClientEnsure(C, sun)
	PerditionTerrainClientPass(C, sun, glob.PERDITION_TERRAIN_PRIME_BUILDS)

/proc/PerditionTerrainClientPending(client/C)
	if(!C || !PerditionTerrainShown(C))
		return 0
	var/list/W = PerditionTerrainClientWindow(C)
	if(!W)
		return 0
	var/n = C.perdition_terrain_screen ? 0 : 1
	for(var/cy = W[4] to W[5])
		for(var/cx = W[2] to W[3])
			var/datum/perdition_terrain_chunk/CH = PerditionTerrainChunkAt(W[1], cx, cy)
			if(!CH || !CH.built || !CH.strips)
				n++
	return n

/proc/PerditionTerrainClientSettled(client/C)
	return !PerditionTerrainClientPending(C)

/mob/Admin2/verb/Perdition_Terrain_Info()
	set category = "Perdition Lighting Engine"
	set name = "Perdition Terrain Info"
	var/built = 0
	var/lips = 0
	var/ovs = 0
	for(var/k in perditionTerrainChunks)
		var/datum/perdition_terrain_chunk/C = perditionTerrainChunks[k]
		if(C && C.built)
			built++
			lips += length(C.lips)
			ovs += length(C.ovs) / 2
	var/strips = 0
	for(var/datum/perdition_terrain_chunk/LC in perditionTerrainLive)
		strips += length(LC.strips)
	var/list/sun = PerditionTerrainSun()
	var/turf/T = get_turf(src)
	src << "Perdition terrain: [PerditionTerrainBuffered() ? "shadow buffer" : "cast plane"]; [built] chunks built, [lips] edges, [strips] live strips, [ovs] overlays, pool [perditionTerrainPool.len]."
	src << "Sun: shadow vector [round(sun[1], 0.01)], [round(sun[2], 0.01)] per unit height, strength [sun[3]], elevation [round(sun[5], 0.01)][sun[6] ? ", moon" : ""]."
	src << "Cost: [perditionTerrainBuilds ? round(perditionTerrainBuildMs / perditionTerrainBuilds, 0.01) : 0] ms per chunk build over [perditionTerrainBuilds]; [perditionTerrainAims ? round(perditionTerrainAimMs / perditionTerrainAims * 1000, 0.1) : 0] us per strip re-aim over [perditionTerrainAims]."
	if(T)
		src << "Here: level [PerditionTerrainLevel(T)], terrain shade [round(PerditionTerrainShadeAt(T, world.icon_size / 2, world.icon_size / 2), 0.01)]."
