#define GAMEUI_OPT_INK "#1b2550"
#define GAMEUI_OPT_NAVY "#26346e"
#define GAMEUI_OPT_SOFT "#5a6aa6"
#define GAMEUI_OPT_PALE "#d6e6ff"
#define GAMEUI_OPT_WHITE "#ffffff"
#define GAMEUI_OPT_KEYINK "#091538"

/datum/gameui_state/var/list/opt_doc
/datum/gameui_state/var/list/opt_g
/datum/gameui_state/var/opt_page = 1
/datum/gameui_state/var/opt_start_page = 0
/datum/gameui_state/var/list/opt_rows = list()
/datum/gameui_state/var/list/opt_ys = list()
/datum/gameui_state/var/opt_total = 0
/datum/gameui_state/var/opt_sel = 0
/datum/gameui_state/var/opt_scroll = 0
/datum/gameui_state/var/list/opt_mem = list()
/datum/gameui_state/var/opt_win = "full"
/datum/gameui_state/var/opt_cap = 0
/datum/gameui_state/var/list/opt_mods = list()
/datum/gameui_state/var/opt_hover_tab = 0
/datum/gameui_state/var/opt_hover_btn = -1
/datum/gameui_state/var/opt_busy = 0
/datum/gameui_state/var/list/opt_lost = list()
/datum/gameui_state/var/opt_done
/datum/gameui_state/var/opt_prompting = 0
/datum/gameui_state/var/opt_rep_token = 0
/datum/gameui_state/var/list/opt_motion
/datum/gameui_state/var/opt_cap_token = 0

/datum/gameui_screen/options
	id = "options"

/datum/gameui_screen/proc/RawKey(client/C, datum/gameui_state/S, k, down)
	return 0

/client/proc/GameUIOptionsOpen(page)
	var/datum/gameui_state/S = GameUI()
	var/n = GameUIOptPageIndex(page)
	if(S.open && S.screen && S.screen.id == "options")
		if(n)
			var/datum/gameui_screen/options/O = S.screen
			O.GoPage(src, S, n)
		return
	S.opt_start_page = n
	if(S.open)
		S.Go("options")
		return
	GameUICloseOldMenus()
	S.Open("options")

/proc/GameUIOptPageIndex(page)
	if(isnum(page))
		return page
	if(!page)
		return 0
	var/list/ids = list("gameplay", "display", "graphics", "chat", "keybinds", "commands")
	return ids.Find(lowertext("[page]"))

/datum/gameui_screen/options/Prepare(client/C, datum/gameui_state/S)
	S.opt_doc = S.doc["opts"]
	S.opt_g = S.opt_doc["geo"]
	S.opt_cap = 0
	S.opt_mods = list()
	S.opt_hover_tab = 0
	S.opt_hover_btn = -1
	S.opt_busy = 0
	S.opt_done = null
	if(S.opt_start_page)
		S.opt_page = S.opt_start_page
		S.opt_start_page = 0
	S.opt_page = clamp(S.opt_page, 1, 6)
	S.OptLoadPage(S.opt_page, 0)

/datum/gameui_screen/options/Opened(client/C, datum/gameui_state/S)
	S.OptGemIdle()

/datum/gameui_screen/options/Closed(client/C, datum/gameui_state/S)
	S.opt_cap = 0
	S.opt_mods = list()
	S.opt_rep_token++
	S.OptRemember()

/datum/gameui_state/proc/OptRemember()
	if(opt_sel && opt_rows.len >= opt_sel)
		var/list/r = opt_rows[opt_sel]
		opt_mem["[opt_page]"] = r["name"]

/datum/gameui_state/proc/OptPageId(n = 0)
	var/list/ids = opt_doc["page_ids"]
	return ids[n ? n : opt_page]

/datum/gameui_state/proc/OptLoadPage(n, keep = 1)
	opt_page = n
	opt_rows = OptBuildRows(OptPageId())
	OptLayoutRows()
	var/want = opt_mem["[n]"]
	opt_sel = 0
	if(want)
		for(var/i = 1 to opt_rows.len)
			var/list/r = opt_rows[i]
			if(!r["sec"] && r["name"] == want)
				opt_sel = i
				break
	if(!opt_sel)
		opt_sel = OptFirstRow()
	opt_scroll = OptPickScroll(opt_sel)

