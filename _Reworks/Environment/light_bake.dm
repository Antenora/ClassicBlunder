#define LIGHT_BAKE_VERSION 4
#define LIGHT_BAKE_DIR "Saves/LightBake/"
#define LIGHT_BAKE_WALL 2
#define LIGHT_BAKE_ALL 2
#define LIGHT_BAKE_SAVE_AFTER 256

var/global/list/perditionTerrainDirty = list()

/datum/light_bake_chunk
	var/z = 0
	var/cx = 0
	var/cy = 0
	var/done = 0
	var/queued = 0
	var/gen = 0
	var/walls

var/global/lightBakeLive = 0
var/global/lightBakeMaxx = 0
var/global/lightBakeMaxy = 0
var/global/lightBakeCxn = 0
var/global/lightBakeCyn = 0
var/global/list/lightBakeZ = list()
var/global/list/lightBakeQueue = list()
var/global/list/lightBakeUrgent = list()
var/global/list/lightBakeZeroCells
var/global/lightBakeZeroText
var/global/lightBakeBuilt = 0
var/global/lightBakeLoaded = 0
var/global/lightBakeWriting = 0
var/global/lightBakePending = 0
var/global/lightBakeWorking = 0
var/global/lightBakeState = "waiting for boot"
var/global/lightBakeBoot = LightBakeBootStart()

/proc/LightBakeBootStart()
	spawn(50)
		LightBakeWorker()
	return 1

/proc/LightBakeInit()
	lightBakeMaxx = world.maxx
	lightBakeMaxy = world.maxy
	lightBakeCxn = ceil(world.maxx / HD2D_CHUNK)
	lightBakeCyn = ceil(world.maxy / HD2D_CHUNK)
	lightBakeZ = list()
	lightBakeQueue = list()
	lightBakeUrgent = list()
	if(!lightBakeZeroCells)
		lightBakeZeroCells = list()
		for(var/i = 1 to HD2D_CHUNK * HD2D_CHUNK)
			lightBakeZeroCells += "0"
		lightBakeZeroText = jointext(lightBakeZeroCells, "")

/proc/LightBakeStaticZ()
	if(!swapmaps_initialized)
		InitializeSwapMaps()
	return min(swapmaps_compiled_maxz, world.maxz)

/proc/Hd2dWallTop(turf/T)
	return T && T.m48_class && T.m48_class == /turf/Map48Default::m48_class

/proc/LightBakeResize()
	world.log << "LIGHTBAKE the map grew to [world.maxx]x[world.maxy]; every chunk rebuilds"
	LightBakeInit()
	LightBakeQueueStatic()

/proc/LightBakeChunkAt(z, x, y, make = FALSE)
	if(!lightBakeLive)
		return null
	if(world.maxx != lightBakeMaxx || world.maxy != lightBakeMaxy)
		LightBakeResize()
	if(x < 1 || y < 1 || z < 1 || x > lightBakeMaxx || y > lightBakeMaxy || z > world.maxz)
		return null
	if(z > lightBakeZ.len)
		if(!make)
			return null
		lightBakeZ.len = z
	var/list/L = lightBakeZ[z]
	if(!L)
		if(!make)
			return null
		L = new /list(lightBakeCxn * lightBakeCyn)
		lightBakeZ[z] = L
	var/cx = floor((x - 1) / HD2D_CHUNK)
	var/cy = floor((y - 1) / HD2D_CHUNK)
	var/i = cy * lightBakeCxn + cx + 1
	var/datum/light_bake_chunk/C = L[i]
	if(!C && make)
		C = new
		C.z = z
		C.cx = cx
		C.cy = cy
		L[i] = C
	return C

/proc/LightBakeLocal(turf/T)
	return ((T.y - 1) % HD2D_CHUNK) * HD2D_CHUNK + ((T.x - 1) % HD2D_CHUNK) + 1

/proc/LightBakeWallRows(turf/T)
	var/datum/light_bake_chunk/C = LightBakeChunkAt(T.z, T.x, T.y)
	if(!C || !(C.done & LIGHT_BAKE_WALL))
		return -1
	if(!length(C.walls))
		return 0
	return text2ascii(C.walls, LightBakeLocal(T)) - 48

