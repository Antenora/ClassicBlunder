/datum/gameui_screen/creation/LiveData(client/C)
	var/list/D = list()
	var/datum/gameui_state/S = C.gameui
	var/mob/M = C.mob
	if(!S || !M || !S.doc || !S.geo)
		return D
	if(S.cr["sendoff"])
		D["sendoff"] = 1
		D["so_name"] = S.cr["so_name"]
		D["so_origin"] = S.cr["so_origin"]
		return D
	var/step = StepName(S)
	D["rib"] = (S.cr_mode == "redo") ? "redo" : "creation"
	D["page"] = step
	if(S.cr_mode != "redo")
		for(var/i = 1 to 5)
			D["st[i - 1]"] = (i == S.cr_step) ? "on" : ((i <= S.cr_reached || S.cr_step == 6) ? "idle" : "off")
			if(i != S.cr_step && (i <= S.cr_reached || S.cr_step == 6))
				D["st[i - 1]_hit"] = 1
	switch(step)
		if("race")
			RaceData(C, S, M, D)
		if("look")
			LookData(C, S, M, D)
		if("stats")
			StatsData(C, S, M, D)
		if("name")
			NameData(C, S, M, D)
		if("origin")
			OriginData(C, S, M, D)
		if("confirm")
			ConfirmData(C, S, M, D)
	return D

/datum/gameui_screen/creation/proc/TitleKey(datum/gameui_state/S, list/D, key, name)
	D[key] = name
	if(!(name in S.doc["cr"]["title_names"]))
		D["[key]_live"] = 1

/datum/gameui_screen/creation/proc/Thumb(top, total, visible, area)
	var/size = visible / max(1, total)
	var/n = area / (64 * size)
	var/t = (total > visible) ? top / (total - visible) * (n - visible) : 0
	return list(t, n)

/datum/gameui_screen/creation/proc/RaceData(client/C, datum/gameui_state/S, mob/M, list/D)
	var/list/RL = S.cr["races"]
	var/rows = S.doc["cr"]["rows"]["race"]
	var/n = min(RL.len, rows)
	var/top = GameUINum(S.cr["rl_top"], 0)
	D["hints"] = (S.cr_tab == "rc") ? "race_rc" : "race_ov"
	D["rl_n"] = n
	D["rl_note"] = "[RL.len] races"
	for(var/i = 1 to n)
		var/race/R = RL[top + i]
		var/tag = ""
		if(length(R.classes) > 1)
			var/w = (R.name == "Namekian") ? "clans" : "classes"
			tag = "[length(R.classes)] [w]"
		if(R.type == ANDROID)
			tag = "3 cores"
		D["rl[i - 1]"] = list("n" = R.name, "t" = tag)
		D["rl[i - 1]_n"] = 1
		if(tag)
			D["rl[i - 1]_t"] = 1
	D["tab"] = S.cr_tab
	var/race/R = M.race
	if(S.cr_tab == "ov")
		TitleKey(S, D, "race_name", R.name)
		D["pic"] = GameUICrFile(R.visual)
		var/word = ClassWord(C)
		if(word)
			D["below"] = "class"
			D["cw"] = word
			var/list/cls = ClassNames(C)
			var/ci = (word == "Core") ? S.cr["core_i"] : S.cr["class_i"]
			D["cw_note"] = "[ci] of [cls.len]"
			D["cw_name_room"] = FitRoom(C, 340)
			D["cw_name"] = FitName(C, S, cls[ci], "cw:name", 340)
			var/line = (word == "Core") ? GameUICrClassLineFor(cls[ci], "") : GameUICrClassLine(R, ci)
			var/list/ln = S.CrWrap(line, S.doc["cr"]["class_room"], "reg", S.CrRef(18))
			for(var/j = 1 to min(ln.len, S.doc["cr"]["rows"]["class_lines"]))
				D["cw_l[j - 1]"] = ln[j]
		else
			D["below"] = "starts"
			var/list/st = list()
			for(var/list/e in S.cr["racials"])
				if(e["kind"] == "passive" || e["kind"] == "skill")
					st += list(e)
			D["sw_note"] = "[st.len]"
			for(var/j = 1 to min(st.len, S.doc["cr"]["rows"]["starts"]))
				var/list/e = st[j]
				D["sw[j - 1]"] = 1
				var/sroom = e["v"] ? 359 - S.CrTextW("[e["v"]]", "bold", S.CrRef(24)) / S.geo["ss"] - 12 : 416
				sroom = FitRoom(C, sroom)
				D["sw[j - 1]_room"] = sroom
				D["sw[j - 1]_n"] = FitName(C, S, e["n"], "sw:n0", sroom)
				if(e["v"])
					D["sw[j - 1]_v"] = e["v"]
				D["sw[j - 1]_k"] = e["k"]
		AboutData(C, S, M, D)
	else
		RacialsData(C, S, M, D)

