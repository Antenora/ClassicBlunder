#define GAMEUI_METER_Z 700
#define GAMEUI_METER_TEXT_Z 905

/datum/gameui_screen/hudmeters
	id = "hudmeters"

var/global/gameui_meters_merged = 0

/obj/gameui_kept_holder
	plane = FLOAT_PLANE
	layer = FLOAT_LAYER
	appearance_flags = PIXEL_SCALE | KEEP_TOGETHER
	mouse_opacity = 0

/datum/gameui_meter
	var/id
	var/name_key
	var/order = 50
	var/kind = "plate"
	var/datum/gameui_state/hud/H
	var/top = 0
	var/oy = 0
	var/live = 0
	var/placed
	var/list/last_box
	var/list/last
	var/obj/gameui_kept_holder/holder

/datum/gameui_meter/proc/Look(mob/M)
	return null

/datum/gameui_meter/proc/Box()
	var/list/D = H.md["dock"]
	if(kind == "plate")
		return list(D["plate_h"], D["plate_ti"], D["plate_bi"])
	var/list/k = D["kept"][H.geo["set"]][name_key]
	return list(k["h"], k["ti"], k["bi"])

/datum/gameui_meter/proc/BaseTop()
	var/list/b = Box()
	return H.md["dock"]["base"] - (b[1] - Extra())

/datum/gameui_state/hud/var/list/md
/datum/gameui_state/hud/var/list/meters = list()
/datum/gameui_state/hud/var/list/dock = list()
/datum/gameui_state/hud/var/dock_base = 0
/datum/gameui_state/hud/var/dock_extra = 0

/client/proc/GameUIHudMeters()
	if(gameui_hud && gameui_hud.started && gameui_hud.md)
		gameui_hud.SyncMeters()

/client/proc/GameUIHudMeter(id)
	if(gameui_hud && gameui_hud.started && gameui_hud.md)
		gameui_hud.SyncMeter(id)

/datum/gameui_state/hud/proc/SyncMeter(id)
	var/datum/gameui_meter/G = meters[id]
	if(!G || !C || !C.mob)
		SyncMeters()
		return
	var/list/r = G.Look(C.mob)
	if(!r || !G.live || !(id in dock))
		if(r || G.live)
			SyncMeters()
		return
	var/list/b = G.Box()
	var/list/lb = G.last_box
	if(lb && (lb[1] != b[1] || lb[2] != b[2] || lb[3] != b[3]))
		SyncMeters()
		return
	MeterDraw(G, r, 0)

/datum/gameui_state/hud/proc/MetersStart()
	md = GameUIDoc("hudmeters")
	if(!md)
		return
	MetersMerge()
	if(!meters.len)
		for(var/T in typesof(/datum/gameui_meter) - /datum/gameui_meter)
			var/datum/gameui_meter/G = new T
			if(!G.id || G.kind == "none")
				continue
			G.H = src
			meters[G.id] = G
	dock = list()
	dock_base = md["dock"]["base"]
	dock_extra = 0
	for(var/id in meters)
		var/datum/gameui_meter/G = meters[id]
		G.live = 0
		G.last = null
	MetersBuild()

/datum/gameui_state/hud/proc/MetersMerge()
	if(gameui_meters_merged)
		return
	gameui_meters_merged = 1
	var/list/G = doc["gauges"]
	for(var/g in md["gauges"])
		G[g] = md["gauges"][g]
	var/list/CU = doc["cuts"]
	for(var/k in md["cuts"])
		CU[k] = md["cuts"][k]
	var/list/A = doc["adv"]
	for(var/s in md["adv"])
		var/list/AS = A[s]
		if(!AS)
			continue
		for(var/role in md["adv"][s])
			var/list/dst = AS[role]
			if(!dst)
				dst = list()
				AS[role] = dst
			for(var/px in md["adv"][s][role])
				dst[px] = md["adv"][s][role][px]

