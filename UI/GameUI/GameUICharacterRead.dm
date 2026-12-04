/mob/var/list/menu_seen_passives

/proc/GameUISpacedName(key)
	var/out = ""
	var/n = length(key)
	for(var/i = 1 to n)
		var/c = text2ascii(key, i)
		if(i > 1 && c >= 65 && c <= 90)
			var/p = text2ascii(key, i - 1)
			if(p >= 97 && p <= 122)
				out += " "
		out += ascii2text(c)
	return out

/proc/GameUINum2(v)
	return "[round(v, 0.01)]"

/proc/GameUIIdentityParts(mob/M)
	var/list/parts = list()
	if(M.race && M.race.name)
		parts += "[M.race.name]"
	if(M.Secret)
		parts += M.secretDatum ? "[M.Secret] Tier [M.secretDatum.currentTier]" : "[M.Secret]"
	if(M.Saga)
		parts += "[M.Saga] Tier [M.SagaLevel]"
	return parts

/proc/GameUIGearClass(obj/Items/it)
	var/cat = "Item"
	if(istype(it, /obj/Items/Sword))
		cat = "Sword"
	else if(istype(it, /obj/Items/Armor))
		cat = "Armor"
	else if(istype(it, /obj/Items/Enchantment/Staff))
		cat = "Staff"
	else if(istype(it, /obj/Items/Gun))
		cat = "Gun"
	else if(istype(it, /obj/Items/Ammo))
		cat = "Ammo"
	return it.Class ? "[cat] / [it.Class]" : cat

/proc/GameUIItemIcon(obj/Items/it)
	if(!it || !it.icon)
		return null
	if(istype(it, /obj/Items/Sword) && ("Inventory" in icon_states(it.icon)))
		return list(it.icon, "Inventory")
	return list(it.icon, "")

/mob/proc/GameUIWeapons()
	var/list/w = list()
	for(var/obj/Items/it in list(EquippedSword(), EquippedSecondSword(), EquippedThirdSword(), EquippedStaff()))
		if(it && !(it in w))
			w += it
	return w

/mob/proc/GameUIWeaponSlots()
	return (NeedsThirdSword() || AllowsThirdSword()) ? 3 : 2

/mob/proc/GameUIPassives()
	var/list/out = list()
	for(var/p in GetMenuPassives())
		out += p
	return out

/mob/proc/GameUIPassiveSeen(key)
	return menu_seen_passives && (key in menu_seen_passives)

/mob/proc/GameUIMarkPassiveSeen(key)
	if(!menu_seen_passives)
		menu_seen_passives = list()
	if(!(key in menu_seen_passives))
		menu_seen_passives += key

/mob/proc/GameUIAnyNewPassive()
	for(var/p in GetMenuPassives())
		if(!GameUIPassiveSeen(p))
			return 1
	return 0

/client/proc/GameUICustomizeEntries()
	var/list/vl = (mob && mob.hud_customize_verbs) ? mob.hud_customize_verbs.Copy() : list()
	vl |= /mob/verb/Customize_Buff_Portraits
	var/list/owners = list()
	if(mob)
		for(var/vp in mob.verbs)
			if(vp:category == "Character Custom")
				vl |= vp
				owners["[vp]"] = mob
		for(var/obj/O in mob.contents)
			for(var/vp in O.verbs)
				if(vp:category == "Character Custom")
					if(owners["[vp]"])
						continue
					vl |= vp
					owners["[vp]"] = O
	var/list/resets = list()
	for(var/vp in vl.Copy())
		if(findtext("[vp:name]", "Reset") == 1)
			vl -= vp
			resets += vp
	vl += resets
	var/list/seen = list()
	var/list/out = list()
	for(var/vp in vl)
		var/nm = "[vp:name]"
		if(nm in seen)
			continue
		seen += nm
		out += vp
	cmenu_cust_list = out
	cmenu_cust_owners = owners
	if(mob && !mob.cust_recent_colors)
		mob.cust_recent_colors = CUST_SWATCHES.Copy()
	return out

