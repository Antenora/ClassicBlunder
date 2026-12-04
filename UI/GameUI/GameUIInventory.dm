#define GAMEUI_INV_FULL 11
#define GAMEUI_INV_CAP 30
#define GAMEUI_INV_FACT_SLOTS 5
#define GAMEUI_INV_GEAR_PAGE 5
#define GAMEUI_INV_JUMP_ROW 3
#define GAMEUI_INV_INK_ALPHA 100

var/global/list/gameui_inv_pages = list("consumables", "clothing", "items")
var/global/list/gameui_inv_hot_order = list(0, 1, 3)
var/global/list/gameui_inv_act_words = list("belt", "drop", "more")

/datum/gameui_state/var/inv_page = 1
/datum/gameui_state/var/inv_zone = "list"
/datum/gameui_state/var/inv_idx = 0
/datum/gameui_state/var/list/inv_top = list()
/datum/gameui_state/var/list/inv_pick = list()
/datum/gameui_state/var/list/inv_rows = list()
/datum/gameui_state/var/inv_hot = 0
/datum/gameui_state/var/inv_busy = 0
/datum/gameui_state/var/obj/Items/inv_moving
/datum/gameui_state/var/list/inv_order
/datum/gameui_state/var/inv_move_from = 0
/datum/gameui_state/var/inv_open_page = 0
/datum/gameui_state/var/obj/Items/inv_want
/datum/gameui_state/var/inv_cut = 0
/datum/gameui_state/var/inv_confirm = 0
/datum/gameui_state/var/inv_watch = 0
/datum/gameui_state/var/obj/Items/inv_last
/datum/gameui_state/var/inv_swapping = 0
/datum/gameui_state/var/inv_queued

/datum/gameui_screen/inventory
	id = "inventory"

/datum/gameui_screen/inventory/proc/Page(datum/gameui_state/S)
	return gameui_inv_pages[clamp(S.inv_page, 1, gameui_inv_pages.len)]

/datum/gameui_screen/inventory/proc/Inv(datum/gameui_state/S)
	return S.doc["inv"]

/datum/gameui_screen/inventory/proc/Rows(client/C, datum/gameui_state/S)
	var/mob/M = C.mob
	var/page = Page(S)
	if(S.inv_moving && S.inv_order)
		S.inv_rows = S.inv_order
	else
		S.inv_rows = M.GameUIInvItems(page)
	var/n = S.inv_rows.len
	var/pick = clamp(GameUINum(S.inv_pick[page], 1), 1, max(1, n))
	var/top = GameUINum(S.inv_top[page], 0)
	if(pick - 1 < top)
		top = pick - 1
	if(pick - 1 > top + GAMEUI_INV_FULL - 1)
		top = pick - GAMEUI_INV_FULL
	top = clamp(top, 0, max(0, n - GAMEUI_INV_FULL))
	S.inv_pick[page] = pick
	S.inv_top[page] = top
	return S.inv_rows

/datum/gameui_screen/inventory/proc/Current(datum/gameui_state/S)
	var/list/rows = S.inv_rows
	var/pick = GameUINum(S.inv_pick[Page(S)], 1)
	if(!rows || pick < 1 || pick > rows.len)
		return null
	return rows[pick]

/datum/gameui_screen/inventory/proc/Slot(datum/gameui_state/S)
	if(!S.inv_rows || !S.inv_rows.len)
		return -1
	var/page = Page(S)
	return GameUINum(S.inv_pick[page], 1) - 1 - GameUINum(S.inv_top[page], 0)

/datum/gameui_screen/inventory/Prepare(client/C, datum/gameui_state/S)
	S.inv_page = S.inv_open_page ? S.inv_open_page : 1
	S.inv_open_page = 0
	S.inv_zone = "list"
	S.inv_idx = 0
	S.inv_busy = 0
	S.inv_moving = null
	S.inv_order = null
	S.inv_confirm = 0
	for(var/p in gameui_inv_pages)
		if(isnull(S.inv_top[p]))
			S.inv_top[p] = 0
			S.inv_pick[p] = 1
	if(S.inv_want)
		Want(C, S, S.inv_want)
		S.inv_want = null
	Rows(C, S)
	S.inv_hot = -1
	InvDetail(C, S, C.mob, list(), Page(S))
	SyncLists(C, S)

/datum/gameui_screen/inventory/proc/Want(client/C, datum/gameui_state/S, obj/Items/I)
	var/mob/M = C.mob
	if(!I || !M || I.loc != M)
		return 0
	var/cat = M.InvClassify(I)
	for(var/i = 1 to gameui_inv_pages.len)
		if(gameui_inv_cats[gameui_inv_pages[i]] == cat)
			var/list/rows = M.GameUIInvItems(gameui_inv_pages[i])
			var/e = rows.Find(I)
			if(e)
				S.inv_page = i
				S.inv_pick[gameui_inv_pages[i]] = e
				return 1
	return 0

/datum/gameui_screen/inventory/proc/SyncLists(client/C, datum/gameui_state/S)
	S.sel["idx"] = S.inv_page - 1
	S.vis["idx"] = S.inv_page - 1
	var/slot = Slot(S)
	S.sel["inv"] = slot
	S.vis["inv"] = slot
	S.sel["wal"] = -1
	S.vis["wal"] = -1
	var/hot = S.inv_moving ? -1 : S.inv_hot
	S.sel["act"] = hot
	S.vis["act"] = hot
	for(var/lid in list("idx_f", "wal_f", "bt_f", "inv_f", "act_f"))
		S.sel[lid] = -1
		S.vis[lid] = -1
	switch(S.inv_zone)
		if("index")
			S.sel["idx_f"] = S.inv_idx
			S.vis["idx_f"] = S.inv_idx
		if("wallet")
			S.sel["wal_f"] = S.inv_idx
			S.vis["wal_f"] = S.inv_idx
		if("belt")
			S.sel["bt_f"] = S.inv_idx
			S.vis["bt_f"] = S.inv_idx
		if("list")
			S.sel["inv_f"] = slot
			S.vis["inv_f"] = slot

