#define GAMEUI_CHAR_LIST_FULL 11
#define GAMEUI_CHAR_GEAR_FULL 4
#define GAMEUI_CHAR_DESC_LINES 16
#define GAMEUI_CHAR_BUFFS 5

var/global/list/gameui_char_pages = list("overview", "power", "passives", "customize", "gear", "personal")
var/global/list/gameui_char_lists = list("passives" = "pas", "customize" = "cus", "gear" = "gr")
var/global/list/gameui_char_acts = list("customize" = "ca", "gear" = "ga", "personal" = "pa")

/datum/gameui_state/var/ch_page = 1
/datum/gameui_state/var/ch_zone = "index"
/datum/gameui_state/var/ch_idx = 0
/datum/gameui_state/var/list/ch_top = list()
/datum/gameui_state/var/list/ch_pick = list()
/datum/gameui_state/var/list/ch_rows = list()
/datum/gameui_state/var/ch_busy = 0
/datum/gameui_state/var/ch_open_page = 0

/datum/gameui_screen/character
	id = "character"

/datum/gameui_screen/character/proc/PageName(datum/gameui_state/S)
	return gameui_char_pages[clamp(S.ch_page, 1, gameui_char_pages.len)]

/datum/gameui_screen/character/proc/ListOf(datum/gameui_state/S)
	return gameui_char_lists[PageName(S)]

/datum/gameui_screen/character/proc/ActOf(datum/gameui_state/S)
	return gameui_char_acts[PageName(S)]

/datum/gameui_screen/character/proc/DefaultZone(page)
	if(page in list("overview", "power"))
		return "index"
	if(page == "personal")
		return "act"
	return "list"

/datum/gameui_screen/character/Prepare(client/C, datum/gameui_state/S)
	S.ch_page = 1
	S.ch_zone = "index"
	S.ch_idx = 0
	S.ch_busy = 0
	if(S.ch_open_page)
		S.ch_page = clamp(S.ch_open_page, 1, gameui_char_pages.len)
		S.ch_zone = DefaultZone(PageName(S))
		S.ch_idx = S.ch_page - 1
		S.ch_open_page = 0
	for(var/lid in list("pas", "cus", "gr"))
		if(isnull(S.ch_top[lid]))
			S.ch_top[lid] = 0
			S.ch_pick[lid] = 1
	SyncLists(C, S)

/datum/gameui_screen/character/proc/SyncLists(client/C, datum/gameui_state/S)
	var/page = PageName(S)
	S.sel["idx"] = S.ch_page - 1
	S.vis["idx"] = S.ch_page - 1
	for(var/lid in list("pas", "cus", "gr"))
		var/slot = GameUINum(S.ch_pick[lid], 1) - 1 - GameUINum(S.ch_top[lid], 0)
		S.sel[lid] = slot
		S.vis[lid] = slot
	for(var/lid in list("idx_f", "pas_f", "cus_f", "gr_f", "eq_f", "ga_f", "ca_f", "pa_f"))
		S.sel[lid] = -1
		S.vis[lid] = -1
	for(var/al in list("ga", "ca", "pa"))
		if(isnull(S.sel[al]) || S.sel[al] < 0)
			S.sel[al] = 0
			S.vis[al] = 0
	switch(S.ch_zone)
		if("index")
			S.sel["idx_f"] = S.ch_idx
			S.vis["idx_f"] = S.ch_idx
		if("list")
			var/lid = gameui_char_lists[page]
			if(lid)
				S.sel["[lid]_f"] = S.sel[lid]
				S.vis["[lid]_f"] = S.vis[lid]
		if("act")
			var/al = gameui_char_acts[page]
			if(al)
				S.sel["[al]_f"] = S.sel[al]
				S.vis["[al]_f"] = S.vis[al]

