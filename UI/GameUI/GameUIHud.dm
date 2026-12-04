#define GAMEUI_HUD_PLANE 99
#define GAMEUI_HUD_TEXT_Z 900
#define GAMEUI_HUD_HIT_Z 950
#define GAMEUI_HUD_CD_STEPS 50
#define GAMEUI_HUD_SEC_STEPS 12
#define GAMEUI_HUD_PAD 48

/datum/gameui_screen/hud
	id = "hud"

/atom/movable/gameui_hud_master
	plane = GAMEUI_HUD_PLANE
	appearance_flags = PLANE_MASTER
	screen_loc = "1,1"

/atom/movable/gameui_piece/hud
	plane = GAMEUI_HUD_PLANE
	var/tmp/nm
	var/tmp/want = 0
	var/tmp/sig
	var/tmp/base_x = 0
	var/tmp/base_y = 0
	var/tmp/pressed = 0
	var/tmp/parked = 0

/atom/movable/gameui_piece/hud/MouseDrop(atom/over_object, atom/src_location, atom/over_location, src_control, over_control, params)
	var/datum/gameui_state/hud/H = st
	if(istype(H))
		H.Dropped(src, over_object)

/atom/movable/gameui_piece/hud/MouseExited(location, control, params)
	var/datum/gameui_state/hud/H = st
	if(istype(H))
		H.Left(src)

/client/var/tmp/datum/gameui_state/hud/gameui_hud

/client/proc/GameUIHud()
	if(!gameui_hud)
		gameui_hud = new /datum/gameui_state/hud(src)
	return gameui_hud

/client/proc/GameUIHudStart()
	GameUIHud().Start()

/client/proc/GameUIHudStop()
	if(gameui_hud)
		gameui_hud.Stop()

/client/proc/GameUIHudViewChanged()
	if(gameui_hud && gameui_hud.started)
		gameui_hud.ReadGeometry()
		gameui_hud.Relayout()
	else if(gameui_hud && gameui_hud.Waiting())
		gameui_hud.Start()

/client/proc/GameUIHudSync()
	if(gameui_hud && gameui_hud.started)
		gameui_hud.SyncSoon()

/client/proc/GameUIHudMenu(on, list/times)
	if(gameui_hud)
		gameui_hud.Hide("menu", on, times)

/client/proc/GameUIHudCutscene(on)
	if(gameui_hud)
		gameui_hud.Hide("cut", on)

/client/proc/GameUIHudPrompt(on)
	if(gameui_hud && gameui_hud.started)
		gameui_hud.SyncMenuHint()

/client/MouseUp(object, location, control, params)
	if(gameui_hud && gameui_hud.started)
		gameui_hud.HudRelease()
	return ..()

/datum/gameui_state/hud
	var/started = 0
	var/list/P = list()
	var/list/V = list()
	var/list/hides = list()
	var/atom/movable/gameui_hud_master/hm
	var/layout_key
	var/snap = 1
	var/atom/movable/gameui_piece/hud/down_piece

/datum/gameui_state/hud/proc/Start()
	if(!C || !C.mob)
		return
	if(started)
		Stop()
	doc = GameUIDoc("hud")
	screen = GameUIScreen("hud")
	if(!doc)
		return
	if(!hm)
		hm = new
	if(!(hm in C.screen))
		C.screen += hm
	ReadGeometry()
	if(!Factor())
		return
	started = 1
	HudBuild()
	layout_key = null
	Relayout()
	ApplyHides(0)
	Log("hud start set=[geo["set"]] pieces=[P.len]")

/datum/gameui_state/hud/proc/Stop()
	started = 0
	for(var/name in P)
		var/atom/movable/gameui_piece/hud/Q = P[name]
		C.screen -= Q
		Q.st = null
	P = list()
	V = list()
	if(hm)
		C.screen -= hm
	layout_key = null

