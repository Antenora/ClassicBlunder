var/global/list/gameui_icon_boxes = list()

/proc/GameUIPortraitSize(pic)
	if(istype(pic, /icon))
		var/icon/I = pic
		return list(I.Width(), I.Height())
	return GameUIIconSize(pic)

/proc/GameUIWhiteBox(w, h)
	var/key = "white:[w]x[h]"
	if(!gameui_built[key])
		var/icon/I = GameUICanvas(max(1, w), max(1, h))
		I.DrawBox(rgb(255, 255, 255), 1, 1, max(1, w), max(1, h))
		gameui_built[key] = fcopy_rsc(I)
	return gameui_built[key]

/proc/GameUIIconBox(f, state)
	var/key = "[f]|[state]"
	if(gameui_icon_boxes[key])
		return gameui_icon_boxes[key]
	var/icon/I = icon(f, state, SOUTH, 1)
	var/w = I.Width()
	var/h = I.Height()
	var/x0 = 0
	var/y0 = 0
	var/x1 = 0
	var/y1 = 0
	var/found = 0
	for(var/x = 1 to w)
		for(var/y = 1 to h)
			if(I.GetPixel(x, y) != null)
				if(!found)
					x0 = x
					x1 = x
					y0 = y
					y1 = y
					found = 1
				else
					x0 = min(x0, x)
					x1 = max(x1, x)
					y0 = min(y0, y)
					y1 = max(y1, y)
	var/list/out = found ? list(w, h, x0, y0, x1, y1) : list(w, h, 1, 1, w, h)
	gameui_icon_boxes[key] = out
	return out

/datum/gameui_state/hud/proc/SlotSkill(i)
	var/mob/M = C.mob
	if(i == 12)
		return M.OugiEquipped()
	M.initShortcuts()
	return M.shortcuts.vars["shortcut[i + 1]"]

/datum/gameui_state/hud/proc/SlotKey(i)
	if(!slot_labels)
		slot_labels = list()
	var/n = "[i]"
	if(!(n in slot_labels))
		var/mob/M = C.mob
		var/id = (i == 12) ? "ougi" : "hotbar[i + 1]"
		var/k = M.KeybindKey(id) || M.KeybindKey(id, 2)
		slot_labels[n] = k ? KeyDisplay(k) : ""
	return slot_labels[n]

/datum/gameui_state/hud/proc/NoEnergy(obj/Skills/S)
	var/mob/M = C.mob
	if(!S || !S.EnergyCost || S.AllOutAttack)
		return 0
	var/drain = M.passive_handler && M.passive_handler["Drained"] ? S.EnergyCost * (1 + M.passive_handler["Drained"] / 10) : S.EnergyCost
	if(M.Energy >= drain)
		return 0
	if(M.CheckSpecial("One Hundred Percent Power") || M.CheckSpecial("Fifth Form") || M.CheckActive("Eight Gates"))
		return 0
	return 1

/datum/gameui_state/hud/proc/SlotState(obj/Skills/S)
	var/list/st = list("state" = "empty", "end" = 0, "total" = 0, "charges" = null, "glow" = 0, "noen" = 0)
	if(!S)
		return st
	var/mob/M = C.mob
	st["state"] = "ready"
	if(S.Cooldown == -1)
		if(S.Using || S.cooldown_remaining > 0)
			st["state"] = "locked"
	else if(S.MaxCharges > 0)
		st["charges"] = max(S.Charges, 0)
		if(S.Charges <= 0)
			var/eta = SkillNextChargeETA(S)
			if(eta > 0)
				st["state"] = "cooldown"
				st["end"] = world.time + eta
				st["total"] = max(S.ChargeRefresh * 10, eta)
	else
		var/rem = SkillCDRemaining(S)
		if((S.Using || S.cooldown_remaining > 0) && rem > 0)
			st["state"] = "cooldown"
			st["end"] = world.time + rem
			st["total"] = max(S.cooldown_full || S.cooldown_remaining, rem)
	var/g = M.SkillGlowActive(S)
	st["glow"] = istext(g) ? "primed" : (g ? 1 : 0)
	if(st["state"] == "ready")
		st["noen"] = NoEnergy(S)
	return st

