/datum/gameui_state/hud/var/datum/gameui_meter/ammo_meter
/datum/gameui_state/hud/var/list/ammo_read
/datum/gameui_state/hud/var/ammo_right = 0

/datum/gameui_state/hud/proc/KeptK()
	return max(1, round(2 * geo["ss"] + 0.5))

/datum/gameui_state/hud/proc/KeptHolder(datum/gameui_meter/G)
	if(!G.holder)
		G.holder = new /obj/gameui_kept_holder()
	return G.holder

/datum/gameui_state/hud/proc/KeptAttach(datum/gameui_meter/G, atom/movable/gameui_piece/hud/Q, list/r, k)
	var/obj/gameui_kept_holder/K = KeptHolder(G)
	var/w1 = r["w1"]
	var/h1 = r["h1"]
	var/key = "[w1]x[h1]|[k]"
	if(K.name != key)
		K.name = key
		K.icon = GameUIBlankIcon(w1, h1)
		K.transform = matrix(k, 0, (k - 1) * w1 / 2, 0, k, (k - 1) * h1 / 2)
	var/list/objs = r["objs"]
	var/list/now = list()
	for(var/atom/movable/O in objs)
		now += O
		KeptFloat(O)
		O.screen_loc = null
		if(C && (O in C.screen))
			C.screen -= O
		var/px = GameUINum(r["ox1"], 0)
		var/py = GameUINum(r["oy1"], 0)
		if(O.pixel_x != px)
			O.pixel_x = px
		if(O.pixel_y != py)
			O.pixel_y = py
	var/same = (K.vis_contents.len == now.len)
	if(same)
		for(var/i = 1 to now.len)
			if(K.vis_contents[i] != now[i])
				same = 0
				break
	if(!same)
		K.vis_contents.Cut()
		for(var/atom/movable/O in now)
			K.vis_contents += O
	if(!(K in Q.vis_contents))
		Q.vis_contents += K

/datum/gameui_state/hud/proc/KeptFloat(atom/movable/O, depth = 0)
	if(O.plane != FLOAT_PLANE)
		O.plane = FLOAT_PLANE
	if(depth < 3)
		for(var/atom/movable/K in O.vis_contents)
			KeptFloat(K, depth + 1)

/datum/gameui_state/hud/proc/KeptArt(datum/gameui_meter/G, list/r, right, top, bottom, cy)
	var/k = KeptK()
	var/ss = geo["ss"]
	var/aw = r["w1"] * k
	var/ah = r["h1"] * k
	var/atom/movable/gameui_piece/hud/Q = MPiece("m_[G.id]_art", GAMEUI_METER_Z + 1, "rt")
	var/a = (G.id == "ammo") ? "CB" : "RB"
	var/left = GameUIRoundHalfEven((right + DX(a)) * ss) - aw
	var/ftop
	if(!isnull(bottom))
		ftop = GameUIRoundHalfEven((bottom + DY(a)) * ss) - ah
	else
		ftop = GameUIRoundHalfEven((cy + DY(a)) * ss - ah / 2)
	var/sig = "[left],[ftop],[aw]x[ah]"
	if(Q.sig != sig || snap)
		Q.sig = sig
		Q.icon = GameUIBlankIcon(aw, ah)
		Q.fx = left
		Q.fy = ftop
		Q.fw = aw
		Q.fh = ah
		Q.icx = left + aw / 2
		Q.icy = ftop + ah / 2
		Place(Q)
	KeptAttach(G, Q, r, k)
	Show("m_[G.id]_art", 1)

/datum/gameui_state/hud/proc/KeptMeta(datum/gameui_meter/G, list/r)
	var/key = r["mkey"] ? r["mkey"] : G.name_key
	return md["dock"]["kept"][geo["set"]][key]

/datum/gameui_state/hud/proc/KeptDraw(datum/gameui_meter/G, list/r)
	var/key = r["mkey"] ? r["mkey"] : G.name_key
	var/list/km = KeptMeta(G, r)
	var/list/D = md["dock"]
	var/R = D["right"]
	var/top = G.BaseTop() + G.oy
	var/k = KeptK()
	var/wref = r["w1"] * k / geo["ss"]
	var/sx = GameUIRoundHalfEven(km["w"] - wref)
	if(G.kind == "emblem")
		KeptArt(G, r, R, top, null, top + km["h"] / 2)
	else
		KeptArt(G, r, R, top, top + 26 + -round(-km["ah"]), null)
	var/nk = "[key]|[sx]|[G.oy]|[layout_key]"
	if(G.placed != nk)
		G.placed = nk
		MArt("m_[G.id]_name", "kn_[key]", sx, G.oy, GAMEUI_METER_Z + 3)
	Show("m_[G.id]_name", 1)
	var/list/lv = md["live"]["kv_[key]"]
	if(lv)
		var/list/sv = lv["set"][geo["set"]]
		var/vx = sv["w"] + sx
		MValue(G, r, sv["px"], vx, sv["cy"] + G.oy, 0, lv["stroke"])
	var/list/ls = md["live"]["ks_[key]"]
	if(ls)
		var/list/ss2 = ls["set"][geo["set"]]
		MSecond(G, r, ss2["px"], ss2["w"] + sx, ss2["cy"] + G.oy, 0, ls["stroke"], md["white"])
	else
		MText("m_[G.id]_s", null, 1, "#ffffff", "right", 0, 0, 0, null, "RB")
	if(G.id == "heat")
		HeatEnergy(G, r, key, top)