/datum/gameui_state/hud/proc/Piece(name, z, kind = "art")
	var/atom/movable/gameui_piece/hud/Q = P[name]
	if(!Q)
		Q = new
		Q.st = src
		Q.nm = name
		P[name] = Q
	Q.kind = kind
	Q.layer = 1 + z * 0.001
	Q.alpha = 0
	Q.want = 0
	Q.mouse_opacity = 0
	return Q

/datum/gameui_state/hud/proc/HudBuild()
	for(var/name in P)
		var/atom/movable/gameui_piece/hud/O = P[name]
		C.screen -= O
		O.st = null
	P = list()
	var/list/L = doc["layers"]
	for(var/name in doc["order"])
		var/list/lay = L[name]
		var/z = lay["z"]
		if(lay["marker"])
			if(findtext(name, "_icon"))
				var/base = copytext(name, 1, findtext(name, "_icon"))
				Piece("[base]_dim", z, "rt")
				Piece("[base]_ico", z + 0.4, "rt")
			else
				Piece(name, z, "rt")
			continue
		Piece(name, z, "art")
		if(findtext(name, "b") == 1 && findtext(name, "_holder"))
			Piece(replacetext(name, "_holder", "_itemdim"), z + 0.3, "rt")
			Piece(replacetext(name, "_holder", "_item"), z + 0.4, "rt")
	for(var/bind in doc["texts"])
		Piece("tx_[bind]", GAMEUI_HUD_TEXT_Z, "text")
	Piece("tx_name", GAMEUI_HUD_TEXT_Z, "text")
	for(var/i = 1 to 5)
		Piece("tx_cap[i]", GAMEUI_HUD_TEXT_Z, "text")
	for(var/i = 0 to 12)
		Piece("h[i]_cd", GAMEUI_HUD_TEXT_Z, "text")
		Piece("h[i]_chg", GAMEUI_HUD_TEXT_Z, "text")
		Piece("h[i]_key", GAMEUI_HUD_TEXT_Z, "text")
		Piece("h[i]_hit", GAMEUI_HUD_HIT_Z, "hit")
	for(var/j = 0 to 3)
		Piece("b[j]_cnt", GAMEUI_HUD_TEXT_Z, "text")
		Piece("b[j]_x", GAMEUI_HUD_TEXT_Z, "text")
		Piece("b[j]_key", GAMEUI_HUD_TEXT_Z, "text")
		Piece("b[j]_hit", GAMEUI_HUD_HIT_Z, "hit")
	var/list/S = doc["status"]
	for(var/k = 1 to S["cap"])
		Piece("st[k]", 600, "rt")
		Piece("st[k]_n", GAMEUI_HUD_TEXT_Z, "text")
	Piece("st_plus", GAMEUI_HUD_TEXT_Z, "text")
	for(var/k = 1 to 7)
		Piece("td[k]", 600, "rt")
		Piece("td[k]_n", GAMEUI_HUD_TEXT_Z, "text")
	for(var/k = 1 to 4)
		Piece("tr[k]", GAMEUI_HUD_TEXT_Z, "text")
	for(var/i = 0 to 2)
		Piece("a[i]_hit", GAMEUI_HUD_HIT_Z, "hit")
		Piece("tx_a[i]_name", GAMEUI_HUD_TEXT_Z, "text")
	Piece("menu_hit", GAMEUI_HUD_HIT_Z, "hit")
	Piece("admin_hit", GAMEUI_HUD_HIT_Z, "hit")
	for(var/name in P)
		var/atom/movable/gameui_piece/hud/Q = P[name]
		if(!(Q in C.screen))
			C.screen += Q

/datum/gameui_state/hud/proc/Relayout(force = 0)
	if(!started)
		return
	if(!Factor())
		return
	var/key = LayoutKey()
	if(!force && key == layout_key)
		return
	layout_key = key
	HudPlane()
	var/list/L = doc["layers"]
	for(var/name in L)
		var/list/lay = L[name]
		if(lay["marker"])
			continue
		PlaceLayer(name)
	PlaceHits()
	V = list()
	snap = 1
	SyncAll()
	snap = 0
	Log("hud layout [key]")

