var/global/list/gameui_icon_sizes = list()

/datum/gameui_state/proc/Bind(key)
	if(!data || !key)
		return null
	var/list/p = splittext(key, ".")
	if(p.len == 1)
		return data[p[1]]
	var/list/m = data[p[1]]
	if(!islist(m))
		return null
	return m[p[2]]

/datum/gameui_state/proc/ApplyLive(changed = 0)
	for(var/atom/movable/gameui_piece/P in pieces)
		var/list/it = P.it
		var/hid = !Shown(it)
		if(!hid && P.kind == "text")
			var/val = Bind(it["live_text"]["bind"])
			if(isnull(val) || !length("[val]"))
				hid = 1
			else
				SetText(P, "[val]")
		if(!hid && P.kind == "gauge")
			SetGauge(P, changed)
		if(!hid && P.kind == "fig")
			SetFigure(P)
		if(!hid && P.kind == "part" && !PartApply(P))
			hid = 1
		var/was = P.hidden
		P.hidden = hid
		if(changed && open)
			if(hid && P.shown)
				P.token++
				P.mouse_opacity = 0
				animate(P, alpha = 0, time = 1.2)
				P.shown = 0
			else if(!hid && was)
				P.token++
				if(P.mo)
					P.mouse_opacity = P.mo
				P.transform = null
				animate(P, alpha = RestAlpha(P), time = 1.6)
				P.shown = 1
		else if(hid)
			animate(P)
			P.alpha = 0
			P.shown = 0
	PartsAfterLive(changed)

/datum/gameui_state/proc/TextW(t, role, px, track)
	var/list/A = doc["adv"][geo["set"]]
	var/list/R = A ? A[role] : null
	var/list/W = R ? R["[px]"] : null
	var/n = length(t)
	if(!W)
		return n * px * 0.6
	var/w = 0
	for(var/i = 1 to n)
		var/c = text2ascii(t, i)
		if(c >= 32 && c <= 126)
			w += W[c - 31]
		else
			w += W[46]
	return w + track * max(0, n - 1)

/datum/gameui_state/proc/SetText(atom/movable/gameui_piece/P, txt)
	var/list/L = P.it["live_text"]
	var/set_name = geo["set"]
	var/ss = geo["ss"]
	var/role = L["role"]
	var/px = L["px"][set_name]
	var/track = GameUINum(L["track"], 0) * ss
	var/list/fit = L["fit"]
	if(fit)
		var/room = fit["room"] * ss
		if(fit["room_bind"] && isnum(data[fit["room_bind"]]))
			room = data[fit["room_bind"]] * ss
		var/list/rooms = fit["rooms"]
		var/list/sizes = fit["sizes"][set_name]
		var/ok = 0
		var/ci = 0
		for(var/cand in sizes)
			ci++
			if(TextW(txt, role, cand, track) <= ((rooms && rooms.len >= ci) ? rooms[ci] * ss : room))
				px = cand
				ok = 1
				break
		if(!ok)
			px = sizes[sizes.len]
			if(fit["ellipsis"])
				while(length(txt) > 1 && TextW("[txt]...", role, px, track) > room)
					txt = copytext(txt, 1, length(txt))
				txt = "[txt]..."
	var/fam = doc["fonts"][role]
	var/list/met = doc["metrics"]
	var/mh = round(px * met["box"] + 0.5) + 4
	var/dx = DX(P.it["anchor"])
	var/dy = DY(P.it["anchor"])
	var/x = (L["x"] + dx) * ss
	var/w = L["w"] * ss
	var/cy = (L["cy"] + dy) * ss
	var/bottom = cy + met["cap"] * px / 2 + met["desc"] * px
	var/al = L["align"]
	if(al == "left")
		w = max(w, TextW(txt, role, px, track) + 24)
	var/color = L["color"]
	if(L["color_neutral"] && data["notice_neutral"])
		color = L["color_neutral"]
	P.fx = round(x + 0.5)
	P.fw = round(w + 0.5)
	P.fy = round(bottom + 0.5) - mh
	P.fh = mh
	P.bx = P.fx
	P.by = P.fy
	P.icx = P.fx + P.fw / 2
	P.icy = P.fy + P.fh / 2
	P.maptext_width = P.fw
	P.maptext_height = mh
	var/ol = L["outline"] ? L["outline"][set_name] : 0
	P.maptext = "<span style=\"font-family:'[fam]'; font-size:[px * 0.75]pt; color:[color]; text-align:[al];[ol ? " -dm-text-outline:[ol]px #1b2550;" : ""]\">[html_encode(txt)]</span>"
	Place(P)

