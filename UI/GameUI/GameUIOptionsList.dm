/atom/movable/gameui_piece/var/tmp/list/opt_kids
/atom/movable/gameui_piece/var/tmp/list/opt_used
/atom/movable/gameui_piece/var/tmp/opt_name
/atom/movable/gameui_piece/var/tmp/opt_entry = 0
/atom/movable/gameui_piece/var/tmp/opt_breath = 0

/datum/gameui_state/proc/OptPc(name)
	var/list/p = opt_doc["pieces"][name]
	return p ? p[geo["set"]] : null

/datum/gameui_state/proc/OptRef(name)
	var/list/p = opt_doc["pieces"][name]
	return p ? p["ref"] : list(0, 0)

/datum/gameui_state/proc/OptPx(px)
	return (geo["ss"] == 1) ? px : max(1, GameUIRoundHalfEven(px * geo["ss"]))

/datum/gameui_state/proc/OptW(t, role, px)
	return TextW("[t]", role, OptPx(px), 0) / geo["ss"]

/datum/gameui_state/proc/OptFit(t, role, px, room, floor, step = 2)
	while(px > floor && OptW(t, role, px) > room)
		px -= step
	return px

/datum/gameui_state/proc/OptKid(atom/movable/gameui_piece/P, name)
	if(!P.opt_kids)
		P.opt_kids = list()
	var/atom/movable/gameui_piece/K = P.opt_kids[name]
	if(!K)
		K = new
		K.st = src
		K.plane = FLOAT_PLANE
		K.layer = FLOAT_LAYER
		K.kind = "kid"
		K.opt_name = name
		K.alpha = 255
		K.mouse_opacity = 0
		K.appearance_flags = PIXEL_SCALE
		P.opt_kids[name] = K
	K.it = P.it
	K.group = P.group
	K.opt_entry = P.opt_entry
	return K

/datum/gameui_state/proc/OptKidsBegin(atom/movable/gameui_piece/P)
	P.opt_used = list()

/datum/gameui_state/proc/OptKidsEnd(atom/movable/gameui_piece/P)
	var/list/want = P.opt_used
	var/same = (want.len == P.vis_contents.len)
	if(same)
		for(var/i = 1 to want.len)
			if(P.vis_contents[i] != want[i])
				same = 0
				break
	if(!same)
		P.vis_contents.Cut()
		for(var/atom/movable/A in want)
			P.vis_contents += A
	if(P.opt_kids)
		for(var/nm in P.opt_kids)
			var/atom/movable/gameui_piece/K = P.opt_kids[nm]
			if(!(K in want))
				K.opt_breath = 0
				animate(K)

/proc/GameUIOptCrop(key, keep)
	var/k = "optcrop:[key]:[keep]"
	if(!gameui_built[k])
		var/list/sz = GameUIArtSize(key)
		var/icon/I = icon(GameUIArt(key))
		I.Crop(1, sz[2] - keep + 1, sz[1], sz[2])
		gameui_built[k] = fcopy_rsc(I)
	return gameui_built[k]

/datum/gameui_state/proc/OptKidAt(atom/movable/gameui_piece/P, name, key, left, top, w, h, clipb = 0)
	var/hh = h
	var/res = GameUIArt(key)
	if(clipb && top + h > clipb)
		hh = clipb - top
		if(hh <= 0)
			return null
		res = GameUIOptCrop(key, hh)
	var/atom/movable/gameui_piece/K = OptKid(P, name)
	K.icon = res
	K.icon_state = null
	K.maptext = null
	K.color = null
	K.fx = left
	K.fy = top
	K.fw = w
	K.fh = hh
	K.pixel_x = left - P.fx
	K.pixel_y = (P.fy + P.fh) - (top + hh)
	P.opt_used += K
	return K

