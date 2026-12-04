var/global/list/gameui_cr_steps = list("race", "look", "stats", "name", "origin", "confirm")
var/global/list/gameui_cr_stats = list("Strength", "Endurance", "Force", "Offense", "Defense", "Speed", "Vitality")

/datum/gameui_state/var/cr_mode = "create"
/datum/gameui_state/var/cr_step = 1
/datum/gameui_state/var/cr_reached = 1
/datum/gameui_state/var/cr_zone = "list"
/datum/gameui_state/var/cr_tab = "ov"
/datum/gameui_state/var/cr_busy = 0
/datum/gameui_state/var/list/cr = list()

/datum/gameui_screen/creation
	id = "creation"

/mob/proc/GameUICreationBegin()
	if(!client)
		return
	var/datum/gameui_state/S = client.GameUI()
	var/datum/gameui_screen/creation/CS = GameUIScreen("creation")
	S.cr_mode = "create"
	S.cr_step = 1
	S.cr_reached = 1
	S.cr_zone = "list"
	S.cr_tab = "ov"
	S.cr_busy = 0
	S.cr = list("name" = "", "pr_i" = 0, "see" = 1, "tr_i" = 1, "core_i" = 1, "og_i" = 1, "og_top" = 0, "rc_pick" = 1, "rc_top" = 0,
		"look_row" = 1, "hair_top" = 0, "stat_row" = 1, "cb_i" = 1, "pr_row" = 3, "trait_color" = null, "refused" = 0)
	S.cr["races"] = GameUICrRaces(src)
	S.cr["hairs"] = GameUICrHairs()
	CS.SetRace(client, S, 1, 1)
	if(S.open && S.screen && S.screen.id == "title")
		S.tt_token++
		S.tt_intro = 0
		S.Go("creation")
		var/datum/gameui_state/SS = S
		spawn(8)
			if(SS && SS.screen && SS.screen.id == "creation")
				SS.CrDropAll("tt_")
	else
		S.Open("creation")

/mob/proc/GameUIStatRedo()
	if(!client || !race)
		return
	var/datum/gameui_state/S = client.GameUI()
	if(S.open)
		S.Close(1)
	S.cr_mode = "redo"
	S.cr_step = 3
	S.cr_reached = 3
	S.cr_zone = "rows"
	S.cr_busy = 0
	S.cr = list("stat_row" = 1)
	var/datum/statHolder/H = new
	H.reset(GameUICrStatsFor(race))
	S.cr["archive"] = H
	var/pool = race.statPoints
	var/race/template = GetRaceInstanceFromType(race.type)
	if(template)
		pool = template.statPoints
	S.cr["pool"] = pool
	S.cr["left"] = pool
	S.ReadGeometry()
	S.Open("creation")

/datum/gameui_screen/creation/proc/M(client/C)
	return C.mob

/datum/gameui_screen/creation/proc/Archive(client/C, datum/gameui_state/S)
	if(S.cr_mode == "redo")
		return S.cr["archive"]
	return C.mob.statArchive

/datum/gameui_screen/creation/proc/PointsLeft(client/C, datum/gameui_state/S)
	if(S.cr_mode == "redo")
		return S.cr["left"]
	return C.mob.Points

/datum/gameui_screen/creation/proc/PointsPool(client/C, datum/gameui_state/S)
	if(S.cr_mode == "redo")
		return S.cr["pool"]
	return C.mob.Max_Points

/datum/gameui_screen/creation/proc/Race(client/C)
	return C.mob.race

/datum/gameui_screen/creation/proc/SetRace(client/C, datum/gameui_state/S, i, fresh = 0)
	var/list/RL = S.cr["races"]
	if(!RL || !RL.len)
		return
	i = clamp(i, 1, RL.len)
	var/mob/M = C.mob
	var/race/r = RL[i]
	S.cr["race_i"] = i
	var/keep_gender = M.Gender
	M.setRace(r, FALSE, TRUE)
	var/list/opts = M.race.gender_options
	if(!(keep_gender in opts))
		M.Gender = opts[1]
	S.cr["class_i"] = 1
	S.cr["core_i"] = 1
	S.cr["tr_i"] = 1
	S.cr["rc_pick"] = 1
	S.cr["rc_top"] = 0
	S.cr["body_i"] = 1
	S.cr["og_i"] = 1
	S.cr["og_top"] = 0
	ApplyClass(C, S)
	ApplyBody(C, S)
	if(!M.Hair_Base)
		var/list/H = S.cr["hairs"]
		if(H && H.len)
			ApplyHair(C, S, 1)
	S.cr["racials"] = GameUICrRacials(M.race)
	S.cr["spawns"] = GameUICrSpawns(M)

/datum/gameui_screen/creation/proc/ApplyClass(client/C, datum/gameui_state/S)
	var/mob/M = C.mob
	var/race/R = M.race
	var/ci = clamp(S.cr["class_i"], 1, length(R.classes))
	R.current_class = ci
	M.Class = R.classes[ci]
	M.statArchive = new
	M.statArchive.reset(GameUICrStatsFor(R))
	M.SetStatPoints(R.statPoints)

/datum/gameui_screen/creation/proc/BodyIcons(race/R, sex)
	if(sex == "Male")
		return R.icon_male
	if(sex == "Female")
		return R.icon_female
	return R.icon_neuter

