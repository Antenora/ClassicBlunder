/datum/gameui_screen/creation/proc/MoveKey(client/C, datum/gameui_state/S, k)
	if(copytext(k, 1, 3) != "K_")
		return k
	var/key = copytext(k, 3)
	var/list/mv = S.cr["move"]
	if(!mv)
		mv = list()
		for(var/id in list("north", "south", "east", "west"))
			for(var/slot = 1 to 2)
				var/b = C.mob.KeybindKey(id, slot)
				if(b && !mv[lowertext(b)])
					mv[lowertext(b)] = (id == "north") ? "UP" : ((id == "south") ? "DOWN" : ((id == "east") ? "RIGHT" : "LEFT"))
		S.cr["move"] = mv
	if(mv[lowertext(key)])
		return mv[lowertext(key)]
	switch(key)
		if("Q")
			return "PAGE_PREV"
		if("E")
			return "PAGE_NEXT"
		if("I")
			return "INFO"
		if("SPACE")
			return "RETURN"
		if("BACK")
			return "ESCAPE"
	return "NONE"

/datum/gameui_screen/creation/Key(client/C, datum/gameui_state/S, k)
	if(S.cr_busy || S.cr["sendoff"])
		return 1
	if(k == "K_SHIFT")
		return 1
	var/step = StepName(S)
	if(step == "name" && S.cr["pr_row"] == 3 && copytext(k, 1, 3) == "K_" && Type(C, S, copytext(k, 3)))
		return 1
	k = MoveKey(C, S, k)
	if(k == "TAB")
		if(S.cr_mode != "redo" && step != "confirm")
			Next(C, S)
		return 1
	if(k == "INFO")
		var/list/tg = InfoTarget(S)
		if(tg)
			CardFor(C, S, tg[1], tg[2])
		return 1
	if(k == "NONE")
		return 1
	switch(step)
		if("race")
			RaceKey(C, S, k)
		if("look")
			LookKey(C, S, k)
		if("stats")
			StatsKey(C, S, k)
		if("name")
			NameKey(C, S, k)
		if("origin")
			OriginKey(C, S, k)
		if("confirm")
			ConfirmKey(C, S, k)
	return 1

/datum/gameui_screen/creation/proc/Refresh(client/C, datum/gameui_state/S, list/refresh, list/kinds)
	if(!kinds)
		kinds = list("pg" = list("xout", "xin", "xin"), "det" = list("xout", "xin", "xin"), "hints" = list("hout", "hin", "hin"),
			"steps" = list("xout", "xin", "xin"), "title" = list("xout", "xin", "xin"))
	S.Transit(LiveData(C), kinds, refresh)
	ListAlphas(S)

/datum/gameui_screen/creation/proc/GoStep(client/C, datum/gameui_state/S, n, dir)
	n = clamp(n, 1, 6)
	if(n == S.cr_step)
		return
	S.cr_step = n
	S.cr_reached = max(S.cr_reached, min(n, 5))
	switch(StepName(S))
		if("race")
			S.cr_zone = (S.cr_tab == "rc") ? "racials" : "list"
		if("look")
			S.cr_zone = "list"
		if("stats")
			S.cr_zone = "rows"
		if("name")
			S.cr["pr_row"] = 3
			S.cr_zone = "name"
		if("origin")
			S.cr_zone = "list"
		if("confirm")
			S.cr["cb_i"] = 2
			S.cr_zone = "btn"
	SyncLists(C, S)
	var/list/k = (dir >= 0) ? list("nout", "nin", "nin") : list("bout", "bin", "bin")
	var/list/kinds = list("pg" = k, "det" = k, "fig" = k, "steps" = list("xout", "xin", "xin"), "hints" = list("hout", "hin", "hin"),
		"title" = list("xout", "xin", "xin"))
	S.Transit(LiveData(C), kinds, null)
	ShowFocus(C, S)
	ListAlphas(S)
	S.Log("cr step [n] dir [dir]")

