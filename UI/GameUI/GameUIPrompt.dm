#define GAMEUI_WEB_CHUNK 200000
#define GAMEUI_WEB_TOP_BAND 111
#define GAMEUI_WEB_GROUP_TOP 155
#define GAMEUI_WEB_GROUP_TALL 902

var/global/list/gameui_web_text = list()

/client/var/tmp/list/gameui_web_sets = list()

/proc/GameUIWebText(f)
	if(!f)
		return ""
	var/k = "[f]"
	. = gameui_web_text[k]
	if(isnull(.))
		. = file2text(f)
		gameui_web_text[k] = .

/proc/GameUIPyRound(x)
	var/f = round(x)
	var/d = x - f
	if(d > 0.5)
		return f + 1
	if(d < 0.5)
		return f
	return (f % 2 == 0) ? f : f + 1

/client/proc/GameUIWebPush(ctl, set_name, list/only = null)
	var/list/send = list()
	var/list/art = (set_name == "1440") ? GameUIWebArt1440() : GameUIWebArt1080()
	for(var/list/P in art)
		if(only && !(P[1] in only))
			continue
		if(length(GameUIWebText(P[2])))
			send += list(list(P[1], P[2]))
	for(var/list/F in GameUIWebFonts())
		if(length(GameUIWebText(F[2])))
			send += list(list("font_[F[1]]", F[2]))
	gameui_web_sets[ctl] = set_name
	src << output(list2params(list("[length(send)]")), "[ctl]:artStart")
	for(var/list/P in send)
		var/t = GameUIWebText(P[2])
		var/n = length(t)
		src << output(list2params(list(P[1])), "[ctl]:artBegin")
		for(var/j = 1, j <= n, j += GAMEUI_WEB_CHUNK)
			src << output(list2params(list(P[1], copytext(t, j, j + GAMEUI_WEB_CHUNK))), "[ctl]:artAdd")
		src << output(list2params(list(P[1])), "[ctl]:artEnd")
	src << output("", "[ctl]:artDone")

/client/proc/GameUIWebGeo()
	var/datum/gameui_state/S = GameUI()
	if(!S.geo)
		S.ReadGeometry()
	var/list/g = S.geo
	if(!g)
		return list("s" = 1, "set" = "1080", "rw" = 1920, "rh" = 1080, "W" = 1920, "H" = 1080, "FW" = 1920, "FH" = 1080, "dx" = 0, "dy" = 0, "px0" = 0, "py0" = 0, "t" = 1, "menu" = (S.open ? 1 : 0))
	var/W = g["W"]
	var/H = g["H"]
	var/s = GameUIScaleFor(W, H)
	var/set_name = (s == 1) ? "1080" : "1440"
	var/ss = (s == 1) ? 1 : 4 / 3
	var/rw = W
	var/rh = H
	if(s != 1)
		rw = GameUIRoundHalfEven(W / s)
		rh = GameUIRoundHalfEven(H / s)
	var/FW = (ss == 1) ? rw : GameUIRoundHalfEven(rw * ss)
	var/FH = (ss == 1) ? rh : GameUIRoundHalfEven(rh * ss)
	var/ey = rh - GAMEUI_DESIGN_H
	var/dy
	if(ey >= 0)
		dy = round(ey / 2)
	else
		var/above = GAMEUI_WEB_GROUP_TOP - GAMEUI_WEB_TOP_BAND
		var/below = GAMEUI_DESIGN_H - (GAMEUI_WEB_GROUP_TOP + GAMEUI_WEB_GROUP_TALL)
		dy = max(GAMEUI_WEB_TOP_BAND + 4 - GAMEUI_WEB_GROUP_TOP, min(GameUIPyRound(ey * above / (above + below)), rh - 3 - (GAMEUI_WEB_GROUP_TOP + GAMEUI_WEB_GROUP_TALL)))
	var/list/ctl = splittext(splittext("[g["control"]]", "@")[2], ",")
	var/list/csz = splittext(splittext("[g["control"]]", "@")[1], "x")
	var/zs = g["zoom"]
	var/ox = text2num(ctl[1]) + (text2num(csz[1]) - g["vw"] * zs) / 2
	var/oy = text2num(ctl[2]) + (text2num(csz[2]) - g["vh"] * zs) / 2
	return list("s" = s, "set" = set_name, "rw" = rw, "rh" = rh, "W" = W, "H" = H, "FW" = FW, "FH" = FH, "dx" = round((rw - GAMEUI_DESIGN_W) / 2), "dy" = dy, "px0" = round(max(0, ox) + 0.5), "py0" = round(max(0, oy) + 0.5), "t" = W / FW, "menu" = (S.open ? 1 : 0))

/client/proc/GameUIWebEnsure(ctl, list/geo)
	if(gameui_web_sets[ctl] != geo["set"])
		GameUIWebPush(ctl, geo["set"])

/client/proc/GameUIPromptPacket()
	var/list/geo = GameUIWebGeo()
	GameUIWebEnsure(PROMPT_CTL, geo)
	var/list/pk = list("mw" = getPref("npMsgW"), "mh" = getPref("npMsgH"), "recent" = getPref("npRecentColors"), "seq" = np_seq, "mode" = np_mode, "nul" = ((np_nullable || np_mode == "confirm") ? 1 : 0), "title" = np_title, "msg" = np_msg, "init" = np_initial, "g" = geo)
	if(np_mode == "confirm" && np_buttons)
		pk["btns"] = np_buttons
	return pk

/client/proc/GameUIPromptHide()
	src << output("", "[PROMPT_CTL]:closeOut")
	var/seq = np_seq
	spawn(3)
		if(src && !np_open && np_seq == seq)
			winset(src, PROMPT_CTL, "is-visible=false")

/datum/sheetwin/var/variant = ""

/proc/GameUISheetArt()
	return list("win", "winbar", "dbrule", "secrule", "row_idle", "row_on", "row_brk", "pointer", "scr_track", "scr_thumb", "pill", "btn_idle", "btn_on", "btn_focus", "hintband", "key_enter", "key_esc", "key_ctrl", "key_sq", "gmark")

/client/proc/GameUIWebEnsureSheet(ctl, list/geo)
	if(gameui_web_sets[ctl] != geo["set"])
		GameUIWebPush(ctl, geo["set"], GameUISheetArt())
	for(var/datum/sheetwin/O in sh_wins)
		if(O.open && O.ctl != ctl && O.variant == "kit")
			src << output("", "[O.ctl]:keysOff")
