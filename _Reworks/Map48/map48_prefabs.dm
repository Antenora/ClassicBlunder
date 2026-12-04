#define MAP48_CAT_PREFABS "PREFABS"
#define MAP48_CAT_SHEETS "SHEETS"

/datum/map48_prefab_pack
	var
		id = ""
		thumbs

/datum/map48_prefab_pack/proc/Defs()
	return list()

var/global/list/map48_prefab_plans
var/global/map48_prefabs_added = 0

/datum/build_entry/var/m48_prefab = ""

/proc/Map48PrefabPath(ident, pack = "")
	var/v = 0
	var/h = findtext(ident, "#")
	if(h)
		v = text2num(copytext(ident, h + 1))
		ident = copytext(ident, 1, h)
	if(MAP48_PACK_SHADOWS && findtext(ident, "D_NoShadow_") == 1)
		ident = "D_[copytext(ident, 12)]"
	var/tp = Map48StampPath(ident, "default", pack)
	if(!tp || v < 2)
		return tp
	return text2path("[tp]/v[v]")

/proc/Map48PrefabPlan(id, pack = "")
	if(!map48_prefab_plans)
		map48_prefab_plans = list()
	var/key = "[pack]|[id]"
	var/datum/map48_stamp/P = map48_prefab_plans[key]
	if(P)
		return P
	for(var/p in subtypesof(/datum/map48_prefab_pack))
		var/datum/map48_prefab_pack/PK = new p
		if(length(pack) && PK.id != pack)
			continue
		for(var/line in PK.Defs())
			var/list/f = splittext(line, "|")
			if(f.len < 3 || f[1] != id)
				continue
			P = Map48PrefabCompile(f[2], f[3], PK.id)
			map48_prefab_plans[key] = P
			return P
	return null

/proc/Map48PrefabCompile(name, ops, pack = "")
	var/list/turfAt = list()
	var/list/objs = list()
	for(var/op in splittext(ops, ";"))
		var/list/f = splittext(trimtext(op), " ")
		if(!f.len)
			continue
		switch(f[1])
			if("fill")
				if(f.len < 6)
					continue
				var/tp = Map48PrefabPath(f[2], pack)
				if(!tp)
					continue
				var/x = text2num(f[3])
				var/y = text2num(f[4])
				for(var/j = 0 to text2num(f[6]) - 1)
					for(var/i = 0 to text2num(f[5]) - 1)
						Map48PrefabAdd(turfAt, objs, x + i, y + j, tp)
			if("put")
				if(f.len < 4)
					continue
				var/tp = Map48PrefabPath(f[2], pack)
				if(tp)
					Map48PrefabAdd(turfAt, objs, text2num(f[3]), text2num(f[4]), tp)
			if("sheet")
				if(f.len < 8)
					continue
				var/list/S
				Map48StampSheetsInit()
				for(var/list/SS in map48_stamp_sheets)
					if(SS["id"] == f[2] && (!length(pack) || SS["pack"] == pack))
						S = SS
						break
				if(!S)
					continue
				var/sx = text2num(f[3])
				var/sy = text2num(f[4])
				var/datum/map48_stamp/B = Map48StampFromSheet(S, "default", sx, sy, sx + text2num(f[5]) - 1, sy + text2num(f[6]) - 1)
				var/ox = text2num(f[7])
				var/oy = text2num(f[8])
				for(var/list/c in B.cells)
					Map48PrefabAdd(turfAt, objs, ox + c[1], oy + c[2], c[3])
	var/datum/map48_stamp/P = new
	P.name = name
	var/mx = 0
	var/my = 0
	var/list/cells = list()
	for(var/k in turfAt)
		var/list/c = turfAt[k]
		cells += list(c)
		P.tiles++
		mx = max(mx, c[1])
		my = max(my, c[2])
	for(var/list/c in objs)
		cells += list(c)
		P.props++
		mx = max(mx, c[1])
		my = max(my, c[2])
	P.cells = cells
	P.w = mx + 1
	P.h = my + 1
	return P

/proc/Map48PrefabAdd(list/turfAt, list/objs, x, y, tp)
	if(ispath(tp, /turf))
		turfAt["[x],[y]"] = list(x, y, tp)
	else
		objs += list(list(x, y, tp))

/proc/Map48PrefabsAddEntries()
	if(map48_prefabs_added || !buildPalette)
		return
	map48_prefabs_added = 1
	for(var/p in subtypesof(/datum/map48_prefab_pack))
		var/datum/map48_prefab_pack/PK = new p
		var/extra = ""
		if(findtext(PK.id, "winter"))
			extra = " winter snow"
		else if(findtext(PK.id, "desert"))
			extra = " desert sand oasis"
		for(var/line in PK.Defs())
			var/list/f = splittext(line, "|")
			if(f.len < 3)
				continue
			var/datum/build_entry/E = new
			E.name = "-[f[2]]-"
			E.iconF = PK.thumbs
			E.icon_state = f[1]
			E.category = MAP48_CAT_PREFABS
			E.m48_prefab = f[1]
			E.packId = PK.id
			E.searchTags = "prefab [lowertext(f[1])] [lowertext(f[2])][extra]"
			buildPalette += E

/datum/build_session/Activate()
	if(C?.mob && IsBuildEligible(C.mob))
		BuildPaletteInit()
		Map48PrefabsAddEntries()
	return ..()

/datum/build_session/SetBrush(datum/build_entry/E)
	if(E && length(E.m48_prefab))
		BuildHUDCloseDrop(src)
		var/datum/map48_stamp/P = Map48PrefabPlan(E.m48_prefab, E.packId)
		if(!P)
			C?.mob << "That prefab could not be built from this pack."
			return
		StartStamp(P)
		return
	if(StampActive())
		CancelPending()
	return ..()