/datum/gameui_screen/creation/proc/ShowFocus(client/C, datum/gameui_state/S)
	for(var/lid in list("rl_f", "rc_f", "lk_f", "tr_f", "pr_f", "og_f", "cb_f", "lpb_f"))
		S.FocusOff(lid)
	switch(StepName(S))
		if("race")
			S.FocusOn("rl_f", S.sel["rl"])
			if(S.cr_zone == "racials")
				S.FocusOn("rc_f", S.sel["rc"])
		if("look")
			if(S.cr_zone == "list")
				S.FocusOn("lk_f", S.sel["lk"])
			else if(LookId(C, S) == "traits")
				S.FocusOn("tr_f", S.cr["tr_i"] - 1)
			else if(LookId(C, S) == "portrait")
				S.FocusOn("lpb_f", 0)
		if("name")
			S.FocusOn("pr_f", S.cr["pr_row"] - 1)
		if("origin")
			S.FocusOn("og_f", S.sel["og"])
		if("confirm")
			S.FocusOn("cb_f", S.cr["cb_i"] - 1)

/datum/gameui_screen/creation/proc/Next(client/C, datum/gameui_state/S)
	switch(StepName(S))
		if("stats")
			if(PointsLeft(C, S) > 0)
				DenyPoints(C, S)
				return
			if(S.cr_mode == "redo")
				FinishRedo(C, S)
				return
		if("name")
			if(!NameOk(C, S))
				return
		if("confirm")
			Begin(C, S)
			return
	GoStep(C, S, S.cr_step + 1, 1)

/datum/gameui_screen/creation/proc/Back(client/C, datum/gameui_state/S)
	if(S.cr_mode == "redo")
		CancelRedo(C, S)
		return
	if(S.cr_step == 1)
		ToTitle(C, S)
		return
	GoStep(C, S, S.cr_step - 1, -1)

/datum/gameui_screen/creation/proc/DenyPoints(client/C, datum/gameui_state/S)
	var/list/pl = list()
	for(var/id in list("pt:left", "pt:of", "pt:static", "pt:win"))
		pl += S.PiecesOf(id)
	S.Shake(pl, list(7, -4, 2), 0.45)

/datum/gameui_screen/creation/proc/RaceKey(client/C, datum/gameui_state/S, k)
	switch(k)
		if("ESCAPE")
			Back(C, S)
		if("RETURN")
			Next(C, S)
		if("PAGE_PREV", "PAGE_NEXT")
			SetTab(C, S, (S.cr_tab == "ov") ? "rc" : "ov")
		if("UP", "DOWN")
			var/d = (k == "UP") ? -1 : 1
			if(S.cr_tab == "rc")
				PickRacial(C, S, S.cr["rc_pick"] + d)
			else
				PickRace(C, S, S.cr["race_i"] + d)
		if("LEFT", "RIGHT")
			if(S.cr_tab == "ov")
				ShiftClass(C, S, (k == "LEFT") ? -1 : 1)

/datum/gameui_screen/creation/proc/SetTab(client/C, datum/gameui_state/S, t)
	if(S.cr_tab == t)
		return
	S.cr_tab = t
	S.cr_zone = (t == "rc") ? "racials" : "list"
	SyncLists(C, S)
	Refresh(C, S, null)
	ShowFocus(C, S)

/datum/gameui_screen/creation/proc/PickRace(client/C, datum/gameui_state/S, i)
	var/list/RL = S.cr["races"]
	var/rows = S.doc["cr"]["rows"]["race"]
	i = clamp(i, 1, RL.len)
	if(i == S.cr["race_i"])
		return
	var/top = GameUINum(S.cr["rl_top"], 0)
	if(i - 1 < top)
		top = i - 1
	if(i - 1 > top + rows - 1)
		top = i - rows
	S.cr["rl_top"] = top
	SetRace(C, S, i)
	S.SelectNow("rl", i - 1 - top)
	if(S.cr_zone == "list")
		S.FocusOn("rl_f", i - 1 - top)
	Refresh(C, S, list("pg", "det"))
	RefreshFigure(C, S)

