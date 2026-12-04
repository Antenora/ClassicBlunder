/datum/gameui_screen/character/Info(client/C, datum/gameui_state/S)
	var/page = PageName(S)
	var/lid = gameui_char_lists[page]
	if(S.ch_zone == "list" && lid)
		var/e = GameUINum(S.ch_pick[lid], 1)
		var/slot = e - 1 - GameUINum(S.ch_top[lid], 0)
		return CardOf(C, S, lid, e, S.FirstOf("[lid]:hit[slot]"))
	if(S.ch_zone == "eq" && page == "gear")
		var/row = S.sel["eq_f"]
		if(isnum(row) && row >= 0)
			return CardOf(C, S, "eq", row + 1, S.FirstOf("eq:hit[row]"))
	return null

/datum/gameui_screen/character/InfoAt(client/C, datum/gameui_state/S, atom/movable/gameui_piece/P)
	var/page = PageName(S)
	var/list/ok = (page == "passives") ? list("pas_f") : ((page == "gear") ? list("gr_f", "eq_f") : list())
	if(!ok.len)
		return null
	if(!P || P.role != "hit" || P.shown != 1 || !(P.lid in ok))
		P = S.HitAt(S.card_params, ok)
	if(!P)
		return null
	switch(P.lid)
		if("pas_f", "gr_f")
			var/l = copytext(P.lid, 1, length(P.lid) - 1)
			return CardOf(C, S, l, GameUINum(S.ch_top[l], 0) + P.row + 1, P)
		if("eq_f")
			return CardOf(C, S, "eq", P.row + 1, P)
	return null

/datum/gameui_screen/character/proc/CardOf(client/C, datum/gameui_state/S, lid, e, atom/movable/gameui_piece/P)
	var/list/rows = S.ch_rows[lid]
	if(!rows || e < 1 || e > rows.len || !P || !C.mob)
		return null
	var/list/box = S.PieceBox(P)
	if(!box)
		return null
	var/mob/M = C.mob
	if(lid == "pas")
		var/k = rows[e]
		var/desc = (global.PassiveInfo && (k in global.PassiveInfo)) ? StripBalanceNote(global.PassiveInfo[k]) : "No description available."
		desc = replacetext(desc, "<br>", " ")
		return list("card" = list("kind" = "Passive", "name" = GameUISpacedName(k), "value" = "[M.passive_handler ? M.passive_handler.Get(k) : 0]", "text" = desc), "box" = box)
	var/obj/Items/it = rows[e]
	if(!istype(it))
		return null
	var/list/card = list("kind" = "Item", "name" = "[it.name]", "text" = length("[it.desc]") ? "[it.desc]" : "No description available.")
	var/ic = C.GameUICardIcon(it.icon, it.icon_state)
	if(ic)
		card["icon"] = ic
	return list("card" = card, "box" = box)