/datum/gameui_state/hud/proc/MetersBuild()
	OugiBuild()
	ChargeBuild()
	ZanBuild()
	CapsBuild()
	for(var/name in P)
		var/atom/movable/gameui_piece/hud/Q = P[name]
		if(!(Q in C.screen))
			C.screen += Q

/datum/gameui_state/hud/proc/MPiece(name, z, kind = "art")
	var/atom/movable/gameui_piece/hud/Q = P[name]
	if(Q)
		return Q
	Q = Piece(name, z, kind)
	if(started && C && !(Q in C.screen))
		C.screen += Q
	return Q

/datum/gameui_state/hud/proc/MAt(name, ox = 0, oy = 0)
	var/list/lay = md["mlayers"][name]
	if(!lay)
		return null
	var/list/vl = lay["art"][geo["set"]]
	if(!vl || !vl.len)
		return null
	var/a = lay["a"]
	var/Pd = geo["period"]
	var/Qs = geo["step"]
	var/dx = DX(a) + ox
	var/dy = DY(a) + oy
	var/list/v
	if(vl.len == 1)
		v = vl[1]
		if(!v)
			return null
		var/list/one = list(v[1], v[2] + Scaled(dx), v[3] + Scaled(dy))
		if(v.len >= 5)
			one += list(v[4], v[5])
		return one
	var/kx = GameUIMod(dx, Pd)
	var/ky = GameUIMod(dy, Pd)
	v = vl[ky * Pd + kx + 1]
	if(!v)
		return null
	var/list/out = list(v[1], v[2] + Qs * (dx - kx) / Pd, v[3] + Qs * (dy - ky) / Pd)
	if(v.len >= 5)
		out += list(v[4], v[5])
	return out

/datum/gameui_state/hud/proc/MIndex(name, ox = 0, oy = 0)
	var/list/lay = md["mlayers"][name]
	var/a = lay ? lay["a"] : "LT"
	var/Pd = geo["period"]
	return GameUIMod(DY(a) + oy, Pd) * Pd + GameUIMod(DX(a) + ox, Pd) + 1

/datum/gameui_state/hud/proc/MArt(pname, lname, ox = 0, oy = 0, z = GAMEUI_METER_Z)
	var/atom/movable/gameui_piece/hud/Q = MPiece(pname, z)
	var/list/v = MAt(lname, ox, oy)
	if(!v)
		Q.icon = null
		Uncarry(Q)
		return Q
	if(Q.art_key != v[1])
		Q.icon = GameUIArt(v[1])
		Q.art_key = v[1]
	var/list/sz = GameUIArtSize(v[1])
	Q.fx = v[2]
	Q.fy = v[3]
	Q.fw = sz[1]
	Q.fh = sz[2]
	Q.icx = Q.fx + Q.fw / 2
	Q.icy = Q.fy + Q.fh / 2
	Place(Q)
	return Q

/datum/gameui_state/hud/proc/MGaugeArt(pname, lname, g, ox = 0, oy = 0, z = GAMEUI_METER_Z)
	var/atom/movable/gameui_piece/hud/Q = MArt(pname, lname, ox, oy, z)
	if(!Q.icon)
		return Q
	var/list/G = md["gauges"][g]
	var/list/masks = G["masks"][geo["set"]]
	Q.gauge_full = Q.icon
	Q.gauge_mask = GameUIArt(masks[(masks.len == 1) ? 1 : MIndex(lname, ox, oy)])
	return Q

/datum/gameui_state/hud/proc/MShift(g, v)
	var/len = md["gauges"][g]["len"][geo["set"]]
	if(v <= 0)
		return -1
	return GameUIRoundHalfEven((1 - min(1, v)) * len)

