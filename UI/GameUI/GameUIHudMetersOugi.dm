/datum/gameui_state/hud/var/ougi_mode
/datum/gameui_state/hud/var/ougi_pct = -1
/datum/gameui_state/hud/var/ougi_lock_end = 0
/datum/gameui_state/hud/var/ougi_throb = 0
/datum/gameui_state/hud/var/ougi_hover = 0

/client/proc/GameUIHudOugi()
	if(gameui_hud && gameui_hud.started && gameui_hud.md)
		gameui_hud.OugiSync()

/datum/gameui_state/hud/proc/OugiPieces()
	return list("ou_ph", "ou_frame", "ou_fill", "ou_bar", "ou_word", "ou_burst", "ou_pct", "ou_hit")

/datum/gameui_state/hud/proc/OugiBuild()
	MPiece("ou_ph", 0, "art")
	MPiece("ou_frame", GAMEUI_METER_Z, "art")
	MPiece("ou_fill", GAMEUI_METER_Z + 1, "art")
	MPiece("ou_bar", GAMEUI_METER_Z + 2, "art")
	MPiece("ou_word", GAMEUI_METER_Z + 3, "art")
	MPiece("ou_burst", GAMEUI_METER_Z + 4, "art")
	MPiece("ou_pct", GAMEUI_METER_TEXT_Z, "text")
	MPiece("ou_hit", GAMEUI_HUD_HIT_Z, "hit")
	ougi_mode = null
	ougi_pct = -1
	ougi_throb = 0

/datum/gameui_state/hud/proc/OugiPlace()
	MArt("ou_frame", "ou_frame", 0, 0, GAMEUI_METER_Z)
	MGaugeArt("ou_fill", "ou_fill", "ou", 0, 0, GAMEUI_METER_Z + 1)
	MArt("ou_bar", "ou_bar", 0, 0, GAMEUI_METER_Z + 2)
	MArt("ou_ph", "ou_bar", 0, 0, 0)
	MArt("ou_word", "ou_word", 0, 0, GAMEUI_METER_Z + 3)
	var/atom/movable/gameui_piece/hud/B = P["ou_bar"]
	if(B && B.icon)
		SetHit("ou_hit", list(B.fx, B.fy, B.fw, B.fh), "ougi", 0)

/datum/gameui_state/hud/proc/OugiHide()
	ougi_mode = null
	ougi_pct = -1
	OugiThrob(0)
	for(var/n in OugiPieces())
		var/atom/movable/gameui_piece/hud/Q = P[n]
		if(!Q)
			continue
		if(Q.kind == "text")
			Txt(n, null, "bold", 1, "#ffffff", "left", 0, 0, 0, null)
		else if(Q.kind == "hit")
			ShowHit(n, 0)
		else
			animate(Q)
			Show(n, 0)
	V -= "mf:ou_fill"
	V -= "sec:ou_pct"

/datum/gameui_state/hud/proc/OugiFillRest(atom/movable/gameui_piece/hud/F, p)
	if(p <= 0)
		F.filters = null
		F.icon = F.gauge_full
		F.alpha = 0
		F.want = 0
		return
	if(p >= 100)
		F.filters = null
		F.icon = F.gauge_full
		return
	var/list/ev = md["gauges"]["ou"]["even"][geo["set"]][F.art_key]
	var/k = ev ? ev["[p]"] : null
	if(k)
		F.filters = null
		F.icon = GameUIArt(k)