/datum/gameui_state/proc/GaugeShift(atom/movable/gameui_piece/P)
	var/list/G = P.it["live_gauge"]
	var/v = Bind(G["bind"])
	if(!isnum(v))
		v = 0
	if(v <= 0)
		return -1
	return GameUIRoundHalfEven((1 - min(1, v)) * G["len"][geo["set"]])

/datum/gameui_state/proc/GaugeRest(atom/movable/gameui_piece/P)
	var/shift = P.gauge_shift
	if(shift < 0)
		P.icon = P.gauge_full
		P.filters = filter(type = "alpha", icon = P.gauge_mask, x = -(P.fw + 2))
		return
	if(shift == 0)
		P.filters = null
		P.icon = P.gauge_full
		return
	var/list/cuts = doc["cuts"][P.art_key]
	var/ck = cuts ? cuts["[shift]"] : null
	if(ck)
		P.filters = null
		P.icon = GameUIArt(ck)
		return
	P.icon = P.gauge_full
	P.filters = filter(type = "alpha", icon = P.gauge_mask, x = -shift)

/datum/gameui_state/proc/SetGauge(atom/movable/gameui_piece/P, changed)
	P.gauge_shift = GaugeShift(P)
	if(changed || P.shown == 1)
		GaugeRest(P)
		return
	P.icon = P.gauge_full
	P.filters = filter(type = "alpha", icon = P.gauge_mask, x = -(P.fw + 2))

/datum/gameui_state/proc/GaugeFill(atom/movable/gameui_piece/P)
	var/list/fx = doc["gauge_fx"]
	var/slot = 0
	var/list/it = P.it
	if(findtext(it["live_gauge"]["bind"], "p") == 1)
		slot = text2num(copytext(it["live_gauge"]["bind"], 2, 3))
	var/d = GameUINum(fx["d"], 2.6) + GameUINum(fx["slot_d"], 0.36) * slot
	var/t = GameUINum(fx["t"], 1.6)
	var/tok = P.token
	var/target = P.gauge_shift
	P.icon = P.gauge_full
	P.filters = filter(type = "alpha", icon = P.gauge_mask, x = -(P.fw + 2))
	if(target < 0)
		return
	spawn(d)
		if(P && P.token == tok && length(P.filters))
			animate(P.filters[1], x = -target, time = t, easing = GameUIEase(fx["e"]))
			sleep(round(t, 1) + 1)
			if(P && P.token == tok && open)
				GaugeRest(P)

/proc/GameUIIconSize(f)
	var/k = "[f]"
	if(!gameui_icon_sizes[k])
		var/icon/I = icon(f)
		gameui_icon_sizes[k] = list(I.Width(), I.Height())
	return gameui_icon_sizes[k]

/datum/gameui_state/proc/SetFigure(atom/movable/gameui_piece/P)
	var/slot = GameUINum(P.it["slot"], 0)
	var/list/m = data["p[slot]"]
	P.vis_contents.Cut()
	if(!islist(m))
		return
	var/mob/O = m["mob"]
	if(!O)
		return
	var/list/sz = O.icon ? GameUIIconSize(O.icon) : list(32, 32)
	var/iw = sz[1]
	var/ih = sz[2]
	var/mult = P.mult
	var/obj/D = new
	D.appearance = O.appearance
	D.dir = SOUTH
	D.screen_loc = null
	D.plane = FLOAT_PLANE
	D.layer = FLOAT_LAYER
	D.pixel_x = 0
	D.pixel_y = 0
	D.pixel_w = 0
	D.pixel_z = 0
	D.filters = null
	D.alpha = 255
	D.mouse_opacity = 0
	D.maptext = null
	D.appearance_flags = PIXEL_SCALE | KEEP_TOGETHER
	D.transform = matrix(mult, 0, 0, 0, mult, (mult - 1) * ih / 2)
	P.vis_contents += D
	P.fw = iw
	P.fh = ih
	P.fx = round(P.bx - iw / 2 + 0.5)
	P.fy = P.by - ih
	P.icx = P.fx + iw / 2
	P.icy = P.fy + ih / 2
	Place(P)