/datum/gameui_state/proc/OptLayoutRows()
	opt_ys = list()
	var/y = 0
	for(var/list/r in opt_rows)
		opt_ys += y
		y += r["sec"] ? opt_g["SEC"] : opt_g["PITCH"]
	opt_total = y

/datum/gameui_state/proc/OptFirstRow()
	for(var/i = 1 to opt_rows.len)
		var/list/r = opt_rows[i]
		if(!r["sec"])
			return i
	return 1

/datum/gameui_state/proc/OptLastRow()
	for(var/i = opt_rows.len to 1 step -1)
		var/list/r = opt_rows[i]
		if(!r["sec"])
			return i
	return 1

/datum/gameui_state/proc/OptWinH()
	var/room = opt_g["BAND_TOP"] + DY("RB") - DY("CC") - 6 - opt_g["WIN_Y"]
	var/h = opt_g["WIN_FULL"]
	var/cut = opt_g["WIN_FULL"] - opt_g["WIN_SHORT"]
	if(h > room)
		h -= cut
	return h

/datum/gameui_state/proc/OptWinKey()
	return (OptWinH() == opt_g["WIN_FULL"]) ? "full" : "short"

/datum/gameui_state/proc/OptClipBot()
	return opt_g["WIN_Y"] + OptWinH() - opt_g["FRAME_B"] - opt_g["LIST_MARGIN"]

/datum/gameui_state/proc/OptViewH()
	return OptClipBot() - opt_g["LIST_TOP"]

/datum/gameui_state/proc/OptFooterY()
	return opt_g["WIN_Y"] + OptWinH() - 70

/datum/gameui_state/proc/OptPickScroll(sel)
	var/area = OptViewH()
	var/last = OptLastRow()
	var/need = (sel == last) ? 0 : opt_g["PITCH"]
	var/first = OptFirstRow()
	for(var/r = 1 to opt_rows.len)
		var/list/e = opt_rows[r]
		if(e["sec"])
			continue
		if(r > sel)
			break
		if(opt_ys[sel] + opt_g["ROW_H"] - opt_ys[r] <= area - need)
			return (r != first) ? max(0, opt_ys[r] - opt_g["SEC"]) : 0
	return max(0, opt_ys[sel] - opt_g["SEC"])

/datum/gameui_state/proc/OptLimitRow()
	var/area = OptViewH()
	var/last = OptLastRow()
	for(var/r = 1 to opt_rows.len)
		var/list/e = opt_rows[r]
		if(e["sec"])
			continue
		if(opt_ys[last] + opt_g["ROW_H"] - opt_ys[r] <= area)
			return r
	return last

/datum/gameui_state/proc/OptScrollLimit()
	return max(0, opt_ys[OptLimitRow()] - opt_g["SEC"])

/datum/gameui_state/proc/OptTopRow(scroll)
	for(var/i = 1 to opt_rows.len)
		var/list/e = opt_rows[i]
		if(!e["sec"] && opt_ys[i] - opt_g["SEC"] >= scroll)
			return i
	return opt_rows.len

/datum/gameui_state/proc/OptGroupOf(i)
	for(var/j = i to 1 step -1)
		var/list/e = opt_rows[j]
		if(e["sec"])
			return e["sec"]
	return ""

/datum/gameui_state/proc/OptRowAt(i)
	if(i < 1 || i > opt_rows.len)
		return null
	return opt_rows[i]

/datum/gameui_state/proc/OptSelRow()
	return OptRowAt(opt_sel)

/datum/gameui_state/proc/OptCount(i)
	var/n = 0
	var/at = 0
	for(var/j = 1 to opt_rows.len)
		var/list/e = opt_rows[j]
		if(e["sec"])
			continue
		n++
		if(j == i)
			at = n
	return "[at] / [n]"

