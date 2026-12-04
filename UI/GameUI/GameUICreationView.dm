/datum/gameui_screen/creation/Opened(client/C, datum/gameui_state/S)
	ShowFocus(C, S)

/datum/gameui_screen/creation/Closed(client/C, datum/gameui_state/S)
	for(var/id in S.cr_own.Copy())
		if(findtext(id, "cr_") == 1)
			S.CrFade(S.cr_own[id], 0, 1.4)
	spawn(16)
		if(S && !S.open)
			S.CrDropAll("cr_")

/datum/gameui_screen/creation/AfterLive(client/C, datum/gameui_state/S, changed)
	if(!S.geo)
		return
	Shifts(S)
	Caret(S)
	Spaced(C, S)
	ConfirmCap(S)
	World(C, S)
	HairHeads(C, S)
	Gauges(S)

/datum/gameui_screen/creation/proc/Gauges(datum/gameui_state/S)
	for(var/atom/movable/gameui_piece/P in S.pieces)
		if(P.kind != "gauge")
			continue
		if(P.hidden || !P.shown)
			P.cr_filled = 0
			continue
		if(!P.cr_filled)
			P.cr_filled = 1
			S.GaugeFill(P)

/datum/gameui_screen/creation/proc/Shifts(datum/gameui_state/S)
	var/list/SH = S.doc["cr"]["shift"]
	var/ss = S.geo["ss"]
	for(var/atom/movable/gameui_piece/P in S.pieces)
		var/key = P.it["shift"]
		if(!key)
			continue
		var/n = GameUINum(S.data[key], 0)
		var/v = n * SH[key] * ss
		var/dy = (v >= 0) ? round(v + 0.5) : -round(-v + 0.5)
		var/base = P.by
		if(P.kind == "hit")
			var/list/r = S.PartVariant(P.it["hitv"][S.geo["set"]], P.it["anchor"])
			base = r[2]
		P.fy = base + dy
		P.icy = P.fy + P.fh / 2
		S.Place(P)

/datum/gameui_screen/creation/proc/Caret(datum/gameui_state/S)
	var/atom/movable/gameui_piece/T = S.FirstOf("nm:text")
	if(!T)
		return
	var/list/L = T.it["live_text"]
	var/dx = S.DX(T.it["anchor"])
	var/sample = L["x"] + S.TextRefW(T, "Kaede") + 3
	var/txt = S.data["nm_text"]
	var/want = txt ? (L["x"] + S.TextRefW(T, "[txt]") + 3) : L["x"]
	for(var/atom/movable/gameui_piece/P in S.PiecesOf("nm:caret"))
		P.fx = P.bx + S.RefFinal(want + dx) - S.RefFinal(sample + dx)
		P.icx = P.fx + P.fw / 2
		S.Place(P)

/datum/gameui_screen/creation/proc/Spaced(client/C, datum/gameui_state/S)
	for(var/id in list("so:name", "so:origin"))
		var/atom/movable/gameui_piece/T = S.FirstOf(id)
		var/key = "cr_trk_[id]"
		if(!T || T.hidden || !S.data["sendoff"])
			S.CrDropAll(key)
			continue
		var/list/L = T.it["live_text"]
		var/txt = S.TextNow(T)
		if(!txt)
			continue
		T.maptext = null
		var/ss = S.geo["ss"]
		var/px = L["px"][S.geo["set"]]
		var/track = GameUINum(L["track"], 0)
		var/n = length_char(txt)
		var/tw = S.CrTextW(txt, L["role"], px) / ss + track * (n - 1)
		var/x = L["x"] + L["w"] / 2 - tw / 2
		var/fam = S.doc["fonts"][L["role"]]
		for(var/i = 1 to n)
			var/ch = copytext_char(txt, i, i + 1)
			var/atom/movable/gameui_piece/P = S.CrPiece("[key]_[i]", GAMEUI_PLANE)
			P.layer = T.layer + 0.0000001
			P.icon = null
			P.maptext_width = round(px * 2) + 8
			P.maptext_height = T.fh
			P.maptext = "<span style=\"font-family:'[fam]'; font-size:[px * 0.75]pt; color:[L["color"]];\">[html_encode(ch)]</span>"
			P.screen_loc = S.ScreenLoc(round((x + S.DX(T.it["anchor"])) * ss + 0.5), T.fy, P.maptext_width, P.maptext_height)
			P.alpha = T.alpha
			if(T.shown == 1)
				animate(P, alpha = 255, time = 3)
			x += S.CrTextW(ch, L["role"], px) / ss + track
		for(var/j = n + 1 to 40)
			S.CrDrop("[key]_[j]")

