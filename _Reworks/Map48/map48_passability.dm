/proc/Map48ClimbTile(turf/T)
	var/k = BuildFixtureKindOf(T)
	if(k == "stairs" || k == "ladder")
		return 1
	for(var/obj/O in T)
		if(BuildFixtureObj(O))
			k = BuildFixtureKindOf(O)
			if(k == "stairs" || k == "ladder")
				return 1
	return 0

/proc/Map48SideBlocked(turf/A, turf/B)
	var/d = get_dir(A, B)
	. = 0
	if(A.m48_edge & d)
		. = 1
	else
		switch(d)
			if(NORTH)
				. = B.m48_edge & SOUTH
			if(SOUTH)
				. = B.m48_edge & NORTH
			if(EAST)
				. = B.m48_edge & WEST
			if(WEST)
				. = B.m48_edge & EAST
	if(. && (Map48ClimbTile(A) || Map48ClimbTile(B)))
		return 0

/proc/Map48EdgeBlocked(turf/A, turf/B)
	if(!A || !B || A == B || A.z != B.z)
		return 0
	var/dx = B.x - A.x
	var/dy = B.y - A.y
	if(dx > 1 || dx < -1 || dy > 1 || dy < -1)
		return 0
	if(!dx || !dy)
		if(!A.m48_edge && !B.m48_edge)
			return 0
		return Map48SideBlocked(A, B)
	var/turf/M1 = locate(B.x, A.y, A.z)
	var/turf/M2 = locate(A.x, B.y, A.z)
	if(!A.m48_edge && !B.m48_edge && (!M1 || !M1.m48_edge) && (!M2 || !M2.m48_edge))
		return 0
	if(M1 && !Map48SideBlocked(A, M1) && !Map48SideBlocked(M1, B))
		return 0
	if(M2 && !Map48SideBlocked(A, M2) && !Map48SideBlocked(M2, B))
		return 0
	return 1

/proc/Map48PathBlocked(turf/A, turf/B)
	var/turf/C = A
	var/n = 0
	while(C && B && C != B && n < 32)
		var/turf/D = get_step(C, get_dir(C, B))
		if(!D)
			return 0
		if(Map48EdgeBlocked(C, D))
			return 1
		C = D
		n++
	return 0

/datum/beam/HeadStopped(obj/Skills/Projectile/_Projectile/head, turf/nx)
	if(head && nx && Map48PathBlocked(get_turf(head), nx))
		return 1
	return ..()

/proc/Map48EdgeIgnores(atom/movable/O)
	if(istype(O, /obj/Skills/Projectile))
		return 0
	if(!O.density)
		return 1
	if(ismob(O))
		var/mob/M = O
		if(M.Flying || M.Incorporeal || M.MapperWalk || M.IgnoreFlyOver)
			return 1
	return 0

/proc/Map48MoverBlocked(atom/movable/O, turf/B)
	if(!isturf(O.loc) || Map48EdgeIgnores(O))
		return 0
	for(var/turf/T in O.locs)
		if(Map48EdgeBlocked(T, B))
			return 1
	return 0

turf/Enter(atom/movable/O, atom/oldloc)
	. = ..()
	if(!.)
		return
	if(m48_roof)
		if(!ismob(O))
			return 0
		var/mob/M = O
		if(!M.IgnoreFlyOver)
			return 0
		return
	if(Map48MoverBlocked(O, src))
		return 0
