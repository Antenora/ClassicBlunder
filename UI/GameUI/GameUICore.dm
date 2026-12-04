var/global/list/gameui_screens
var/global/list/gameui_docs = list()

/proc/GameUIScreen(id)
	if(!gameui_screens)
		gameui_screens = list()
		for(var/T in typesof(/datum/gameui_screen) - /datum/gameui_screen)
			var/datum/gameui_screen/S = new T
			if(S.id)
				gameui_screens[S.id] = S
	return gameui_screens[id]

/proc/GameUIDoc(id)
	if(!gameui_docs[id])
		var/datum/gameui_screen/S = GameUIScreen(id)
		if(!S)
			return null
		var/text = S.Manifest()
		if(!text)
			return null
		gameui_docs[id] = json_decode(text)
	return gameui_docs[id]

/proc/GameUINum(v, d = 0)
	if(isnull(v))
		return d
	return v

/proc/GameUIRoundHalfEven(x)
	var/f = round(x)
	var/d = x - f
	if(d > 0.5 + 1e-9)
		return f + 1
	if(d < 0.5 - 1e-9)
		return f
	return (f % 2) ? f + 1 : f

/proc/GameUIMod(a, p)
	return ((a % p) + p) % p

/proc/GameUIEase(e)
	switch(e)
		if("linear")
			return LINEAR_EASING
		if("quad_out")
			return QUAD_EASING | EASE_OUT
		if("quad_in")
			return QUAD_EASING | EASE_IN
		if("quad_inout")
			return QUAD_EASING
		if("cubic_out")
			return CUBIC_EASING | EASE_OUT
		if("cubic_in")
			return CUBIC_EASING | EASE_IN
		if("cubic_inout")
			return CUBIC_EASING
		if("back_out")
			return BACK_EASING | EASE_OUT
		if("back_in")
			return BACK_EASING | EASE_IN
		if("sine_out")
			return SINE_EASING | EASE_OUT
		if("sine_in")
			return SINE_EASING | EASE_IN
		if("sine_inout")
			return SINE_EASING
		if("circ_out")
			return CIRCULAR_EASING | EASE_OUT
	return CUBIC_EASING | EASE_OUT

/proc/GameUIScaleFor(W, H)
	var/raw = min(W / GAMEUI_DESIGN_W, H / GAMEUI_DESIGN_H)
	for(var/c in list(4 / 3, 1))
		if(c >= raw - 1e-9 && W / c >= GAMEUI_MIN_W - 0.01 && H / c >= GAMEUI_MIN_H - 0.01)
			return c
	return raw

/datum/gameui_screen
	var/id

/datum/gameui_screen/proc/Manifest()
	return null

/datum/gameui_screen/proc/LiveData(client/C)
	return list()

/datum/gameui_screen/proc/Confirm(client/C, datum/gameui_state/S, lid, row)
	return 0

/datum/gameui_screen/proc/Opened(client/C, datum/gameui_state/S)

/datum/gameui_screen/proc/Closed(client/C, datum/gameui_state/S)

/datum/gameui_screen/proc/Prepare(client/C, datum/gameui_state/S)

/datum/gameui_screen/proc/Key(client/C, datum/gameui_state/S, k)
	return 0

/datum/gameui_screen/proc/Mouse(client/C, datum/gameui_state/S, atom/movable/gameui_piece/P, act)
	return 0

/datum/gameui_screen/proc/AfterLive(client/C, datum/gameui_state/S, changed)

/atom/movable/gameui_piece
	plane = GAMEUI_PLANE
	layer = 1
	appearance_flags = PIXEL_SCALE
	mouse_opacity = 0
	var/tmp/datum/gameui_state/st
	var/tmp/list/it
	var/tmp/kind = "art"
	var/tmp/group
	var/tmp/role
	var/tmp/lid
	var/tmp/row = -1
	var/tmp/fx = 0
	var/tmp/fy = 0
	var/tmp/fw = 0
	var/tmp/fh = 0
	var/tmp/ox = 0
	var/tmp/oy = 0
	var/tmp/rest_alpha = 255
	var/tmp/sel_alpha = 0
	var/tmp/mo = 0
	var/tmp/shown = 0
	var/tmp/token = 0
	var/tmp/enter_end = 0
	var/tmp/hidden = 0
	var/tmp/chev = 0
	var/tmp/gauge_shift = 0
	var/tmp/gauge_full
	var/tmp/gauge_mask
	var/tmp/gauge_cut
	var/tmp/gauge_slot = 0

