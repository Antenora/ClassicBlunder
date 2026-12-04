#define MAPVIEWER_KEY_FILE "Saves/MapViewerKey.txt"
#define MAPVIEWER_KEY_MIN 16
#define MAPVIEWER_KEY_RECHECK 600

var/mapviewer_key = ""
var/mapviewer_key_read_at = null

/world/Topic(T, Addr, Master, Keys)
	if(istext(T) && copytext(T, 1, 11) == "mapmarkers")
		return MapViewerMarkersReply(T)
	return ..()

/proc/MapViewerKey()
	if(isnull(mapviewer_key_read_at) || world.time - mapviewer_key_read_at >= MAPVIEWER_KEY_RECHECK)
		mapviewer_key_read_at = world.time
		mapviewer_key = fexists(MAPVIEWER_KEY_FILE) ? trimtext(file2text(MAPVIEWER_KEY_FILE)) : ""
	return mapviewer_key

/proc/MapViewerMarkersReply(T)
	var/k = MapViewerKey()
	if(length(k) < MAPVIEWER_KEY_MIN)
		return json_encode(list("ok" = 0, "disabled" = 1))
	var/list/q = params2list(T)
	var/given = q["key"]
	if(!istext(given) || given != k)
		return json_encode(list("ok" = 0, "error" = "bad key"))
	var/list/pl = list()
	var/list/np = list()
	for(var/mob/M in world)
		if(istype(M, /mob/Creation))
			continue
		var/atom/A = M.loc
		while(A && !isturf(A))
			A = A.loc
		if(!A)
			continue
		var/sx = 0
		var/sy = 0
		if(M.loc == A)
			sx = M.step_x
			sy = M.step_y
		var/flags = M.invisibility > 0 ? 1 : 0
		if(M.client || M.key)
			if(!M.client)
				flags |= 2
			pl[++pl.len] = list(M.name, M.key, A.x, A.y, A.z, sx, sy, flags)
		else
			np[++np.len] = list(M.name, "[M.type]", A.x, A.y, A.z, sx, sy, flags, ref(M))
	return json_encode(list("ok" = 1, "t" = world.time, "server" = world.name, "p" = pl, "n" = np))