/proc/LightBakeEnqueue(datum/light_bake_chunk/C, urgent = FALSE)
	if(!C)
		return
	if(urgent)
		if(C.queued == 2)
			return
		C.queued = 2
		lightBakeUrgent += C
		return
	if(C.queued)
		return
	C.queued = 1
	lightBakeQueue += C

/proc/LightBakeDirtyRect(z, x0, y0, x1, y1, bits)
	if(!lightBakeLive)
		return
	x0 = max(1, x0)
	y0 = max(1, y0)
	x1 = min(world.maxx, x1)
	y1 = min(world.maxy, y1)
	if(x0 > x1 || y0 > y1)
		return
	for(var/cy = floor((y0 - 1) / HD2D_CHUNK) to floor((y1 - 1) / HD2D_CHUNK))
		for(var/cx = floor((x0 - 1) / HD2D_CHUNK) to floor((x1 - 1) / HD2D_CHUNK))
			var/datum/light_bake_chunk/C = LightBakeChunkAt(z, cx * HD2D_CHUNK + 1, cy * HD2D_CHUNK + 1, TRUE)
			if(!C)
				continue
			C.gen++
			C.done &= ~bits
			if(bits & LIGHT_BAKE_WALL)
				C.walls = null
			LightBakeEnqueue(C)

/proc/LightBakeWallColumnChanged(turf/T)
	if(T)
		perditionTerrainDirty += T
	if(!lightBakeLive || !T)
		return
	LightBakeDirtyRect(T.z, T.x, T.y - 4, T.x, T.y + 4, LIGHT_BAKE_WALL)

/proc/LightBakeQueueStatic()
	var/zmax = LightBakeStaticZ()
	var/n = 0
	for(var/z = 1 to zmax)
		for(var/cy = 0 to lightBakeCyn - 1)
			for(var/cx = 0 to lightBakeCxn - 1)
				var/datum/light_bake_chunk/C = LightBakeChunkAt(z, cx * HD2D_CHUNK + 1, cy * HD2D_CHUNK + 1, TRUE)
				if(C && C.done != LIGHT_BAKE_ALL)
					LightBakeEnqueue(C)
					n++
	return n

/proc/LightBakeDropAll(bits)
	if(!lightBakeLive)
		return 0
	for(var/list/L in lightBakeZ)
		for(var/datum/light_bake_chunk/C in L)
			C.gen++
			C.done &= ~bits
			if(bits & LIGHT_BAKE_WALL)
				C.walls = null
	lightBakePending = 1
	return LightBakeQueueStatic()

/proc/LightBakeRebuildAll()
	if(!lightBakeLive)
		return 0
	_hd2d_cache_ver++
	return LightBakeDropAll(LIGHT_BAKE_ALL)

/proc/LightBakeChunk(datum/light_bake_chunk/C)
	var/g = C.gen
	var/need = ~C.done & LIGHT_BAKE_ALL
	var/z = C.z
	var/x0 = C.cx * HD2D_CHUNK + 1
	var/y0 = C.cy * HD2D_CHUNK + 1
	var/x1 = min(world.maxx, x0 + HD2D_CHUNK - 1)
	var/y1 = min(world.maxy, y0 + HD2D_CHUNK - 1)
	C.done &= ~need
	for(var/ty = y0 to y1)
		for(var/tx = x0 to x1)
			var/turf/T = locate(tx, ty, z)
			if(!T)
				continue
			if(need & LIGHT_BAKE_WALL)
				T._hd2d_wall_ver = 0
	var/got = 0
	var/wv
	if(need & LIGHT_BAKE_WALL)
		var/list/wc = lightBakeZeroCells.Copy()
		var/anyw = 0
		var/wallok = 1
		for(var/ty = y0 to y1)
			for(var/tx = x0 to x1)
				var/turf/T = locate(tx, ty, z)
				if(!T)
					continue
				var/r = Hd2dWallRows(T)
				if(r)
					if(r < 0 || r > 15)
						wallok = 0
					else
						wc[(ty - y0) * HD2D_CHUNK + tx - x0 + 1] = ascii2text(48 + r)
						anyw = 1
		if(wallok)
			wv = anyw ? jointext(wc, "") : ""
			got |= LIGHT_BAKE_WALL
	lightBakeBuilt++
	if(C.gen != g)
		return 0
	if(got & LIGHT_BAKE_WALL)
		C.walls = wv
	C.done |= got
	return 1

