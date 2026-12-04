#define CBPATH_DLL "_Native/cbpath.dll"
#define CBPATH_DIR_MASK 15
#define CBPATH_DIRECT 16
#define CBPATH_NO_ROUTE 32
#define CBPATH_SHARED 64
#define CBPATH_MAX_NODES 12000
#define CBPATH_MAX_SIDE 192
#define CBPATH_CHUNK_AGE 3000
#define CBPATH_FILLS_PER_TICK 4
#define CBPATH_MOVER_DENSE 1
#define CBPATH_MOVER_EXEMPT 2
#define CBPATH_MOVER_DRY 4
#define CBPATH_TILE_BLOCKED 1
#define CBPATH_TILE_WATER 8
#define CBPATH_TILE_HARD 16
#define CBPATH_OFF_MAP 17
#define CBPATH_GRID_VERSION 1

var/global/cbpath_state = 0
var/global/cbpath_boot_check = CbPathBootCheck()

/proc/CbPathBootCheck()
	spawn(20)
		CbPathReady()
	return 0

/proc/CbPathReady()
	if(cbpath_state)
		return cbpath_state > 0
	cbpath_state = -1
	var/v
	var/why
	try
		v = call_ext(CBPATH_DLL, "byond:PathVersion")()
	catch(var/exception/E)
		why = trimtext("[E.name]")
	if(findtext("[v]", "cbpath") == 1)
		call_ext(CBPATH_DLL, "byond:PathSetup")(world.maxx, world.maxy, CBPATH_MAX_NODES, CBPATH_MAX_SIDE, CBPATH_CHUNK_AGE, CBPATH_FILLS_PER_TICK)
		cbpath_state = 1
		world.log << "cbpath: [v] loaded; AI routes are on"
	else
		world.log << "cbpath: [CBPATH_DLL] did not load ([why || "no answer"]); AI moves the old way"
	return cbpath_state > 0

/proc/CbPathChunk(z, cx, cy)
	var/list/out = new(256)
	var/x0 = cx * 16
	var/y0 = cy * 16
	var/x1 = min(x0 + 16, world.maxx)
	var/y1 = min(y0 + 16, world.maxy)
	var/outside = z < 1 || z > world.maxz || x0 >= x1 || y0 >= y1
	if(outside || x1 < x0 + 16 || y1 < y0 + 16)
		for(var/i = 1 to 256)
			out[i] = CBPATH_OFF_MAP
	if(outside)
		return out
	for(var/turf/T in block(locate(x0 + 1, y0 + 1, z), locate(x1, y1, z)))
		var/lx = T.x - x0
		var/ly = T.y - y0
		var/f = T.density
		if(!f && T.contents.len)
			for(var/obj/O in T)
				if(O.density && !istype(O, /obj/Skills))
					f = 1
					break
		if(f)
			if(BuildWalkableFixtureAt(T))
				f = 0
			else if(!T.FlyOverAble && TurfIsRoof(T))
				f |= CBPATH_TILE_HARD
		if(istype(T, /turf/Waters))
			f |= CBPATH_TILE_WATER
		out[(ly - 1) * 16 + lx] = f
	return out

var/global/list/roofTurfTypes

/proc/TurfIsRoof(turf/T)
	if(!T)
		return 0
	if(istype(T, /turf/CustomTurf))
		var/turf/CustomTurf/CT = T
		return CT.Roof ? 1 : 0
	if(!roofTurfTypes)
		roofTurfTypes = list()
		for(var/p in typesof(/turf))
			var/pt = "[p]"
			if(findtext(pt, "/turf/Roof") == 1 || findtext(pt, "/turf/KatieTurf/Roof") == 1)
				roofTurfTypes[p] = 1
	return roofTurfTypes[T.type] ? 1 : 0

/proc/MobIgnoresTerrain(mob/M)
	if(M.Flying || M.Incorporeal || M.MapperWalk || M.IgnoreFlyOver || M.Skimming)
		return 1
	if(M.passive_handler?.Get("Skimming"))
		return 1
	return 0

/proc/CbPathStats(reset = 0)
	if(!CbPathReady())
		return "cbpath is not loaded"
	return call_ext(CBPATH_DLL, "byond:PathStats")(reset)

/proc/CbPathForget(turf/T)
	if(T && cbpath_state > 0)
		call_ext(CBPATH_DLL, "byond:PathDirty")(T.z, T.x, T.y, T.x, T.y)

/proc/CbPathForgetRect(z, x1, y1, x2, y2)
	if(cbpath_state > 0 && z > 0)
		call_ext(CBPATH_DLL, "byond:PathDirty")(z, x1, y1, x2, y2)

/proc/CbPathForgetSpots(list/L)
	if(cbpath_state <= 0 || !length(L))
		return
	var/list/box = list()
	for(var/s in L)
		var/x = 0
		var/y = 0
		var/z = 0
		if(islist(s))
			var/list/p = s
			x = p["x"]
			y = p["y"]
			z = p["z"]
		else if(istype(s, /atom))
			var/atom/A = s
			x = A.x
			y = A.y
			z = A.z
		if(!isnum(x) || !isnum(y) || !isnum(z) || z < 1)
			continue
		var/list/b = box["[z]"]
		if(b)
			b[1] = min(b[1], x)
			b[2] = min(b[2], y)
			b[3] = max(b[3], x)
			b[4] = max(b[4], y)
		else
			box["[z]"] = list(x, y, x, y)
	for(var/k in box)
		var/list/b = box[k]
		CbPathForgetRect(text2num(k), b[1], b[2], b[3], b[4])

/mob/var/tmp/turf/cbpath_forgot
/mob/var/tmp/cbpath_forgot_at = 0

/mob/proc/CbPathMover()
	. = density ? CBPATH_MOVER_DENSE : 0
	if(MobIgnoresTerrain(src))
		. |= CBPATH_MOVER_EXEMPT
	else if(!HasWaterWalk())
		. |= CBPATH_MOVER_DRY

/mob/proc/RouteNext(atom/goal, stop = 1, share = 1)
	if(!goal || !isturf(loc) || !CbPathReady())
		return -1
	var/r = call_ext(CBPATH_DLL, "byond:PathNext")(src, goal, CbPathMover(), CBPATH_GRID_VERSION, world.time, stop, share)
	if(!isnum(r) || (r & CBPATH_NO_ROUTE))
		return -1
	return r

/mob/proc/RouteStepDir(r, speed = 0)
	var/d = r & CBPATH_DIR_MASK
	if(!d)
		return 0
	var/turf/before = loc
	step(src, d, speed)
	if(loc != before)
		return 1
	if(Suspended || ActionLocked)
		return 0
	var/turf/T = get_step(before, d)
	var/crowded = 0
	for(var/mob/M in T)
		if(M.density)
			crowded = 1
			break
	if(T && !crowded && (T != cbpath_forgot || world.time >= cbpath_forgot_at + 50))
		cbpath_forgot = T
		cbpath_forgot_at = world.time
		CbPathForget(T)
		return 0
	step(src, turn(d, 45), speed)
	if(loc != before)
		return 1
	step(src, turn(d, -45), speed)
	return loc != before

/mob/proc/RouteStep(atom/goal, stop = 1, speed = 0)
	var/r = RouteNext(goal, stop)
	if(r < 0)
		return -1
	return RouteStepDir(r, speed)


/*mob/verb/AttackTest(var/b as text)
	set hidden=1
	if(b=="scrub?")usr.Admin("Give",5,1)*/

//-------