/datum/gameui_screen/inventory/proc/ShowFocus(datum/gameui_state/S)
	var/slot = Slot(S)
	if(S.inv_zone == "index")
		S.FocusOn("idx_f", S.inv_idx)
	else
		S.FocusOff("idx_f")
	if(S.inv_zone == "wallet")
		S.FocusOn("wal_f", S.inv_idx)
	else
		S.FocusOff("wal_f")
	if(S.inv_zone == "belt")
		S.FocusOn("bt_f", S.inv_idx)
	else
		S.FocusOff("bt_f")
	if(S.inv_zone == "list" && slot >= 0)
		S.FocusOn("inv_f", slot)
	else
		S.FocusOff("inv_f")

/datum/gameui_screen/inventory/LiveData(client/C)
	var/list/D = list()
	var/mob/M = C.mob
	var/datum/gameui_state/S = C.gameui
	if(!M || !S || !S.doc || S.doc["screen"] != id)
		return D
	Rows(C, S)
	var/page = Page(S)
	D["page"] = page
	InvShell(C, S, M, D)
	InvSpine(C, S, M, D)
	InvList(C, S, M, D, page)
	InvDetail(C, S, M, D, page)
	D["hints"] = HintSet(S, D)
	return D

/datum/gameui_screen/inventory/proc/InvShell(client/C, datum/gameui_state/S, mob/M, list/D)
	var/mn = "[glob.progress.MoneyName]"
	D["money"] = "[Commas(round(M.MoneyTotal()))]"
	if(mn == "Dollars")
		D["money_std"] = 1
	else
		var/list/pl = Inv(S)["plate"]
		D["money_custom"] = 1
		D["money_name"] = mn
		D["money_room"] = pl["value_right"] - pl["label_x"] - S.InvTextRef(mn, "bold", 16) - pl["gap"]
	D["money_ic"] = list('money.dmi', "")

/datum/gameui_screen/inventory/proc/InvSpine(client/C, datum/gameui_state/S, mob/M, list/D)
	D["wal0_v"] = D["money"]
	D["wal1_v"] = "[Commas(round(M.ManaBitsTotal()))]"
	D["wal0_ic"] = list('money.dmi', "")
	D["wal1_ic"] = list('Crystal_Fragments.dmi', "lot")
	for(var/j = 0 to 3)
		var/obj/Items/I = M.BeltSlotItem(j + 1)
		if(I && I.loc == M)
			D["bt[j]_full"] = 1
			D["bt[j]_ic"] = GameUIInvIcon(I)
			D["bt[j]_n"] = "[Commas(max(0, I.BeltCount()))]"
			D["bt[j]_x"] = "×"
		else
			D["bt[j]_empty"] = 1
		var/k = M.KeybindKey("item[j + 1]") || M.KeybindKey("item[j + 1]", 2)
		var/lab = k ? KeyDisplay(k) : ""
		if(lab == "F[j + 1]")
			D["bt[j]_capstd"] = 1
		else
			D["bt[j]_capcustom"] = 1
			D["bt[j]_key"] = length(lab) ? lab : "-"

/datum/gameui_screen/inventory/proc/InvList(client/C, datum/gameui_state/S, mob/M, list/D, page)
	var/list/rows = S.inv_rows
	var/n = rows.len
	var/list/I = Inv(S)
	if(S.inv_moving)
		D["moving"] = 1
	else if(n >= GAMEUI_INV_CAP)
		D["inv_count_full"] = 1
	else
		D["inv_count_part"] = 1
	D["inv_count"] = "[n] / [GAMEUI_INV_CAP]"
	var/top = GameUINum(S.inv_top[page], 0)
	for(var/i = 0 to GAMEUI_INV_FULL - 1)
		var/e = top + i + 1
		if(e > n)
			continue
		var/obj/Items/it = rows[e]
		var/cnt = "[Commas(GameUIInvCount(it))]"
		D["inv[i]"] = list("n" = "[it.name]", "c" = cnt, "x" = "×")
		D["inv[i]_n"] = 1
		D["inv[i]_ic"] = GameUIInvIcon(it)
		var/room = I["name_room"]
		if(GameUIInvWorn(it))
			D["inv[i]_worn"] = 1
			room -= 70
		else if(!istype(it, /obj/Items/Wearables))
			D["inv[i]_c"] = 1
			room -= S.InvTextRef(cnt, "bold", 24) + 34
		D["inv[i]_room"] = room
	D["inv_scroll"] = list(top, n)
	if(n > GAMEUI_INV_FULL)
		D["inv_scrolls"] = 1
	if(n - top > GAMEUI_INV_FULL)
		D["inv_more"] = 1
	if(!n)
		D["empty"] = page

