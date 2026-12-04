#define MAP48_STAMP_MODE 2

/datum/map48_stamp_pack
	var/id = ""

/datum/map48_stamp_pack/proc/Sheets()
	return list()

/datum/map48_stamp_pack/proc/Sheet(sid)
	return null

/datum/map48_stamp
	var
		name = ""
		w = 1
		h = 1
		list/cells = list()
		props = 0
		tiles = 0

var/global/list/map48_id_paths
var/global/list/map48_stamp_sheets
var/global/list/map48_stamp_sheet_keys
var/global/list/map48_stamp_entries = list()

/datum/build_session/var/datum/map48_stamp/stampPlan

/proc/Map48StampIdPaths()
	if(map48_id_paths)
		return map48_id_paths
	map48_id_paths = list()
	for(var/p in subtypesof(/datum/map48_pack))
		var/datum/map48_pack/P = new p
		for(var/list/e in P.Entries())
			var/pk = "[P.id]|[e["id"]]|[e["ed"]]"
			if(!map48_id_paths[pk])
				map48_id_paths[pk] = e["path"]
			var/k = "[e["id"]]|[e["ed"]]"
			if(!map48_id_paths[k])
				map48_id_paths[k] = e["path"]
	return map48_id_paths

/proc/Map48StampPath(id, ed, pack = "")
	if(!length(id))
		return null
	var/v = 0
	var/h = findtext(id, "#")
	if(h)
		v = text2num(copytext(id, h + 1))
		id = copytext(id, 1, h)
	var/list/L = map48_id_paths || Map48StampIdPaths()
	var/tp
	if(length(pack))
		tp = L["[pack]|[id]|[ed]"] || L["[pack]|[id]|default"]
	if(!tp)
		tp = L["[id]|[ed]"] || L["[id]|default"]
	if(!tp || v < 2)
		return tp
	return text2path("[tp]/v[v]")

/proc/Map48StampShadowOk(s)
	if(isnull(s))
		return 1
	return MAP48_PACK_SHADOWS ? (s == 1) : (s == 0)

/proc/Map48StampSheetsInit()
	if(map48_stamp_sheets)
		return map48_stamp_sheets
	map48_stamp_sheets = list()
	map48_stamp_sheet_keys = list()
	for(var/p in subtypesof(/datum/map48_stamp_pack))
		var/datum/map48_stamp_pack/P = new p
		for(var/sid in P.Sheets())
			var/list/raw = P.Sheet(sid)
			if(!raw || !Map48StampShadowOk(raw["shadow"]))
				continue
			var/list/S = list()
			S["key"] = "[P.id]|[sid]"
			S["pack"] = P.id
			S["id"] = sid
			S["title"] = raw["title"]
			S["cols"] = raw["cols"]
			S["rows"] = raw["rows"]
			S["art"] = raw["art"]
			S["cells"] = splittext(raw["cells"], "|")
			var/list/props = list()
			if(length(raw["props"]))
				for(var/pt in splittext(raw["props"], "|"))
					var/list/f = splittext(pt, ":")
					if(f.len < 3)
						continue
					var/list/a = splittext(f[2], ",")
					props += list(list(f[1], text2num(a[1]), text2num(a[2]), splittext(f[3], ";")))
			S["props"] = props
			map48_stamp_sheets += list(S)
			map48_stamp_sheet_keys[S["key"]] = S
	return map48_stamp_sheets

/proc/Map48StampSheet(key)
	Map48StampSheetsInit()
	return map48_stamp_sheet_keys[key]

/proc/Map48StampEditions(list/S)
	var/list/A = S["art"]
	var/list/out = list()
	for(var/ed in Map48Editions())
		if(A[ed])
			out += ed
	return out

/proc/Map48StampPropAt(list/S, x, y)
	if(!S)
		return null
	var/key = "[x],[y]"
	for(var/list/pr in S["props"])
		if(key in pr[4])
			return pr
	return null

/proc/Map48StampPropBox(list/pr)
	if(!pr)
		return null
	var/ax = 9999
	var/ay = 9999
	var/bx = -1
	var/by = -1
	for(var/t in pr[4])
		var/list/xy = splittext(t, ",")
		var/tx = text2num(xy[1])
		var/ty = text2num(xy[2])
		if(tx < ax)
			ax = tx
		if(tx > bx)
			bx = tx
		if(ty < ay)
			ay = ty
		if(ty > by)
			by = ty
	if(bx < 0)
		return null
	return list(ax, ay, bx, by)