/datum/gameui_state/hud/proc/SyncSlots()
	slot_labels = null
	for(var/i = 0 to 12)
		SyncSlot(i)

/datum/gameui_state/hud/proc/SyncSlot(i)
	var/obj/Skills/S = SlotSkill(i)
	var/label = SlotKey(i)
	var/list/st = SlotState(S)
	var/ic = S ? "[SkillMenuIcon(S)]|[SkillMenuIconState(S)]" : ""
	var/rest = "\ref[S]|[ic]|[st["charges"]]|[st["glow"]]|[st["noen"]]|[label]|[st["state"] == "locked"]"
	var/endk = (st["state"] == "cooldown") ? round(st["end"]) : 0
	var/key = "s:[i]"
	var/list/old = V[key]
	if(!snap && old && old[1] == rest)
		if(old[2] == endk)
			CdKeep(i, st)
			return
		if(!endk && old[2] && old[2] <= world.time + 2)
			V[key] = list(rest, 0)
			return
		if(endk && old[2] && abs(old[2] - endk) <= 2)
			CdKeep(i, st)
			return
	V[key] = list(rest, endk)
	SlotApply(i, S, st, label)

/datum/gameui_state/hud/proc/IconAt(i)
	var/list/v = LayerAt("h[i]_icon")
	if(!v)
		return null
	var/list/sz = GameUIArtSize(v[1])
	return list(v[2] + sz[1] / 2, v[3] + sz[2] / 2)

/datum/gameui_state/hud/proc/SlotIcon(atom/movable/gameui_piece/hud/Q, obj/Skills/S, list/c, k)
	var/f = SkillMenuIcon(S)
	var/s = SkillMenuIconState(S)
	Q.icon = f
	Q.icon_state = s
	var/list/sz = GameUIIconSize(f)
	Q.fx = c[1] - sz[1] / 2
	Q.fy = c[2] - sz[2] / 2
	Q.fw = sz[1]
	Q.fh = sz[2]
	Q.icx = c[1]
	Q.icy = c[2]
	Q.base_x = k
	Q.transform = matrix(k, 0, 0, 0, k, 0)
	Q.filters = null
	Q.color = null
	Place(Q)

/datum/gameui_state/hud/proc/SlotK()
	return doc["slots"]["icon_k"][geo["set"]]

/datum/gameui_state/hud/proc/SlotApply(i, obj/Skills/S, list/st, label)
	var/atom/movable/gameui_piece/hud/D = P["h[i]_dim"]
	var/atom/movable/gameui_piece/hud/I = P["h[i]_ico"]
	D.token++
	I.token++
	animate(D)
	animate(I)
	var/list/SP = doc["slots"]
	var/def = SP["keys"][i + 1]
	var/custom = length(label) && label != def
	Show("h[i]_cap", length(label) && !custom && !(i == 12 && OugiWhiteU()))
	if(i == 12)
		Show("h12_capw", length(label) && !custom && OugiWhiteU())
	SlotKeyText(i, custom ? label : null)
	if(!S)
		Show("h[i]_holder", 0)
		Show("h[i]_socket", 1)
		for(var/n in list("h[i]_dim", "h[i]_ico", "h[i]_lock", "h[i]_en", "h[i]_gem", "h[i]_brk"))
			Show(n, 0)
		CdText(i, null)
		ChargeText(i, null)
		return
	Show("h[i]_socket", 0)
	Show("h[i]_holder", 1)
	var/list/c = IconAt(i)
	var/k = SlotK()
	SlotIcon(D, S, c, k)
	SlotIcon(I, S, c, k)
	var/state = st["state"]
	Show("h[i]_lock", state == "locked")
	Show("h[i]_en", st["noen"])
	Show("h[i]_gem", st["glow"] == "primed")
	Brackets("h[i]_brk", st["glow"] == 1)
	ChargeText(i, st["charges"])
	switch(state)
		if("locked")
			Show("h[i]_ico", 0)
			D.want = 0
			Show("h[i]_dim", 1, 77)
			CdText(i, null)
		if("cooldown")
			Show("h[i]_dim", 1, 77)
			Show("h[i]_ico", 1)
			Rising(I, st["end"], st["total"])
			CdChain(i, st["end"], 1)
			ReadyPop(I, D, st["end"] - world.time)
		else
			CdText(i, null)
			if(st["noen"])
				Show("h[i]_ico", 0)
				D.want = 0
				Show("h[i]_dim", 1, 115)
			else
				Show("h[i]_dim", 0)
				Show("h[i]_ico", 1)

