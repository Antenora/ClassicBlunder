var/global/list/gameui_icon_ink = list()

/datum/gameui_state/proc/PartLayout(list/it, list/have)
	switch(it["part"])
		if("hit")
			return PartHit(it, have)
		if("follow")
			return PartFollow(it, have)
		if("thumb", "gicon", "worn", "portrait", "screen")
			var/atom/movable/gameui_piece/P = Reuse(have, 1, it, "part")
			P.icon = null
			Uncarry(P)
			return list(P)
	return list()

/datum/gameui_state/proc/PartVariant(list/v4, anchor)
	var/list/vl = list()
	for(var/list/b in v4)
		vl += list(list(null, b[3], b[4]))
	var/list/vv = Variant(vl, anchor)
	var/list/b0 = v4[(v4.len == 1) ? 1 : VariantIndex(anchor)]
	return list(vv[2], vv[3], b0[1], b0[2])

/datum/gameui_state/proc/PartHit(list/it, list/have)
	var/list/r = PartVariant(it["hitv"][geo["set"]], it["anchor"])
	var/atom/movable/gameui_piece/H = Reuse(have, 1, it, "hit")
	H.icon = GameUIBlankIcon(r[3], r[4])
	H.fx = r[1]
	H.fy = r[2]
	H.fw = r[3]
	H.fh = r[4]
	H.icx = H.fx + H.fw / 2
	H.icy = H.fy + H.fh / 2
	Place(H)
	return list(H)

/datum/gameui_state/proc/PartFollow(list/it, list/have)
	var/list/fa = it["follow_art"][geo["set"]]
	var/atom/movable/gameui_piece/P = Reuse(have, 1, it, "part")
	P.icon = GameUIArt(fa["key"])
	var/list/sz = GameUIArtSize(fa["key"])
	P.fw = sz[1]
	P.fh = sz[2]
	return list(P)

/datum/gameui_state/proc/PartApply(atom/movable/gameui_piece/P)
	switch(P.it["part"])
		if("thumb")
			return PartThumbApply(P)
		if("gicon", "worn", "portrait")
			return PartIconApply(P)
		if("screen")
			return screen.PartApply(C, src, P)
	return 1

/datum/gameui_state/proc/RefFinal(x)
	if(geo["ss"] == 1)
		return round(x + 0.5)
	return GameUIRoundHalfEven(round(x + 0.5) * geo["ss"])

/datum/gameui_state/proc/PartThumbApply(atom/movable/gameui_piece/P)
	var/list/tr = P.it["track"]
	var/list/ts = P.it["thumb"][geo["set"]]
	var/list/sc = data["[tr["list"]]_scroll"]
	if(!islist(sc))
		return 0
	var/top = sc[1]
	var/n = max(1, sc[2])
	var/full = tr["full"]
	var/area = tr["h"] + 6
	var/size = min(1, area / (n * 64))
	var/th = max(ts["ref_h"], GameUIRoundHalfEven((tr["h"] + 4) * size))
	var/start = (tr["mode"] == "first") ? top / n : ((n > full) ? top / (n - full) : 0)
	var/ty = tr["y"] - 2 + GameUIRoundHalfEven((tr["h"] + 4 - th) * start)
	var/h2 = (geo["ss"] == 1) ? th : GameUIRoundHalfEven(th * geo["ss"])
	P.icon = GameUIThumbArt(ts, h2)
	var/dx = DX(P.it["anchor"])
	var/dy = DY(P.it["anchor"])
	P.fx = RefFinal(tr["x"] + dx) - round((ts["w"] - ts["track_w"] + 1) / 2)
	P.fy = RefFinal(ty + dy)
	P.fw = ts["w"]
	P.fh = h2
	P.icx = P.fx + P.fw / 2
	P.icy = P.fy + P.fh / 2
	Place(P)
	return 1

