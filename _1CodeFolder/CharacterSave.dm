#define CHARACTER_SAVE_NATIVE "_Native/cbsave.dll"
#define CHARACTER_SAVE_DIR "Saves/Players/"
#define CHARACTER_SAVE_OLD_DIR "Saves/Players-old/"
#define CHARACTER_SAVE_ICON_DIR "Saves/Icons/"
#define CHARACTER_SAVE_ARCHIVE_DIR "Saves/Players/Archives/"

var/global/list/character_save_icon_names = list()
var/global/list/character_save_icons_by_name = list()

world/New()
	if(!CharacterSaveBootCheck())
		return
	..()

/proc/CharacterSaveBootCheck()
	var/v = null
	try
		v = call_ext(CHARACTER_SAVE_NATIVE, "byond:CbVersion")()
	catch(var/exception/e)
		v = "[e]"
	if(!istext(v) || copytext(v, 1, 8) != "cbsave ")
		return CharacterSaveRefuseBoot("character saves need [CHARACTER_SAVE_NATIVE] beside the world file, and it did not load ([v ? v : "no answer"]). Copy _Native/cbsave.dll from the repo next to the .dmb and start the world again.")
	var/marker = "Saves/.cbsave_world"
	var/token = "[num2text(world.realtime, 20)]-[rand(100000, 999999)]"
	if(fexists(marker))
		fdel(marker)
	text2file(token, marker)
	var/where = call_ext(CHARACTER_SAVE_NATIVE, "byond:CbFindWorld")(marker, token)
	fdel(marker)
	if(copytext("[where]", 1, 3) != "ok")
		return CharacterSaveRefuseBoot("character saves could not find the world folder from [CHARACTER_SAVE_NATIVE] ([where]).")
	var/moved = call_ext(CHARACTER_SAVE_NATIVE, "byond:CbRetireOld")(CHARACTER_SAVE_DIR, CHARACTER_SAVE_OLD_DIR)
	if(moved)
		text2file("[time2text(world.timeofday, "YYYY-MM-DD hh:mm:ss")] character saves: moved [moved] old-format save(s) to [CHARACTER_SAVE_OLD_DIR]", "debug_log.txt")
	CharacterSavePruneIcons(0)
	CharacterSaveRscIndex()
	return 1

/proc/CharacterSavePruneIcons(dry)
	var/r
	try
		r = call_ext(CHARACTER_SAVE_NATIVE, "byond:CbPruneIcons")(CHARACTER_SAVE_ICON_DIR, list("Saves/", "SaveBackups/", "Frozen/"), dry)
	catch(var/exception/e)
		r = "error: nothing removed, the sweep could not run ([e])"
	var/stamp = time2text(world.timeofday, "YYYY-MM-DD hh:mm:ss")
	if(copytext("[r]", 1, 6) == "error")
		text2file("[stamp] character saves: icon sweep skipped, [r]", "debug_log.txt")
	else if(!dry && (!findtext(r, " removed=0") || findtext(r, "failed=")))
		text2file("[stamp] character saves: icon sweep removed unused icons from [CHARACTER_SAVE_ICON_DIR]: [r]", "debug_log.txt")
	return r

/proc/CharacterSaveRefuseBoot(why)
	var/msg = "BOOT REFUSED: [why]"
	world.log << msg
	text2file("[time2text(world.timeofday, "YYYY-MM-DD hh:mm:ss")] [msg]", "debug_log.txt")
	shutdown()
	return 0

/proc/CharacterSavePath(ckey)
	return "[CHARACTER_SAVE_DIR][ckey]"

/proc/CharacterSaveName(ckey)
	return call_ext(CHARACTER_SAVE_NATIVE, "byond:CbPeekName")(CharacterSavePath(ckey))

/proc/CharacterSaveMob(mob/M, path)
	if(!M)
		return 0
	M.PurgeHurtboxDebug()
	if(M.chip_offline)
		M.ChipOnline()
	M.CharacterRigSaveView(1)
	var/list/set_vars = list("@x" = M.x, "@y" = M.y, "@z" = M.z)
	var/list/drop_vars = list()
	M.CharacterSaveOverrides(set_vars, drop_vars)
	var/r
	try
		r = call_ext(CHARACTER_SAVE_NATIVE, "byond:CbSaveMob")(M, path, set_vars, drop_vars)
	catch(var/exception/e)
		r = "error: [e]"
	M.CharacterRigSaveView(0)
	if(copytext("[r]", 1, 3) == "ok")
		if(findtext(r, " lost="))
			world.log << "character save [path]: some values were not saved: [r]"
		return 1
	world.log << "CHARACTER SAVE FAILED [path]: [r]"
	AdminMessage("Character save failed for [M] ([path]): [r]")
	return 0