/proc/Map48StampFromSheet(list/S, ed, x1, y1, x2, y2)
	var/cols = S["cols"]
	var/rows = S["rows"]
	var/pack = S["pack"]
	var/ax = clamp(min(x1, x2), 0, cols - 1)
	var/bx = clamp(max(x1, x2), 0, cols - 1)
	var/ay = clamp(min(y1, y2), 0, rows - 1)
	var/by = clamp(max(y1, y2), 0, rows - 1)
	var/datum/map48_stamp/P = new
	if(ax == bx && ay == by)
		var/list/hit = Map48StampPropAt(S, ax, ay)
		if(hit && hit[4].len > 1)
			var/tp = Map48StampPath(hit[1], ed, pack)
			var/list/box = Map48StampPropBox(hit)
			if(tp && box)
				P.w = box[3] - box[1] + 1
				P.h = box[4] - box[2] + 1
				P.cells = list(list(hit[2] - box[1], hit[3] - box[2], tp))
				P.props = 1
				P.name = Map48StampTypeName(tp)
				return P
	P.w = bx - ax + 1
	P.h = by - ay + 1
	var/list/covered = list()
	var/list/objs = list()
	for(var/list/pr in S["props"])
		var/inside = 1
		for(var/t in pr[4])
			var/list/xy = splittext(t, ",")
			var/tx = text2num(xy[1])
			var/ty = text2num(xy[2])
			if(tx < ax || tx > bx || ty < ay || ty > by)
				inside = 0
				break
		if(!inside)
			continue
		var/tp = Map48StampPath(pr[1], ed, pack)
		if(!tp)
			continue
		for(var/t in pr[4])
			covered[t] = 1
		objs += list(list(pr[2] - ax, pr[3] - ay, tp))
		P.props++
	var/list/turfs = list()
	var/list/cells = S["cells"]
	for(var/y = ay to by)
		for(var/x = ax to bx)
			if(covered["[x],[y]"])
				continue
			var/tp = Map48StampPath(cells[y * cols + x + 1], ed, pack)
			if(!tp)
				continue
			if(ispath(tp, /turf))
				turfs += list(list(x - ax, y - ay, tp))
			else
				objs += list(list(x - ax, y - ay, tp))
			P.tiles++
	P.cells = turfs + objs
	if(P.w == 1 && P.h == 1 && P.cells.len == 1)
		P.name = Map48StampTypeName(P.cells[1][3])
	else
		P.name = "[P.w] x [P.h] Stamp"
	return P

/proc/Map48StampTypeName(tp)
	var/atom/A = tp
	return "[initial(A.name)]"

/proc/Map48StampEntry(tp)
	var/datum/build_entry/E = map48_stamp_entries[tp]
	if(!E)
		E = new
		var/atom/A = tp
		E.name = "-[initial(A.name)]-"
		E.Creates = tp
		E.dirBase = SOUTH
		E.category = Map48CategoryFor(tp) || "STAMP"
		map48_stamp_entries[tp] = E
	return E

/proc/Map48StampPlaceObj(client/C, turf/T, datum/build_action/A, tp)
	var/mob/M = C.mob
	var/obj/O = new tp(T)
	O.Builder = M.ckey
	O.Savable = 1
	worldObjectList += O
	if(M.MakeUngrabbable)
		O.Grabbable = 0
	GfxRefreshStructureMetadata(O)
	if(ObjPlacementTwin(O))
		ReleaseProp(O)
		return null
	A.createdObjs += list(list("obj" = O, "x" = T.x, "y" = T.y, "z" = T.z))
	return O

/proc/Map48StampCommit(client/C, turf/T)
	var/datum/build_session/S = C?.bsession
	if(!S?.active || !S.stampPlan || !T)
		return
	if(S.busy)
		C.mob << "Still applying the previous edit..."
		return
	S.busy = 1
	try
		Map48StampCommitInner(C, S, T)
	catch(var/exception/e)
		Log("Mapper", "Build stamp runtime error: [e] on [e.file]:[e.line]", 1)
	S.busy = 0

/proc/Map48StampCommitInner(client/C, datum/build_session/S, turf/T)
	var/mob/M = C.mob
	var/datum/map48_stamp/P = S.stampPlan
	var/datum/build_action/A = new
	A.name = "stamp"
	var/turfN = 0
	var/n = 0
	var/x1 = 30000
	var/y1 = 30000
	var/x2 = 0
	var/y2 = 0
	for(var/list/c in P.cells)
		var/tx = T.x + c[1]
		var/ty = T.y - c[2]
		if(tx < 1 || ty < 1 || tx > world.maxx || ty > world.maxy)
			continue
		var/turf/TT = locate(tx, ty, T.z)
		if(!TT || !TT.CanBuildOver(M))
			continue
		n++
		if(n % BUILD_COMMIT_CHUNK == 0)
			sleep(-1)
		var/tp = c[3]
		if(ispath(tp, /turf))
			var/list/rec = BuildCaptureTurf(TT)
			rec["killed"] = list()
			BuildApplyTurf(C, rec, Map48StampEntry(tp))
			A.turfRecs += list(rec)
			turfN++
		else if(!Map48StampPlaceObj(C, TT, A, tp))
			continue
		A.count++
		x1 = min(x1, tx)
		y1 = min(y1, ty)
		x2 = max(x2, tx)
		y2 = max(y2, ty)
	if(!A.count)
		C.mob << "Nowhere to stamp there."
		return
	Map48RefreshAction(A)
	BuildPushAction(S, A)
	Log("Mapper", "[M] ([C.ckey]) stamped [P.name]: [turfN] tiles + [A.createdObjs.len] objects @ ([x1],[y1])-([x2],[y2]) z[T.z]", 1)
	BuildPresencePing(C, x1, y1, x2, y2, T.z, "stamp", 1)
	BuildJournalAction(A)