/proc/GameUICrClassLineFor(name, fallback)
	GameUICrText()
	return gameui_cr_classlines[name] ? gameui_cr_classlines[name] : fallback

/datum/gameui_screen/creation/proc/ClassWord(client/C)
	var/race/R = C.mob.race
	if(IsAndroid(C))
		return "Core"
	if(length(R.classes) > 1)
		return (R.name == "Namekian") ? "Clan" : "Class"
	return null

/datum/gameui_screen/creation/proc/ClassNames(client/C)
	if(IsAndroid(C))
		return list(ANDROID_CORE_ETERNAL, ANDROID_CORE_ABSORPTION, ANDROID_CORE_BIO)
	return C.mob.race.classes

/datum/gameui_screen/creation/proc/AboutData(client/C, datum/gameui_state/S, mob/M, list/D)
	var/race/R = M.race
	var/list/room = S.doc["cr"]["blurb_room"]
	var/px = S.CrRef(24)
	var/list/ln = S.CrWrap("[R.desc]", room[1], "reg", px)
	var/nl = S.doc["cr"]["rows"]["blurb"]
	if(ln.len > nl)
		ln = S.CrWrap("[R.desc]", room[2], "reg", px)
		var/list/shown = ln.Copy(1, nl + 1)
		shown[nl] = S.CrEllipsis(shown[nl], room[2], "reg", px)
		D["ab_scroll"] = Thumb(0, ln.len, nl, nl * 36 - 4 + 6)
		ln = shown
	for(var/j = 1 to min(ln.len, nl))
		D["ab_l[j - 1]"] = ln[j]
	D["ab_shift"] = min(ln.len, nl) - nl
	D["ab_points"] = "Starts with [M.Max_Points] stat points."
	var/list/st = GameUICrStatsFor(R)
	for(var/j = 1 to 7)
		D["bs[j - 1]"] = GameUICrNum(st[j])
		D["bs[j - 1]_f"] = min(1, st[j] / S.doc["cr"]["stat_max"])
	var/list/rt = GameUICrRates(R)
	for(var/j = 1 to rt.len)
		D["rt[j - 1]"] = rt[j]

/datum/gameui_screen/creation/proc/RacialsData(client/C, datum/gameui_state/S, mob/M, list/D)
	var/list/RC = S.cr["racials"]
	var/rows = S.doc["cr"]["rows"]["racials"]
	var/top = S.cr["rc_top"]
	D["rc_note"] = "[RC.len]"
	D["rc_pot"] = "Potential"
	for(var/i = 1 to rows)
		var/e_i = top + i
		if(e_i > RC.len)
			break
		var/list/e = RC[e_i]
		var/list/tags = S.doc["cr"]["fit_rows"]["rc_tag"]
		var/rroom = tags[e["k"] ? e["k"] : ""]
		if(!isnum(rroom))
			rroom = tags["Passive"]
		rroom = FitRoom(C, rroom)
		D["rc[i - 1]_room"] = rroom
		var/list/two = WrapRow(C, S, e["n"], rroom)
		if(two)
			D["rc[i - 1]"] = list("n" = e["n"], "a" = two[1], "b" = two[2], "v" = e["v"])
			D["rc[i - 1]_w"] = 1
		else
			D["rc[i - 1]"] = list("n" = FitName(C, S, e["n"], "rc:n0_i", rroom), "v" = e["v"])
			D["rc[i - 1]_n"] = 1
		if(e["v"])
			D["rc[i - 1]_v"] = 1
		if(e["k"])
			D["rc[i - 1]_k"] = e["k"]
		if(e["pot"])
			D["rc[i - 1]_p"] = 1
	if(RC.len > rows)
		D["rc_scroll"] = Thumb(top, RC.len, rows, 655 + 6)
	var/pick = clamp(S.cr["rc_pick"], 1, max(1, RC.len))
	D["dt_note"] = "[pick < 10 ? "0" : ""][pick] / [RC.len < 10 ? "0" : ""][RC.len]"
	if(!RC.len)
		return
	var/list/e = RC[pick]
	D["dt_name_room"] = FitRoom(C, 669)
	D["dt_meta_room"] = FitRoom(C, 669)
	D["dt_name"] = FitName(C, S, e["n"], "dt:name", 669)
	D["dt_meta"] = FitName(C, S, GameUICrMeta(e), "dt:meta", 669)
	if(e["kind"] == "asc")
		D["det"] = "asc"
		var/ascension/A = e["asc"]
		var/list/g = GameUICrGains(A)
		var/gs = S.doc["cr"]["rows"]["gains"]
		for(var/j = 1 to min(g.len, gs))
			var/groom = FitRoom(C, 300 - S.CrTextW("[g[j][2]]", "bold", S.CrRef(24)) / S.geo["ss"] - 12)
			D["gl[j - 1]_room"] = groom
			D["gl[j - 1]"] = FitName(C, S, g[j][1], "dt:gl0", groom)
			D["gv[j - 1]"] = g[j][2]
		D["gn_shift"] = round((min(g.len, gs) + 1) / 2)
		var/list/ch = A.choices
		if(ch && ch.len)
			D["dt_choose"] = 1
			var/k = 0
			for(var/nm in ch)
				k++
				if(k > S.doc["cr"]["rows"]["choices"])
					break
				var/list/te = GameUICrEntry(M.race, nm, nm)
				D["ch[k - 1]"] = 1
				D["ch[k - 1]_room"] = FitRoom(C, 112)
				D["ch[k - 1]_n"] = FitName(C, S, nm, "dt:cn0", 112)
				if(te && te["row"])
					D["ch[k - 1]_l"] = te["row"]
	else
		D["det"] = "para"
		var/list/te = GameUICrEntry(M.race, e["key"], e["n"])
		var/txt = te ? te["card"] : null
		if(txt)
			var/list/ln = S.CrWrap(txt, S.doc["cr"]["para_room"], "reg", S.CrRef(24))
			var/nl = S.doc["cr"]["rows"]["para"]
			if(ln.len > nl)
				var/list/shown = ln.Copy(1, nl + 1)
				shown[nl] = S.CrEllipsis(shown[nl], S.doc["cr"]["para_room"], "reg", S.CrRef(24))
				ln = shown
			for(var/j = 1 to ln.len)
				D["dp[j - 1]"] = ln[j]

