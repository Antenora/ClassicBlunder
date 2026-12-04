var/global/list/gameui_tech_bench_rows
var/global/list/gameui_tech_ink = list()

/proc/GameUITechTree()
	if(length(TechnologyTree) < 1)
		fillOutTechTree()
	return TechnologyTree

/proc/GameUITechNode(name)
	var/list/T = GameUITechTree()
	return T[name]

/mob/proc/GameUITechLearned()
	if(!knowledgeTracker || !knowledgeTracker.learnedKnowledge)
		return list()
	return knowledgeTracker.learnedKnowledge

/mob/proc/GameUITechRP()
	var/rp = 0
	try
		rp = round(GetRPPSpendable(), 1)
	catch
		rp = 0
	return rp

/mob/proc/GameUITechState(knowledgePaths/tech/t, rp, rank, list/learned)
	if(!t)
		return "locked"
	if(t.name in learned)
		return "done"
	if(!t.meetsReqs(learned))
		return "locked"
	if(rank < TechNodeRankNeeded(t))
		return "rank"
	if(rp < TechNodeCost(t))
		return "poor"
	return "ready"

/proc/GameUITechGateOpen(list/req, list/anyof, list/learned)
	for(var/r in req)
		if(!(r in learned))
			return 0
	if(anyof && anyof.len)
		for(var/r in anyof)
			if(r in learned)
				return 1
		return 0
	return 1

/proc/GameUITechBenchOf(datum/craft_recipe/lifecraft/R)
	if(!R || !R.knowledge_req)
		return "Engineer"
	var/knowledgePaths/tech/t = GameUITechNode(R.knowledge_req)
	return (t && t.bench) ? t.bench : "Engineer"

/proc/GameUITechBenchRows(bench)
	if(!gameui_tech_bench_rows)
		gameui_tech_bench_rows = list()
		for(var/datum/craft_recipe/lifecraft/R in LifeCraftRecipes("Technology"))
			var/b = GameUITechBenchOf(R)
			if(!gameui_tech_bench_rows[b])
				gameui_tech_bench_rows[b] = list()
			gameui_tech_bench_rows[b] += R
	var/list/L = gameui_tech_bench_rows[bench]
	return L ? L : list()

/proc/GameUITechKind(datum/craft_recipe/lifecraft/R)
	if(R.field_craft)
		return "Field Craft"
	if(istype(R, /datum/craft_recipe/lifecraft/tech/part))
		return "Part"
	if(istype(R, /datum/craft_recipe/lifecraft/tech/consumable))
		return "Consumable"
	if(istype(R, /datum/craft_recipe/lifecraft/tech/handheld))
		return "Handheld"
	if(istype(R, /datum/craft_recipe/lifecraft/tech/placed))
		return "Placed Device"
	if(istype(R, /datum/craft_recipe/lifecraft/tech/wearable))
		return "Wearable"
	if(istype(R, /datum/craft_recipe/lifecraft/tech/door))
		return "Door"
	return "Device"

/proc/GameUITechIconOf(path)
	if(!ispath(path, /atom))
		return null
	var/atom/A = path
	var/f = initial(A.icon)
	if(!f)
		return null
	var/st = initial(A.icon_state)
	if(ispath(path, /obj/Items/Sword) && ("Inventory" in icon_states(f)))
		st = "Inventory"
	if(st && !(st in icon_states(f)))
		st = ""
	return list(f, st ? st : "")

/proc/GameUITechMatIcon(mc)
	var/datum/matdef/d = LifeMatDef(mc)
	if(!d)
		return null
	if(d.icon)
		var/st = d.icon_state
		if(st && !(st in icon_states(d.icon)))
			st = ""
		return list(d.icon, st ? st : "")
	if(d.mtype)
		return GameUITechIconOf(d.mtype)
	return null

/proc/GameUITechTitle(t)
	var/list/w = splittext("[t]", " ")
	for(var/i = 1 to w.len)
		var/s = w[i]
		if(length(s))
			w[i] = uppertext(copytext(s, 1, 2)) + copytext(s, 2)
	return jointext(w, " ")