/proc/LightBakeClientPass(client/K, turf/center, r)
	if(!lightBakeLive || !K || !center)
		return
	var/x0 = max(1, center.x - r)
	var/y0 = max(1, center.y - r)
	var/x1 = min(world.maxx, center.x + r)
	var/y1 = min(world.maxy, center.y + r)
	for(var/cy = floor((y0 - 1) / HD2D_CHUNK) to floor((y1 - 1) / HD2D_CHUNK))
		for(var/cx = floor((x0 - 1) / HD2D_CHUNK) to floor((x1 - 1) / HD2D_CHUNK))
			var/datum/light_bake_chunk/C = LightBakeChunkAt(center.z, cx * HD2D_CHUNK + 1, cy * HD2D_CHUNK + 1, TRUE)
			if(!C)
				continue
			if(!(C.done & LIGHT_BAKE_WALL))
				LightBakeEnqueue(C, TRUE)

/proc/LightBakeWorker()
	set waitfor = FALSE
	set background = TRUE
	while(WorldLoading)
		sleep(10)
	if(!lightBakeLive)
		LightBakeInit()
		lightBakeLive = 1
		lightBakePending = 1
		var/n = LightBakeQueueStatic()
		lightBakeState = "building"
		world.log << "LIGHTBAKE no bake was loaded; building [n] chunks in the background"
	var/t0 = 0
	var/b0 = 0
	while(1)
		if(lightBakeUrgent.len || lightBakeQueue.len)
			if(!t0)
				t0 = world.timeofday
				b0 = lightBakeBuilt
			var/datum/light_bake_chunk/C
			if(lightBakeUrgent.len)
				C = lightBakeUrgent[lightBakeUrgent.len]
				lightBakeUrgent.len--
			else
				C = lightBakeQueue[lightBakeQueue.len]
				lightBakeQueue.len--
			if(C.queued)
				C.queued = 0
				lightBakeWorking = 1
				if(!LightBakeChunk(C))
					LightBakeEnqueue(C)
				lightBakeWorking = 0
			if(world.tick_usage > 60)
				sleep(world.tick_lag)
			continue
		if(t0)
			var/built = lightBakeBuilt - b0
			var/secs = world.timeofday - t0
			if(secs < 0)
				secs += 864000
			world.log << "LIGHTBAKE built [built] chunks in [secs / 10] s"
			lightBakeState = "ready"
			t0 = 0
			if(lightBakePending || built >= LIGHT_BAKE_SAVE_AFTER)
				lightBakePending = 0
				LightBakeSaveSoon()
		sleep(5)

/proc/LightBakeHeader()
	return "LIGHTBAKE\tversion=[LIGHT_BAKE_VERSION]\tmaxx=[world.maxx]\tmaxy=[world.maxy]\tz=[LightBakeStaticZ()]\tchunk=[HD2D_CHUNK]\trows=[glob ? glob.WALLSHADOW_MAX_ROWS : 0]"

/proc/LightBakeSaveSoon()
	set waitfor = FALSE
	if(!lightBakeLive)
		return
	if(lightBakeWriting)
		lightBakePending = 1
		return
	lightBakeWriting = 1
	try
		LightBakeSave()
	catch(var/exception/e)
		world.log << "LIGHTBAKE save runtime error: [e] on [e.file]:[e.line]"
	lightBakeWriting = 0

/proc/LightBakeSave()
	set background = TRUE
	if(WorldDataLoadFailed())
		world.log << "LIGHTBAKE save skipped: the saved world data did not load this boot"
		return 0
	var/t0 = world.timeofday
	var/zmax = min(LightBakeStaticZ(), lightBakeZ.len)
	var/list/out = list(LightBakeHeader())
	var/n = 0
	var/skipped = 0
	for(var/z = 1 to zmax)
		var/list/L = lightBakeZ[z]
		if(!L)
			skipped += lightBakeCxn * lightBakeCyn
			continue
		for(var/i = 1 to L.len)
			var/datum/light_bake_chunk/C = L[i]
			if(!C || C.done != LIGHT_BAKE_ALL)
				skipped++
				continue
			out += "[z],[C.cx],[C.cy]\t[C.walls]"
			n++
		if(world.tick_usage > 60)
			sleep(world.tick_lag)
	var/txt = jointext(out, "\n")
	var/tmpPath = LIGHT_BAKE_DIR + "bake_new.txt"
	var/dst = LIGHT_BAKE_DIR + "bake.txt"
	fdel(tmpPath)
	text2file(txt, tmpPath)
	var/back = replacetext(file2text(tmpPath), ascii2text(13), "")
	if(length(back) < length(txt) || copytext(back, 1, length(txt) + 1) != txt)
		world.log << "LIGHTBAKE save failed: the new file did not write in full"
		return 0
	fdel(dst)
	fcopy(tmpPath, dst)
	fdel(tmpPath)
	var/secs = world.timeofday - t0
	if(secs < 0)
		secs += 864000
	world.log << "LIGHTBAKE saved [n] chunks ([skipped] not baked yet) in [secs / 10] s, [length(txt)] bytes"
	return 1

