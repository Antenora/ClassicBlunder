/datum/gameui_state/hud/var/zan_cap = 0
/datum/gameui_state/hud/var/zan_last = -1

/client/proc/GameUIHudZanzoken(rate = 0)
	if(gameui_hud && gameui_hud.started && gameui_hud.md)
		gameui_hud.ZanSync(rate)

/datum/gameui_state/hud/proc/ZanBuild()
	var/n = md["zan_cap"]
	for(var/i = 0 to n - 1)
		MPiece("zz[i]_track", GAMEUI_METER_Z + 20, "art")
		MPiece("zz[i]_fill", GAMEUI_METER_Z + 21, "art")
	zan_cap = 0
	zan_last = -1

/datum/gameui_state/hud/proc/ZanHide(from = 0)
	var/n = md["zan_cap"]
	for(var/i = from to n - 1)
		var/atom/movable/gameui_piece/hud/F = P["zz[i]_fill"]
		if(F)
			F.token++
			animate(F)
			F.filters = null
		Show("zz[i]_track", 0)
		Show("zz[i]_fill", 0)
		V -= "zf:[i]"

/datum/gameui_state/hud/proc/ZanSync(rate = 0)
	if(!md || !C || !C.mob)
		return
	var/mob/M = C.mob
	var/cap = 0
	if(!(M.Secret == "Heavenly Restriction" && M.secretDatum && M.secretDatum:hasRestriction("Zanzoken")))
		cap = round(M.GetMaxMovementCharges())
	cap = clamp(cap, 0, md["zan_cap"])
	if(cap <= 0)
		if(zan_cap)
			ZanHide(0)
			zan_cap = 0
		return
	var/fresh = (cap != zan_cap) || snap
	if(fresh)
		if(cap < zan_cap)
			ZanHide(cap)
		zan_cap = cap
		for(var/i = 0 to cap - 1)
			MArt("zz[i]_track", "zz[i]_track", 0, 0, GAMEUI_METER_Z + 20)
			MGaugeArt("zz[i]_fill", "zz[i]_fill", "zz[i]", 0, 0, GAMEUI_METER_Z + 21)
			Show("zz[i]_track", 1)
			V -= "zf:[i]"
	var/ch = clamp(M.MovementCharges, 0, cap)
	var/whole = round(ch)
	var/part = ch - whole
	var/t = GameUINum(md["motion"]["fill"], 1.6)
	for(var/i = 0 to cap - 1)
		var/f = (i < whole) ? 1 : ((i == whole) ? part : 0)
		var/atom/movable/gameui_piece/hud/F = P["zz[i]_fill"]
		if(!F || !F.gauge_full)
			continue
		var/sh = MShift("zz[i]", f)
		var/key = "zf:[i]"
		var/list/old = V[key]
		if(!fresh && old && old[1] == sh && !(i == whole && rate > 0))
			continue
		if(i == whole && rate > 0 && f < 1)
			var/next = min(1, f + rate)
			var/nsh = MShift("zz[i]", next)
			V[key] = list(sh, nsh)
			F.token++
			F.want = 1
			F.alpha = 255
			F.icon = F.gauge_full
			F.gauge_shift = sh
			var/from = (sh < 0) ? (F.fw + 2) : sh
			F.filters = filter(type = "alpha", icon = F.gauge_mask, x = -from)
			FilterSweep(F, -((nsh < 0) ? (F.fw + 2) : nsh), 10, LINEAR_EASING)
			F.gauge_shift = nsh
			continue
		V[key] = list(sh, sh)
		var/was = old ? old[2] : null
		if(fresh || isnull(was))
			F.gauge_shift = sh
			FillTo(F, sh, 0)
		else
			F.gauge_shift = was
			MSweep(F, sh, (sh > was && was >= 0) || sh < 0 ? 1 : t)
	zan_last = ch
