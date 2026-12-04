var/global/list/gameui_inv_ink = list()
var/global/list/gameui_inv_cats = list("consumables" = "Consumables", "clothing" = "Clothing", "items" = "Misc")
var/global/list/gameui_inv_no_main = list(/obj/Items/LifeTool, /obj/Items/FarmTool/WateringCan, /obj/Items/Tech/Lockpick, /obj/Items/Ordnance, /obj/Items/Material)
var/global/list/gameui_inv_layer_names = list("0" = "Standard", "0.1" = "Low", "0.2" = "Lower", "0.3" = "Lowest")

/mob/proc/GameUIInvItems(page)
	return InvItemsFor(gameui_inv_cats[page])

/proc/GameUIInvIcon(obj/Items/it)
	if(!it || !it.icon)
		return null
	var/list/v = istype(it, /obj/Items/Sword) ? GameUIItemIcon(it) : list(it.icon, it.icon_state)
	if(it.color && istext(it.color))
		v += it.color
	return v

/proc/GameUIInvWorn(obj/Items/it)
	return findtext(it.suffix, "Equipped") ? 1 : 0

/proc/GameUIInvCount(obj/Items/it)
	return it.Stackable ? max(0, it.TotalStack) : 1

/proc/GameUIInvKind(obj/Items/it)
	var/q = (it.CraftQuality && it.CraftQuality != QUAL_NORMAL) ? " / [QualityName(it.CraftQuality)] quality" : ""
	if(istype(it, /obj/Items/Edibles/Dish))
		return "Dish[q]"
	if(istype(it, /obj/Items/Edibles))
		return "Edible[q]"
	if(istype(it, /obj/Items/Flask))
		return "Flask"
	if(istype(it, /obj/Items/Wearables))
		return "Clothing"
	if(istype(it, /obj/Items/LifeTool))
		if(it.metal_id && LIFE_METAL_NAME[it.metal_id])
			return "Tool / [LIFE_METAL_NAME[it.metal_id]]-forged"
		return "Tool[q]"
	if(istype(it, /obj/Items/FarmTool))
		return "Farm Tool"
	if(istype(it, /obj/Items/Ordnance))
		return "Ordnance"
	if(istype(it, /obj/Items/Capsule))
		return "Capsule"
	if(istype(it, /obj/Items/GunMod))
		return "Gun Mod"
	if(istype(it, /obj/Items/Geode))
		return "Geode"
	if(istype(it, /obj/Items/BottledTreasure))
		return "Bottled Treasure"
	if(istype(it, /obj/Items/Enchantment))
		return "Enchantment"
	if(istype(it, /obj/Items/Chip))
		return "Chip"
	if(istype(it, /obj/Items/Gear))
		return "Gear"
	if(istype(it, /obj/Items/Tech))
		switch(it.TechType)
			if("Medicine", "Improved Medical Technology")
				return "Tech / Medicine"
			if("Engineering", "Cyber Engineering")
				return "Tech / Engineering"
		return "Tech[q]"
	return "Item[q]"

/proc/GameUIInvMain(mob/M, obj/Items/it)
	if(istype(it, /obj/Items/Edibles))
		return "eat"
	if(istype(it, /obj/Items/Wearables))
		return GameUIInvWorn(it) ? "remove" : "wear"
	if(istype(it, /obj/Items/Flask))
		return GameUIInvWorn(it) ? "remove" : "equip"
	if(istype(it, /obj/Items/Capsule))
		var/obj/Items/Capsule/Cp = it
		Cp.CapsulePrune()
		return Cp.stored ? "deploy" : null
	if(it.type == /obj/Items/Gear/Prosthetic_Limb)
		return GameUIInvWorn(it) ? null : "fit"
	if(istype(it, /obj/Items/GunMod))
		return "fit"
	if(istype(it, /obj/Items/Geode) || istype(it, /obj/Items/BottledTreasure))
		return "open"
	if(istype(it, /obj/Items/Gear))
		return GameUIInvWorn(it) ? "remove" : "equip"
	for(var/T in gameui_inv_no_main)
		if(istype(it, T))
			return null
	return "use"