/datum/gameui_screen/creation/proc/LookData(client/C, datum/gameui_state/S, mob/M, list/D)
	var/list/rows = LookRows(C)
	D["hints"] = "look"
	D["lk_n"] = rows.len
	D["lk[rows.len]_note"] = "[rows.len]"
	D["stage"] = 1
	D["p0"] = list("mob" = M)
	var/list/sw = S.doc["cr"]["swatch_colors"]
	for(var/i = 1 to rows.len)
		var/id = rows[i]
		var/label
		var/val
		var/col
		switch(id)
			if("sex")
				label = "Sex"
				val = M.Gender
			if("body")
				label = "Body"
				var/list/L = BodyIcons(M.race, M.Gender)
				val = "[S.cr["body_i"]] of [L ? L.len : 0]"
			if("hair")
				label = "Hair"
				val = (S.cr["hair_i"] == 1) ? "Bald" : "Style [S.cr["hair_i"] - 1]"
			if("hcol")
				label = "Hair Color"
				col = M.Hair_Color ? M.Hair_Color : sw[1]
			if("traits")
				label = "Animal Traits"
				var/list/T = S.doc["cr"]["traits"]
				val = T[S.cr["tr_i"]][1]
			if("tcol")
				label = "Trait Color"
				col = S.cr["trait_color"] ? S.cr["trait_color"] : S.doc["cr"]["trait_colors"][1]
			if("portrait")
				label = "Portrait"
				val = M.CharPortrait ? "Chosen" : "None"
		D["lk[i - 1]"] = list("n" = label, "v" = val)
		D["lk[i - 1]_n"] = 1
		if(val)
			D["lk[i - 1]_v"] = 1
		if(col)
			D["lk[i - 1]_sw"] = 1
			D["lk[i - 1]_col"] = col
	var/id = rows[clamp(S.cr["look_row"], 1, rows.len)]
	switch(id)
		if("sex")
			D["lk"] = "sex"
			D["lx_note"] = "[length(M.race.gender_options)]"
			var/list/opts = M.race.gender_options
			if(opts.len == 1)
				D["sx2"] = 1
				D["sx2_l"] = opts[1]
				D["sx2_art"] = list(FirstBody(M.race, opts[1]), null)
			else
				for(var/i = 1 to min(2, opts.len))
					D["sx[i - 1]"] = 1
					D["sx[i - 1]_l"] = opts[i]
					D["sx[i - 1]_art"] = list(FirstBody(M.race, opts[i]), null)
		if("body")
			D["lk"] = "body"
			var/list/L = BodyIcons(M.race, M.Gender)
			var/n = min(L ? L.len : 0, S.doc["cr"]["rows"]["body"])
			D["lb_rows"] = (n > 3) ? 2 : 1
			D["lb_note"] = "[n]"
			for(var/i = 1 to n)
				D["bd[i - 1]"] = 1
				D["bd[i - 1]_art"] = list(L[i], null)
		if("hair", "hcol")
			D["lk"] = "hair"
			HairData(C, S, M, D)
		if("traits", "tcol")
			D["lk"] = "traits"
		if("portrait")
			D["lk"] = "portrait"
			if(M.CharPortrait)
				D["lp_pic"] = M.CharPortrait
			else
				D["lp_none"] = 1
			D["lpb0"] = "choose"
			D["lpb0_hit"] = 1