/datum/gameui_screen/options/LiveData(client/C)
	var/datum/gameui_state/S = C.gameui
	var/list/D = list()
	if(!S || !S.opt_doc)
		return D
	S.OptReadRows()
	var/win = S.OptWinKey()
	S.opt_win = win
	D["win"] = win
	var/list/vt = S.OptViewTiles()
	D["view"] = "[vt[1]]x[vt[2]]"
	var/list/r = S.OptSelRow()
	var/popup = S.PopupOpen()
	for(var/i = 1 to 6)
		var/st = (i == S.opt_page) ? "on" : "idle"
		if(S.opt_cap)
			st = (i == S.opt_page) ? "dimon" : "dim"
		else if(i == S.opt_hover_tab && i != S.opt_page)
			st = "hover"
		D["tab[i - 1]"] = st
	D["caps"] = S.opt_cap ? "dim" : "on"
	D["hints"] = popup ? "popup" : S.OptHintSet(r)
	if(r)
		D["dgroup"] = S.OptGroupLabel(S.opt_sel)
		for(var/lk in S.OptLabelKeys(r))
			D["dl_[lk]"] = 1
		var/list/b = S.OptButtons(r)
		for(var/n = 1 to b.len)
			var/list/bb = b[n]
			D["btn[n - 1]_[win]"] = "[bb[1]]_[bb[2]]"
		D["det_sig"] = "[S.opt_page]:[S.opt_sel]:[S.opt_cap]"
		D["det_val"] = "[r["val"]]|[r["k1"]]|[r["k2"]]|[r["lost"]]|[r["state"]]|[r["custom"]]|[S.opt_done]"
	return D

/datum/gameui_state/proc/OptHintSet(list/r)
	var/page = OptPageId()
	if(opt_cap)
		return "capture"
	if(!r)
		return "[page]_change"
	if(r["state"] == "locked")
		return "[page]_locked"
	switch(r["kind"])
		if("key")
			return "[page]_rebind"
		if("switch", "choice", "number")
			return "[page]_change"
		if("slider")
			return "[page]_adjust"
		if("file")
			return "[page]_choose"
		if("color")
			return "[page]_pick"
		if("action")
			var/b = replacetext("[r["button"]]", ".", "")
			return "[page]_[lowertext(b)]"
	return "[page]_change"

/datum/gameui_state/proc/OptGroupLabel(i)
	var/list/r = OptRowAt(i)
	var/g = OptGroupOf(i)
	if(r && r["kind"] == "key" && r["note"])
		return "[g] · [r["note"]]"
	return g

/datum/gameui_screen/options/AfterLive(client/C, datum/gameui_state/S, changed)

/datum/gameui_screen/options/PartApply(client/C, datum/gameui_state/S, atom/movable/gameui_piece/P)
	if(!S.opt_doc)
		return 0
	switch(P.it["sp"])
		if("slot")
			return S.OptSlotApply(P, P.it["slot"])
		if("pin")
			return S.OptPinApply(P)
		if("gem")
			return S.OptGemApply(P)
		if("thumb")
			return S.OptThumbApply(P)
		if("detail")
			return S.OptDetailApply(P)
		if("hit")
			return S.OptHitApply(P)
		if("veil")
			return S.ScrVeil(P)
		if("icon")
			return S.ScrIcon(P)
	return 0

/datum/gameui_state/proc/OptHitApply(atom/movable/gameui_piece/P)
	var/list/b = P.it["hitbox"]
	var/x = RefFinal(b[1] + DX("CC"))
	var/y = RefFinal(b[2] + DY("CC"))
	var/w = RefFinal(b[1] + b[3] + DX("CC")) - x
	var/h = RefFinal(b[2] + b[4] + DY("CC")) - y
	P.icon = GameUIBlankIcon(w, h)
	P.fx = x
	P.fy = y
	P.fw = w
	P.fh = h
	P.icx = x + w / 2
	P.icy = y + h / 2
	P.mo = 2
	P.role = "hit"
	P.mouse_opacity = 2
	Place(P)
	return 1

/datum/gameui_state/proc/OptRefresh(fade_detail = 0)
	var/list/nd = screen.LiveData(C)
	var/list/kinds = list("hints" = list("hout", "hin", "hin"), "detail" = list("pout", "pin", "sin"), "btns" = list("pout", "pin", "sin"))
	for(var/i = 0 to 5)
		kinds["tab[i]"] = list("tout", "tin", "tin")
	var/old_val = data ? data["det_val"] : null
	Transit(nd, kinds, fade_detail ? list("detail", "btns") : list())
	if(!fade_detail && old_val != nd["det_val"])
		var/atom/movable/gameui_piece/D = FirstOf("det:body")
		if(D && D.shown == 1 && !D.hidden)
			PieceContent(D, 1)

/datum/gameui_state/proc/OptSelect(i, why = "key")
	if(i == opt_sel || i < 1 || i > opt_rows.len)
		return
	var/list/r = opt_rows[i]
	if(r["sec"])
		return
	var/old_scroll = opt_scroll
	opt_sel = i
	if(why == "hover")
		opt_scroll = clamp(opt_scroll, 0, OptScrollLimit())
	else
		opt_scroll = OptKeepInView(i)
	OptRefresh(1)
	OptPopSel(old_scroll != opt_scroll)

