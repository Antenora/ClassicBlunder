/datum/gameui_state/proc/OptWrap(t, w, px, role = "reg")
	var/list/lines = list()
	var/cur = ""
	for(var/word in splittext("[t]", " "))
		var/trial = length(cur) ? "[cur] [word]" : word
		if(length(cur) && OptW(trial, role, px) > w)
			lines += cur
			cur = word
		else
			cur = trial
	if(length(cur))
		lines += cur
	if(lines.len > 1 && !findtext(lines[lines.len], " "))
		var/prev = lines[lines.len - 1]
		var/sp = findlasttext(prev, " ")
		if(sp)
			lines[lines.len - 1] = copytext(prev, 1, sp)
			lines[lines.len] = "[copytext(prev, sp + 1)] [lines[lines.len]]"
	return lines

/datum/gameui_state/proc/OptPara(atom/movable/gameui_piece/P, base, t, y, px = 24, color = GAMEUI_OPT_NAVY, role = "reg")
	var/list/lines = OptWrap(t, opt_g["DET_W"], px, role)
	var/n = 0
	for(var/line in lines)
		n++
		OptText(P, "[base][n]", line, opt_g["DET_X"], y + (n - 1) * 36, px, role, color)
	return y + lines.len * 36

/datum/gameui_state/proc/OptLabelValue(atom/movable/gameui_piece/P, name, cy, val, role = "bold", color = GAMEUI_OPT_NAVY)
	OptText(P, name, val, opt_g["DET_X"] + opt_g["VALUE_COL"], cy, 24, role, color)

/datum/gameui_state/proc/OptDetailApply(atom/movable/gameui_piece/P)
	var/list/r = OptSelRow()
	OptKidsBegin(P)
	P.icon = null
	P.fx = RefFinal(opt_g["DET_X"] + DX("CC"))
	P.fy = RefFinal(opt_g["DET_TOP"] + DY("CC"))
	P.fw = 0
	P.fh = 0
	P.icx = P.fx + RefFinal(opt_g["DET_W"]) / 2
	P.icy = P.fy + 200
	Place(P)
	if(!r)
		OptKidsEnd(P)
		return 0
	var/X = opt_g["DET_X"]
	var/W = opt_g["DET_W"]
	var/top = opt_g["DET_TOP"]
	var/name = "[r["name"]]"
	var/npx = OptFit(name, "bold", 40, W, 30)
	OptText(P, "name", name, X, top + opt_g["HEAD_CY"], npx, "bold", GAMEUI_OPT_INK)
	OptText(P, "count", OptCount(opt_sel), X, top + 78, 18, "bold", GAMEUI_OPT_NAVY, "right", W)
	var/y = top + 136
	if(r["kind"] == "key")
		OptKeyDetail(P, r, y)
	else
		OptSettingDetail(P, r, y)
	OptKidsEnd(P)
	return 1

/datum/gameui_state/proc/OptSettingDetail(atom/movable/gameui_piece/P, list/r, y)
	OptPara(P, "d", r["desc"], y)
	var/X = opt_g["DET_X"]
	var/sy = opt_g["SAMPLE_Y"]
	var/locked = (r["state"] == "locked")
	switch(r["kind"])
		if("switch")
			var/icons = r["icon"]
			var/pitch = icons ? 84 : 52
			var/endy = OptOptions(P, sy, list("On", "Off"), r["on"] ? 1 : 2, pitch, icons)
			if(r["screen"])
				OptViewBlock(P, endy + 16)
		if("choice")
			OptOptions(P, sy, r["options"], r["sel"], 52, 0)
		if("slider")
			if(r["time"])
				var/yy = OptBigTime(P, sy, r["time_parts"])
				OptLabelValue(P, "rng", yy + 24, "[r["lo_text"]] to [r["hi_text"]]", "reg")
			else
				OptText(P, "big", r["val"], X, sy + 50, 96, "bold", GAMEUI_OPT_INK)
				OptText(P, "unit", r["unit_title"], X, sy + 114, 18, "bold", GAMEUI_OPT_NAVY)
				OptLabelValue(P, "rng", sy + 132 + 24, "[Commas(r["lo"])] to [Commas(r["hi"])]", "reg")
		if("number")
			OptViewBlock(P, sy)
		if("file")
			OptAfkFigure(P, sy)
		if("color")
			var/list/hr = OptRef("hex")
			var/atom/movable/gameui_piece/H = OptArtKid(P, "hex", "hex", X, sy)
			if(H)
				H.color = r["hex"]
			OptText(P, "code", uppertext(r["hex"]), X + hr[1] + 18, sy + round(hr[2] / 2), 56, "bold", GAMEUI_OPT_INK)
			var/cap_y = sy + hr[2] + 34
			var/list/pr = OptRef("plate")
			OptArtKid(P, "plate", "plate", X, cap_y + 18)
			OptChatSample(P, r, X, cap_y + 18 + round(pr[2] / 2), pr[1])
		if("action")
			OptLabelValue(P, "res", sy + 18, r["outcome"], "reg")
			if(!isnull(r["misc_key"]))
				OptLabelValue(P, "key", sy + 54, r["misc_key"], "reg", (r["misc_key"] == "Unbound") ? GAMEUI_OPT_SOFT : GAMEUI_OPT_NAVY)
	if(locked)
		var/list/lr = OptRef("lock34")
		var/ly = sy + 100
		OptArtKid(P, "lock", "lock34", X, ly - round(lr[2] / 2))
		OptText(P, "lockt", r["note"], X + lr[1] + 14, ly, 24, "bold", GAMEUI_OPT_NAVY)
	if(r["kind"] != "action" && !locked && !isnull(r["default"]))
		OptLabelValue(P, "def", OptFooterY(), r["default"])