/datum/gameui_screen/character/LiveData(client/C)
	var/list/D = list()
	var/mob/M = C.mob
	var/datum/gameui_state/S = C.gameui
	if(!M || !S)
		return D
	var/page = PageName(S)
	CharShell(C, S, M, D, page)
	switch(page)
		if("overview")
			CharOverview(C, S, M, D)
		if("power")
			CharPower(C, S, M, D)
		if("passives")
			CharPassives(C, S, M, D)
		if("customize")
			CharCustomize(C, S, M, D)
		if("gear")
			CharGear(C, S, M, D)
		if("personal")
			CharPersonal(C, S, M, D)
	D["new_passives"] = M.GameUIAnyNewPassive() ? 1 : ""
	return D

/datum/gameui_screen/character/AfterLive(client/C, datum/gameui_state/S, changed)
	if(PageName(S) == "overview")
		PlaceIdentity(S)

/datum/gameui_screen/character/proc/PlaceIdentity(datum/gameui_state/S)
	var/list/idt = S.doc["char"]["ident"]
	var/list/texts = idt["texts"]
	var/list/marks = idt["marks"]
	var/list/parts = list()
	var/list/pcs = list()
	for(var/id in texts)
		var/atom/movable/gameui_piece/T = S.FirstOf(id)
		var/t = S.TextNow(T)
		if(T && t && !T.hidden)
			parts += t
			pcs += T
	if(!parts.len)
		return
	var/list/ws = list()
	var/iw = 0
	for(var/i = 1 to parts.len)
		var/w = S.TextRefW(pcs[i], parts[i])
		ws += w
		iw += w
	iw += (parts.len - 1) * (idt["after"] + idt["mark_w"])
	var/ix = idt["cx"] - iw / 2
	var/ss = S.geo["ss"]
	for(var/i = 1 to parts.len)
		var/atom/movable/gameui_piece/T = pcs[i]
		T.fx = round((ix + S.DX(T.it["anchor"])) * ss + 0.5)
		T.icx = T.fx + T.fw / 2
		S.Place(T)
		ix += ws[i]
		if(i < parts.len)
			var/atom/movable/gameui_piece/MK = S.FirstOf(marks[i])
			if(MK)
				var/list/fa = MK.it["follow_art"][S.geo["set"]]
				var/list/off = fa["off"]
				MK.fx = S.RefFinal(ix + idt["gap"] + S.DX(MK.it["anchor"])) + off[1]
				MK.fy = S.RefFinal(idt["y"] + S.DY(MK.it["anchor"])) + off[2]
				MK.icx = MK.fx + MK.fw / 2
				MK.icy = MK.fy + MK.fh / 2
				S.Place(MK)
			ix += idt["after"] + idt["mark_w"]

/datum/gameui_screen/character/proc/Refresh(client/C, datum/gameui_state/S, list/refresh)
	var/list/nd = LiveData(C)
	var/list/kinds = list("det" = list("sout", "sin", "sin"), "hints" = list("hout", "hin", "hin"))
	S.Transit(nd, kinds, refresh)

/datum/gameui_screen/character/proc/GoPage(client/C, datum/gameui_state/S, n)
	n = GameUIMod(n - 1, gameui_char_pages.len) + 1
	if(n == S.ch_page)
		return
	var/oldp = PageName(S)
	S.ch_page = n
	var/page = PageName(S)
	S.ch_zone = DefaultZone(page)
	S.ch_idx = n - 1
	var/nb = (oldp in list("overview", "power", "personal")) && (page in list("overview", "power", "personal"))
	S.SelectNow("idx", n - 1)
	SyncLists(C, S)
	ShowFocus(S)
	var/list/kinds = list("hints" = list("hout", "hin", "hin"))
	if(nb)
		kinds["binder_rows"] = list("pout", "pin", "sin")
	else
		kinds["binder"] = list("nbout", "nbin", "nbin")
		kinds["binder_rows"] = list("nbout", "nbin", "sin")
	S.Transit(LiveData(C), kinds, null)
	ResetAct(C, S)
	S.Log("char page [oldp]->[page]")