/datum/gameui_state/hud/proc/HudPlane()
	var/t = geo["t"]
	if(abs(t - 1) < 1e-6)
		hm.transform = null
	else
		hm.transform = matrix(t, 0, 0, 0, t, 0)

/datum/gameui_state/hud/proc/LayerAt(name)
	var/list/lay = doc["layers"][name]
	if(!lay)
		return null
	var/list/vl = lay["art"][geo["set"]]
	if(!vl || !vl.len)
		return null
	if(vl.len > 1 && !vl[VariantIndex(lay["a"])])
		return null
	if(vl.len == 1 && !vl[1])
		return null
	return Variant(vl, lay["a"])

/datum/gameui_state/hud/proc/PlaceLayer(name)
	var/atom/movable/gameui_piece/hud/Q = P[name]
	if(!Q)
		return
	var/list/v = LayerAt(name)
	if(!v)
		Q.icon = null
		Uncarry(Q)
		return
	Q.icon = GameUIArt(v[1])
	Q.art_key = v[1]
	var/list/sz = GameUIArtSize(v[1])
	Q.fx = v[2]
	Q.fy = v[3]
	Q.fw = sz[1]
	Q.fh = sz[2]
	Q.base_x = Q.fx
	Q.base_y = Q.fy
	Q.icx = Q.fx + Q.fw / 2
	Q.icy = Q.fy + Q.fh / 2
	var/g = GaugeOf(name)
	if(g)
		var/list/G = doc["gauges"][g]
		var/list/masks = G["masks"][geo["set"]]
		Q.gauge_full = Q.icon
		Q.gauge_mask = GameUIArt(masks[(masks.len == 1) ? 1 : VariantIndex(G["a"])])
	Place(Q)

/datum/gameui_state/hud/Place(atom/movable/gameui_piece/hud/Q)
	..()
	Q.parked = 0
	if(hides["cut"] && CutOver(Q))
		Q.screen_loc = null
		Q.parked = 1

/datum/gameui_state/hud/proc/CutOver(atom/movable/gameui_piece/hud/Q)
	if(!Q.icon)
		return 0
	var/list/vt = C.PanelViewTiles()
	return Q.fw > vt[1] * world.icon_size || Q.fh > vt[2] * world.icon_size

/datum/gameui_state/hud/proc/CutFit(on)
	for(var/name in P)
		var/atom/movable/gameui_piece/hud/Q = P[name]
		if(on)
			if(Q.screen_loc && CutOver(Q))
				Q.screen_loc = null
				Q.parked = 1
		else if(Q.parked)
			Place(Q)

/datum/gameui_state/hud/proc/GaugeOf(name)
	for(var/suf in list("_fill", "_ghost", "_dead", "_shield"))
		var/n = length(name) - length(suf)
		if(n > 0 && copytext(name, n + 1) == suf)
			return copytext(name, 1, n + 1)
	return null

/datum/gameui_state/hud/proc/HitRect(name)
	var/list/hl = doc["hits"][name]
	if(!hl)
		return null
	var/list/r = hl[geo["set"]]
	var/lay = doc["layers"][name]
	var/a = lay ? lay["a"] : "LT"
	if(r.len == 1)
		var/list/one = r[1]
		return list(one[1] + DX(a), one[2] + DY(a), one[3], one[4])
	var/list/q = r[VariantIndex(a)]
	var/Pd = geo["period"]
	var/dx = DX(a)
	var/dy = DY(a)
	return list(q[1] + geo["step"] * (dx - GameUIMod(dx, Pd)) / Pd, q[2] + geo["step"] * (dy - GameUIMod(dy, Pd)) / Pd, q[3], q[4])

/datum/gameui_state/hud/proc/SetHit(pname, list/r, lid, row)
	var/atom/movable/gameui_piece/hud/H = P[pname]
	if(!H || !r)
		return
	H.icon = GameUIBlankIcon(r[3], r[4])
	H.fx = r[1]
	H.fy = r[2]
	H.fw = r[3]
	H.fh = r[4]
	H.role = "hit"
	H.lid = lid
	H.row = row
	H.mo = 2
	Place(H)

