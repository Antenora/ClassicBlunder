#define GAMEUI_POPUP_LAYER 4
#define GAMEUI_POPUP_HINT_LAYER 7

/datum/gameui_state/var/datum/gameui_state/popup/popup
/datum/gameui_state/var/list/popup_raised

/datum/gameui_screen/popup
	id = "popup"

/datum/gameui_screen/popup/LiveData(client/C)
	var/datum/gameui_state/S = C.gameui
	if(!S || !S.popup)
		return list()
	return S.popup.PopData()

/datum/gameui_screen/popup/PartApply(client/C, datum/gameui_state/S, atom/movable/gameui_piece/P)
	switch(P.it["sp"])
		if("veil")
			return S.ScrVeil(P)
		if("icon")
			var/datum/gameui_state/popup/Q = S
			return Q.PopIcon(P)
	return 0

/datum/gameui_screen/popup/Mouse(client/C, datum/gameui_state/S, atom/movable/gameui_piece/P, act)
	var/datum/gameui_state/popup/Q = S
	Q.PopMouse(P, act)
	return 1

/datum/gameui_screen/popup/AfterLive(client/C, datum/gameui_state/S, changed)
	var/datum/gameui_state/popup/Q = S
	Q.PopPlacePoints()

/datum/gameui_state/proc/Popup(list/req)
	if(!open || !C)
		return 0
	if(!popup)
		popup = new /datum/gameui_state/popup(C)
	if(popup.open)
		return 0
	return popup.PopOpen(src, req)

/datum/gameui_state/proc/PopupOpen()
	return popup && popup.open

/datum/gameui_state/proc/PopupHints(on)
	if(on)
		popup_raised = list()
		for(var/atom/movable/gameui_piece/P in pieces)
			if(P.group == "hints")
				popup_raised[P] = P.layer
				P.layer = GAMEUI_POPUP_HINT_LAYER + (P.layer - 1)
		return
	for(var/atom/movable/gameui_piece/P in popup_raised)
		P.layer = popup_raised[P]
	popup_raised = null

/datum/gameui_state/popup
	var/datum/gameui_state/parent
	var/list/req
	var/busy = 0
	var/list/pts

/datum/gameui_state/popup/PlaneTransform()
	return

/datum/gameui_state/popup/Layout(show_now = 0)
	..()
	for(var/atom/movable/gameui_piece/P in pieces)
		P.layer = GAMEUI_POPUP_LAYER + P.it["z"] * 0.001 + P.sub * 0.000001

/datum/gameui_state/popup/proc/PopGeo()
	geo = parent.geo ? parent.geo.Copy() : null
	geo_key = parent.geo_key
	return Factor()

/datum/gameui_state/popup/proc/PopOpen(datum/gameui_state/par, list/r)
	parent = par
	req = r
	var/list/d = GameUIDoc("popup")
	if(!d)
		return 0
	screen = GameUIScreen("popup")
	doc = d
	if(!PopGeo())
		return 0
	ListsInit()
	var/row = (r["focus"] == "no") ? 0 : 1
	sel["pop"] = row
	vis["pop"] = row
	sel["pop_f"] = row
	vis["pop_f"] = row
	open = 1
	busy = 0
	close_token++
	pressed = null
	data = PopData()
	Build()
	laid_key = null
	Layout()
	ApplyLive()
	PopPivots()
	for(var/atom/movable/gameui_piece/P in pieces)
		if(!(P in C.screen))
			C.screen += P
		if(!P.hidden)
			Enter(P, "open", 0)
	parent.PopupHints(1)
	Log("popup open [r["name"]]")
	return 1

/datum/gameui_state/popup/proc/PopRelayout()
	if(!open)
		return
	PopGeo()
	laid_key = null
	Layout(1)
	ApplyLive()
	PopPivots()

