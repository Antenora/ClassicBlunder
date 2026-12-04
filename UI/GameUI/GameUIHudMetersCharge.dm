/datum/gameui_state/hud/var/cb_on = 0
/datum/gameui_state/hud/var/cb_start = 0
/datum/gameui_state/hud/var/cb_period = 1
/datum/gameui_state/hud/var/cb_level = 0
/datum/gameui_state/hud/var/cb_mode
/datum/gameui_state/hud/var/cb_lo = -1
/datum/gameui_state/hud/var/cb_hi = -1
/datum/gameui_state/hud/var/cb_ox = 0
/datum/gameui_state/hud/var/cb_oy = 0
/datum/gameui_state/hud/var/cb_token = 0
/datum/gameui_state/hud/var/obj/Skills/cb_skill

/client/proc/GameUIHudCharge(obj/Skills/Z)
	if(gameui_hud && gameui_hud.started && gameui_hud.md)
		gameui_hud.ChargeShow(Z)

/client/proc/GameUIHudChargeUpdate(ratio)
	if(gameui_hud && gameui_hud.started && gameui_hud.md)
		gameui_hud.ChargeUpdate(ratio)

/client/proc/GameUIHudChargeHide(instant = 0)
	if(gameui_hud && gameui_hud.md)
		gameui_hud.ChargeHide(instant)

/client/proc/GameUIHudChargeBurst()
	if(gameui_hud && gameui_hud.started && gameui_hud.md)
		gameui_hud.ChargeBurst()

/datum/gameui_state/hud/proc/ChargePieces()
	return list("cb_frame", "cb_win", "cb_fill", "cb_over", "cb_burst", "cb_lvl")

/datum/gameui_state/hud/proc/ChargeBuild()
	MPiece("cb_frame", GAMEUI_METER_Z + 10, "art")
	MPiece("cb_win", GAMEUI_METER_Z + 11, "art")
	MPiece("cb_fill", GAMEUI_METER_Z + 12, "art")
	MPiece("cb_over", GAMEUI_METER_Z + 13, "art")
	MPiece("cb_burst", GAMEUI_METER_Z + 14, "art")
	MPiece("cb_lvl", GAMEUI_METER_TEXT_Z, "text")
	cb_on = 0

/datum/gameui_state/hud/proc/PlayerFeet()
	var/mob/M = C.mob
	var/atom/movable/E = C.eye
	if(!istype(E) || !E.loc)
		E = M
	var/vw = geo["vw"]
	var/vh = geo["vh"]
	var/ts = world.icon_size
	var/tw = vw / ts
	var/th = vh / ts
	var/ex = (round(tw / 2) + 0.5) * ts
	var/ey = (round(th / 2) + 0.5) * ts
	var/ux = (ex - ts / 2) + ((M.x - E.x) * ts + M.step_x - E.step_x) + ts / 2
	var/uy = (ey - ts / 2) + ((M.y - E.y) * ts + M.step_y - E.step_y)
	var/mag = (C.world_mag > 0) ? C.world_mag : 1
	var/X = vw / 2 + mag * (ux - vw / 2)
	var/Y = vh / 2 + mag * (uy - vh / 2)
	var/t = geo["t"]
	var/fx = (X - geo["vis_x"]) / t
	var/fy = (vh - geo["vis_y"] - Y) / t
	return list(fx / geo["ss"], fy / geo["ss"])

/datum/gameui_state/hud/proc/ChargeAnchor()
	var/list/f = PlayerFeet()
	var/list/CH = md["charge"][geo["set"]]
	var/list/at = md["charge_at"]
	var/bx = round(f[1] - CH["w"] / 2 + 0.5)
	var/by = round(f[2] + md["charge_gap"] + 0.5)
	cb_ox = bx - at[1]
	cb_oy = by - at[2]

/datum/gameui_state/hud/proc/ChargePlace()
	ChargeAnchor()
	MArt("cb_frame", "cb_frame", cb_ox, cb_oy, GAMEUI_METER_Z + 10)
	MGaugeArt("cb_win", "cb_over", "cbo", cb_ox, cb_oy, GAMEUI_METER_Z + 11)
	MGaugeArt("cb_fill", "cb_fill", "cb", cb_ox, cb_oy, GAMEUI_METER_Z + 12)
	MGaugeArt("cb_over", "cb_over", "cbo", cb_ox, cb_oy, GAMEUI_METER_Z + 13)