/datum/gameui_screen/creation/proc/ShiftClass(client/C, datum/gameui_state/S, d)
	var/word = ClassWord(C)
	if(!word)
		return
	var/list/cls = ClassNames(C)
	if(word == "Core")
		S.cr["core_i"] = GameUIMod(S.cr["core_i"] - 1 + d, cls.len) + 1
	else
		S.cr["class_i"] = GameUIMod(S.cr["class_i"] - 1 + d, cls.len) + 1
		ApplyClass(C, S)
	Refresh(C, S, list("pg"))

/datum/gameui_screen/creation/proc/PickRacial(client/C, datum/gameui_state/S, e)
	var/list/RC = S.cr["racials"]
	if(!RC.len)
		return
	e = clamp(e, 1, RC.len)
	if(e == S.cr["rc_pick"])
		return
	var/rows = S.doc["cr"]["rows"]["racials"]
	var/top = S.cr["rc_top"]
	if(e - 1 < top)
		top = e - 1
	if(e - 1 > top + rows - 1)
		top = e - rows
	var/scrolled = (top != S.cr["rc_top"])
	S.cr["rc_pick"] = e
	S.cr["rc_top"] = top
	var/slot = e - 1 - top
	if(scrolled)
		S.sel["rc"] = slot
		S.vis["rc"] = slot
		for(var/atom/movable/gameui_piece/P in S.pieces)
			if(P.lid == "rc" && P.shown == 1 && (P.role == "idle" || P.role == "sel"))
				animate(P)
				P.transform = null
				P.color = null
				P.alpha = S.RestAlpha(P)
	else
		S.SelectNow("rc", slot)
	S.FocusOn("rc_f", slot)
	Refresh(C, S, list("det"), list("det" = list("sout", "sin", "sin")))

/datum/gameui_screen/creation/proc/LookId(client/C, datum/gameui_state/S)
	var/list/rows = LookRows(C)
	return rows[clamp(S.cr["look_row"], 1, rows.len)]

/datum/gameui_screen/creation/proc/LookKey(client/C, datum/gameui_state/S, k)
	var/id = LookId(C, S)
	if(S.cr_zone == "list")
		switch(k)
			if("ESCAPE")
				Back(C, S)
			if("UP", "DOWN")
				var/list/rows = LookRows(C)
				var/r = clamp(S.cr["look_row"] + ((k == "UP") ? -1 : 1), 1, rows.len)
				if(r != S.cr["look_row"])
					var/was = LookId(C, S)
					S.cr["look_row"] = r
					S.SelectNow("lk", r - 1)
					S.FocusOn("lk_f", r - 1)
					var/now = LookId(C, S)
					SyncLists(C, S)
					if(was != now && !((was in list("hair", "hcol")) && (now in list("hair", "hcol"))) && !((was in list("traits", "tcol")) && (now in list("traits", "tcol"))))
						Refresh(C, S, null, list("det" = list("xout", "xin", "xin"), "pg" = list("xout", "xin", "xin")))
					else
						Refresh(C, S, list())
					ShowFocus(C, S)
					HairHeads(C, S)
			if("RETURN", "RIGHT")
				switch(id)
					if("hcol")
						PickColor(C, S, "hair")
					if("tcol")
						PickColor(C, S, "trait")
					if("portrait")
						PickPortrait(C, S)
					else
						S.cr_zone = "det"
						ShowFocus(C, S)
		return
	switch(k)
		if("ESCAPE", "RETURN")
			S.cr_zone = "list"
			ShowFocus(C, S)
			return
	switch(id)
		if("sex")
			if(k == "LEFT" || k == "RIGHT" || k == "UP" || k == "DOWN")
				var/list/opts = C.mob.race.gender_options
				var/i = opts.Find(C.mob.Gender)
				var/d = (k == "LEFT" || k == "UP") ? -1 : 1
				var/j = clamp(i + d, 1, opts.len)
				if(j != i)
					C.mob.Gender = opts[j]
					S.cr["body_i"] = 1
					S.cr["pr_i"] = 0
					ApplyBody(C, S)
					LookChanged(C, S)
		if("body")
			var/list/L = BodyIcons(C.mob.race, C.mob.Gender)
			var/n = min(L ? L.len : 0, S.doc["cr"]["rows"]["body"])
			var/b = S.cr["body_i"]
			switch(k)
				if("LEFT")
					b--
				if("RIGHT")
					b++
				if("UP")
					b -= 3
				if("DOWN")
					b += 3
			b = clamp(b, 1, n)
			if(b != S.cr["body_i"])
				S.cr["body_i"] = b
				ApplyBody(C, S)
				LookChanged(C, S)
		if("hair", "hcol")
			var/list/H = S.cr["hairs"]
			var/h = S.cr["hair_i"]
			switch(k)
				if("LEFT")
					h--
				if("RIGHT")
					h++
				if("UP")
					h -= 5
				if("DOWN")
					h += 5
			h = clamp(h, 1, H.len)
			if(h != S.cr["hair_i"])
				SetHair(C, S, h)
		if("traits", "tcol")
			if(k == "UP" || k == "DOWN")
				var/t = clamp(S.cr["tr_i"] + ((k == "UP") ? -1 : 1), 1, length(S.doc["cr"]["traits"]))
				if(t != S.cr["tr_i"])
					S.cr["tr_i"] = t
					S.SelectNow("tr", t - 1)
					S.FocusOn("tr_f", t - 1)
					Refresh(C, S, list())
		if("portrait")
			if(k == "RETURN")
				PickPortrait(C, S)