/proc/GameUIThumbArt(list/ts, h)
	var/key = "thumb:[ts["art"]]:[h]"
	if(gameui_built[key])
		return gameui_built[key]
	var/icon/srcicon = icon(GameUIArt(ts["art"]))
	var/W = ts["w"]
	var/SH = ts["h"]
	var/e = ts["end"]
	var/c = e + round((SH - 2 * e) / 2)
	var/icon/out = GameUICanvas(W, h)
	var/icon/topp = icon(srcicon)
	topp.Crop(1, SH - c + 1, W, SH)
	out.Blend(topp, ICON_OVERLAY, 1, h - c + 1)
	var/mid = h - SH + 1
	if(mid > 0)
		var/icon/one = icon(srcicon)
		one.Crop(1, SH - c, W, SH - c)
		one.Scale(W, mid)
		out.Blend(one, ICON_OVERLAY, 1, h - c - mid + 1)
	var/rest = SH - c - 1
	if(rest > 0)
		var/icon/bot = icon(srcicon)
		bot.Crop(1, 1, W, rest)
		out.Blend(bot, ICON_OVERLAY, 1, 1)
	gameui_built[key] = fcopy_rsc(out)
	return gameui_built[key]

/proc/GameUIInk(f, state)
	var/key = "[f]|[state]"
	if(gameui_icon_ink[key])
		return gameui_icon_ink[key]
	if(!f || (!isicon(f) && !isfile(f)))
		return null
	var/icon/I
	if(state && (state in icon_states(f)))
		I = icon(f, state, SOUTH, 1)
	else
		I = icon(f, "", SOUTH, 1)
	gameui_icon_ink[key] = GameUIInkCrop(I)
	return gameui_icon_ink[key]

/proc/GameUIInkCrop(icon/I)
	var/w = I.Width()
	var/h = I.Height()
	var/x1 = w + 1
	var/y1 = h + 1
	var/x2 = 0
	var/y2 = 0
	for(var/y = 1 to h)
		for(var/x = 1 to w)
			var/p = I.GetPixel(x, y)
			if(!p)
				continue
			var/list/rgba = rgb2num(p)
			if(rgba.len >= 4 && rgba[4] == 0)
				continue
			if(x < x1)
				x1 = x
			if(x > x2)
				x2 = x
			if(y < y1)
				y1 = y
			if(y > y2)
				y2 = y
	if(x2 < x1)
		return list(null, 0, 0)
	I.Crop(x1, y1, x2, y2)
	return list(fcopy_rsc(I), x2 - x1 + 1, y2 - y1 + 1)

/proc/GameUIWornInk(f_body, f_item)
	var/key = "worn:[f_body]|[f_item]"
	if(gameui_icon_ink[key])
		return gameui_icon_ink[key]
	var/icon/B = f_body ? icon(f_body, "", SOUTH, 1) : icon('UI/Blank.dmi')
	if(f_item)
		B.Blend(icon(f_item, "", SOUTH, 1), ICON_OVERLAY)
	gameui_icon_ink[key] = GameUIInkCrop(B)
	return gameui_icon_ink[key]

/datum/gameui_state/proc/PartIconApply(atom/movable/gameui_piece/P)
	var/list/it = P.it
	var/srcv = data[it["bind"]]
	if(!srcv)
		P.vis_contents.Cut()
		return 0
	var/list/ink
	if(it["part"] == "worn")
		var/list/wb = srcv
		ink = GameUIWornInk(wb[1], wb[2])
	else if(islist(srcv))
		var/list/sl = srcv
		ink = GameUIInk(sl[1], sl[2])
	else
		ink = GameUIInk(srcv, "")
	if(!ink || !ink[1])
		P.vis_contents.Cut()
		return 0
	var/w = ink[2]
	var/h = ink[3]
	var/list/b = it["box"]
	var/ss = geo["ss"]
	var/dx = DX(it["anchor"])
	var/dy = DY(it["anchor"])
	var/m = 1
	var/left
	var/top
	switch(it["fit"])
		if("fixed2")
			m = 2
		if("top6")
			m = (ss == 1) ? 6 : GameUIRoundHalfEven(6 * ss)
		if("cell")
			m = max(1, round(min(b[3] * ss / w, b[4] * ss / h)))
		if("ink_left")
			m = 1
	if(it["part"] == "worn")
		m = (ss == 1) ? it["mult"] : GameUIRoundHalfEven(it["mult"] * ss)
	if(it["part"] == "portrait")
		m = max(1, round(b[3] * ss / max(w, h)))
	var/cx = (b[1] + dx) * ss
	var/cy = (b[2] + dy) * ss
	switch(it["fit"])
		if("top6")
			left = round(cx - w * m / 2 + 0.5)
			top = RefFinal(b[2] + dy)
		if("cell")
			cx = (b[1] + b[3] / 2 + dx) * ss
			cy = (b[2] + b[4] / 2 + dy) * ss
			left = round(cx - w * m / 2 + 0.5)
			top = round(cy - h * m / 2 + 0.5)
		if("ink_left")
			left = RefFinal(b[1] + dx)
			top = round(cy - h * m / 2 + 0.5)
		else
			left = round(cx - w * m / 2 + 0.5)
			top = round(cy - h * m / 2 + 0.5)
	P.icon = null
	var/obj/D = new
	D.icon = ink[1]
	D.plane = FLOAT_PLANE
	D.layer = FLOAT_LAYER
	D.mouse_opacity = 0
	D.appearance_flags = PIXEL_SCALE | KEEP_TOGETHER
	D.transform = matrix(m, 0, (m - 1) * w / 2, 0, m, (m - 1) * h / 2)
	P.vis_contents.Cut()
	P.vis_contents += D
	P.fx = left
	P.fy = top
	P.fw = w * m
	P.fh = h * m
	P.mult = m
	P.icx = P.fx + P.fw / 2
	P.icy = P.fy + P.fh / 2
	Place(P)
	return 1