/proc/GameUICustomKind(opt)
	if(opt == "Customize: Hair")
		return "sprite_color"
	if(opt in CUST_SPRITE_CFG)
		return "sprite"
	if(opt == "Customize")
		return "retexture"
	if(opt == "Reset Appearance" || opt == "Reset Overlays")
		return "reset"
	return "verb"

/datum/gameui_state/proc/CharWrap(txt, room_ref, role, px_set)
	var/list/out = list()
	var/cur = ""
	var/room = room_ref * geo["ss"]
	for(var/w in splittext(txt, " "))
		var/trial = length(cur) ? "[cur] [w]" : w
		if(length(cur) && TextW(trial, role, px_set, 0) > room)
			out += cur
			cur = w
		else
			cur = trial
	if(length(cur))
		out += cur
	return out

/datum/gameui_state/proc/CharScrollData(list/D, lid, n)
	var/full = (lid == "gr") ? GAMEUI_CHAR_GEAR_FULL : GAMEUI_CHAR_LIST_FULL
	var/top = GameUINum(ch_top[lid], 0)
	top = clamp(top, 0, max(0, n - full))
	ch_top[lid] = top
	D["[lid]_scroll"] = list(top, n)
	D["[lid]_more"] = (n - top > full) ? 1 : ""
	return top

/datum/gameui_screen/character/proc/CharShell(client/C, datum/gameui_state/S, mob/M, list/D, page)
	D["page"] = page
	var/rp = 0
	try
		rp = round(M.GetRPPSpendable(), 1)
	catch
		rp = 0
	D["rp"] = "[Commas(rp)]"
	D["pot"] = "[round(M.Potential, 1)]"
	D["pot_status"] = "[M.PotentialStatus]"
	D["nb"] = (page in list("overview", "power", "personal")) ? 1 : ""
	D["hints"] = (S.ch_zone == "index") ? "outer" : "inner_[page]"
	D["p0"] = list("mob" = M)
	var/bp = ""
	try
		bp = Commas(round(M.Get_Scouter_Reading(M), 1))
	catch
		bp = ""
	D["bp"] = "[bp]"

/datum/gameui_screen/character/proc/CharOverview(client/C, datum/gameui_state/S, mob/M, list/D)
	var/list/cd = M.GetCharMenuData()
	D["name"] = "[M.name]"
	var/list/parts = GameUIIdentityParts(M)
	for(var/i = 1 to 3)
		D["idp[i - 1]"] = (parts.len >= i) ? parts[i] : null
	for(var/i = 1 to 2)
		D["idm[i - 1]"] = (parts.len > i) ? 1 : ""
	D["power"] = cd["power"]
	D["energy"] = cd["energy"]
	var/list/vals = list(M.GetStr(), M.GetEnd(), M.GetSpd(), M.GetFor(), M.GetOff(), M.GetDef(), M.GetVit())
	var/list/bases = list(M.BaseStr() + M.GetEquippedWeaponStrAdd(), M.BaseEnd() + M.GetEquippedWeaponEndAdd(), M.BaseSpd() + M.GetEquippedWeaponSpdAdd(),
		M.BaseFor() + M.GetEquippedWeaponForAdd(), M.BaseOff() + M.GetEquippedWeaponOffAdd(), M.BaseDef() + M.GetEquippedWeaponDefAdd(), M.BaseVit())
	var/mx = 0.0001
	for(var/v in vals)
		mx = max(mx, v)
	for(var/i = 1 to 7)
		D["attr[i - 1]"] = GameUINum2(vals[i])
		D["base[i - 1]"] = "([GameUINum2(bases[i])])"
		D["attr[i - 1]_f"] = vals[i] / mx
	D["avg"] = cd["avg"]
	var/obj/wf = M.WellFedBuff()
	var/n = 0
	for(var/obj/Skills/B in M.GetMenuBuffs())
		if(B == wf || n >= GAMEUI_CHAR_BUFFS)
			continue
		var/ic = SkillMenuIcon(B)
		if(!ic)
			continue
		D["buff[n]"] = list(ic, SkillMenuIconState(B))
		n++
	if(wf)
		var/obj/Skills/Buffs/SlotlessBuffs/Autonomous/Well_Fed/W = wf
		D["wf"] = 1
		D["wf_left"] = "[M.WellFedMinutesLeft()] min left"
		D["wf_eff"] = "[M.WellFedLine()]"
		D["wf_dish"] = list(COOKING_DISH_ICON, "[W.dish_id]")
	else
		D["wf_none"] = 1