/datum/gameui_screen/creation/proc/SetHair(client/C, datum/gameui_state/S, h)
	var/cols = S.doc["cr"]["rows"]["hair_cols"]
	var/rows = S.doc["cr"]["rows"]["hair_rows"]
	var/row = round((h - 1) / cols)
	var/top = S.cr["hair_top"]
	if(row < top)
		top = row
	if(row > top + rows - 1)
		top = row - rows + 1
	S.cr["hair_top"] = top
	ApplyHair(C, S, h)
	SyncLists(C, S)
	LookChanged(C, S)

/datum/gameui_screen/creation/proc/LookChanged(client/C, datum/gameui_state/S)
	SyncLists(C, S)
	Refresh(C, S, list())
	RefreshFigure(C, S)
	HairHeads(C, S)
	ShowFocus(C, S)

/datum/gameui_screen/creation/proc/RefreshFigure(client/C, datum/gameui_state/S)
	for(var/id in list("stg:fig", "cfs:fig"))
		for(var/atom/movable/gameui_piece/P in S.PiecesOf(id))
			if(!P.hidden)
				S.SetFigure(P)
	PulseLight(S)

/datum/gameui_screen/creation/proc/PulseLight(datum/gameui_state/S)
	for(var/atom/movable/gameui_piece/P in S.PiecesOf("stg:light"))
		if(P.shown != 1)
			continue
		animate(P, color = list(1.35, 0, 0, 0, 1.35, 0, 0, 0, 1.35), time = 0.8, easing = QUAD_EASING | EASE_OUT)
		animate(color = null, time = 1.6, easing = QUAD_EASING | EASE_OUT)

/datum/gameui_screen/creation/proc/PickColor(client/C, datum/gameui_state/S, which)
	set waitfor = 0
	S.cr_busy = 1
	S.KeysToGame()
	var/c = Ask(C.mob, "Choose color", "", null, "color", null, 1)
	if(!C || !S.open)
		return
	S.KeysToMenu()
	S.cr_busy = 0
	if(!c)
		return
	if(which == "hair")
		C.mob.Hair_Color = c
		C.mob.Hairz("Add")
	else
		S.cr["trait_color"] = c
	LookChanged(C, S)

/datum/gameui_screen/creation/proc/PickPortrait(client/C, datum/gameui_state/S)
	set waitfor = 0
	S.cr_busy = 1
	S.KeysToGame()
	var/had = C.mob.CharPortrait
	C.mob.ChoosePortrait()
	var/until = world.time + 600
	while(C && S.open && C.mob.CharPortrait == had && world.time < until && C.inactivity < 600)
		sleep(2)
	if(!C || !S.open)
		return
	S.KeysToMenu()
	S.cr_busy = 0
	LookChanged(C, S)