/datum/gameui_state/proc/PiecesOf(id)
	var/list/l = ipieces[id]
	return l ? l : list()

/datum/gameui_state/proc/FirstOf(id)
	var/list/l = ipieces[id]
	return (l && l.len) ? l[1] : null

/datum/gameui_state/proc/TextNow(atom/movable/gameui_piece/T)
	if(!T || T.kind != "text")
		return null
	var/list/L = T.it["live_text"]
	var/val = Bind(L["bind"])
	if(isnull(val))
		return null
	return "[val]"

/datum/gameui_state/proc/TextRefW(atom/movable/gameui_piece/T, txt)
	var/list/L = T.it["live_text"]
	var/px = L["px"][geo["set"]]
	return TextW(txt, L["role"], px, GameUINum(L["track"], 0) * geo["ss"]) / geo["ss"]

/datum/gameui_state/proc/PartsAfterLive(changed)
	var/ss = geo["ss"]
	for(var/atom/movable/gameui_piece/P in pieces)
		var/list/it = P.it
		if(P.kind == "text" && it["pivot"])
			var/list/pv = it["pivot"]
			P.icx = (pv[1] + DX(it["anchor"])) * ss
			P.icy = (pv[2] + DY(it["anchor"])) * ss
		if(it["tint"])
			var/c = data[it["tint"]]
			P.color = c ? c : null
	for(var/atom/movable/gameui_piece/P in pieces)
		var/list/f = P.it["follow"]
		if(!f || P.hidden)
			continue
		if(f["text"])
			FollowMark(P, f)
		else if(f["left_of"])
			FollowLeftOf(P, f)
		else if(f["icon"])
			FollowIcon(P, f)
	screen.AfterLive(C, src, changed)

/datum/gameui_state/proc/FollowMark(atom/movable/gameui_piece/P, list/f)
	var/atom/movable/gameui_piece/T = FirstOf(f["text"])
	var/txt = TextNow(T)
	if(!txt)
		return
	var/list/L = T.it["live_text"]
	var/nw = TextRefW(T, txt)
	var/cx = L["x"] + L["w"] / 2
	var/xr = (f["side"] == "l") ? cx - nw / 2 + f["off"] : cx + nw / 2 + f["off"]
	var/list/fa = P.it["follow_art"][geo["set"]]
	var/list/off = fa["off"]
	P.fx = RefFinal(xr + DX(P.it["anchor"])) + off[1]
	P.fy = RefFinal(f["y"] + DY(P.it["anchor"])) + off[2]
	P.icx = P.fx + P.fw / 2
	P.icy = P.fy + P.fh / 2
	Place(P)

/datum/gameui_state/proc/FollowLeftOf(atom/movable/gameui_piece/P, list/f)
	var/atom/movable/gameui_piece/V = FirstOf(f["left_of"])
	var/vt = TextNow(V)
	var/mt = TextNow(P)
	if(!vt || !mt)
		return
	var/list/VL = V.it["live_text"]
	var/right = VL["x"] + VL["w"] - TextRefW(V, vt) - f["gap"]
	var/ss = geo["ss"]
	P.fx = round((right + DX(P.it["anchor"])) * ss - TextRefW(P, mt) * ss + 0.5)
	P.icx = P.fx + P.fw / 2
	Place(P)