/datum/gameui_state/hud/proc/MFill(atom/movable/gameui_piece/hud/Q, g, v, t = 0, a = 255)
	if(!Q || !Q.gauge_full)
		return
	var/sh = MShift(g, v)
	var/key = "mf:[Q.nm]"
	var/old = V[key]
	if(!snap && !isnull(old) && old == sh && Q.want && Q.alpha == a)
		return
	V[key] = sh
	MSweep(Q, sh, (isnull(old) || snap) ? 0 : t)
	Q.alpha = a
	Q.rest_alpha = a

/datum/gameui_state/hud/proc/MSweep(atom/movable/gameui_piece/hud/Q, sh, t, easing = CUBIC_EASING | EASE_OUT)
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
	FilterSweep(Q, -dest, t, easing)
	spawn(round(t, 1) + 2)
		if(Q && Q.token == tok && started)
			GaugeRest(Q)

/datum/gameui_state/hud/proc/MFillTimed(atom/movable/gameui_piece/hud/F, list/r, a)
	var/end = r["ready_at"] ? r["ready_at"] : r["drain"]
	var/target = r["ready_at"] ? 1 : 0
	var/key = "mft:[F.nm]"
	var/sig = "[end]|[a]|[F.art_key]"
	if(!snap && V[key] == sig)
		return
	V[key] = sig
	V -= "mf:[F.nm]"
	var/sh = MShift("mp", r["f"])
	F.token++
	F.gauge_shift = sh
	FillTo(F, sh, 0)
	F.alpha = a
	F.rest_alpha = a
	var/rem = end - world.time
	if(rem > 0)
		var/dest = MShift("mp", target)
		var/from = (sh < 0) ? (F.fw + 2) : sh
		F.icon = F.gauge_full
		F.filters = filter(type = "alpha", icon = F.gauge_mask, x = -from)
		F.gauge_shift = dest
		FilterSweep(F, -((dest < 0) ? (F.fw + 2) : dest), rem, LINEAR_EASING)
		F.alpha = a

/datum/gameui_state/hud/proc/MPx(k)
	return md["dock"]["px"][geo["set"]][k]

/datum/gameui_state/hud/proc/MText(name, txt, px, color, align, x, cy, w, stroke, anchor, role = "bold")
	MPiece(name, GAMEUI_METER_TEXT_Z, "text")
	Txt(name, txt, role, px, color, align, x, cy, w, stroke, anchor)

/datum/gameui_state/hud/proc/MeterPieces(datum/gameui_meter/G)
	var/id = G.id
	. = list("m_[id]_frame", "m_[id]_track", "m_[id]_fill", "m_[id]_name", "m_[id]_v", "m_[id]_s", "m_[id]_x", "m_[id]_art")

/datum/gameui_state/hud/proc/SyncMeters()
	if(!md || !C || !C.mob)
		return
	var/mob/M = C.mob
	var/list/want = list()
	var/list/reads = list()
	for(var/id in meters)
		var/datum/gameui_meter/G = meters[id]
		var/list/r = G.Look(M)
		if(G.kind == "none")
			continue
		if(r)
			reads[id] = r
			var/placed = 0
			for(var/i = 1 to want.len)
				var/datum/gameui_meter/O = meters[want[i]]
				if(G.order < O.order)
					want.Insert(i, id)
					placed = 1
					break
			if(!placed)
				want += id
	SyncAmmo(M)
	var/base = DockBase()
	var/list/joins = list()
	var/list/leaves = list()
	for(var/id in want)
		if(!(id in dock))
			joins += id
	for(var/id in dock)
		if(!(id in want))
			leaves += id
	var/moved_base = (base != dock_base)
	var/list/old_oy = list()
	for(var/id in dock)
		var/datum/gameui_meter/G = meters[id]
		old_oy[id] = G.oy
	dock_base = base
	var/list/tops = DockTops(want, base)
	var/fresh_layout = snap
	for(var/id in leaves)
		var/datum/gameui_meter/G = meters[id]
		MeterLeave(G, !snap)
	var/slide_delay = (leaves.len && !snap) ? GameUINum(md["motion"]["pop_out"], 1) : 0
	var/any_slide = 0
	for(var/id in want)
		var/datum/gameui_meter/G = meters[id]
		var/list/r = reads[id]
		G.top = tops[id]
		G.oy = GameUIRoundHalfEven(G.top + G.Extra() - G.BaseTop())
		var/joining = (id in joins)
		MeterDraw(G, r, joining || fresh_layout)
		if(!joining && !fresh_layout && !isnull(old_oy[id]) && old_oy[id] != G.oy)
			MeterSlide(G, old_oy[id], slide_delay)
			any_slide = 1
		G.live = 1
	for(var/id in joins)
		var/datum/gameui_meter/G = meters[id]
		if(!snap)
			MeterPop(G, 1, (any_slide || moved_base) ? GameUINum(md["motion"]["pop_in_at"], 1.2) : 0)
	dock = want