/datum/gameui_screen/character/proc/CharPower(client/C, datum/gameui_state/S, mob/M, list/D)
	var/list/cd = M.GetCharMenuData()
	D["pw_power"] = cd["power"]
	D["pw_b0"] = cd["frompot"]
	D["pw_b1"] = cd["base"]
	D["pw_b2"] = cd["frombuffs"]
	D["pw_b3"] = cd["powermult"]
	D["pw_anger"] = cd["curanger"]
	D["pw_amax"] = cd["angermax"]
	D["pw_maxlab"] = "Max"
	var/cur = text2num(replacetext(cd["curanger"], "%", ""))
	var/amax = text2num(replacetext(cd["angermax"], "%", ""))
	D["pw_anger_f"] = (amax > 0) ? clamp(cur / amax, 0, 1) : 0
	var/PDam = 1 + (M.HasPureDamage() / 10)
	var/PRed = 1 + (M.HasPureReduction() / 10)
	D["pw_dboost"] = "x[PDam]"
	D["pw_dboost_s"] = "([PDam * 100]%)"
	D["pw_dred"] = "x[PRed]"
	D["pw_dred_s"] = "([PRed * 100]%)"
	D["pw_recov"] = "[round(M.GetRecov(), 0.01)]"
	D["pw_recov_s"] = "([M.BaseRecov()])"
	D["pw_energy"] = cd["energy"]
	D["pw_godki"] = cd["godki"]
	D["pw_maouki"] = cd["maouki"]
	D["pw_magic"] = cd["magic"]
	D["pw_transpot"] = replacetext(cd["transpot"], "/", " / ")
	D["pw_chips"] = replacetext(cd["chips"], "/", " / ")

/datum/gameui_screen/character/proc/CharPassives(client/C, datum/gameui_state/S, mob/M, list/D)
	var/list/keys = M.GameUIPassives()
	S.ch_rows["pas"] = keys
	var/n = keys.len
	if(n && S.ch_zone == "list")
		M.GameUIMarkPassiveSeen(keys[clamp(GameUINum(S.ch_pick["pas"], 1), 1, n)])
	var/top = S.CharScrollData(D, "pas", n)
	D["pas_note"] = "[n] held"
	for(var/i = 0 to GAMEUI_CHAR_LIST_FULL - 1)
		var/e = top + i + 1
		if(e > n)
			continue
		var/k = keys[e]
		var/val = M.passive_handler ? M.passive_handler.Get(k) : 0
		D["pas[i]"] = list("n" = GameUISpacedName(k), "v" = "[val]")
		D["pas[i]_n"] = 1
		D["pas[i]_v"] = 1
		D["pas[i]_new"] = M.GameUIPassiveSeen(k) ? "" : 1
	var/pick = clamp(GameUINum(S.ch_pick["pas"], 1), 1, max(1, n))
	if(!n)
		return
	var/k = keys[pick]
	D["pas_count"] = "[pick < 10 ? "0" : ""][pick] / [n < 10 ? "0" : ""][n]"
	D["pas_dn"] = GameUISpacedName(k)
	D["pas_dv"] = "[M.passive_handler ? M.passive_handler.Get(k) : 0]"
	var/desc = (global.PassiveInfo && (k in global.PassiveInfo)) ? StripBalanceNote(global.PassiveInfo[k]) : "No description available."
	desc = replacetext(desc, "<br>", " ")
	var/list/para = S.doc["char"]["para"]["pas"]
	var/list/lines = S.CharWrap(desc, para["room"], para["role"], S.ItemPx("pas:d0"))
	for(var/i = 1 to min(lines.len, GAMEUI_CHAR_DESC_LINES))
		D["pas_d[i - 1]"] = lines[i]

