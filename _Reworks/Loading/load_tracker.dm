mob/var/tmp/load_hold = 0
mob/var/tmp/load_skill_at = -1000
mob/var/tmp/load_quiet_until = -1000

client/var/tmp/mob/load_watch_mob
client/var/tmp/load_watch_x = 0
client/var/tmp/load_watch_y = 0
client/var/tmp/load_watch_z = 0
client/var/tmp/load_watch_hw = 0
client/var/tmp/load_watch_hh = 0

var/global/list/load_sessions = list()
var/global/load_serial = 0
var/global/load_loop_on = 0
var/global/list/load_boot_marks = list()
var/global/load_boot_last = 0
var/global/load_loop_boot = LoadLoopBoot()

/datum/load_session
	var/client/C
	var/mob/M
	var/serial = 0
	var/list/events = list()
	var/list/weights = list()
	var/list/polled = list()
	var/list/done = list()
	var/list/since = list()
	var/started = 0
	var/event_at = 0
	var/arrival_at = 0
	var/arrival_key
	var/mode = 0
	var/expect_mob = 0
	var/shown = 0
	var/web_hidden = 0
	var/macro_held = 0
	var/fencing = 0
	var/fenced = 0
	var/ended = 0
	var/list/broken = list()

/datum/load_session/proc/Task(name, weight, poll)
	fencing = 0
	fenced = 0
	var/w = weights[name]
	weights[name] = isnum(w) ? max(w, weight) : weight
	if(poll)
		polled[name] = 1
	done -= name
	since[name] = world.time

/datum/load_session/proc/Arrival(turf/T)
	if(!T || ended)
		return
	var/key = "[T.x],[T.y],[T.z]"
	if(key == arrival_key && world.time - arrival_at <= 1)
		return
	arrival_key = key
	arrival_at = world.time
	for(var/t in load_arrival_tasks)
		Task(t, load_arrival_tasks[t], !(t in load_reported_tasks))
	weights["perdition.terrain"] = max(weights["perdition.terrain"], 3 + PerditionTerrainClientPending(C) * 5 / 8)
	if("travel.arrive" in weights)
		done["travel.arrive"] = 1
	spawn()
		LoadMapFence(src, key)
	spawn(world.tick_lag)
		if(!ended && arrival_key == key)
			PerditionPrimeClient(C)
			done["prime"] = 1

/datum/load_session/proc/Pending()
	. = 0
	for(var/t in weights)
		if(!done[t])
			. += weights[t]

/datum/load_session/proc/Frac()
	var/total = 0
	var/have = 0
	for(var/t in weights)
		total += weights[t]
		if(done[t])
			have += weights[t]
	return total > 0 ? have / total : 1

/datum/load_session/proc/AllDone()
	for(var/t in weights)
		if(!done[t])
			return 0
	return 1

/datum/load_session/proc/PendingText()
	var/list/L = list()
	for(var/t in weights)
		if(!done[t])
			L += "[t]:[polled[t] ? "polled" : "reported"]@[world.time - since[t]]"
	return L.len ? jointext(L, ",") : "none"

/datum/load_session/proc/Poll()
	if(!("prime" in weights) || done["prime"])
		for(var/name in polled)
			if(done[name])
				continue
			var/ok = 0
			try
				ok = PerditionReadyCheck(C, name, arrival_at)
			catch(var/exception/e)
				ok = 1
				if(!broken[name])
					broken[name] = 1
					world.log << "LOADSCREEN check [name] runtime: [e] on [e.file]:[e.line]"
			if(!ok && world.time - since[name] >= LOAD_TASK_LIMIT_DS)
				ok = 1
				world.log << "LOADSCREEN task [name] gave up after [world.time - since[name]] ds for [C ? C.ckey : "?"] events=[jointext(events, ",")]"
			if(ok)
				done[name] = 1
	if(("travel.arrive" in weights) && !done["travel.arrive"] && world.time - event_at >= LOAD_TRAVEL_WAIT_DS)
		done["travel.arrive"] = 1

/datum/load_session/proc/Progress()
	var/f = Frac()
	if(f > shown)
		shown = f
		GameUILoadProgress(C, f)

/datum/load_session/proc/Hold(on)
	if(on)
		if(M)
			M.load_hold = 1
		if(C && C.mob)
			C.mob.load_hold = 1
		if(C && !macro_held && mode != LOAD_MODE_DIP)
			macro_held = 1
			winset(C, "mainwindow", "macro=[GameUILoadMacroSet()]")
		return
	if(M)
		M.load_hold = 0
	if(C && C.mob)
		C.mob.load_hold = 0
	if(C && macro_held)
		macro_held = 0
		var/datum/gameui_state/G = C.gameui
		if(!G || !G.open)
			winset(C, "mainwindow", "macro=[(G && G.game_macro) ? G.game_macro : "macro"]")

