/datum/gameui_state/var/tt_sel = 0
/datum/gameui_state/var/tt_mode = "title"
/datum/gameui_state/var/tt_save = 0
/datum/gameui_state/var/list/tt_card
/datum/gameui_state/var/tt_intro = 0
/datum/gameui_state/var/tt_ready = 0
/datum/gameui_state/var/tt_busy = 0
/datum/gameui_state/var/tt_key
/datum/gameui_state/var/list/tt_lay
/datum/gameui_state/var/obj/tt_fig
/datum/gameui_state/var/tt_token = 0
/datum/gameui_state/var/tt_was_loading = -1

/client/proc/GameUITitleOpen()
	var/datum/gameui_state/S = GameUI()
	if(S.open)
		S.Close(1)
		S.CrDropAll()
	S.tt_mode = "title"
	S.tt_busy = 0
	S.tt_ready = 0
	S.tt_save = fexists(CharacterSavePath(ckey)) ? 1 : 0
	S.tt_sel = S.tt_save ? 1 : 0
	S.tt_card = null
	S.tt_fig = null
	S.tt_was_loading = -1
	S.ReadGeometry()
	S.Open("title")

/datum/gameui_screen/title
	id = "title"

/datum/gameui_screen/title/proc/Loading()
	return WorldLoading ? 1 : 0

/datum/gameui_screen/title/LiveData(client/C)
	var/list/D = list()
	var/datum/gameui_state/S = C.gameui
	if(!S)
		return D
	var/loading = Loading()
	if(S.tt_ready && S.tt_mode == "title")
		D["hints"] = loading ? "" : "sel"
		D["loading"] = loading ? 1 : ""
	if(S.tt_mode == "card" && S.tt_card)
		var/list/K = S.tt_card
		D["hints"] = "card"
		D["card"] = 1
		D["card_last"] = K["last"]
		D["card_name"] = K["name"]
		D["card_race"] = K["race"]
		D["card_saga"] = K["saga"]
		D["card_pot"] = K["pot"]
		D["card0"] = "back"
		D["card1"] = "cont"
		D["card0_hit"] = 1
		D["card1_hit"] = 1
		if(S.tt_fig)
			D["card_fig"] = 1
			D["p0"] = list("mob" = S.tt_fig)
	return D

/datum/gameui_screen/title/Prepare(client/C, datum/gameui_state/S)
	S.sel["card"] = 1
	S.vis["card"] = 1
	S.sel["card_f"] = -1
	S.vis["card_f"] = -1

/datum/gameui_screen/title/Opened(client/C, datum/gameui_state/S)
	S.tt_token++
	TitleLayout(C, S, 1)
	Intro(C, S)
	spawn(10)
		HideWeb(C, S)

/datum/gameui_screen/title/Closed(client/C, datum/gameui_state/S)
	S.tt_token++
	for(var/id in S.cr_own)
		if(findtext(id, "tt_") == 1)
			S.CrFade(S.cr_own[id], 0, 1.2)
	var/tok = S.tt_token
	spawn(14)
		if(S && S.tt_token == tok && !S.open)
			S.CrDropAll("tt_")

/datum/gameui_screen/title/AfterLive(client/C, datum/gameui_state/S, changed)
	var/list/frames = S.doc["title"]["frames"][S.geo["set"]]
	var/key = "ttspin:[S.geo["set"]]"
	if(!gameui_built[key])
		var/icon/A = new
		for(var/i = 1 to frames.len)
			A.Insert(icon(GameUIArt(frames[i])), "", SOUTH, i, 0, S.doc["title"]["timing"]["load_step"])
		gameui_built[key] = fcopy_rsc(A)
	for(var/atom/movable/gameui_piece/P in S.PiecesOf("t:load"))
		P.icon = gameui_built[key]
	var/loading = Loading()
	if(S.tt_ready && S.tt_was_loading != loading)
		S.tt_was_loading = loading
		OptionStates(C, S, 1)
	if(S.open && S.geo && S.tt_lay && S.tt_lay["key"] != S.geo_key)
		TitleLayout(C, S, 0)
	if(loading && !LoadSessionOf(C))
		LoadBegin(C, "boot")