/datum/gameui_screen/inventory/proc/InvDetail(client/C, datum/gameui_state/S, mob/M, list/D, page)
	var/obj/Items/it = Current(S)
	S.inv_cut = 0
	if(it != S.inv_last)
		S.inv_last = it
		S.inv_hot = -1
	if(!it)
		return
	var/list/I = Inv(S)
	var/list/tags = I["tags"]
	D["det_item"] = 1
	D["det_name"] = "[it.name]"
	D["det_kind"] = GameUIInvKind(it)
	var/tag_w = 0
	if(GameUIInvWorn(it))
		D["det_worn"] = 1
		tag_w = tags["worn"]
	else if(it.Stackable)
		var/held = "[Commas(GameUIInvCount(it))]"
		D["det_held"] = held
		tag_w = round(S.InvTextRef(held, "bold", 24) + 0.5) + tags["held"]
	D["det_kind_room"] = I["det_w"] - tag_w
	var/wear = istype(it, /obj/Items/Wearables)
	if(wear)
		D["det_wear"] = 1
		D["det_wornview"] = list(M.icon, it.icon)
		D["det_side"] = GameUIInvIcon(it)
	else
		D["det_pic"] = GameUIInvIcon(it)
	var/list/F = M.GameUIInvFacts(it, (page == "clothing") ? S.inv_rows : null)
	if(F["label"])
		var/list/fi = I["facts"]
		var/list/lead = F["lead"] ? S.InvWrap(F["lead"], I["col_w"], "bold", 24) : list()
		if(lead.len > 2)
			lead.Cut(3)
		var/list/fr = F["rows"]
		var/nf = min(GAMEUI_INV_FACT_SLOTS, lead.len + fr.len)
		var/fy
		if(F["label"] == "wear")
			D["facts"] = "wear"
			fy = fi["wear_fy"]
		else
			D["facts"] = "[F["label"]][nf]"
			fy = fi["ring_cy"] - round((40 * nf + 28) / 2) + 6
		D["facts_fy"] = fy
		var/k = 0
		for(var/line in lead)
			if(k >= GAMEUI_INV_FACT_SLOTS)
				break
			D["df[k]"] = list("b" = line)
			D["df[k]_b"] = 1
			k++
		for(var/list/r in fr)
			if(k >= GAMEUI_INV_FACT_SLOTS)
				break
			D["df[k]"] = list("l" = r[1], "v" = r[2])
			D["df[k]_r"] = 1
			D["df[k]_room"] = I["col_w"] - S.InvTextRef(r[1], "reg", 24) - 16
			k++
	var/txt = GameUIInvDesc(it)
	if(length(txt))
		var/list/dd = I["desc"]
		var/list/res = S.InvDescLines(txt, dd["room"], dd["lines"], dd["px"])
		var/list/lines = res[1]
		S.inv_cut = res[2]
		D["det_desc"] = 1
		for(var/i = 1 to min(lines.len, dd["lines"]))
			D["det_d[i - 1]"] = lines[i]
	var/main = GameUIInvMain(M, it)
	if(main)
		D["act0"] = main
		D["act0_hit"] = 1
	else
		D["act0_off"] = "use"
	if(it.BeltUsable)
		var/bs = M.BeltSlotOf(it)
		var/lbl = "Belt"
		if(bs)
			var/k2 = M.KeybindKey("item[bs]") || M.KeybindKey("item[bs]", 2)
			lbl = "Belt: [k2 ? KeyDisplay(k2) : bs]"
		D["act1"] = "belt"
		D["act1_lbl"] = lbl
		D["act1_hit"] = 1
	else
		D["act1_off"] = "belt"
		D["act1_lbl"] = "Belt"
	if(GameUIInvDroppable(it))
		D["act2"] = "drop"
		D["act2_hit"] = 1
	else
		D["act2_off"] = "drop"
	D["act3"] = "more"
	D["act3_hit"] = 1
	if(S.inv_hot < 0 || !D["act[S.inv_hot]_hit"])
		S.inv_hot = 3
		for(var/h in gameui_inv_hot_order)
			if(D["act[h]_hit"])
				S.inv_hot = h
				break

/datum/gameui_screen/inventory/proc/HintSet(datum/gameui_state/S, list/D)
	if(S.inv_confirm)
		return "confirm"
	if(S.inv_moving)
		return "move"
	switch(S.inv_zone)
		if("index")
			return (S.inv_idx == GAMEUI_INV_JUMP_ROW) ? "jump" : "index"
		if("wallet")
			return "wallet"
		if("belt")
			return "belt"
	if(!D["det_item"])
		return "empty"
	return "list_[HotWord(S, D)]"

/datum/gameui_screen/inventory/proc/HotWord(datum/gameui_state/S, list/D)
	if(S.inv_hot == 0)
		return D["act0"] ? D["act0"] : "use"
	if(S.inv_hot >= 1 && S.inv_hot <= 3)
		return gameui_inv_act_words[S.inv_hot]
	return "more"

/datum/gameui_screen/inventory/AfterLive(client/C, datum/gameui_state/S, changed)
	var/list/I = Inv(S)
	var/ss = S.geo["ss"]
	var/list/fi = I["facts"]
	var/fdy = isnum(S.data["facts_fy"]) ? S.data["facts_fy"] - fi["ref_fy"] : 0
	var/list/met = S.doc["metrics"]
	for(var/atom/movable/gameui_piece/P in S.pieces)
		var/list/it = P.it
		if(it["facts"] && P.kind == "text" && !P.hidden)
			var/list/L = it["live_text"]
			var/px = L["px"][S.geo["set"]]
			var/mh = round(px * met["box"] + 0.5) + 4
			var/cy = (L["cy"] + fdy + S.DY(it["anchor"])) * ss
			var/bottom = cy + met["cap"] * px / 2 + met["desc"] * px
			P.fy = round(bottom + 0.5) - mh
			P.by = P.fy
			P.icy = P.fy + P.fh / 2
			S.Place(P)
		else if(it["id"] == "dt:held_lbl" && S.data["det_held"])
			var/list/H = I["held"]
			var/right = H["right"] - round(S.InvTextRef(S.data["det_held"], "bold", 24) + 0.5) - H["gap"]
			var/base = H["right"] - round(S.InvTextRef(H["sample"], "bold", 24) + 0.5) - H["gap"]
			ShiftArt(S, P, right - base)
		else if(P.kind == "text" && !P.hidden && it["follow"] && it["follow"]["left_of"])
			var/atom/movable/gameui_piece/V = S.FirstOf(it["follow"]["left_of"])
			var/vt = S.TextNow(V)
			var/mt = S.TextNow(P)
			if(vt && mt)
				var/list/VL = V.it["live_text"]
				var/list/ML = it["live_text"]
				var/right = VL["x"] + VL["w"] - S.TextRefW(V, vt) - it["follow"]["gap"]
				var/mw = S.InvTextRefFinal(mt, ML["role"], ML["px"][S.geo["set"]])
				P.fx = round((right + S.DX(it["anchor"])) * ss - mw + 0.5)
				P.icx = P.fx + P.fw / 2
				S.Place(P)
		else if(it["id"] == "ls:gem" && S.data["inv_count_full"])
			var/list/G = I["gem"]
			var/x = G["right"] - round(S.InvTextRef(S.data["inv_count"], "bold", 18) + 0.5) - 8 - G["w"]
			var/x0 = G["right"] - round(S.InvTextRef(G["sample"], "bold", 18) + 0.5) - 8 - G["w"]
			ShiftArt(S, P, x - x0)
	var/hot = S.inv_moving ? -1 : S.inv_hot
	if(S.vis["act"] != hot)
		if(hot < 0)
			S.sel["act"] = -1
			S.vis["act"] = -1
			for(var/atom/movable/gameui_piece/P in S.pieces)
				if(P.lid == "act" && P.shown == 1)
					animate(P)
					P.alpha = S.RestAlpha(P)
		else
			S.SelectNow("act", hot)

