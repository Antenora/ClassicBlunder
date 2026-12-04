obj
	Skills
		Queue
			//UNARMED
			Ikkotsu
				SkillCost=TIER_1_COST
				Copyable=2
				HitMessage="delivers a destructive one handed strike!!"
				DamageMult=3.9
				AccuracyMult = 1.1
				MenuIcon="Ikkotsu"
				Duration=5
				KBAdd=10
				SplatBonus=1.5
				Cooldown=5
				UnarmedOnly=1
				EnergyCost=1
				name="Ikkotsu"
				verb/Ikkotsu()
					set category="Skills"
					set name="Ikkotsu"
					usr.SetQueue(src)
			Showstopper
				SkillCost=TIER_1_COST
				Copyable=2
				HitMessage="delivers a vicious uppercut!!"
				DamageMult=4.5
				AccuracyMult = 1.15
				Launcher=3
				QueueWindup=8
				Duration=6
				MenuIcon="Showstopper"
				KBMult=0.00001
				Cooldown=5
				UnarmedOnly=1
				EnergyCost=1
				name="Showstopper"
				verb/Showstopper()
					set category="Skills"
					set name="Showstopper"
					usr.SetQueue(src)
			Dempsey_Roll
				SkillCost=TIER_1_COST
				Copyable=2
				ActiveMessage="punches with precisely articulated strikes to create whirlwind-like pull!"
				name="Dempsey Roll"
				MenuIcon="DempseyRoll"
				DamageMult=0.9
				AccuracyMult = 1.15
				BuffSelf="/obj/Skills/Buffs/SlotlessBuffs/Autonomous/QueueBuff/Bob_and_Weave"
				Determinator=1
				KBMult=0.01
				KBAdd=1
				Duration=8
				Cooldown=5
				UnarmedOnly=1
				Combo=4
				Warp=6
				IconLock='dempsey.dmi'
				LockX=-16
				LockY=-16
				PushOut=1
				PushOutIcon='BLANK.dmi'
				EnergyCost=1
				verb/Dempsey_Roll()
					set category="Skills"
					set name="Dempsey Roll"
					usr.SetQueue(src)
			Corkscrew_Blow
				SkillCost=TIER_1_COST
				Copyable=2
				ActiveMessage="strikes with cyclone power!"
				name="Corkscrew Blow"
				DamageMult=3.75
				WoundRider=0.4
				MenuIcon="CorkscrewBlow"
				AccuracyMult = 1.15
				KBAdd=4
				Duration=10
				Cooldown=5
				UnarmedOnly=1
				IconLock='Corkscrew.dmi'
				Warp=4
				EnergyCost=1
				verb/Corkscrew_Blow()
					set category="Skills"
					set name="Corkscrew Blow"
					usr.SetQueue(src)

			Kinshasa
				SkillCost=TIER_1_COST
				Copyable=2
				MenuIcon="Kinshasa"
				AlwaysAnnounceCooldown = 1
				name="Kinshasa"//Skill name displayed in message.
				HitMessage="builds up speed and knees their target in the face!!"
				DamageMult=2.75
				AccuracyMult = 1.15
				Duration=6
				SpeedStrike=3
				Warp=6
				DashScaling=1
				Cooldown=5
				Crippling = 8
				UnarmedOnly=1
				EnergyCost=1
				verb/Disable_Innovate()
					set category = "Other"
					set hidden = 1
					disableInnovation(usr)
				adjust(mob/p)
					if(p.isInnovative(HUMAN, "Unarmed") && !isInnovationDisable(p))
						Projectile="/obj/Skills/Projectile/KinshasaProjectile"
					else if(p.isInnovative(CELESTIAL, "Any") && !isInnovationDisable(p) && p.isDemonMagicCasting(/obj/Skills/Buffs/SlotlessBuffs/DemonMagic/DarkMagic))
						Projectile="/obj/Skills/Projectile/DarkKinshasaProjectile"
					else if(p.isInnovative(CELESTIAL, "Any") && !isInnovationDisable(p) && p.isDemonMagicCasting(/obj/Skills/Buffs/SlotlessBuffs/DemonMagic/Corruption))
						Projectile="/obj/Skills/Projectile/CorruptKinshasaProjectile"
					else
						Projectile=null
				Use(mob/user, noGCD = FALSE)
					adjust(user)
					var/can_fire = !(Using || cooldown_remaining)
					. = ..()
					applyDemonInnovationEffect(user, can_fire)
				verb/Kinshasa()
					set category="Skills"
					set name="Kinshasa"//Verb name.
					adjust(usr)
					var/can_fire = !(Using || cooldown_remaining)
					usr.SetQueue(src)
					applyDemonInnovationEffect(usr, can_fire)
			Piston_Kick
				SkillCost=TIER_1_COST
				Copyable=2
				name="Piston Kick"//Skill name displayed in message.
				HitMessage="launches a shattering front kick with their heel!"
				DamageMult=7
				Shattering = 12
				MenuIcon="PistonKick"
				HarderTheyFall=0.5
				AccuracyMult = 1.1
				Opener=3
				Duration=5
				Cooldown=12
				UnarmedOnly=1
				EnergyCost=1
				MaxCharges=2
				Charges=2
				ChargeRefresh=12
				Launcher=1
				JuggleBonus=1.15
				verb/Piston_Kick()
					set category="Skills"
					set name="Piston Kick"//Verb name.
					usr.SetQueue(src)
			Cripple
				SkillCost=TIER_1_COST
				Copyable=2
				DamageMult=3.75
				AccuracyMult = 1.15
				Duration=5
				MenuIcon="Cripple"
				Cooldown=5
				SpeedStrike=2
				SweepStrike=2
				UnarmedOnly=1
				EnergyCost=1
				Shearing=4
				HitMessage="delivers a crippling strike!"
				verb/Cripple()
					set category="Skills"
					usr.SetQueue(src)
			Pin
				SkillCost=TIER_1_COST
				Copyable=2
				DamageMult=2.15
				AccuracyMult = 1.15
				Instinct=2
				Grapple=1
				MenuIcon="Pin"
				KBMult=0.001
				Warp=3
				SweepStrike=1
				UnarmedOnly=1
				Duration=5
				Cooldown=5
				EnergyCost=1
				RootRider=0.5
				HitMessage="performs a pinning maneuver!"
				verb/Pin()
					set category="Skills"
					usr.SetQueue(src)

			//UNIVERSAL
			Light_Rush
				NewCost=TIER_1_COST
				NewCopyable=2
				SkillCost=80
				Copyable=3
				DamageMult=0.85
				AccuracyMult = 1.175
				MenuIcon="LightRush"
				Duration=5
				Combo=4
				StrScaling=0.5
				ForScaling=0.5
				Rapid=1
				Cooldown=5
				EnergyCost=1
				IconLock=1
				HitSparkIcon='Hit Effect Divine.dmi'
				HitSparkX=-32
				HitSparkY=-32
				HitStep=/obj/Skills/Queue/Light_Rush2
				verb/Light_Rush()
					set category="Skills"
					usr.SetQueue(src)
			Light_Rush2
				DamageMult=0.5
				AccuracyMult=25
				Duration=3
				Warp=10
				Projectile="/obj/Skills/Projectile/RushBlast"
			Burst_Combination
				NewCost=TIER_1_COST
				NewCopyable=2
				name="Burst Combination"
				SkillCost=80
				Copyable=3
				DamageMult=0.4
				MenuIcon="BurstCombination"
				StrScaling=0.5
				ForScaling=0.5
				AccuracyMult = 1.175
				Duration=5
				Combo=10
				BankedRelease=1
				Projectile="/obj/Skills/Projectile/BurstBlast"
				ProjectileCount=1
				Cooldown=5
				EnergyCost=1
				IconLock=1
				HitSparkIcon='Hit Effect Satsui.dmi'
				HitSparkX=-32
				HitSparkY=-32
				verb/Burst_Combination()
					set category="Skills"
					usr.SetQueue(src)

			Sword_Clinch
				SkillCost=TIER_1_COST
				Copyable=2
				DamageMult=2.4
				AccuracyMult = 1.15
				Instinct=2
				Grapple=1
				KBMult=0.001
				MenuIcon="SwordClinch"
				Warp=3
				Crippling=6
				NeedsSword = 1
				Duration=5
				Cooldown=5
				EnergyCost=1
				Disarm=1
				HitMessage="secures their opposition with their blade!"
				verb/Sword_Clinch()
					set category="Skills"
					usr.SetQueue(src)