/datum/gameui_screen/title/proc/TitleSet(datum/gameui_state/S)
	return (abs(S.geo["s"] - 4 / 3) < 1e-6) ? "1440" : "1080"

/datum/gameui_screen/title/proc/TitleLayout(client/C, datum/gameui_state/S, fresh)
	var/list/T = S.doc["title"]
	var/W = S.geo["W"]
	var/H = S.geo["H"]
	var/side = T["side"]
	var/top = 0
	var/oy
	if(H >= side)
		oy = round((H - side) / 2)
	else
		top = (H >= 1080) ? side - H : T["butterfly_top"] - H
		oy = -top
	var/ox = round((W - side) / 2)
	var/tset = TitleSet(S)
	var/list/O = T["opts"][tset]
	var/lname = (tset == "1080" && H < 1080) ? "short" : "tall"
	var/list/lay = O["lay"][lname]
	S.tt_lay = list("key" = S.geo_key, "ox" = ox, "oy" = oy, "top" = top, "set" = tset, "lname" = lname)
	var/atom/movable/gameui_piece/B = S.CrPiece("tt_black")
	S.CrSolid(B, "#000000", 255, 0, 0, W, H)
	B.layer = 1
	B.mouse_opacity = 2
	if(fresh)
		B.alpha = 255
	var/n = 0
	for(var/list/sl in T["slices"])
		n++
		var/atom/movable/gameui_piece/A = S.CrPiece("tt_art[n]")
		A.icon = GameUIArt(sl[1])
		A.layer = 2
		S.CrPlace(A, ox + sl[2], oy + sl[3], sl[4], sl[5])
		if(fresh)
			A.alpha = 0
			A.transform = S.CrXf(A, 0, top)
		else if(S.tt_intro <= 0)
			animate(A)
			A.transform = S.CrXf(A)
	var/ss = (tset == "1440") ? 4 / 3 : 1
	var/list/opts = lay["opts"]
	for(var/i = 1 to opts.len)
		var/list/op = opts[i]
		var/list/bsz = GameUIArtSize(O["bar"])
		var/bl = GameUIRoundHalfEven(ox + side / 2 - O["bw2"] * ss)
		var/bt = (ss == 1) ? (oy + lay["row"] + (i - 1) * lay["pitch"] - O["bar_dy"]) : GameUIRoundHalfEven(oy + lay["row"] + ((i - 1) * lay["pitch"] - O["bar_dy"]) * ss)
		var/atom/movable/gameui_piece/bar = S.CrPiece("tt_bar[i]")
		bar.layer = 3
		bar.icon = GameUIArt(O["bar"])
		S.CrPlace(bar, bl, bt, bsz[1], bsz[2])
		bar.mouse_opacity = 2
		bar.role = "tt_opt"
		bar.row = i - 1
		for(var/st in list("idle", "sel", "off"))
			var/list/tx = op["text"][st]
			var/list/tsz = GameUIArtSize(tx[1])
			var/atom/movable/gameui_piece/W2 = S.CrPiece("tt_t[i]_[st]")
			W2.layer = 4
			W2.icon = GameUIArt(tx[1])
			S.CrPlace(W2, ox + tx[2], oy + tx[3], tsz[1], tsz[2])
		var/atom/movable/gameui_piece/hit = S.CrPiece("tt_hit[i]")
		hit.layer = 5
		var/hw = round(bsz[1] * 0.92)
		hit.icon = GameUIBlankIcon(hw, bsz[2])
		S.CrPlace(hit, round(ox + side / 2 - hw / 2), bt, hw, bsz[2])
		hit.mouse_opacity = 2
		hit.role = "tt_opt"
		hit.row = i - 1
		hit.alpha = 0
	if(!fresh)
		OptionStates(C, S, 0)

/datum/gameui_screen/title/proc/OptionAlpha(datum/gameui_state/S, i, st)
	if(!S.tt_ready)
		return 0
	var/loading = Loading()
	var/off = loading || (i == 2 && !S.tt_save)
	var/on = !off && (S.tt_sel == i - 1)
	switch(st)
		if("bar")
			return on ? 255 : 0
		if("sel")
			return on ? 255 : 0
		if("idle")
			return (!on && !off) ? 255 : 0
		if("off")
			return off ? 255 : 0
	return 0

