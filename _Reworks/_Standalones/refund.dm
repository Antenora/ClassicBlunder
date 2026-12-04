globalTracker/var/pot_between_refunds = 2

mob/var/last_refund_pot = 0
mob/var/refund_banned = FALSE
mob/var/tmp/refunding = FALSE

mob/proc/RefundableSkill(obj/Skills/S)
	if(!S || S.SagaTreePurchased) return FALSE
	if(istype(S, /obj/Skills/Buffs/NuStyle)) return FALSE
	return S.Copyable>0&&S.SkillCost>1&&!S.Copied

mob/proc/RefundGateRefusal()
	if(refund_banned) return "You cannot refund skills."
	if(refunding) return "You're already trying to refund something!"
	if(last_refund_pot!=0 && Potential < last_refund_pot+glob.pot_between_refunds && Potential>20)
		return "You've already refunded something within the last [glob.pot_between_refunds] potential!"
	return null

mob/proc/RefundValue(obj/Skills/S)
	var/Refund=S.SkillCost
	if(S.NewCost)
		Refund = S.NewCost
	if(S.Mastery>1)
		Refund+=(Refund*(S.Mastery-1))
	return Refund

mob/proc/RefundNamedSkill(obj/Skills/S)
	refunding = TRUE
	refund_skill(S)
	last_refund_pot = Potential
	refunding = FALSE

mob/proc/pick_refund_skill(mob/target = src)
	var/list/Refundable=list("Cancel")
	for(var/obj/Skills/S in target.Skills)
		if(target.RefundableSkill(S))
			Refundable.Add(S)
	var/obj/Skills/Choice=Ask(src, "What skill are you refunding?", "RPP Refund", null, "pick", Refundable, 0)
	if(Choice=="Cancel")
		return

	return Choice

mob/proc/refund_skill(obj/Skills/refunded_skill)
	if(!refunded_skill) return
	var/Refund=RefundValue(refunded_skill)
	if(istype(refunded_skill, /obj/Skills/Buffs/NuStyle))
		src << "You have chosen your style."
		return
	if(refunded_skill.SagaTreePurchased)
		src << "Refund this skill through its Saga Skill Tree."
		return
	if(refunded_skill.name in src.SkillsLocked)
		src.SkillsLocked -= refunded_skill.name
	RPPSpendable+=Refund
	RPPSpent-=Refund
	src << "You've have been refunded [refunded_skill] for [Commas(Refund)] RPP."
	if(usr && src != usr)
		usr << "You've refunded [refunded_skill] for [Commas(Refund)] RPP."
	for(var/obj/Skills/S in Skills)
		if(refunded_skill&&S)
			if(S.type==refunded_skill.type)
				if(istype(S, /obj/Skills/Buffs))
					var/obj/Skills/Buffs/s = S
					if(src.BuffOn(s))
						s.Trigger(src, Override=1)
				del S
				break
	OugiSecretSync()

//	if(Potential > 1)
//		Potential -= 1

mob/verb/Refund()
	set category="Other"
	set hidden = 1
	if(refund_banned) return
	if(refunding)
		usr << "You're already trying to refund something!"
		return
	if(last_refund_pot!=0 && usr.Potential < last_refund_pot+glob.pot_between_refunds)
		if(usr.Potential>20)
			usr << "You've already refunded something within the last [glob.pot_between_refunds] potential!"
			return
	refunding = TRUE

	var/refunding_skill = pick_refund_skill()

	if(!refunding_skill)
		refunding = FALSE
		return

	usr.refund_skill(refunding_skill)

	last_refund_pot = usr.Potential
	refunding = FALSE



/mob/proc/refund_all_copyables_old()
	for(var/obj/Skills/S in Skills)
		if((S.Copyable>0&&S.SkillCost))
			refund_skil_old(S)

/mob/proc/refund_all_copyables()
	for(var/obj/Skills/S in Skills)
		if((S.Copyable>0&&S.SkillCost))
			refund_skill(S)

// im going to sin below
/mob/Admin3/verb/refund_all_old_value()
	var/mob/p = PromptArg(usr, args, 1, "refund all old value", "world:/mob")
	if(isnull(p)) return
	if(!src.Alert("Are you sure you want to refund all copyables for all players?")) return
	p.refund_all_copyables()

mob/proc/refund_skil_old(obj/Skills/refunded_skill)
	var/Refund=refunded_skill.SkillCost
	if(!refunded_skill) return
	if(istype(refunded_skill, /obj/Skills/Buffs/NuStyle))
		src << "You have chosen your style."
		return
	if(refunded_skill.SagaTreePurchased)
		src << "Refund this skill through its Saga Skill Tree."
		return
	if(istype(refunded_skill, /obj/Skills/Buffs/NuStyle))
		Refund = 0//((2**(refunded_skill.SignatureTechnique+1)*10)) * max(0,(refunded_skill.Mastery-1))
	else if(refunded_skill.Mastery>1)
		Refund+=(refunded_skill.SkillCost*(refunded_skill.Mastery-1))
	if(refunded_skill.name in src.SkillsLocked)
		src.SkillsLocked -= refunded_skill.name

	RPPSpendable+=Refund
	RPPSpent-=Refund
	src << "You've have been refunded [refunded_skill] for [Commas(Refund)] RPP."
	if(usr && src != usr)
		usr << "You've refunded [refunded_skill] for [Commas(Refund)] RPP."
	for(var/obj/Skills/S in Skills)
		if(refunded_skill&&S)
			if(S.type==refunded_skill.type)
				if(istype(S, /obj/Skills/Buffs))
					var/obj/Skills/Buffs/s = S
					if(src.BuffOn(s))
						s.Trigger(src, Override=1)
				del S
				break