/datum/gameui_state/proc/ItemPx(id)
	var/atom/movable/gameui_piece/T = FirstOf(id)
	if(T && T.it["live_text"])
		return T.it["live_text"]["px"][geo["set"]]
	return 24

/datum/gameui_screen/character/proc/CharCustomize(client/C, datum/gameui_state/S, mob/M, list/D)
	var/list/vl = C.GameUICustomizeEntries()
	S.ch_rows["cus"] = vl
	var/n = vl.len
	var/top = S.CharScrollData(D, "cus", n)
	D["cus_note"] = "[n] options"
	for(var/i = 0 to GAMEUI_CHAR_LIST_FULL - 1)
		var/e = top + i + 1
		if(e > n)
			continue
		var/nm = "[vl[e]:name]"
		D["cus[i]"] = list("l" = nm, "r" = (findtext(nm, "Customize: ") == 1) ? copytext(nm, 12) : nm)
		if(findtext(nm, "Customize: ") == 1)
			D["cus[i]_pre"] = 1
			D["cus[i]_r"] = 1
		else
			D["cus[i]_l"] = 1
	if(!n)
		return
	var/pick = clamp(GameUINum(S.ch_pick["cus"], 1), 1, n)
	var/opt = "[vl[pick]:name]"
	var/kind = GameUICustomKind(opt)
	D["cus_count"] = "[pick < 10 ? "0" : ""][pick] / [n < 10 ? "0" : ""][n]"
	D["cus_dt"] = opt
	D["cus_kind"] = kind
	switch(kind)
		if("sprite_color", "sprite")
			D["cus_sprite"] = 1
			D["cus_dd"] = 1
			D["cus_desc"] = CUSTOM_DESC[opt]
			var/list/cfg = CUST_SPRITE_CFG[opt]
			var/ox = M.vars[cfg["ox"]]
			var/oy = M.vars[cfg["oy"]]
			D["cus_ox"] = "[isnull(ox) ? 0 : ox]"
			D["cus_oy"] = "[isnull(oy) ? 0 : oy]"
			D["ca0"] = "browse"
			D["ca0_hit"] = 1
			if(kind == "sprite_color")
				D["cus_color"] = 1
				D["ca1"] = "color"
				D["ca1_hit"] = 1
				for(var/j = 1 to min(6, M.cust_recent_colors.len))
					D["cus_sw[j - 1]"] = M.cust_recent_colors[j]
		if("retexture")
			D["ca0"] = "item"
			D["ca0_hit"] = 1
		if("reset")
			D["cus_dq"] = "Run [opt] now?"
			D["ca0"] = "confirm"
			D["ca0_hit"] = 1
		if("verb")
			D["cus_dd"] = 1
			D["cus_desc"] = (opt in CUSTOM_DESC) ? CUSTOM_DESC[opt] : "Opens this customization."
			D["ca0"] = "open"
			D["ca0_hit"] = 1
	if(D["cus_dd"])
		D["cus_dd"] = D["cus_desc"]