/datum/gameui_screen/title/proc/OptionStates(client/C, datum/gameui_state/S, t)
	var/list/T = S.doc["title"]["timing"]
	for(var/i = 1 to 2)
		var/atom/movable/gameui_piece/bar = S.CrHas("tt_bar[i]")
		if(bar)
			bar.icon = GameUIArt(S.doc["title"]["opts"][S.tt_lay["set"]]["bar"])
			S.CrFade(bar, OptionAlpha(S, i, "bar"), t ? T["sel_t"] : 0)
		for(var/st in list("idle", "sel", "off"))
			var/atom/movable/gameui_piece/W = S.CrHas("tt_t[i]_[st]")
			if(W)
				S.CrFade(W, OptionAlpha(S, i, st), t ? T["sel_t"] : 0)

/datum/gameui_screen/title/proc/Intro(client/C, datum/gameui_state/S)
	set waitfor = 0
	var/list/T = S.doc["title"]["timing"]
	var/tok = S.tt_token
	S.tt_intro = 1
	var/top = S.tt_lay["top"]
	for(var/id in S.cr_own)
		if(findtext(id, "tt_art") == 1)
			var/atom/movable/gameui_piece/A = S.cr_own[id]
			animate(A, alpha = 255, time = T["fade"], easing = CUBIC_EASING | EASE_OUT)
	sleep(T["fade"] + T["hold"])
	if(S.tt_token != tok || S.tt_intro <= 0 || !TitleUp(S))
		return
	if(top > 0)
		Pan(S, top, T["pan"])
		sleep(T["pan"])
	if(S.tt_token != tok || S.tt_intro <= 0 || !TitleUp(S))
		return
	Reveal(C, S, 0)

/datum/gameui_screen/title/proc/TitleUp(datum/gameui_state/S)
	return S && S.open && S.screen && S.screen.id == "title"

/datum/gameui_screen/title/proc/Pan(datum/gameui_state/S, top, total)
	var/list/times = list()
	var/prev = 0
	for(var/k = 1 to top)
		var/target = k / top
		var/lo = 0
		var/hi = 1
		for(var/it = 1 to 24)
			var/mid = (lo + hi) / 2
			var/e = (mid < 0.5) ? 4 * mid * mid * mid : 1 - ((-2 * mid + 2) ** 3) / 2
			if(e < target)
				lo = mid
			else
				hi = mid
		var/tk = hi * total
		times += max(0.05, tk - prev)
		prev = tk
	for(var/id in S.cr_own)
		if(findtext(id, "tt_art") != 1)
			continue
		var/atom/movable/gameui_piece/A = S.cr_own[id]
		animate(A, transform = S.CrXf(A, 0, top - 1), time = times[1], easing = JUMP_EASING)
		for(var/k = 2 to top)
			animate(transform = S.CrXf(A, 0, top - k), time = times[k], easing = JUMP_EASING)

/datum/gameui_screen/title/proc/HideWeb(client/C, datum/gameui_state/S)
	if(!S.open || !S.screen || S.screen.id != "title")
		return
	S.web_hidden = 1
	C.HideWebOverlays()

/datum/gameui_screen/title/proc/Reveal(client/C, datum/gameui_state/S, quick)
	if(!TitleUp(S))
		if(S)
			S.tt_intro = 0
		return
	var/list/T = S.doc["title"]["timing"]
	HideWeb(C, S)
	S.tt_intro = 0
	S.tt_ready = 1
	S.tt_was_loading = Loading()
	for(var/id in S.cr_own)
		if(findtext(id, "tt_art") == 1)
			var/atom/movable/gameui_piece/A = S.cr_own[id]
			animate(A)
			A.alpha = 255
			A.transform = S.CrXf(A)
	var/rise = T["opt_rise"]
	for(var/i = 1 to 2)
		for(var/st in list("bar", "idle", "sel", "off"))
			var/atom/movable/gameui_piece/P = S.CrHas((st == "bar") ? "tt_bar[i]" : "tt_t[i]_[st]")
			if(!P)
				continue
			var/a = OptionAlpha(S, i, st)
			animate(P)
			if(quick)
				P.transform = S.CrXf(P)
				P.alpha = a
				continue
			P.transform = S.CrXf(P, 0, rise)
			P.alpha = 0
			animate(P, transform = S.CrXf(P), alpha = a, time = T["opt_t"], easing = CUBIC_EASING | EASE_OUT)
	var/tok = S.tt_token
	spawn(quick ? 0 : T["hint_d"])
		if(S.open && S.tt_token == tok && S.screen && S.screen.id == "title")
			S.data = LiveData(C)
			S.ApplyLive(1)

