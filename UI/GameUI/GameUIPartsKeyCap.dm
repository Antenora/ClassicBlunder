var/global/list/gameui_keycaps

/proc/GameUIKeyCaps()
	if(!gameui_keycaps)
		gameui_keycaps = json_decode(GameUIKeyCapsDoc())
	return gameui_keycaps

/proc/GameUIKeyCapTable(set_name)
	var/list/K = GameUIKeyCaps()
	return K["sets"][set_name]

/proc/GameUIKeyCapPrinted(set_name, label, tone)
	if(length(label) != 1)
		return null
	var/list/T = GameUIKeyCapTable(set_name)
	return T["printed"][tone][uppertext(label)]

/datum/gameui_state/proc/KeyCapPx(label, tone, list/rowkeys)
	var/list/T = GameUIKeyCapTable(geo["set"])
	var/list/M = T["metrics"][tone]
	var/px = M["px"]
	if(length(label) < 2)
		return px
	var/list/cands = list(label)
	for(var/k in rowkeys)
		if(length(k) > 1 && !(k in cands))
			cands += k
	var/best = px
	for(var/c in cands)
		var/p = px
		while(p > M["floor"] && TextW(c, "reg", p, 0) > M["room"])
			p--
		best = min(best, p)
	return best

/datum/gameui_state/proc/KeyCapApply(atom/movable/gameui_piece/P, label, tone, dim, x_ref, y_ref, align, list/rowkeys)
	if(!label)
		P.icon = null
		P.maptext = null
		return 0
	var/list/T = GameUIKeyCapTable(geo["set"])
	var/list/M = T["metrics"][tone]
	var/art = GameUIKeyCapPrinted(geo["set"], label, tone)
	var/printed = !isnull(art)
	if(printed)
		if(dim)
			art = T["printed_dim"][tone][uppertext(label)]
	else
		art = dim ? T["dim"][tone] : T["blank"][tone]
	var/rw = M["ref_w"]
	var/left = x_ref
	if(align == "center")
		left = x_ref - round(rw / 2)
	else if(align == "right")
		left = x_ref - rw
	var/top = y_ref + round((38 - M["ref_h"]) / 2)
	ScrArtAt(P, art, RefFinal(left), RefFinal(top))
	if(printed)
		P.maptext = null
		return 1
	var/px = KeyCapPx(label, tone, rowkeys)
	var/ink = dim ? M["dim_ink_band"] : M["ink"]
	var/list/cols = M["cols"]
	var/mid = (cols[1] + cols[2]) / 2
	var/mw = M["w"] + 48
	var/mh = round(px * 1.6 + 0.5) + 4
	P.maptext_width = mw
	P.maptext_height = mh
	P.maptext_x = round(mid - mw / 2 + 0.5)
	P.maptext_y = round(M["h"] - (M["row"] + 0.653 * px) + 0.5)
	var/fam = doc["fonts"]["reg"]
	P.maptext = "<span style=\"font-family:'[fam]'; font-size:[px * 0.75]pt; color:[ink]; text-align:center;\">[html_encode(label)]</span>"
	return 1