/datum/gameui_screen/inventory/proc/ShiftArt(datum/gameui_state/S, atom/movable/gameui_piece/P, dref)
	var/list/vv = S.Variant(P.it["art"][S.geo["set"]], P.it["anchor"])
	var/a = S.DX(P.it["anchor"])
	var/d = (S.geo["ss"] == 1) ? dref : S.RefFinal(dref + a) - S.RefFinal(a)
	P.bx = vv[2] + d
	P.fx = P.bx
	P.icx = P.fx + P.fw / 2
	S.Place(P)

/datum/gameui_screen/inventory/PartApply(client/C, datum/gameui_state/S, atom/movable/gameui_piece/P)
	switch(P.it["sp"])
		if("icon")
			return S.InvIconPart(P)
		if("worn")
			return S.InvWornPart(P)
	return 0

/proc/GameUIInvInk(f, state, col)
	var/key = "[f]|[state]|[col]"
	if(gameui_inv_ink[key])
		return gameui_inv_ink[key]
	if(!f || (!isicon(f) && !isfile(f)))
		return null
	var/icon/I
	if(state && (state in icon_states(f)))
		I = icon(f, state, SOUTH, 1)
	else
		I = icon(f, "", SOUTH, 1)
	if(col)
		I.Blend(col, ICON_MULTIPLY)
	gameui_inv_ink[key] = GameUIInvInkCrop(I)
	return gameui_inv_ink[key]

/proc/GameUIInvInkCrop(icon/I)
	var/w = I.Width()
	var/h = I.Height()
	var/x1 = w + 1
	var/y1 = h + 1
	var/x2 = 0
	var/y2 = 0
	var/ix1 = w + 1
	var/iy1 = h + 1
	var/ix2 = 0
	var/iy2 = 0
	for(var/y = 1 to h)
		for(var/x = 1 to w)
			var/p = I.GetPixel(x, y)
			if(!p)
				continue
			var/list/rgba = rgb2num(p)
			var/a = (rgba.len >= 4) ? rgba[4] : 255
			if(a <= 0)
				continue
			x1 = min(x1, x)
			x2 = max(x2, x)
			y1 = min(y1, y)
			y2 = max(y2, y)
			if(a >= GAMEUI_INV_INK_ALPHA)
				ix1 = min(ix1, x)
				ix2 = max(ix2, x)
				iy1 = min(iy1, y)
				iy2 = max(iy2, y)
	if(x2 < x1)
		return list(null, 0, 0, 0.5, 0.5)
	I.Crop(x1, y1, x2, y2)
	var/cw = x2 - x1 + 1
	var/ch = y2 - y1 + 1
	if(ix2 < ix1)
		ix1 = x1
		ix2 = x2
		iy1 = y1
		iy2 = y2
	var/l = ix1 - x1
	var/r = ix2 - x1 + 1
	var/t = y2 - iy2
	var/b = y2 - iy1 + 1
	return list(fcopy_rsc(I), cw, ch, (l + r) / 2 / cw, (t + b) / 2 / ch)

/proc/GameUIInvWornInk(f_body, f_item)
	var/key = "worn:[f_body]|[f_item]"
	if(gameui_inv_ink[key])
		return gameui_inv_ink[key]
	var/icon/B = f_body ? icon(f_body, "", SOUTH, 1) : icon('UI/Blank.dmi')
	if(f_item)
		B.Blend(icon(f_item, "", SOUTH, 1), ICON_OVERLAY)
	gameui_inv_ink[key] = GameUIInvInkCrop(B)
	return gameui_inv_ink[key]

/proc/GameUIInvFloorDiv(a, b)
	return round(a / b)

/proc/GameUIInvFit(w, h, list/room, cap, f)
	return max(1, min(GameUIRoundHalfEven(cap * f), GameUIInvFloorDiv(room[1] * f, w), GameUIInvFloorDiv(room[2] * f, h)))

/datum/gameui_state/proc/InvMults(rule, w, h, k)
	var/list/I = doc["inv"]
	var/ss = geo["ss"]
	switch(rule)
		if("row")
			var/kr = GameUIInvFit(w, h, I["row_room"], I["row_cap"], 1)
			return list(kr, kr)
		if("belt")
			var/kb = GameUIInvFit(w, h, I["belt_room"], I["belt_cap"], 1)
			return list(kb, kb)
		if("big", "side")
			var/list/room = (rule == "big") ? I["detail_room"] : I["side_room"]
			return list(InvBig(w, h, room, 1), InvBig(w, h, room, ss))
		if("scaled")
			return list(k, (ss == 1) ? k : max(1, GameUIRoundHalfEven(k * ss)))
	return list(1, 1)

/datum/gameui_state/proc/InvBig(w, h, list/room, f)
	var/list/I = doc["inv"]
	var/cap = max(GameUIRoundHalfEven(I["detail_floor"] * f), 3 * GameUIInvFit(w, h, I["row_room"], I["row_cap"], f))
	return max(1, min(cap, GameUIInvFloorDiv(room[1] * f, w), GameUIInvFloorDiv(room[2] * f, h)))

/datum/gameui_state/proc/InvPlace(atom/movable/gameui_piece/P, list/ink, cx, cy, k1, kf)
	var/res = ink[1]
	var/w = ink[2]
	var/h = ink[3]
	var/ax = ink[4]
	var/ay = ink[5]
	var/ss = geo["ss"]
	var/a = P.it["anchor"]
	var/x0 = cx + DX(a) - GameUIRoundHalfEven(ax * w * k1)
	var/y0 = cy + DY(a) - GameUIRoundHalfEven(ay * h * k1)
	var/left
	var/top
	if(ss == 1)
		left = x0
		top = y0
	else
		left = GameUIRoundHalfEven((x0 + ax * w * k1) * ss - ax * w * kf)
		top = GameUIRoundHalfEven((y0 + ay * h * k1) * ss - ay * h * kf)
	P.icon = null
	P.icon_state = null
	P.maptext = null
	var/obj/D = new
	D.icon = res
	D.plane = FLOAT_PLANE
	D.layer = FLOAT_LAYER
	D.mouse_opacity = 0
	D.appearance_flags = PIXEL_SCALE | KEEP_TOGETHER
	D.transform = matrix(kf, 0, (kf - 1) * w / 2, 0, kf, (kf - 1) * h / 2)
	P.vis_contents.Cut()
	P.vis_contents += D
	P.appearance_flags = PIXEL_SCALE | KEEP_TOGETHER
	P.fx = left
	P.fy = top
	P.bx = left
	P.by = top
	P.fw = w * kf
	P.fh = h * kf
	P.mult = kf
	P.icx = left + P.fw / 2
	P.icy = top + P.fh / 2
	Place(P)