/proc/LightBakeDirtyNear(list/dirty, z, cx, cy)
	if(!dirty || !dirty.len)
		return 0
	for(var/dy = -1 to 2)
		for(var/dx = -1 to 1)
			if(dirty["[z],[cx + dx],[cy + dy]"])
				return 1
	return 0

/proc/LightBakeLoad(list/dirty)
	var/t0 = world.timeofday
	LightBakeInit()
	lightBakeLive = 1
	var/path = LIGHT_BAKE_DIR + "bake.txt"
	if(!fexists(path))
		lightBakePending = 1
		world.log << "LIGHTBAKE no saved bake; [LightBakeQueueStatic()] chunks build in the background"
		return 0
	var/list/lines = splittext(replacetext(file2text(path), ascii2text(13), ""), "\n")
	if(!lines.len || lines[1] != LightBakeHeader())
		lightBakePending = 1
		world.log << "LIGHTBAKE the saved bake does not match this build or map ([lines.len ? lines[1] : "empty"]); [LightBakeQueueStatic()] chunks build in the background"
		return 0
	var/zmax = LightBakeStaticZ()
	var/kept = 0
	var/stale = 0
	for(var/li = 2 to lines.len)
		var/list/f = splittext(lines[li], "\t")
		if(f.len < 2)
			continue
		var/list/k = splittext(f[1], ",")
		if(k.len < 3)
			continue
		var/z = text2num(k[1])
		var/cx = text2num(k[2])
		var/cy = text2num(k[3])
		if(z < 1 || z > zmax || cx < 0 || cy < 0 || cx >= lightBakeCxn || cy >= lightBakeCyn)
			continue
		if(LightBakeDirtyNear(dirty, z, cx, cy))
			stale++
			continue
		var/datum/light_bake_chunk/C = LightBakeChunkAt(z, cx * HD2D_CHUNK + 1, cy * HD2D_CHUNK + 1, TRUE)
		if(!C)
			continue
		C.walls = f[2]
		C.done = LIGHT_BAKE_ALL
		kept++
		if(world.tick_usage > 60)
			sleep(world.tick_lag)
	var/queued = LightBakeQueueStatic()
	lightBakeLoaded = kept
	lightBakeState = queued ? "loaded, finishing" : "ready"
	var/secs = world.timeofday - t0
	if(secs < 0)
		secs += 864000
	world.log << "LIGHTBAKE loaded [kept] chunks, [stale] near changed map chunks and [queued - stale] missing rebuild in the background; [secs / 10] s"
	return kept

/proc/LightBakeStatusText()
	if(!lightBakeLive)
		return "lighting bake: [lightBakeState]"
	return "lighting bake: [lightBakeState], [lightBakeLoaded] chunks loaded at boot, [lightBakeBuilt] built since, [lightBakeQueue.len + lightBakeUrgent.len + lightBakeWorking] queued[lightBakeWriting ? ", saving" : ""]"

/mob/Admin2/verb/Lighting_Bake_Rebuild()
	set category = "Admin"
	set name = "Lighting Bake Rebuild"
	if(!lightBakeLive)
		src << "The lighting bake has not started yet."
		return
	var/n = LightBakeRebuildAll()
	lightBakeState = "rebuilding"
	src << "Lighting bake: [n] chunks queued for a rebuild; it saves when they are done."
	Log("Admin", "[ExtractInfo(src)] rebuilt the lighting bake.")

var/global/list/hd2dFlatWhite = list(0,0,0,0, 0,0,0,0, 0,0,0,0, 0,0,0,1, 1,1,1,0)