/proc/CharacterLoadMob(path)
	var/list/RL = list()
	var/status
	try
		status = call_ext(CHARACTER_SAVE_NATIVE, "byond:CbLoadMob")(path, RL)
	catch(var/exception/e)
		status = "error: [e]"
	if(copytext("[status]", 1, 3) != "ok" || RL.len < 3)
		world.log << "CHARACTER LOAD FAILED [path]: [status]"
		return null
	var/mob/M = RL[1]
	var/list/objs = RL[2]
	var/list/extras = RL[3]
	if(findtext(status, "missing_types") || findtext(status, "dropped"))
		world.log << "character load [path]: [status]"
	for(var/i = objs.len, i >= 1, i--)
		var/datum/D = objs[i]
		if(D)
			D.CharacterLoaded()
	M.loc = locate(extras["@x"], extras["@y"], extras["@z"])
	return M

/proc/CharacterArchive(mob/p, deleteSav = FALSE)
	if(!p.Savable)
		return
	var/path = CharacterSavePath(p.ckey)
	if(!CharacterSaveMob(p, path))
		return
	fcopy(path, "[CHARACTER_SAVE_ARCHIVE_DIR][p.ckey]/[p.name]-[time2text(world.realtime, "MM-DD-YYYY_hh-mm-ss")]")
	if(deleteSav)
		fdel(path)

/proc/CharacterSaveReadVar(ckey, name)
	return call_ext(CHARACTER_SAVE_NATIVE, "byond:CbPeekVar")(CharacterSavePath(ckey), name)

/proc/CharacterSavePatch(ckey, list/vars_to_set)
	return call_ext(CHARACTER_SAVE_NATIVE, "byond:CbPatchRoot")(CharacterSavePath(ckey), vars_to_set)

/mob/proc/CharacterSaveOverrides(list/set_vars, list/drop_vars)
	return

/mob/Players/CharacterSaveOverrides(list/set_vars, list/drop_vars)
	if(!OugiIsRoomMap(in_tmp_map))
		return
	if(!isnull(PrevX) && !isnull(PrevY) && !isnull(PrevZ))
		set_vars["@x"] = PrevX
		set_vars["@y"] = PrevY
		set_vars["@z"] = PrevZ
	drop_vars += "in_tmp_map"
	set_vars["pixel_x"] = ougi_return_pixel_x
	set_vars["pixel_y"] = ougi_return_pixel_y
	set_vars["pixel_z"] = ougi_return_pixel_z
	if(ougi_return_transform)
		set_vars["transform"] = ougi_return_transform
	else
		drop_vars += "transform"
	if(!isnull(ougi_return_layer))
		set_vars["layer"] = ougi_return_layer
	if(!isnull(ougi_return_state))
		set_vars["icon_state"] = ougi_return_state
	var/datum/ougi_scene/S = OugiLock
	if(S && S.ougi_alpha_orig && !isnull(S.ougi_alpha_orig[src]))
		set_vars["alpha"] = S.ougi_alpha_orig[src]
	drop_vars += "color"

/datum/proc/CharacterLoaded()
	return

/obj/CharacterLoaded()
	PurgeTransientGraphics()

/mob/CharacterLoaded()
	GfxResetTransientVisuals()

/mob/Players/CharacterLoaded()
	..()
	PurgeHurtboxDebug()

/ascension/CharacterLoaded()
	if(choiceSelected)
		return
	if(isnull(passives))
		passives = list()
	var/path = "[type]"
	var/ascension/a = new path
	for(var/x in a.passives)
		passives[x] = a.passives[x]

/proc/CharacterSaveSchema(datum/D)
	var/list/L = list()
	for(var/v in D.vars)
		if(!issaved(D.vars[v]))
			continue
		L.len += 2
		L[L.len - 1] = v
		L[L.len] = initial(D.vars[v])
	return L

var/global/list/character_save_rsc_by_name
var/global/list/character_save_rsc_names