/datum/gameui_screen/character/proc/ResetAct(client/C, datum/gameui_state/S)
	var/al = ActOf(S)
	if(!al || S.ch_zone == "act")
		return
	var/list/slots = ActSlots(S, al)
	if(slots.len && S.sel[al] != slots[1])
		S.SelectNow(al, slots[1])

/datum/gameui_screen/character/proc/ShowFocus(datum/gameui_state/S)
	var/page = PageName(S)
	var/lid = gameui_char_lists[page]
	var/al = gameui_char_acts[page]
	if(S.ch_zone == "index")
		S.FocusOn("idx_f", S.ch_idx)
	else
		S.FocusOff("idx_f")
	for(var/l in list("pas", "cus", "gr"))
		if(S.ch_zone == "list" && l == lid && S.sel[l] >= 0)
			S.FocusOn("[l]_f", S.sel[l])
		else
			S.FocusOff("[l]_f")
	if(S.ch_zone == "eq")
		S.FocusOn("eq_f", GameUINum(S.sel["eq_f"], 0))
	else
		S.FocusOff("eq_f")
	for(var/a in list("ga", "ca", "pa"))
		if(S.ch_zone == "act" && a == al)
			S.FocusOn("[a]_f", S.sel[a])
		else
			S.FocusOff("[a]_f")

/datum/gameui_screen/character/proc/SetZone(client/C, datum/gameui_state/S, zone)
	if(S.ch_zone == zone)
		return
	S.ch_zone = zone
	ShowFocus(S)
	Refresh(C, S, null)

/datum/gameui_screen/character/proc/Pick(client/C, datum/gameui_state/S, lid, e)
	var/list/rows = S.ch_rows[lid]
	var/n = rows ? rows.len : 0
	if(!n)
		return 0
	e = clamp(e, 1, n)
	var/full = (lid == "gr") ? GAMEUI_CHAR_GEAR_FULL : GAMEUI_CHAR_LIST_FULL
	var/top = GameUINum(S.ch_top[lid], 0)
	if(e - 1 < top)
		top = e - 1
	if(e - 1 > top + full - 1)
		top = e - full
	var/same = (e == S.ch_pick[lid])
	S.ch_pick[lid] = e
	S.ch_top[lid] = top
	var/slot = e - 1 - top
	if(lid == "pas")
		C.mob.GameUIMarkPassiveSeen(rows[e])
	S.SelectNow(lid, slot)
	if(S.ch_zone == "list")
		S.FocusOn("[lid]_f", slot)
	if(!same || lid == "pas")
		Refresh(C, S, list("det"))
	if(!same)
		ResetAct(C, S)
	return 1

/datum/gameui_screen/character/proc/Scroll(client/C, datum/gameui_state/S, lid, d)
	var/list/rows = S.ch_rows[lid]
	var/n = rows ? rows.len : 0
	var/full = (lid == "gr") ? GAMEUI_CHAR_GEAR_FULL : GAMEUI_CHAR_LIST_FULL
	var/top = clamp(GameUINum(S.ch_top[lid], 0) + d, 0, max(0, n - full))
	if(top == S.ch_top[lid])
		return
	S.ch_top[lid] = top
	var/slot = GameUINum(S.ch_pick[lid], 1) - 1 - top
	S.sel[lid] = slot
	S.vis[lid] = slot
	for(var/atom/movable/gameui_piece/P in S.pieces)
		if(P.lid == lid && P.shown == 1 && (P.role == "idle" || P.role == "sel"))
			animate(P)
			P.transform = null
			P.color = null
			P.alpha = S.RestAlpha(P)
	if(S.ch_zone == "list")
		if(slot >= 0 && slot < full)
			S.FocusOn("[lid]_f", slot)
		else
			S.FocusOff("[lid]_f")
	Refresh(C, S, null)