/atom/movable/gameui_piece/MouseEntered(location, control, params)
	if(st)
		st.Hover(src)

/atom/movable/gameui_piece/MouseDown(location, control, params)
	if(st && st.C && st.C.GameUICardMouse(src, params))
		return
	if(st)
		st.Down(src)

/atom/movable/gameui_piece/Click(location, control, params)
	if(params && findtext(params, "right=1"))
		if(st && st.C)
			st.C.GameUICardRight(src, params)
		return
	if(st)
		st.Clicked(src)

/atom/movable/gameui_hud_hider
	plane = HUD_PLANE
	appearance_flags = PLANE_MASTER
	screen_loc = "1,1"
	mouse_opacity = 0

/atom/movable/gameui_plane_master
	plane = GAMEUI_PLANE
	appearance_flags = PLANE_MASTER
	screen_loc = "1,1"

/client/var/tmp/datum/gameui_state/gameui

/client/proc/GameUI()
	if(!gameui)
		gameui = new /datum/gameui_state(src)
	return gameui

/client/proc/GameUIViewChanged()
	var/datum/gameui_state/S = GameUI()
	S.ReadGeometry()
	if(S.open)
		S.Layout(1)
		if(S.popup && S.popup.open)
			S.popup.PopRelayout()

/client/MouseUp(object, location, control, params)
	if(gameui && gameui.pressed)
		gameui.Release()
	if(gameui && gameui.popup && gameui.popup.pressed)
		gameui.popup.Release()
	return ..()

/datum/gameui_state
	var/client/C
	var/datum/gameui_screen/screen
	var/list/doc
	var/open = 0
	var/list/pieces = list()
	var/list/sel = list()
	var/list/vis = list()
	var/pressed
	var/list/geo
	var/geo_key
	var/laid_key
	var/list/data = list()
	var/blur_prior = 0
	var/blur_token = 0
	var/close_token = 0
	var/web_hidden = 0
	var/atom/movable/gameui_hud_hider/hud
	var/atom/movable/gameui_plane_master/pm
	var/list/remember = list()
	var/list/log = list()
	var/events = 0
	var/live_loop = 0

/datum/gameui_state/New(client/c)
	C = c

/datum/gameui_state/proc/Log(t)
	events++
	log += "[events] t=[world.time] [t]"
	if(log.len > 300)
		log.Cut(1, 101)

/datum/gameui_state/proc/Sizes(ctl, prop = "size", sep = "x")
	var/list/p = splittext(winget(C, ctl, prop), sep)
	if(p.len < 2)
		return list(0, 0)
	return list(text2num(p[1]), text2num(p[2]))

