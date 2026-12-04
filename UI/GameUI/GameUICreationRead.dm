#define GAMEUI_CARD_DIR "Saves/Cards/"

var/global/list/gameui_cr_order = list("Human", "Saiyan", "Namekian", "Android", "Changeling", "Hollow", "Wilder")
var/global/list/gameui_cr_text
var/global/list/gameui_cr_classlines

/obj/save_card
	var/card_name
	var/card_race
	var/card_saga
	var/card_pot
	var/card_last

/mob/var/tmp/list/creation_pick

/proc/GameUICrText()
	if(!gameui_cr_text)
		gameui_cr_text = GameUICreationText()
		gameui_cr_classlines = GameUICreationClassLines()
	return gameui_cr_text

/proc/GameUICrSpaced(t)
	var/out = ""
	var/n = length(t)
	for(var/i = 1 to n)
		var/c = copytext(t, i, i + 1)
		var/a = text2ascii(c)
		if(i > 1 && a >= 65 && a <= 90)
			var/p = text2ascii(copytext(t, i - 1, i))
			if(p >= 97 && p <= 122)
				out += " "
		out += c
	return out

/proc/GameUICrNum(v)
	if(!isnum(v))
		return "[v]"
	return "[round(v, 0.01)]"

/proc/GameUICrRaces(mob/M)
	var/list/first = list()
	var/list/rest = list()
	for(var/race/R in races)
		if(R.removed || !M.CheckUnlock(R))
			continue
		if(R.name in gameui_cr_order)
			first[R.name] = R
		else
			rest += R
	var/list/out = list()
	for(var/n in gameui_cr_order)
		if(first[n])
			out += first[n]
	for(var/race/R in rest)
		out += R
	return out

/proc/GameUICrFile(f)
	if(!f)
		return ""
	var/t = "[f]"
	var/at = findlasttext(t, "/")
	if(at)
		t = copytext(t, at + 1)
	return t

/proc/GameUICrTransName(transformation/T)
	var/t = "[T.type]"
	var/at = findlasttext(t, "/")
	t = copytext(t, at + 1)
	var/list/words = splittext(t, "_")
	var/out = ""
	for(var/w in words)
		if(!length(w))
			continue
		out += (out ? " " : "") + uppertext(copytext(w, 1, 2)) + copytext(w, 2)
	return out

/proc/GameUICrEntry(race/R, key, name)
	var/list/T = GameUICrText()
	var/list/E = T[R.name]
	if(!E)
		return null
	if(E[key])
		return E[key]
	if(E[name])
		return E[name]
	return null

/proc/GameUICrRacials(race/R)
	var/list/out = list()
	for(var/p in R.passives)
		out += list(list("n" = GameUICrSpaced(p), "key" = p, "k" = "Passive", "v" = GameUICrNum(R.passives[p]), "pot" = 0, "kind" = "passive"))
	for(var/s in R.skills)
		if(!ispath(s))
			continue
		var/obj/Skills/SK = s
		var/nm = initial(SK.name)
		out += list(list("n" = nm, "key" = nm, "k" = "Skill", "v" = "", "pot" = 0, "kind" = "skill"))
	var/i = 0
	for(var/ascension/A in R.ascensions)
		i++
		out += list(list("n" = "Ascension [i]", "key" = "Ascension [i]", "k" = "", "v" = "[A.unlock_potential]", "pot" = 1, "kind" = "asc", "asc" = A, "i" = i))
	for(var/transformation/T in R.transformations)
		var/nm = GameUICrTransName(T)
		var/up = T.unlock_potential
		out += list(list("n" = nm, "key" = nm, "k" = "Form", "v" = (up > 0) ? "[up]" : "", "pot" = (up > 0), "kind" = "form", "up" = up))
	return out

/proc/GameUICrGains(ascension/A)
	var/list/out = list()
	var/list/order = list("anger" = "Anger", "strength" = "Strength", "endurance" = "Endurance", "force" = "Force", "offense" = "Offense",
		"defense" = "Defense", "speed" = "Speed", "vitality" = "Vitality", "recovery" = "Recovery", "powerAdd" = "Power Rate",
		"rppAdd" = "Learning", "intelligenceAdd" = "Intellect", "imaginationAdd" = "Imagination", "growthadd" = "Growth", "ecoAdd" = "Earning")
	for(var/v in order)
		var/x = A.vars[v]
		if(isnum(x) && x)
			out += list(list(order[v], "[x > 0 ? "+" : ""][GameUICrNum(x)]"))
	for(var/p in A.passives)
		var/x = A.passives[p]
		out += list(list(GameUICrSpaced(p), isnum(x) ? "[x > 0 ? "+" : ""][GameUICrNum(x)]" : "[x]"))
	for(var/s in A.skills)
		if(ispath(s))
			var/obj/Skills/SK = s
			out += list(list(initial(SK.name), "Skill"))
	return out

