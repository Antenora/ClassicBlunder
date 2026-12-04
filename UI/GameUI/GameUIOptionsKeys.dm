/proc/GameUIOptSortText(list/L)
	var/list/out = L.Copy()
	for(var/i = 2 to out.len)
		var/v = out[i]
		var/j = i - 1
		while(j >= 1 && sorttext(lowertext(out[j]), lowertext(v)) < 0)
			out[j + 1] = out[j]
			j--
		out[j + 1] = v
	return out

/datum/gameui_state/proc/OptKeyRows()
	var/mob/M = C.mob
	BuildKeybindRegistry()
	var/list/out = list()
	var/list/kd = opt_doc["key_desc"]
	var/last = null
	for(var/datum/keyaction/a in keybind_registry)
		var/cat = "[a.category]"
		if(cat != last)
			out += list(list("sec" = cat))
			last = cat
		var/nm = (a.id == "menu") ? opt_doc["menu_row"] : "[a.label]"
		var/list/r = list("name" = nm, "kind" = "key", "id" = a.id, "d1" = a.defkey, "d2" = a.defkey2)
		if(a.kind == KB_HOLD)
			r["note"] = "Hold"
		r["desc"] = kd[nm] ? kd[nm] : opt_doc["key_help"]
		out += list(r)
	if(M)
		var/list/misc = C.MiscVerbs()
		var/list/names = list()
		var/list/drop = opt_doc["dropped_misc"]
		for(var/cmd in misc)
			if(!(cmd in drop))
				names += cmd
		if(names.len)
			out += list(list("sec" = "Misc"))
			for(var/cmd in GameUIOptSortText(names))
				var/list/r2 = list("name" = cmd, "kind" = "key", "id" = "misc:[cmd]", "d1" = "", "d2" = "")
				r2["desc"] = kd[cmd] ? kd[cmd] : opt_doc["key_help"]
				out += list(r2)
	var/list/more = list()
	for(var/list/e in opt_doc["pages"]["keybinds"])
		if(e["kind"] == "action")
			more += list(e.Copy())
	if(more.len)
		out += list(list("sec" = "More"))
		out += more
	opt_misc_cache = null
	for(var/list/r3 in out)
		OptReadRow(r3)
	return out

/datum/gameui_state/proc/OptReadKeyRow(list/r)
	var/mob/M = C.mob
	var/k1 = M.KeybindKey(r["id"], 1)
	var/k2 = M.KeybindKey(r["id"], 2)
	r["k1"] = k1 ? k1 : ""
	r["k2"] = k2 ? k2 : ""
	r["lost"] = (opt_lost[r["id"]] && !k1) ? 1 : 0
	var/list/d = list()
	if(r["d1"])
		d += GameUIOptShowKey(r["d1"])
	if(r["d2"])
		d += GameUIOptShowKey(r["d2"])
	r["default"] = d.len ? jointext(d, ", ") : "Unbound"
	r["val"] = r["k1"]

/datum/gameui_state/proc/OptKeyOwner(key, keepid, keepslot)
	var/mob/M = C.mob
	BuildKeybindRegistry()
	for(var/datum/keyaction/a in keybind_registry)
		for(var/s = 1 to 2)
			if(a.id == keepid && s == keepslot)
				continue
			if(M.KeybindKey(a.id, s) == key)
				return list(a.id, s, (a.id == "menu") ? opt_doc["menu_row"] : "[a.label]")
	if(M.shortcuts && M.shortcuts.keybinds)
		var/keepsk = (keepslot == 2) ? "[keepid]@2" : keepid
		for(var/sk in M.shortcuts.keybinds)
			if(copytext(sk, 1, 6) != "misc:" || sk == keepsk)
				continue
			if(M.shortcuts.keybinds[sk] == key)
				var/body = copytext(sk, 6)
				if(length(body) > 2 && copytext(body, length(body) - 1) == "@2")
					body = copytext(body, 1, length(body) - 1)
				return list("misc:[body]", (copytext(sk, length(sk) - 1) == "@2") ? 2 : 1, body)
	return null

/datum/gameui_state/proc/OptCaptureStart(slot)
	var/list/r = OptSelRow()
	if(!r || r["kind"] != "key" || PopupOpen())
		return
	if(opt_cap == slot)
		return
	opt_cap = slot
	opt_mods = list()
	opt_cap_token++
	OptRefresh(1)

/datum/gameui_state/proc/OptCaptureKey(k, down)
	var/K = "[k]"
	var/lk = lowertext(K)
	if(lk == "ctrl" || lk == "shift" || lk == "alt" || lk == "control")
		var/m = (lk == "control") ? "CTRL" : uppertext(K)
		if(down)
			opt_mods[m] = 1
		else
			opt_mods -= m
		return 1
	if(!down)
		return 1
	if(lk == "escape")
		OptCaptureEnd(null)
		return 1
	var/key = ""
	for(var/m in list("CTRL", "ALT", "SHIFT"))
		if(opt_mods[m])
			key += "[m]+"
	key += K
	OptCaptureEnd(key)
	return 1

