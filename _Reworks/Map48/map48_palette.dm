var/global/list/map48_entry_cat
var/global/list/map48_entry_meta
var/global/list/map48_palette_groups
var/global/list/map48_packs

/proc/Map48Categories()
	return list("BUILDINGS", "GROUND", "WATER", "NATURE", "PROPS", "LIGHTS", "MECHANISMS")

/proc/Map48Editions()
	return list("default", "green", "red")

/proc/Map48EditionName(ed)
	switch(ed)
		if("green")
			return "Green"
		if("red")
			return "Red"
	return ""

/datum/map48_pack
	var
		id = ""
		title = ""

/datum/map48_pack/proc/Entries()
	return list()

/proc/Map48ShadowWanted(list/e)
	var/s = e["shadow"]
	if(isnull(s))
		return 1
	return MAP48_PACK_SHADOWS ? (s == 1) : (s == 0)

/proc/Map48EntryLabel(list/e)
	var/en = Map48EditionName(e["ed"])
	return length(en) ? "[e["name"]] ([en])" : "[e["name"]]"

/proc/Map48ShortPackName(title)
	var/s = uppertext("[title]")
	s = replacetext(s, "FANTASY ", "")
	s = replacetext(s, "EXTERIOR", "EXT")
	s = replacetext(s, "INTERIOR", "INT")
	if(length(s) > 12)
		s = copytext(s, 1, 13)
	return s

/proc/Map48PackList()
	var/list/out = list()
	if(!map48_packs)
		return out
	for(var/datum/map48_pack/P in map48_packs)
		out += list(list("id" = P.id, "name" = Map48ShortPackName(P.title), "full" = P.title))
	return out

/proc/Map48BuildSubgroup(rawCat, sh, isDoor, isWin, isChim, isSpire)
	if(sh == "A3" && rawCat == "WALLS")
		return 1
	if(sh == "A4" && rawCat == "WALLS")
		return 2
	if(rawCat == "ROOFS" || isSpire)
		return 3
	if(isDoor)
		return 4
	if(isWin)
		return 5
	if(isChim)
		return 6
	if(rawCat == "WALLS")
		return 7
	return 8

/proc/Map48BuildTags(mappedCat, rawCat, sh, nl, isDoor, isWin, isChim, isSpire, isLight, isMech, pack = "")
	var/list/t = list(lowertext(mappedCat))
	if(rawCat != mappedCat)
		t += lowertext(rawCat)
	if(findtext(pack, "winter"))
		t += "winter"
		t += "snow"
	if(findtext(pack, "desert"))
		t += "desert"
		t += "sand"
	if(findtext(nl, "ice") || findtext(nl, "frozen") || findtext(nl, "icicle"))
		t += "ice"
		t += "winter"
	if(findtext(nl, "oasis") || findtext(nl, "palm") || findtext(nl, "cactus") || findtext(nl, "dune") || findtext(nl, "canyon"))
		t += "desert"
		t += "oasis"
	if(findtext(nl, "adobe") || findtext(nl, "sandstone") || findtext(nl, "pyramid") || findtext(nl, "obelisk") || findtext(nl, "ruin"))
		t += "desert"
		t += "sandstone"
	if(findtext(nl, "bazaar") || findtext(nl, "tent") || findtext(nl, "awning") || findtext(nl, "canopy"))
		t += "market"
		t += "bazaar"
	if(mappedCat == "BUILDINGS")
		t += "building"
		t += "house"
		t += "structure"
		if(sh == "A3" && rawCat == "WALLS")
			t += "wall"
		else if(sh == "A4" && rawCat == "WALLS")
			t += "wall"
			t += "castle"
		if(rawCat == "ROOFS" || isSpire)
			t += "roof"
		if(isDoor)
			t += "door"
			t += "gate"
		if(isWin)
			t += "window"
		if(isChim)
			t += "chimney"
		if(findtext(nl, "stair"))
			t += "stairs"
		if(findtext(nl, "fence") || findtext(nl, "rail") || findtext(nl, "palisade"))
			t += "fence"
		if(findtext(nl, "bridge") || findtext(nl, "pier") || findtext(nl, "dock"))
			t += "bridge"
		if(findtext(nl, "tower") || findtext(nl, "turret") || findtext(nl, "spire") || findtext(nl, "minaret") || findtext(nl, "dome") || findtext(nl, "battlement") || findtext(nl, "parapet"))
			t += "castle"
			t += "tower"
	if(mappedCat == "GROUND")
		t += "terrain"
		t += "floor"
		if(findtext(nl, "cliff"))
			t += "cliff"
	if(mappedCat == "NATURE")
		t += "foliage"
		t += "plant"
	if(mappedCat == "PROPS")
		t += "object"
		t += "decor"
		t += "village"
	if(isLight)
		t += "light"
		t += "lit"
		t += "glow"
	if(isMech)
		t += "mechanism"
		t += "interactive"
	return jointext(t, " ")