/datum/gameui_screen/character/proc/ActSlots(datum/gameui_state/S, al)
	var/list/out = list()
	var/list/B = S.doc["char"]["buttons"][al]
	for(var/k in B)
		var/slot = text2num(k)
		if(S.data["[al][slot]_hit"])
			out += slot
	return out

/datum/gameui_screen/character/proc/MoveAct(client/C, datum/gameui_state/S, al, d)
	var/list/slots = ActSlots(S, al)
	if(!slots.len)
		return 0
	var/cur = S.sel[al]
	var/i = slots.Find(cur)
	if(!i)
		i = (d > 0) ? 0 : slots.len + 1
	var/j = i + d
	if(j < 1 || j > slots.len)
		return 0
	S.SelectNow(al, slots[j])
	S.FocusOn("[al]_f", slots[j])
	return 1

/datum/gameui_screen/character/proc/EnterAct(client/C, datum/gameui_state/S, al)
	var/list/slots = ActSlots(S, al)
	if(!slots.len)
		return 0
	if(!(S.sel[al] in slots))
		S.SelectNow(al, slots[1])
	SetZone(C, S, "act")
	return 1

/datum/gameui_screen/character/Key(client/C, datum/gameui_state/S, k)
	if(S.ch_busy)
		return 1
	var/page = PageName(S)
	var/lid = gameui_char_lists[page]
	var/al = gameui_char_acts[page]
	switch(k)
		if("ESCAPE")
			if(S.ch_zone == "act" && lid)
				SetZone(C, S, "list")
				return 1
			if(S.ch_zone == "eq")
				SetZone(C, S, "list")
				return 1
			return 0
		if("PAGE_PREV")
			GoPage(C, S, S.ch_page - 1)
		if("PAGE_NEXT")
			GoPage(C, S, S.ch_page + 1)
		if("UP", "DOWN")
			var/d = (k == "UP") ? -1 : 1
			switch(S.ch_zone)
				if("index")
					S.ch_idx = clamp(S.ch_idx + d, 0, gameui_char_pages.len - 1)
					S.FocusOn("idx_f", S.ch_idx)
				if("list")
					if(lid == "gr" && d < 0 && S.ch_pick["gr"] <= 1)
						S.sel["eq_f"] = 4
						S.vis["eq_f"] = -1
						SetZone(C, S, "eq")
						S.FocusOn("eq_f", 4)
					else
						Pick(C, S, lid, GameUINum(S.ch_pick[lid], 1) + d)
				if("eq")
					var/r = GameUINum(S.sel["eq_f"], 0) + d
					if(r > 4)
						SetZone(C, S, "list")
					else
						S.FocusOn("eq_f", clamp(r, 0, 4))
				if("act")
					MoveAct(C, S, al, d)
		if("LEFT")
			switch(S.ch_zone)
				if("act")
					if(!MoveAct(C, S, al, -1))
						if(lid)
							SetZone(C, S, "list")
						else
							S.ch_idx = S.ch_page - 1
							SetZone(C, S, "index")
				if("list", "eq")
					S.ch_idx = S.ch_page - 1
					SetZone(C, S, "index")
		if("RIGHT")
			switch(S.ch_zone)
				if("index")
					if(lid)
						SetZone(C, S, "list")
					else if(al)
						EnterAct(C, S, al)
				if("list")
					if(al)
						EnterAct(C, S, al)
				if("act")
					MoveAct(C, S, al, 1)
		if("RETURN")
			switch(S.ch_zone)
				if("index")
					if(S.ch_idx == S.ch_page - 1)
						if(lid)
							SetZone(C, S, "list")
						else if(al)
							EnterAct(C, S, al)
					else
						S.PressFx("idx", 1)
						var/target = S.ch_idx + 1
						spawn(2)
							S.PressFx("idx", 0)
						GoPage(C, S, target)
				if("list")
					if(al && ActSlots(S, al).len)
						var/list/slots = ActSlots(S, al)
						Press(C, S, al, slots[1])
					else
						S.Deny(lid)
				if("eq")
					EqConfirm(C, S, GameUINum(S.sel["eq_f"], 0))
				if("act")
					Press(C, S, al, S.sel[al])
	return 1