/datum/gameui_screen/character/proc/CharGear(client/C, datum/gameui_state/S, mob/M, list/D)
	var/list/weapons = M.GameUIWeapons()
	var/wslots = M.GameUIWeaponSlots()
	var/list/slot_items = list(null, null, null, M.EquippedArmor(), null)
	for(var/i = 1 to min(3, weapons.len))
		slot_items[i] = weapons[i]
	S.ch_rows["eq"] = slot_items
	for(var/i = 1 to 5)
		var/obj/Items/it = slot_items[i]
		var/s = i - 1
		if(it)
			D["eq[s]_row"] = 1
			D["eq[s]_item"] = 1
			D["eq[s]_name"] = "[it.name]"
			D["eq[s]_icon"] = GameUIItemIcon(it)
		else if(i <= 3 && i > wslots)
			D["eq[s]_lock"] = 1
		else
			D["eq[s]_row"] = 1
			D["eq[s]_empty"] = 1
	var/list/items = M.InvItemsFor("Gear")
	S.ch_rows["gr"] = items
	var/n = items.len
	var/top = S.CharScrollData(D, "gr", n)
	D["gr_note"] = "[n] items"
	for(var/i = 0 to GAMEUI_CHAR_GEAR_FULL - 1)
		var/e = top + i + 1
		if(e > n)
			continue
		var/obj/Items/it = items[e]
		var/worn = findtext(it.suffix, "Equipped") ? 1 : 0
		D["gr[i]"] = list("n" = "[it.name]", "c" = GameUIGearClass(it))
		D["gr[i]_n"] = 1
		D["gr[i]_icon"] = GameUIItemIcon(it)
		if(worn)
			D["gr[i]_worn"] = 1
			D["gr[i]_c"] = 1
		else
			D["gr[i]_c1"] = 1
	if(!n)
		return
	var/pick = clamp(GameUINum(S.ch_pick["gr"], 1), 1, n)
	var/obj/Items/it = items[pick]
	var/worn = findtext(it.suffix, "Equipped") ? 1 : 0
	D["gd_count"] = "[pick < 10 ? "0" : ""][pick] / [n < 10 ? "0" : ""][n]"
	D["gd_name"] = "[it.name]"
	D["gd_sub"] = GameUIGearClass(it)
	D["gd_item"] = 1
	D["gd_icon"] = GameUIItemIcon(it)
	D["gd_worn_icon"] = list(M.icon, it.icon)
	if(worn)
		D["gd_worn"] = 1
	D["gd_el0"] = istype(it, /obj/Items/Armor) ? "Absorb" : "Damage"
	D["gd_el1"] = "Accuracy"
	D["gd_el2"] = "Speed"
	D["gd_ev0"] = "x[round(it.DamageEffectiveness ? it.DamageEffectiveness : 1, 0.01)]"
	D["gd_ev1"] = "x[round(it.AccuracyEffectiveness ? it.AccuracyEffectiveness : 1, 0.01)]"
	D["gd_ev2"] = "x[round(it.SpeedEffectiveness ? it.SpeedEffectiveness : 1, 0.01)]"
	if(it.Repairable && it.ShatterMax)
		D["gd_dur"] = "[round(it.ShatterCounter)] / [round(it.ShatterMax)]"
		D["gd_dur_f"] = clamp(it.ShatterCounter / it.ShatterMax, 0, 1)
	var/eo = "None"
	var/ed = "None"
	if(it.Element)
		if(istype(it, /obj/Items/Armor))
			ed = "[it.Element]"
		else
			eo = "[it.Element]"
	D["gd_rv0"] = eo
	D["gd_rv1"] = ed
	D["ga0"] = worn ? "unequip" : "equip"
	D["ga0_hit"] = 1
	D["ga1"] = "rename"
	D["ga1_hit"] = 1
	D["ga2"] = "layer"
	D["ga2_lbl"] = "Layer: [it.LayerPriority]"
	D["ga2_hit"] = 1
	if(CanBeHat(it))
		D["ga3"] = it.IsHat ? "on" : "off"
		D["ga3_hit"] = 1
	else
		D["ga3_off"] = "off"

/datum/gameui_screen/character/proc/CharPersonal(client/C, datum/gameui_state/S, mob/M, list/D)
	D["name"] = "[M.name]"
	var/list/parts = GameUIIdentityParts(M)
	D["identity"] = jointext(parts, " - ")
	D["pronouns"] = "[M.subjectpronoun()] / [M.objectpronoun()]"
	D["race"] = (M.race && M.race.name) ? "[M.race.name]" : ""
	if(M.Saga)
		D["saga"] = "[M.Saga] Tier [M.SagaLevel]"
	D["rp_raw"] = "[round(M.RPPSpendable)]"
	D["rp_used"] = "[round(M.RPPSpent)]"
	D["portrait"] = M.CharPortrait ? list(M.CharPortrait, M.PortraitState()) : list(PORTRAIT_DEFAULT_RESOURCE, "")
	if(M.preventRename)
		D["pa0_off"] = "rename"
	else
		D["pa0"] = "rename"
		D["pa0_hit"] = 1
	D["pa1"] = "change"
	D["pa1_hit"] = 1
	D["pa2"] = "open_logs"
	D["pa2_hit"] = 1
	D["pa3"] = "choose_portrait"
	D["pa3_hit"] = 1
