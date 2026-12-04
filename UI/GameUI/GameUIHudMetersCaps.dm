/datum/gameui_state/hud/proc/CapsBuild()
	for(var/i = 0 to 12)
		MPiece("rc[i]", GAMEUI_METER_Z + 30, "art")
		MPiece("rc[i]_t", GAMEUI_METER_TEXT_Z + 1, "text")
	for(var/j = 0 to 3)
		MPiece("rb[j]", GAMEUI_METER_Z + 30, "art")
		MPiece("rb[j]_t", GAMEUI_METER_TEXT_Z + 1, "text")

/datum/gameui_state/hud/proc/CapKind(label, tone)
	var/list/CP = md["caps"]
	var/list/AR = list("Arrow Up" = "↑", "Arrow Down" = "↓", "Arrow Left" = "←", "Arrow Right" = "→")
	if(AR[label])
		return list("sq_[tone]", AR[label], "letter")
	if(label in CP["named"])
		return list("[lowertext(label)]_[tone]", null, "word")
	if(length(label) <= 3)
		return list(null, label, "letter")
	var/list/lv = CP["font"]
	var/need = TextW(label, lv["role"], CP["font"]["px"][geo["set"]], 0) / geo["ss"] + 18
	var/w = clamp(round(need + 0.5), CP["long_min"], CP["long_max"])
	return list("long[w]_[tone]", label, "word")

/datum/gameui_state/hud/proc/Recap(pname, cx, ytop, label, tone)
	var/atom/movable/gameui_piece/hud/Q = MPiece(pname, GAMEUI_METER_Z + 30, "art")
	var/tname = "[pname]_t"
	if(!length(label))
		Show(pname, 0)
		Q.maptext = null
		MText(tname, null, 1, "#ffffff", "center", 0, 0, 0, null, "CB")
		Q.sig = null
		return
	var/list/k = CapKind(label, tone)
	if(k[3] == "printed" || k[3] == "letter")
		Q.sig = "shared|[label]|[tone]|[cx]|[ytop]|[layout_key]"
		MText(tname, null, 1, "#ffffff", "center", 0, 0, 0, null, "CB")
		KeyCapApply(Q, k[2] ? k[2] : label, (tone == "bk") ? "dark" : "white", 0, cx + DX("CB"), ytop + DY("CB"), "center", RecapRow())
		Show(pname, 1)
		return
	Q.maptext = null
	var/list/CP = md["caps"]
	var/set_name = geo["set"]
	var/list/lo = CP["ref"][k[1]]
	var/list/hi = CP["art"][set_name][k[1]]
	if(!lo || !hi)
		Show(pname, 0)
		return
	var/ss = geo["ss"]
	var/left = GameUIRoundHalfEven(cx - lo[2] / 2)
	var/sig = "[k[1]]|[left]|[ytop]|[layout_key]"
	if(Q.sig != sig || snap)
		Q.sig = sig
		Q.icon = GameUIArt(hi[1])
		Q.art_key = hi[1]
		Q.fx = GameUIRoundHalfEven((left + DX("CB")) * ss)
		Q.fy = GameUIRoundHalfEven((ytop + DY("CB")) * ss)
		Q.fw = hi[2]
		Q.fh = hi[3]
		Q.icx = Q.fx + Q.fw / 2
		Q.icy = Q.fy + Q.fh / 2
		Place(Q)
	Show(pname, 1)
	if(!k[2])
		MText(tname, null, 1, "#ffffff", "center", 0, 0, 0, null, "CB")
		return
	var/role = CP["font"]["role"]
	var/px = CP["font"]["px"][set_name]
	var/room = (lo[2] - 12) * ss
	var/floor = CP["floor"][set_name]
	while(px > floor && TextW(k[2], role, px, 0) > room)
		px--
	var/cy = ytop + ((k[3] == "letter") ? CP["letter_cy"][set_name] : CP["word_cy"][set_name])
	MText(tname, k[2], px, CP["ink"][tone], "center", left, cy, lo[2], null, "CB", role)

/datum/gameui_state/hud/proc/RecapRow()
	var/list/out = list()
	var/list/SP = doc["slots"]
	for(var/i = 0 to 12)
		var/l = SlotKey(i)
		if(length(l) && l != SP["keys"][i + 1])
			out += l
	return out

/datum/gameui_state/hud/proc/RecapSlot(i, label)
	if(!md)
		return
	var/list/SP = doc["slots"]
	var/list/o = SlotOrigin(i)
	Recap("rc[i]", o[1] + SP["box"] / 2, o[2] + SP["box"] + md["caps"]["gap"], label, "bk")

/datum/gameui_state/hud/proc/RecapBelt(j, label, hold = 0)
	if(!md)
		return
	var/list/BS = doc["belt"]
	var/box = doc["slots"]["box"]
	Recap("rb[j]", BS["x"][j + 1] + box / 2, BS["y"] + box + md["caps"]["gap"], label, hold ? "w" : "bk")

/datum/gameui_state/hud/proc/HandPlace(datum/gameui_meter/G)
	var/mob/M = C.mob
	var/list/cards = M.VisionaryCards
	if(!cards || !cards.len)
		return
	var/list/HD = md["hand"]
	var/list/D = md["dock"]
	var/n = cards.len
	var/pitch = HD["pitch"]
	var/cw = HD["w"]
	var/ch = HD["h"]
	var/span = n * pitch - (pitch - cw)
	var/R = D["right"]
	var/x0 = min(R - 9 - round((D["plate_w"] - 9) / 2) - round(span / 2), R - span)
	var/plate_top = G.BaseTop() + G.oy
	var/top = plate_top - HD["gap"] - ch
	var/ss = geo["ss"]
	var/t = geo["t"]
	for(var/i = 1 to n)
		var/obj/QuincyCard/c = cards[i]
		var/fx = GameUIRoundHalfEven((x0 + (i - 1) * pitch + DX("RB")) * ss)
		var/fy = GameUIRoundHalfEven((top + DY("RB")) * ss)
		var/l = round(geo["vis_x"] + t * fx + 0.5)
		var/b = round(geo["vh"] - (geo["vis_y"] + t * fy) - ch + 0.5)
		c.screen_loc = "1:[l],1:[b]"
		if(C && !(c in C.screen))
			C.screen += c