/datum/gameui_screen/creation/proc/StatsKey(client/C, datum/gameui_state/S, k)
	switch(k)
		if("ESCAPE")
			Back(C, S)
		if("RETURN")
			Next(C, S)
		if("UP", "DOWN")
			var/r = clamp(S.cr["stat_row"] + ((k == "UP") ? -1 : 1), 1, 7)
			if(r != S.cr["stat_row"])
				S.cr["stat_row"] = r
				S.SelectNow("sr", r - 1)
				S.FocusOn("sr", r - 1)
		if("LEFT", "RIGHT")
			Spend(C, S, S.cr["stat_row"], (k == "RIGHT") ? 1 : -1)

/datum/gameui_screen/creation/proc/Spend(client/C, datum/gameui_state/S, r, d)
	var/datum/statHolder/A = Archive(C, S)
	var/stat = gameui_cr_stats[r]
	var/left = PointsLeft(C, S)
	var/pool = PointsPool(C, S)
	if(d > 0 && left <= 0)
		ShakeArrow(S, r, "hr")
		return
	if(d < 0 && left >= pool)
		ShakeArrow(S, r, "hl")
		return
	if(!A.adjust((d > 0) ? "+" : "-", stat))
		ShakeArrow(S, r, (d > 0) ? "hr" : "hl")
		return
	if(S.cr_mode == "redo")
		S.cr["left"] = left - d
	else
		C.mob.Points = left - d
		C.mob.setAllStats()
	Refresh(C, S, list())

/datum/gameui_screen/creation/proc/ShakeArrow(datum/gameui_state/S, r, which)
	var/list/pl = list()
	for(var/id in list("sr:r[r - 1]_s", "sr:v[r - 1]_s"))
		pl += S.PiecesOf(id)
	S.Shake(pl, list(4, -4, 4, 0), 0.4)

/datum/gameui_screen/creation/proc/NameKey(client/C, datum/gameui_state/S, k)
	switch(k)
		if("ESCAPE")
			Back(C, S)
		if("UP", "DOWN")
			var/list/order = list(3, 1, 2)
			var/i = order.Find(S.cr["pr_row"])
			i = clamp(i + ((k == "UP") ? -1 : 1), 1, 3)
			S.cr["pr_row"] = order[i]
			SyncLists(C, S)
			Refresh(C, S, list())
			ShowFocus(C, S)
		if("LEFT", "RIGHT", "RETURN")
			if(S.cr["pr_row"] == 3)
				if(k == "RETURN")
					Next(C, S)
				return
			if(S.cr["pr_row"] == 1)
				var/n = length(SUBJECT_PRONOUNS)
				var/i = S.cr["pr_i"]
				if(!i)
					i = (C.mob.Gender == "Male") ? 1 : ((C.mob.Gender == "Female") ? 2 : 3)
				S.cr["pr_i"] = GameUIMod(i - 1 + ((k == "LEFT") ? -1 : 1), n) + 1
			else
				S.cr["see"] = !S.cr["see"]
			Refresh(C, S, list())

/datum/gameui_screen/creation/proc/Type(client/C, datum/gameui_state/S, key)
	var/nm = S.cr["name"]
	var/mx = S.doc["cr"]["name_max"]
	var/up = S.held["shift"] ? 1 : 0
	var/ch
	if(length(key) == 1)
		var/a = text2ascii(key)
		if(a >= 65 && a <= 90)
			ch = up ? key : lowertext(key)
		else if(a >= 48 && a <= 57)
			ch = key
		else if(key == "-")
			ch = up ? "_" : "-"
		else if(key == "'")
			ch = "'"
	switch(key)
		if("SPACE")
			if(length(nm) && copytext(nm, length(nm)) != " ")
				ch = " "
			else
				return 1
		if("BACK")
			if(length(nm))
				S.cr["name"] = copytext(nm, 1, length(nm))
				S.cr["refused"] = 0
				Refresh(C, S, list())
			return 1
		if("MINUS")
			ch = up ? "_" : "-"
		if("APOS")
			ch = "'"
		if("DOT")
			ch = "."
	if(!ch)
		return 0
	if(length_char(nm) >= mx)
		ShakePill(S)
		return 1
	S.cr["name"] = nm + ch
	S.cr["refused"] = 0
	Refresh(C, S, list())
	return 1