/datum/gameui_screen/creation/proc/ApplyBody(client/C, datum/gameui_state/S)
	var/mob/M = C.mob
	var/list/L = BodyIcons(M.race, M.Gender)
	if(!L || !L.len)
		return
	var/bi = clamp(S.cr["body_i"], 1, L.len)
	S.cr["body_i"] = bi
	M.icon = L[bi]
	M.icon_state = ""
	M.dir = SOUTH
	if(M.Hair_Base)
		M.Hairz("Add")

/datum/gameui_screen/creation/proc/ApplyHair(client/C, datum/gameui_state/S, hi)
	var/mob/M = C.mob
	var/list/H = S.cr["hairs"]
	if(!H || !H.len)
		return
	hi = clamp(hi, 1, H.len)
	S.cr["hair_i"] = hi
	var/obj/Hairs/O = H[hi]
	M.Hair_Base = initial(O.icon)
	if(!M.Hair_Color)
		var/list/cd = GameUIDoc("creation")
		M.Hair_Color = cd["cr"]["swatch_colors"][1]
	M.Hairz("Add")

/datum/gameui_screen/creation/proc/IsWilder(client/C)
	return C.mob.race && C.mob.isRace(WILDER)

/datum/gameui_screen/creation/proc/IsAndroid(client/C)
	return C.mob.race && C.mob.isRace(ANDROID)

/datum/gameui_screen/creation/proc/LookRows(client/C)
	if(IsWilder(C))
		return list("sex", "body", "hair", "hcol", "traits", "tcol", "portrait")
	return list("sex", "body", "hair", "hcol", "portrait")

/datum/gameui_screen/creation/proc/StepName(datum/gameui_state/S)
	return gameui_cr_steps[clamp(S.cr_step, 1, gameui_cr_steps.len)]

/datum/gameui_screen/creation/Prepare(client/C, datum/gameui_state/S)
	SyncLists(C, S)

/datum/gameui_screen/creation/proc/SetList(datum/gameui_state/S, lid, row)
	S.sel[lid] = row
	S.vis[lid] = row

/datum/gameui_screen/creation/proc/SyncLists(client/C, datum/gameui_state/S)
	for(var/lid in list("rl", "rl_f", "tabs", "rc", "rc_f", "cwa", "rates", "lk", "lk_f", "sx", "bd", "hr", "hc", "tr", "tr_f", "lpb", "lpb_f",
		"sr", "srl", "srr", "srates", "pr", "pr_f", "og", "og_f", "cb", "cb_f", "steps"))
		SetList(S, lid, -1)
	if(S.cr_mode == "redo")
		SetList(S, "sr", S.cr["stat_row"] - 1)
		return
	var/mob/M = C.mob
	var/ri = GameUINum(S.cr["race_i"], 1) - 1 - GameUINum(S.cr["rl_top"], 0)
	SetList(S, "rl", ri)
	if(S.cr_step == 1)
		SetList(S, "rl_f", ri)
	var/slot = S.cr["rc_pick"] - 1 - S.cr["rc_top"]
	SetList(S, "rc", slot)
	if(S.cr_zone == "racials")
		SetList(S, "rc_f", slot)
	var/lr = S.cr["look_row"] - 1
	SetList(S, "lk", lr)
	if(S.cr_zone == "list" && S.cr_step == 2)
		SetList(S, "lk_f", lr)
	var/list/opts = M.race ? M.race.gender_options : list()
	var/sxi = opts.Find(M.Gender) - 1
	var/look_id = (S.cr_step == 2) ? LookId(C, S) : null
	if(look_id == "sex")
		SetList(S, "sx", (opts.len == 1) ? 2 : sxi)
	if(look_id == "body")
		SetList(S, "bd", GameUINum(S.cr["body_i"], 1) - 1)
	var/hrow = GameUINum(S.cr["hair_i"], 1) - 1 - S.cr["hair_top"] * gameui_cr_hair_cols()
	SetList(S, "hr", hrow)
	SetList(S, "tr", S.cr["tr_i"] - 1)
	if(S.cr_zone == "det")
		SetList(S, "tr_f", S.cr["tr_i"] - 1)
	if(S.cr_step == 3)
		SetList(S, "sr", S.cr["stat_row"] - 1)
	SetList(S, "pr", (S.cr["pr_row"] <= 2) ? S.cr["pr_row"] - 1 : -1)
	if(S.cr_step == 4)
		SetList(S, "pr_f", S.cr["pr_row"] - 1)
	var/og = S.cr["og_i"] - 1 - S.cr["og_top"]
	SetList(S, "og", og)
	if(S.cr_step == 5)
		SetList(S, "og_f", og)
	SetList(S, "cb", S.cr["cb_i"] - 1)
	if(S.cr_step == 6)
		SetList(S, "cb_f", S.cr["cb_i"] - 1)

/proc/gameui_cr_hair_cols()
	return 5

/datum/gameui_screen/creation/proc/SwatchIndex(client/C, datum/gameui_state/S)
	var/list/sw = S.doc ? S.doc["cr"]["swatch_colors"] : list()
	var/c = lowertext("[C.mob.Hair_Color]")
	for(var/i = 1 to sw.len)
		if(lowertext(sw[i]) == c)
			return i
	return 0

/atom/movable/gameui_piece/var/tmp/cr_filled = 0

/datum/gameui_screen/creation/proc/ListAlphas(datum/gameui_state/S)
	for(var/atom/movable/gameui_piece/P in S.pieces)
		if(!P.lid || P.shown != 1 || P.enter_end > world.time)
			continue
		if(P.role != "idle" && P.role != "sel" && P.role != "guide")
			continue
		var/a = S.RestAlpha(P)
		if(P.alpha != a)
			animate(P)
			P.alpha = a
			P.transform = null
			P.color = null