/datum/load_session/proc/Tick()
	if(ended)
		return
	if(!C)
		ended = 1
		load_sessions -= src
		return
	if(C.mob != M)
		if(!expect_mob || done["char.login"])
			Lift("mob switch", 1)
			return
	Poll()
	if(mode == LOAD_MODE_COVER && world.time - event_at >= LOAD_ESCALATE_DS)
		mode = LOAD_MODE_FULL
		GameUILoadEscalate(C)
	C.HideWebOverlays()
	web_hidden = 1
	Progress()
	if(AllDone())
		if(fenced)
			Lift("ready")
			return
		if(!fencing)
			fencing = 1
			spawn()
				LoadFinalFence(src)
	if(world.time - event_at >= LOAD_CAP_DS || world.time - started >= LOAD_CAP_MAX_DS)
		Lift("cap")
		return
	GameUILoadTick(C)

/datum/load_session/proc/Lift(why, fast = 0)
	if(ended)
		return
	ended = 1
	load_sessions -= src
	Hold(0)
	if(why == "cap" || why == "failsafe")
		world.log << "LOADSCREEN [why] fired for [C ? C.ckey : "?"] events=[jointext(events, ",")] pending=[PendingText()] after [world.time - started] ds"
	if(C)
		GameUILoadLift(C, fast)
		if(web_hidden)
			LoadWebRestore(C, fast ? 0 : LOAD_FADE_OUT_DS)

/proc/LoadWebRestore(client/C, delay)
	set waitfor = FALSE
	if(delay)
		sleep(delay)
	if(C && !LoadSessionOf(C) && !LoadWebHeldElsewhere(C))
		C.RestoreWebOverlays()

/proc/LoadWebHeldElsewhere(client/C)
	if(C.cutscene_active)
		return 1
	var/datum/gameui_state/S = C.gameui
	return S && S.web_hidden

/proc/LoadSessionOf(client/C)
	for(var/datum/load_session/S in load_sessions)
		if(S.C == C && !S.ended)
			return S
	return null

/proc/LoadBegin(client/C, event)
	if(!istype(C) || !C.mob)
		return null
	LoadLoopStart()
	var/datum/load_session/S = LoadSessionOf(C)
	var/fresh = !S
	if(fresh)
		S = new
		S.C = C
		S.M = C.mob
		S.serial = ++load_serial
		S.started = world.time
		load_sessions += S
	S.events += event
	S.event_at = world.time
	if(event == "character" || event == "character_new")
		S.expect_mob = 1
	LoadTasksFor(S, event)
	S.Poll()
	var/want = LoadModeFor(S, event)
	if(fresh)
		S.mode = want
		S.Hold(1)
		C.HideWebOverlays()
		S.web_hidden = 1
		GameUILoadShow(C, S.mode, event)
		spawn(LOAD_CAP_MAX_DS + 30)
			LoadFailsafe(S)
	else if(want > S.mode)
		S.mode = want
		GameUILoadEscalate(C)
	S.Progress()
	return S

/proc/LoadBeginNow(client/C, event)
	var/datum/load_session/S = LoadBegin(C, event)
	if(S)
		sleep(LOAD_SHOW_DS)
	return S

/proc/LoadReport(client/C, name)
	var/datum/load_session/S = LoadSessionOf(C)
	if(!S)
		return
	if(name == "char.login")
		S.M = C.mob
		S.expect_mob = 0
		S.Hold(1)
		for(var/t in load_login_tasks)
			if(!(t in load_reported_tasks))
				S.Task(t, load_login_tasks[t], 1)
		S.Arrival(get_turf(C.mob))
		spawn()
			LoadViewFence(S, C)
	if(name == "instance.built")
		S.Arrival(get_turf(C.mob))
	if(findtext(name, "boot.") == 1)
		S.event_at = world.time
	S.done[name] = 1
	S.Progress()

/proc/LoadPromptWait(client/C)
	if(!C)
		return
	var/datum/load_session/S = LoadSessionOf(C)
	while(S && !S.ended)
		if(S.expect_mob && !S.done["char.login"])
			S.Lift("prompt during login")
			return
		sleep(1)
		if(!C)
			return
		S = LoadSessionOf(C)

/proc/LoadEnd(client/C, why)
	var/datum/load_session/S = LoadSessionOf(C)
	if(S)
		S.Lift(why, 1)

/proc/LoadFailsafe(datum/load_session/S)
	if(S && !S.ended)
		S.Lift("failsafe", 1)

/proc/LoadFinalFence(datum/load_session/S)
	if(!S || !S.C)
		return
	var/serial = S.serial
	winget(S.C, "mapwindow.map", "size")
	if(!S.ended && S.serial == serial && S.fencing && S.AllDone())
		S.fenced = 1

/proc/LoadMapFence(datum/load_session/S, key)
	if(!S || !S.C)
		return
	winget(S.C, "mapwindow.map", "size")
	if(!S.ended && S.arrival_key == key)
		S.done["map.stream"] = 1

/proc/LoadViewFence(datum/load_session/S, client/C)
	if(!C)
		return
	winget(C, "mapwindow.map", "size")
	sleep(world.tick_lag)
	winget(C, "mapwindow.map", "size")
	if(S && !S.ended)
		S.done["view.fence"] = 1
		GameUILoadGeometry(C)

