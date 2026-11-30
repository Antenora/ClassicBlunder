/*
staggering auto buffs that get better and better up until the best being at 10%,
scaling with potential as well
*/


/obj/Skills/Buffs/SlotlessBuffs/Autonomous/Wrathful
	AllOutAttack = 0
	Cooldown = -1
	HealthDrain = 0.01
	CantTrans = FALSE
/obj/Skills/Buffs/SlotlessBuffs/Autonomous/Wrathful/adjust(mob/p)

/obj/Skills/Buffs/SlotlessBuffs/Autonomous/Wrathful/Stage_One
	ActiveMessage = "harnesses their primal form to increase their rage."
	OffMessage = "further degrades into a more primal state."
	NeedsHealth = 90
	TooMuchHealth = 91
	HealthThreshold = 75
	Enlarge = 1.5
	BuffName = "Wrath Form"
	HealthDrain = 0.008
	EndMult = 1
	StrMult = 1
	GiantForm = 1
	AngerFloor = 50
	adjust(mob/p)
		if(altered) return
		passives = list("GiantForm" = 1,  "Harden" = round(p.Potential/35,1))
		switch(p.oozaru_type)
			if("Wrathful")
				StrMult = 1.4
				EndMult = 1.4
				ForMult = 1.3
			if("Enlightened")
				StrMult = 1.2
				ForMult = 1.2
				EndMult = 1.2
			if("Instinctual")
				StrMult = 1.2
				ForMult = 1.2
				EndMult = 1.2
		EndMult += (p.Potential/250)
		StrMult += (p.Potential/250)
		ForMult += (p.Potential/250)
		DefMult = clamp(0.75 + (p.Potential/250),0.75,1)
		SpdMult = clamp(0.75 + (p.Potential/250),0.75,1)
		OffMult = 1.2 + p.Potential/250
		HealthDrain = 0.007 - (p.Potential * 0.000025)
	Trigger(mob/User, Override=FALSE)
		adjust(User)
		..()
		// gain oozaru, but in base

/obj/Skills/Buffs/SlotlessBuffs/Autonomous/Wrathful/Stage_Two
	ActiveMessage = "continues to degrade into a more primal state."
	OffMessage = "fails to keep control of their power."
	NeedsHealth = 75
	TooMuchHealth = 76
	HealthThreshold = 50
	Enlarge = 1.5
	AngerFloor = 50
	BuffName = "Wrathful"
	adjust(mob/p)
		if(altered) return
		passives = list("GiantForm" = 1,  "Harden" = round(p.Potential/25,1),  \
						"Flicker" = 1, "Pursuer" = 1 )
		switch(p.oozaru_type)
			if("Wrathful")
				StrMult = 1.4
				EndMult = 1.4
				ForMult = 1.3
			if("Enlightened")
				StrMult = 1.2
				ForMult = 1.2
				EndMult = 1.2
			if("Instinctual")
				StrMult = 1.2
				ForMult = 1.2
				EndMult = 1.2
		EndMult += (p.Potential/150)
		StrMult += (p.Potential/150)
		ForMult += (p.Potential/150)
		PowerMult = 1 + (p.Potential/200)
		HealthDrain = 0.009 - (p.Potential * 0.000025)
		AngerMult = 1 + (p.Potential/150)
		if(p.Potential>=100)
			passives["Wrathful"] = 1
	Trigger(mob/User, Override=FALSE)
		adjust(User)
		..()

/obj/Skills/Buffs/SlotlessBuffs/Autonomous/Wrathful/Stage_Three
	ActiveMessage = "'s power flows out, in an almost uncontrollable manner!"
	OffMessage = "has lost control of their power!"
	NeedsHealth = 50
	TooMuchHealth = 51
	HealthThreshold = 15
	AngerFloor = 55
	Enlarge = 2
	BuffName = "Chou Wrathful"
	adjust(mob/p)
		if(altered) return
		passives = list("GiantForm" = 1,  "Harden" = round(p.Potential/10,1),   \
						"Powerhouse" = 1 + (p.Potential/75), "Flicker" = 2, "Pursuer" = 2)
		EndMult = 1 + (p.Potential/125)
		StrMult = 1 + (p.Potential/125)
		ForMult = 1 + (p.Potential/125)
		AngerMult = 1 + (p.Potential/100)
		EnergyHeal = 0.005 * p.Potential
		HealthDrain = 0.018 - (p.Potential * 0.00005)
		VaizardHealth = (10 * (p.Potential/100))
		if(p.Potential>=75)
			passives["Wrathful"] = 1
	Trigger(mob/User, Override=FALSE)
		adjust(User)
		..()