/datum/gameui_screen/character/proc/Press(client/C, datum/gameui_state/S, al, slot)
	if(!(slot in ActSlots(S, al)))
		return
	S.SelectNow(al, slot)
	S.PressFx(al, 1)
	spawn(3)
		if(S.open)
			S.PressFx(al, 0)
	spawn(4)
		if(S.open && C)
			Action(C, S, al, slot)

/datum/gameui_screen/character/proc/EqConfirm(client/C, datum/gameui_state/S, slot)
	var/list/items = S.ch_rows["eq"]
	var/obj/Items/it = (items && items.len > slot) ? items[slot + 1] : null
	if(!it)
		var/list/pl = list()
		for(var/id in list("eq:r[slot]", "eq:o[slot]", "eq:e[slot]", "eq:g[slot]"))
			pl += S.PiecesOf(id)
		S.Shake(pl, list(7, -4, 2), 0.45)
		return
	var/list/gear = S.ch_rows["gr"]
	var/e = gear ? gear.Find(it) : 0
	if(e)
		SetZone(C, S, "list")
		Pick(C, S, "gr", e)

/datum/gameui_screen/character/Mouse(client/C, datum/gameui_state/S, atom/movable/gameui_piece/P, act)
	if(S.ch_busy)
		return 1
	var/page = PageName(S)
	var/lid = P.lid
	var/row = P.row
	if(act == "wheel_up" || act == "wheel_down")
		var/l = gameui_char_lists[page]
		if(l)
			Scroll(C, S, l, (act == "wheel_up") ? -1 : 1)
		return 1
	if(P.role != "hit" || P.shown != 1)
		return 1
	switch(lid)
		if("idx_f")
			if(act == "hover")
				S.ch_idx = row
				if(S.ch_zone != "index")
					S.ch_zone = "index"
					ShowFocus(S)
					Refresh(C, S, null)
				else
					S.FocusOn("idx_f", row)
			else if(act == "down")
				S.pressed = "idx_f:[row]"
			else if(act == "click")
				if(row != S.ch_page - 1)
					GoPage(C, S, row + 1)
		if("pas_f", "cus_f", "gr_f")
			var/l = copytext(lid, 1, length(lid) - 1)
			if(act == "hover")
				if(S.ch_zone != "list")
					S.ch_zone = "list"
					ShowFocus(S)
					Refresh(C, S, null)
				S.FocusOn(lid, row)
			else if(act == "down")
				var/e = GameUINum(S.ch_top[l], 0) + row + 1
				if(Pick(C, S, l, e))
					S.pressed = "[l]:[row]"
					S.PressFx(l, 1)
		if("eq_f")
			if(act == "hover")
				if(S.ch_zone != "eq")
					S.ch_zone = "eq"
					ShowFocus(S)
					Refresh(C, S, null)
				S.FocusOn("eq_f", row)
			else if(act == "click")
				EqConfirm(C, S, row)
		if("ga_f", "ca_f", "pa_f")
			var/a = copytext(lid, 1, length(lid) - 1)
			if(act == "hover")
				if(S.ch_zone != "act")
					S.ch_zone = "act"
					ShowFocus(S)
					Refresh(C, S, null)
				S.SelectNow(a, row)
				S.FocusOn(lid, row)
			else if(act == "down")
				S.SelectNow(a, row)
				S.pressed = "[a]:[row]"
				S.PressFx(a, 1)
			else if(act == "click")
				spawn(1)
					if(S.open && C)
						Action(C, S, a, row)
	return 1