/datum/gameui_state/proc/OptKeepInView(i)
	var/smin = OptPickScroll(i)
	var/p = OptNextRow(i, -1)
	var/smax = (!p || p == OptFirstRow()) ? 0 : max(0, opt_ys[p] - opt_g["SEC"])
	var/s = opt_scroll
	s = min(s, smax)
	s = max(s, smin)
	return clamp(s, 0, OptScrollLimit())

/datum/gameui_state/proc/OptNextRow(i, d)
	var/j = i + d
	while(j >= 1 && j <= opt_rows.len)
		var/list/r = opt_rows[j]
		if(!r["sec"])
			return j
		j += d
	return 0

/datum/gameui_state/proc/OptPopSel(scrolled)
	var/list/pop = list("t" = 1.0, "from" = 0.92, "over" = 1.06, "flash" = 1.25)
	for(var/atom/movable/gameui_piece/P in pieces)
		if(P.it["sp"] == "slot" && P.opt_entry == opt_sel && P.shown == 1)
			Pop(P, pop)
			OptArrowsIn(P)
		if(P.it["sp"] == "gem" && P.shown == 1)
			Pop(P, pop)
			OptGemIdle(P, 1.1)

/datum/gameui_state/proc/OptArrowsIn(atom/movable/gameui_piece/P)
	if(!P.opt_kids)
		return
	var/d = Scaled(12)
	for(var/nm in list("arrL", "arrR"))
		var/atom/movable/gameui_piece/K = P.opt_kids[nm]
		if(!K || !(K in P.vis_contents))
			continue
		animate(K)
		K.transform = matrix().Translate((nm == "arrL") ? -d : d, 0)
		animate(K, transform = matrix(), time = 1.6, easing = BACK_EASING | EASE_OUT)

/datum/gameui_state/proc/OptGemIdle(atom/movable/gameui_piece/G = null, wait = 5)
	if(!G)
		G = FirstOf("ls:gem")
	if(!G)
		return
	var/tok = ++G.opt_breath
	spawn(wait)
		if(!open || !screen || screen.id != "options" || !G || G.opt_breath != tok)
			return
		var/d = Scaled(3)
		G.pixel_w = 0
		animate(G, pixel_w = -d, time = 6, loop = -1, easing = SINE_EASING, flags = ANIMATION_PARALLEL)
		animate(pixel_w = 0, time = 6, easing = SINE_EASING)

/datum/gameui_state/var/list/opt_moving

/datum/gameui_screen/options/proc/GoPage(client/C, datum/gameui_state/S, n)
	if(S.opt_busy || S.opt_cap)
		return
	var/fwd = (n > S.opt_page)
	n = GameUIMod(n - 1, 6) + 1
	if(n == S.opt_page)
		return
	S.OptRemember()
	S.opt_busy = 1
	var/out_k = fwd ? "outL" : "outR"
	var/in_k = fwd ? "inR" : "inL"
	var/list/moving = list()
	for(var/atom/movable/gameui_piece/P in S.pieces)
		var/sp = P.it["sp"]
		var/g = P.group
		if(sp == "slot" || sp == "detail" || g == "detail" || g == "btns")
			moving += P
			if(P.shown == 1)
				S.Exit(P, (sp == "slot" || g == "detail") ? out_k : "pout", 0)
		else if(sp == "pin" || sp == "gem")
			moving += P
			animate(P, alpha = 0, time = 0.8)
	S.opt_moving = moving
	S.OptLoadPage(n, 1)
	S.pieces -= moving
	S.OptRefresh(0)
	S.pieces += moving
	S.OptPopTab(n)
	spawn(1.1)
		if(!S.open || S.screen != src)
			S.opt_busy = 0
			S.opt_moving = null
			return
		for(var/atom/movable/gameui_piece/P in moving)
			P.token++
			animate(P)
			P.alpha = 0
			P.transform = matrix()
			P.color = null
			P.shown = 0
		S.opt_moving = null
		var/list/nd = S.screen.LiveData(C)
		var/list/kinds = list("detail" = list("pout", in_k, "sin"), "btns" = list("pout", "pin", "sin"), "list" = list("pout", "pin", "sin"), "gem" = list("pout", "pin", "sin"))
		for(var/i = 0 to 9)
			kinds["row[i]"] = list("pout", in_k, "sin")
		S.Transit(nd, kinds, list())
		spawn(2)
			if(S.open && S.screen == src)
				S.OptPopSel(0)
		S.opt_busy = 0