/datum/gameui_state/hud/proc/Rising(atom/movable/gameui_piece/hud/Q, end, total)
	var/rem = max(0, end - world.time)
	var/h = Q.fh
	var/frac = total ? clamp(rem / total, 0, 1) : 1
	Q.filters = filter(type = "alpha", icon = GameUIWhiteBox(Q.fw, Q.fh), y = -round(h * frac))
	if(rem > 0)
		animate(Q.filters[1], y = 0, time = rem)

/datum/gameui_state/hud/proc/ReadyPop(atom/movable/gameui_piece/hud/I, atom/movable/gameui_piece/hud/D, wait)
	if(wait <= 0)
		return
	var/k = I.base_x
	var/list/M = doc["motion"]
	var/t = GameUINum(M["pop"], 1)
	var/f = 1.25
	animate(I, transform = matrix(k * 0.92, 0, 0, 0, k * 0.92, 0), color = list(f, 0, 0, 0, f, 0, 0, 0, f), time = 0.1, delay = wait)
	animate(transform = matrix(k * 1.06, 0, 0, 0, k * 1.06, 0), time = t, easing = CUBIC_EASING | EASE_OUT)
	animate(transform = matrix(k, 0, 0, 0, k, 0), color = null, time = t, easing = CUBIC_EASING | EASE_OUT)
	animate(D, alpha = 0, time = 0.1, delay = wait)

/datum/gameui_state/hud/proc/Brackets(name, on)
	var/atom/movable/gameui_piece/hud/Q = P[name]
	if(!Q)
		return
	if(!on)
		if(Q.want)
			Show(name, 0)
			Q.color = null
		return
	if(Q.want && !snap)
		return
	Show(name, 1)
	var/hi = GameUINum(doc["motion"]["charge_hi"], 1.3)
	var/t = GameUINum(doc["motion"]["charge_pulse"], 6) / 2
	animate(Q, color = list(hi, 0, 0, 0, hi, 0, 0, 0, hi), time = t, loop = -1, easing = SINE_EASING)
	animate(color = null, time = t, easing = SINE_EASING)

/datum/gameui_state/hud/proc/SlotOrigin(i)
	var/list/SP = doc["slots"]
	return list(SP["x"][i + 1], SP["y"])

/datum/gameui_state/hud/proc/SlotKeyText(i, label)
	RecapSlot(i, label)

/datum/gameui_state/hud/proc/ChargeText(i, n)
	var/list/SP = doc["slots"]
	if(isnull(n))
		Txt("h[i]_chg", null, "bold", 1, "#ffffff", "right", 0, 0, 0, null)
		return
	var/list/o = SlotOrigin(i)
	var/list/CN = SP["count"]
	var/zero = (n <= 0)
	Txt("h[i]_chg", "[n]", "bold", CN["px"][geo["set"]], zero ? doc["colors"]["red"] : "#ffffff", "right", o[1] + CN["right"], o[2] + CN["cy"], 0, zero ? "#ffffff" : doc["ink_color"], "CB")

/datum/gameui_state/hud/proc/CdString(rem)
	var/t = round(rem)
	if(t < 10000)
		return "[round(t / 10)].[t % 10]"
	return "[round(t / 10)]"

/datum/gameui_state/hud/proc/CdPx(txt)
	var/list/CD = doc["slots"]["cd"]
	var/room = CD["room"] - 2 * CD["outline"]
	for(var/p in CD["sizes"])
		var/list/ink = CD["ink"]["[p]"]
		var/w = 0
		var/n = length(txt)
		for(var/j = 1 to n)
			var/list/g = ink[copytext(txt, j, j + 1)]
			if(!g)
				continue
			w += g[1]
			if(j == 1)
				w -= g[2]
			if(j == n)
				w -= g[3]
		if(w <= room)
			return p
	var/list/sz = CD["sizes"]
	return sz[sz.len]