/datum/gameui_state/hud/proc/ChargePeriodOf(obj/Skills/Z)
	var/mob/M = C.mob
	if(Z.HeldBeam)
		var/sp = max(M.GetBeamChargeSpeedMult(), 0.1)
		return max(Z.ChargePeriod * 10, 1) / sp
	return max(Z.GetChargePeriodForLevel(M.CurrentChargeLevel) * 10, 1)

/datum/gameui_state/hud/proc/ChargeShow(obj/Skills/Z)
	if(!Z || !C || !C.mob)
		return
	var/mob/M = C.mob
	cb_skill = Z
	cb_on = 1
	cb_token++
	cb_level = M.CurrentChargeLevel
	cb_start = M.held_charge_start
	cb_period = ChargePeriodOf(Z)
	cb_mode = Z.InfiniteHold ? "full" : "fill"
	ChargePlace()
	var/list/Mo = md["motion"]
	var/tin = GameUINum(Mo["charge_in"], 2)
	for(var/n in list("cb_frame"))
		var/atom/movable/gameui_piece/hud/Q = P[n]
		animate(Q)
		Show(n, 1)
		Q.alpha = 0
		animate(Q, alpha = 255, time = tin)
	cb_lo = -1
	cb_hi = -1
	if(Z.SweetSpot > 0 && Z.ChargePeriod > 0 && !Z.HeldBeam)
		var/wt = max(1, round(Z.SweetSpotWindow * 10))
		cb_lo = clamp(Z.SweetSpot / Z.ChargePeriod, 0, 1)
		cb_hi = clamp((Z.SweetSpot * 10 + wt) / (Z.ChargePeriod * 10), 0, 1)
	ChargeWindow(tin)
	var/atom/movable/gameui_piece/hud/O = P["cb_over"]
	animate(O)
	Show("cb_over", 0)
	O.filters = null
	Show("cb_burst", 0)
	ChargeLevelText()
	if(cb_mode == "full")
		ChargeFillStatic(1, tin)
	else
		ChargeRun(tin)

/datum/gameui_state/hud/proc/ChargeWindow(tin)
	var/atom/movable/gameui_piece/hud/W = P["cb_win"]
	if(!W || !W.gauge_full)
		return
	animate(W)
	if(cb_lo < 0 || cb_level > 0)
		W.filters = null
		Show("cb_win", 0)
		return
	Window(W, MShift("cbo", cb_lo), MShift("cbo", cb_hi))
	W.alpha = 0
	animate(W, alpha = 255, time = tin)

/datum/gameui_state/hud/proc/ChargeLevelText()
	var/lvl = cb_level + 1
	if(!cb_skill || cb_skill.MaxChargeLevel <= 0 || lvl <= 1)
		MText("cb_lvl", null, 1, "#ffffff", "right", 0, 0, 0, null, "LT")
		return
	var/list/at = md["charge_at"]
	var/list/CH = md["charge"][geo["set"]]
	MText("cb_lvl", "[lvl]", MPx("lvl"), md["white"], "right", at[1] + cb_ox - 12 - 120, at[2] + cb_oy + CH["h"] / 2, 120, doc["ink_color"], "LT")

/datum/gameui_state/hud/proc/ChargeFillStatic(frac, tin = 0)
	var/atom/movable/gameui_piece/hud/F = P["cb_fill"]
	if(!F || !F.gauge_full)
		return
	F.token++
	animate(F)
	F.gauge_shift = -1
	FillTo(F, MShift("cb", frac), 0)
	if(tin)
		F.alpha = 0
		animate(F, alpha = 255, time = tin)