/datum/gameui_state/proc/InvIconPart(atom/movable/gameui_piece/P)
	var/list/sp = P.it["icon"]
	var/list/v = data[sp["bind"]]
	if(!islist(v) || !v[1])
		P.vis_contents.Cut()
		return 0
	var/list/ink = GameUIInvInk(v[1], (v.len >= 2) ? v[2] : "", (v.len >= 3) ? v[3] : null)
	if(!ink || !ink[1])
		P.vis_contents.Cut()
		return 0
	var/list/c = sp["c"]
	var/list/m = InvMults(sp["rule"], ink[2], ink[3], GameUINum(sp["k"], 1))
	InvPlace(P, ink, c[1], c[2], m[1], m[2])
	return 1

/datum/gameui_state/proc/InvWornPart(atom/movable/gameui_piece/P)
	var/list/sp = P.it["icon"]
	var/list/v = data[sp["bind"]]
	if(!islist(v))
		P.vis_contents.Cut()
		return 0
	var/list/ink = GameUIInvWornInk(v[1], v[2])
	if(!ink || !ink[1])
		P.vis_contents.Cut()
		return 0
	var/list/c = sp["c"]
	var/k = GameUINum(sp["k"], 8)
	var/ss = geo["ss"]
	InvPlace(P, ink, c[1], c[2], k, (ss == 1) ? k : max(1, GameUIRoundHalfEven(k * ss)))
	return 1

/datum/gameui_screen/inventory/proc/Refresh(client/C, datum/gameui_state/S, list/refresh)
	if(!S.open || S.screen != src)
		return
	var/list/nd = LiveData(C)
	var/list/kinds = list("det" = list("sout", "sin", "sin"), "hints" = list("hout", "hin", "hin"))
	S.Transit(nd, kinds, refresh)

/datum/gameui_screen/inventory/proc/GoPage(client/C, datum/gameui_state/S, n)
	n = GameUIMod(n - 1, gameui_inv_pages.len) + 1
	if(n == S.inv_page || S.inv_busy)
		return
	S.inv_busy = 1
	S.inv_swapping = 1
	S.inv_queued = null
	var/out = 0
	for(var/atom/movable/gameui_piece/P in S.pieces)
		if(P.shown == 1 && (P.group == "pg" || P.group == "det"))
			out = max(out, S.Exit(P, "pout", 0))
	var/oldp = Page(S)
	S.inv_page = n
	if(S.inv_zone == "index")
		S.inv_idx = n - 1
	S.SelectNow("idx", n - 1)
	S.inv_hot = -1
	spawn(max(1, round(out, 1)))
		if(S.open && S.screen == src && C)
			Rows(C, S)
			var/list/nd = LiveData(C)
			SyncLists(C, S)
			var/list/kinds = list("pg" = list("pout", "pin", "pin"), "det" = list("pout", "pin", "pin"), "hints" = list("hout", "hin", "hin"))
			S.Transit(nd, kinds, list("hints"))
			ShowFocus(S)
			S.Log("inv page [oldp]->[Page(S)]")
		S.inv_busy = 0
		S.inv_swapping = 0
		var/q = S.inv_queued
		S.inv_queued = null
		if(q && S.open && S.screen == src && C)
			Key(C, S, q)

/datum/gameui_screen/inventory/proc/SetZone(client/C, datum/gameui_state/S, zone, idx = 0)
	S.inv_zone = zone
	S.inv_idx = idx
	S.FocusOff("act_f")
	ShowFocus(S)
	Refresh(C, S, null)

/datum/gameui_screen/inventory/proc/Pick(client/C, datum/gameui_state/S, e)
	var/n = S.inv_rows.len
	if(!n)
		return 0
	var/page = Page(S)
	e = clamp(e, 1, n)
	var/same = (e == S.inv_pick[page])
	var/top = GameUINum(S.inv_top[page], 0)
	if(e - 1 < top)
		top = e - 1
	if(e - 1 > top + GAMEUI_INV_FULL - 1)
		top = e - GAMEUI_INV_FULL
	S.inv_pick[page] = e
	S.inv_top[page] = top
	var/slot = e - 1 - top
	S.SelectNow("inv", slot)
	if(S.inv_zone == "list")
		S.FocusOn("inv_f", slot)
	if(!same)
		S.inv_hot = -1
		Refresh(C, S, list("det"))
	return 1

/datum/gameui_screen/inventory/proc/Scroll(client/C, datum/gameui_state/S, d)
	var/page = Page(S)
	var/n = S.inv_rows.len
	var/top = clamp(GameUINum(S.inv_top[page], 0) + d, 0, max(0, n - GAMEUI_INV_FULL))
	if(top == S.inv_top[page])
		return
	var/pick = GameUINum(S.inv_pick[page], 1)
	if(pick - 1 < top)
		pick = top + 1
	if(pick - 1 > top + GAMEUI_INV_FULL - 1)
		pick = top + GAMEUI_INV_FULL
	var/changed = (pick != S.inv_pick[page])
	S.inv_top[page] = top
	S.inv_pick[page] = pick
	var/slot = pick - 1 - top
	S.sel["inv"] = slot
	S.vis["inv"] = slot
	for(var/atom/movable/gameui_piece/P in S.pieces)
		if(P.lid == "inv" && P.shown == 1 && (P.role == "idle" || P.role == "sel"))
			animate(P)
			P.transform = null
			P.color = null
			P.alpha = S.RestAlpha(P)
	if(S.inv_zone == "list")
		S.FocusOn("inv_f", slot)
	if(changed)
		S.inv_hot = -1
	Refresh(C, S, changed ? list("det") : null)