/datum/gameui_state/proc/OptPopTab(n)
	var/list/pop = list("t" = 1.0, "from" = 0.92, "over" = 1.06, "flash" = 1.25)
	for(var/atom/movable/gameui_piece/P in pieces)
		if(P.it["id"] == "tab:[n - 1]_on")
			P.icx = P.fx + P.fw / 2
			P.icy = P.fy + P.fh / 2
			Pop(P, pop)

/datum/gameui_screen/options/Key(client/C, datum/gameui_state/S, k)
	if(S.opt_busy == 2 || S.opt_prompting)
		return 1
	if(S.opt_cap)
		return 1
	switch(k)
		if("UP")
			S.OptStep(-1)
		if("DOWN")
			S.OptStep(1)
		if("PAGEUP")
			S.OptStep(-6)
		if("PAGEDOWN")
			S.OptStep(6)
		if("HOME")
			S.OptSelect(S.OptFirstRow())
		if("END")
			S.OptSelect(S.OptLastRow())
		if("LEFT")
			S.OptAdjust(-1)
		if("RIGHT")
			S.OptAdjust(1)
		if("PAGE_PREV")
			GoPage(C, S, S.opt_page - 1)
		if("PAGE_NEXT")
			GoPage(C, S, S.opt_page + 1)
		if("RETURN")
			S.OptActivate()
		if("ESCAPE")
			S.Back()
	return 1

/datum/gameui_state/proc/OptStep(d)
	var/i = opt_sel
	var/n = abs(d)
	var/dir = (d > 0) ? 1 : -1
	for(var/k = 1 to n)
		var/j = OptNextRow(i, dir)
		if(!j)
			break
		i = j
	OptSelect(i, "key")

/datum/gameui_screen/options/RawKey(client/C, datum/gameui_state/S, k, down)
	if(!S.open || S.screen != src || S.PopupOpen())
		return 0
	if(S.opt_cap)
		return S.OptCaptureKey(k, down)
	var/act = S.actions[lowertext(k)]
	if(act != "LEFT" && act != "RIGHT")
		return 0
	var/list/r = S.OptSelRow()
	if(!r || r["kind"] != "slider" || r["state"] == "locked")
		return 0
	if(!down)
		S.opt_rep_token++
		return 1
	var/tok = ++S.opt_rep_token
	S.OptAdjust((act == "LEFT") ? -1 : 1)
	spawn(3)
		while(S.open && S.opt_rep_token == tok)
			S.OptAdjust((act == "LEFT") ? -1 : 1)
			sleep(1)
	return 1

/datum/gameui_screen/options/Mouse(client/C, datum/gameui_state/S, atom/movable/gameui_piece/P, act)
	if(S.opt_busy == 2 || S.opt_prompting)
		return 1
	if(act == "wheel_up" || act == "wheel_down")
		if(!S.opt_cap)
			S.OptWheel((act == "wheel_up") ? -1 : 1)
		return 1
	if(S.opt_cap)
		if(act == "click" && P.opt_name && copytext(P.opt_name, 1, 5) == "slot")
			S.OptCaptureStart(text2num(copytext(P.opt_name, 5)))
		return 1
	var/hit = P.it ? P.it["hit"] : null
	if(P.kind == "kid")
		return S.OptKidMouse(P, act)
	if(P.it && P.it["sp"] == "slot")
		var/e = P.opt_entry
		var/list/r = S.OptRowAt(e)
		if(!r || r["sec"])
			return 1
		if(act == "hover" && e != S.opt_sel)
			S.OptSelect(e, "hover")
		else if(act == "click")
			if(e != S.opt_sel)
				S.OptSelect(e, "click")
			else
				S.OptActivate()
		return 1
	if(hit)
		if(copytext(hit, 1, 4) == "tab")
			var/n = text2num(copytext(hit, 4)) + 1
			if(act == "hover")
				S.OptHoverTab(n)
			else if(act == "click")
				S.OptHoverTab(0)
				GoPage(C, S, n)
			return 1
		if(hit == "capq" && act == "click")
			GoPage(C, S, S.opt_page - 1)
			return 1
		if(hit == "cape" && act == "click")
			GoPage(C, S, S.opt_page + 1)
			return 1
		if(copytext(hit, 1, 4) == "btn")
			var/slot = text2num(copytext(hit, 4))
			if(act == "hover")
				S.OptHoverBtn(slot)
			else if(act == "down")
				S.OptPressBtn(slot, 1)
			else if(act == "click")
				S.OptPressBtn(slot, 0)
				S.OptButton(slot)
			return 1
	if(act == "hover")
		S.OptHoverTab(0)
		S.OptHoverBtn(-1)
	return 1

