/obj/Skills/Buffs/SlotlessBuffs/Legendary
	Copyable = 0
	ExclusiveFamily = /obj/Skills/Buffs/SlotlessBuffs/Legendary
	Legendary_Stance
		BuffName = "Legendary Stance"
		Enlarge = 1.25
		passives = list("GiantForm" = 1, "Momentum" = 1, "Juggernaut" = 1, "LegendarySaiyan" = 1, "Harden" = 1.5)
		adjust(mob/p)
			passives = list("GiantForm" = 1, "Momentum" = 1, "Juggernaut" = 1, "LegendarySaiyan" = 1, "Harden" = 1.5, "UnarmedDamage" = 1)
		verb/Legendary_Stance()
			set category = "Skills"
			set hidden = 1
			src.Trigger(usr)
	Legacy_Of_The_Fabled_King
		BuffName = "Legacy Of The Fabled King"
		Enlarge = 1.5
		passives = list("GiantForm" = 1, "Momentum" = 2, "Juggernaut" = 1, "NoDodge" = 1, "KiControlMastery" = 1, "LegendarySaiyan" = 1, "Harden" = 2)
		adjust(mob/p)
			passives = list("GiantForm" = 1, "Momentum" = 2, "Juggernaut" = 1, "NoDodge" = 1, "KiControlMastery" = 1, "LegendarySaiyan" = 1, "Harden" = 2, "UnarmedDamage" = 2)
		verb/Fabled_King_Stance()
			set category = "Skills"
			set hidden = 1
			src.Trigger(usr)
	True_Fist_Of_The_Fabled_King
		BuffName = "Fist Of The Fabled King (True)"
		Enlarge = 1.75
		passives = list("GiantForm" = 1, "Momentum" = 3, "Juggernaut" = 1, "NoDodge" = 1, "KiControlMastery" = 2, "LegendarySaiyan" = 1, "Pride" = 1, "Zeal" = 1, "ZenkaiPower" = 1, "Harden" = 2)
		adjust(mob/p)
			passives = list("GiantForm" = 1, "Momentum" = 3, "Juggernaut" = 1, "NoDodge" = 1, "KiControlMastery" = 2, "LegendarySaiyan" = 1, "Pride" = 1, "Zeal" = 1, "ZenkaiPower" = 1, "Harden" = 2, "UnarmedDamage" = 3)
		verb/Fist_Of_The_Fabled_King_Stance()
			set category = "Skills"
			set hidden = 1
			src.Trigger(usr)
	Fist_Of_The_King_Of_Tomorrow
		BuffName = "Fist Of The King Of Tomorrow"
		Enlarge = 2
		passives = list("GiantForm" = 1, "Momentum" = 3, "Juggernaut" = 1, "NoDodge" = 1, "KiControlMastery" = 2, "LegendarySaiyan" = 1, "Pride" = 1, "Zeal" = 1, "ZenkaiPower" = 1, "Harden" = 2)
		adjust(mob/p)
			passives = list("GiantForm" = 1, "Momentum" = 3, "Juggernaut" = 1, "NoDodge" = 1, "KiControlMastery" = 3, "LegendarySaiyan" = 1, "Pride" = 1, "Zeal" = 1, "Harden" = 2, "UnarmedDamage" = 4, "DisableGodKi" = 1, "ZenkaiPower" = 1)
		verb/Fist_Of_The_King_Of_Tomorrow()
			set category = "Skills"
			set hidden = 1
			src.Trigger(usr)
	Apotheosis_Of_The_Fabled_King
		BuffName = "Apotheosis Of The Fabled King"
		Enlarge = 2
		passives = list("GiantForm" = 1, "Momentum" = 3, "Juggernaut" = 1, "NoDodge" = 1, "KiControlMastery" = 2, "LegendarySaiyan" = 1, "Pride" = 1, "Zeal" = 1, "ZenkaiPower" = 1, "Harden" = 2)
		adjust(mob/p)
			passives = list("GiantForm" = 1, "Momentum" = 3, "Juggernaut" = 1, "NoDodge" = 1, "KiControlMastery" = 5, "LegendarySaiyan" = 1, "Pride" = 1, "Zeal" = 1, "ZenkaiPower" = 1, "Harden" = 2, "UnarmedDamage" = 4)
		verb/Apotheosis_Of_The_Fabled_King()
			set category = "Skills"
			set hidden = 1
			src.Trigger(usr)
	Mantle_Of_The_Fabled_King
		BuffName = "Mantle Of The Fabled King"
		Enlarge = 2
		passives = list("GiantForm" = 1, "Momentum" = 3, "Juggernaut" = 1, "NoDodge" = 1, "KiControlMastery" = 2, "LegendarySaiyan" = 1, "Pride" = 1, "Zeal" = 1, "ZenkaiPower" = 1, "Harden" = 2)
		adjust(mob/p)
			passives = list("GiantForm" = 1, "Momentum" = 3, "Juggernaut" = 1, "KiControlMastery" = 5, "LegendarySaiyan" = 1, "Pride" = 1, "Zeal" = 1, "ZenkaiPower" = 1, "Harden" = 2, "UnarmedDamage" = 4)
		verb/Mantle_Of_The_Fabled_King()
			set category = "Skills"
			set hidden = 1
			src.Trigger(usr)
	Mantle_Of_The_King_Of_Tomorrow
		BuffName = "Mantle Of The King Of Tomorrow"
		Enlarge = 2
		passives = list("GiantForm" = 1, "Momentum" = 3, "Juggernaut" = 1, "KiControlMastery" = 2, "LegendarySaiyan" = 1, "Pride" = 1, "Zeal" = 1, "ZenkaiPower" = 1, "Harden" = 2)
		adjust(mob/p)
			passives = list("GiantForm" = 1, "Momentum" = 3, "Juggernaut" = 1, "KiControlMastery" = 3, "LegendarySaiyan" = 1, "Pride" = 1, "Zeal" = 1, "Harden" = 2, "UnarmedDamage" = 4, "DisableGodKi" = 1, "ZenkaiPower" = 1)
		verb/Mantle_Of_The_King_Of_Tomorrow()
			set category = "Skills"
			set hidden = 1
			src.Trigger(usr)