/proc/GameUIInvDroppable(obj/Items/it)
	if(it.PermEquip || it.LegendaryItem)
		return 0
	if(it.suffix == "*Equipped*")
		return 0
	return 1

/proc/GameUIInvLayerName(v)
	if(!isnum(v))
		return "[v]"
	var/k = "[round(v, 0.1)]"
	if(gameui_inv_layer_names[k])
		return gameui_inv_layer_names[k]
	return k

/proc/GameUIInvPlainText(t)
	if(!t)
		return ""
	t = replacetext("[t]", "<br>", " ")
	var/out = ""
	var/inside = 0
	for(var/i = 1 to length(t))
		var/c = copytext(t, i, i + 1)
		if(c == "<")
			inside = 1
			continue
		if(c == ">")
			inside = 0
			continue
		if(!inside)
			out += c
	out = replacetext(out, "\n", " ")
	while(findtext(out, "  "))
		out = replacetext(out, "  ", " ")
	while(length(out) && copytext(out, 1, 2) == " ")
		out = copytext(out, 2)
	while(length(out) && copytext(out, length(out)) == " ")
		out = copytext(out, 1, length(out))
	return out

/proc/GameUIInvDesc(obj/Items/it)
	if(it.UpdatesDescription)
		it:Update_Description()
	return GameUIInvPlainText(StripBalanceNote(it.desc))

/mob/proc/GameUIInvFacts(obj/Items/it, list/page_items)
	var/list/F = list("label" = null, "lead" = null, "rows" = list())
	if(istype(it, /obj/Items/Wearables))
		F["label"] = "wear"
		var/list/cl = page_items ? page_items : InvItemsFor("Clothing")
		var/pos = cl.Find(it)
		F["rows"] += list(list("Order", "[pos] of [cl.len]"))
		F["rows"] += list(list("Layer", GameUIInvLayerName(it.LayerPriority)))
		F["rows"] += list(list("Hat", it.IsHat ? "On" : "Off"))
		return F
	if(istype(it, /obj/Items/Edibles/Dish))
		var/obj/Items/Edibles/Dish/D = it
		var/datum/craft_recipe/lifecraft/cooking/R = LifeCraftRecipe(D.dish_id)
		if(R)
			F["label"] = "wellfed"
			F["lead"] = R.FxLine(QualityClamp(D.CraftQuality))
			F["rows"] += list(list("Lasts", "[R.DurationMin()] min"))
			if(D.CreatorName)
				F["rows"] += list(list("Cook", "[D.CreatorName]"))
		return F
	var/bs = BeltSlotOf(it)
	if(it.BeltUsable && bs)
		F["label"] = "belt"
		var/k = KeybindKey("item[bs]") || KeybindKey("item[bs]", 2)
		F["rows"] += list(list("Slot", k ? KeyDisplay(k) : "[bs]"))
		F["rows"] += list(list("Hold", "[round(max(it.BeltHoldTime, 10) / 10, 1)] s"))
		return F
	var/list/rows = list()
	if(istype(it, /obj/Items/LifeTool) && it.metal_id && LIFE_METAL_NAME[it.metal_id])
		rows += list(list("Metal", "[LIFE_METAL_NAME[it.metal_id]]"))
		rows += list(list("Quality", "[QualityName(it.CraftQuality)]"))
	if(istype(it, /obj/Items/Capsule))
		var/obj/Items/Capsule/Cp = it
		if(Cp.stored)
			rows += list(list("Holds", "[Cp.stored:name]"))
	if(it.gem_id && LIFE_GEM_CLASS[it.gem_id])
		rows += list(list("Socket", "[LIFE_GEM_CLASS[it.gem_id]]"))
	if(it.metal_id && it.CraftQuality == QUAL_LEGENDARY && !it.Destructable && !istype(it, /obj/Items/Material))
		rows += list(list("Unbreakable", "Yes"))
	if(it.CreatorName && !istype(it, /obj/Items/Edibles))
		rows += list(list("Forged by", "[it.CreatorName]"))
	if(rows.len)
		F["label"] = "details"
		F["rows"] = rows.Copy(1, min(rows.len, GAMEUI_INV_FACT_SLOTS) + 1)
	return F

