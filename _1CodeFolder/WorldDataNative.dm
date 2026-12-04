var/worldNativeError
var/list/worldIconKeys = list()
var/list/worldIconLoaded = list()
var/list/worldIconUsed

proc/WorldNativeErr(r)
	if(isnull(r))
		return "the native library returned nothing"
	if(istext(r) && copytext(r, 1, 7) == "error:")
		return copytext(r, 8)
	return null

proc/WorldNativeFail(what, reason)
	worldNativeError = "[what]: [reason]"
	Log("Mapper", "WORLD DATA NATIVE FAILURE ([what]) in [WORLD_NATIVE]: [reason]", 1)
	world.log << "WORLDDATA native failure ([what]) in [WORLD_NATIVE]: [reason]"
	try
		call_ext(WORLD_NATIVE, "byond:WorldSaveAbort")()
	catch

proc/WorldTextPath(t)
	return text2path(t)

proc/WorldSaveSchema(datum/D)
	var/list/s = list()
	for(var/v in D.vars)
		if(v == "overlays" || !issaved(D.vars[v]))
			continue
		s += v
		s.len++
		s[s.len] = initial(D.vars[v])
	return s

proc/WorldValueBlob(datum/D, v)
	var/value = D.vars[v]
	if(v == "vis_contents")
		var/list/keep = list()
		for(var/atom/A in value)
			if(isobj(A) && A:gfx_transient_visual)
				continue
			keep += A
		if(!keep.len)
			return ""
		value = keep
	var/savefile/S = new
	S["v"] << value
	return S.ExportText("v")

proc/WorldObjectBlob(obj/O)
	var/savefile/S = new
	S["o"] << O
	return S.ExportText("o")

proc/WorldObjectFromBlob(t)
	var/savefile/S = new
	S.ImportText("o", t)
	var/obj/O
	S["o"] >> O
	return O

proc/WorldValueFromBlob(t)
	var/savefile/S = new
	S.ImportText("v", t)
	var/value
	S["v"] >> value
	return value

proc/WorldIconFileName(res)
	var/n = "[res]"
	var/s = n
	var/list/bad = list("/", "\\", ":", "*", "?", "\"", "<", ">", "|")
	for(var/c in bad)
		s = replacetext(s, c, "_")
	if(!length(s))
		s = "icon.dmi"
	if(length(s) > 80)
		s = copytext(s, length(s) - 79)
	return s

proc/WorldIconRemember(res, k)
	if(isnull(worldIconKeys[res]))
		worldIconKeys += res
	worldIconKeys[res] = k

proc/WorldIconKey(res, dir)
	if(!res)
		return ""
	var/k = worldIconKeys[res]
	if(!k || !fexists(dir + k))
		var/pending = dir + "pending.tmp"
		if(fexists(pending))
			fdel(pending)
		if(!fcopy(res, pending))
			return ""
		var/h = md5(file(pending))
		if(!h)
			fdel(pending)
			return ""
		k = "[h]/[WorldIconFileName(res)]"
		if(!fexists(dir + k))
			fcopy(pending, dir + k)
		fdel(pending)
		if(!fexists(dir + k))
			return ""
		WorldIconRemember(res, k)
	if(worldIconUsed)
		var/h2 = copytext(k, 1, findtext(k, "/"))
		if(isnull(worldIconUsed[h2]))
			worldIconUsed += h2
		worldIconUsed[h2] = 1
	return k

proc/WorldIconLoad(k, dir)
	var/key = dir + k
	var/res = worldIconLoaded[key]
	if(res)
		return res
	if(!fexists(key))
		return null
	res = fcopy_rsc(key)
	if(!res)
		return null
	if(isnull(worldIconLoaded[key]))
		worldIconLoaded += key
	worldIconLoaded[key] = res
	WorldIconRemember(res, k)
	return res

proc/WorldIconSweep(dir)
	if(!worldIconUsed || !fexists(dir))
		return
	for(var/entry in flist(dir))
		if(copytext(entry, length(entry)) != "/")
			continue
		if(worldIconUsed[copytext(entry, 1, length(entry))])
			continue
		fdel(dir + entry)

proc/WorldRetireSavefiles(srcDir, destName, ...)
	var/list/a = list(srcDir, WORLD_RETIRED_DIR + destName + "/")
	for(var/i = 3 to args.len)
		a += args[i]
	var/r
	try
		r = call_ext(WORLD_NATIVE, "byond:WorldRetire")(arglist(a))
	catch(var/exception/e)
		r = "error: [e]"
	var/err = WorldNativeErr(r)
	if(err)
		Log("Mapper", "Old savefiles in [srcDir] were not moved to [WORLD_RETIRED_DIR][destName]: [err]. They are ignored while the new save exists.", 1)
	else if(r != "moved 0")
		Log("Mapper", "Old savefiles in [srcDir] [r] to [WORLD_RETIRED_DIR][destName] after the first save in the new format.", 1)

