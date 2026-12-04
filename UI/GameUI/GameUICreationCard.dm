var/global/list/gameui_cr_stat_help = list(
	"Strength" = "This determines how fast (or slow) you gain Strength. Strength is used for melee attacks for the most part, though a few ranged attacks do exist.",
	"Endurance" = "This determines how fast (or slow) you gain Endurance. Endurance is used for melee defense. The more you have, the less damage melee attacks will do to you.",
	"Force" = "This determines how fast (or slow) you gain Force. Force is used for both Ki and Magical attacks, and determines the damage done by those.",
	"Offense" = "This determines how fast (or slow) you gain Offense. Offense is extremely important in regards to hitting players.",
	"Defense" = "This determines how fast (or slow) you gain Defense. Defense is extremely important in regards to avoiding attacks, both melee and ranged.",
	"Speed" = "This determines how fast (or slow) you gain Speed. Speed has a range of uses, including Attack Speed (mod), and is a important part of the Accuracy math.",
	"Vitality" = "This determines how fast (or slow) you gain Vitality. Vitality sets your maximum Health, and also makes you harder to knock back and lessens the Battle Power you lose to injuries.")

var/global/list/gameui_cr_rate_help = list(
	"Power Rate" = "This determines how fast (or slow) you gain Battle Power (BP).",
	"Intellect" = "This determines how fast (or slow) you gain Intelligence Experience. Intelligence is used to make Technology.",
	"Imagination" = "This determines how fast (or slow) you gain Enchantment Experience. Enchantment is used to make Magical Items.",
	"Anger" = "This determines your peak Anger power bonus. Anger builds as you take damage - a quarter of the bonus at 75% health, half at 50% where you properly Anger, and the full bonus at 25%. Some buffs and events can push you along the curve faster.",
	"Regeneration" = "This determines how fast (or slow) you recover Health while Meditating. This cannot be increased at character creation, but various items and abilities may be able to increase it.",
	"Recovery" = "This determines how fast (or slow) you recover Energy and charge Ki attacks. It cannot be trained, but various abilities can increase or decrease it.")

var/global/list/gameui_cr_rate_names = list("Power Rate", "Learning", "Intellect", "Imagination", "Growth", "Anger", "Regeneration", "Recovery")

/datum/gameui_screen/creation/proc/CardFor(client/C, datum/gameui_state/S, lid, row)
	var/mob/M = C.mob
	if(!M || !M.race)
		return null
	var/list/K
	switch(lid)
		if("sr", "srl", "srr")
			var/nm = gameui_cr_stats[row + 1]
			var/datum/statHolder/A = Archive(C, S)
			var/datum/stat/st = A.vars[nm]
			K = list("kind" = "Stat", "name" = nm, "text" = gameui_cr_stat_help[nm], "value" = "[st.invested]",
				"meta" = "Base [GameUICrNum(st.base)], plus [st.invested] points")
		if("rates", "srates")
			var/nm = gameui_cr_rate_names[row + 1]
			var/list/rt = GameUICrRates(M.race)
			K = list("kind" = "Rate", "name" = nm, "text" = gameui_cr_rate_help[nm], "value" = rt[row + 1], "meta" = "Racial rate")
			if(nm == "Growth")
				K["text"] = "For every point you invest in a certain stat, you gain an extra [glob.progress.INVESTED_STAT_PER_POINT] of that stat every time you reach a new ascension, multiplied by this number."
		if("rc_f", "rc")
			var/list/RC = S.cr["racials"]
			var/i = S.cr["rc_top"] + row + 1
			if(i < 1 || i > RC.len)
				return null
			var/list/e = RC[i]
			var/list/te = GameUICrEntry(M.race, e["key"], e["n"])
			var/kind = "Passive"
			switch(e["kind"])
				if("skill")
					kind = "Skill"
				if("asc")
					kind = "Ascension"
				if("form")
					kind = "Transformation"
			K = list("kind" = kind, "name" = e["n"], "text" = te ? te["card"] : null, "value" = e["v"], "meta" = GameUICrMeta(e))
		if("cwa")
			var/word = ClassWord(C)
			if(!word)
				return null
			var/list/cls = ClassNames(C)
			var/ci = (word == "Core") ? S.cr["core_i"] : S.cr["class_i"]
			var/line = (word == "Core") ? GameUICrClassLineFor(cls[ci], "") : GameUICrClassLine(M.race, ci)
			K = list("kind" = "Class", "name" = cls[ci], "text" = line)
		if("rl_f", "rl")
			var/list/RL = S.cr["races"]
			var/ri = GameUINum(S.cr["rl_top"], 0) + row + 1
			if(ri > RL.len)
				return null
			var/race/R = RL[ri]
			K = list("kind" = "Race", "name" = R.name, "text" = "[R.desc]")
		if("og_f", "og")
			var/list/SP = S.cr["spawns"]
			var/i = S.cr["og_top"] + row + 1
			if(i < 1 || i > SP.len)
				return null
			var/obj/Special/Spawn/O = SP[i]
			K = list("kind" = "Origin", "name" = "[O.name]", "text" = O.desc ? "[O.desc]" : null,
				"rows" = list(list("Earning", "[GameUICrNum(O.EconomyChange)]x"), list("Learning", "[GameUICrNum(O.LearningChange)]x"),
					list("Logic", "[GameUICrNum(O.IntelligenceChange)]x"), list("Belief", "[GameUICrNum(O.ImaginationChange)]x")))
	if(K)
		S.cr["card_last"] = K
	return K

/datum/gameui_screen/creation/proc/InfoTarget(datum/gameui_state/S)
	switch(StepName(S))
		if("race")
			if(S.cr_tab == "rc")
				return list("rc_f", S.cr["rc_pick"] - 1 - S.cr["rc_top"])
			return list("rl_f", S.cr["race_i"] - 1 - GameUINum(S.cr["rl_top"], 0))
		if("stats")
			return list("sr", S.cr["stat_row"] - 1)
		if("origin")
			return list("og_f", S.cr["og_i"] - 1 - S.cr["og_top"])
	return null