/datum/gameui_state/proc/InvGlyphW(g, role, pf)
	var/list/G = doc["inv"]["glyphs"]
	var/list/S = G ? G[geo["set"]] : null
	var/list/R = (S && S[role]) ? S[role]["[pf]"] : null
	if(R && !isnull(R[g]))
		return R[g]
	return pf

/datum/gameui_state/proc/InvTextRefFinal(t, role, pf)
	var/extra = 0
	for(var/g in list("…", "×"))
		var/n = 0
		var/i = findtext(t, g)
		while(i)
			n++
			i = findtext(t, g, i + length(g))
		if(n)
			t = replacetext(t, g, "")
			extra += n * InvGlyphW(g, role, pf)
	return TextW(t, role, pf, 0) + extra

/datum/gameui_state/proc/InvTextRef(t, role, px_ref)
	var/pf = (geo["ss"] == 1) ? px_ref : max(1, GameUIRoundHalfEven(px_ref * geo["ss"]))
	return InvTextRefFinal(t, role, pf) / geo["ss"]

/datum/gameui_state/proc/InvWrap(txt, room, role, px)
	var/list/out = list()
	var/cur = ""
	for(var/w in splittext(txt, " "))
		if(!length(w))
			continue
		var/trial = length(cur) ? "[cur] [w]" : w
		if(length(cur) && InvTextRef(trial, role, px) > room)
			out += cur
			cur = w
		else
			cur = trial
	if(length(cur))
		out += cur
	return out

/datum/gameui_state/proc/InvBalanced(txt, room, n, px)
	var/list/best = InvWrap(txt, room, "reg", px)
	var/r = room
	while(r > 120)
		r -= 8
		var/list/trial = InvWrap(txt, r, "reg", px)
		if(trial.len != n)
			break
		best = trial
	return best

/datum/gameui_state/proc/InvAtSentence(txt, room, px)
	var/list/best
	var/gap = 1e9
	var/n = length(txt)
	for(var/i = 1 to n - 1)
		var/c = copytext(txt, i, i + 1)
		if((c == "." || c == "!" || c == "?") && copytext(txt, i + 1, i + 2) == " ")
			var/a = copytext(txt, 1, i + 1)
			var/b = copytext(txt, i + 2)
			var/wa = InvTextRef(a, "reg", px)
			var/wb = InvTextRef(b, "reg", px)
			if(wa <= room && wb <= room && abs(wa - wb) < gap)
				gap = abs(wa - wb)
				best = list(a, b)
	return best

/datum/gameui_state/proc/InvDescLines(txt, room, limit, px)
	var/list/lines = InvWrap(txt, room, "reg", px)
	if(lines.len == 2 || lines.len == 3)
		lines = InvBalanced(txt, room, lines.len, px)
	if(lines.len == 2)
		var/list/at = InvAtSentence(txt, room, px)
		if(at)
			lines = at
	var/cut = lines.len > limit
	if(cut)
		var/list/words = splittext(lines[limit], " ")
		while(words.len > 1 && InvTextRef("[jointext(words, " ")]…", "reg", px) > room)
			words.Cut(words.len)
		var/last = jointext(words, " ")
		while(length(last) && (copytext(last, length(last)) in list(",", ";", ":")))
			last = copytext(last, 1, length(last))
		var/list/keep = lines.Copy(1, limit)
		keep += "[last]…"
		lines = keep
	return list(lines, cut)