/datum/gameui_state/hud/proc/HeatEnergy(datum/gameui_meter/G, list/r, key, top)
	if(isnull(r["x"]) || key != "heat")
		MText("m_[G.id]_x", null, 1, "#ffffff", "center", 0, 0, 0, null, "RB")
		return
	var/list/he = md["dock"]["heat_energy"][geo["set"]]
	var/list/km = md["dock"]["kept"][geo["set"]]["heat"]
	var/x = md["dock"]["right"] - km["w"] + he["dx"]
	MText("m_[G.id]_x", "[r["x"]]", MPx("en"), r["xc"], "center", x, top + he["dy"], he["w"], null, "RB")

/datum/gameui_state/hud/proc/DockBase()
	var/list/D = md["dock"]
	if(!ammo_read)
		return D["base"]
	var/ss = geo["ss"]
	var/ar = (ammo_right + DX("CB")) * ss
	var/cl = (D["right"] - D["plate_w"] + DX("RB")) * ss
	if(ar + D["vgap"] * ss > cl)
		return D["lift"]
	return D["base"]

/datum/gameui_state/hud/proc/SyncAmmo(mob/M)
	if(!ammo_meter)
		ammo_meter = new /datum/gameui_meter/ammo
		ammo_meter.H = src
	var/datum/gameui_meter/G = ammo_meter
	var/list/r = G.Look(M)
	if(!r)
		if(ammo_read)
			ammo_read = null
			G.live = 0
			MeterLeave(G, !snap)
		return
	var/fresh = !ammo_read || snap
	ammo_read = r
	var/list/AMt = md["ammo"][geo["set"]]
	var/ss = geo["ss"]
	var/kf = (geo["set"] == "1080") ? r["k"] : max(1, round(r["k"] * ss + 0.5))
	var/w = r["w1"] * kf / ss
	var/cx = md["ammo_cx"]
	var/bottom = md["ammo_bottom"]
	var/left = cx - w / 2
	ammo_right = left + w
	var/list/lv = md["live"]["av_ammo"]
	var/list/sv = lv["set"][geo["set"]]
	var/px = sv["px"]
	var/vtxt = "[r["loaded"]] / [r["mag"]]"
	var/vw = TextW(vtxt, "bold", px, 0) / ss
	var/nw = md["ammo_name_w"][geo["set"]]
	var/x0
	var/vright
	var/inline = (nw + vw + 24 <= w)
	if(inline)
		x0 = left
		vright = left + w - 2
	else
		var/line = nw + 18 + vw
		x0 = cx - line / 2
		vright = x0 + line
		ammo_right = max(ammo_right, vright)
	if(fresh)
		for(var/n in MeterPieces(G))
			var/atom/movable/gameui_piece/hud/Q = P[n]
			if(Q)
				Q.sig = null
	G.live = 1
	AmmoArt(G, r, kf, left + w, bottom)
	var/nx = GameUIRoundHalfEven((inline ? left + 2 : x0) - (AMt["left"] + 2))
	if(G.placed != "[nx]|[layout_key]")
		G.placed = "[nx]|[layout_key]"
		MArt("m_ammo_name", "an_ammo", nx, 0, GAMEUI_METER_Z + 3)
	Show("m_ammo_name", 1)
	var/vc = (r["loaded"] <= 0) ? md["amber"] : md["white"]
	if(inline)
		MText("m_ammo_v", vtxt, px, vc, "right", vright, sv["cy"], 0, lv["stroke"], "CB")
	else
		MText("m_ammo_v", vtxt, px, vc, "left", x0 + nw + 18, sv["cy"], 0, lv["stroke"], "CB")
	if(fresh && !snap)
		MeterPop(G, 1, 0)

/datum/gameui_state/hud/proc/AmmoArt(datum/gameui_meter/G, list/r, kf, right, bottom)
	var/ss = geo["ss"]
	var/aw = r["w1"] * kf
	var/ah = r["h1"] * kf
	var/atom/movable/gameui_piece/hud/Q = MPiece("m_ammo_art", GAMEUI_METER_Z + 1, "rt")
	var/left = GameUIRoundHalfEven((right + DX("CB")) * ss) - aw
	var/ftop = GameUIRoundHalfEven((bottom + DY("CB")) * ss) - ah
	var/sig = "[left],[ftop],[aw]x[ah]"
	if(Q.sig != sig || snap)
		Q.sig = sig
		Q.icon = GameUIBlankIcon(aw, ah)
		Q.fx = left
		Q.fy = ftop
		Q.fw = aw
		Q.fh = ah
		Q.icx = left + aw / 2
		Q.icy = ftop + ah / 2
		Place(Q)
	KeptAttach(G, Q, r, kf)
	Show("m_ammo_art", 1)