/datum/gameui_state/proc/Shake(list/pl, list/sw, t)
	for(var/atom/movable/gameui_piece/P in pl)
		if(P.shown != 1)
			continue
		animate(P, transform = matrix().Translate(Scaled(sw[1]), 0), time = t, easing = QUAD_EASING | EASE_OUT)
		for(var/i = 2 to sw.len)
			animate(transform = matrix().Translate(Scaled(sw[i]), 0), time = t, easing = SINE_EASING)
		animate(transform = matrix(), time = t, easing = QUAD_EASING | EASE_OUT)

/datum/gameui_state/proc/PromptAround(datum/gameui_screen/character/scr)
	set waitfor = 0
	ch_busy = 1
	KeysToGame()
	var/until = world.time + 15
	while(open && C && !C.np_open && world.time < until)
		sleep(1)
	while(open && C && C.np_open)
		sleep(1)
	ch_busy = 0
	if(open && C)
		KeysToMenu()
		scr.Refresh(C, src, list("det"))

/datum/gameui_screen/character/proc/Action(client/C, datum/gameui_state/S, al, slot)
	var/mob/M = C.mob
	if(!M)
		return
	var/key = S.data["[al][slot]"]
	switch(al)
		if("ga")
			var/list/items = S.ch_rows["gr"]
			var/e = GameUINum(S.ch_pick["gr"], 1)
			var/obj/Items/it = (items && items.len >= e) ? items[e] : null
			if(!it || !(it in M))
				return
			switch(key)
				if("equip", "unequip")
					it.Click()
					Refresh(C, S, list("det"))
				if("rename")
					spawn()
						S.PromptAround(src)
						var/nn = Ask(M, "Enter a new name for [it.name].", "Rename", it.name, "text", null, 1)
						if(!isnull(nn) && length(nn) && it)
							it.name = nn
				if("layer")
					spawn()
						S.PromptAround(src)
						var/np = Ask(M, "Set the draw layer for [it.name].\n0 = default (front-most). Higher numbers sit further BEHIND other layers.", "Layer Priority", it.LayerPriority, "num", null, 1)
						if(!isnull(np) && it)
							it.LayerPriority = np
							if(findtext(it.suffix, "Equipped"))
								M.AppearanceOff()
								M.AppearanceOn()
				if("on", "off")
					it.IsHat = !it.IsHat
					if(findtext(it.suffix, "Equipped"))
						M.AppearanceOff()
						M.AppearanceOn()
					Refresh(C, S, list("det"))
		if("ca")
			var/list/vl = S.ch_rows["cus"]
			var/e = GameUINum(S.ch_pick["cus"], 1)
			if(!vl || vl.len < e)
				return
			var/opt = "[vl[e]:name]"
			C.cmenu_cust_list = vl
			C.cust_sel = e
			C.cust_panel_opt = opt
			C.cust_target = null
			switch(key)
				if("browse")
					C.cust_target = M
					S.PromptAround(src)
					C.CustBrowse()
				if("color")
					C.cust_target = M
					S.PromptAround(src)
					C.CustColorPick()
				if("item")
					S.PromptAround(src)
					spawn()
						C.GameUIRetexture()
				if("confirm", "open")
					S.PromptAround(src)
					C.CustButtonAction("open")
		if("pa")
			switch(key)
				if("rename")
					S.PromptAround(src)
					M.RenameSelf()
				if("change")
					S.PromptAround(src)
					M.ChooseMenuPronouns()
				if("choose_portrait")
					S.PromptAround(src)
					spawn()
						M.ChoosePortrait()
				if("open_logs")
					S.Close()
					spawn(2)
						if(C)
							C.LogPageShow()

/client/proc/GameUIRetexture()
	if(!mob)
		return
	var/list/items = list()
	for(var/obj/Items/I in mob)
		if(IsCustomizableItem(I))
			items += I
	if(!items.len)
		mob << "You have no customizable gear or clothing."
		return
	var/obj/Items/pick = Ask(mob, "Choose an item to customize.", "Customize", null, "pick", items, 1)
	if(!pick)
		return
	cust_target = pick
	cust_panel_opt = "Customize"
	CustBrowse()