/datum/gameui_state/popup/proc/PopPivots()
	var/list/G = doc["popup"]
	var/list/c = G["center"]
	var/ss = geo["ss"]
	var/cx = (c[1] + DX("CC")) * ss
	var/cy = (c[2] + DY("CC")) * ss
	for(var/atom/movable/gameui_piece/P in pieces)
		if(P.group == "panel" || P.group == "ptext")
			P.icx = cx
			P.icy = cy

/datum/gameui_state/popup/proc/PopIcon(atom/movable/gameui_piece/P)
	var/list/sp = P.it["icon"]
	var/list/v = data[sp["bind"]]
	if(!islist(v) || !v[1])
		P.icon = null
		P.vis_contents.Cut()
		return 0
	var/k = sp["k"]
	if(req && isnum(req["icon_k"]) && req["icon_k"] >= 1)
		k = round(req["icon_k"])
	var/anchor = P.it["anchor"]
	ScrIconAt(P, v[1], v[2], sp["cx"] + DX(anchor), sp["cy"] + DY(anchor), k)
	P.rest_alpha = 255
	if(P.shown == 1 && !P.hidden)
		P.alpha = P.rest_alpha
	return 1

/datum/gameui_state/popup/proc/PopRoom(cy, px)
	var/list/G = doc["popup"]
	var/list/sq = G["square"]
	var/y = cy + round(px / 2)
	var/edge = G["x"] + G["face"]
	if(y >= sq[1] - 3)
		edge = sq[2] - sq[3] * (y - sq[1])
	return 2 * (edge - G["clear"] - (G["x"] + G["face"] / 2))

/datum/gameui_state/popup/proc/PopAsGiven(list/phrases, list/ys, px)
	if(phrases.len > ys.len)
		return null
	for(var/i = 1 to phrases.len)
		if(GTextW(phrases[i], "reg", PxAt(px)) / geo["ss"] > PopRoom(ys[i], px))
			return null
	return phrases.Copy()

/datum/gameui_state/popup/proc/PopWrap(list/phrases, list/ys, px)
	var/list/words = splittext(jointext(phrases, " "), " ")
	var/list/out = list()
	for(var/y in ys)
		if(!words.len)
			break
		var/room = PopRoom(y, px)
		var/list/line = list()
		while(words.len && GTextW(jointext(line + words[1], " "), "reg", PxAt(px)) / geo["ss"] <= room)
			line += words[1]
			words.Cut(1, 2)
		if(!line.len)
			return null
		out += jointext(line, " ")
	return words.len ? null : out

/datum/gameui_state/popup/proc/PxAt(px)
	return (geo["ss"] == 1) ? px : max(1, GameUIRoundHalfEven(px * geo["ss"]))

/datum/gameui_state/popup/proc/PopData()
	var/list/D = list()
	if(!req)
		return D
	var/list/G = doc["popup"]
	D["pop_name"] = req["name"]
	D["pop_ic"] = req["icon"]
	var/list/phrases = req["lines"]
	if(!islist(phrases))
		phrases = list()
	var/big = 1
	var/list/q = PopAsGiven(phrases, G["line_y"], G["big_px"])
	if(!q)
		q = PopAsGiven(phrases, G["small_y"], G["small_px"])
		big = 0
	if(!q)
		q = PopWrap(phrases, G["line_y"], G["big_px"])
		big = 1
	if(!q)
		q = PopWrap(phrases, G["small_y"], G["small_px"])
		big = 0
	if(!q)
		q = phrases.Copy(1, min(phrases.len, 3) + 1)
		big = 0
	D["pop_q"] = big ? "big" : "small"
	for(var/i = 1 to q.len)
		D[big ? "pop_q[i - 1]" : "pop_s[i - 1]"] = q[i]
	D["pop_cap"] = req["caption"]
	pts = null
	if(req["before"] && req["after"])
		var/arrow = "→"
		for(var/list/ab in G["pts_sizes"])
			var/a = ab[1]
			var/b = ab[2]
			var/ss = geo["ss"]
			var/aw = GTextW(req["before"], "reg", PxAt(a)) / ss
			var/rw = GTextW(arrow, "hint", PxAt(a)) / ss
			var/bw = GTextW(req["after"], "bold", PxAt(b)) / ss
			var/total = aw + G["pts_gap"] + rw + G["pts_gap"] + bw
			pts = list(a, b, aw, rw, bw, total)
			if(total <= PopRoom(G["pts_y"], b))
				break
		D["pop_b[pts[1]]"] = req["before"]
		D["pop_a[pts[1]]"] = arrow
		D["pop_f[pts[2]]"] = req["after"]
	D["pop_lbl0"] = req["no"] ? req["no"] : "Cancel"
	D["pop_lbl1"] = req["yes"] ? req["yes"] : "Confirm"
	return D