/datum/gameui_state/hud/proc/DockTops(list/ids, base)
	var/list/out = list()
	var/vgap = md["dock"]["vgap"]
	var/y = base
	var/vis_top = null
	for(var/id in ids)
		var/datum/gameui_meter/G = meters[id]
		var/list/b = G.Box()
		if(!isnull(vis_top))
			y = vis_top - vgap + b[3]
		var/top = y - b[1]
		out[id] = top
		vis_top = top + b[2]
	return out

/datum/gameui_state/hud/proc/MeterDraw(datum/gameui_meter/G, list/r, fresh)
	if(fresh)
		for(var/n in MeterPieces(G))
			var/atom/movable/gameui_piece/hud/Q = P[n]
			if(Q)
				Q.sig = null
				V -= "mf:[n]"
	if(G.kind == "plate")
		PlateDraw(G, r)
		if(G.id == "visionary")
			HandPlace(G)
	else
		KeptDraw(G, r)
	G.last = r
	G.last_box = G.Box()

/datum/gameui_state/hud/proc/PlateDraw(datum/gameui_meter/G, list/r)
	var/id = G.id
	var/oy = G.oy
	var/dim = r["dim"] ? 1 : 0
	var/fa = r["fa"] ? r["fa"] : (dim ? 115 : 255)
	var/pk = "[oy]|[layout_key]"
	if(G.placed != pk)
		G.placed = pk
		MArt("m_[id]_frame", "mp_frame", 0, oy, GAMEUI_METER_Z)
		MArt("m_[id]_track", "mp_track", 0, oy, GAMEUI_METER_Z + 1)
		MGaugeArt("m_[id]_fill", "mp_fill", "mp", 0, oy, GAMEUI_METER_Z + 2)
		MArt("m_[id]_name", "mn_[G.name_key]", 0, oy, GAMEUI_METER_Z + 3)
		V -= "mf:m_[id]_fill"
	Show("m_[id]_frame", 1, dim ? 115 : 255)
	Show("m_[id]_track", 1, dim ? 115 : 255)
	Show("m_[id]_name", 1)
	var/atom/movable/gameui_piece/hud/F = P["m_[id]_fill"]
	if(F && F.gauge_full)
		if(r["ready_at"] || r["drain"])
			MFillTimed(F, r, fa)
		else
			V -= "mft:[F.nm]"
			MFill(F, "mp", r["f"], GameUINum(md["motion"]["fill"], 1.6), fa)
	var/list/D = md["dock"]
	var/two = length(r["s"]) || r["s_end"]
	var/top = G.BaseTop() + oy
	var/right = D["value_right"]
	MValue(G, r, MPx("v"), right, top + (two ? D["cy2"] : D["cy1"]), 0, null)
	MSecond(G, r, MPx("s"), right, top + D["cys"], 0, null)