/datum/gameui_screen/title/proc/Skip(client/C, datum/gameui_state/S)
	if(S.tt_intro > 0 && !TitleUp(S))
		S.tt_intro = 0
		return 0
	if(S.tt_intro > 0)
		S.tt_token++
		Reveal(C, S, 1)
		return 1
	return 0

/datum/gameui_screen/title/proc/Usable(datum/gameui_state/S, row)
	if(Loading())
		return 0
	if(row == 1 && !S.tt_save)
		return 0
	return 1

/datum/gameui_screen/title/proc/SelectOpt(client/C, datum/gameui_state/S, row)
	if(row == S.tt_sel || !Usable(S, row))
		return
	S.tt_sel = row
	OptionStates(C, S, 1)

/datum/gameui_screen/title/proc/DenyOpt(datum/gameui_state/S)
	for(var/i = 1 to 2)
		for(var/st in list("bar", "sel", "off", "idle"))
			var/atom/movable/gameui_piece/P = S.CrHas((st == "bar") ? "tt_bar[i]" : "tt_t[i]_[st]")
			if(P && P.alpha > 0 && (i - 1) == S.tt_sel)
				animate(P, transform = S.CrXf(P, 7, 0), time = 0.45, easing = QUAD_EASING | EASE_OUT)
				animate(transform = S.CrXf(P, -4, 0), time = 0.45, easing = SINE_EASING)
				animate(transform = S.CrXf(P, 2, 0), time = 0.45, easing = SINE_EASING)
				animate(transform = S.CrXf(P), time = 0.45, easing = QUAD_EASING | EASE_OUT)

/datum/gameui_screen/title/proc/PressOpt(client/C, datum/gameui_state/S)
	set waitfor = 0
	if(S.tt_busy)
		return
	var/row = S.tt_sel
	if(!Usable(S, row))
		DenyOpt(S)
		return
	S.tt_busy = 1
	var/list/T = S.doc["title"]
	var/atom/movable/gameui_piece/bar = S.CrHas("tt_bar[row + 1]")
	if(bar)
		bar.icon = GameUIArt(T["opts"][S.tt_lay["set"]]["bar_press"])
	sleep(T["timing"]["press_t"])
	if(bar)
		bar.icon = GameUIArt(T["opts"][S.tt_lay["set"]]["bar"])
	if(!S.open || S.screen.id != "title")
		return
	if(row == 1)
		OpenCard(C, S)
	else
		BeginAnew(C, S)
	S.tt_busy = 0

/datum/gameui_screen/title/proc/BeginAnew(client/C, datum/gameui_state/S)
	var/mob/M = C.mob
	if(!M || M.race)
		return
	if(fexists(CharacterSavePath(C.ckey)))
		var/nm = CharacterSaveName(C.ckey)
		S.KeysToGame()
		var/pick = Ask(M, "Your saved story will be lost, and you will begin anew.", "Forsake [nm ? nm : "Your Character"]?", null, "confirm", null, 1, "Cancel", "Forsake")
		if(!C || !S.open || S.screen.id != "title")
			return
		S.KeysToMenu()
		if(pick != "Forsake")
			return
	ToCreation(C, S)

/datum/gameui_screen/title/proc/ToCreation(client/C, datum/gameui_state/S)
	var/list/T = S.doc["title"]["timing"]
	S.tt_token++
	for(var/id in S.cr_own)
		if(findtext(id, "tt_") == 1 && id != "tt_black")
			S.CrFade(S.cr_own[id], 0, T["out"])
	spawn(T["out"])
		if(C && S.open && S.screen.id == "title")
			C.mob.GameUICreationBegin()