/datum/gameui_state/proc/OptArtKid(atom/movable/gameui_piece/P, name, piece, xr, yr, clipb = 0)
	var/list/pc = OptPc(piece)
	if(!pc)
		return null
	var/left = RefFinal(xr + DX("CC")) + pc[2]
	var/top = RefFinal(yr + DY("CC")) + pc[3]
	return OptKidAt(P, name, pc[1], left, top, pc[4], pc[5], clipb)

/datum/gameui_state/proc/OptSpan(t, role, px, color, bold_role = null)
	var/fam = doc["fonts"][role]
	return "<span style=\"font-family:'[fam]'; font-size:[OptPx(px) * 0.75]pt; color:[color];\">[html_encode("[t]")]</span>"

/datum/gameui_state/proc/OptTextKid(atom/movable/gameui_piece/P, name, html, plain_w, x, cy, px, align, w, clipb = 0)
	var/pf = OptPx(px)
	var/ss = geo["ss"]
	var/list/met = doc["metrics"]
	var/mh = round(pf * met["box"] + 0.5) + 4
	var/xf = (x + DX("CC")) * ss
	var/cyf = (cy + DY("CC")) * ss
	var/bottom = cyf + met["cap"] * pf / 2 + met["desc"] * pf
	var/fw = round(w * ss + 0.5)
	if(align == "left")
		fw = max(fw, round(plain_w * ss + 0.5) + 24)
	var/left = round(xf + 0.5)
	var/top = round(bottom + 0.5) - mh
	var/hh = mh
	if(clipb && top + mh > clipb)
		hh = clipb - top
		if(hh <= 2)
			return null
	var/atom/movable/gameui_piece/K = OptKid(P, name)
	K.icon = null
	K.color = null
	K.fx = left
	K.fy = top
	K.fw = fw
	K.fh = hh
	K.maptext_width = fw
	K.maptext_height = hh
	K.maptext_x = 0
	K.maptext_y = 0
	K.maptext = "<span style=\"text-align:[align];\">[html]</span>"
	K.pixel_x = left - P.fx
	K.pixel_y = (P.fy + P.fh) - (top + hh)
	P.opt_used += K
	return K

/datum/gameui_state/proc/OptText(atom/movable/gameui_piece/P, name, t, x, cy, px, role, color, align = "left", w = 0, clipb = 0)
	return OptTextKid(P, name, OptSpan(t, role, px, color), OptW(t, role, px), x, cy, px, align, w, clipb)

/datum/gameui_state/proc/OptVisible()
	var/list/out = list()
	var/clip = OptClipBot()
	var/ctop = opt_g["CLIP_TOP"]
	for(var/i = 1 to opt_rows.len)
		var/list/e = opt_rows[i]
		var/t = opt_g["ROW_Y"] + opt_ys[i] - opt_scroll
		var/tall = e["sec"] ? opt_g["SEC"] : opt_g["ROW_H"]
		if(t + tall <= ctop || t >= clip)
			continue
		if(e["sec"])
			if(t < ctop || i + 1 > opt_rows.len)
				continue
			if(!(opt_g["ROW_Y"] + opt_ys[i + 1] - opt_scroll < clip - 20))
				continue
		out += i
	return out

/datum/gameui_state/proc/OptWordAt(word, xr, yr)
	var/list/W = opt_doc["words"][word]
	if(!W)
		return null
	var/list/vl = W[geo["set"]]
	var/list/at = opt_doc["words_at"]
	var/Pd = geo["period"]
	var/Q = geo["step"]
	var/dxr = xr - at[1] + DX("CC")
	var/dyr = yr - at[2] + DY("CC")
	var/kx = GameUIMod(dxr, Pd)
	var/ky = GameUIMod(dyr, Pd)
	var/list/v = (vl.len == 1) ? vl[1] : vl[ky * Pd + kx + 1]
	return list(v[1], v[2] + Q * (dxr - kx) / Pd, v[3] + Q * (dyr - ky) / Pd)

