/proc/GameUIOneDecimal(v)
	var/t = round(abs(v) * 10 + 0.5)
	return "[v < 0 ? "-" : ""][round(t / 10)].[t % 10]"

/datum/gameui_meter/proc/Extra()
	return 0

/datum/gameui_meter/proc/Frac(a, b)
	if(!b)
		return 0
	return clamp(a / b, 0, 1)

/datum/gameui_meter/proc/Ready(next, period)
	var/list/r = list()
	var/rem = max(0, next - world.time)
	if(rem > 0)
		r["s_end"] = next
		r["ready_at"] = next
		r["period"] = period
		r["f"] = clamp(1 - rem / max(1, period), 0, 1)
	else
		r["f"] = 1
	return r

/datum/gameui_meter/heat
	id = "heat"
	name_key = "heat"
	order = 10
	kind = "bar"

/datum/gameui_meter/heat/Look(mob/M)
	var/client/C = H.C
	var/atom/movable/shud/heatbar/B = C.heat_bar
	if(!B || !B.shown)
		return null
	var/obj/Items/S = M.HeatSource()
	if(!S)
		return null
	var/list/r = list()
	var/mx = max(1, M.HeatMaxOf(S))
	var/pct = round(clamp(S.heat / mx, 0, 1) * 100 + 0.5)
	r["v"] = "[pct]%"
	r["n"] = pct
	r["fmt"] = "%"
	if(S.overheated)
		r["vc"] = H.md["amber"]
	r["objs"] = list(B)
	r["ox1"] = 1
	r["oy1"] = 1
	if(B.plate_on)
		r["mkey"] = "heat"
		r["w1"] = 134
		r["h1"] = 15
		var/obj/Items/Gun/G = S
		var/e = istype(G) ? max(0, round(G.energy)) : 0
		r["x"] = e
		r["xc"] = e > 0 ? H.md["energy"] : H.md["red"]
	else
		r["mkey"] = "heatne"
		r["w1"] = 106
		r["h1"] = 10
	return r

/datum/gameui_meter/will
	id = "will"
	name_key = "will"
	order = 20
	kind = "emblem"

/datum/gameui_meter/will/Look(mob/M)
	var/client/C = H.C
	if(!M.WillPowered())
		return null
	if(!C.willMeterBack)
		C.InitializeWillMeter()
	if(!C.willMeterBack)
		return null
	var/list/r = list()
	r["v"] = GameUIOneDecimal(M.Will)
	r["s"] = isnum(M.SpiritMax) ? "[M.Spirit] / [M.SpiritMax] SP" : "[M.Spirit] SP"
	if(M.Will < 100)
		r["vc"] = H.md["will_blue"]
	r["objs"] = list(C.willMeterBack, C.willMeterFill, C.willMeterRainbow)
	r["w1"] = 48
	r["h1"] = 48
	return r

/datum/gameui_meter/corruption
	id = "corruption"
	name_key = "corruption"
	order = 30

/datum/gameui_meter/corruption/Look(mob/M)
	if(!M.isRace(DEMON) || M.Corruption <= 0)
		return null
	var/mx = max(1, M.MaxCorruption)
	var/n = round(M.Corruption)
	return list("v" = "[n]", "n" = n, "s" = "/ [round(mx)]", "f" = Frac(M.Corruption, mx))

/datum/gameui_meter/style
	id = "style"
	name_key = "style"
	order = 31
	kind = "emblem"

/datum/gameui_meter/style/Look(mob/M)
	var/client/C = H.C
	if(M.StyleRating <= 0 || !C.styleRatingHolder)
		return null
	var/list/r = list()
	var/glow = M.StyleRating >= 5
	r["objs"] = list(C.styleRatingHolder)
	r["w1"] = glow ? 40 : 32
	r["h1"] = glow ? 40 : 32
	r["ox1"] = glow ? 4 : 0
	r["oy1"] = glow ? 4 : 0
	if(M.demonCelestialStyleRatingFreezesInRP() && M.PureRPMode)
		r["v"] = "[max(0, round(M.StyleRatingRPPauseRemainder / 10))] s"
		r["vc"] = H.md["pale"]
	else
		var/rem = M.StyleRatingExpiry - world.time
		r["v_end"] = M.StyleRatingExpiry
		if(rem < 50)
			r["vc"] = H.md["amber"]
	return r

/datum/gameui_meter/madness
	id = "madness"
	name_key = "madness"
	order = 40