/datum/gameui_state/hud/proc/PlaceHits()
	for(var/i = 0 to 12)
		SetHit("h[i]_hit", HitRect("h[i]_holder"), "slot", i)
	for(var/j = 0 to 3)
		SetHit("b[j]_hit", HitRect("b[j]_holder"), "belt", j)
	for(var/i = 0 to 2)
		SetHit("a[i]_hit", HitRect("a[i]_dia"), "ally", i)
	SetHit("menu_hit", HitRect("menu"), "menu", 0)
	SetHit("admin_hit", HitRect("admin"), "admin", 0)

/datum/gameui_state/hud/proc/Show(name, on, a = 255)
	var/atom/movable/gameui_piece/hud/Q = P[name]
	if(!Q)
		return
	if(on)
		if(Q.want == 1 && Q.rest_alpha == a)
			return
		Q.want = 1
		Q.rest_alpha = a
		Q.alpha = a
		if(Q.kind == "hit")
			Q.mouse_opacity = 2
	else
		if(!Q.want)
			return
		Q.want = 0
		animate(Q)
		Q.alpha = 0
		Q.mouse_opacity = 0

/datum/gameui_state/hud/proc/ShowHit(name, on)
	var/atom/movable/gameui_piece/hud/Q = P[name]
	if(!Q)
		return
	Q.want = on
	Q.alpha = 0
	Q.mouse_opacity = on ? 2 : 0

/datum/gameui_state/hud/proc/Hide(why, on, list/times)
	if(on)
		hides[why] = 1
	else
		hides -= why
	if(!started || !hm)
		return
	if(why == "cut")
		CutFit(on)
	ApplyHides(why == "menu" ? (on ? GameUINum(times ? times["t_in"] : null, 0.8) : GameUINum(times ? times["t_out"] : null, 1.6)) : 0)

/datum/gameui_state/hud/proc/ApplyHides(t)
	var/hidden = hides.len > 0
	hm.mouse_opacity = hidden ? 0 : 1
	if(t > 0)
		animate(hm, alpha = hidden ? 0 : 255, time = t)
	else
		animate(hm)
		hm.alpha = hidden ? 0 : 255

/datum/gameui_state/hud/proc/MapText(txt, role, px, color, align)
	var/fam = doc["fonts"][role]
	return "<span style=\"font-family:'[fam]'; font-size:[px * 0.75]pt; color:[color]; text-align:[align];\">[html_encode(txt)]</span>"

/datum/gameui_state/hud/proc/TextBox(atom/movable/gameui_piece/hud/Q, txt, role, px, align, x, cy, w, anchor)
	var/ss = geo["ss"]
	var/list/met = doc["metrics"]
	var/mh = round(px * met["box"] + 0.5) + 4
	var/xx = (x + DX(anchor)) * ss
	var/ww = w * ss
	var/cyy = (cy + DY(anchor)) * ss
	var/bottom = cyy + met["cap"] * px / 2 + met["desc"] * px
	var/tw = TextW(txt, role, px, 0)
	if(align == "left")
		ww = max(ww, tw + 24)
	else if(align == "right" && ww <= 0)
		ww = tw + 24
		xx -= ww
	else if(align == "center" && ww <= 0)
		ww = tw + 24
		xx -= ww / 2
	Q.fx = round(xx + 0.5)
	Q.fw = round(ww + 0.5)
	Q.fy = round(bottom + 0.5) - mh
	Q.fh = mh
	Q.icx = Q.fx + Q.fw / 2
	Q.icy = Q.fy + Q.fh / 2
	Q.maptext_width = Q.fw
	Q.maptext_height = mh