/datum/build_session/HandleDown(object, location, control, params)
	if(StampActive() && !istype(object, /atom/movable/shud))
		var/list/plist = params2list(params)
		if(plist["right"] != "1")
			var/turf/T = ResolveTurf(object, location)
			if(T)
				if(dropOpen)
					BuildHUDCloseDrop(src)
				Map48StampCommit(C, T)
				return
	return ..()

/datum/build_session/HandleEntered(location)
	if(StampActive() && isturf(location))
		BuildHUDSetCoord(src, location)
		StampHover(location)
		return
	return ..()

/datum/build_session/proc/StampActive()
	return pasteMode == MAP48_STAMP_MODE && stampPlan

/datum/build_session/proc/StampHover(turf/T)
	if(mouseTurf != T)
		mouseTurf = T
		UpdateStampGhost(T)

/datum/build_session/proc/StartStamp(datum/map48_stamp/P)
	if(!P || !P.cells.len)
		C?.mob << "That part of the sheet has nothing to stamp."
		return
	CancelPending()
	ClearGhost()
	stampPlan = P
	pasteMode = MAP48_STAMP_MODE
	if(mouseTurf)
		UpdateStampGhost(mouseTurf)
	BuildHUDSetSelName(src, P.name)

/datum/build_session/proc/StampKind(tp)
	var/turf/A = tp
	return ispath(tp, /turf) ? "[initial(A.m48_kind)]" : ""

/datum/build_session/proc/StampGhostState(list/c, turf/TT, list/kinds)
	var/tp = c[3]
	var/atom/A = tp
	var/st = "[initial(A.icon_state)]"
	if(!ispath(tp, /turf/Map48))
		return st
	var/turf/Map48/K = tp
	var/cls = initial(K.m48_class)
	if(!cls)
		return st
	var/k = "[initial(K.m48_kind)]"
	var/m = 0
	var/list/off = list(list(0, 1, 1), list(1, 1, 2), list(1, 0, 4), list(1, -1, 8), list(0, -1, 16), list(-1, -1, 32), list(-1, 0, 64), list(-1, 1, 128))
	for(var/list/o in off)
		var/nx = TT.x + o[1]
		var/ny = TT.y + o[2]
		var/pk = kinds["[nx],[ny]"]
		if(!isnull(pk))
			if(pk == k)
				m |= o[3]
		else if(Map48TurfSame(locate(nx, ny, TT.z), k))
			m |= o[3]
	return "[initial(K.m48_stem)][Map48ShapeFor(cls, m)]"

/datum/build_session/proc/UpdateStampGhost(turf/T)
	if(pasteMode != MAP48_STAMP_MODE || !stampPlan || !T)
		return
	var/datum/map48_stamp/P = stampPlan
	var/list/hits = list()
	var/list/kinds = list()
	for(var/list/c in P.cells)
		var/tx = T.x + c[1]
		var/ty = T.y - c[2]
		if(tx < 1 || ty < 1 || tx > world.maxx || ty > world.maxy)
			continue
		var/turf/TT = locate(tx, ty, T.z)
		if(!TT)
			continue
		hits += list(list(c, TT))
		var/kk = StampKind(c[3])
		if(length(kk))
			kinds["[tx],[ty]"] = kk
	if(hits.len > BUILD_PREVIEW_ART_CAP)
		for(var/image/I in previewImgs)
			C.images -= I
		previewImgs = list()
		var/list/foot = list()
		for(var/list/h in hits)
			foot |= h[2]
		ShowHighlightSet(foot)
		return
	var/list/fresh = list()
	for(var/list/h in hits)
		var/list/c = h[1]
		var/turf/TT = h[2]
		var/atom/A = c[3]
		var/image/I = image(initial(A.icon), TT, StampGhostState(c, TT, kinds))
		I.pixel_x = initial(A.pixel_x)
		I.pixel_y = initial(A.pixel_y)
		I.plane = BUILD_PREVIEW_PLANE
		I.layer = BUILD_PREVIEW_LAYER + (ispath(c[3], /turf) ? 0 : 0.1 + (T.y - TT.y) * 0.001)
		I.alpha = 170
		I.mouse_opacity = 0
		I.appearance_flags = RESET_COLOR | RESET_ALPHA | RESET_TRANSFORM | KEEP_APART
		if(!TT.CanBuildOver(C.mob))
			I.color = "#ff5a5a"
		fresh += I
	for(var/image/I in fresh)
		C.images += I
	for(var/image/I in previewImgs)
		C.images -= I
	previewImgs = fresh
	ClearHighlightSet()