/datum/gameui_screen/creation/proc/FirstBody(race/R, sex)
	var/list/L = BodyIcons(R, sex)
	return (L && L.len) ? L[1] : null

/datum/gameui_screen/creation/proc/HairData(client/C, datum/gameui_state/S, mob/M, list/D)
	var/list/H = S.cr["hairs"]
	var/cols = S.doc["cr"]["rows"]["hair_cols"]
	var/rows = S.doc["cr"]["rows"]["hair_rows"]
	var/total_rows = round((H.len + cols - 1) / cols)
	D["lh_note"] = "[H.len]"
	var/top = S.cr["hair_top"]
	for(var/i = 1 to cols * rows)
		var/hi = top * cols + i
		if(hi <= H.len)
			D["hr[i - 1]"] = 1
	var/list/sw = S.doc["cr"]["swatch_colors"]
	for(var/i = 1 to sw.len)
		D["hc[i - 1]"] = 1
		D["hc[i - 1]_col"] = sw[i]
	D["hr_scroll"] = Thumb(top, total_rows, rows, 440 + 6)

/datum/gameui_screen/creation/proc/StatsData(client/C, datum/gameui_state/S, mob/M, list/D)
	var/datum/statHolder/A = Archive(C, S)
	var/left = PointsLeft(C, S)
	var/pool = PointsPool(C, S)
	D["hints"] = (S.cr_mode == "redo") ? "redo" : "stats"
	D["pt_left"] = "[left]"
	D["pt_of"] = "Out of [pool]"
	var/race/R = M.race
	TitleKey(S, D, "ra_title", (length(R.classes) > 1) ? "[M.Class]" : R.name)
	var/list/rt = GameUICrRates(R)
	for(var/j = 1 to rt.len)
		D["rt[j - 1]"] = rt[j]
	D["sx2_note"] = "[pool - left] of [pool] spent"
	for(var/i = 1 to 7)
		var/datum/stat/st = A.vars[gameui_cr_stats[i]]
		var/pts = st.invested
		D["sr[i - 1]_base"] = "Base [GameUICrNum(st.base)]"
		D["sr[i - 1]_pts"] = pts ? "+[pts]" : "0"
		if(pts)
			D["sr[i - 1]_p"] = 1
		else
			D["sr[i - 1]_z"] = 1
		D["sr[i - 1]_val"] = GameUICrNum(st.base + pts * glob.progress.STAT_PER_POINT)
		D["sr[i - 1]_f"] = pts / 10

/datum/gameui_screen/creation/proc/PronounText(datum/gameui_state/S, mob/M)
	var/i = S.cr["pr_i"]
	if(!i)
		i = (M.Gender == "Male") ? 1 : ((M.Gender == "Female") ? 2 : 3)
	var/list/sub = SUBJECT_PRONOUNS
	var/list/obj = OBJECT_PRONOUNS
	return "[sub[i]] / [obj[i]]"

/datum/gameui_screen/creation/proc/NameData(client/C, datum/gameui_state/S, mob/M, list/D)
	D["hints"] = "name"
	D["stage"] = 1
	D["p0"] = list("mob" = M)
	var/nm = S.cr["name"]
	if(length(nm))
		D["nm_text"] = nm
		D["nm_has"] = 1
	else
		D["nm_empty"] = 1
	if(S.cr["pr_row"] == 3)
		D["nm_caret"] = 1
	D["nm_count"] = "[length_char(nm)] / [S.doc["cr"]["name_max"]]"
	if(S.cr["refused"])
		D["nm_refused"] = 1
	D["pr0_v"] = PronounText(S, M)
	D["pr1_v"] = S.cr["see"] ? "On" : "Off"

