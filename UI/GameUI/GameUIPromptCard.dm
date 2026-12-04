#define GAMEUI_CARD_CTL "mapwindow.cardoverlay"

/client/var/tmp
	card_made = 0
	card_loaded = 0
	card_ready = 0
	card_open = 0
	card_seq = 0
	list/card_pending

/client/proc/GameUICardControl()
	if(card_made)
		return 1
	winset(src, "cardoverlay", "parent=mapwindow;type=browser;pos=0,0;size=600x400;anchor1=-1,-1;anchor2=-1,-1;is-visible=false")
	if(!length(winget(src, GAMEUI_CARD_CTL, "type")))
		return 0
	card_made = 1
	return 1

/client/proc/GameUICard(list/spec, list/box)
	if(!spec || !box || box.len < 4)
		return
	if(!GameUICardControl())
		return
	card_seq++
	var/list/pk = spec.Copy()
	pk["seq"] = card_seq
	pk["box"] = box
	card_pending = pk
	card_open = 1
	if(!card_loaded)
		card_loaded = 1
		winset(src, GAMEUI_CARD_CTL, "inner-background-color=transparent")
		src << browse(GameUICardPageHTML(), "window=[GAMEUI_CARD_CTL]")
		return
	if(card_ready)
		GameUICardPush()

/client/proc/GameUICardPush()
	if(!card_pending)
		return
	var/list/pk = card_pending
	card_pending = null
	var/list/geo = GameUIWebGeo()
	pk["g"] = geo
	if(gameui_web_sets[GAMEUI_CARD_CTL] != geo["set"])
		GameUIWebPush(GAMEUI_CARD_CTL, geo["set"], list("popup", "scr_track", "scr_thumb"))
	src << output(list2params(list(url_encode(json_encode(pk)))), "[GAMEUI_CARD_CTL]:setCard")

/client/proc/GameUICardClose()
	if(!card_open)
		return
	card_open = 0
	card_pending = null
	src << output("", "[GAMEUI_CARD_CTL]:closeOut")
	var/seq = card_seq
	spawn(2)
		if(src && !card_open && card_seq == seq)
			winset(src, GAMEUI_CARD_CTL, "is-visible=false")

/client/proc/GameUICardTopic(list/href_list)
	switch(href_list["cardpage"])
		if("ready")
			card_ready = 1
			gameui_web_sets[GAMEUI_CARD_CTL] = null
			if(card_open)
				GameUICardPush()
		if("close")
			if(text2num(href_list["seq"]) == card_seq)
				GameUICardClose()

/client/Topic(href, list/href_list, hsrc)
	if(href_list && href_list["cardpage"])
		GameUICardTopic(href_list)
		return
	return ..()

/client/proc/GameUICardIcon(I, state)
	if(!I)
		return null
	var/icon/one = icon(I, state, SOUTH, 1)
	var/name = "gcard_[ckey("[I]")]_[ckey("[state]")].png"
	src << browse_rsc(one, name)
	return name

/datum/gameui_screen/proc/Info(client/C, datum/gameui_state/S)
	return null

/datum/gameui_screen/proc/InfoAt(client/C, datum/gameui_state/S, atom/movable/gameui_piece/P)
	return null

/datum/gameui_state/proc/PieceBox(atom/movable/gameui_piece/P)
	if(!P)
		return null
	return list(P.fx, P.fy, P.fx + P.fw, P.fy + P.fh)

/datum/gameui_state/proc/CardFor(list/r)
	if(!r || !C)
		return 0
	var/list/spec = r["card"]
	var/list/box = r["box"]
	if(!spec || !box)
		return 0
	C.GameUICard(spec, box)
	return 1

/client/proc/GameUICardKey(k)
	var/datum/gameui_state/S = gameui
	if(!S || !S.open)
		return 0
	k = lowertext(k)
	if(k == "escape" && card_open)
		GameUICardClose()
		return 1
	if(k == "i")
		var/list/r = S.screen.Info(src, S)
		if(r)
			S.CardFor(r)
		return 1
	return 0

/client/proc/GameUICardMouse(atom/movable/gameui_piece/P, params)
	var/datum/gameui_state/S = gameui
	if(!S || !S.open || !P)
		return 0
	if(params && findtext(params, "right=1"))
		return 1
	if(card_open)
		GameUICardClose()
	return 0

/client/proc/GameUICardRight(atom/movable/gameui_piece/P, params)
	var/datum/gameui_state/S = gameui
	if(!S || !S.open || !P)
		return
	S.card_params = params
	if(P.role != "hit")
		var/atom/movable/gameui_piece/H = S.HitAt(params)
		if(H)
			P = H
	var/list/r = S.screen.InfoAt(src, S, P)
	if(r)
		S.CardFor(r)

/datum/gameui_state/var/tmp/card_params

/datum/gameui_state/proc/HitAt(params, list/lids = null)
	if(!geo)
		return null
	var/list/pl = params2list(params)
	var/list/xy = splittext("[pl["screen-loc"]]", ",")
	if(xy.len < 2)
		return null
	var/list/sx = splittext(xy[1], ":")
	var/list/sy = splittext(xy[2], ":")
	if(sx.len > 2)
		sx.Cut(1, sx.len - 1)
	if(sy.len > 2)
		sy.Cut(1, sy.len - 1)
	var/x = (text2num(sx[1]) - 1) * world.icon_size + (sx.len > 1 ? text2num(sx[2]) - 1 : 0)
	var/y = (text2num(sy[1]) - 1) * world.icon_size + (sy.len > 1 ? text2num(sy[2]) - 1 : 0)
	var/fx = x - geo["vis_x"]
	var/fy = geo["vh"] - geo["vis_y"] - y
	for(var/atom/movable/gameui_piece/H in pieces)
		if(H.role == "hit" && H.shown == 1 && (!lids || (H.lid in lids)) && fx >= H.fx && fx < H.fx + H.fw && fy >= H.fy && fy < H.fy + H.fh)
			return H
	return null