proc/WorldSaveTurfsNative(list/source, custom)
	var/kind = custom ? 2 : 1
	var/path = custom ? WORLD_CUSTOM_TURF_FILE : WORLD_TURF_FILE
	var/dir = custom ? WORLD_CUSTOM_TURF_ICON_DIR : WORLD_TURF_ICON_DIR
	var/what = custom ? "custom turf save" : "turf save"
	var/list/snap
	if(custom)
		snap = list()
		for(var/turf/CustomTurf/A in source)
			snap += A
	else
		snap = source.Copy()
	worldIconUsed = list()
	var/r
	var/err
	try
		r = call_ext(WORLD_NATIVE, "byond:WorldTurfSaveBegin")(kind, dir)
		err = WorldNativeErr(r)
		var/i = 1
		while(!err && i <= snap.len)
			sleep(world.tick_lag)
			r = call_ext(WORLD_NATIVE, "byond:WorldTurfSaveRows")(snap, i, WORLD_TURF_SLICE)
			err = WorldNativeErr(r)
			i += WORLD_TURF_SLICE
		if(!err)
			r = call_ext(WORLD_NATIVE, "byond,await:WorldTurfSaveWrite")(path)
			err = WorldNativeErr(r)
	catch(var/exception/e)
		err = "[e]"
	if(err)
		worldIconUsed = null
		WorldNativeFail(what, err)
		return null
	world.log << "WORLDDATA [what]: [r]"
	WorldIconSweep(dir)
	worldIconUsed = null
	if(custom)
		WorldRetireSavefiles("Saves/Map/", "Map", "CustomTurfs")
	else
		WorldRetireSavefiles("Saves/Map/", "Map", "File")
	return WorldNativeRows(r)

proc/WorldNativeRows(r)
	var/p = findtext(r, "rows=")
	if(!p)
		return 0
	return text2num(copytext(r, p + 5, findtext(r, " ", p)))

proc/WorldLoadTurfsNative(custom)
	var/kind = custom ? 2 : 1
	var/path = custom ? WORLD_CUSTOM_TURF_FILE : WORLD_TURF_FILE
	var/dir = custom ? WORLD_CUSTOM_TURF_ICON_DIR : WORLD_TURF_ICON_DIR
	var/what = custom ? "custom turf load" : "turf load"
	var/r
	var/err
	var/count = 0
	var/list/problems = list()
	try
		r = call_ext(WORLD_NATIVE, "byond:WorldTurfLoadOpen")(path, kind, dir, /matrix)
		err = WorldNativeErr(r)
		var/rows = err ? 0 : r
		var/i = 1
		while(!err && i <= rows)
			var/list/res = call_ext(WORLD_NATIVE, "byond:WorldTurfLoadRows")(i, WORLD_TURF_SLICE)
			err = WorldNativeErr(res)
			if(err)
				break
			var/list/made = res[1]
			if(custom)
				for(var/turf/T in made)
					BuildCustomDefForTurf(T)
					CustomTurfs += T
					for(var/obj/Turfs/B in T)
						if(!B.Builder)
							del(B)
			else
				Turfs += made
				for(var/obj/O in res[2])
					del(O)
			count += made.len
			if(length(res[3]))
				problems += res[3]
			i += WORLD_TURF_SLICE
			sleep(world.tick_lag)
		var/closing = call_ext(WORLD_NATIVE, "byond:WorldTurfLoadClose")()
		if(!err && closing != "offmap=0 failed=0")
			problems += closing
	catch(var/exception/e)
		err = "[e]"
	if(err)
		WorldNativeFail(what, err)
		return null
	if(problems.len)
		Log("Mapper", "World data [what]: [jointext(problems, "; ")]", 1)
	world.log << "WORLDDATA [what]: [count] turfs from [path][problems.len ? "; [jointext(problems, "; ")]" : ""]"
	return count

proc/WorldSaveObjectsNative(list/objs)
	worldIconUsed = list()
	var/r
	var/err
	try
		r = call_ext(WORLD_NATIVE, "byond:WorldObjectSaveBegin")(objs, WORLD_OBJECT_ICON_DIR)
		err = WorldNativeErr(r)
		var/i = 1
		while(!err && i <= objs.len)
			sleep(world.tick_lag)
			r = call_ext(WORLD_NATIVE, "byond:WorldObjectSaveRows")(objs, i, WORLD_OBJECT_SLICE)
			err = WorldNativeErr(r)
			i += WORLD_OBJECT_SLICE
		if(!err)
			r = call_ext(WORLD_NATIVE, "byond,await:WorldObjectSaveWrite")(WORLD_OBJECT_FILE)
			err = WorldNativeErr(r)
	catch(var/exception/e)
		err = "[e]"
	if(err)
		worldIconUsed = null
		WorldNativeFail("object save", err)
		return null
	world.log << "WORLDDATA object save: [r]"
	WorldIconSweep(WORLD_OBJECT_ICON_DIR)
	worldIconUsed = null
	WorldRetireSavefiles("Saves/Itemsave/", "Itemsave", "File", "Stage", "Commit")
	return WorldNativeRows(r)

proc/WorldLoadObjectsNative()
	var/r
	var/err
	try
		r = call_ext(WORLD_NATIVE, "byond:WorldObjectLoad")(WORLD_OBJECT_FILE, WORLD_OBJECT_ICON_DIR, /matrix)
		err = WorldNativeErr(r)
	catch(var/exception/e)
		err = "[e]"
	if(err)
		WorldNativeFail("object load", err)
		return null
	var/list/made = r[1]
	var/list/whole = r[3]
	world.log << "WORLDDATA object load: [r[2]]"
	var/savefile/S = new
	for(var/obj/O in made)
		if(!whole.len || !(O in whole))
			O.Read(S)
	return made