/datum/gameui_state/hud/proc/OugiSync(force = 0)
	if(!md || !C || !C.mob)
		return
	var/mob/M = C.mob
	var/obj/Skills/Ougi/O = M.OugiEquipped()
	if(!O || C.cutscene_active)
		if(ougi_mode)
			OugiHide()
		return
	var/fresh = !ougi_mode || snap || force
	if(fresh)
		OugiPlace()
	var/frac = M.OugiGaugeFrac()
	var/p = round(frac * 100)
	if(frac > 0 && p <= 0)
		p = 1
	if(frac < 1 && p >= 100)
		p = 99
	var/mode = "fill"
	if(M.tempTensionLock || M.HasTensionLock())
		mode = "locked"
	else if(frac >= 1)
		mode = "full"
	var/changed = (mode != ougi_mode)
	var/was = ougi_mode
	ougi_mode = mode
	Show("ou_word", 1)
	var/list/lv = md["live"]["ou_pct"]
	var/list/sv = lv["set"][geo["set"]]
	var/atom/movable/gameui_piece/hud/F = P["ou_fill"]
	switch(mode)
		if("locked")
			OugiThrob(0)
			Show("ou_bar", 0)
			Show("ou_frame", 1, 115)
			F.token++
			F.filters = null
			Show("ou_fill", 0)
			V -= "mf:ou_fill"
			ShowHit("ou_hit", 0)
			var/end = world.time + max(1, M.tempTensionLock) * 10
			if(!M.tempTensionLock)
				end = 0
			if(changed || fresh)
				if(was && was != "locked" && !snap)
					OugiBurst()
			if(end)
				if(changed || fresh || abs(end - ougi_lock_end) > 10)
					ougi_lock_end = end
					SecTo("ou_pct", end, sv["px"], md["pale"], "right", sv["w"], sv["cy"], 0, lv["stroke"], "CB")
			else
				V -= "sec:ou_pct"
				MText("ou_pct", null, 1, "#ffffff", "right", 0, 0, 0, null, "CB")
			ougi_pct = -1
		if("full")
			V -= "sec:ou_pct"
			Show("ou_frame", 0)
			Show("ou_fill", 0)
			Show("ou_bar", 1)
			MText("ou_pct", "100%", sv["px"], md["white"], "right", sv["w"], sv["cy"], 0, lv["stroke"], "CB")
			ShowHit("ou_hit", 1)
			ougi_pct = 100
			if(changed || fresh)
				OugiThrob(1)
		else
			OugiThrob(0)
			V -= "sec:ou_pct"
			Show("ou_bar", 0)
			Show("ou_frame", 1)
			ShowHit("ou_hit", 0)
			if(p != ougi_pct || fresh)
				var/old = ougi_pct
				ougi_pct = p
				if(F && F.gauge_full)
					if(p <= 0)
						F.token++
						F.filters = null
						F.alpha = 0
						F.want = 0
					else
						var/sh = MShift("ou", p / 100)
						var/t = (fresh || old < 0 || snap) ? 0 : GameUINum(md["motion"]["fill"], 1.6)
						F.token++
						var/tok = F.token
						F.want = 1
						F.alpha = 255
						if(t > 0)
							var/from = (F.gauge_shift < 0) ? (F.fw + 2) : F.gauge_shift
							F.icon = F.gauge_full
							F.filters = filter(type = "alpha", icon = F.gauge_mask, x = -from)
							FilterSweep(F, -sh, t, CUBIC_EASING | EASE_OUT)
							F.gauge_shift = sh
							var/pp = p
							spawn(round(t, 1) + 1)
								if(F && F.token == tok && started)
									OugiFillRest(F, pp)
						else
							F.gauge_shift = sh
							OugiFillRest(F, p)
				MText("ou_pct", "[p]%", sv["px"], md["white"], "right", sv["w"], sv["cy"], 0, lv["stroke"], "CB")
				if(!fresh && old >= 0 && abs(p - old) >= 5)
					MCountChain("ou_pct", old, p, "%", sv["px"], md["white"], "right")
	OugiUCap()

/datum/gameui_state/hud/proc/OugiUCap()
	var/white = (ougi_mode == "full")
	var/key = "ucap"
	if(V[key] == white && !snap)
		return
	V[key] = white
	var/list/SP = doc["slots"]
	var/label = SlotKey(12)
	var/custom = length(label) && label != SP["keys"][13]
	if(custom)
		return
	Show("h12_cap", length(label) && !white)
	Show("h12_capw", length(label) && white)

/datum/gameui_state/hud/proc/OugiWhiteU()
	return ougi_mode == "full"

/datum/gameui_state/hud/proc/OugiBurst()
	var/list/v = MAt("ou_frame")
	if(!v)
		return
	var/atom/movable/gameui_piece/hud/Q = MArt("ou_burst", "ou_burst", 0, 0, GAMEUI_METER_Z + 4)
	if(!Q.icon)
		return
	Q.token++
	Show("ou_burst", 1)
	Q.alpha = 255
	animate(Q, alpha = 0, time = 3, delay = 1, easing = QUAD_EASING | EASE_IN)

/datum/gameui_state/hud/proc/ThrobMatrix(m, c0, h)
	var/k = GameUINum(md["motion"]["slant"], 1.05)
	var/a = 1 + m * sqrt(1 + k * k) / c0
	var/fy = 1 + 2 * m / h
	var/b = k * (a - fy)
	return matrix(a, -b, 0, 0, fy, 0)