/datum/gameui_state/popup/proc/PopPlacePoints()
	if(!pts)
		return
	var/list/G = doc["popup"]
	var/x = G["mid"] - pts[6] / 2
	var/list/at = list("pop:b[pts[1]]" = x, "pop:a[pts[1]]" = x + pts[3] + G["pts_gap"], "pop:f[pts[2]]" = x + pts[3] + G["pts_gap"] + pts[4] + G["pts_gap"])
	var/ss = geo["ss"]
	for(var/id in at)
		var/atom/movable/gameui_piece/T = FirstOf(id)
		if(!T || T.hidden)
			continue
		T.fx = round((GameUIRoundHalfEven(at[id]) + DX(T.it["anchor"])) * ss + 0.5)
		T.icx = T.fx + T.fw / 2
		Place(T)

/datum/gameui_state/popup/proc/PopKey(k)
	if(busy)
		return 1
	switch(k)
		if("LEFT")
			PopSelect(0)
		if("RIGHT")
			PopSelect(1)
		if("RETURN")
			PopPress(sel["pop"])
		if("ESCAPE")
			PopAnswer(0)
	return 1

/datum/gameui_state/popup/proc/PopSelect(row)
	if(sel["pop"] == row)
		return
	SelectNow("pop", row)
	FocusOn("pop_f", row)

/datum/gameui_state/popup/proc/PopPress(row)
	PopSelect(row)
	PressFx("pop", 1)
	busy = 1
	spawn(2)
		if(open)
			PressFx("pop", 0)
	spawn(3)
		busy = 0
		PopAnswer(row)

/datum/gameui_state/popup/proc/PopMouse(atom/movable/gameui_piece/P, act)
	if(busy || P.role != "hit" || P.lid != "pop_f" || P.shown != 1)
		return
	switch(act)
		if("hover")
			PopSelect(P.row)
		if("down")
			PopSelect(P.row)
			pressed = "pop:[P.row]"
			PressFx("pop", 1)
		if("click")
			pressed = null
			PressFx("pop", 0)
			PopAnswer(P.row)

/datum/gameui_state/popup/Release()
	pressed = null
	if(open)
		PressFx("pop", 0)

/datum/gameui_state/popup/proc/PopAnswer(row)
	if(!open)
		return
	var/list/r = req
	PopClose()
	var/target = r["target"]
	var/pname = r["proc"]
	if(target && pname)
		spawn(0)
			call(target, pname)(parent, row == 1, r)

/datum/gameui_state/popup/proc/PopClose()
	if(!open)
		return
	open = 0
	pressed = null
	var/longest = 0
	for(var/atom/movable/gameui_piece/P in pieces)
		if(P.shown)
			longest = max(longest, Exit(P, "close", 0))
	parent.PopupHints(0)
	var/tok = ++close_token
	var/list/old = pieces
	spawn(round(longest, 1) + 2)
		if(tok == close_token)
			for(var/atom/movable/gameui_piece/P in old)
				C.screen -= P
	Log("popup close")

/datum/gameui_state/popup/proc/PopDismiss()
	if(!open)
		return
	open = 0
	for(var/atom/movable/gameui_piece/P in pieces)
		C.screen -= P
	parent.PopupHints(0)