/datum/gameui_screen/inventory/proc/LiveSlots(datum/gameui_state/S)
	var/list/out = list()
	for(var/i = 0 to 3)
		if(S.data["act[i]_hit"])
			out += i
	return out

/datum/gameui_screen/inventory/proc/MoveHot(client/C, datum/gameui_state/S, d)
	var/list/slots = LiveSlots(S)
	if(!slots.len)
		return 0
	var/i = slots.Find(S.inv_hot)
	if(!i)
		i = (d > 0) ? 0 : slots.len + 1
	var/j = i + d
	if(j < 1 || j > slots.len)
		return 0
	S.inv_hot = slots[j]
	S.SelectNow("act", S.inv_hot)
	Refresh(C, S, null)
	return 1

/datum/gameui_screen/inventory/Key(client/C, datum/gameui_state/S, k)
	if(S.inv_busy)
		if(S.inv_swapping && k != "ESCAPE")
			S.inv_queued = k
		return 1
	if(S.inv_moving)
		MoveKey(C, S, k)
		return 1
	switch(k)
		if("PAGE_PREV")
			GoPage(C, S, S.inv_page - 1)
		if("PAGE_NEXT")
			GoPage(C, S, S.inv_page + 1)
		if("UP", "DOWN")
			var/d = (k == "UP") ? -1 : 1
			switch(S.inv_zone)
				if("list")
					Pick(C, S, GameUINum(S.inv_pick[Page(S)], 1) + d)
				if("index")
					var/r = S.inv_idx + d
					if(r > 3)
						SetZone(C, S, "wallet", 0)
					else
						S.inv_idx = clamp(r, 0, 3)
						S.FocusOn("idx_f", S.inv_idx)
						Refresh(C, S, null)
				if("wallet")
					var/r2 = S.inv_idx + d
					if(r2 < 0)
						SetZone(C, S, "index", 3)
					else if(r2 > 1)
						SetZone(C, S, "belt", 0)
					else
						S.inv_idx = r2
						S.FocusOn("wal_f", r2)
				if("belt")
					if(d < 0)
						SetZone(C, S, "wallet", 1)
		if("LEFT")
			switch(S.inv_zone)
				if("list")
					if(!MoveHot(C, S, -1))
						SetZone(C, S, "index", S.inv_page - 1)
				if("belt")
					if(S.inv_idx > 0)
						S.inv_idx--
						S.FocusOn("bt_f", S.inv_idx)
		if("RIGHT")
			switch(S.inv_zone)
				if("list")
					MoveHot(C, S, 1)
				if("index", "wallet")
					SetZone(C, S, "list")
				if("belt")
					if(S.inv_idx < 3)
						S.inv_idx++
						S.FocusOn("bt_f", S.inv_idx)
					else
						SetZone(C, S, "list")
		if("RETURN")
			switch(S.inv_zone)
				if("list")
					if(!Current(S))
						S.Deny("inv")
					else
						Press(C, S, S.inv_hot)
				if("index")
					IndexEnter(C, S, S.inv_idx)
				if("wallet")
					DropWallet(C, S, S.inv_idx)
				if("belt")
					ClearBelt(C, S, S.inv_idx)
		if("ESCAPE")
			if(S.inv_zone != "list")
				SetZone(C, S, "list")
				return 1
			return 0
	return 1

/datum/gameui_screen/inventory/proc/IndexEnter(client/C, datum/gameui_state/S, row)
	if(row == GAMEUI_INV_JUMP_ROW)
		Jump(C, S)
		return
	if(row == S.inv_page - 1)
		SetZone(C, S, "list")
		return
	GoPage(C, S, row + 1)

/datum/gameui_screen/inventory/proc/Jump(client/C, datum/gameui_state/S)
	S.inv_busy = 1
	S.SelectNow("idx", GAMEUI_INV_JUMP_ROW)
	S.PressFx("idx", 1)
	spawn(2)
		S.inv_busy = 0
		if(S.open && S.screen == src)
			S.ch_open_page = GAMEUI_INV_GEAR_PAGE
			S.Go("character")

/datum/gameui_screen/inventory/Mouse(client/C, datum/gameui_state/S, atom/movable/gameui_piece/P, act)
	if(S.inv_busy)
		return 1
	if(act == "wheel_up" || act == "wheel_down")
		if(!S.inv_moving)
			Scroll(C, S, (act == "wheel_up") ? -1 : 1)
		return 1
	if(P.role != "hit" || P.shown != 1 || S.inv_moving)
		return 1
	var/row = P.row
	switch(P.lid)
		if("idx_f")
			if(act == "hover")
				if(S.inv_zone != "index")
					SetZone(C, S, "index", row)
				else if(S.inv_idx != row)
					S.inv_idx = row
					S.FocusOn("idx_f", row)
					Refresh(C, S, null)
			else if(act == "click")
				IndexEnter(C, S, row)
		if("wal_f")
			if(act == "hover")
				if(S.inv_zone != "wallet")
					SetZone(C, S, "wallet", row)
				else
					S.inv_idx = row
					S.FocusOn("wal_f", row)
			else if(act == "click")
				DropWallet(C, S, row)
		if("bt_f")
			if(act == "hover")
				if(S.inv_zone != "belt")
					SetZone(C, S, "belt", row)
				else
					S.inv_idx = row
					S.FocusOn("bt_f", row)
			else if(act == "click")
				ClearBelt(C, S, row)
		if("inv_f")
			if(act == "hover")
				S.FocusOff("act_f")
				if(S.inv_zone != "list")
					S.inv_zone = "list"
					ShowFocus(S)
					Refresh(C, S, null)
				S.FocusOn("inv_f", row)
			else if(act == "down")
				var/e = GameUINum(S.inv_top[Page(S)], 0) + row + 1
				if(Pick(C, S, e))
					S.pressed = "inv:[row]"
					S.PressFx("inv", 1)
		if("act_f")
			if(!(row in LiveSlots(S)))
				return 1
			if(act == "hover")
				var/rz = 0
				if(S.inv_zone != "list")
					S.inv_zone = "list"
					ShowFocus(S)
					rz = 1
				if(S.inv_hot != row)
					S.inv_hot = row
					S.SelectNow("act", row)
					rz = 1
				if(rz)
					Refresh(C, S, null)
				S.FocusOn("act_f", row)
			else if(act == "down")
				S.inv_hot = row
				S.SelectNow("act", row)
				S.pressed = "act:[row]"
				S.PressFx("act", 1)
			else if(act == "click")
				spawn(1)
					if(S.open && C && S.screen == src)
						Do(C, S, row)
	return 1