/datum/gameui_meter/madness/Look(mob/M)
	if(M.Secret != "Eldritch" || !M.secretDatum)
		return null
	var/SecretInformation/Eldritch/s = M.secretDatum
	var/cur = M.secretDatum.secretVariable["Madness"]
	if(!isnum(cur) || cur <= 0)
		return null
	var/mx = max(1, s:getMadnessLimit(M))
	var/n = round(cur / mx * 100)
	return list("v" = "[n]%", "n" = n, "fmt" = "%", "f" = Frac(cur, mx))

/datum/gameui_meter/blood
	id = "blood"
	name_key = "blood"
	order = 41
	kind = "emblem"

/datum/gameui_meter/blood/Look(mob/M)
	if(M.Secret != "Vampire" || !M.vampireBlood || !M.vampireBlood.root || !M.secretDatum)
		return null
	var/bp = M.secretDatum.secretVariable["BloodPower"]
	if(!isnum(bp))
		bp = 0
	var/list/r = list()
	r["v"] = GameUIOneDecimal(clamp(bp, 0, 4))
	r["s"] = "/ 4"
	r["objs"] = list(M.vampireBlood.root)
	r["w1"] = 32
	r["h1"] = 32
	return r

/datum/gameui_meter/nox
	id = "nox"
	name_key = "nox"
	order = 42
	kind = "emblem"

/datum/gameui_meter/nox/Look(mob/M)
	var/client/C = H.C
	var/obj/orohud/O = C.hud_ids["Oro"]
	if(!istype(O) || O.alpha <= 0)
		return null
	var/list/r = list()
	r["objs"] = list(O)
	r["w1"] = 98
	r["h1"] = 98
	r["ox1"] = 1
	r["oy1"] = 1
	return r

/datum/gameui_meter/guard
	id = "guard"
	name_key = "guard"
	order = 50
	kind = "emblem"

/datum/gameui_meter/guard/Look(mob/M)
	var/client/C = H.C
	var/obj/Skills/Buffs/SlotlessBuffs/RoyalGuard/RG = locate(/obj/Skills/Buffs/SlotlessBuffs/RoyalGuard) in M.contents
	if(!RG || !C.rgMeterHolderNorm || !C.rgMeterHolderOutlines)
		return null
	var/n = round(clamp(RG.RoyalMeter, 0, 200))
	var/list/r = list("v" = "[n]%", "n" = n, "fmt" = "%")
	r["objs"] = list(C.rgMeterHolderOutlines, C.rgMeterHolderNorm)
	r["w1"] = 48
	r["h1"] = 48
	return r

/datum/gameui_meter/visionary
	id = "visionary"
	name_key = "visionary"
	order = 51
	var/deal = 0
	var/deal_at = 0
	var/hand = 0

/datum/gameui_meter/visionary/Extra()
	return hand ? H.md["hand"]["extra"] : 0

/datum/gameui_meter/visionary/Box()
	var/list/b = ..()
	return list(b[1] + Extra(), b[2], b[3])

/datum/gameui_meter/visionary/Look(mob/M)
	var/list/cards = M.VisionaryCards
	if(M.VisionaryDealLive && cards && cards.len)
		if(M.VisionaryDealLive != deal)
			deal = M.VisionaryDealLive
			deal_at = world.time
		hand = 1
		var/life = H.md["hand"]["life"]
		return list("v" = "[cards.len]", "s_end" = deal_at + life, "f" = clamp(1 - (world.time - deal_at) / life, 0, 1), "drain" = deal_at + life)
	hand = 0
	if(M.VisionarySleepUntil > world.time)
		var/sleep = H.md["hand"]["sleep"]
		var/rem = M.VisionarySleepUntil - world.time
		return list("v_end" = M.VisionarySleepUntil, "vc" = H.md["pale"], "f" = clamp(1 - rem / sleep, 0, 1), "fa" = 128, "ready_at" = M.VisionarySleepUntil, "period" = sleep)
	return null

/datum/gameui_meter/stomach
	id = "stomach"
	name_key = "stomach"
	order = 52

/datum/gameui_meter/stomach/Look(mob/M)
	if(!M.SpecialBuff || M.SpecialBuff.BuffName != "Gluttony")
		return null
	var/st = M.SpecialBuff:gluttonStorage
	var/mx = max(1, M.SpecialBuff:maxGluttonStorage)
	if(!isnum(st) || st <= 0)
		return null
	var/n = round(st)
	return list("v" = "[n]", "n" = n, "s" = "/ [round(mx)]", "f" = Frac(st, mx))

/datum/gameui_meter/bloodlust
	id = "bloodlust"
	name_key = "bloodlust"
	order = 60