/datum/gameui_screen/creation/proc/OriginData(client/C, datum/gameui_state/S, mob/M, list/D)
	D["hints"] = "origin"
	D["stage"] = 1
	D["p0"] = list("mob" = M)
	var/list/SP = S.cr["spawns"]
	var/rows = S.doc["cr"]["rows"]["origin"]
	var/n = min(SP.len, rows)
	D["og_n"] = max(1, n)
	D["og_note"] = "[SP.len]"
	var/top = S.cr["og_top"]
	for(var/i = 1 to n)
		var/obj/Special/Spawn/O = SP[top + i]
		D["og[i - 1]"] = list("n" = "[O.name]")
		D["og[i - 1]_n"] = 1
	if(!SP.len)
		D["od_lines"] = 1
		return
	var/oi = clamp(S.cr["og_i"], 1, SP.len)
	var/obj/Special/Spawn/O = SP[oi]
	D["od_count"] = "[oi < 10 ? "0" : ""][oi] / [SP.len < 10 ? "0" : ""][SP.len]"
	D["od_name"] = "[O.name]"
	var/list/ln = S.CrWrap(O.desc ? "[O.desc]" : "", S.doc["cr"]["origin_room"], "reg", S.CrRef(24))
	var/nl = S.doc["cr"]["rows"]["origin_lines"]
	if(ln.len > nl)
		var/list/shown = ln.Copy(1, nl + 1)
		shown[nl] = S.CrEllipsis(shown[nl], S.doc["cr"]["origin_room"], "reg", S.CrRef(24))
		ln = shown
	D["od_lines"] = max(1, ln.len)
	D["od_shift"] = max(1, ln.len) - 1
	for(var/j = 1 to ln.len)
		D["od_l[j - 1]"] = ln[j]
	var/list/ef = list(O.EconomyChange, O.LearningChange, O.IntelligenceChange, O.ImaginationChange)
	for(var/j = 1 to ef.len)
		D["od_e[j - 1]"] = "[GameUICrNum(isnum(ef[j]) ? ef[j] : 1)]x"

/datum/gameui_screen/creation/proc/ConfirmData(client/C, datum/gameui_state/S, mob/M, list/D)
	D["hints"] = "confirm"
	var/nm = S.cr["name"]
	var/obj/Special/Spawn/O = ChosenSpawn(S)
	var/origin = O ? "[O.name]" : ""
	D["cf_name"] = nm
	D["cf_sub"] = origin ? "[M.race.name] of [origin]" : "[M.race.name]"
	D["p0"] = list("mob" = M)
	D["cb0"] = "back"
	D["cb1"] = "begin"
	D["cb0_hit"] = 1
	D["cb1_hit"] = 1
	D["cp0"] = M.race.name
	D["cp1"] = origin ? origin : "None"
	D["cp2"] = PronounText(S, M)
	var/datum/statHolder/A = Archive(C, S)
	for(var/i = 1 to 7)
		var/datum/stat/st = A.vars[gameui_cr_stats[i]]
		var/v = st.base + st.invested * glob.progress.STAT_PER_POINT
		D["cs[i - 1]"] = GameUICrNum(v)
		D["cs[i - 1]_f"] = min(1, v / 3.5)

/datum/gameui_screen/creation/proc/ChosenSpawn(datum/gameui_state/S)
	var/list/SP = S.cr["spawns"]
	if(!SP || !SP.len)
		return null
	return SP[clamp(S.cr["og_i"], 1, SP.len)]

/datum/gameui_screen/creation/proc/FitRoom(client/C, room)
	return IsWilder(C) ? 100000 : room

/datum/gameui_screen/creation/proc/FitName(client/C, datum/gameui_state/S, t, id, room)
	if(IsWilder(C))
		return t
	return S.CrFit(t, id, room)

/datum/gameui_screen/creation/proc/WrapRow(client/C, datum/gameui_state/S, t, room)
	if(IsWilder(C))
		return null
	t = "[t]"
	var/px = S.CrRef(18)
	if(S.CrTextW(t, "reg", px) <= room * S.geo["ss"])
		return null
	var/list/ln = S.CrWrap(t, room, "reg", px)
	if(ln.len < 2)
		return null
	var/second = jointext(ln.Copy(2), " ")
	if(S.CrTextW(second, "reg", px) > room * S.geo["ss"])
		second = S.CrEllipsis(second, room, "reg", px)
	var/first = ln[1]
	if(S.CrTextW(first, "reg", px) > room * S.geo["ss"])
		first = S.CrEllipsis(first, room, "reg", px)
	return list(first, second)
