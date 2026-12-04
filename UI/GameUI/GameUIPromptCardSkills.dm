/datum/gameui_screen/skills/Info(client/C, datum/gameui_state/S)
	if(S.sk_zone != "list")
		return null
	var/slot = S.sk_pick - 1 - S.sk_top
	return SkillCard(C, S, S.sk_pick, S.FirstOf("sk:hit[slot]"))

/datum/gameui_screen/skills/InfoAt(client/C, datum/gameui_state/S, atom/movable/gameui_piece/P)
	if(!P || P.role != "hit" || P.shown != 1 || P.lid != "sk_f")
		P = S.HitAt(S.card_params, list("sk_f"))
	if(!P)
		return null
	return SkillCard(C, S, S.sk_top + P.row + 1, P)

/datum/gameui_screen/skills/proc/SkillCard(client/C, datum/gameui_state/S, n, atom/movable/gameui_piece/P)
	if(!P || n < 1 || n > S.sk_rows.len || !C.mob)
		return null
	var/obj/Skills/K = S.sk_rows[n]
	if(!istype(K))
		return null
	var/list/box = S.PieceBox(P)
	if(!box)
		return null
	var/kind = istype(K, /obj/Skills/Buffs/NuStyle) ? "Style" : "Skill"
	var/meta = null
	if(istype(K, /obj/Skills/Ougi))
		meta = "Ougi"
	else if(istype(K, /obj/Skills/Buffs) && kind == "Skill")
		meta = "Buff"
	var/desc = GameUIStripTags(replacetext("[K.desc]", "<br>", " "))
	var/list/card = list("kind" = kind, "name" = "[K.name]", "text" = length(desc) ? desc : "No description available.")
	if(meta)
		card["meta"] = meta
	var/list/ic = C.mob.GameUIIconOf(K)
	if(islist(ic) && ic[1])
		var/f = C.GameUICardIcon(ic[1], ic[2])
		if(f)
			card["icon"] = f
	return list("card" = card, "box" = box)