/datum/gameui_state/hud/proc/CdText(i, txt)
	if(isnull(txt))
		V -= "cd:[i]"
		Txt("h[i]_cd", null, "bold", 1, "#ffffff", "center", 0, 0, 0, null)

/datum/gameui_state/hud/proc/CdChain(i, end, force = 0)
	var/atom/movable/gameui_piece/hud/Q = P["h[i]_cd"]
	var/now = world.time
	var/rem = round(end - now)
	if(rem <= 0)
		CdText(i, null)
		return
	var/list/SP = doc["slots"]
	var/list/o = SlotOrigin(i)
	var/first = CdString(rem)
	var/p = CdPx(first)
	var/px = SP["cd"]["px"][geo["set"]]["[p]"]
	Txt("h[i]_cd", first, "bold", px, "#ffffff", "center", o[1] + SP["cd"]["dx"], o[2] + SP["cd"]["dy"], 0, doc["ink_color"], "CB")
	Q.sig = null
	var/t = 0
	var/n = 0
	var/r = rem
	var/firstcall = 1
	while(n < GAMEUI_HUD_CD_STEPS && r > 0)
		var/step = (r > 10000) ? max(1, r - 10 * round((r - 1) / 10)) : 1
		r -= step
		t += step
		n++
		var/txt = (r > 0) ? CdString(r) : ""
		var/mt = length(txt) ? MapText(txt, "bold", px, "#ffffff", "center") : null
		if(firstcall)
			animate(Q, maptext = mt, time = step)
			firstcall = 0
		else
			animate(maptext = mt, time = step)
	var/list/mine = list(end, now + t)
	V["cd:[i]"] = mine
	if(r > 0)
		spawn(max(1, t - 20))
			if(started && V["cd:[i]"] == mine)
				CdChain(i, end)

/datum/gameui_state/hud/proc/CdKeep(i, list/st)
	if(st["state"] != "cooldown")
		return
	var/list/c = V["cd:[i]"]
	if(!c || c[2] <= world.time + 20)
		CdChain(i, st["end"])

/datum/gameui_state/hud/proc/SlotPress(i, down)
	var/list/names = list("h[i]_holder", "h[i]_ico", "h[i]_dim")
	var/dy = Scaled(GameUINum(doc["motion"]["press_dy"], 2))
	var/tile = GameUINum(doc["motion"]["press_tile"], 0.86)
	for(var/n in names)
		var/atom/movable/gameui_piece/hud/Q = P[n]
		if(!Q || !Q.want)
			continue
		var/k = (n == "h[i]_holder") ? 1 : Q.base_x
		if(!k)
			k = 1
		if(down)
			Q.pressed = 1
			Q.transform = matrix(k, 0, dy, 0, k, -dy)
			if(n == "h[i]_holder")
				Q.color = list(tile, 0, 0, 0, tile, 0, 0, 0, tile)
		else if(Q.pressed)
			Q.pressed = 0
			animate(Q, transform = matrix(k, 0, 0, 0, k, 0), color = null, time = GameUINum(doc["motion"]["release"], 1.2), easing = BACK_EASING | EASE_OUT)

/datum/gameui_state/hud/proc/SlotDeny(i)
	var/list/M = doc["motion"]
	var/list/sw = M["deny"]
	var/t = GameUINum(M["deny_t"], 0.45)
	var/dim = GameUINum(M["deny_dim"], 0.7)
	for(var/n in list("h[i]_holder", "h[i]_ico", "h[i]_dim"))
		var/atom/movable/gameui_piece/hud/Q = P[n]
		if(!Q || !Q.want)
			continue
		var/k = (n == "h[i]_holder") ? 1 : Q.base_x
		if(!k)
			k = 1
		var/list/dc = (n == "h[i]_holder") ? null : list(dim, 0, 0, 0, dim, 0, 0, 0, dim)
		animate(Q, transform = matrix(k, 0, Scaled(sw[1]), 0, k, 0), color = dc, time = t)
		for(var/j = 2 to sw.len)
			animate(transform = matrix(k, 0, Scaled(sw[j]), 0, k, 0), time = t)
		animate(transform = matrix(k, 0, 0, 0, k, 0), color = null, time = t)