/datum/gameui_state/proc/OptSetIcon(atom/movable/gameui_piece/P, key, left, top, clipb = 0)
	var/list/sz = GameUIArtSize(key)
	var/h = sz[2]
	var/res = GameUIArt(key)
	if(clipb && top + h > clipb)
		h = max(1, clipb - top)
		res = GameUIOptCrop(key, h)
	P.icon = res
	P.icon_state = null
	P.fx = left
	P.fy = top
	P.fw = sz[1]
	P.fh = h
	P.icx = left + sz[1] / 2
	P.icy = top + h / 2
	Place(P)

/datum/gameui_state/proc/OptSlotApply(atom/movable/gameui_piece/P, slot)
	var/list/vis = OptVisible()
	OptKidsBegin(P)
	if(slot + 1 > vis.len)
		P.opt_entry = 0
		OptKidsEnd(P)
		P.icon = null
		P.mo = 0
		P.mouse_opacity = 0
		return 0
	var/i = vis[slot + 1]
	P.opt_entry = i
	var/list/r = opt_rows[i]
	var/top = opt_g["ROW_Y"] + opt_ys[i] - opt_scroll
	var/clipb = RefFinal(OptClipBot() + DY("CC"))
	if(r["sec"])
		var/list/w = OptWordAt(r["sec"], opt_doc["words_at"][1], top + opt_g["SEC"] - 20)
		if(!w)
			OptKidsEnd(P)
			P.icon = null
			return 0
		OptSetIcon(P, w[1], w[2], w[3])
		P.mo = 0
		P.mouse_opacity = 0
		OptKidsEnd(P)
		P.filters = null
		P.appearance_flags = PIXEL_SCALE
		return 1
	var/on = (i == opt_sel)
	var/locked = (r["state"] == "locked")
	var/state = locked ? "off" : (on ? "on" : "idle")
	var/list/pc = OptPc("row_[state]")
	var/x = opt_g["ROW_X"]
	OptSetIcon(P, pc[1], RefFinal(x + DX("CC")) + pc[2], RefFinal(top + DY("CC")) + pc[3])
	P.mo = 2
	P.mouse_opacity = 2
	OptRowKids(P, r, x, top, on && !locked, locked, 0)
	OptKidsEnd(P)
	OptClipRow(P, clipb)
	return 1

/datum/gameui_state/proc/OptClipRow(atom/movable/gameui_piece/P, clipb)
	var/keep = clipb - P.fy
	if(keep >= P.fh)
		if(P.filters)
			P.filters = null
		P.appearance_flags = PIXEL_SCALE
		return
	var/odd = (P.fh - keep) % 2
	var/mh = keep + odd
	var/mw = P.fw + 160
	P.appearance_flags = PIXEL_SCALE | KEEP_TOGETHER
	P.filters = filter(type = "alpha", icon = GameUIOptMask(mw, mh, keep), y = (P.fh - mh) / 2)

/proc/GameUIOptMask(w, h, keep)
	var/key = "optmask:[w]x[h]:[keep]"
	if(!gameui_built[key])
		var/icon/I = GameUICanvas(max(1, w), max(1, h))
		I.DrawBox("#ffffff", 1, h - keep + 1, w, h)
		gameui_built[key] = fcopy_rsc(I)
	return gameui_built[key]