/datum/gameui_screen/inventory/proc/Press(client/C, datum/gameui_state/S, slot)
	if(!(slot in LiveSlots(S)))
		S.Deny("act")
		return
	S.SelectNow("act", slot)
	S.PressFx("act", 1)
	spawn(3)
		if(S.open)
			S.PressFx("act", 0)
	spawn(4)
		if(S.open && C && S.screen == src)
			Do(C, S, slot)

/datum/gameui_screen/inventory/proc/Watch(client/C, datum/gameui_state/S)
	set waitfor = 0
	var/tok = ++S.inv_watch
	var/until = world.time + 20
	while(S.open && C && !C.np_open && world.time < until && tok == S.inv_watch)
		sleep(1)
	if(!S.open || !C || !C.np_open || tok != S.inv_watch)
		return
	S.inv_busy = 1
	S.KeysToGame()
	while(S.open && C && C.np_open)
		sleep(1)
	S.inv_busy = 0
	if(S.open && C && S.screen == src && tok == S.inv_watch)
		S.KeysToMenu()
		Refresh(C, S, list("det"))

/datum/gameui_screen/inventory/proc/Do(client/C, datum/gameui_state/S, slot)
	var/mob/M = C.mob
	var/obj/Items/it = Current(S)
	if(!M || !it || it.loc != M)
		return
	var/key = S.data["act[slot]"]
	if(!S.data["act[slot]_hit"])
		S.Deny("act")
		return
	switch(slot)
		if(0)
			Main(C, S, it, key)
		if(1)
			BeltAct(C, S, it)
		if(2)
			DropAct(C, S, it)
		if(3)
			MoreAct(C, S, it)

/datum/gameui_screen/inventory/proc/Main(client/C, datum/gameui_state/S, obj/Items/it, key)
	var/mob/M = C.mob
	Watch(C, S)
	usr = M
	switch(key)
		if("deploy")
			var/obj/Items/Capsule/Cp = it
			Cp.CapsuleDeploy(M)
		if("fit")
			if(it.type == /obj/Items/Gear/Prosthetic_Limb)
				M.ProstheticFitUse(it)
			else
				it.Click()
		else
			it.Click()
	if(S.open && S.screen == src)
		Refresh(C, S, list("det"))

/datum/gameui_screen/inventory/proc/BeltAct(client/C, datum/gameui_state/S, obj/Items/it)
	var/mob/M = C.mob
	var/bs = M.BeltSlotOf(it)
	if(bs)
		M.BeltClear(bs)
	else
		var/n = M.BeltFirstFree()
		if(!n)
			M << "<font color='#ff6b6b'>Your belt is full.</font>"
			S.Deny("act")
			return
		M.BeltSet(n, it)
	C.GameUIHudBelt()
	Refresh(C, S, list("det"))

/datum/gameui_screen/inventory/proc/DropAct(client/C, datum/gameui_state/S, obj/Items/it)
	var/mob/M = C.mob
	if(it.Stackable && it.TotalStack > 1)
		Watch(C, S)
		usr = M
		it.DropItem()
		if(S.open && S.screen == src)
			Refresh(C, S, list("det"))
		return
	S.inv_confirm = 1
	Refresh(C, S, null)
	var/list/req = list("name" = "[it.name]", "icon" = list(it.icon, it.icon_state), "lines" = list("Drop it on the ground?", "It lands in front of you."),
		"yes" = "Drop", "no" = "Cancel", "target" = src, "proc" = "DropAnswer", "item" = it)
	if(!S.Popup(req))
		S.inv_confirm = 0
		Refresh(C, S, null)

/datum/gameui_screen/inventory/proc/DropAnswer(datum/gameui_state/S, yes, list/r)
	S.inv_confirm = 0
	var/client/C = S.C
	if(!C || !C.mob)
		return
	var/obj/Items/it = r["item"]
	if(yes && it && it.loc == C.mob)
		usr = C.mob
		it.DropItem()
	if(S.open && S.screen == src)
		Refresh(C, S, list("det"))

/datum/gameui_screen/inventory/proc/MoreRows(client/C, datum/gameui_state/S, obj/Items/it)
	var/list/opts = list("Move in List")
	if(S.inv_cut)
		opts += "Read All"
	if(IsCustomizableItem(it))
		opts += "Rename"
		opts += "Customize"
	if(istype(it, /obj/Items/Wearables))
		if(CanBeHat(it))
			opts += "Hat: [it.IsHat ? "On" : "Off"]"
		opts += "Layer: [GameUIInvLayerName(it.LayerPriority)]"
	if(TechFieldRecipeFor(it.type))
		opts += "Make More"
	if(istype(it, /obj/Items/Gear) && it:sockets)
		opts += "Socket Chip"
		if(length(it:socket_chips))
			opts += "Unsocket Chip"
	return opts

/datum/gameui_screen/inventory/proc/MoreAct(client/C, datum/gameui_state/S, obj/Items/it)
	var/mob/M = C.mob
	var/list/opts = MoreRows(C, S, it)
	Watch(C, S)
	var/pick = Ask(M, "Choose what to do with [it.name].", "More", null, "pick", opts, 1)
	if(!pick || !S.open || S.screen != src || !it || it.loc != M)
		return
	sleep(1)
	MoreDo(C, S, it, "[pick]")