/datum/gameui_screen/creation/proc/ShakePill(datum/gameui_state/S)
	var/list/pl = list()
	for(var/id in list("nm:pill", "nm:text", "nm:caret", "nm:ph"))
		pl += S.PiecesOf(id)
	S.Shake(pl, list(6, -6, 6, 0), 0.45)

/datum/gameui_screen/creation/proc/NameOk(client/C, datum/gameui_state/S)
	var/nm = trimtext(S.cr["name"])
	S.cr["name"] = nm
	if(!length(nm) || sanatizeName(nm) || findtext(nm, "\n"))
		S.cr["refused"] = 1
		Refresh(C, S, list())
		ShakePill(S)
		return 0
	return 1

/datum/gameui_screen/creation/proc/OriginKey(client/C, datum/gameui_state/S, k)
	switch(k)
		if("ESCAPE")
			Back(C, S)
		if("RETURN")
			Next(C, S)
		if("UP", "DOWN")
			PickOrigin(C, S, S.cr["og_i"] + ((k == "UP") ? -1 : 1))

/datum/gameui_screen/creation/proc/PickOrigin(client/C, datum/gameui_state/S, i)
	var/list/SP = S.cr["spawns"]
	if(!SP.len)
		return
	i = clamp(i, 1, SP.len)
	if(i == S.cr["og_i"])
		return
	var/rows = S.doc["cr"]["rows"]["origin"]
	var/top = S.cr["og_top"]
	if(i - 1 < top)
		top = i - 1
	if(i - 1 > top + rows - 1)
		top = i - rows
	S.cr["og_top"] = top
	S.cr["og_i"] = i
	S.SelectNow("og", i - 1 - top)
	S.FocusOn("og_f", i - 1 - top)
	Refresh(C, S, list("det"), list("det" = list("sout", "sin", "sin")))

/datum/gameui_screen/creation/proc/ConfirmKey(client/C, datum/gameui_state/S, k)
	switch(k)
		if("ESCAPE")
			Back(C, S)
		if("LEFT", "RIGHT", "UP", "DOWN")
			S.cr["cb_i"] = (k == "LEFT" || k == "UP") ? 1 : 2
			S.SelectNow("cb", S.cr["cb_i"] - 1)
			S.FocusOn("cb_f", S.cr["cb_i"] - 1)
		if("RETURN")
			if(S.cr["cb_i"] == 1)
				Back(C, S)
			else
				Begin(C, S)