/datum/gameui_state/proc/OptRowKids(atom/movable/gameui_piece/P, list/r, x, top, on, locked, clipb)
	var/cy = top + 44
	var/col = on ? GAMEUI_OPT_WHITE : (locked ? GAMEUI_OPT_SOFT : GAMEUI_OPT_NAVY)
	var/dim = on ? GAMEUI_OPT_PALE : GAMEUI_OPT_SOFT
	var/name = "[r["name"]]"
	var/px = OptFit(name, "reg", opt_g["TEXT_PX"], opt_g["LABEL_ROOM"], 24)
	var/html
	var/pre = null
	for(var/p in list("Text Color: ", "Customize: "))
		if(findtext(name, p) == 1)
			pre = p
			break
	if(pre)
		html = OptSpan(pre, "reg", px, dim) + OptSpan(copytext(name, length(pre) + 1), "reg", px, col)
	else
		html = OptSpan(name, "reg", px, col)
	OptTextKid(P, "lbl", html, OptW(name, "reg", px), x + opt_g["LABEL_X"], cy, px, "left", 0, clipb)
	if(locked)
		var/list/lr = OptRef("lock30")
		var/tw = OptW("Locked", "reg", opt_g["TEXT_PX"])
		var/total = lr[1] + 12 + tw
		var/left = x + opt_g["VAL_CX"] - round(total / 2)
		OptArtKid(P, "lock", "lock30", left, cy - round(lr[2] / 2), clipb)
		OptText(P, "val", "Locked", left + lr[1] + 12, cy, opt_g["TEXT_PX"], "reg", on ? GAMEUI_OPT_PALE : GAMEUI_OPT_SOFT, "left", 0, clipb)
		return
	var/kind = r["kind"]
	if(kind == "switch" || kind == "choice" || kind == "slider" || kind == "number")
		var/lim = ""
		if(kind == "slider")
			var/lo = r["num"] <= r["lo"]
			var/hi = r["num"] >= r["hi"]
			lim = lo && hi ? "LR" : (lo ? "L" : (hi ? "R" : ""))
		var/ln = on ? "arrL_on" : "arrL"
		var/rn = on ? "arrR_on" : "arrR"
		if(findtext(lim, "L"))
			ln += "_lim"
		if(findtext(lim, "R"))
			rn += "_lim"
		var/atom/movable/gameui_piece/A = OptArtKid(P, "arrL", ln, x + opt_g["LEFT_PNG"], top + opt_g["ARROW_DY"], clipb)
		if(A)
			A.mouse_opacity = 1
		A = OptArtKid(P, "arrR", rn, x + opt_g["RIGHT_PNG"], top + opt_g["ARROW_DY"], clipb)
		if(A)
			A.mouse_opacity = 1
	switch(kind)
		if("slider")
			if(r["time"])
				OptText(P, "val", r["val"], x + opt_g["VAL_L"], cy, opt_g["TEXT_PX"], "reg", col, "center", opt_g["VAL_R"] - opt_g["VAL_L"], clipb)
			else
				var/gx = x + opt_g["VAL_L"] + opt_g["GAUGE_IN"]
				var/gy = top + 32
				OptArtKid(P, "track", "track", gx, gy, clipb)
				var/n = clamp(r["fill_n"], 0, opt_g["FILL_STEPS"] - 1)
				var/list/fl = opt_doc["fills"][geo["set"]][n + 1]
				OptKidAt(P, "fill", fl[1], RefFinal(gx + 6 + DX("CC")) + fl[2], RefFinal(gy + 6 + DY("CC")) + fl[3], fl[4], fl[5], clipb)
				var/list/kr = OptRef("knob")
				var/kx = gx + 6 + opt_g["KNOB_IN"] + n
				var/atom/movable/gameui_piece/Kn = OptArtKid(P, "knob", "knob", kx - round(kr[1] / 2), gy + 13 - round(kr[2] / 2), clipb)
				if(Kn)
					Kn.mouse_opacity = 1
				OptText(P, "val", r["val"], x, cy, opt_g["TEXT_PX"], "reg", col, "right", opt_g["VAL_R"] - opt_g["GAUGE_IN"], clipb)
		if("color")
			var/list/hr = OptRef("hex")
			var/group = hr[1] + 14 + opt_g["HEX_W"]
			var/left = x + opt_g["VAL_CX"] - round(group / 2)
			var/atom/movable/gameui_piece/H = OptArtKid(P, "hex", "hex", left, cy - round(hr[2] / 2), clipb)
			if(H)
				H.color = r["hex"]
			OptText(P, "val", uppertext(r["hex"]), left + hr[1] + 14, cy, opt_g["TEXT_PX"], "reg", col, "left", 0, clipb)
		if("key")
			OptKeyValue(P, r, x, top, on, clipb)
		if("action")
			var/list/er = OptRef("enter")
			var/ex = x + opt_g["VAL_CX"] - 70
			OptArtKid(P, "enter", "enter", ex, cy - round(er[2] / 2), clipb)
			var/bt = opt_done && opt_done == r["name"] ? "Done" : r["button"]
			OptText(P, "val", bt, ex + er[1] + 12, cy, opt_g["TEXT_PX"], "reg", col, "left", 0, clipb)
		else
			OptText(P, "val", r["val"], x + opt_g["VAL_L"], cy, opt_g["TEXT_PX"], "reg", col, "center", opt_g["VAL_R"] - opt_g["VAL_L"], clipb)