/datum/gameui_state/hud/proc/MValue(datum/gameui_meter/G, list/r, px, x, cy, w, stroke)
	var/id = G.id
	var/vcolor = r["vc"] ? r["vc"] : md["white"]
	if(r["v_end"])
		SecTo("m_[id]_v", r["v_end"], px, vcolor, "right", x, cy, w, stroke, "RB")
		return
	V -= "sec:m_[id]_v"
	MText("m_[id]_v", r["v"], px, vcolor, "right", x, cy, w, stroke, "RB")
	if(isnum(r["n"]))
		var/okey = "mn:[id]"
		var/oldn = V[okey]
		V[okey] = r["n"]
		if(!snap && isnum(oldn) && abs(r["n"] - oldn) >= 5)
			MCountChain("m_[id]_v", oldn, r["n"], r["fmt"] ? r["fmt"] : "", px, vcolor, "right")

/datum/gameui_state/hud/proc/MSecond(datum/gameui_meter/G, list/r, px, x, cy, w, stroke, color = null)
	var/id = G.id
	var/sc = r["sc"] ? r["sc"] : (color ? color : md["pale"])
	if(r["s_end"])
		SecTo("m_[id]_s", r["s_end"], px, sc, "right", x, cy, w, stroke, "RB")
		return
	V -= "sec:m_[id]_s"
	MText("m_[id]_s", r["s"], px, sc, "right", x, cy, w, stroke, "RB")

/datum/gameui_state/hud/proc/MCountChain(name, oldv, newv, fmt, px, color, align)
	var/atom/movable/gameui_piece/hud/Q = P[name]
	if(!Q)
		return
	var/t = GameUINum(md["motion"]["count"], 1.6)
	Q.maptext = MapText("[oldv][fmt]", "bold", px, color, align)
	for(var/k = 1 to 4)
		var/f = 1 - 2 ** (-10 * k / 4)
		var/val = round(oldv + (newv - oldv) * ((k == 4) ? 1 : f) + 0.5)
		if(k == 1)
			animate(Q, maptext = MapText("[val][fmt]", "bold", px, color, align), time = t / 4, flags = ANIMATION_PARALLEL)
		else
			animate(maptext = MapText("[val][fmt]", "bold", px, color, align), time = t / 4)

/datum/gameui_state/hud/proc/SecTo(name, end, px, color, align, x, cy, w, stroke, anchor)
	var/atom/movable/gameui_piece/hud/Q = MPiece(name, GAMEUI_METER_TEXT_Z, "text")
	var/key = "sec:[name]"
	var/list/old = V[key]
	var/now = world.time
	var/where = "[x]|[cy]|[color]|[px]"
	if(!snap && old && abs(old[1] - end) < 5 && old[2] > now + 20 && old[3] == where)
		return
	var/rem = end - now
	if(rem <= 0)
		V -= key
		MText(name, "0 s", px, color, align, x, cy, w, stroke, anchor)
		return
	var/secs = -round(-rem / 10)
	Q.sig = null
	MText(name, "[secs] s", px, color, align, x, cy, w, stroke, anchor)
	var/first = rem - (secs - 1) * 10
	var/steps = min(secs - 1, GAMEUI_HUD_SEC_STEPS)
	var/t = first
	for(var/i = 1 to steps)
		var/txt = MapText("[secs - i] s", "bold", px, color, align)
		if(i == 1)
			animate(Q, maptext = txt, time = first, flags = ANIMATION_PARALLEL)
		else
			animate(maptext = txt, time = 10)
			t += 10
	Q.sig = null
	V[key] = list(end, now + t, where)

/datum/gameui_state/hud/proc/MeterHideAll(datum/gameui_meter/G)
	for(var/n in MeterPieces(G))
		var/atom/movable/gameui_piece/hud/Q = P[n]
		if(!Q)
			continue
		animate(Q)
		Q.transform = null
		Q.pixel_y = 0
		if(Q.kind == "text")
			Txt(n, null, "bold", 1, "#ffffff", "left", 0, 0, 0, null)
		else
			Show(n, 0)
		Q.sig = null
		V -= "mf:[n]"
		V -= "sec:[n]"
	V -= "mn:[G.id]"
	G.placed = null
	if(G.holder)
		G.holder.vis_contents.Cut()