/datum/gameui_state/proc/OptOptions(atom/movable/gameui_piece/P, y, list/items, sel, pitch, icons)
	var/X = opt_g["DET_X"]
	var/list/cr = OptRef("check")
	var/col = 0
	if(icons)
		var/list/a = OptRef("spk_on")
		var/list/b = OptRef("spk_off")
		col = max(a[1], b[1])
	var/n = 0
	for(var/label in items)
		n++
		var/cy = y + (n - 1) * pitch + round(pitch / 2)
		var/on = (n == sel)
		if(on)
			OptArtKid(P, "chk", "check", X, cy - round(cr[2] / 2))
		var/x = X + cr[1] + 16
		if(icons)
			var/pn = (n == 1) ? "spk_on" : "spk_off"
			var/list/ir = OptRef(pn)
			OptArtKid(P, "spk[n]", pn, x, cy - round(ir[2] / 2))
			x += col + 16
		OptText(P, "opt[n]", label, x, cy, 28, on ? "bold" : "reg", on ? GAMEUI_OPT_INK : GAMEUI_OPT_SOFT)
	return y + items.len * pitch

/datum/gameui_state/proc/OptViewBlock(atom/movable/gameui_piece/P, y)
	var/W = geo["W"]
	var/H = geo["H"]
	OptText(P, "vsize", "[W] × [H]", opt_g["DET_X"], y + 28, 56, "bold", GAMEUI_OPT_INK)
	var/list/vt = OptViewTiles()
	OptLabelValue(P, "vtiles", y + 86, "[vt[1]] × [vt[2]]", "reg")
	var/s = geo["s"]
	var/sc = (s == 1) ? "1.0" : "[round(s * 1000 + 0.5) / 1000]"
	OptLabelValue(P, "vscale", y + 122, sc, "reg")
	return y + 140

/datum/gameui_state/proc/OptBigTime(atom/movable/gameui_piece/P, y, list/parts)
	var/x = opt_g["DET_X"]
	var/n = 0
	for(var/list/pu in parts)
		n++
		OptText(P, "tn[n]", pu[1], x, y + 50, 96, "bold", GAMEUI_OPT_INK)
		x += OptW(pu[1], "bold", 96) + 12
		if(pu[2])
			OptText(P, "tu[n]", pu[2], x, y + 72, 30, "bold", GAMEUI_OPT_NAVY)
			x += OptW(pu[2], "bold", 30) + 26
	return y + 108

/datum/gameui_state/proc/OptChatSample(atom/movable/gameui_piece/P, list/r, x, cy, w)
	var/list/lines = opt_doc["sample_line"][r["name"]]
	if(!lines)
		return
	var/mob/M = C.mob
	var/who = (r["name"] == "Text Color: OOC") ? "[M ? M.key : "You"]" : "[M ? M.name : "You"]"
	var/room = w - 132
	var/px = 24
	var/list/parts = OptChatParts(r, lines, who)
	while(px > 16 && OptChatWidth(parts, px) > room)
		px -= 2
	var/base = who
	var/n = length(base)
	while(n > 3 && OptChatWidth(parts, px) > room)
		n--
		who = "[copytext(base, 1, n + 1)]..."
		parts = OptChatParts(r, lines, who)
	var/total = OptChatWidth(parts, px)
	var/html = ""
	for(var/list/pt in parts)
		html += OptSpan(pt[1], pt[2], px, pt[3])
	OptTextKid(P, "chat", html, total, x + (w - total) / 2, cy, px, "left", 0)

/datum/gameui_state/proc/OptChatParts(list/r, list/lines, who)
	var/list/out = list()
	for(var/list/part in lines)
		var/t = replacetext(part[1], "Kaede", who)
		var/c = part[3] ? part[3] : r["hex"]
		if(r["name"] == "Text Color: Emote" && part[3])
			c = OptReadColor("Text Color: IC")
		out += list(list(t, part[2], c))
	return out