/datum/gameui_state/hud/proc/Txt(name, txt, role, px, color, align, x, cy, w, stroke, anchor = "LT")
	var/atom/movable/gameui_piece/hud/Q = P[name]
	if(!Q)
		return
	var/sig = "[txt]|[role]|[px]|[color]|[align]|[x]|[cy]|[w]|[stroke]|[anchor]"
	if(Q.sig == sig && !snap)
		return
	Q.sig = sig
	if(isnull(txt) || !length("[txt]"))
		animate(Q)
		Q.maptext = null
		Q.alpha = 0
		Q.want = 0
		return
	animate(Q)
	TextBox(Q, "[txt]", role, px, align, x, cy, w, anchor)
	Q.maptext = MapText("[txt]", role, px, color, align)
	Q.filters = stroke ? filter(type = "outline", size = doc["outline"][geo["set"]], color = stroke) : null
	Q.transform = null
	Q.alpha = 255
	Q.want = 1
	Place(Q)

/datum/gameui_state/hud/proc/TextSpec(name, bind, txt, color = null)
	var/list/T = doc["texts"][bind]
	var/list/s = T["set"][geo["set"]]
	Txt(name, txt, T["role"], s["px"], color ? color : T["color"], T["align"], s["x"], s["cy"], s["w"], T["stroke"], T["a"])

/datum/gameui_state/hud/proc/Fit(txt, role, px, room)
	var/ss = geo["ss"]
	if(TextW(txt, role, px, 0) <= room * ss)
		return txt
	while(length(txt) > 1 && TextW("[txt]...", role, px, 0) > room * ss)
		txt = copytext(txt, 1, length(txt))
	while(length(txt) && copytext(txt, length(txt)) == " ")
		txt = copytext(txt, 1, length(txt))
	return "[txt]..."

/datum/gameui_state/hud/proc/Shift(g, v)
	var/len = doc["gauges"][g]["len"][geo["set"]]
	if(v <= 0)
		return -1
	return GameUIRoundHalfEven((1 - min(1, v)) * len)

/datum/gameui_state/hud/proc/FillTo(atom/movable/gameui_piece/hud/Q, sh, t = 0, easing = null)
	if(!Q || !Q.gauge_full)
		return
	Q.token++
	var/tok = Q.token
	var/was = Q.gauge_shift
	Q.gauge_shift = sh
	Q.want = 1
	Q.alpha = 255
	if(t <= 0 || was == sh)
		GaugeRest(Q)
		return
	var/from = (was < 0) ? (Q.fw + 2) : was
	var/dest = (sh < 0) ? (Q.fw + 2) : sh
	Q.icon = Q.gauge_full
	Q.filters = filter(type = "alpha", icon = Q.gauge_mask, x = -from)
	animate(Q.filters[1], x = -dest, time = t, easing = easing ? easing : (CUBIC_EASING | EASE_OUT))
	spawn(round(t, 1) + 1)
		if(Q && Q.token == tok && started)
			GaugeRest(Q)

/datum/gameui_state/hud/proc/Window(atom/movable/gameui_piece/hud/Q, lo_sh, hi_sh)
	if(!Q || !Q.gauge_full)
		return
	Q.icon = Q.gauge_full
	if(hi_sh < 0 || (lo_sh >= 0 && hi_sh >= lo_sh))
		Q.filters = null
		Q.alpha = 0
		Q.want = 0
		return
	var/list/F = list(filter(type = "alpha", icon = Q.gauge_mask, x = -hi_sh))
	if(lo_sh >= 0)
		F += filter(type = "alpha", icon = Q.gauge_mask, x = -lo_sh, flags = MASK_INVERSE)
	Q.filters = F
	Q.alpha = 255
	Q.want = 1