/datum/gameui_meter/bloodlust/Look(mob/M)
	if(!M.cursedSheathValue || M.cursedSheathValue <= 0)
		return null
	var/mx = max(1, M.SagaLevel * 100)
	var/n = round(M.cursedSheathValue / mx * 100)
	return list("v" = "[n]%", "n" = n, "fmt" = "%", "f" = Frac(M.cursedSheathValue, mx))

/datum/gameui_meter/stack
	kind = "plate"
	var/glob_max

/datum/gameui_meter/stack/proc/Value(mob/M)
	return 0

/datum/gameui_meter/stack/Look(mob/M)
	var/v = Value(M)
	if(!isnum(v) || v <= 0)
		return null
	var/mx = max(1, glob.vars[glob_max])
	var/n = round(v)
	return list("v" = "[n]", "n" = n, "s" = "/ [mx]", "f" = Frac(v, mx))

/datum/gameui_meter/stack/fury
	id = "fury"
	name_key = "fury"
	order = 70
	glob_max = "MAX_FURY_STACKS"

/datum/gameui_meter/stack/fury/Value(mob/M)
	return M.FuryAccumulated

/datum/gameui_meter/stack/momentum
	id = "momentum"
	name_key = "momentum"
	order = 71
	glob_max = "MAX_MOMENTUM_STACKS"

/datum/gameui_meter/stack/momentum/Value(mob/M)
	return M.Momentum

/datum/gameui_meter/stack/harden
	id = "harden"
	name_key = "harden"
	order = 72
	glob_max = "MAX_HARDEN_STACKS"

/datum/gameui_meter/stack/harden/Value(mob/M)
	return M.HardenAccumulated

/datum/gameui_meter/stack/grit
	id = "grit"
	name_key = "grit"
	order = 73
	glob_max = "MAX_GRIT_STACKS"

/datum/gameui_meter/stack/grit/Value(mob/M)
	if(!M.passive_handler)
		return 0
	return M.passive_handler.Get("Grit")

/datum/gameui_meter/mystic
	id = "mystic"
	name_key = "mystic"
	order = 74

/datum/gameui_meter/mystic/Look(mob/M)
	if(!M.UsingStyleEffects())
		return null
	var/next = M.can_use_style_effect(FALSE)
	if(!isnum(next) || next == TRUE)
		next = 0
	return Ready(next, glob.STYLE_EFFECT_CD)

/datum/gameui_meter/aura
	id = "aura"
	name_key = "aura"
	order = 75

/datum/gameui_meter/aura/Look(mob/M)
	if(!M.UsingStyleEffects())
		return null
	var/found = 0
	for(var/a in M.SlotlessBuffs)
		if(istype(M.SlotlessBuffs[a], /obj/Skills/Buffs/SlotlessBuffs/Autonomous/Aura))
			found = 1
			break
	if(!found)
		return null
	return Ready(M.last_aura_toss + glob.FAMILIAR_SKILL_CD, glob.FAMILIAR_SKILL_CD)

/datum/gameui_meter/supercharge
	id = "supercharge"
	name_key = "supercharge"
	order = 76

/datum/gameui_meter/supercharge/Look(mob/M)
	if(!M.passive_handler || !M.passive_handler["SuperCharge"] || !M.StyleBuff)
		return null
	var/last = M.StyleBuff.vars["last_super_charge"]
	return Ready((isnum(last) ? last : 0) + glob.FAMILIAR_SKILL_CD, glob.FAMILIAR_SKILL_CD)

/datum/gameui_meter/iaido
	id = "iaido"
	name_key = "iaido"
	order = 77

/datum/gameui_meter/iaido/Look(mob/M)
	if(!M.UsingFTG())
		return null
	return list("f" = clamp(M.IaidoCounter / 100, 0, 1))

/datum/gameui_meter/ammo
	id = "ammo"
	name_key = "ammo"
	order = 0
	kind = "none"

/datum/gameui_meter/ammo/Look(mob/M)
	var/client/C = H.C
	var/atom/movable/shud/ammobar/A = C.ammo_bar
	if(!A || A.shown_mag <= 0)
		return null
	var/obj/Items/Gun/G = M.EquippedGun()
	if(!G)
		return null
	var/mag = A.shown_mag
	var/loaded = max(0, A.shown_loaded)
	var/w = AMMO_SLOT_PITCH * mag + 3
	var/list/r = list()
	r["mag"] = mag
	r["loaded"] = loaded
	r["k"] = (w * 2 <= H.md["dock"]["plate_w"]) ? 2 : 1
	r["objs"] = list(A)
	r["w1"] = w + 2
	r["h1"] = 15
	r["ox1"] = 1
	r["oy1"] = 1
	return r