/datum/gameui_state/proc/OptKeyValue(atom/movable/gameui_piece/P, list/r, x, top, on, clipb)
	var/cy = top + 44
	var/c1 = x + opt_g["KEY_C1"]
	var/c2 = x + opt_g["KEY_C2"]
	var/capturing = (opt_cap && r == OptSelRow())
	if(capturing && opt_cap == 1)
		var/atom/movable/gameui_piece/B = OptArtKid(P, "cap1", "cap_blank_hover", c1, top + 6, clipb)
		OptBreathe(B)
	else if(r["lost"] && !r["k1"])
		var/list/gr = OptRef("notice")
		OptArtKid(P, "gem1", "notice", c1, cy - round(gr[2] / 2), clipb)
		OptText(P, "ub1", "Unbound", c1 + gr[1] + 10, cy, opt_g["TEXT_PX"], "reg", on ? GAMEUI_OPT_WHITE : GAMEUI_OPT_NAVY, "left", 0, clipb)
	else if(r["k1"])
		OptCombo(P, "c1", r["k1"], c1, top + 6, on ? GAMEUI_OPT_PALE : GAMEUI_OPT_SOFT, clipb)
	else
		OptText(P, "ub1", "Unbound", c1, cy, opt_g["TEXT_PX"], "reg", on ? GAMEUI_OPT_PALE : GAMEUI_OPT_SOFT, "left", 0, clipb)
	if(capturing && opt_cap == 2)
		var/atom/movable/gameui_piece/B2 = OptArtKid(P, "cap2", "cap_blank_hover", c2, top + 6, clipb)
		OptBreathe(B2)
	else if(r["k2"])
		OptCombo(P, "c2", r["k2"], c2, top + 6, on ? GAMEUI_OPT_PALE : GAMEUI_OPT_SOFT, clipb)

/proc/GameUIOptKeyParts(key)
	var/list/out = list()
	for(var/p in splittext("[key]", "+"))
		if(!length(p))
			continue
		switch(uppertext(p))
			if("CTRL")
				out += "Ctrl"
			if("SHIFT")
				out += "Shift"
			if("ALT")
				out += "Alt"
			else
				out += p
	if(copytext("[key]", length("[key]")) == "+" && length("[key]") > 1)
		out += "+"
	return out

/datum/gameui_state/proc/OptCombo(atom/movable/gameui_piece/P, base, key, x, y, plus, clipb = 0)
	var/list/parts = GameUIOptKeyParts(key)
	var/n = 0
	for(var/part in parts)
		n++
		if(n > 1)
			var/pw = OptW("+", "bold", 30)
			OptText(P, "[base]p[n]", "+", x + (34 - pw) / 2, y + 36, 30, "bold", plus, "left", 0, clipb)
			x += 34
		x += OptCap(P, "[base]k[n]", part, x, y, clipb)
	return x