/datum/gameui_state/proc/OptHoverTab(n)
	if(n == opt_hover_tab)
		return
	opt_hover_tab = n
	OptRefresh(0)

/datum/gameui_state/proc/OptBtnPiece(slot)
	var/pre = "btn:[opt_win]_[slot]_"
	for(var/atom/movable/gameui_piece/P in pieces)
		if(P.shown == 1 && !P.hidden && findtext(P.it["id"], pre) == 1 && copytext(P.it["id"], length(P.it["id"]) - 4) == "_idle")
			return P
	return null

/datum/gameui_state/proc/OptHoverBtn(slot)
	if(slot == opt_hover_btn)
		return
	var/atom/movable/gameui_piece/O = OptBtnPiece(opt_hover_btn)
	if(O)
		animate(O, color = null, time = 0.8, easing = CUBIC_EASING | EASE_OUT)
	opt_hover_btn = slot
	var/atom/movable/gameui_piece/N = OptBtnPiece(slot)
	if(N)
		var/a = 20 / 255
		animate(N, color = list(1, 0, 0, 0, 1, 0, 0, 0, 1, a, a, a), time = 0.8, easing = CUBIC_EASING | EASE_OUT)

/datum/gameui_state/proc/OptPressBtn(slot, down)
	var/atom/movable/gameui_piece/N = OptBtnPiece(slot)
	if(!N)
		return
	N.icx = N.fx + N.fw / 2
	N.icy = N.fy + N.fh / 2
	if(down)
		animate(N, transform = Xf(N, list("s" = 0.94, "dy" = 3)), color = list(1.3, 0, 0, 0, 1.3, 0, 0, 0, 1.3), time = 0)
		animate(color = list(0.86, 0, 0, 0, 0.86, 0, 0, 0, 0.86), time = 1, easing = QUAD_EASING | EASE_OUT)
	else
		animate(N, transform = matrix(), color = null, time = 1.2, easing = BACK_EASING | EASE_OUT)

/datum/gameui_state/proc/OptWheel(d)
	var/lim = OptScrollLimit()
	if(!lim)
		return
	var/top = OptTopRow(opt_scroll)
	var/j = OptNextRow(top, d)
	var/ns = j ? ((j == OptFirstRow()) ? 0 : max(0, opt_ys[j] - opt_g["SEC"])) : opt_scroll
	ns = clamp(ns, 0, lim)
	if(ns == opt_scroll)
		return
	opt_scroll = ns
	OptRefresh(0)

/datum/gameui_state/proc/OptDeny(atom/movable/gameui_piece/P)
	if(!P)
		return
	var/t = 0.45
	animate(P, transform = matrix().Translate(Scaled(8), 0), color = list(0.7, 0, 0, 0, 0.7, 0, 0, 0, 0.7), time = t, easing = QUAD_EASING | EASE_OUT)
	animate(transform = matrix().Translate(Scaled(-5), 0), time = t, easing = SINE_EASING)
	animate(transform = matrix().Translate(Scaled(2), 0), time = t, easing = SINE_EASING)
	animate(transform = matrix(), color = null, time = t, easing = QUAD_EASING | EASE_OUT)

/datum/gameui_state/proc/OptSlotOf(i)
	for(var/atom/movable/gameui_piece/P in pieces)
		if(P.it["sp"] == "slot" && P.opt_entry == i && P.shown == 1)
			return P
	return null

/datum/gameui_state/proc/OptPromptAround()
	set waitfor = 0
	opt_prompting = 1
	KeysToGame()
	var/until = world.time + 15
	while(open && C && !C.np_open && world.time < until)
		sleep(1)
	while(open && C && C.np_open)
		sleep(1)
	opt_prompting = 0
	if(open && C && screen && screen.id == "options")
		KeysToMenu()
		OptRefresh(0)