/datum/gameui_screen/creation/Mouse(client/C, datum/gameui_state/S, atom/movable/gameui_piece/P, act)
	if(S.cr_busy || S.cr["sendoff"])
		return 1
	var/lid = P.lid
	var/row = P.row
	if(act == "hover")
		switch(lid)
			if("rl_f")
				if(S.cr_step == 1 && S.cr_tab == "ov")
					S.FocusOn("rl_f", row)
			if("rc_f")
				S.FocusOn("rc_f", row)
			if("lk_f")
				S.FocusOn("lk_f", row)
			if("tr_f")
				S.FocusOn("tr_f", row)
			if("og_f")
				S.FocusOn("og_f", row)
			if("cb_f")
				S.cr["cb_i"] = row + 1
				S.SelectNow("cb", row)
				S.FocusOn("cb_f", row)
			if("sr")
				if(S.cr["stat_row"] != row + 1)
					S.cr["stat_row"] = row + 1
					S.SelectNow("sr", row)
					S.FocusOn("sr", row)
			if("pr_f")
				if(S.cr["pr_row"] != row + 1)
					S.cr["pr_row"] = row + 1
					SyncLists(C, S)
					Refresh(C, S, list())
					ShowFocus(C, S)
		return 1
	if(act != "click")
		return 1
	switch(lid)
		if("steps")
			if(row + 1 <= S.cr_reached || S.cr_step == 6)
				if(row + 1 > S.cr_step && S.cr_step == 3 && PointsLeft(C, S) > 0)
					DenyPoints(C, S)
				else
					GoStep(C, S, row + 1, (row + 1 > S.cr_step) ? 1 : -1)
		if("tabs")
			SetTab(C, S, row ? "rc" : "ov")
		if("rl_f")
			if(S.cr_tab == "ov")
				S.cr_zone = "list"
				PickRace(C, S, GameUINum(S.cr["rl_top"], 0) + row + 1)
		if("cwa")
			ShiftClass(C, S, row ? 1 : -1)
		if("rc_f")
			PickRacial(C, S, S.cr["rc_top"] + row + 1)
		if("lk_f")
			if(S.cr["look_row"] != row + 1)
				S.cr["look_row"] = row + 1
				S.SelectNow("lk", row)
				Refresh(C, S, null, list("det" = list("xout", "xin", "xin"), "pg" = list("xout", "xin", "xin")))
			S.cr_zone = "list"
			LookKey(C, S, "RETURN")
		if("sx")
			var/list/opts = C.mob.race.gender_options
			var/sx = (row == 2) ? 1 : row + 1
			if(sx <= opts.len && opts[sx] != C.mob.Gender)
				C.mob.Gender = opts[sx]
				S.cr["body_i"] = 1
				S.cr["pr_i"] = 0
				ApplyBody(C, S)
				LookChanged(C, S)
		if("bd")
			if(S.cr["body_i"] != row + 1)
				S.cr["body_i"] = row + 1
				ApplyBody(C, S)
				LookChanged(C, S)
		if("hr")
			var/h = S.cr["hair_top"] * S.doc["cr"]["rows"]["hair_cols"] + row + 1
			if(h != S.cr["hair_i"])
				SetHair(C, S, h)
		if("hc")
			C.mob.Hair_Color = S.doc["cr"]["swatch_colors"][row + 1]
			C.mob.Hairz("Add")
			LookChanged(C, S)
		if("tr_f")
			S.cr["tr_i"] = row + 1
			S.SelectNow("tr", row)
			Refresh(C, S, list())
		if("lpb_f")
			PickPortrait(C, S)
		if("srl", "srr")
			S.cr["stat_row"] = row + 1
			S.SelectNow("sr", row)
			S.FocusOn("sr", row)
			Spend(C, S, row + 1, (lid == "srr") ? 1 : -1)
		if("pr_f")
			if(row == 2)
				return 1
			NameKey(C, S, "RIGHT")
		if("og_f")
			PickOrigin(C, S, S.cr["og_top"] + row + 1)
		if("cb_f")
			ConfirmKey(C, S, "RETURN")
	return 1

/atom/movable/gameui_piece/MouseWheel(delta_x, delta_y, location, control, params)
	if(st && st.open && st.screen && st.screen.id == "creation")
		var/datum/gameui_screen/creation/CS = st.screen
		CS.Wheel(st.C, st, src, (delta_y > 0) ? -1 : 1)
		return
	..()

/datum/gameui_screen/creation/proc/Wheel(client/C, datum/gameui_state/S, atom/movable/gameui_piece/P, d)
	switch(StepName(S))
		if("race")
			if(S.cr_tab == "rc")
				PickRacial(C, S, S.cr["rc_pick"] + d)
			else
				PickRace(C, S, S.cr["race_i"] + d)
		if("look")
			if(LookId(C, S) in list("hair", "hcol"))
				SetHair(C, S, clamp(S.cr["hair_i"] + d * 5, 1, length(S.cr["hairs"])))
		if("origin")
			PickOrigin(C, S, S.cr["og_i"] + d)
