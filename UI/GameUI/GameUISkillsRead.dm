/mob/var/list/menu_seen_skills

var/global/list/gameui_sk_kind_type = list("Queues" = "Queue", "Buffs" = "Buff", "Grapples" = "Grapple", "Projectiles" = "Projectile", "Autohits" = "AutoHit", "Misc" = "Misc")
var/global/list/gameui_sk_kind_word = list("Queue" = "Queue", "Buff" = "Buff", "Grapple" = "Grapple", "Projectile" = "Projectile", "AutoHit" = "Autohit", "Misc" = "Misc")
var/global/list/gameui_sk_needs = list("Unarmed Only", "Requires Sword", "Heavy Sword Only")

/mob/proc/GameUISkillKey(obj/Skills/S)
	return "[S.type]"

/mob/proc/GameUISeenInit()
	if(!menu_seen_skills)
		menu_seen_skills = list()

/mob/proc/GameUISkillSeen(obj/Skills/S)
	GameUISeenInit()
	return GameUISkillKey(S) in menu_seen_skills

/mob/proc/GameUIMarkSkillSeen(obj/Skills/S)
	GameUISeenInit()
	var/k = GameUISkillKey(S)
	if(!(k in menu_seen_skills))
		menu_seen_skills += k

/mob/proc/GameUIOwnedAll()
	var/list/out = list()
	for(var/obj/Skills/S in GetMenuSkills("All"))
		if(!istype(S, /obj/Skills/Ougi))
			out += S
	if(!MechMenuSkills("All"))
		out += OugiOwnedList()
	return out

/mob/proc/GameUIKindOf(obj/Skills/S)
	if(istype(S, /obj/Skills/Ougi))
		return "Ougi"
	var/t = SkillMenuType(S)
	for(var/k in gameui_sk_kind_type)
		if(gameui_sk_kind_type[k] == t)
			return k
	return "Misc"

/mob/proc/GameUIOwnedOf(kind)
	var/list/all = GameUIOwnedAll()
	if(kind == "All")
		return all
	var/list/out = list()
	for(var/obj/Skills/S in all)
		if(GameUIKindOf(S) == kind)
			out += S
	return out

/mob/proc/GameUIKindCounts(list/kinds)
	var/list/c = list()
	for(var/k in kinds)
		c[k] = 0
	var/list/all = GameUIOwnedAll()
	c["All"] = all.len
	for(var/obj/Skills/S in all)
		var/k = GameUIKindOf(S)
		c[k] = GameUINum(c[k], 0) + 1
	return c

/mob/proc/GameUIAnyNewSkill()
	for(var/obj/Skills/S in GameUIOwnedAll())
		if(!GameUISkillSeen(S))
			return 1
	return 0

/mob/proc/GameUISlotSkill(i)
	if(i == 12)
		return OugiEquipped()
	initShortcuts()
	return shortcuts.vars["shortcut[i + 1]"]

/mob/proc/GameUISlotOf(obj/Skills/S)
	if(!S)
		return -1
	if(istype(S, /obj/Skills/Ougi))
		return (OugiEquipped() == S) ? 12 : -1
	initShortcuts()
	for(var/i = 1 to HOTBAR_SLOTS)
		if(shortcuts.vars["shortcut[i]"] == S)
			return i - 1
	return -1

/mob/proc/GameUISlotKey(i)
	var/id = (i == 12) ? "ougi" : "hotbar[i + 1]"
	var/k = KeybindKey(id)
	if(!k)
		k = KeybindKey(id, 2)
	return k ? KeyDisplay(k) : ""

/mob/proc/GameUISlotRaw(i)
	var/id = (i == 12) ? "ougi" : "hotbar[i + 1]"
	return list(KeybindKey(id), KeybindKey(id, 2))

/mob/proc/GameUISlotCooling(obj/Skills/S)
	return S && (S.Using || S.cooldown_remaining)

/mob/proc/GameUISetSlot(i, obj/Skills/S)
	initShortcuts()
	shortcuts.vars["shortcut[i + 1]"] = S

/mob/proc/GameUIIconOf(obj/Skills/S)
	if(!S)
		return null
	return list(SkillMenuIcon(S), SkillMenuIconState(S))

/proc/GameUIStripTags(t)
	var/out = ""
	var/inside = 0
	for(var/i = 1 to length(t))
		var/c = copytext(t, i, i + 1)
		if(c == "<")
			inside = 1
		else if(c == ">")
			inside = 0
		else if(!inside)
			out += c
	return out

/proc/GameUICapFirst(t)
	if(!t)
		return t
	return uppertext(copytext(t, 1, 2)) + copytext(t, 2)

/proc/GameUISkillLine(obj/Skills/S)
	var/t = S.Desc
	if(!t && ("ActiveMessage" in S.vars))
		t = S.vars["ActiveMessage"]
	if(!istext(t) || !length(t))
		return null
	return GameUICapFirst(GameUIStripTags(t))