/datum/gameui_screen/creation/proc/ConfirmCap(datum/gameui_state/S)
	var/atom/movable/gameui_piece/T = S.FirstOf("cf:name")
	if(!T || T.hidden)
		return
	var/list/L = T.it["live_text"]
	var/list/fit = L["fit"]
	var/txt = S.TextNow(T)
	if(!fit || !txt)
		return
	var/set_name = S.geo["set"]
	var/ss = S.geo["ss"]
	var/list/sizes = fit["sizes"][set_name]
	var/px = sizes[sizes.len]
	for(var/cand in sizes)
		if(S.TextW(txt, L["role"], cand, 0) <= fit["room"] * ss)
			px = cand
			break
	var/top = sizes[1]
	if(px == top)
		return
	var/cap = S.doc["metrics"]["cap"]
	var/dy = round((cap * top - cap * px) / 2 + 0.5)
	T.fy += dy
	T.icy += dy
	S.Place(T)

/datum/gameui_screen/creation/proc/World(client/C, datum/gameui_state/S)
	if(S.cr_mode == "redo" || !istype(C.mob, /mob/Creation))
		S.CrDropAll("cr_world")
		return
	var/list/Wd = S.doc["cr"]["world"][S.geo["set"]]
	var/key = "[S.geo_key]|[S.geo["set"]]"
	if(S.cr["world_key"] == key && S.CrHas("cr_world_0_0_1"))
		return
	S.cr["world_key"] = key
	S.CrDropAll("cr_world")
	var/W = S.geo["W"]
	var/H = S.geo["H"]
	var/ss = S.geo["ss"]
	var/iw = Wd["w"]
	var/ih = Wd["h"]
	var/ox = (ss == 1) ? round(S.geo["ex"] / 2) : round(round(S.geo["ex"] / 2) * ss + 0.5)
	var/oy = (ss == 1) ? round(S.geo["ey"] / 2) : round(round(S.geo["ey"] / 2) * ss + 0.5)
	for(var/gy = -1 to 1)
		for(var/gx = -1 to 1)
			var/x = ox + gx * iw
			var/y = oy + gy * ih
			if(x >= W || x + iw <= 0 || y >= H || y + ih <= 0)
				continue
			var/k = "crworld:[S.geo["set"]]:[gx]:[gy]"
			if(!gameui_built[k])
				var/icon/I = icon(GameUIArt(Wd["art"]))
				if(gx)
					I.Flip(WEST)
				if(gy)
					I.Flip(NORTH)
				gameui_built[k] = fcopy_rsc(I)
			var/n = 0
			for(var/list/ch in GameUIChunks(gameui_built[k], iw, ih, S.geo["vw"], S.geo["vh"]))
				n++
				var/atom/movable/gameui_piece/P = S.CrPiece("cr_world_[gx]_[gy]_[n]")
				P.icon = ch[1]
				P.layer = 0.5
				S.CrPlace(P, x + ch[2], y + ch[3], ch[4], ch[5])
				P.transform = S.CrXf(P)
				animate(P, alpha = 255, time = 1.5)