/datum/gameui_state/hud/proc/OugiThrob(on)
	var/atom/movable/gameui_piece/hud/B = P["ou_bar"]
	var/atom/movable/gameui_piece/hud/Ph = P["ou_ph"]
	if(!B || !Ph)
		return
	if(!on)
		if(ougi_throb)
			ougi_throb = 0
			animate(B)
			B.transform = null
			animate(Ph)
			Ph.transform = null
			Ph.alpha = 0
			Ph.want = 0
		return
	ougi_throb = 1
	var/ss = geo["ss"]
	var/list/OG = md["ougi"][geo["set"]]
	var/c0 = OG["c0"]
	var/h = OG["h"]
	var/list/Mo = md["motion"]
	var/period = GameUINum(Mo["throb"], 12)
	var/k = GameUINum(Mo["phantom_k"], 1.25)
	Ph.want = 1
	Ph.color = list(k, 0, 0, 0, k, 0, 0, 0, k)
	var/list/PH = Mo["phantom"]
	var/list/s1 = PH[1]
	animate(Ph, transform = ThrobMatrix(0, c0, h), alpha = 0, time = 0, loop = -1)
	animate(alpha = 0, time = s1[1])
	animate(transform = ThrobMatrix(s1[2] * ss, c0, h), alpha = round(s1[3] * 255), time = 0)
	var/used = s1[1]
	for(var/i = 2 to PH.len)
		var/list/st = PH[i]
		animate(transform = ThrobMatrix(st[2] * ss, c0, h), alpha = round(st[3] * 255), time = st[1], easing = LINEAR_EASING)
		used += st[1]
	if(period > used)
		animate(alpha = 0, time = period - used)
	B.transform = null
	var/list/SW = Mo["swell"]
	var/used2 = 0
	for(var/i = 1 to SW.len)
		var/list/st = SW[i]
		if(i == 1)
			animate(B, transform = ThrobMatrix(st[2] * ss, c0, h), time = st[1], loop = -1, easing = LINEAR_EASING)
		else
			animate(transform = ThrobMatrix(st[2] * ss, c0, h), time = st[1], easing = LINEAR_EASING)
		used2 += st[1]
	if(period > used2)
		animate(transform = null, time = period - used2)

/datum/gameui_state/hud/proc/OugiClick(right)
	if(right || ougi_mode != "full" || !C || !C.mob)
		return
	OugiPress(1)
	spawn(1)
		OugiPress(0)
	var/mob/M = C.mob
	spawn(0)
		if(M)
			M.UseOugi()

/datum/gameui_state/hud/proc/OugiPress(down)
	var/atom/movable/gameui_piece/hud/B = P["ou_bar"]
	if(!B)
		return
	var/list/Mo = md["motion"]
	if(down)
		OugiThrob(0)
		var/s = GameUINum(Mo["press"], 0.94)
		B.transform = matrix(s, 0, 0, 0, s, -GameUINum(Mo["press_dy"], 3) * geo["ss"])
		B.color = list(0.85, 0, 0, 0, 0.85, 0, 0, 0, 0.85)
	else
		animate(B, transform = null, color = null, time = GameUINum(Mo["press_back"], 1.2), easing = CUBIC_EASING | EASE_OUT)
		var/datum/gameui_state/hud/S = src
		spawn(GameUINum(Mo["press_back"], 1.2) + 1)
			if(S && S.started && S.ougi_mode == "full")
				S.OugiThrob(1)

/datum/gameui_state/hud/proc/OugiHover(on)
	var/atom/movable/gameui_piece/hud/B = P["ou_bar"]
	if(!B || ougi_mode != "full")
		return
	ougi_hover = on
	B.color = on ? list(1.1, 0, 0, 0, 1.1, 0, 0, 0, 1.1) : null

/datum/gameui_state/hud/Hover(atom/movable/gameui_piece/P)
	..()
	if(P && P.lid == "ougi")
		OugiHover(1)

/datum/gameui_state/hud/Left(atom/movable/gameui_piece/hud/Q)
	..()
	if(Q && Q.lid == "ougi")
		OugiHover(0)

/datum/gameui_state/hud/HudClick(atom/movable/gameui_piece/hud/Q, params)
	if(started && C && C.mob && Q.role == "hit" && Q.lid == "ougi")
		OugiClick(params && findtext(params, "right=1"))
		return
	..()