/datum/gameui_state/proc/ReadGeometry()
	if(!C)
		return
	var/list/vt = C.PanelViewTiles()
	var/vw = vt[1] * world.icon_size
	var/vh = vt[2] * world.icon_size
	var/list/ps = Sizes("mapwindow")
	var/list/cs = Sizes("mapwindow.map")
	var/list/cp = Sizes("mapwindow.map", "pos", ",")
	var/z = text2num(winget(C, "mapwindow.map", "zoom"))
	var/wm = winget(C, "mainwindow", "macro")
	if(wm && wm != GAMEUI_MACRO_SET)
		game_macro = wm
	if(!vw || !vh || !cs[1] || !cs[2])
		return
	var/zs = (z > 0) ? z : min(cs[1] / vw, cs[2] / vh)
	var/ox = cp[1] + (cs[1] - vw * zs) / 2
	var/oy = cp[2] + (cs[2] - vh * zs) / 2
	var/x0 = max(0, -ox / zs)
	var/y0 = max(0, -oy / zs)
	var/x1 = min(vw, (ps[1] - ox) / zs)
	var/y1 = min(vh, (ps[2] - oy) / zs)
	var/list/g = list()
	g["vw"] = vw
	g["vh"] = vh
	g["vis_x"] = round(x0 + 0.5)
	g["vis_y"] = round(y0 + 0.5)
	g["mw"] = round(x1 - x0 + 0.5)
	g["mh"] = round(y1 - y0 + 0.5)
	g["zoom"] = zs
	g["W"] = round(g["mw"] * zs + 0.5)
	g["H"] = round(g["mh"] * zs + 0.5)
	g["pane"] = "[ps[1]]x[ps[2]]"
	g["control"] = "[cs[1]]x[cs[2]]@[cp[1]],[cp[2]]"
	if(g["W"] < 1 || g["H"] < 1)
		return
	geo = g
	geo_key = "[vw]x[vh]:[g["vis_x"]],[g["vis_y"]]:[g["mw"]]x[g["mh"]]:[zs]"
	Log("geometry [geo_key] W=[g["W"]] H=[g["H"]]")

/datum/gameui_state/proc/Factor()
	if(!geo)
		ReadGeometry()
	if(!geo || !doc)
		return 0
	var/W = geo["W"]
	var/H = geo["H"]
	var/s = ScaleNow(W, H)
	var/set_name = SetFor(s)
	var/list/sets = doc["sets"]
	var/list/S = sets[set_name]
	var/ss = S["scale"]
	var/rw
	var/rh
	if(s == 1)
		rw = W
		rh = H
	else
		rw = GameUIRoundHalfEven(W / s)
		rh = GameUIRoundHalfEven(H / s)
	geo["s"] = s
	geo["set"] = set_name
	geo["ss"] = ss
	geo["period"] = S["period"]
	geo["step"] = S["step"]
	geo["rw"] = rw
	geo["rh"] = rh
	geo["ex"] = rw - GAMEUI_DESIGN_W
	geo["ey"] = rh - GAMEUI_DESIGN_H
	geo["FW"] = (ss == 1) ? rw : GameUIRoundHalfEven(rw * ss)
	geo["FH"] = (ss == 1) ? rh : GameUIRoundHalfEven(rh * ss)
	geo["t"] = s / (ss * geo["zoom"])
	geo["dyc"] = CenterShare(rh)
	return 1

/datum/gameui_state/proc/ScaleNow(W, H)
	return GameUIScaleFor(W, H)

/datum/gameui_state/proc/SetFor(s)
	return (s == 1) ? "1080" : "1440"

/datum/gameui_state/proc/CenterShare(rh)
	var/ey = rh - GAMEUI_DESIGN_H
	if(ey >= 0)
		return round(ey / 2)
	var/list/gb = doc["group_box"]
	var/top = gb[1]
	var/tall = gb[2]
	var/tb = doc["top_band"]
	var/above = top - tb
	var/below = GAMEUI_DESIGN_H - (top + tall)
	var/share = (above > 0 && below > 0) ? GameUIRoundHalfEven(ey * above / (above + below)) : round(ey / 2)
	return max(tb + 4 - top, min(share, rh - 3 - (top + tall)))

/datum/gameui_state/proc/DX(a)
	switch(copytext(a, 1, 2))
		if("C")
			return round(geo["ex"] / 2)
		if("R")
			return geo["ex"]
	return 0

/datum/gameui_state/proc/DY(a)
	switch(copytext(a, 2, 3))
		if("C")
			return geo["dyc"]
		if("B")
			return geo["ey"]
	return 0

/datum/gameui_state/proc/Variant(list/vl, anchor)
	var/P = geo["period"]
	var/Q = geo["step"]
	var/dx = DX(anchor)
	var/dy = DY(anchor)
	var/kx = GameUIMod(dx, P)
	var/ky = GameUIMod(dy, P)
	var/mx = (dx - kx) / P
	var/my = (dy - ky) / P
	var/list/v
	if(vl.len == 1)
		v = vl[1]
		return list(v[1], v[2] + dx, v[3] + dy)
	v = vl[ky * P + kx + 1]
	return list(v[1], v[2] + Q * mx, v[3] + Q * my)