/proc/GameUISkillFacts(obj/Skills/S)
	var/list/facts = list()
	var/need = null
	var/list/L = S.InfoPanelLines()
	var/skip = 0
	var/d = S.Desc
	if(istext(d) && length(d))
		skip = length(WrapDescLines(d, 47))
	var/n = 0
	for(var/ln in L)
		n++
		if(n <= skip)
			continue
		var/t = GameUIStripTags("[ln]")
		if(!length(t))
			continue
		if(t in gameui_sk_needs)
			if(!need)
				need = t
			continue
		if(t == "Grapples")
			facts += list(list("Grapples", "Yes"))
			continue
		var/c = findtext(t, ": ")
		if(!c)
			facts += list(list("", t))
			continue
		var/lbl = copytext(t, 1, c)
		var/val = trimtext(copytext(t, c + 2))
		if(!length(val) || val == "s")
			continue
		if(lbl == "Charges")
			var/p = findtext(val, " (refreshes every ")
			var/count = p ? copytext(val, 1, p) : val
			facts += list(list("Charges", replacetext(count, "/", " / ")))
			if(p)
				var/rest = copytext(val, p + length(" (refreshes every "))
				rest = replacetext(rest, ")", "")
				facts += list(list("Refresh", "[rest] each"))
			continue
		if(lbl == "Cooldown" && copytext(val, length(val)) == "s")
			val = "[val]"
		facts += list(list(lbl, val))
	return list(facts, need)

/proc/GameUIBuffLines(obj/Skills/Buffs/B)
	var/list/lead = list()
	for(var/ln in B.BuffBoostLines())
		var/t = GameUIStripTags("[ln]")
		var/c = findtext(t, ": ")
		if(c)
			lead += list(list(copytext(t, 1, c), copytext(t, c + 2)))
		else
			lead += list(list("", t))
	var/list/pas = list()
	for(var/p in B.passives)
		if(PassiveHiddenInPanel(p))
			continue
		var/v = B.passives[p]
		pas += list(list(GameUISpaced("[p]"), "[v]"))
	return list(lead, pas)

/proc/GameUISpaced(t)
	var/out = ""
	for(var/i = 1 to length(t))
		var/c = copytext(t, i, i + 1)
		if(i > 1)
			var/p = copytext(t, i - 1, i)
			if(c == uppertext(c) && c != lowertext(c) && p == lowertext(p) && p != uppertext(p))
				out += " "
		out += c
	return out

/proc/GameUIOugiFacts(obj/Skills/Ougi/O)
	var/list/facts = list()
	var/s = O.OugiStrBlend
	var/f = O.OugiForBlend
	var/total = s + f
	if(total > 0)
		if(s)
			facts += list(list("Scales", "[round(s / total * 100, 1)] percent with Strength"))
		if(f)
			facts += list(list(s ? "" : "Scales", "[round(f / total * 100, 1)] percent with Force"))
	if(O.OugiSecondary)
		facts += list(list("Secondary", "[O.OugiSecondary]"))
	return facts

/mob/proc/GameUIRefundable(obj/Skills/S)
	if(!S || !RefundableSkill(S))
		return 0
	return !RefundGateRefusal()

/mob/proc/GameUIRefundNamed(obj/Skills/S)
	if(!S || !(S in contents))
		return 0
	var/why = RefundGateRefusal()
	if(why)
		src << why
		return 0
	if(!RefundableSkill(S))
		return 0
	RefundNamedSkill(S)
	return 1

/client/proc/GameUIAcquireEntries(cat)
	var/keep = aq_tab
	aq_tab = cat
	AqBuildEntries()
	aq_tab = keep
	var/list/E = aq_entries ? aq_entries.Copy() : list()
	return E

/proc/GameUIAqHead(datum/aqentry/E)
	var/t = replacetext(E.name, "&#183;", "|")
	t = replacetext(t, "&#160;", " ")
	var/list/parts = splittext(t, "|")
	var/head = trimtext(parts[1])
	var/right = (parts.len > 1) ? trimtext(parts[2]) : ""
	var/list/words = splittext(lowertext(head), " ")
	var/out = ""
	for(var/w in words)
		if(!length(w))
			continue
		out += (length(out) ? " " : "") + GameUICapFirst(w)
	var/r = null
	if(findtext(right, "PICKS "))
		var/list/ab = splittext(copytext(right, 7), "/")
		if(ab.len == 2)
			r = "Picks [ab[1]] of [ab[2]]"
	return list(out, r)

/proc/GameUIAqName(datum/aqentry/E)
	var/t = replacetext(E.name, "&#160;", "")
	t = replacetext(t, "&#187;", "")
	return trimtext(t)

/mob/proc/GameUIChosenStyle()
	if(istype(StyleBuff, /obj/Skills/Buffs/NuStyle))
		return StyleBuff
	for(var/obj/Skills/Buffs/NuStyle/st in src)
		return st
	return null