/proc/CharacterSaveRscIndex()
	if(character_save_rsc_names)
		return
	var/list/all = list()
	var/list/count = list()
	var/i = 0
	var/r = locate("\[0xc000000]")
	while(r)
		var/n = "[r]"
		all[r] = n
		count[n] = (count[n] || 0) + 1
		i++
		r = locate("\[0xc[num2text(i, 6, 16)]]")
	var/list/by_name = list()
	var/list/names = list()
	for(var/x in all)
		var/n = all[x]
		if(count[n] == 1)
			by_name[n] = x
			names[x] = n
	character_save_rsc_by_name = by_name
	character_save_rsc_names = names

/proc/CharacterSaveIconName(r)
	CharacterSaveRscIndex()
	var/c = character_save_rsc_names[r]
	if(c)
		return "c:[c]"
	var/nm = "[r]"
	var/ext = ".dmi"
	var/dot = findlasttext(nm, ".")
	if(dot)
		ext = lowertext(copytext(nm, dot))
	var/h = md5(r)
	if(!h)
		return null
	var/p = "[CHARACTER_SAVE_ICON_DIR][h][ext]"
	if(!fexists(p))
		fcopy(r, p)
	return "h:[h][ext]"

/proc/CharacterSaveIconNames(list/L)
	var/list/out = list()
	for(var/r in L)
		if(istype(r, /icon))
			r = fcopy_rsc(r)
		var/n = character_save_icon_names[r]
		if(!n)
			n = CharacterSaveIconName(r)
			if(n)
				character_save_icon_names[r] = n
				character_save_icons_by_name[n] = r
		out.len++
		out[out.len] = n
	return out

/proc/CharacterLoadIcon(n)
	if(!n)
		return null
	var/r = character_save_icons_by_name[n]
	if(r)
		return r
	var/k = copytext(n, 1, 3)
	if(k == "c:")
		CharacterSaveRscIndex()
		r = character_save_rsc_by_name[copytext(n, 3)]
	else if(k == "h:")
		var/p = "[CHARACTER_SAVE_ICON_DIR][copytext(n, 3)]"
		if(fexists(p))
			r = fcopy_rsc(file(p))
	if(r)
		character_save_icons_by_name[n] = r
		character_save_icon_names[r] = n
	return r

/proc/CharacterLoadResolve(list/P, list/R)
	var/list/po = list()
	for(var/t in P)
		po.len++
		po[po.len] = text2path(t)
	var/list/ro = list()
	for(var/n in R)
		ro.len++
		ro[ro.len] = CharacterLoadIcon(n)
	return list(po, ro)

/proc/CharacterSaveAppearanceField(list/L, n, x)
	L.len += 2
	L[L.len - 1] = n
	L[L.len] = x

/proc/CharacterSaveAppearance(A)
	var/list/L = list()
	if(A:icon)
		CharacterSaveAppearanceField(L, "icon", A:icon)
	if(A:icon_state)
		CharacterSaveAppearanceField(L, "icon_state", A:icon_state)
	if(A:dir != SOUTH)
		CharacterSaveAppearanceField(L, "dir", A:dir)
	CharacterSaveAppearanceField(L, "layer", A:layer)
	CharacterSaveAppearanceField(L, "plane", A:plane)
	if(A:pixel_x)
		CharacterSaveAppearanceField(L, "pixel_x", A:pixel_x)
	if(A:pixel_y)
		CharacterSaveAppearanceField(L, "pixel_y", A:pixel_y)
	if(A:pixel_z)
		CharacterSaveAppearanceField(L, "pixel_z", A:pixel_z)
	if(A:pixel_w)
		CharacterSaveAppearanceField(L, "pixel_w", A:pixel_w)
	if(!isnull(A:color))
		CharacterSaveAppearanceField(L, "color", A:color)
	if(A:alpha != 255)
		CharacterSaveAppearanceField(L, "alpha", A:alpha)
	if(A:blend_mode)
		CharacterSaveAppearanceField(L, "blend_mode", A:blend_mode)
	if(A:appearance_flags)
		CharacterSaveAppearanceField(L, "appearance_flags", A:appearance_flags)
	var/matrix/m = A:transform
	if(m && (m.a != 1 || m.b || m.c || m.d || m.e != 1 || m.f))
		CharacterSaveAppearanceField(L, "transform", m)
	if(A:invisibility)
		CharacterSaveAppearanceField(L, "invisibility", A:invisibility)
	if(A:mouse_opacity != 1)
		CharacterSaveAppearanceField(L, "mouse_opacity", A:mouse_opacity)
	if(A:maptext)
		CharacterSaveAppearanceField(L, "maptext", A:maptext)
	if(A:maptext_width != 32)
		CharacterSaveAppearanceField(L, "maptext_width", A:maptext_width)
	if(A:maptext_height != 32)
		CharacterSaveAppearanceField(L, "maptext_height", A:maptext_height)
	if(A:maptext_x)
		CharacterSaveAppearanceField(L, "maptext_x", A:maptext_x)
	if(A:maptext_y)
		CharacterSaveAppearanceField(L, "maptext_y", A:maptext_y)
	if(A:render_source)
		CharacterSaveAppearanceField(L, "render_source", A:render_source)
	if(A:render_target)
		CharacterSaveAppearanceField(L, "render_target", A:render_target)
	if(A:name)
		CharacterSaveAppearanceField(L, "name", A:name)
	var/list/o = A:overlays
	if(o && o.len)
		CharacterSaveAppearanceField(L, "overlays", CharacterSaveAppearances(o))
	var/list/u = A:underlays
	if(u && u.len)
		CharacterSaveAppearanceField(L, "underlays", CharacterSaveAppearances(u))
	return L