/datum/gameui_screen/title/proc/OpenCard(client/C, datum/gameui_state/S)
	S.tt_card = GameUICardRead(C.ckey)
	S.tt_fig = S.tt_card["fig"]
	S.tt_mode = "card"
	var/atom/movable/gameui_piece/D = S.CrPiece("tt_dim")
	var/list/V = S.doc["title"]["veil"]
	S.CrSolid(D, rgb(V[1], V[2], V[3]), 255, 0, 0, S.geo["W"], S.geo["H"])
	D.layer = 9
	D.alpha = 0
	S.CrFade(D, V[4], S.doc["title"]["timing"]["dim_in"])
	S.SelectNow("card", 1)
	S.FocusOn("card_f", 1)
	S.Transit(LiveData(C), list("card" = list("pout", "pin", "pin"), "hints" = list("hout", "hin", "hin")), null)

/datum/gameui_screen/title/proc/CloseCard(client/C, datum/gameui_state/S)
	S.tt_mode = "title"
	S.FocusOff("card_f")
	var/atom/movable/gameui_piece/D = S.CrHas("tt_dim")
	if(D)
		S.CrFade(D, 0, S.doc["title"]["timing"]["dim_out"])
	S.Transit(LiveData(C), list("card" = list("pout", "pin", "pin"), "hints" = list("hout", "hin", "hin")), null)

/datum/gameui_screen/title/proc/CardPick(client/C, datum/gameui_state/S, row)
	set waitfor = 0
	if(S.tt_busy)
		return
	S.SelectNow("card", row)
	S.FocusOn("card_f", row)
	S.PressFx("card", 1)
	sleep(4)
	if(!S.open)
		return
	S.PressFx("card", 0)
	if(row == 0)
		CloseCard(C, S)
		return
	S.tt_busy = 1
	var/mob/was = C.mob
	LoadBeginNow(C, "character")
	C.GameUITitleLeave()
	C.LoadChar()
	if(!C)
		return
	if(C.mob == was)
		LoadEnd(C, "load failed")
		C.GameUITitleOpen()
		return
	LoadReport(C, "char.login")

/datum/gameui_screen/title/Key(client/C, datum/gameui_state/S, k)
	if(Skip(C, S))
		return 1
	if(!S.tt_ready || S.tt_busy)
		return 1
	if(S.tt_mode == "card")
		switch(k)
			if("LEFT", "UP")
				S.SelectNow("card", 0)
				S.FocusOn("card_f", 0)
			if("RIGHT", "DOWN")
				S.SelectNow("card", 1)
				S.FocusOn("card_f", 1)
			if("RETURN")
				CardPick(C, S, S.sel["card"])
			if("ESCAPE")
				CloseCard(C, S)
		return 1
	switch(k)
		if("UP")
			SelectOpt(C, S, 0)
		if("DOWN")
			SelectOpt(C, S, 1)
		if("RETURN")
			PressOpt(C, S)
	return 1

/datum/gameui_screen/title/Mouse(client/C, datum/gameui_state/S, atom/movable/gameui_piece/P, act)
	if(act == "click" && Skip(C, S))
		return 1
	if(!S.tt_ready || S.tt_busy)
		return 1
	if(P.role == "tt_opt")
		if(S.tt_mode != "title")
			return 1
		if(act == "hover" || act == "down")
			SelectOpt(C, S, P.row)
		if(act == "click" && P.row == S.tt_sel)
			PressOpt(C, S)
		return 1
	if(S.tt_mode == "card" && P.lid == "card_f")
		if(act == "hover")
			S.SelectNow("card", P.row)
			S.FocusOn("card_f", P.row)
		if(act == "click")
			CardPick(C, S, P.row)
		return 1
	return 1

/client/proc/GameUITitleLeave()
	var/datum/gameui_state/S = gameui
	if(!S)
		return
	if(S.open)
		S.Close(1)
	S.CrDropAll()
	S.ClearPieces()