/datum/gameui_state/proc/FollowIcon(atom/movable/gameui_piece/P, list/f)
	var/atom/movable/gameui_piece/I = FirstOf(f["icon"])
	if(!I || I.hidden || !I.icon)
		return
	P.fx = I.fx + I.fw + round(f["gap"] * geo["ss"] + 0.5)
	P.icx = P.fx + P.fw / 2
	Place(P)

/datum/gameui_state/proc/PieceContent(atom/movable/gameui_piece/P, changed)
	if(P.kind == "text")
		var/val = Bind(P.it["live_text"]["bind"])
		if(isnull(val) || !length("[val]"))
			return 0
		SetText(P, "[val]")
	if(P.kind == "gauge")
		SetGauge(P, changed)
	if(P.kind == "fig")
		SetFigure(P)
	if(P.kind == "part" && !PartApply(P))
		return 0
	return 1

/datum/gameui_state/proc/Transit(list/nd, list/kinds, list/refresh)
	var/list/od = data
	data = nd
	var/longest = 0
	for(var/atom/movable/gameui_piece/P in pieces)
		var/list/it = P.it
		var/was = (P.shown == 1)
		var/hid = !Shown(it)
		var/before = was ? TransitKey(P, od) : null
		var/same = was && !isnull(before) && before == TransitKey(P, nd)
		if(!hid && !same && !PieceContent(P, 1))
			hid = 1
		var/list/k = kinds[P.group]
		if(hid)
			P.hidden = 1
			if(was)
				longest = max(longest, Exit(P, k ? k[1] : "pout", 0))
			else if(P.shown != 2)
				animate(P)
				P.alpha = 0
				P.shown = 0
			continue
		P.hidden = 0
		if(!was)
			if(P.shown == 2)
				P.shown = 0
			longest = max(longest, Enter(P, k ? k[2] : "pin", 0))
			if(P.kind == "gauge")
				GaugeFill(P)
		else if(refresh && (P.group in refresh) && !same && !isnull(before))
			P.shown = 0
			longest = max(longest, Enter(P, k ? k[3] : "sin", 0))
	PartsAfterLive(1)
	return longest

/datum/gameui_state/proc/TransitKey(atom/movable/gameui_piece/P, list/d)
	var/list/it = P.it
	var/key
	if(it["live_text"])
		key = it["live_text"]["bind"]
	else if(it["bind"])
		key = it["bind"]
	else if(it["live_gauge"])
		key = it["live_gauge"]["bind"]
	else if(it["figure"])
		key = "p[GameUINum(it["slot"], 0)]"
	else if(it["part"] == "thumb")
		key = "[it["track"]["list"]]_scroll"
	if(!key)
		return null
	var/list/p = splittext(key, ".")
	var/v = d[p[1]]
	if(p.len > 1 && islist(v))
		var/list/m = v
		v = m[p[2]]
	if(islist(v))
		var/list/lv = v
		return "[jointext(lv, "|")]"
	return "[v]"

/datum/gameui_state/proc/FocusOff(lid)
	sel[lid] = -1
	vis[lid] = -1
	for(var/atom/movable/gameui_piece/P in pieces)
		if(P.lid == lid && P.role == "guide" && P.shown == 1)
			animate(P)
			P.alpha = 0

/datum/gameui_state/proc/FocusOn(lid, row)
	sel[lid] = row
	vis[lid] = row
	for(var/atom/movable/gameui_piece/P in pieces)
		if(P.lid != lid || P.role != "guide" || P.shown != 1)
			continue
		animate(P)
		P.alpha = (P.row == row) ? P.rest_alpha : 0

/datum/gameui_state/proc/SelectNow(lid, row)
	var/list/L = ListDoc(lid)
	if(!L)
		return
	var/old = vis[lid]
	sel[lid] = row
	if(old == row)
		return
	vis[lid] = row
	var/list/pop = L["timing"]["pop"]
	for(var/atom/movable/gameui_piece/P in pieces)
		if(P.lid != lid || P.shown != 1)
			continue
		switch(P.role)
			if("idle")
				animate(P)
				P.alpha = (P.row == row) ? P.sel_alpha : P.rest_alpha
			if("sel")
				animate(P)
				P.transform = null
				P.color = null
				if(P.row == row)
					P.alpha = P.rest_alpha
					Pop(P, pop)
				else
					P.alpha = 0

/atom/movable/gameui_piece/MouseWheel(delta_x, delta_y, location, control, params)
	if(st && st.open)
		st.screen.Mouse(st.C, st, src, (delta_y > 0) ? "wheel_up" : "wheel_down")