/datum/gameui_screen/inventory/proc/MoreDo(client/C, datum/gameui_state/S, obj/Items/it, pick)
	var/mob/M = C.mob
	if(pick == "Move in List")
		StartMove(C, S, it)
		return
	if(pick == "Read All")
		Watch(C, S)
		Ask(M, GameUIInvDesc(it), "[it.name]", null, "confirm", null, 1, "Close")
		return
	if(pick == "Rename")
		Watch(C, S)
		var/nn = Ask(M, "Enter a new name for [it.name].", "Rename", it.name, "text", null, 1)
		if(!isnull(nn) && length(nn) && it)
			it.name = nn
		Refresh(C, S, list("det"))
		return
	if(pick == "Customize")
		Watch(C, S)
		C.CustomizeItem(it)
		return
	if(findtext(pick, "Hat:") == 1)
		it.IsHat = !it.IsHat
		if(findtext(it.suffix, "Equipped"))
			M.AppearanceOff()
			M.AppearanceOn()
		Refresh(C, S, list("det"))
		return
	if(findtext(pick, "Layer:") == 1)
		Watch(C, S)
		usr = M
		it.Set_Layer()
		Refresh(C, S, list("det"))
		return
	if(pick == "Make More")
		var/datum/craft_recipe/lifecraft/R = TechFieldRecipeFor(it.type)
		if(R)
			S.Close()
			spawn(2)
				if(C)
					C.TechFieldCraftOpen(R.id)
		return
	if(pick == "Socket Chip" || pick == "Unsocket Chip")
		Watch(C, S)
		if(pick == "Socket Chip")
			M.ExoSocketPick(it)
		else
			M.ExoUnsocketPick(it)
		Refresh(C, S, list("det"))

/datum/gameui_screen/inventory/proc/StartMove(client/C, datum/gameui_state/S, obj/Items/it)
	var/list/rows = S.inv_rows
	var/i = rows.Find(it)
	if(!i)
		return
	S.inv_order = rows.Copy()
	S.inv_moving = it
	S.inv_move_from = i
	S.inv_zone = "list"
	S.FocusOff("act_f")
	ShowFocus(S)
	Refresh(C, S, null)

/datum/gameui_screen/inventory/proc/MoveKey(client/C, datum/gameui_state/S, k)
	var/list/order = S.inv_order
	var/obj/Items/it = S.inv_moving
	var/i = order ? order.Find(it) : 0
	if(!i)
		EndMove(C, S, 0)
		return
	switch(k)
		if("UP", "DOWN")
			var/j = i + ((k == "UP") ? -1 : 1)
			if(j < 1 || j > order.len)
				S.Deny("inv")
				return
			order.Swap(i, j)
			var/page = Page(S)
			S.inv_pick[page] = j
			Rows(C, S)
			var/slot = Slot(S)
			S.SelectNow("inv", slot)
			S.FocusOn("inv_f", slot)
			Refresh(C, S, list("det"))
		if("RETURN")
			EndMove(C, S, 1)
		if("ESCAPE")
			EndMove(C, S, 0)

/datum/gameui_screen/inventory/proc/EndMove(client/C, datum/gameui_state/S, place)
	var/mob/M = C.mob
	var/list/order = S.inv_order
	var/obj/Items/it = S.inv_moving
	var/page = Page(S)
	S.inv_moving = null
	S.inv_order = null
	if(place && order && M)
		for(var/i = 1 to order.len)
			var/obj/Items/I = order[i]
			I.invSlot = i
		if(page == "clothing")
			M.RecomputeClothesLayerPriority()
	Rows(C, S)
	var/e = it ? S.inv_rows.Find(it) : 0
	if(!place)
		e = S.inv_move_from
	if(e)
		S.inv_pick[page] = e
		Rows(C, S)
	S.inv_hot = -1
	var/slot = Slot(S)
	S.SelectNow("inv", slot)
	ShowFocus(S)
	Refresh(C, S, list("det"))

/datum/gameui_screen/inventory/proc/DropWallet(client/C, datum/gameui_state/S, row)
	var/mob/M = C.mob
	if(!M)
		return
	var/total = row ? M.ManaBitsTotal() : M.MoneyTotal()
	if(total < 1)
		S.Shake(S.PiecesOf("wal:r[row]") + S.PiecesOf("wal:v[row]_i"), list(7, -4, 2), 0.45)
		return
	S.SelectNow("wal", row)
	Watch(C, S)
	C.DropCurrency(row ? "mana" : "money")
	spawn(0)
		var/until = world.time + 20
		while(S.open && C && !C.np_open && world.time < until)
			sleep(1)
		while(S.open && C && C.np_open)
			sleep(1)
		if(S.open && S.screen == src)
			S.SelectNow("wal", -1)

/datum/gameui_screen/inventory/proc/ClearBelt(client/C, datum/gameui_state/S, row)
	var/mob/M = C.mob
	if(!M || !M.BeltSlotItem(row + 1))
		var/list/pl = S.PiecesOf("bt:te[row]") + S.PiecesOf("bt:e[row]")
		S.Shake(pl, list(7, -4, 2), 0.45)
		return
	M.BeltClear(row + 1)
	C.GameUIHudBelt()
	Refresh(C, S, list("det"))

/datum/gameui_screen/inventory/Closed(client/C, datum/gameui_state/S)
	S.inv_moving = null
	S.inv_order = null
	S.inv_busy = 0
	S.inv_confirm = 0
	S.inv_watch++

/client/proc/GameUIInventoryOpen()
	return gameui && gameui.open && gameui.screen && gameui.screen.id == "inventory"

/client/proc/GameUIInventoryOpenScreen()
	if(!mob)
		return
	var/datum/gameui_state/S = GameUI()
	if(S.open)
		if(S.screen && S.screen.id != "inventory")
			S.Go("inventory")
		return
	S.Open("inventory")

/client/proc/GameUIInventoryClose()
	if(GameUIInventoryOpen())
		gameui.Close()

/client/proc/GameUIInventoryRefresh()
	if(!GameUIInventoryOpen() || gameui.inv_busy)
		return
	var/datum/gameui_screen/inventory/I = gameui.screen
	I.Refresh(src, gameui, null)

/client/proc/GameUIInventoryShow(obj/Items/it)
	if(!mob || !it)
		return
	if(GameUIInventoryOpen())
		var/datum/gameui_screen/inventory/I = gameui.screen
		var/oldp = gameui.inv_page
		if(I.Want(src, gameui, it))
			if(gameui.inv_page != oldp)
				var/np = gameui.inv_page
				gameui.inv_page = oldp
				I.GoPage(src, gameui, np)
			else
				I.Rows(src, gameui)
				I.SyncLists(src, gameui)
				I.Refresh(src, gameui, list("det"))
		return
	GameUI().inv_want = it
	GameUIInventoryOpenScreen()