/proc/LoadViewChanged(client/C)
	if(!C || !C.mob || C.cutscene_active)
		return
	var/datum/load_session/S = LoadBegin(C, "view")
	if(S)
		GameUILoadHidePieces(C)
		spawn()
			LoadViewFence(S, C)

/proc/LoadViewKey(client/C)
	return "[C.view]|[C.view_fit_last_zoom]|[C.view_fit_last_pw]x[C.view_fit_last_ph]"

/proc/LoadViewBegin(client/C)
	if(LoadSessionOf(C))
		GameUILoadHidePieces(C)
	return LoadViewKey(C)

/proc/LoadViewDone(client/C, before)
	if(!C)
		return
	if(LoadViewKey(C) != before)
		LoadViewChanged(C)
	else if(LoadSessionOf(C))
		spawn()
			GameUILoadGeometry(C)

/proc/LoadQuietMove(mob/M)
	if(M)
		M.load_quiet_until = world.time + 1

/proc/LoadSkillUsed(mob/M)
	if(M)
		M.load_skill_at = world.time

/proc/LoadUnderSkill(mob/M)
	if(!M)
		return 0
	if(world.time - M.load_skill_at <= LOAD_SKILL_WINDOW_DS)
		return 1
	return M.is_dashing || M.ActiveZanzo || M.GargantaCrossing

/proc/LoadWatchable(client/C)
	if(!C || !C.mob || C.cutscene_active)
		return 0
	var/mob/M = C.mob
	if(M.OugiLock || M.in_tmp_map)
		return 0
	return 1

/proc/LoadBeforeMove(mob/M)
	if(!M || !M.client)
		return
	if(!LoadWatchable(M.client) || M.load_quiet_until >= world.time - 1)
		return
	if(M.InCombat() || LoadUnderSkill(M))
		return
	LoadBegin(M.client, "travel")

/proc/LoadWatchSet(client/K, turf/T)
	K.load_watch_x = T.x
	K.load_watch_y = T.y
	K.load_watch_z = T.z
	var/list/d = GfxCameraViewTiles(K)
	K.load_watch_hw = round(d[1] / 2) + LOAD_JUMP_MARGIN
	K.load_watch_hh = round(d[2] / 2) + LOAD_JUMP_MARGIN

/proc/LoadWatch(client/K)
	var/mob/M = K.mob
	if(!M)
		return
	var/turf/T = get_turf(M)
	if(!T)
		return
	if(K.load_watch_mob != M || !K.load_watch_z)
		K.load_watch_mob = M
		LoadWatchSet(K, T)
		return
	if(T.z != K.load_watch_z || abs(T.x - K.load_watch_x) > K.load_watch_hw || abs(T.y - K.load_watch_y) > K.load_watch_hh)
		LoadJumped(K, M, T, T.z != K.load_watch_z)
	LoadWatchSet(K, T)

/proc/LoadJumped(client/K, mob/M, turf/T, zchange)
	var/datum/load_session/S = LoadSessionOf(K)
	if(S)
		S.Arrival(T)
		return
	if(M.load_quiet_until >= world.time - 1 || !LoadWatchable(K))
		return
	if(M.InCombat() || LoadUnderSkill(M))
		GameUILoadDip(K)
		return
	LoadBegin(K, zchange ? "zchange" : "jump")

/proc/LoadBootStep(step)
	var/now = world.timeofday
	if(!load_boot_last)
		load_boot_last = now
	var/d = now - load_boot_last
	if(d < 0)
		d += 864000
	load_boot_marks[step] = max(1, d)
	load_boot_last = now
	for(var/datum/load_session/S in load_sessions)
		if(("boot.[step]" in S.weights) && S.C)
			LoadReport(S.C, "boot.[step]")
	if(step == "ready")
		var/list/out = list()
		for(var/s in load_boot_steps)
			if(load_boot_marks[s])
				out += "[s]=[load_boot_marks[s]]"
		if(fexists(LOAD_BOOT_FILE))
			fdel(LOAD_BOOT_FILE)
		text2file(jointext(out, "\n"), LOAD_BOOT_FILE)

/proc/LoadLoopBoot()
	spawn(10)
		LoadLoopStart()
	return 1

/proc/LoadLoopStart()
	if(load_loop_on)
		return
	load_loop_on = 1
	spawn()
		_LoadLoop()

/proc/_LoadLoop()
	set waitfor = FALSE
	while(1)
		for(var/client/K)
			try
				LoadWatch(K)
			catch(var/exception/e)
				world.log << "LOADSCREEN watch runtime: [e] on [e.file]:[e.line]"
		for(var/datum/load_session/S in load_sessions.Copy())
			try
				S.Tick()
			catch(var/exception/e2)
				world.log << "LOADSCREEN tick runtime: [e2] on [e2.file]:[e2.line]"
				S.Lift("failsafe", 1)
		sleep(world.tick_lag)