/datum/gameui_state/proc/OptCaptureEnd(key)
	var/list/r = OptSelRow()
	var/slot = opt_cap
	opt_mods = list()
	var/mob/M = C.mob
	if(!r || !slot || !M)
		opt_cap = 0
		OptRefresh(1)
		return
	if(!key)
		opt_cap = 0
		OptRefresh(1)
		return
	var/cur = M.KeybindKey(r["id"], slot)
	if(cur == key)
		opt_cap = 0
		OptRefresh(1)
		OptLanded(slot)
		return
	var/list/owner = OptKeyOwner(key, r["id"], slot)
	if(owner)
		opt_cap = 0
		OptRefresh(0)
		var/show = GameUIOptShowKey(key)
		var/list/req = list("name" = "[show] is bound to [owner[3]]", "lines" = list("Give [show] to [r["name"]]?"), "before" = "[owner[3]]", "after" = "Unbound",
			"yes" = "Replace", "no" = "Cancel", "focus" = "yes", "target" = src, "proc" = "OptReplaceAnswer", "key" = key, "slot" = slot, "rid" = r["id"],
			"owner" = owner[1])
		if(Popup(req))
			OptRefresh(0)
		return
	OptBind(r, slot, key)

/datum/gameui_state/proc/OptReplaceAnswer(datum/gameui_state/S, yes, list/req)
	if(!open || !screen || screen.id != "options")
		return
	var/list/r = OptSelRow()
	if(!r || r["id"] != req["rid"])
		OptRefresh(0)
		return
	if(!yes)
		opt_cap = req["slot"]
		opt_mods = list()
		OptRefresh(1)
		return
	opt_lost[req["owner"]] = 1
	OptBind(r, req["slot"], req["key"])

/datum/gameui_state/proc/OptBind(list/r, slot, key)
	var/mob/M = C.mob
	M.ClearKeybindKey(key, r["id"], slot)
	M.SetKeybind(r["id"], slot, key)
	opt_lost -= r["id"]
	opt_cap = 0
	C.RefreshHotbar()
	OptReadRows()
	OptRefresh(1)
	OptLanded(slot)

/datum/gameui_state/proc/OptLanded(slot)
	spawn(1)
		var/atom/movable/gameui_piece/D = FirstOf("det:body")
		if(D && D.opt_kids)
			for(var/nm in D.opt_kids)
				if(findtext(nm, "s[slot]k") == 1)
					var/atom/movable/gameui_piece/K = D.opt_kids[nm]
					if(K in D.vis_contents)
						K.transform = matrix(1.25, 0, 0, 0, 1.25, 0)
						K.color = list(1.3, 0, 0, 0, 1.3, 0, 0, 0, 1.3)
						animate(K, transform = matrix(), color = null, time = 1.6, easing = BACK_EASING | EASE_OUT)
		sleep(0.4)
		var/atom/movable/gameui_piece/P = OptSlotOf(opt_sel)
		if(P && P.opt_kids)
			for(var/nm in P.opt_kids)
				if(findtext(nm, "c[slot]k") == 1)
					var/atom/movable/gameui_piece/K2 = P.opt_kids[nm]
					if(K2 in P.vis_contents)
						K2.transform = matrix(1.25, 0, 0, 0, 1.25, 0)
						animate(K2, transform = matrix(), time = 1.6, easing = BACK_EASING | EASE_OUT)

/datum/gameui_state/proc/OptKeyClear(list/r)
	var/mob/M = C.mob
	if(!r["k1"])
		OptDeny(OptBtnPiece(0))
		return
	M.SetKeybind(r["id"], 1, "")
	C.RefreshHotbar()
	OptReadRows()
	OptRefresh(0)

/datum/gameui_state/proc/OptKeyDefault(list/r)
	var/mob/M = C.mob
	M.initShortcuts()
	if(M.shortcuts.keybinds)
		M.shortcuts.keybinds -= r["id"]
		M.shortcuts.keybinds -= "[r["id"]]@2"
	opt_lost -= r["id"]
	C.RefreshHotbar()
	OptReadRows()
	OptRefresh(0)

/datum/gameui_state/proc/OptAskResetAll()
	var/list/req = list("name" = "Reset All Keybinds", "lines" = list("Set every action back to its default keys?"), "before" = "Misc Binds", "after" = "Unbound",
		"yes" = "Reset", "no" = "Cancel", "focus" = "no", "target" = src, "proc" = "OptResetAnswer")
	if(Popup(req))
		OptRefresh(0)

/datum/gameui_state/proc/OptResetAnswer(datum/gameui_state/S, yes, list/req)
	if(!open || !screen || screen.id != "options")
		return
	if(!yes)
		OptRefresh(0)
		return
	var/mob/M = C.mob
	M.initShortcuts()
	M.shortcuts.keybinds = list()
	opt_lost = list()
	C.RefreshHotbar()
	opt_done = "Reset All Keybinds"
	OptReadRows()
	OptRefresh(0)
	spawn(12)
		if(open && screen && screen.id == "options" && opt_done == "Reset All Keybinds")
			opt_done = null
			OptRefresh(0)