/datum/gameui_state/hud/proc/SlotUsed(i, failed)
	if(!started)
		return
	if(failed)
		SlotDeny(i)
	SyncSlot(i)

/datum/gameui_state/hud/proc/SlotForSkill(obj/Skills/S)
	if(!S)
		return -1
	for(var/i = 0 to 12)
		if(SlotSkill(i) == S)
			return i
	return -1

/datum/gameui_state/hud/proc/SlotClick(i, right)
	var/mob/M = C.mob
	var/obj/Skills/S = SlotSkill(i)
	if(!S)
		return
	if(right)
		if(C.skinfo_skill == S)
			C.CloseSkillInfo()
		else
			C.ShowSkillInfo(S)
		return
	if(i == 12)
		spawn()
			if(M)
				M.UseOugi()
		return
	if(S.HeldSkill)
		M << "<font color='#ff6b6b'>[S.name] is a held skill, press and hold its bound key to charge it.</font>"
		return
	spawn()
		if(M)
			M.attemptShortcut(i + 1)

/datum/gameui_state/hud/proc/SlotDropped(i, atom/over)
	if(i >= 12)
		return
	var/mob/M = C.mob
	M.initShortcuts()
	var/obj/Skills/S = M.shortcuts.vars["shortcut[i + 1]"]
	if(!S)
		return
	if(S.Using || S.cooldown_remaining)
		M << "<font color='#ff6b6b'>[S.name] is on cooldown.</font>"
		return
	var/atom/movable/gameui_piece/hud/T = over
	if(istype(T) && T.st == src && T.role == "hit")
		if(T.lid != "slot" || T.row >= 12 || T.row == i)
			return
		var/obj/Skills/B = M.shortcuts.vars["shortcut[T.row + 1]"]
		if(B && (B.Using || B.cooldown_remaining))
			M << "<font color='#ff6b6b'>[B.name] is on cooldown.</font>"
			return
		M.shortcuts.vars["shortcut[T.row + 1]"] = S
		M.shortcuts.vars["shortcut[i + 1]"] = B
		C.RefreshHotbar()
		return
	if(istype(over, /atom/movable/gameui_piece) || istype(over, /atom/movable/shud))
		return
	M.shortcuts.vars["shortcut[i + 1]"] = null
	C.RefreshHotbar()

/datum/gameui_state/hud/proc/BeltState(j)
	var/mob/M = C.mob
	var/obj/Items/I = M.BeltSlotItem(j + 1)
	var/list/st = list("item" = I, "state" = "empty", "count" = null, "end" = 0, "total" = 0)
	if(!I)
		return st
	st["state"] = "ready"
	var/n = I.BeltCount()
	st["count"] = max(0, n)
	if(n <= 0)
		st["state"] = "out"
	if(M.belt_hold_slot == j + 1)
		st["state"] = "hold"
		var/span = max(I.BeltHoldTime, 1)
		st["end"] = M.belt_hold_start + span
		st["total"] = span
	else
		var/rem = M.BeltTypeCD(I)
		if(rem > 0)
			st["state"] = "cooldown"
			st["end"] = world.time + rem * 10
			st["total"] = max(I.BeltCooldown * 10, rem * 10)
	return st

/datum/gameui_state/hud/proc/SyncBelt()
	for(var/j = 0 to 3)
		SyncBeltSlot(j)

/datum/gameui_state/hud/proc/SyncBeltSlot(j)
	var/list/st = BeltState(j)
	var/obj/Items/I = st["item"]
	var/mob/M = C.mob
	var/k = M.KeybindKey("item[j + 1]") || M.KeybindKey("item[j + 1]", 2)
	var/label = k ? KeyDisplay(k) : ""
	var/rest = "\ref[I]|[I ? "[I.icon]|[I.icon_state]" : ""]|[st["state"]]|[st["count"]]|[label]"
	var/endk = st["end"] ? round(st["end"] / 5) : 0
	var/key = "bt:[j]"
	var/list/old = V[key]
	if(!snap && old && old[1] == rest && abs(old[2] - endk) <= 1)
		return
	if(!snap && old && st["state"] == "ready" && findtext(old[1], "|cooldown|") && old[2] * 5 <= world.time + 3)
		var/list/o2 = splittext(old[1], "|cooldown|")
		if(o2.len == 2 && rest == "[o2[1]]|ready|[o2[2]]")
			V[key] = list(rest, 0)
			return
	V[key] = list(rest, endk)
	BeltApply(j, st, label)