/obj/Skills/AutoHit/Tengenkotsu
	name = "Tengenkotsu"
	Area = "Wave"
	Distance = 16
	DamageMult = 10
	Knockback = 5
	StrScaling = 1
	EndEffectiveness = 1
	Rush = 16
	StopAtTarget = 1
	Copyable=6
	Cooldown = 60
	EnergyCost = 5
	var/TensionCost = 100
	ComboMaster = 1
	GuardBreak = 0
	NoFizzle = 1
	MenuIcon = "Tengenkotsu"
	UICustomDescription="Requires full Tension to use and inflicts TensionLock upon use. For every charge level, add +1 Adjective to the attack."
	NoLock = 1
	NoAttackLock = 1
	ControlledRush = 1
	ChargeWaveIcon = 'BLANK.dmi'
	HitSparkIcon = 'fevExplosion.dmi'
	HitSparkX = -32
	HitSparkY = -32
	HitSparkSize = 1
	ImpactFrame = 1

	ActiveMessage = "blasts forward, grasping the sun in their hand: <font size=+1>TENGENKOTSU!</font size>"
	HeldSkill = TRUE
	ChargePeriod = 2
	MaxChargeLevel = 9
	var/list/modifiers = list("Echoing", "Super", "Blinding", "Erupting", "Burning", "Breaker", "Giga", "Braver", "Giant")
	var/tmp/list/left
	var/tmp/list/rolled

	OnHeldStart(mob/p)
		left = modifiers.Copy()
		rolled = list()
		DamageMult = initial(DamageMult)
		Rounds = initial(Rounds)
		Knockback = initial(Knockback)
		Stunner = initial(Stunner)
		Shattering = initial(Shattering)
		Burning = initial(Burning)
		GuardBreak = initial(GuardBreak)
		BuffAffected = initial(BuffAffected)
		ActiveMessage = initial(ActiveMessage)
		HitSparkSize = initial(HitSparkSize)

	OnHeldLevelUp(mob/p, level)
		if(!left || !left.len) return
		var/m = pick(left)
		left -= m
		rolled += m
		DamageMult += 1.5
		HitSparkSize += 0.5
		switch(m)
			if("Echoing")  Rounds += 1
			if("Super")    DamageMult += 10
			if("Blinding") BuffAffected = "/obj/Skills/Buffs/SlotlessBuffs/Autonomous/Blinded"
			if("Erupting") Burning += 10
			if("Burning")  Burning += 5
			if("Giant")    Knockback += 5
			if("Breaker")  Shattering += 10
			if("Giga")     DamageMult *= 2
			if("Braver")   GuardBreak = 1
		if(p.client)
			usr = p
			p.client.sayProc("[m]...")
		KenShockwave(p, Size = 0.4 + 0.15 * level, Blend = 2, Time = 6)

	OnHeldRelease(mob/p, benefit, sweet_spot_hit, level)
		p.Tension = max(0, p.Tension - min(TensionCost, p.getTensionCap()))
		p.tempTensionLock = glob.OUGI_TENSION_LOCK_S
		if(rolled && rolled.len)
			ActiveMessage = "blasts forward, grasping the sun in their hand: <font size=+1>[uppertext(jointext(rolled, "-"))] TENGENKOTSU!</font size>"
		p.Activate(src, ignoreCuck=TRUE, ignoreAttackLock=TRUE)

	verb/Tengenkotsu()
		set category = "Skills"
		var/mob/p = usr
		if(cooldown_remaining)
			p << "<font color='red'>[name] is on cooldown.</font>"
			return
		if(p.Tension < min(TensionCost, p.getTensionCap()))
			p << "<font color='red'>You need more Tension to use [name].</font>"
			return
		p.BeginHeldSkill(src)