/datum/gameui_state/hud/proc/ChargeRun(tin = 0)
	var/atom/movable/gameui_piece/hud/F = P["cb_fill"]
	if(!F || !F.gauge_full)
		return
	var/now = world.time
	var/frac = clamp((now - cb_start) / cb_period, 0, 1)
	var/rem = max(0, cb_start + cb_period - now)
	F.token++
	animate(F)
	F.gauge_shift = MShift("cb", frac)
	F.icon = F.gauge_full
	var/from = (F.gauge_shift < 0) ? (F.fw + 2) : F.gauge_shift
	F.filters = filter(type = "alpha", icon = F.gauge_mask, x = -from)
	F.want = 1
	F.alpha = 255
	if(tin)
		F.alpha = 0
		animate(F, alpha = 255, time = tin)
	if(rem > 0)
		F.gauge_shift = 0
		FilterSweep(F, 0, rem, LINEAR_EASING)

/datum/gameui_state/hud/proc/ChargeUpdate(ratio)
	if(!cb_on || !C || !C.mob || !cb_skill)
		return
	var/mob/M = C.mob
	var/Z = cb_skill
	if(M.CurrentChargeLevel != cb_level)
		cb_level = M.CurrentChargeLevel
		cb_start = M.held_charge_start
		cb_period = ChargePeriodOf(Z)
		ChargeWindow(0)
		ChargeLevelText()
		ChargeRun()
		return
	if(cb_mode == "full")
		return
	var/obj/Skills/S = Z
	if(S.HeldBeam && ratio >= 1)
		if(cb_mode != "over")
			cb_mode = "over"
			var/atom/movable/gameui_piece/hud/O = P["cb_over"]
			if(O && O.gauge_full)
				O.gauge_shift = -1
				FillTo(O, 0, 0)
		return
	var/want_start = M.held_charge_start
	if(abs(want_start - cb_start) >= 1)
		cb_start = want_start
		ChargeRun()

/datum/gameui_state/hud/proc/ChargeBurst()
	if(!cb_on)
		return
	var/list/CH = md["charge"][geo["set"]]
	var/list/at = md["charge_at"]
	var/frac = clamp((world.time - cb_start) / cb_period, 0, 1)
	var/head = at[1] + cb_ox + CH["fill_dx"] + round(frac * CH["fill_w"]) - 10
	var/list/b = CH["burst"]
	var/list/bl = md["mlayers"]["cb_burst"]["art"][geo["set"]]
	var/list/v0 = bl[1]
	var/list/v = MAt("cb_burst", 0, 0)
	if(!v)
		return
	var/ref_left = head - b[1] / 2
	var/ref_top = at[2] + cb_oy + 12 - b[2] / 2
	var/list/l0 = md["charge_burst_at"]
	var/ox = round(ref_left - l0[1])
	var/oy = round(ref_top - l0[2])
	var/atom/movable/gameui_piece/hud/Q = MArt("cb_burst", "cb_burst", ox, oy, GAMEUI_METER_Z + 14)
	if(!Q.icon || !v0)
		return
	Show("cb_burst", 1)
	Q.alpha = 255

/datum/gameui_state/hud/proc/ChargeHide(instant = 0)
	if(!cb_on)
		return
	cb_on = 0
	cb_skill = null
	cb_token++
	var/tok = cb_token
	var/tout = instant ? 0 : GameUINum(md["motion"]["charge_out"], 3)
	for(var/n in ChargePieces())
		var/atom/movable/gameui_piece/hud/Q = P[n]
		if(!Q || !Q.want)
			continue
		if(tout > 0)
			animate(Q, alpha = 0, time = tout)
		else
			animate(Q)
			Q.alpha = 0
	spawn(round(tout, 1) + 1)
		if(cb_token == tok)
			for(var/n in ChargePieces())
				var/atom/movable/gameui_piece/hud/Q = P[n]
				if(!Q)
					continue
				if(Q.kind == "text")
					Txt(n, null, "bold", 1, "#ffffff", "left", 0, 0, 0, null)
				else
					animate(Q)
					Q.filters = null
					Show(n, 0)

/datum/gameui_state/hud/proc/ChargeRelayout()
	if(!cb_on || !cb_skill)
		return
	ChargeShow(cb_skill)

/datum/gameui_state/hud/proc/FilterSweep(atom/movable/gameui_piece/hud/Q, x_to, t, easing)
	var/tok = Q.token
	spawn(1)
		if(Q && Q.token == tok && Q.filters && length(Q.filters))
			animate(Q.filters[1], x = x_to, time = max(1, t - 1), easing = easing)
