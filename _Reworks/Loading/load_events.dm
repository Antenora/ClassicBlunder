var/global/list/load_full_events = list("boot", "character", "character_new", "instance")
var/global/list/load_arrival_tasks = list("map.stream" = 2, "prime" = 3, "camera" = 1, "shadows.world" = 2, "perdition.overbright" = 2, "perdition.glare" = 3, "perdition.sun" = 3, "perdition.sunlit" = 6, "perdition.terrain" = 3, "perdition.grade" = 10, "perdition.sky" = 4, "perdition.shafts" = 10, "water.mask" = 4, "weather" = 3)
var/global/list/load_login_tasks = list("char.login" = 6, "view.fence" = 4, "hud" = 5, "keys" = 5)
var/global/list/load_view_tasks = list("view.fence" = 4, "hud" = 5, "perdition.terrain" = 3, "perdition.grade" = 10, "water.mask" = 4, "weather" = 3)
var/global/list/load_reported_tasks = list("char.login", "view.fence", "map.stream", "prime", "instance.built", "travel.arrive")
var/global/list/load_boot_steps = list("globals", "turfs", "objects", "areas", "map", "lightbake", "bodies", "ready")

/proc/LoadTasksFor(datum/load_session/S, event)
	switch(event)
		if("boot")
			var/list/W = LoadBootWeights()
			for(var/step in load_boot_steps)
				S.Task("boot.[step]", W[step], 0)
				if(load_boot_marks[step])
					S.done["boot.[step]"] = 1
		if("character", "character_new")
			for(var/t in load_login_tasks)
				S.Task(t, load_login_tasks[t], !(t in load_reported_tasks))
		if("instance")
			S.Task("instance.built", 8, 0)
		if("travel")
			S.Task("travel.arrive", 1, 0)
		if("view")
			for(var/t in load_view_tasks)
				S.Task(t, load_view_tasks[t], !(t in load_reported_tasks))
			if("perdition.terrain" in S.weights)
				S.weights["perdition.terrain"] = max(S.weights["perdition.terrain"], 3 + PerditionTerrainClientPending(S.C) * 5 / 8)
		if("jump", "zchange")
			S.Arrival(get_turf(S.C.mob))

/proc/LoadModeFor(datum/load_session/S, event)
	if(event in load_full_events)
		return LOAD_MODE_FULL
	if(event == "view" || event == "travel")
		return LOAD_MODE_COVER
	return (S.Pending() > LOAD_FULL_OVER_DS) ? LOAD_MODE_FULL : LOAD_MODE_COVER

/proc/LoadBootWeights()
	var/list/W = list()
	for(var/step in load_boot_steps)
		W[step] = 10
	if(fexists(LOAD_BOOT_FILE))
		for(var/line in splittext(file2text(LOAD_BOOT_FILE), "\n"))
			var/eq = findtext(line, "=")
			if(!eq)
				continue
			var/step = copytext(line, 1, eq)
			var/v = text2num(copytext(line, eq + 1))
			if((step in W) && isnum(v))
				W[step] = max(1, v)
	return W