/datum/gameui_state/hud/proc/MeterLeave(datum/gameui_meter/G, motion)
	G.live = 0
	if(!motion)
		MeterHideAll(G)
		return
	MeterPop(G, 0, 0)
	var/datum/gameui_meter/K = G
	var/t = GameUINum(md["motion"]["pop_out"], 1)
	spawn(round(t, 1) + 1)
		if(K && !K.live && started)
			MeterHideAll(K)

/datum/gameui_state/hud/proc/MeterGroup(datum/gameui_meter/G)
	var/list/out = list()
	for(var/n in MeterPieces(G))
		var/atom/movable/gameui_piece/hud/Q = P[n]
		if(Q && Q.want)
			out += Q
	return out

/datum/gameui_state/hud/proc/MeterPop(datum/gameui_meter/G, on, delay)
	var/list/group = MeterGroup(G)
	if(!group.len)
		return
	var/x0 = 1e9
	var/y0 = 1e9
	var/x1 = -1e9
	var/y1 = -1e9
	for(var/atom/movable/gameui_piece/hud/Q in group)
		x0 = min(x0, Q.fx)
		y0 = min(y0, Q.fy)
		x1 = max(x1, Q.fx + Q.fw)
		y1 = max(y1, Q.fy + Q.fh)
	var/gx = (x0 + x1) / 2
	var/gy = (y0 + y1) / 2
	var/s = GameUINum(md["motion"]["pop_from"], 0.96)
	for(var/atom/movable/gameui_piece/hud/Q in group)
		var/matrix/m = matrix(s, 0, (1 - s) * (gx - Q.icx), 0, s, (1 - s) * (Q.icy - gy))
		var/a = Q.rest_alpha ? Q.rest_alpha : 255
		if(on)
			Q.transform = m
			Q.alpha = 0
			animate(Q, transform = null, alpha = a, time = GameUINum(md["motion"]["pop_in"], 1.3), easing = CUBIC_EASING | EASE_OUT, delay = delay, flags = ANIMATION_PARALLEL)
		else
			animate(Q, transform = m, alpha = 0, time = GameUINum(md["motion"]["pop_out"], 1), easing = QUAD_EASING | EASE_IN, flags = ANIMATION_PARALLEL)

/datum/gameui_state/hud/proc/MeterSlide(datum/gameui_meter/G, old_oy, delay)
	var/d = Scaled(G.oy - old_oy)
	if(!d)
		return
	for(var/atom/movable/gameui_piece/hud/Q in MeterGroup(G))
		Q.pixel_y = d
		animate(Q, pixel_y = 0, time = GameUINum(md["motion"]["slide"], 1.6), easing = CUBIC_EASING | EASE_OUT, delay = delay, flags = ANIMATION_PARALLEL)

/datum/gameui_state/hud/proc/SyncMetersAll()
	if(!md || !C || !C.mob)
		return
	SyncMeters()
	OugiSync()
	ZanSync()
	if(snap)
		ChargeRelayout()

/datum/gameui_state/hud/Start()
	..()
	if(!started)
		return
	MetersStart()
	if(!md)
		return
	snap = 1
	SyncMetersAll()
	snap = 0

/datum/gameui_state/hud/Stop()
	..()
	dock = list()
	ammo_read = null
	ougi_mode = null
	ougi_pct = -1
	ougi_throb = 0
	cb_on = 0
	cb_skill = null
	zan_cap = 0
	if(ammo_meter)
		ammo_meter.live = 0
		ammo_meter.placed = null
	for(var/id in meters)
		var/datum/gameui_meter/G = meters[id]
		G.live = 0
		G.placed = null
		if(G.holder)
			G.holder.vis_contents.Cut()

/datum/gameui_state/hud/SyncAll()
	..()
	SyncMetersAll()