/datum/gameui_state/proc/VariantIndex(anchor)
	var/P = geo["period"]
	return GameUIMod(DY(anchor), P) * P + GameUIMod(DX(anchor), P) + 1

/datum/gameui_state/proc/AtFinal(x, y)
	if(geo["ss"] == 1)
		return list(round(x + 0.5), round(y + 0.5))
	return list(GameUIRoundHalfEven(round(x + 0.5) * geo["ss"]), GameUIRoundHalfEven(round(y + 0.5) * geo["ss"]))

/datum/gameui_state/proc/Scaled(d)
	var/v = d * geo["ss"]
	return (v >= 0) ? round(v + 0.5) : -round(-v + 0.5)

/datum/gameui_state/proc/ScreenLoc(fx, fy, w, h)
	var/t = geo["t"]
	var/left
	var/bottom
	if(abs(t - 1) < 1e-6)
		left = geo["vis_x"] + fx
		bottom = geo["vh"] - (geo["vis_y"] + fy) - h
	else
		var/cx = geo["vw"] / 2
		var/cy = geo["vh"] / 2
		left = cx + (geo["vis_x"] + t * fx - cx) / t
		var/top = cy + ((geo["vh"] - geo["vis_y"]) - t * fy - cy) / t
		bottom = top - h
	left = round(left + 0.5)
	bottom = round(bottom + 0.5)
	return "1:[left],1:[bottom]"

/datum/gameui_state/proc/Shown(list/it)
	var/cond = it["show"]
	if(!cond)
		return 1
	var/neg = (copytext(cond, 1, 2) == "!")
	if(neg)
		cond = copytext(cond, 2)
	var/eq = findtext(cond, "=")
	var/ok
	if(eq)
		ok = ("[data[copytext(cond, 1, eq)]]" == copytext(cond, eq + 1))
	else
		var/v = data[cond]
		ok = !isnull(v) && v != 0 && v != ""
	return neg ? !ok : ok

/datum/gameui_state/proc/Open(id)
	if(open || !C || !C.mob)
		return
	var/list/d = GameUIDoc(id)
	if(!d)
		return
	if(screen && screen.id != id)
		ClearPieces()
	screen = GameUIScreen(id)
	doc = d
	if(!Factor())
		return
	var/list/L = doc["list"]
	if(L)
		var/lid = L["id"]
		var/start = GameUINum(remember[id], GameUINum(L["start"], 0))
		sel[lid] = start
		vis[lid] = start
	ListsInit()
	open = 1
	close_token++
	pressed = null
	screen.Prepare(C, src)
	data = screen.LiveData(C)
	if(!pieces.len)
		Build()
	Layout()
	for(var/atom/movable/gameui_piece/Q in pieces)
		if(Q.role == "cursor")
			CursorAt(Q)
	ApplyLive()
	Shell(1)
	var/longest = 0
	for(var/atom/movable/gameui_piece/P in pieces)
		if(!(P in C.screen))
			C.screen += P
		if(P.hidden)
			continue
		longest = max(longest, Enter(P, "open", 0))
		if(P.kind == "gauge")
			GaugeFill(P)
	KeysToMenu()
	screen.Opened(C, src)
	LiveLoop()
	Log("open [id] set=[geo["set"]] s=[geo["s"]] t=[geo["t"]] end=[longest]")

/datum/gameui_state/proc/Close(fast = 0)
	if(!open)
		return
	if(C)
		C.GameUICardClose()
	if(popup && popup.open)
		popup.PopDismiss()
	open = 0
	pressed = null
	var/list/L = doc["list"]
	if(L)
		remember[screen.id] = sel[L["id"]]
	var/longest = 0
	for(var/atom/movable/gameui_piece/P in pieces)
		if(P.shown)
			longest = max(longest, Exit(P, "close", 0))
	Shell(0)
	KeysToGame()
	screen.Closed(C, src)
	var/tok = ++close_token
	spawn(round(longest, 1) + 2)
		if(tok == close_token && !open)
			ReleasePieces()
	Log("close [screen.id] end=[longest]")