/datum/gameui_state/hud/proc/BeltApply(j, list/st, label)
	var/obj/Items/I = st["item"]
	var/atom/movable/gameui_piece/hud/Q = P["b[j]_item"]
	Q.token++
	animate(Q)
	var/list/BS = doc["belt"]
	var/def = BS["keys"][j + 1]
	var/custom = length(label) && label != def
	var/hold = st["state"] == "hold"
	Show("b[j]_cap", length(label) && !custom && !hold)
	Show("b[j]_capw", length(label) && !custom && hold)
	BeltKeyText(j, custom ? label : null, hold)
	Brackets("b[j]_brk", hold)
	var/atom/movable/gameui_piece/hud/D = P["b[j]_itemdim"]
	D.token++
	animate(D)
	if(!I)
		Show("b[j]_holder", 0)
		Show("b[j]_socket", 1)
		Show("b[j]_item", 0)
		Show("b[j]_itemdim", 0)
		BeltCount(j, null)
		return
	Show("b[j]_socket", 0)
	Show("b[j]_holder", 1)
	BeltItem(j, Q, I)
	BeltItem(j, D, I)
	BeltCount(j, st["count"])
	switch(st["state"])
		if("out")
			Q.filters = null
			Show("b[j]_itemdim", 0)
			Show("b[j]_item", 1, 77)
		if("cooldown", "hold")
			D.want = 0
			Show("b[j]_itemdim", 1, 77)
			Show("b[j]_item", 1)
			Rising(Q, st["end"], st["total"])
			if(st["state"] == "cooldown")
				animate(D, alpha = 0, time = 0.1, delay = max(1, st["end"] - world.time))
		else
			Q.filters = null
			Show("b[j]_itemdim", 0)
			Show("b[j]_item", 1)

/datum/gameui_state/hud/proc/BeltItem(j, atom/movable/gameui_piece/hud/Q, obj/Items/I)
	var/list/b = GameUIIconBox(I.icon, I.icon_state)
	var/list/BS = doc["belt"]
	var/w = b[1]
	var/h = b[2]
	var/bw = b[5] - b[3] + 1
	var/bh = b[6] - b[4] + 1
	var/k = max(1, min(BS["kmax"], round(BS["fit"] / max(bw, bh))))
	var/ss = geo["ss"]
	var/kf = (ss == 1) ? k : max(1, round(k * ss + 0.5))
	var/box = doc["slots"]["box"]
	var/aw = bw * k
	var/ah = bh * k
	var/x0 = round(BS["x"][j + 1] + box / 2 - aw / 2 + 0.5)
	var/y0 = round(BS["y"] + box / 2 - ah / 2 + 0.5)
	var/fxc = (x0 + DX("CB") + aw / 2) * ss
	var/fyc = (y0 + DY("CB") + ah / 2) * ss
	var/ox = (b[3] - 1 + b[5]) / 2 - w / 2
	var/oy = (b[4] - 1 + b[6]) / 2 - h / 2
	var/cxp = fxc - kf * ox
	var/cyp = fyc + kf * oy
	Q.icon = I.icon
	Q.icon_state = I.icon_state
	Q.dir = SOUTH
	Q.fw = w
	Q.fh = h
	Q.fx = round(cxp - w / 2 + 0.5)
	Q.fy = round(cyp - h / 2 + 0.5)
	Q.icx = cxp
	Q.icy = cyp
	Q.base_x = kf
	Q.transform = matrix(kf, 0, 0, 0, kf, 0)
	Place(Q)

/datum/gameui_state/hud/proc/BeltKeyText(j, label, hold = 0)
	RecapBelt(j, label, hold)