/datum/gameui_state/hud/proc/Gauge(g, v, dead = 0, shield = 0, ghost = 1, flash = null)
	var/list/G = doc["gauges"][g]
	if(!G)
		return
	v = clamp(isnum(v) ? v : 0, 0, 1)
	dead = clamp(isnum(dead) ? dead : 0, 0, 0.9)
	shield = max(0, isnum(shield) ? shield : 0)
	var/live = 1 - dead
	var/f = min(v, live)
	var/sh = Shift(g, f)
	var/dsh = (dead > 0) ? Shift(g, live) : -1
	var/top = min(live, f + shield)
	var/tsh = (shield > 0 && top > f) ? Shift(g, top) : -1
	var/sig = "[sh]|[dsh]|[tsh]|[shield > 0]"
	var/key = "g:[g]"
	var/list/old = V[key]
	if(old && old[1] == sig && !snap)
		return
	var/osh = old ? old[2] : sh
	V[key] = list(sig, sh)
	var/atom/movable/gameui_piece/hud/F = P["[g]_fill"]
	var/atom/movable/gameui_piece/hud/Gh = P["[g]_ghost"]
	var/atom/movable/gameui_piece/hud/D = P["[g]_dead"]
	var/atom/movable/gameui_piece/hud/S = P["[g]_shield"]
	var/list/M = doc["motion"]
	if(D)
		if(dsh >= 0)
			D.icon = D.gauge_full
			D.filters = filter(type = "alpha", icon = D.gauge_mask, x = -dsh, flags = MASK_INVERSE)
			D.alpha = 255
			D.want = 1
		else
			D.filters = null
			D.alpha = 0
			D.want = 0
	if(S)
		Window(S, sh, tsh)
	if(G["rim"])
		Show("[g]_rim", G["shield"] && shield > 0)
	var/lower = (osh >= 0 && sh >= 0 && sh > osh) || (osh >= 0 && sh < 0)
	if(snap || !old)
		FillTo(F, sh)
		GhostOff(Gh)
		return
	if(lower)
		FillTo(F, sh)
		if(Gh && ghost)
			FillTo(Gh, osh)
			Gh.token++
			var/tok = Gh.token
			var/drain = GameUINum(M["ghost_drain"], 3)
			spawn(GameUINum(M["ghost_hold"], 4))
				if(Gh && Gh.token == tok && started)
					FillTo(Gh, sh, drain, QUAD_EASING | EASE_IN)
					var/tok2 = Gh.token
					spawn(round(drain, 1) + 2)
						if(Gh && Gh.token == tok2 && started)
							GhostOff(Gh)
		else
			GhostOff(Gh)
		if(flash)
			Flash(flash)
	else
		FillTo(F, sh, GameUINum(M["heal"], 1.6))
		GhostOff(Gh)

/datum/gameui_state/hud/proc/GhostOff(atom/movable/gameui_piece/hud/Gh)
	if(!Gh)
		return
	Gh.token++
	animate(Gh)
	Gh.filters = null
	Gh.alpha = 0
	Gh.want = 0
	Gh.gauge_shift = -1

/datum/gameui_state/hud/proc/Flash(name)
	var/atom/movable/gameui_piece/hud/Q = P[name]
	if(!Q || !Q.want)
		return
	var/amt = GameUINum(doc["motion"]["flash_amt"], 1.25)
	Q.color = list(amt, 0, 0, 0, amt, 0, 0, 0, amt)
	animate(Q, color = null, time = GameUINum(doc["motion"]["flash"], 1.2), easing = QUAD_EASING | EASE_OUT)

/datum/gameui_state/hud/proc/Pct(v)
	return "[round(clamp(v, 0, 1) * 100 + 0.5)]%"

/datum/gameui_state/hud/proc/Count(name, bind, oldv, newv, fmt = "%")
	var/atom/movable/gameui_piece/hud/Q = P[name]
	if(!Q)
		return
	TextSpec(name, bind, "[newv][fmt]")
	if(snap || isnull(oldv) || abs(newv - oldv) < 5)
		return
	var/list/T = doc["texts"][bind]
	var/list/s = T["set"][geo["set"]]
	var/t = GameUINum(doc["motion"]["count"], 1.6)
	Q.maptext = MapText("[oldv][fmt]", T["role"], s["px"], T["color"], T["align"])
	var/first = 1
	for(var/k = 1 to 4)
		var/f = 1 - 2 ** (-10 * k / 4)
		var/val = round(oldv + (newv - oldv) * ((k == 4) ? 1 : f) + 0.5)
		if(first)
			animate(Q, maptext = MapText("[val][fmt]", T["role"], s["px"], T["color"], T["align"]), time = t / 4)
			first = 0
		else
			animate(maptext = MapText("[val][fmt]", T["role"], s["px"], T["color"], T["align"]), time = t / 4)