/datum/gameui_state/proc/ReleasePieces()
	for(var/atom/movable/gameui_piece/P in pieces)
		C.screen -= P

/datum/gameui_state/proc/ClearPieces()
	for(var/atom/movable/gameui_piece/P in pieces)
		C.screen -= P
		P.st = null
	pieces = list()
	laid_key = null

/datum/gameui_state/proc/Go(id)
	if(!open || !screen || id == screen.id)
		return
	if(C)
		C.GameUICardClose()
	var/list/d = GameUIDoc(id)
	if(!d)
		return
	var/from = screen.id
	var/list/keep = list()
	var/list/claim = list()
	for(var/list/ci in d["items"])
		if(ci["share"])
			claim[ci["share"]] = 1
	for(var/atom/movable/gameui_piece/P in pieces)
		var/share = P.it["share"]
		if(share && P.shown == 1 && claim[share])
			if(!keep[share])
				keep[share] = list()
			keep[share] += P
		else if(P.shown && !(P.it["shell"]) && P.kind != "master")
			Exit(P, "out", 0)
	var/list/old = pieces
	spawn(6)
		for(var/atom/movable/gameui_piece/P in old)
			if(!(P in pieces))
				C.screen -= P
	pieces = list()
	laid_key = null
	screen = GameUIScreen(id)
	doc = d
	Factor()
	ListsInit()
	screen.Prepare(C, src)
	data = screen.LiveData(C)
	Build()
	for(var/list/it in doc["items"])
		if(it["share"] && keep[it["share"]])
			ipieces[it["id"]] = keep[it["share"]]
	Layout()
	ApplyLive()
	var/off = GameUINum(doc["in_after"], 0.6)
	for(var/atom/movable/gameui_piece/P in pieces)
		C.screen += P
		if(!P.hidden)
			Enter(P, "in", off)
	KeysToMenu()
	Log("go [from]->[id]")

/datum/gameui_state/proc/Back()
	var/b = doc["back"]
	if(b)
		Go(b)
	else
		Close()

/datum/gameui_state/proc/Key(k)
	Log("key [k] open=[open]")
	if(!open)
		return
	if(popup && popup.open)
		popup.PopKey(k)
		return
	if(screen.Key(C, src, k))
		return
	var/list/L = doc["list"]
	var/lid = L ? L["id"] : null
	switch(k)
		if("UP")
			if(lid)
				Select(lid, sel[lid] - 1, "key")
		if("DOWN")
			if(lid)
				Select(lid, sel[lid] + 1, "key")
		if("RETURN")
			if(lid)
				PressFx(lid, 1)
				var/list/T = L["timing"]
				var/hold = GameUINum(T["confirm_hold"], 0.5)
				spawn(max(1, hold))
					if(open && doc["list"] && doc["list"]["id"] == lid)
						PressFx(lid, 0)
				spawn(hold)
					if(open)
						Confirm(lid)
		if("ESCAPE")
			Back()

/datum/gameui_state/proc/Confirm(lid)
	var/row = sel[lid]
	Log("confirm [lid] [row]")
	if(!screen.Confirm(C, src, lid, row))
		Deny(lid)

/datum/gameui_state/proc/Hover(atom/movable/gameui_piece/P)
	if(open && screen.Mouse(C, src, P, "hover"))
		return
	if(!open || P.role != "hit" || P.shown != 1 || pressed)
		return
	Select(P.lid, P.row, "hover")

/datum/gameui_state/proc/Down(atom/movable/gameui_piece/P)
	if(open && screen.Mouse(C, src, P, "down"))
		return
	if(!open || P.role != "hit" || P.shown != 1)
		return
	Log("down [P.lid] [P.row]")
	if(sel[P.lid] != P.row)
		Select(P.lid, P.row, "down")
	pressed = "[P.lid]:[P.row]"
	PressFx(P.lid, 1)