/datum/gameui_state/proc/OptChatWidth(list/parts, px)
	var/total = 0
	for(var/list/pt in parts)
		total += OptW(pt[1], pt[2], px)
	return total

/datum/gameui_state/proc/OptAfkFigure(atom/movable/gameui_piece/P, y)
	var/mob/M = C.mob
	var/k = (geo["ss"] == 1) ? 6 : GameUIRoundHalfEven(6 * geo["ss"])
	var/X = opt_g["DET_X"]
	var/W = opt_g["DET_W"]
	var/fh = 32
	var/atom/movable/gameui_piece/F = OptKid(P, "afkfig")
	F.icon = null
	F.maptext = null
	F.vis_contents.Cut()
	if(M)
		var/obj/D = new
		D.appearance = M.appearance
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
		D.transform = null
		if(M.AFKIcon)
			D.overlays -= M.AFKIcon
			D.overlays += M.AFKIcon
		D.appearance_flags = PIXEL_SCALE | KEEP_TOGETHER
		D.transform = matrix(k, 0, 0, 0, k, (k - 1) * fh / 2)
		F.vis_contents += D
	var/cx = RefFinal(X + round(W / 2) + DX("CC"))
	var/feet = RefFinal(y + DY("CC")) + k * fh
	F.fx = cx - 16
	F.fy = feet - fh
	F.pixel_x = F.fx - P.fx
	F.pixel_y = (P.fy + P.fh) - feet
	P.opt_used += F
	var/list/fr = OptRef("floor")
	var/fy = y + round(k * fh / ((geo["ss"] == 1) ? 1 : geo["ss"])) + 6
	OptArtKid(P, "floor", "floor", X + round((W - fr[1]) / 2), fy)

/datum/gameui_state/proc/OptKeyDetail(atom/movable/gameui_piece/P, list/r, y)
	if(opt_cap)
		y = OptPara(P, "q", "Press a key or a combo for [r["name"]].", y, 24, GAMEUI_OPT_INK, "bold")
		var/old = (opt_cap == 2) ? r["k2"] : r["k1"]
		OptPara(P, "e", old ? "Esc keeps [GameUIOptShowKey(old)]." : "Esc leaves it unbound.", y)
	else
		OptPara(P, "d", r["desc"], y)
	var/sy = opt_g["SAMPLE_Y"]
	OptKeySlot(P, 1, sy, r["k1"], (opt_cap == 1) ? "capture" : ((r["lost"] && !r["k1"]) ? "lost" : "idle"))
	OptKeySlot(P, 2, sy + 104, r["k2"], (opt_cap == 2) ? "capture" : "idle")
	OptLabelValue(P, "def", OptFooterY(), r["default"])

/proc/GameUIOptShowKey(key)
	var/list/parts = GameUIOptKeyParts(key)
	var/list/out = list()
	for(var/p in parts)
		switch(p)
			if("North")
				out += "Arrow Up"
			if("South")
				out += "Arrow Down"
			if("West")
				out += "Arrow Left"
			if("East")
				out += "Arrow Right"
			if("Return")
				out += "Enter"
			if("Escape")
				out += "Esc"
			if("Back")
				out += "Backspace"
			if("Northwest")
				out += "Home"
			if("Southwest")
				out += "End"
			if("Northeast")
				out += "Page Up"
			if("Southeast")
				out += "Page Down"
			else
				out += p
	return jointext(out, "+")

/datum/gameui_state/proc/OptKeySlot(atom/movable/gameui_piece/P, n, top, key, mode)
	var/cy = top + 38
	var/x = opt_g["DET_X"] + opt_g["VALUE_COL"]
	if(mode == "capture")
		var/atom/movable/gameui_piece/B = OptArtKid(P, "s[n]cap", "cap_blank_hover", x, top)
		OptBreathe(B)
		var/cx = x - 20
		var/cyy = top - 20
		var/list/at = list("corner1" = list(cx, cyy), "corner2" = list(cx + 117 - 32, cyy), "corner3" = list(cx + 117 - 32, cyy + 117 - 32), "corner4" = list(cx, cyy + 117 - 32))
		for(var/cn in at)
			var/list/xy = at[cn]
			var/atom/movable/gameui_piece/K = OptArtKid(P, "s[n][cn]", cn, xy[1], xy[2])
			OptCornerPulse(K, cn)
		OptText(P, "s[n]t", "Press a key...", x + 77 + 27, cy, 24, "bold", GAMEUI_OPT_NAVY)
	else if(key)
		var/endx = OptCombo(P, "s[n]", key, x, top, GAMEUI_OPT_SOFT)
		var/list/parts = GameUIOptKeyParts(key)
		if(parts.len == 1)
			var/cap = opt_doc["caption"][parts[1]]
			if(cap && (parts[1] in list("North", "South", "East", "West", "`")))
				OptText(P, "s[n]c", cap, endx + 18, cy, 18, "reg", GAMEUI_OPT_NAVY)
		OptHitKid(P, "slot[n]", x, top, endx - x, 77)
	else
		OptArtKid(P, "s[n]off", "cap_blank_off", x, top)
		if(mode == "lost")
			var/list/gr = OptRef("notice")
			OptArtKid(P, "s[n]gem", "notice", x + 77 + 18, cy - round(gr[2] / 2))
			OptText(P, "s[n]u", "Unbound", x + 77 + 18 + gr[1] + 8, cy, 18, "bold", GAMEUI_OPT_NAVY)
		else
			OptText(P, "s[n]u", "Unbound", x + 77 + 18, cy, 18, "reg", GAMEUI_OPT_SOFT)
		OptHitKid(P, "slot[n]", x, top, 77, 77)