/proc/GameUICrMeta(list/e)
	switch(e["kind"])
		if("asc")
			var/n = e["i"]
			return "Unlocks at Potential [e["v"]][n > 1 ? ", after Ascension [n - 1]" : ""]"
		if("form")
			if(e["up"] > 0)
				return "Unlocks at Potential [e["up"]]"
			return "Granted when your story earns it"
	return "Yours from the start"

/proc/GameUICrClassLine(race/R, idx)
	GameUICrText()
	var/nm = R.classes[idx]
	if(gameui_cr_classlines[nm])
		return gameui_cr_classlines[nm]
	if(R.class_info && idx <= length(R.class_info))
		return "[R.class_info[idx]]"
	return ""

/proc/GameUICrStatsFor(race/R)
	var/list/s
	if(length(R.stats_per_class) > 0)
		s = R.stats_per_class[R.getClass()]
	if(!islist(s))
		s = list(R.strength, R.endurance, R.force, R.offense, R.defense, R.speed)
	var/list/out = list(s[1], s[2], s[3], s[4], s[5], s[6])
	out += (length(s) >= 7) ? s[7] : R.vitality
	return out

/proc/GameUICrRates(race/R)
	return list("[GameUICrNum(R.power)]x", "[GameUICrNum(R.learning)]x", "[GameUICrNum(R.intellect)]x", "[GameUICrNum(R.imagination)]x",
		"[GameUICrNum(R.growth)]x", "[round(R.anger * 100)]%", "[GameUICrNum(R.regeneration)]x", "[GameUICrNum(R.recovery)]x")

/proc/GameUICrHairs()
	var/list/out = list()
	for(var/obj/Hairs/H in Hair_List)
		if(istype(H, /obj/Hairs/No_Change))
			continue
		out += H
	return out

/proc/GameUICrSpawns(mob/M)
	var/list/out = list()
	if(!glob || !M.race)
		return out
	for(var/obj/Special/Spawn/S in glob.Spawns)
		if((M.race.name in S.DefaultRaces) || (M.ckey in S.SpecialPermissions))
			if(!(S in out))
				out += S
	return out

/proc/GameUICardPath(ckey)
	return "[GAMEUI_CARD_DIR][ckey]"

/proc/GameUICardStore(mob/M, ckey)
	if(!M || !ckey || !M.race)
		return 0
	var/obj/save_card/K = new
	K.appearance = M.appearance
	K.dir = SOUTH
	K.icon_state = ""
	K.pixel_x = 0
	K.pixel_y = 0
	K.pixel_w = 0
	K.pixel_z = 0
	K.transform = null
	K.filters = null
	K.alpha = 255
	K.maptext = null
	K.plane = FLOAT_PLANE
	K.layer = FLOAT_LAYER
	K.mouse_opacity = 0
	K.card_name = "[M.name]"
	K.card_race = "[M.race.name]"
	K.card_saga = M.Saga ? "[M.Saga], Tier [M.SagaLevel]" : ""
	K.card_pot = round(M.Potential)
	K.card_last = world.realtime
	if(!fexists("[GAMEUI_CARD_DIR].keep"))
		text2file("", "[GAMEUI_CARD_DIR].keep")
	var/r
	try
		r = call_ext(CHARACTER_SAVE_NATIVE, "byond:CbSaveMob")(K, GameUICardPath(ckey), list(), list())
	catch(var/exception/e)
		r = "error: [e]"
	K.loc = null
	if(copytext("[r]", 1, 3) != "ok")
		world.log << "save card [ckey]: [r]"
		return 0
	return 1

/proc/GameUICardPeek(path, name)
	var/v
	try
		v = call_ext(CHARACTER_SAVE_NATIVE, "byond:CbPeekVar")(path, name)
	catch
		v = null
	return v

/proc/GameUICardRead(ckey)
	var/list/K = list("name" = "", "race" = "", "saga" = "", "pot" = "", "last" = "", "fig" = null)
	var/p = GameUICardPath(ckey)
	var/last
	var/pot
	if(fexists(p))
		K["name"] = "[GameUICardPeek(p, "card_name")]"
		K["race"] = "[GameUICardPeek(p, "card_race")]"
		K["saga"] = "[GameUICardPeek(p, "card_saga")]"
		pot = GameUICardPeek(p, "card_pot")
		last = GameUICardPeek(p, "card_last")
		var/obj/O = CharacterLoadMob(p)
		if(O)
			O.loc = null
			K["fig"] = O
	else
		K["name"] = "[CharacterSaveName(ckey)]"
		var/sg = CharacterSaveReadVar(ckey, "Saga")
		var/sl = CharacterSaveReadVar(ckey, "SagaLevel")
		if(sg)
			K["saga"] = "[sg], Tier [isnum(sl) ? sl : 0]"
		pot = CharacterSaveReadVar(ckey, "Potential")
		last = CharacterSaveReadVar(ckey, "last_online")
	if(K["name"] == "null")
		K["name"] = ""
	for(var/k in list("race", "saga"))
		if(K[k] == "null")
			K[k] = ""
	if(isnum(pot))
		K["pot"] = "Potential [round(pot)]"
	if(isnum(last) && last > 0)
		K["last"] = time2text(last, "YYYY/MM/DD  hh:mm")
	return K