/datum/gameui_state/hud/Hover(atom/movable/gameui_piece/P)

/datum/gameui_state/hud/proc/Left(atom/movable/gameui_piece/hud/Q)

/datum/gameui_state/hud/Down(atom/movable/gameui_piece/Q)
	if(!started || Q.role != "hit" || !C || !C.mob)
		return
	var/atom/movable/gameui_piece/hud/H = Q
	if(H.lid == "slot")
		SlotPress(H.row, 1)
		down_piece = H

/datum/gameui_state/hud/proc/HudRelease()
	if(down_piece)
		var/atom/movable/gameui_piece/hud/H = down_piece
		down_piece = null
		if(H.lid == "slot")
			SlotPress(H.row, 0)

/datum/gameui_state/hud/Clicked(atom/movable/gameui_piece/Q)

/atom/movable/gameui_piece/hud/Click(location, control, params)
	var/datum/gameui_state/hud/H = st
	if(istype(H))
		H.HudClick(src, params)

/datum/gameui_state/hud/proc/HudClick(atom/movable/gameui_piece/hud/Q, params)
	if(!started || !C || !C.mob || Q.role != "hit")
		return
	var/right = params && findtext(params, "right=1")
	switch(Q.lid)
		if("slot")
			SlotClick(Q.row, right)
		if("belt")
			BeltClick(Q.row, right)
		if("ally")
			AllyClick(Q.row, right)
		if("menu")
			if(!right)
				spawn(0)
					if(C)
						C.GameUIMenuKey()
		if("admin")
			if(!right)
				spawn(0)
					if(C)
						C.AdminPageToggle()

/datum/gameui_state/hud/proc/Dropped(atom/movable/gameui_piece/hud/Q, atom/over)
	if(!started || !C || !C.mob || Q.role != "hit")
		return
	if(Q.lid == "slot")
		SlotDropped(Q.row, over)
	else if(Q.lid == "belt")
		BeltDropped(Q.row, over)

/datum/gameui_state/hud/proc/SyncAll()
	if(!started || !C || !C.mob)
		return
	SyncCard()
	SyncStatus()
	SyncAllies()
	SyncTarget()
	SlotsTick()
	SyncBelt()
	SyncMenuHint()

/datum/gameui_state/hud/proc/SyncMenuHint()
	var/staff = C.mob.Admin || C.mob.Mapper
	Show("menu", !C.np_open)
	ShowHit("menu_hit", !C.np_open)
	Show("admin", staff)
	ShowHit("admin_hit", staff)

/datum/gameui_state/hud/proc/Waiting()
	return !started && hm && (hm in C.screen)

/datum/gameui_state/hud/var/sync_queued = 0

/datum/gameui_state/hud/proc/SyncSoon()
	if(sync_queued)
		return
	sync_queued = 1
	spawn(0)
		sync_queued = 0
		SyncAll()

/datum/gameui_state/hud/proc/Unchanged(key, fp)
	if(!snap && V[key] == fp)
		return 1
	V[key] = fp
	return 0

/datum/gameui_state/hud/proc/LayoutKey()
	return "[geo_key]|[geo["set"]]"

/datum/gameui_state/hud/ScaleNow(W, H)
	var/s = ..()
	var/top = doc["size"]
	return isnum(top) ? min(s, top) : s

/datum/gameui_state/hud/SetFor(s)
	var/list/sets = doc["sets"]
	var/best
	var/best_sc = 0
	for(var/k in sets)
		var/sc = sets[k]["scale"]
		if(abs(sc - s) < 1e-4)
			return k
		if(!best || sc > best_sc)
			best = k
			best_sc = sc
	return best

/datum/gameui_state/hud/proc/Settled()
	if(!started || !hm || !geo || !C || !(hm in C.screen))
		return 0
	return layout_key == LayoutKey()

/proc/GameUIHudSettled(client/C)
	if(!C || !C.mob || !C.gameui_hud)
		return 0
	return C.gameui_hud.Settled()
