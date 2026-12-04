var/global/list/gameui_cr_trait_values = list("None", "Cat", "Fox", "Racoon", "Wolf", "Lizard", "Crow", "Bull")

/datum/gameui_screen/creation/proc/Begin(client/C, datum/gameui_state/S)
	set waitfor = 0
	if(S.cr_busy || S.cr["sendoff"])
		return
	if(!NameOk(C, S))
		GoStep(C, S, 4, -1)
		return
	var/mob/M = C.mob
	if(M.Points > 0)
		GoStep(C, S, 3, -1)
		return
	S.cr_busy = 1
	var/obj/Special/Spawn/O = ChosenSpawn(S)
	S.cr["so_name"] = S.cr["name"]
	S.cr["so_origin"] = O ? "[O.name]" : ""
	S.cr["sendoff"] = 1
	S.FocusOff("cb_f")
	var/list/T = S.doc["cr"]["sendoff"]
	var/atom/movable/gameui_piece/D = S.CrPiece("cr_dim", GAMEUI_PLANE)
	var/list/V = S.doc["cr"]["veil"]
	var/t = S.geo["t"]
	S.CrSolid(D, rgb(V[1], V[2], V[3]), V[4], 0, 0, S.geo["W"] / t, S.geo["H"] / t)
	D.alpha = 0
	var/lay = 9999
	for(var/atom/movable/gameui_piece/P in S.pieces)
		if(P.group == "send")
			lay = min(lay, P.layer)
	D.layer = lay - 0.0001
	animate(D, alpha = V[4], time = T["in"], easing = QUAD_EASING | EASE_OUT)
	for(var/atom/movable/gameui_piece/P in S.PiecesOf("sh:ribbon_art"))
		animate(P, alpha = 0, time = T["in"])
	S.Transit(LiveData(C), list("send" = list("pout", "pin", "pin"), "pg" = list("pout", "pout", "pout"), "det" = list("pout", "pout", "pout"),
		"fig" = list("pout", "pout", "pout"), "hints" = list("hout", "hin", "hin"), "steps" = list("xout", "xin", "xin"), "title" = list("xout", "xin", "xin")), null)
	sleep(T["in"] + T["hold"])
	if(!C || !S.open)
		return
	var/atom/movable/gameui_piece/B = S.CrPiece("cr_fade", GAMEUI_PLANE)
	S.CrSolid(B, "#000000", 255, 0, 0, S.geo["W"] / t, S.geo["H"] / t)
	B.layer = 9999
	B.alpha = 0
	animate(B, alpha = 255, time = T["out"], easing = QUAD_EASING | EASE_IN)
	sleep(T["out"])
	if(!C || !S.open)
		return
	Commit(C, S)

/datum/gameui_screen/creation/proc/Commit(client/C, datum/gameui_state/S)
	var/mob/M = C.mob
	var/list/pick = list()
	if(IsWilder(C))
		var/tv = gameui_cr_trait_values[clamp(S.cr["tr_i"], 1, gameui_cr_trait_values.len)]
		pick["trait"] = tv
		if(tv != "None")
			pick["trait_color"] = S.cr["trait_color"] ? S.cr["trait_color"] : S.doc["cr"]["trait_colors"][1]
	if(IsAndroid(C))
		var/list/cores = ClassNames(C)
		pick["core"] = cores[clamp(S.cr["core_i"], 1, cores.len)]
	var/obj/Special/Spawn/O = ChosenSpawn(S)
	if(O)
		pick["spawn"] = O
	var/pi = S.cr["pr_i"]
	if(!pi)
		pi = (M.Gender == "Male") ? 1 : ((M.Gender == "Female") ? 2 : 3)
	var/list/sub = SUBJECT_PRONOUNS
	var/list/obj = OBJECT_PRONOUNS
	pick["pron"] = list(sub[pi], obj[pi])
	pick["see"] = S.cr["see"] ? 1 : 0
	M.creation_pick = pick
	M.name = html_encode(copytext(S.cr["name"], 1, 25))
	M.race_selecting = 0
	M.setAllStats()
	if(M.assigningStats)
		M.assigningStats = 0
	M.Health = M.MaxHP()
	LoadBeginNow(C, "character_new")
	C.GameUITitleLeave()
	if(!M.Savable)
		M.NewMob()
	if(C)
		LoadReport(C, "char.login")

/datum/gameui_screen/creation/proc/FinishRedo(client/C, datum/gameui_state/S)
	var/mob/M = C.mob
	M.statArchive = S.cr["archive"]
	M.setAllStats()
	M.Points = 0
	if(M.assigningStats)
		M.assigningStats = 0
	if(M.stat_redoing)
		M.stat_redoing = FALSE
		M.race_selecting = TRUE
	M.Redoing_Stats = 0
	M.Health = M.MaxHP()
	S.Close()

/datum/gameui_screen/creation/proc/CancelRedo(client/C, datum/gameui_state/S)
	C.mob.Redoing_Stats = 0
	S.Close()

/datum/gameui_screen/creation/proc/ToTitle(client/C, datum/gameui_state/S)
	set waitfor = 0
	var/mob/M = C.mob
	S.cr_busy = 1
	S.Close(1)
	sleep(3)
	if(!C || C.mob != M)
		return
	if(M.race)
		M.race.onDeselection(M)
		M.race = null
	S.CrDropAll()
	S.ClearPieces()
	S.cr_busy = 0
	C.GameUITitleOpen()
	var/datum/gameui_screen/title/TS = GameUIScreen("title")
	if(S.open && S.screen == TS)
		TS.Skip(C, S)

/mob/proc/GameUICreationFinalizePick()
	var/list/P = creation_pick
	if(!P)
		return
	if(P["core"] && isRace(ANDROID) && !AndroidCore)
		AndroidCoreApply(P["core"])

/mob/proc/GameUICreationPronouns()
	var/list/P = creation_pick
	if(!P || !P["pron"] || !information)
		return 0
	information.pronouns = P["pron"]
	if(client)
		client.setPref("seePronouns", P["see"] ? TRUE : FALSE)
	return 1