/datum/gameui_state/proc/OptHitKid(atom/movable/gameui_piece/P, name, xr, yr, wr, hr)
	var/left = RefFinal(xr + DX("CC"))
	var/top = RefFinal(yr + DY("CC"))
	var/w = RefFinal(xr + wr + DX("CC")) - left
	var/h = RefFinal(yr + hr + DY("CC")) - top
	var/atom/movable/gameui_piece/K = OptKid(P, name)
	K.icon = GameUIBlankIcon(w, h)
	K.maptext = null
	K.fx = left
	K.fy = top
	K.fw = w
	K.fh = h
	K.pixel_x = left - P.fx
	K.pixel_y = (P.fy + P.fh) - (top + h)
	K.mouse_opacity = 2
	P.opt_used += K
	return K

/datum/gameui_state/proc/OptCornerPulse(atom/movable/gameui_piece/K, cn)
	if(!K || K.opt_breath)
		return
	K.opt_breath = 1
	var/d = Scaled(4)
	var/dx = (cn == "corner1" || cn == "corner4") ? -d : d
	var/dy = (cn == "corner1" || cn == "corner2") ? d : -d
	animate(K, transform = matrix().Translate(dx, dy), time = 6, loop = -1, easing = SINE_EASING)
	animate(transform = matrix(), time = 6, easing = SINE_EASING)

/datum/gameui_state/proc/OptLabelKeys(list/r)
	var/list/out = list()
	var/foot = (OptWinKey() == "full") ? "Default@936" : "Default@858"
	var/locked = (r["state"] == "locked")
	switch(r["kind"])
		if("key")
			out += "Primary@492"
			out += "Secondary@596"
			out += foot
			return out
		if("slider")
			out += r["time"] ? "Range@586" : "Range@610"
		if("number")
			out += "Tiles@540"
			out += "Menu_Scale@576"
		if("switch")
			if(r["screen"])
				out += "Tiles@660"
				out += "Menu_Scale@696"
		if("color")
			out += "In_Chat@537"
		if("action")
			out += "Result@472"
			if(!isnull(r["misc_key"]))
				out += "Key@508"
	if(r["kind"] != "action" && !locked && !isnull(r["default"]))
		out += foot
	return out

/proc/GameUIOptBtnId(label)
	return replacetext(replacetext("[label]", " ", ""), "...", "Dots")

/datum/gameui_state/proc/OptButtons(list/r)
	var/list/out = list()
	if(r["state"] == "locked")
		out += list(list(GameUIOptBtnId(r["button"]), "off"))
		return out
	var/changed = !isnull(r["default"]) && "[r["val"]]" != "[r["default"]]"
	var/use = list("UseDefault", changed ? "idle" : "off")
	switch(r["kind"])
		if("switch")
			out += list(list(r["on"] ? "TurnOff" : "TurnOn", "idle"), use)
		if("choice")
			out += list(list("Change", "idle"), use)
		if("slider")
			out += list(list(r["time"] ? "SetTimeDots" : "SetValueDots", "idle"), use)
		if("number")
			out += list(list("SetTilesDots", "idle"), use)
		if("file")
			out += list(list("ChooseIconDots", "idle"), list("UseDefault", r["custom"] ? "idle" : "off"))
		if("color")
			out += list(list("PickColorDots", "idle"), use)
		if("key")
			var/kch = ("[r["k1"]]|[r["k2"]]" != "[r["d1"]]|[r["d2"]]")
			out += list(list("Clear", (r["k1"] && !opt_cap) ? "idle" : "off"), list("UseDefault", (kch && !opt_cap) ? "idle" : "off"))
		else
			out += list(list(GameUIOptBtnId(r["button"]), "idle"))
	return out

/datum/gameui_state/proc/OptViewTiles()
	var/list/vt = C.PanelViewTiles()
	var/mag = max(1, C.world_mag)
	return list(round(vt[1] / mag), round(vt[2] / mag))