/proc/GameUITechSlotName(datum/craft_slotreq/S)
	var/what
	if(S.matclass)
		what = LifeMatName(S.matclass)
	else if(S.category)
		var/c = "[S.category]"
		if(length(c) > 1 && copytext(c, length(c)) == "s")
			c = copytext(c, 1, length(c))
		what = "Any [c]"
	else if(S.mat_tag)
		what = "Any [S.mat_tag]"
	else
		what = S.name
	what = GameUITechTitle(what)
	if(S.min_tier > 1)
		what += " (Tier [S.min_tier]+)"
	return what

/mob/proc/GameUITechSlotHave(datum/craft_recipe/lifecraft/R, i)
	var/n = 0
	for(var/list/o in R.SlotOptions(src, i))
		n += o[3]
	return n

/mob/proc/GameUITechMaterials(datum/craft_recipe/lifecraft/R, runs)
	var/list/out = list()
	if(R.slots)
		for(var/i = 1 to R.slots.len)
			var/datum/craft_slotreq/S = R.slots[i]
			out += list(list("name" = GameUITechSlotName(S), "have" = GameUITechSlotHave(R, i), "need" = S.amount * runs, "icon" = S.matclass ? GameUITechMatIcon(S.matclass) : null))
	var/datum/craft_recipe/lifecraft/tech/T = R
	if(istype(T) && T.item_inputs)
		for(var/p in T.item_inputs)
			out += list(list("name" = TechItemName(p), "have" = TechItemCount(p), "need" = T.item_inputs[p] * runs, "icon" = GameUITechIconOf(p)))
	return out

/mob/proc/GameUITechMost(datum/craft_recipe/lifecraft/R)
	if(!R)
		return 0
	if(R.Locked(src))
		return 0
	var/most = 0
	try
		most = TechFieldMost(R)
	catch
		most = 0
	return max(0, most)

/client/proc/GameUITechBench()
	if(!mob)
		return null
	for(var/obj/LifeSkills/Station/Workbench/W in range(1, mob))
		return W
	return null

/proc/GameUITechInk(f, state)
	var/key = "[f]|[state]"
	if(gameui_tech_ink[key])
		return gameui_tech_ink[key]
	if(!f)
		return null
	var/icon/I
	if(state && (state in icon_states(f)))
		I = icon(f, state, SOUTH, 1)
	else
		I = icon(f, "", SOUTH, 1)
	var/w = I.Width()
	var/h = I.Height()
	var/ax1 = w + 1
	var/ay1 = h + 1
	var/ax2 = 0
	var/ay2 = 0
	var/sx1 = w + 1
	var/sy1 = h + 1
	var/sx2 = 0
	var/sy2 = 0
	for(var/y = 1 to h)
		for(var/x = 1 to w)
			var/p = I.GetPixel(x, y)
			if(!p)
				continue
			var/list/rgba = rgb2num(p)
			var/a = (rgba.len >= 4) ? rgba[4] : 255
			if(a <= 0)
				continue
			ax1 = min(ax1, x)
			ax2 = max(ax2, x)
			ay1 = min(ay1, y)
			ay2 = max(ay2, y)
			if(a >= 100)
				sx1 = min(sx1, x)
				sx2 = max(sx2, x)
				sy1 = min(sy1, y)
				sy2 = max(sy2, y)
	if(ax2 < ax1)
		gameui_tech_ink[key] = list(null, 0, 0, 0, 0, 0, 0)
		return gameui_tech_ink[key]
	if(sx2 < sx1)
		sx1 = ax1
		sx2 = ax2
		sy1 = ay1
		sy2 = ay2
	I.Crop(ax1, ay1, ax2, ay2)
	var/cw = ax2 - ax1 + 1
	var/ch = ay2 - ay1 + 1
	var/seen_l = sx1 - ax1
	var/seen_r = sx2 - ax1 + 1
	var/seen_t = ay2 - sy2
	var/seen_b = ay2 - sy1 + 1
	gameui_tech_ink[key] = list(fcopy_rsc(I), cw, ch, seen_l, seen_t, seen_r, seen_b)
	return gameui_tech_ink[key]