/datum/gameui_state/proc/Clicked(atom/movable/gameui_piece/P)
	if(open && screen.Mouse(C, src, P, "click"))
		return
	if(!open || P.role != "hit" || P.shown != 1)
		return
	Log("click [P.lid] [P.row]")
	if(sel[P.lid] == P.row)
		Confirm(P.lid)

/datum/gameui_state/proc/Release()
	var/list/parts = splittext(pressed, ":")
	pressed = null
	if(open && ListDoc(parts[1]))
		PressFx(parts[1], 0)

/datum/gameui_state/proc/Shell(on)
	blur_token++
	ShellHud(on)
	ShellBlur(on)
	ShellWeb(on)

/datum/gameui_state/proc/ShellHud(on)
	var/list/H = doc["shell"]["hud"]
	C.GameUIHudMenu(on, H)
	var/tok = blur_token
	if(!hud)
		hud = new
	if(on)
		if(!(hud in C.screen))
			hud.alpha = 255
			C.screen += hud
		animate(hud, alpha = 0, time = GameUINum(H["t_in"], 1))
		return
	animate(hud, alpha = 255, time = GameUINum(H["t_out"], 1.5))
	spawn(round(GameUINum(H["t_out"], 1.5), 1) + 1)
		if(tok == blur_token && !open)
			C.screen -= hud

/datum/gameui_state/proc/ShellBlur(on)
	var/list/B = doc["shell"]["blur"]
	var/tok = blur_token
	if(on)
		if(C.client_plane_master)
			if(C.cpm_blur_size != B["size"])
				blur_prior = C.cpm_blur_size
				C.cpm_blur_size = B["size"]
				CpmApply(C)
				for(var/F in BlurFilters())
					F:size = 0
			for(var/F in BlurFilters())
				animate(F, size = B["size"], time = GameUINum(B["t_in"], 2), easing = GameUIEase(B["e_in"]))
		return
	for(var/F in BlurFilters())
		animate(F, size = blur_prior, time = GameUINum(B["t_out"], 1.5), easing = GameUIEase(B["e_out"]))
	spawn(round(GameUINum(B["t_out"], 1.5), 1) + 1)
		if(tok == blur_token && !open && C.cpm_blur_size != blur_prior)
			C.cpm_blur_size = blur_prior
			if(C.client_plane_master)
				CpmApply(C)

/datum/gameui_state/proc/ShellWeb(on)
	var/list/sh = doc["shell"]
	var/tok = blur_token
	if(on)
		spawn(GameUINum(sh["web_d"], 0))
			if(open && !web_hidden && tok == blur_token)
				web_hidden = 1
				C.HideWebOverlays()
		return
	spawn(round(GameUINum(sh["hud"]["t_out"], 1.5), 1) + 1)
		if(tok == blur_token && !open && web_hidden)
			web_hidden = 0
			C.RestoreWebOverlays()

/datum/gameui_state/proc/BlurFilters()
	. = list()
	for(var/obj/O in list(C.client_plane_master, C.fxplane_master, C.fxnb_master))
		if(!O.filters)
			continue
		for(var/i = 1 to length(O.filters))
			var/F = O.filters[i]
			if(F:type == "blur")
				. += F

/datum/gameui_state/proc/LiveLoop()
	if(live_loop)
		return
	live_loop = 1
	spawn(10)
		while(open && C)
			var/list/nd = screen.LiveData(C)
			if(json_encode(StripMobs(nd)) != json_encode(StripMobs(data)))
				data = nd
				ApplyLive(1)
			sleep(10)
		live_loop = 0

/datum/gameui_state/proc/StripMobs(list/d)
	var/list/out = list()
	for(var/k in d)
		var/v = d[k]
		if(islist(v))
			var/list/m = v
			var/list/c = m.Copy()
			c -= "mob"
			out[k] = c
		else
			out[k] = v
	return out