/proc/CharacterSaveAppearancesOf(atom/A, name)
	var/list/L = A.vars[name]
	if(!L || !L.len)
		return list()
	return CharacterSaveAppearances(L)

/proc/CharacterSaveAppearances(list/L)
	var/list/out = list()
	for(var/A in L)
		out.len++
		out[out.len] = CharacterSaveAppearance(A)
	return out

/proc/CharacterLoadAppearance(list/F)
	var/mutable_appearance/M = new
	for(var/i = 1, i < F.len, i += 2)
		var/x = F[i + 1]
		switch(F[i])
			if("icon")
				M.icon = x
			if("icon_state")
				M.icon_state = x
			if("dir")
				M.dir = x
			if("layer")
				M.layer = x
			if("plane")
				M.plane = x
			if("pixel_x")
				M.pixel_x = x
			if("pixel_y")
				M.pixel_y = x
			if("pixel_z")
				M.pixel_z = x
			if("pixel_w")
				M.pixel_w = x
			if("color")
				M.color = x
			if("alpha")
				M.alpha = x
			if("blend_mode")
				M.blend_mode = x
			if("appearance_flags")
				M.appearance_flags = x
			if("transform")
				M.transform = x
			if("invisibility")
				M.invisibility = x
			if("mouse_opacity")
				M.mouse_opacity = x
			if("maptext")
				M.maptext = x
			if("maptext_width")
				M.maptext_width = x
			if("maptext_height")
				M.maptext_height = x
			if("maptext_x")
				M.maptext_x = x
			if("maptext_y")
				M.maptext_y = x
			if("render_source")
				M.render_source = x
			if("render_target")
				M.render_target = x
			if("name")
				M.name = x
			if("overlays")
				M.overlays = x
			if("underlays")
				M.underlays = x
	return M

/character_save_filter_fields
	var/threshold
	var/factor

var/global/list/character_save_filter_params = list("type", "name", "x", "y", "size", "offset", "color", "flags", "icon", "render_source", "space", "threshold", "alpha", "density", "factor", "repeat", "radius", "falloff", "transform", "blend_mode")

/proc/CharacterSaveFilterParam(f, p)
	switch(p)
		if("type")
			return f:type
		if("name")
			return f:name
		if("x")
			return f:x
		if("y")
			return f:y
		if("size")
			return f:size
		if("offset")
			return f:offset
		if("color")
			return f:color
		if("flags")
			return f:flags
		if("icon")
			return f:icon
		if("render_source")
			return f:render_source
		if("space")
			return f:space
		if("threshold")
			return f:threshold
		if("alpha")
			return f:alpha
		if("density")
			return f:density
		if("factor")
			return f:factor
		if("repeat")
			return f:repeat
		if("radius")
			return f:radius
		if("falloff")
			return f:falloff
		if("transform")
			return f:transform
		if("blend_mode")
			return f:blend_mode

/proc/CharacterSaveFilter(f)
	var/list/L = list()
	for(var/p in character_save_filter_params)
		var/x = null
		try
			x = CharacterSaveFilterParam(f, p)
		catch
			continue
		if(isnull(x))
			continue
		L.len += 2
		L[L.len - 1] = p
		L[L.len] = x
	return L

/proc/CharacterLoadFilter(list/F)
	var/list/fargs = list()
	for(var/i = 1, i < F.len, i += 2)
		fargs[F[i]] = F[i + 1]
	return filter(arglist(fargs))