/obj/Skills/Buffs/SlotlessBuffs/Autonomous/Wrathful/Stage_Four
	ActiveMessage = "'s power seeps from their very being, leaking out like an endless supply!"
	OffMessage = "'s rage has been quelled.'"
	NeedsHealth = 15
	TooMuchHealth = 16
	Enlarge = 2
	AngerFloor = 60
	BuffName = "Full Power Chou Wrathful"
	adjust(mob/p)
		if(altered) return
		passives = list("GiantForm" = 1,  "Harden" = round(p.Potential/5,1),   \
						"Powerhouse" = 2 + (p.Potential/25), "Flicker" = 3, "Pursuer" = 3)
		EndMult = 1 + (p.Potential/100)
		StrMult = 1 + (p.Potential/100)
		ForMult = 1 + (p.Potential/100)
		HealthDrain = 0.015 - (p.Potential * 0.000016)
		EnergyHeal = 0.01 * p.Potential
		AngerMult = 1 + (p.Potential/100)
		VaizardHealth = (10 * (p.Potential/100))
		if(p.Potential>=50)
			passives["Wrathful"] = 1
	Trigger(mob/User, Override=FALSE)
		adjust(User)
		..()


/mob/Admin3/verb/Give_Rare_Saiyan()
	set category = "Admin"
	set name = "Give Rare Saiyan"
	var/mob/p = Ask(src, "Who?", "Give Rare Saiyan", null, "pick", players, 0)
	if(!p) return
	if(!p.CanBeHellspawn())
		src << "<font color=red>[p] is not a Saiyan or a Human with Saiyan ascensions.</font>"
		return
	if(p.Secret)
		src << "[p] has a Secret and cannot become a Rare Variant."
		return
	var/choice = Ask(usr, "Which rare saiyan for [p]?", "Give Rare Saiyan", null, "pick", p.isRace(/race/saiyan) ? list("Hellspawn", "Heavenborn", "Legendary", "Wrathful", "Cancel") : list("Hellspawn", "Cancel"), 1)
	if(!choice || choice == "Cancel") return
	switch(choice)
		if("Hellspawn")
			p << "You have been given the Hellspawn buff."
			p.MakeHellspawn()
			p.Secret = "Rare Variant"
		if("Heavenborn")
			p << "You are now a Heavenborn Saiyan."
			for(var/transformation/saiyan/ssj in p.race.transformations)
				p.race.transformations -= ssj
				del ssj
			p.race.transformations += new /transformation/saiyan/heavenborn_super_saiyan()
			p.race.transformations += new /transformation/saiyan/super_saiyan_rose()
			p.Secret= "Rare Variant"
		if("Legendary")
			p << "You have become a Legendary Super Saiyan."
			p.AddSkill(new/obj/Skills/Buffs/SlotlessBuffs/Legendary/Legendary_Stance)
			p.passive_handler.Increase("Fabled King", 1)
			p.passive_handler.Increase("True Inheritor", 1)
			p.passive_handler.Increase("Duren", 1)
			p.AngerMessage = "grasps the sun."
			p.Secret="Haki"
			p.giveSecret("Haki")
		if("Wrathful")
			p << "You have been given the Wrathful buff."
			p.AddSkill(new/obj/Skills/Buffs/SlotlessBuffs/Autonomous/Wrathful/Stage_One)
			p.AddSkill(new/obj/Skills/Buffs/SlotlessBuffs/Autonomous/Wrathful/Stage_Two)
			p.AddSkill(new/obj/Skills/Buffs/SlotlessBuffs/Autonomous/Wrathful/Stage_Three)
			p.AddSkill(new/obj/Skills/Buffs/SlotlessBuffs/Autonomous/Wrathful/Stage_Four)
			p.Secret = "Rare Variant"


mob/proc/CanBeHellspawn()
	if(isRace(SAIYAN)) return 1
	if(isRace(HUMAN) && SaiyanNum >= 1) return 1
	return 0

mob/proc/MakeHellspawn()
	if(transActive) Revert()
	AddSkill(new/obj/Skills/Buffs/SlotlessBuffs/Autonomous/HellbornFury/Stage_One)
	AddSkill(new/obj/Skills/Buffs/SlotlessBuffs/Autonomous/HellbornFury/Stage_Two)
	AddSkill(new/obj/Skills/Buffs/SlotlessBuffs/Autonomous/HellbornFury/Stage_Three)
	AddSkill(new/obj/Skills/Buffs/SlotlessBuffs/Autonomous/HellbornFury/Stage_Four)
	AddSkill(new/obj/Skills/AutoHit/False_Moon)
	passive_handler.Increase("HellPower", 0.1)
	passive_handler.Increase("Persistence", 2)
	passive_handler.Increase("MaimMastery", 1)
	oozaru_type = "Demonic"
	for(var/transformation/t in race.transformations.Copy())
		if(istype(t, /transformation/saiyan) || istype(t, /transformation/human))
			race.transformations -= t
			del t
	race.transformations.Insert(1, new /transformation/saiyan/hellspawn_super_saiyan, new /transformation/saiyan/hellspawn_super_saiyan_2, new /transformation/saiyan/hellspawn_super_full_power_saiyan_2_limit_breaker)

//hellspawn prog is saiyans go by trans unlocked and humans by saiyan ascension ticks
mob/proc/HellspawnHasSSJ()
	if(isRace(HUMAN)) return SaiyanNum >= 2
	return transUnlocked >= 1

mob/proc/HellspawnCalamityTier()
	if(isRace(HUMAN)) return SaiyanNum >= 2
	return transUnlocked == 1