/datum/gameui_state/proc/OptCap(atom/movable/gameui_piece/P, name, part, x, y, clipb = 0)
	var/list/caps = opt_doc["caps"]
	var/list/c = caps[part]
	if(!c)
		for(var/k in caps)
			if(lowertext(k) == lowertext(part))
				c = caps[k]
				break
	if(c)
		var/list/cs = c[geo["set"]]
		var/oy = c["wide"] ? 2 : 0
		var/left = RefFinal(x + DX("CC")) + cs[2]
		var/top = RefFinal(y + oy + DY("CC")) + cs[3] - (RefFinal(300 + oy) - RefFinal(300))
		OptKidAt(P, name, cs[1], left, top, cs[4], cs[5], clipb)
		return c["w"]
	var/label = "[part]"
	var/wide = length(label) > 1
	var/A = OptArtKid(P, name, wide ? "capw_blank" : "cap_blank", x, y + (wide ? 2 : 0), clipb)
	if(A)
		var/px = wide ? OptFit(label, "reg", 36, 70, 24, 1) : 42
		OptText(P, "[name]t", label, x, y + (wide ? 2 : 0) + 36, px, "reg", GAMEUI_OPT_KEYINK, "center", wide ? 107 : 77, clipb)
	return wide ? 107 : 77

/datum/gameui_state/proc/OptBreathe(atom/movable/gameui_piece/B)
	if(!B || B.opt_breath)
		return
	B.opt_breath = 1
	animate(B, color = list(1.15, 0, 0, 0, 1.15, 0, 0, 0, 1.15), time = 6, loop = -1, easing = SINE_EASING)
	animate(color = null, time = 6, easing = SINE_EASING)

/datum/gameui_state/proc/OptPinApply(atom/movable/gameui_piece/P)
	if(!opt_rows.len)
		return 0
	var/word = OptGroupOf(OptTopRow(opt_scroll))
	var/list/at = opt_doc["words_at"]
	var/list/w = OptWordAt(word, at[1], at[2])
	if(!w)
		return 0
	OptSetIcon(P, w[1], w[2], w[3])
	return 1

/datum/gameui_state/proc/OptGemApply(atom/movable/gameui_piece/P)
	if(!opt_sel)
		return 0
	var/top = opt_g["ROW_Y"] + opt_ys[opt_sel] - opt_scroll
	if(top < opt_g["CLIP_TOP"] || top + opt_g["ROW_H"] > OptClipBot())
		return 0
	var/list/pc = OptPc("gem")
	OptSetIcon(P, pc[1], RefFinal(opt_g["GEM_X"] + DX("CC")) + pc[2], RefFinal(top + opt_g["GEM_DY"] + DY("CC")) + pc[3])
	return 1

/datum/gameui_state/proc/OptThumbApply(atom/movable/gameui_piece/P)
	var/lim = OptScrollLimit()
	if(!lim)
		return 0
	var/list/ts = opt_doc["thumb"][geo["set"]]
	var/h = OptClipBot() - opt_g["ROW_Y"] - 14
	var/size = OptViewH() / max(1, opt_total)
	var/start = min(1, opt_scroll / lim)
	var/th = max(ts["ref_h"], GameUIRoundHalfEven((h + 4) * size))
	var/ty = opt_g["ROW_Y"] - 2 + GameUIRoundHalfEven((h + 4 - th) * start)
	var/h2 = (geo["ss"] == 1) ? th : GameUIRoundHalfEven(th * geo["ss"])
	P.icon = GameUIThumbArt(ts, h2)
	var/sx = opt_g["SCROLL_X"]
	if(geo["ss"] == 1)
		P.fx = sx - 2 + DX("CC")
	else
		P.fx = RefFinal(sx + DX("CC")) - round((ts["w"] - ts["track_w"] + 1) / 2)
	P.fy = RefFinal(ty + DY("CC"))
	P.fw = ts["w"]
	P.fh = h2
	P.icx = P.fx + P.fw / 2
	P.icy = P.fy + P.fh / 2
	Place(P)
	return 1