/datum/gameui_screen/creation/proc/HairHeads(client/C, datum/gameui_state/S)
	var/show = (S.open && StepName(S) == "look" && (LookId(C, S) in list("hair", "hcol")))
	if(!show)
		for(var/id in S.cr_own.Copy())
			if(findtext(id, "cr_head") == 1)
				var/atom/movable/gameui_piece/P = S.cr_own[id]
				if(P.alpha)
					animate(P, alpha = 0, time = 1)
		return
	var/list/Hr = S.doc["cr"]["hair"]
	var/list/F = Hr["face"][S.geo["set"]]
	var/list/H = S.cr["hairs"]
	var/cols = S.doc["cr"]["rows"]["hair_cols"]
	var/top = S.cr["hair_top"]
	var/n = cols * S.doc["cr"]["rows"]["hair_rows"]
	var/mob/M = C.mob
	var/sel = S.cr["hair_i"]
	for(var/i = 1 to n)
		var/hi = top * cols + i
		var/state = (hi == sel) ? "sel" : "idle"
		var/atom/movable/gameui_piece/T = S.FirstOf((state == "sel") ? "hr:s[i - 1]" : "hr:t[i - 1]")
		var/id = "cr_head[i]"
		if(hi > H.len || !T)
			S.CrDrop(id)
			continue
		var/list/FS = F[state]
		var/obj/Hairs/O = H[hi]
		var/res = HeadArt(M, initial(O.icon), M.Hair_Color, FS, state, S.geo["set"])
		var/atom/movable/gameui_piece/P = S.CrPiece(id, GAMEUI_PLANE)
		P.icon = res
		P.layer = T.layer + 0.0005
		P.screen_loc = T.screen_loc
		P.transform = T.transform
		var/ta = T.hidden ? 0 : ((T.shown == 1) ? S.RestAlpha(T) : T.alpha)
		if(ta == 0 && state == "sel")
			ta = 255
		if(P.alpha != ta)
			animate(P, alpha = ta, time = 1)

/datum/gameui_screen/creation/proc/HeadArt(mob/M, hair, color, list/FS, state, set_name)
	var/body = M.icon
	var/key = "crhead:[body]|[hair]|[color]|[state]|[set_name]"
	if(gameui_built[key])
		return gameui_built[key]
	var/icon/B = icon(body, "", SOUTH, 1)
	var/bh = B.Height()
	var/list/bb = gameui_cr_bbox(B)
	if(hair)
		var/icon/HI = icon(hair, "", SOUTH, 1)
		if(color)
			HI.Blend(color, ICON_ADD)
		B.Blend(HI, ICON_OVERLAY)
	var/cx = round((bb[1] + bb[3]) / 2)
	var/top = bb[2] + 15
	var/x1 = cx - 11
	var/x2 = cx + 11
	B.Crop(x1 + 1, bh - top + 1, x2, bh)
	var/k = FS["k"]
	var/hw = 22 * k
	var/hh = top * k
	B.Scale(hw, hh)
	var/pw = FS["w"]
	var/ph = FS["h"]
	var/icon/out = GameUICanvas(pw, ph)
	var/lx = round(pw / 2) - round(hw / 2)
	var/ty = round(ph / 2) - round(hh / 2) + FS["dy"]
	out.Blend(B, ICON_OVERLAY, lx + 1, ph - (ty + hh) + 1)
	var/icon/mask = icon(GameUIArt(FS["mask"]))
	out.Blend(mask, ICON_MULTIPLY)
	gameui_built[key] = fcopy_rsc(out)
	return gameui_built[key]

/proc/gameui_cr_bbox(icon/I)
	var/w = I.Width()
	var/h = I.Height()
	var/x1 = w
	var/y1 = h
	var/x2 = -1
	var/y2 = -1
	for(var/y = 1 to h)
		for(var/x = 1 to w)
			var/p = I.GetPixel(x, y)
			if(!p)
				continue
			var/list/c = rgb2num(p)
			if(c.len >= 4 && c[4] == 0)
				continue
			var/px = x - 1
			var/py = h - y
			x1 = min(x1, px)
			x2 = max(x2, px + 1)
			y1 = min(y1, py)
			y2 = max(y2, py + 1)
	if(x2 < 0)
		return list(0, 0, w, h)
	return list(x1, y1, x2, y2)