/proc/Map48AddBuilds()
	map48_entry_cat = list()
	map48_entry_meta = list()
	map48_palette_groups = list()
	map48_packs = list()
	var/list/edCounts = list()
	var/list/rawEntries = list()
	for(var/p in subtypesof(/datum/map48_pack))
		var/datum/map48_pack/P = new p
		map48_packs += P
		for(var/list/e in P.Entries())
			if(!Map48ShadowWanted(e))
				continue
			var/rawCat = e["cat"]
			if(rawCat == "STAMP" || rawCat == "HIDDEN")
				continue
			var/ek = "[P.id]|[e["id"]]"
			if(e["ed"] != "default")
				edCounts[ek] = 1
			e["pack"] = P.id
			rawEntries += list(e)
	for(var/list/e in rawEntries)
		var/tp = e["path"]
		var/atom/A = tp
		var/rawCat = e["cat"]
		var/sh = "[e["sheet"]]"
		var/nl = lowertext("[e["name"]]")
		var/isLight = initial(A.sp_light_type) ? 1 : 0
		var/m = ""
		if(ispath(tp, /obj))
			var/obj/AO = tp
			m = "[initial(AO.m48_mech)]"
		else if(ispath(tp, /turf))
			var/turf/AT = tp
			m = "[initial(AT.m48_mech)]"
		var/isDoor = (m == "door" || m == "gate")
		var/isMech = (length(m) && m != "stairs" && m != "ladder" && m != "bridge")
		var/isWin = (sh == "B" || sh == "chr_Roof_Windows" || sh == "chr_Desert_Window") && (findtext(nl, "window") || findtext(nl, "shutter") || findtext(nl, "flower box") || findtext(nl, "icicle") || findtext(nl, "arrow slit") || findtext(nl, "grate") || findtext(nl, "vent") || findtext(nl, "drape"))
		var/isChim = findtext(nl, "chimney") ? 1 : 0
		var/isSpire = (sh == "chr_Big_Decoration")
		var/mappedCat = rawCat
		if(rawCat == "BUILDINGS" || rawCat == "WALLS" || rawCat == "ROOFS" || rawCat == "STRUCTURE" || isDoor || isWin || isChim || isSpire)
			mappedCat = "BUILDINGS"
		var/sub = (mappedCat == "BUILDINGS") ? Map48BuildSubgroup(rawCat, sh, isDoor, isWin, isChim, isSpire) : 1
		var/gk = "[mappedCat]|[sub]|[e["ed"]]"
		var/list/G = map48_palette_groups[gk]
		if(!G)
			G = list()
			map48_palette_groups[gk] = G
		G += list(e)
		var/ek = "[e["pack"]]|[e["id"]]"
		var/tags = Map48BuildTags(mappedCat, rawCat, sh, nl, isDoor, isWin, isChim, isSpire, isLight, isMech, e["pack"])
		map48_entry_cat[tp] = mappedCat
		map48_entry_meta[tp] = list("cat" = mappedCat, "pack" = e["pack"], "ed" = e["ed"], "hasEd" = edCounts[ek] ? 1 : 0, "light" = isLight, "mech" = isMech, "tags" = tags)
	for(var/c in Map48Categories())
		var/maxSub = (c == "BUILDINGS") ? 8 : 1
		for(var/sub = 1 to maxSub)
			for(var/ed in Map48Editions())
				var/list/G = map48_palette_groups["[c]|[sub]|[ed]"]
				if(!G)
					continue
				for(var/list/e in G)
					var/obj/Others/Build/B = new
					B.name = "-[Map48EntryLabel(e)]-"
					B.icon = e["icon"]
					B.icon_state = e["thumb"]
					B.Creates = e["path"]
					B.dir = SOUTH
					Builds += B

/proc/Map48CategoryFor(path)
	return map48_entry_cat ? map48_entry_cat[path] : null

/proc/Map48MetaFor(path)
	return map48_entry_meta ? map48_entry_meta[path] : null