/datum/gameui_state/hud/proc/BeltCount(j, n)
	if(isnull(n))
		Txt("b[j]_cnt", null, "bold", 1, "#ffffff", "right", 0, 0, 0, null)
		Txt("b[j]_x", null, "reg", 1, "#ffffff", "right", 0, 0, 0, null)
		return
	var/list/BS = doc["belt"]
	var/list/CN = doc["slots"]["count"]
	var/x = BS["x"][j + 1] + CN["right"]
	var/cy = BS["y"] + CN["cy"]
	var/ss = geo["ss"]
	var/t = "[n]"
	var/px = CN["px"][geo["set"]]
	var/small = 0
	if(TextW(t, "bold", px, 0) / ss > BS["count_room"])
		px = CN["px_small"][geo["set"]]
		small = 1
	var/zero = (n <= 0)
	Txt("b[j]_cnt", t, "bold", px, zero ? doc["colors"]["red"] : "#ffffff", "right", x, cy, 0, zero ? "#ffffff" : doc["ink_color"], "CB")
	var/gap = small ? BS["times_gap"] - 2 : BS["times_gap"]
	var/nw = TextW(t, "bold", px, 0) / ss
	Txt("b[j]_x", "×", "reg", BS["times_px"][geo["set"]], doc["colors"]["pale"], "right", x - nw - gap, cy, 0, doc["ink_color"], "CB")

/datum/gameui_state/hud/proc/BeltClick(j, right)
	var/mob/M = C.mob
	var/obj/Items/I = M.BeltSlotItem(j + 1)
	if(!I)
		return
	if(right)
		if(C.inv_desc_item == I)
			C.HideItemDesc()
			return
		if(!C.inv_open)
			C.OpenInventory()
		C.ShowItemDesc(I)
		return
	M << "<font color='#ff6b6b'>[I.name] is used by holding its bound key, not by clicking the slot.</font>"

/datum/gameui_state/hud/proc/BeltDropped(j, atom/over)
	if(istype(over, /atom/movable/gameui_piece) || istype(over, /atom/movable/shud))
		return
	C.mob.BeltClear(j + 1)

/datum/gameui_state/hud/proc/BeltDrop(atom/over, obj/Items/I)
	var/atom/movable/gameui_piece/hud/T = over
	if(!istype(T) || T.st != src || T.lid != "belt")
		return 0
	if(C.mob && I)
		C.mob.BeltSet(T.row + 1, I)
	return 1

/client/proc/GameUIHudSlots()
	if(gameui_hud && gameui_hud.started)
		gameui_hud.SyncSlots()

/client/proc/GameUIHudSkillEvent(obj/Skills/S)
	if(gameui_hud && gameui_hud.started)
		var/i = gameui_hud.SlotForSkill(S)
		if(i >= 0)
			gameui_hud.SyncSlot(i)

/client/proc/GameUIHudSlotUsed(num, failed)
	if(gameui_hud && gameui_hud.started)
		gameui_hud.SlotUsed(num - 1, failed)

/client/proc/GameUIHudBelt()
	if(gameui_hud && gameui_hud.started)
		gameui_hud.SyncBelt()

/client/proc/GameUIHudBeltDrop(atom/over, obj/Items/I)
	if(gameui_hud && gameui_hud.started)
		return gameui_hud.BeltDrop(over, I)
	return 0

/client/proc/GameUIHudSlotAt(atom/over)
	var/atom/movable/gameui_piece/hud/T = over
	if(!gameui_hud || !istype(T) || T.st != gameui_hud || T.lid != "slot" || T.row >= 12)
		return 0
	return T.row + 1

/datum/gameui_state/hud/var/list/slot_labels

/datum/gameui_state/hud/proc/SlotsTick()
	if(snap)
		SyncSlots()
		return
	var/mob/M = C.mob
	for(var/i = 0 to 12)
		var/obj/Skills/S = SlotSkill(i)
		var/q = S ? "\ref[S]|[S.Cooldown]|[S.Using]|[S.cooldown_remaining]|[S.cooldown_start_wt]|[SkillCDRemaining(S) > 0]|[S.MaxCharges]|[S.Charges]|[SkillNextChargeETA(S) > 0]|[S.MenuIcon]|[S.MenuIconFile]|[M.SkillGlowActive(S)]|[NoEnergy(S)]" : ""
		if(!Unchanged("q:[i]", q))
			SyncSlot(i)
