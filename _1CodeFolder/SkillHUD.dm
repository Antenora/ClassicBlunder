#define SHUD_LAYER (FLY_LAYER+2)
#define SHUD_FONT_STYLE "font-family:'monogram'; font-size:12pt"
/atom/movable/shud
	plane = HUD_PLANE //off plane 0 so the farblur world capture can't eat or ghost the HUD
	layer = SHUD_LAYER
	mouse_opacity = 0
	Click()
		return // don't let HUD clicks fall through to combat handlers
	DblClick()
		return

/proc/SkillCDRemaining(obj/Skills/S)
	if(!S || S.cooldown_remaining <= 0) return 0
	if(!S.cooldown_start || !S.cooldown_start_wt) return S.cooldown_remaining
	return max(0, S.cooldown_remaining - (world.time - S.cooldown_start_wt))

/proc/SkillNextChargeETA(obj/Skills/S)
	if(!S || !S.recharge_ends || !S.recharge_ends.len) return 0
	var/best = 0
	for(var/t in S.recharge_ends)
		if(!best || t < best)
			best = t
	return max(0, best - world.time)

/atom/movable/shud/slottext
	mouse_opacity = 0
	New()
		..()
		filters = filter(type="outline", size=1, color="#000000")

/atom/movable/shud/orbpart
	mouse_opacity = 0

client
	var/tmp
		list/shud_parts
		obj/hotbar_ticker/hotbar_ticker

client/proc/InitBeltHUD()
	return

client/proc/PositionBeltHUD()
	return

client/proc/ResetBeltHUD()
	return

client/proc/RefreshBeltHUD()
	return

client/proc/InitAmmoHUD()
	return

client/proc/PositionAmmoHUD()
	return

client/proc/ResetAmmoHUD()
	return

client/proc/RefreshAmmoHUD()
	return

client/proc/PositionSkillHUD()
	PositionBeltHUD()
	PositionAmmoHUD()

client/proc/InitSkillHUD()
	ClearSkillHUD()
	if(!mob) return
	shud_parts = list()
	for(var/atom/movable/o in shud_parts)
		screen += o
	InitCharacterCard()
	mob.TomeScrubStale()
	mob.DisableSlottableSkillVerbs()
	GameUIHudStart()
	RefreshHotbar()
	InitBeltHUD()
	InitAmmoHUD()
	hotbar_ticker = new
	hotbar_ticker.owner = src
	if(global_loop)
		global_loop.Add(hotbar_ticker)
	else
		spawn()
			var/obj/hotbar_ticker/t = hotbar_ticker
			while(t && src && t == src.hotbar_ticker && !global_loop)
				sleep(10)
			if(t && src && t == src.hotbar_ticker && global_loop)
				global_loop.Add(t)

client/proc/ClearSkillHUD()
	ResetBeltHUD()
	ResetAmmoHUD()
	if(hotbar_ticker)
		if(global_loop) global_loop.Remove(hotbar_ticker)
		del hotbar_ticker
		hotbar_ticker = null
	GameUIHudStop()
	ResetMenuHUD()
	ResetInventoryHUD()
	ResetCharacterCard()
	CloseCharacterMenu()
	ResetSkillMenuHUD()
	ResetTechHUD()
	ResetAcquireHUD()
	ResetLifeSkillsHUD()
	ResetArcaneHUD()
	ResetStationHUD()
	ResetLogHUD()
	ResetAhHUD()
	CloseOppMenu()
	if(shud_parts)
		while(shud_parts.len)
			var/atom/movable/o = shud_parts[shud_parts.len]
			shud_parts.len--
			screen -= o
			del o
		shud_parts = null

mob/proc/UpdateResourceOrbs()
	if(client) client.GameUIHudSync()

client/proc/OrbAnimTime(oldval, newval)
	var/delta = abs(newval - oldval)
	if(!delta) return 0
	return min(16, 8 + delta / 12)

client/proc/RefreshHotbar()
	if(!mob) return
	mob.initShortcuts()
	ApplyKeybinds()
	RefreshBeltHUD()
	GameUIHudSlots()

// a slot glows blue while its skill is in an active state
mob/proc/SkillGlowActive(obj/Skills/S)
	if(!S) return FALSE
	if(S.IsSpell && SpellPrimed(S)) return "#ffd86b"
	if(S == held_skill) return TRUE                                // held skill currently charging
	if(("Charging" in S.vars) && S.vars["Charging"]) return TRUE   // beam mid-charge
	if(istype(S, /obj/Skills/Buffs))
		var/obj/Skills/Buffs/b = S
		if(b.TimerLimit && BuffOn(b)) return TRUE                  // timed buff active
	return FALSE

// matches the slot's cooldown veil: is this skill currently on cooldown / mid-use?
mob/proc/SkillOnCooldown(obj/Skills/S)
	if(!S) return FALSE
	if(S.Cooldown == -1) return (S.Using || S.cooldown_remaining > 0)
	return (S.Using || S.cooldown_remaining > 0) && SkillCDRemaining(S) > 0

client/proc/FlashSkillUse(obj/Skills/S, num, was_on_cd, used)
	if(!mob || !S) return
	var/failed
	if(was_on_cd)
		failed = TRUE
	else if(S.HeldSkill)
		failed = (mob.held_skill != S)
	else
		failed = !(used || S.cooldown_remaining > 0 || S.Using || mob.SkillGlowActive(S))
	GameUIHudSlotUsed(num, failed)

client/proc/RefreshHotbarCharges()
	GameUIHudSlots()

client/proc/RefreshHotbarCooldowns()
	GameUIHudSlots()
	return FALSE

/obj/hotbar_ticker
	var/client/owner
	Update()
		if(!owner || !owner.mob)
			global_loop.Remove(src)
			del src
			return
		owner.RefreshAmmoHUD()
