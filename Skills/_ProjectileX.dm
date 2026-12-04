

obj
	Skills
		var/NewCost // we will do this the hard way.
		var/NewCopyable // sigh
		Projectile
			BaseStatDefault="FOR"

			proc
				EdgeOfMapProjectile()
					var/turf/t=get_step(src, src.dir)
					if(!t)
						return 1
					if(t.x==0||t.y==0||t.z==0)
						return 1
					if(t)
						if(istype(t, /turf/Special/Blank))
							return 1
					return 0
			adjust(mob/p)
			proc/Trigger(mob/p, Override = 0)
				adjust(p)
				if(Using || cooldown_remaining)
					return FALSE
				var/aaa = p.UseProjectile(src, noGCD = TRUE)
				return aaa
			layer=EFFECTS_LAYER
			Distance=10
			Cooldown=0.5
			Speed=0.5
			pixel_x=0
			pixel_y=0
			var
				CorruptionGain
				RuinOnHit

				FoxFire
				while_warping = FALSE
				DistanceMax//This will keep the largest possible distance
				DistanceVariance=0//if you want the things to sometimes blow up early
				Area="Blast"//What type of projectile?  Blast...
				FlickBlast=1
				Radius=0//hits everything in a range...
				Homing
				HyperHoming//With this, it won't count dense objects that aren't its target as things to explode on
				HomingCharge
				HomingChargeSpent
				HomingDelay=3
				LosesHoming
				Static
				SpawnPosition
				XSpawnOffset
				YSpawnOffset
				ComboMaster
				DirOverride
				IgnoreStun

				UnarmedOnly
				StaffOnly
				StanceNeeded
				ABuffNeeded
				SBuffNeeded
				GateNeeded
				NeedsHealth//Cant use the technique before youre below x health.

				//AllOutAttack//Don't care about the drain, FINISHING MOVE...
				//HealthCost
				//WoundCost
				//EnergyCost
				//FatigueCost
				//ManaCost
				//CapacityCost
				MaimCost//Add this number of maims when completed.
				//MaimStrike// if Damage exceeds 25 / this number, maim the target

				DamageMult=1
				DamageFalloff=0
				SpreadArc=0
				NoInjury=0
				tmp/LaunchOffX=0
				tmp/LaunchOffY=0
				tmp/FlightAngle
				AccMult=1
				Deflectable=1//what do u think?
				Dodgeable=1//will replace instinct definition, since it's specific for projectiles
				Knockback//KB this many tiles on hit
				MiniDivide=0
				Divide=0
				Trail//does it leave a trail of any kind while moving?
				TrailX=0
				TrailY=0
				TrailDuration=5
				TrailSize=1
				Explode=0//again, what do u think?
				ExplodeIcon //set this and explode icon changes.
				Striking=0//Normal hitspark
				Slashing=0//Slash hitspark
				Charge
				tmp/Charging//Used to keep track of which beam you're using
				ChargeRate=1//Base for max charge, actual cap is ChargeRate * BEAM_CHARGE_CAP_MULT
				BeamTime=1200//If you want the beam to have a limited duration, used this.  0 means unlimited
				BeamTimeUsed//keeps track of how long you've used it for.
				Immediate//no charge beams
				ChainBeam//back and forth
				//IconChargeOverhead
				FadeOut=0 //makes the projectile fade out at x tiles to its end

				//icon
				//pixel x
				//pixel y
				IconLock='Blast - Basic.dmi'
				LockX=0
				LockY=0
				IconSize=1//Makes icons larger.
				IconSizeGrowTo=0//Icon size will slowly grow to this value
				IconVariance//modfies how the icon appears on generation of projectile
				ProjectileSpin=0//degrees to rotate per tick while moving (e.g. spinning weapon throw)
				Variation=8//pixelx/y offsets randomly
				BeamTailStart = 1 // scaling big fuckoff beams. check BeamSystem

				Blasts=1//Multiple blasts happen at once.
				BlastsShot=0//only used for continuous
				Delay=1//Amount of time between blasts.
				Stream//A series of blasts, which will be used as a beam.
				Continuous//Is the attack a continuous effect?
				ContinuousOn//Have you started the attack?
				MultiShot=0//Can be fired multiple times before going on CD.
				MultiShots=0//How many times have been fired.
				MultiFatigueExponent=0 //scaling exponential value
				//FocusShift
				var/FocusShifter
				var/FocusShiftType = "None"
				var/FocusShiftBoost = 1.5
				var/FocusShiftTimer = 10

				MultiHit//Single projectile hits multiple times.
				MaxMultiHit//just used to keep track of if a technique has hit yet

				//Homing Finisher, Hellzone Grenade, Checkmate, etc
				ZoneAttack//Use this to tell the computer to make it a zone attack.
				ZoneAttackX=10//How wide the area that a projectile can be created is, in both directions from the user.
				ZoneAttackY=10//How tall the area that a projectile can be created is, in both directions from the user.
				Hover//Make projectiles hover for this value before converging.
				FireFromEnemy=1//With this, the zone will be centered on the enemy you're targeting.
				FireFromSelf=0//With this, the zone will be centered on you.
				StormFall//Only go down.
				StormFallHoming = 0
				Piercing//passthrough
				PiercingBang//explode when it passes through. purely visual
				AttackReplace//triggers on melee attack facing nothing
				Cluster//I'M
				ClusterBit=0
				ClusterCount//BEING
				ClusterAdjust=1//[slightly]
				ClusterDelay//CRAY
				SurroundBurst//skill to spawn in 8 directions around impact point
				RandomPath//yolo directions
				list/FixedDirections//list of fixed directions to fire beams in simultaneously
				ExcludeFacingDir//fire in all directions EXCEPT the user's facing direction
				InstantDamageChance//percent chance per damage tick to deal flat 10% health damage
				Devour//eat other shit
				Overpowering//destroys enemy projectiles on contact, ends beams
				Stasis//icicle
				Feint//zoom!
				MortalBlow
				WarpUser//distinct from feint because this only warps if the projectile connects @___@
				WarpUserBehind//when set with WarpUser, teleports user behind target instead of random adjacent tile
				WarpUserFlashChange//when set with WarpUser, applies FlashChange (white silhouette) before and after teleport
				CounterShot//if you're bopped when charging, this will make the technique fire first

				Buster=0//if its a buster type technique, this determines the charge rate
				BusterDamage//this determines the max damage from charging
				BusterHits//this determines the max multihit from charging
				BusterRadius//if the charge is max, this is used as radius
				BusterAccuracy//this determines the max acc from charging
				BusterSize//if the charge is max, this size is used instead
				BusterStream//if the charge is max, this stream is used instead

				ProjAuraX
				ProjAuraY
				ProjAuraZ
				ProjAuraSize
				ProjAuraUnder=0
				ProjAuraTime=5

				//these are used if theyre initialized
				TempDamage
				TempHits
				TempRadius
				TempAccuracy
				TempSize
				TempStream

				//Instinct//Ignore AIS/WS
				Instant//Fire all projectiles at once

				ChargeMessage//A message to display while charging
				ChargeIcon
				ChargeIconUnder=0
				ChargeIconX=0
				ChargeIconY=0
				ChargeColor=rgb(255, 153, 51)
				TurfShift//shit that occurs on chargeup

				TurfShiftEnd //Turf Shift that occurs when the projectile ends
				TurfShiftEndSize //Circular size.

				ActiveMessage//A message to display when fired
				ActiveColor=rgb(255,0,0)

				ProjectileAfterimages = 0 //Whether this projectile leaves fading visual copies behind as it moves
				ProjectileAfterimageSpacing = 1 //Number of tiles traveled between each afterimage
				ProjectileAfterimageAlpha = 160 //Starting opacity of each afterimage, from 0 to 255
				ProjectileAfterimageDelay = 1 //Delay in deciseconds before an afterimage begins fading
				ProjectileAfterimageDuration = 8 //Time in deciseconds for an afterimage to fade completely

				GoldScatter
				Snaring
				AngelMagicCompatible
				LingeringTornado//spawn obj/leftOver/LingeringTornado on hit
				BypassTempHP=0//if 1, damage bypasses VaizardHealth and BioArmor, hitting Health directly

				ignoreBetterAim = FALSE
				Primordial=0

			skillDescription()
				..()
				if(MaimCost)
					description += "MaimCost: [MaimCost]\n"
				if(StrScaling)
					description += "Strength Damage %: [StrScaling*100]\n"
				if(ForScaling)
					description += "Force Damage %: [ForScaling*100]\n"
				if(EndEffectiveness<1)
					description += "Endurance Ignoring: [1-EndEffectiveness]%\n"
				if(Blasts)
					description += "Fires [Blasts] blast(s).\n"
				if(MultiShot)
					description += "Can be fired [MultiShot] times in a row.\n"
				if(MultiHit)
					description += "Will hit [MultiHit] times in a row if it can.\n"
				if(ZoneAttack)
					description += "Will fire blasts to hover in a [ZoneAttackX]x[ZoneAttackY] area.\n"
				if(Buster)
					description += "Charges up before firing: At max: [BusterDamage] damage. [BusterHits] hits. [BusterRadius] radius. [BusterAccuracy] accuracy. [BusterSize] size. [BusterStream] blasts.\n"
				if(FocusShifter)
					var/typeSelected
					var/autoSelectedType
					if(StrScaling > ForScaling)
						autoSelectedType = "FOR"
					else
						autoSelectedType = "STR"
					if(FocusShiftType != "None")
						typeSelected = FocusShiftType
					else
						typeSelected = autoSelectedType
					description += "Activates Focus Shift: [typeSelected] Autohits/Queue/Projectiles deal x[FocusShiftBoost] damage for [FocusShiftTimer] secs."
//Autoblasts
			Comet_Spear
				Distance=15
				DamageMult = 2
				EndEffectiveness = 1
				Dodgeable=-1
				AccMult = 5
				Speed=1
				Cooldown=4
				IconLock='Caladbolg.dmi'
				IconSize=1
				LockX=-36
				LockY=-36
				Variation=0
				ZoneAttack=1
				ZoneAttackX=2
				ZoneAttackY=2
				Homing=1
				HyperHoming=1
				Radius=1
				Variation=0
				Hover=1
				ActiveMessage="tosses their spear!"



			Oni_Giri
				AttackReplace=1
				Blasts=3
				IconLock='Air Render.dmi'
				DamageMult=0.5
				StrScaling=1
				ForScaling=0
				MultiHit=3
				Knockback=0.05
				KBMult
				AccMult = 1.175
				Distance=30
				IconSize=1.5
				Variation=8
				ZoneAttack=1
				ZoneAttackX=1
				ZoneAttackY=1
				FireFromSelf=1
				FireFromEnemy=0
				Radius=1
			Devil_Divide
				AttackReplace=1
				Blasts=1
				IconLock='BLANK.dmi'
				Radius=2
				Distance=50
				StrScaling=1
				ForScaling=0
				Charge=1
				DamageMult=0.75
				MultiHit=10
				HyperHoming=1
				AccMult = 1.25
				ZoneAttack=1
				ZoneAttackX=0
				ZoneAttackY=0
				FireFromSelf=1
				FireFromEnemy=0
			Hadoken_Effect
				AttackReplace=1
				Blasts=1
				IconLock='Hadoken.dmi'
				IconSize=3
				Radius=2
				Speed=0.5
				Distance=50
				DamageMult=1.8
				Knockback=2
				MultiHit=10
				HyperHoming=1
				AccMult = 1.25
				ZoneAttack=1
				ZoneAttackX=0
				ZoneAttackY=0
				FireFromSelf=1
				FireFromEnemy=0
				Instinct=1
////General
			DancingBlast
				AttackReplace=1
				Blasts=1
				HomingCharge=1
				RandomPath=1
				IconLock='Dancing.dmi'
				DamageMult=0.25
				AccMult=0.75
				Distance=30
				IconSize=0.5
				Variation=8
				ZoneAttack=1
				ZoneAttackX=0
				ZoneAttackY=0
				FireFromSelf=1
				FireFromEnemy=0
			Fire_Storm
				AttackReplace=1
				Blasts=1
				HomingCharge=1
				RandomPath=1
				IconLock='FireBlast.dmi'
				DamageMult=0.33
				Scorching=2
				AccMult = 1.175
				Distance=30
				IconSize=0.5
				Variation=8
				ZoneAttack=1
				ZoneAttackX=0
				ZoneAttackY=0
				FireFromSelf=1
				FireFromEnemy=0
			Phoenix_Flares
				Blasts=10
				HomingCharge=1
				RandomPath=1
				IconLock='FireBlast.dmi'
				DamageMult=0.5
				StrScaling=0.5
				ForScaling=0.5
				Scorching=2
				AccMult=0.75
				Distance=30
				IconSize=0.5
				Variation=8
				ZoneAttack=1
				ZoneAttackX=0
				ZoneAttackY=0
				FireFromSelf=0
				FireFromEnemy=1
			DancingBlast2
			RushBlast
				AttackReplace=1
				Blasts=1
				Speed=1
				Instinct=1
				Distance=10
				DamageMult=0.3
				Radius=1
				Piercing=1
				AccMult=30
				Knockback=3
				Explode=1
				ZoneAttack=1
				ZoneAttackX=0
				ZoneAttackY=0
				FireFromSelf=1
				FireFromEnemy=0
				Dodgeable=0
				Deflectable=0
				IconLock='Lightning.dmi'
				Variation=0
				GrowingLife=1
				IconSizeGrowTo=2
			BurstBlast
				AttackReplace=1
				Blasts=1
				Distance=7
				DamageMult=0.4
				AccMult=30
				Dodgeable=0
				Speed=0
				InstantTravel=1
				LaunchForward=11.5
				LaunchUp=0.5
				Knockback=0
				Deflectable=0
				Piercing=1
				IconLock=ENERGYFX_HIT_BURSTBLAST
				Trail='Trail - Death.dmi'
				TrailSize=1.4
				Variation=4
			Thundara
				Copyable=0
				ZoneAttack=1
				Distance=16
				Blasts=1
				Charge=1
				DamageMult=0.2
				AccMult=1.5
				ForScaling=1
				Homing=1
				Explode=1
				ZoneAttackX=8
				ZoneAttackY=8
				Deflectable = 1
				ForScaling=1
				Hover=5
				IconLock='lighting_proj.dmi'
				LockX=-12
				LockY=-12
				IconSize=0.5
				Variation=8
				Cooldown=15
				adjust(mob/p)
					DamageMult = 0.05 + p.getTotalMagicLevel()/150 + p.Potential/200
					Blasts = clamp(p.getTotalMagicLevel() + p.Potential/25, 3, 15)


			Blizzara
				Distance=8
				AccMult=1.3
				DamageMult=0.1
				Blasts=10
				Delay=0.25
				Speed = 2
				Stream=-1
				Cooldown=15
				Deflectable = 1
				Homing=1
				LosesHoming=3
				IconLock='SnowBurst2.dmi'
				IconSize=0.7
				Variation=64
				adjust(mob/p)
					DamageMult = 2 + p.getTotalMagicLevel()/10 + p.Potential/25
					Blasts = 10 + clamp(p.getTotalMagicLevel() + p.Potential/10, 5, 30)
					DamageMult/=Blasts

			Kick_Blast
				Copyable=0
				Distance=12
				DamageMult=0.5
				AccMult = 1.25
				Radius=1
				Homing=1
				HomingCharge=3
				HomingDelay=1
				FireFromSelf=1
				FireFromEnemy=0
				MultiHit=2
				Knockback=0
				Cooldown=15
				IconSize=1
				Variation=0
				IconLock='Air Render.dmi'
				adjust(mob/p)
					DamageMult = (0.3 + p.Potential /100) * 0.6
					Blasts = min(1 + (round(p.Potential / 25)), 2)



			Murder_Music
				AttackReplace=1
				ZoneAttack=1
				Distance=30
				StrScaling=1
				ForScaling=1
				Crippling=0.5
				Blasts=5
				DamageMult=0.5
				HyperHoming=1
				AccMult=2
				Homing=1
				HomingCharge=3
				HomingDelay=1
				Striking=1
				Instinct=1
				ZoneAttackX=5
				ZoneAttackY=5
				FireFromEnemy=0
				FireFromSelf=1
				Hover=5
				IconLock='CheckmateKnives.dmi'
				Variation=8
				FlickBlast=0
				Cooldown=4
			Warsong
				AttackReplace=1
				Distance=30
				StrScaling=1
				ForScaling=1
				Crippling=1
				Blasts=1
				DamageMult=0.75
				HyperHoming=1
				AccMult=2
				Homing=1
				HomingCharge=1
				HomingDelay=5
				Piercing=1
				Striking=1
				Instinct=1
				IconLock='Arrow - Flare.dmi'
				IconSize=1
				Trail='Trail - Flare.dmi'
				TrailSize=1
				Variation=4
				FlickBlast=0
			Warsong_Finale
				Distance=50
				ZoneAttack=1
				ZoneAttackX=10
				ZoneAttackY=10
				FireFromSelf=0
				FireFromEnemy=1
				Hover=10
				StrScaling=1
				ForScaling=1
				Blasts=20
				DamageMult=0.5
				HyperHoming=1
				AccMult = 1.25
				Homing=1
				HomingCharge=3
				HomingDelay=5
				Piercing=1
				Striking=1
				Instinct=1
				IconLock='Arrow - Flare.dmi'
				IconSize=1
				Trail='Trail - Flare.dmi'
				TrailSize=1
				Variation=4
				FlickBlast=0
			East_Gust
				IconLock='Boosting Winds.dmi'
				IconSize=2
				Dodgeable=-1
				Radius=1
				Striking=1
				ZoneAttack=1
				ZoneAttackX=0
				ZoneAttackY=0
				FireFromSelf=1
				FireFromEnemy=0
				Variation=0
				StrScaling=1
				ForScaling=1
				EndEffectiveness=1
				Knockback=1
				MultiHit=5
				DamageMult=0.5
				AccMult = 1.25
				Deflectable=0
				Distance=10
				Instinct=2
			Hundred_Knives
			Senbon
			Cluster_Bits
				ClusterBit=1
				Distance=30
				Radius=0
				DamageMult=1
				RandomPath=1
				HomingCharge=1
				HyperHoming=1
				AccMult=1
				Explode=1
				Variation=0
				IconLock='Blast - Basic.dmi'
			Kienzan_Bits
				ClusterBit=1
				Distance=50
				DamageMult=5
				Deflectable=0
				IconLock='Kienzan.dmi'
				LockX=0
				LockY=0
				RandomPath=1
				HomingCharge=1
				LosesHoming=10
				Slashing=1
				Piercing=1
				Variation=0
				MaimStrike=1.25//If damage > 20%, maim target
			Chemical_Bits
				ClusterBit=1
				Distance=10
				DamageMult=1
				Speed=2
				Deflectable=0
				IconLock='PoisonGas.dmi'
				LockX=-16
				LockY=-16
				IconSize=1.5
				IconVariance=4
				RandomPath=2
				Piercing=1
				HomingCharge=1
				LosesHoming=3
				Variation=0
				Toxic=1
			Raijin_Surge
				ClusterBit=1
				Distance=5
				DamageMult=0
				Speed=1
				Piercing=1
				Dodgeable=0
				IconLock='Blast - Basic.dmi'
				Variation=0
				Cluster=new/obj/Skills/Projectile/Raijin_Surge_Return
				ClusterCount=1
				ClusterAdjust=1
			Raijin_Surge_Return
				ClusterBit=1
				Distance=30
				DamageMult=3
				Homing=5
				HyperHoming=1
				Hover=30
				Dodgeable=0
				Explode=1
				IconLock='Blast - Basic.dmi'
				Variation=0

////Keyblade
			Wisdom_Form_Blast
				Radius=0
				DamageMult=1
				AttackReplace=1
				AccMult=1
				Blasts=5
				Homing=10
				HyperHoming=1
				IconLock='Dancing.dmi'
				Variation=6
				Cooldown = 2
				//No verb because it is created manually.
			Rock_Bits
				Distance=30
				Radius=0
				DamageMult=1
				ZoneAttack=1
				ZoneAttackX=3
				ZoneAttackY=3
				FireFromSelf=0
				FireFromEnemy=1
				HomingCharge=1
				HyperHoming=1
				Speed=2
				AccMult = 1.175
				IconLock='Boulder Normal.dmi'
				IconSize=0.25
				LockX=-36
				LockY=-36
				Variation=8
				Striking=1
				StrScaling=1
				ForScaling=0
////Magic Shit
			Aether_Arrow
				Radius=0
				DamageMult=0.25
				AccMult=0.5
				StrScaling=0.5
				ForScaling=0.5
				EndEffectiveness=1
				Distance=30
				AttackReplace=1
				Striking=1
				Blasts=5
				IconLock='Arrow - Spirit.dmi'
				Variation=48
				Radius=1
			//	Cooldown = 0.25
			Sagittarius_Arrow
				DamageMult=1
				AccMult=1
				StrScaling=0.5
				ForScaling=0.5
				EndEffectiveness=1
				Distance=30
				AttackReplace=1
				Striking=1
				Blasts=5
				IconLock='LightImpulse.dmi'
				LockX=-32
				LockY=-32
				Trail='LightImpulseTrail.dmi'
				TrailDuration=1
				TrailSize=0.75
				Cooldown = 2
			Staff_Projectile
				Radius=0
				DamageMult=1
				AccMult=1
				ForScaling=1
				EndEffectiveness=1
				Distance=30
				AttackReplace=1
				Striking=1
				Blasts=2
				IconLock='Blast - Small.dmi'
				Variation=48
				Radius=1
				Cooldown = 4
			Fenrir
				NoTransplant=1
				Cooldown=60
				Distance=100
				DamageMult=0.25
				Blasts=40
				Dodgeable=-1
				Stunner=1
				Knockback=1
				Delay=0.5
				IconLock='Blast - Rapid.dmi'
				IconSize=0.5
				Variation=8
				Striking=1
				Charge=1
				ChargeMessage="invokes Bolverk's Zero Gun form: Fenrir!"
				Stunner=3;
				ComboMaster=1;
				ManaCost=10;
				verb/Fenrir()
					set category="Skills"
					set name="Zero Gun: Fenrir"
					usr.UseProjectile(src)
			Thor
				NoTransplant=1
				Cooldown=150
				Distance=150
				DamageMult=15
				Blasts=1
				Radius=1
				Dodgeable=0
				Homing=1
				LosesHoming=3
				Variation=0
				Knockback=10
				Explode=3
				IconLock='MissileSmall.dmi'
				IconSize=2
				Charge=1
				ChargeMessage="invokes Bolverk's Zero Gun form: Thor!"
				ManaCost=25;
				verb/Thor()
					set category="Skills"
					set name="Zero Gun: Thor"
					usr.UseProjectile(src)
////Cybernetics
			Machine_Gun_Burst
				DamageMult=0.55
				Radius=1
				AttackReplace=1
				AccMult=1
				Blasts=10
				IconLock='BlastTracer.dmi'
				Variation=48
			Homing_Ray_Missiles
				AttackReplace=1
				Variation=8
				RandomPath=1
				Delay=0
				Distance=40
				Explode=2
				DamageMult=3.5
				AccMult=1
				Blasts=2
				LosesHoming=3
				HomingCharge=1
				IconLock='MissileSmall.dmi'
				IconSize=2
			Plasma_Cannon
				AttackReplace=1
				Radius=1
				Distance=50
				DamageMult=4
				AccMult = 1.15
				Speed=0
				Piercing=1
				Variation=0
				Trail='TrailFire.dmi'
				TrailSize=2
			Cyberize
				Rocket_Punch
					Distance=10
					DamageMult=9
					AccMult = 1.25
					Knockback=5
					Deflectable=1
					StrScaling=1
					ForScaling=1
					EndEffectiveness=1
					Homing=1
					Explode=2
					IconLock='RocketPunch.dmi'
					IconSize=0.3
					Variation=0
					Cooldown=120
					ManaCost=5
					verb/Rocket_Punch()
						set category="Skills"
						usr.UseProjectile(src)
			Gear
				Plasma_Blaster
					DamageMult=1
					StrScaling=0.5
					ForScaling=0.5
					EndEffectiveness=1
					Distance=20
					Knockback=2
					IconLock='Blast - Charged.dmi'
					LockX=-12
					LockY=-12
					IconSize=0.3
					Variation=0
					Cooldown=5
					verb/Plasma_Blaster()
						set category="Skills"
						usr.UseProjectile(src)
				Plasma_Rifle
					Variation=8
					IconLock='BlastTracer.dmi'
					Blasts=5
					Distance=30
					DamageMult=0.15
					EndEffectiveness=1
					AccMult=0.33
					Paralyzing=0.2
					Homing=1
					LosesHoming=3
					MultiShot=3
					Cooldown=5
					verb/Plasma_Rifle()
						set category="Skills"
						usr.UseProjectile(src)
				Plasma_Gatling
					Continuous=1
					Charge=1.5
					Variation=8
					IconLock='BlastTracer.dmi'
					Distance=30
					DamageMult=0.2
					EndEffectiveness=1
					AccMult=0.2
					Paralyzing=0.3
					Blasts=30
					Cooldown=60
					ChargeMessage="revs up their Plasma Gatling!!"
					verb/Plasma_Gatling()
						set category="Skills"
						usr.UseProjectile(src)
				Missile_Launcher
					ZoneAttack=1
					ZoneAttackX=2
					ZoneAttackY=2
					FireFromSelf=1
					FireFromEnemy=0
					RandomPath=1
					Delay=1
					Distance=40
					Explode=1
					DamageMult=0.35
					StrScaling=0.5
					ForScaling=0.5
					EndEffectiveness=1
					AccMult=2
					Blasts=20
					LosesHoming=3
					HomingCharge=10
					IconLock='MissileSmall.dmi'
					IconSize=0.9
					Variation=8
					Cooldown=60
					verb/Missile_Launcher()
						set category="Skills"
						usr.UseProjectile(src)
				Chemical_Mortar
					Variation=0
					Cooldown=60
					Distance=200
					Explode=3
					DamageMult=4.5
					StrScaling=0.5
					ForScaling=0.5
					EndEffectiveness=1
					AccMult = 1.15
					LosesHoming=3
					HomingCharge=10
					IconLock='MissileSmall.dmi'
					IconSize=1.5
					Cluster=new/obj/Skills/Projectile/Chemical_Bits
					ClusterCount=4
					ClusterAdjust=0
					TrueToxic=10
					verb/Chemical_Mortar()
						set category="Skills"
						usr.UseProjectile(src)
				Ultra_Laser
				//	ManaCost=5
					Charge = 1.5
					Delay = 0.5
					Distance = 40
					Explode = 1
					DamageMult = 15
					StrScaling = 0.25
					ForScaling = 0.75
					EndEffectiveness = 0.65
					AccMult = 1.5
					Cooldown = 120
					IconLock='BlastTracer.dmi'
					HomingCharge = 10
					LosesHoming = 3
					verb/Ultra_Laser()
						set category="Skills"
						usr.UseProjectile(src)
				Missile_Massacre
				//	ManaCost=6
					Cooldown=45
					ZoneAttack=1
					ZoneAttackX=8
					ZoneAttackY=8
					FireFromEnemy=0
					FireFromSelf=1
					RandomPath=1
					Speed = 0.75
					Distance=30
					DamageMult=0.5
					StrScaling=0.35
					ForScaling=0.65
					EndEffectiveness=0.75
					AccMult = 1.15
					Blasts=25
					Delay=0
					LosesHoming=3
					HomingCharge=10
					IconLock='BlastTracer.dmi'
					IconSize=0.5
					verb/Missile_Massacre()
						set category="Skills"
						usr.UseProjectile(src)
				Integrated
					Integrated=1
					Integrated_Plasma_Blaster
						DamageMult=1
						StrScaling=0.5
						ForScaling=0.5
						EndEffectiveness=1
						Distance=20
						Knockback=2
						IconLock='Blast - Charged.dmi'
						LockX=-12
						LockY=-12
						IconSize=0.3
						Variation=0
						Cooldown=5
						verb/Plasma_Blaster()
							set category="Skills"
							usr.UseProjectile(src)
					Integrated_Plasma_Rifle
						Variation=8
						IconLock='BlastTracer.dmi'
						Blasts=5
						Distance=30
						DamageMult=0.3
						EndEffectiveness=1
						AccMult=0.2
						Paralyzing=0.2
						Homing=1
						LosesHoming=3
						MultiShot=3
						Cooldown=5
						verb/Plasma_Rifle()
							set category="Skills"
							usr.UseProjectile(src)
					Integrated_Plasma_Gatling
						Continuous=1
						Charge=1.5
						Delay=0.5
						Variation=8
						IconLock='BlastTracer.dmi'
						DamageMult=0.2
						EndEffectiveness=1
						AccMult=0.3
						Paralyzing=0.2
						Cooldown=60
						Blasts=30
						ChargeMessage="revs up their Plasma Gatling!!"
						verb/Plasma_Gatling()
							set category="Skills"
							usr.UseProjectile(src)
					Integrated_Missile_Launcher
						Variation=8
						Cooldown=60
						ZoneAttack=1
						ZoneAttackX=2
						ZoneAttackY=2
						FireFromSelf=1
						FireFromEnemy=0
						RandomPath=1
						Delay=1
						Distance=40
						Explode=1
						DamageMult=0.5
						StrScaling=0.5
						ForScaling=0.5
						EndEffectiveness=1
						AccMult=2
						Blasts=20
						LosesHoming=3
						HomingCharge=10
						IconLock='MissileSmall.dmi'
						IconSize=0.9
						verb/Missile_Launcher()
							set category="Skills"
							usr.UseProjectile(src)
					Integrated_Chemical_Mortar
						Variation=0
						Cooldown=60
						Distance=200
						Explode=3
						DamageMult=4.5
						StrScaling=0.5
						ForScaling=0.5
						EndEffectiveness=1
						AccMult = 1.15
						LosesHoming=3
						HomingCharge=10
						IconLock='MissileSmall.dmi'
						IconSize=1.5
						Cluster=new/obj/Skills/Projectile/Chemical_Bits
						ClusterCount=4
						ClusterAdjust=0
						Toxic=4
						verb/Chemical_Mortar()
							set category="Skills"
							usr.UseProjectile(src)
					Integrated_Ultra_Laser
					//	ManaCost=5
						Charge = 1.5
						Delay = 0.5
						Distance = 40
						Explode = 1
						DamageMult = 15
						StrScaling = 0.25
						ForScaling = 0.75
						EndEffectiveness = 0.65
						AccMult = 1.5
						Cooldown = 120
						IconLock='BlastTracer.dmi'
						HomingCharge = 10
						LosesHoming = 3
						verb/Ultra_Laser()
							set category="Skills"
							usr.UseProjectile(src)
					Integrated_Missile_Massacre
					//	ManaCost=6
						Cooldown=45
						ZoneAttack=1
						ZoneAttackX=8
						ZoneAttackY=8
						FireFromEnemy=0
						FireFromSelf=1
						RandomPath=1
						Speed = 0.75
						Distance=30
						DamageMult=0.5
						StrScaling=0.35
						ForScaling=0.65
						EndEffectiveness=0.75
						AccMult = 1.15
						Blasts=25
						Delay=0
						LosesHoming=3
						HomingCharge=10
						IconLock='BlastTracer.dmi'
						IconSize=0.5
						verb/Missile_Massacre()
							set category="Skills"
							usr.UseProjectile(src)
				Installed
					Giga_Laser
						ManaCost=8
						Charge = 1.5
						Delay = 0.5
						Distance = 40
						Explode = 1
						DamageMult = 8
						StrScaling = 0.25
						ForScaling = 0.75
						EndEffectiveness = 0.65
						AccMult = 1.5
						Cooldown = 30
						IconLock='BlastTracer.dmi'
						HomingCharge = 10
						LosesHoming = 3
						verb/Giga_Laser()
							set category="Mecha"
							usr.UseProjectile(src)

					Missle_Onslaught
						ManaCost=2
						Variation=8
						Cooldown=8
						ZoneAttack=1
						ZoneAttackX=5
						ZoneAttackY=5
						FireFromSelf=1
						FireFromEnemy=0
						RandomPath=1
						Speed = 1.25
						Distance=15
						Explode=1
						DamageMult=0.1
						StrScaling=0.5
						ForScaling=0.5
						EndEffectiveness=1
						AccMult=2
						Blasts=20
						Delay=0
						// LosesHoming=3
						// HomingCharge=10
						IconLock='MissileSmall.dmi'
						IconSize=0.85
						verb/Missile_Onslaught()
							set category="Mecha"
							usr.UseProjectile(src)
					Laser_Circus
						ManaCost=2
						Cooldown=10
						ZoneAttack=1
						ZoneAttackX=8
						ZoneAttackY=8
						FireFromEnemy=0
						FireFromSelf=1
						RandomPath=1
						Speed = 0.75
						Distance=30
						DamageMult=0.1
						StrScaling=0.35
						ForScaling=0.65
						EndEffectiveness=0.75
						AccMult = 1.15
						Blasts=25
						Delay=0
						IconLock='BlastTracer.dmi'
						IconSize=0.5
						verb/Laser_Circus()
							set category="Mecha"
							usr.UseProjectile(src)




					Installed_Plasma_Gatling
						ManaCost=5
						Continuous=1
						Charge=0.5
						Delay=0.5
						Variation=8
						IconLock='BlastTracer.dmi'
						DamageMult=0.25
						StrScaling=0.5
						ForScaling=0.5
						EndEffectiveness=1
						AccMult=0.75
						Paralyzing=0.2
						Cooldown=25
						Blasts=30
						ChargeMessage="revs up their Plasma Gatling!!"
						verb/Plasma_Gatling()
							set category="Mecha"
							usr.UseProjectile(src)
					Installed_Missile_Launcher
						ManaCost=3
						Variation=8
						Cooldown=15
						ZoneAttack=1
						ZoneAttackX=2
						ZoneAttackY=2
						FireFromSelf=1
						FireFromEnemy=0
						RandomPath=1
						Delay=1
						Distance=40
						Explode=1
						DamageMult=0.2
						StrScaling=0.5
						ForScaling=0.5
						EndEffectiveness=1
						AccMult=2
						Blasts=20
						LosesHoming=3
						HomingCharge=10
						IconLock='MissileSmall.dmi'
						IconSize=0.9
						verb/Missile_Launcher()
							set category="Mecha"
							usr.UseProjectile(src)


//Skill Tree

////UNIVERSAL
//T1 has damage mult 1.5 - 2.5
			Blast
				SkillCost=40
				Copyable=1
				Distance=15
				DamageMult=0.5
				AccMult=2
				MultiShot=3
				EnergyCost=1
				Homing=1
				LosesHoming=3
				IconLock='Blast - Basic.dmi'
				Cooldown=30
				verb/Blast()
					set category="Skills"
					usr.UseProjectile(src)
			Rapid_Barrage
				LaunchForward=-20.5
				LaunchUp=0.5
				NewCost = TIER_3_COST
				NewCopyable = 4
				SkillCost=40
				Copyable=2
				Distance=20
				MenuIcon="RapidBarrage"
				AccMult=0.7
				DamageMult=0.2
				Blasts=25
				Delay=0.75
				Stream=-1
				EnergyCost=3
				Cooldown=12
				Deflectable = 1
				IconLock=ENERGYFX_HIT_RAPID_BARRAGE
				IconSize=0.7
				Variation=16
				verb/Rapid_Barrage()
					set category="Skills"
					usr.UseProjectile(src)
			Straight_Siege
				NewCost = TIER_2_COST
				NewCopyable = 3
				SkillCost=40
				Copyable=2
				Distance=15
				MenuIcon="StraightSiege"
				AccMult=0.75
				DamageMult=0.2
				Speed=1
				LaunchForward=-20.5
				LaunchUp=0.5
				Knockback=0
				KBRamp=0.35
				Blasts=15
				Continuous=1
				EnergyCost=2
				IconLock=ENERGYFX_HIT_STRAIGHT_SIEGE
				Cooldown=8
				Variation=24
				verb/Straight_Siege()
					set category="Skills"
					usr.UseProjectile(src)
			Flare_Wave
				LaunchForward=-20.5
				LaunchUp=0.5
				SkillCost=TIER_1_COST
				Copyable=2
				Distance=25
				FocusShifter=1
				FocusShiftBoost=1.5
				MenuIcon="FlareWave"
				DamageMult=2.35
				Knockback=3
				Radius=2
				NoGCD=1
				EnergyCost=1
				IconLock=ENERGYFX_HIT_FLARE_WAVE
				LockX=-50
				LockY=-50
				IconSize=0.5
				Cooldown=6
				Variation=0
				MaxCharges=3
				Charges=3
				ChargeRefresh=6
				verb/Flare_Wave()
					set category="Skills"
					usr.UseProjectile(src)
			Death_Beam
				SkillCost=TIER_1_COST
				Copyable=2
				Distance=20
				DamageMult=1.9
				AccMult=2
				Crippling=3
				MenuIcon="DeathBeam"
				FocusShifter=1
				FocusShiftBoost=1.5
				Speed=0
				InstantTravel=1
				Charge=0.1
				LaunchForward=-20.5
				LaunchUp=0.5
				Knockback=0.001
				Deflectable=1
				IconLock=ENERGYFX_HIT_DEATH_BEAM
				IconSize=1
				Trail='Trail - Death.dmi'
				TrailSize=1
				Cooldown=5
				EnergyCost=1
				Variation=4
				NoGCD=1
				var/tmp/dt_window = 0
				verb/Death_Beam()
					set category="Skills"
					if(usr.Target && ismob(usr.Target))
						var/mob/T = usr.Target
						BlockEffectiveness = T.RecentSkillHitBy(usr, src.type, 70) ? 0 : 1
					else
						BlockEffectiveness = 1
					if(Using && dt_window > world.time)
						dt_window = 0
						var/sv_rem = cooldown_remaining
						var/sv_start = cooldown_start
						var/sv_wt = cooldown_start_wt
						var/sv_full = cooldown_full
						Using = 0
						cooldown_remaining = 0
						cooldown_start = 0
						cooldown_start_wt = 0
						cooldown_full = 0
						if(!usr.UseProjectile(src, noGCD = TRUE))
							Using = 1
							cooldown_remaining = sv_rem
							cooldown_start = sv_start
							cooldown_start_wt = sv_wt
							cooldown_full = sv_full
						return
					if(!Using && !cooldown_remaining)
						dt_window = world.time + 20
					usr.UseProjectile(src)

			Charge
				SkillCost=40
				Copyable=1
				Distance=30
				DamageMult=3
				AccMult = 1.15
				Homing=1
				Explode=1
				LosesHoming=3
				Charge=0.25
				EnergyCost=4
				Cooldown=30
				IconLock='Blast - Charged.dmi'
				LockX=-12
				LockY=-12
				IconSize=0.7
				Variation=0
				verb/Charge()
					set category="Skills"
					usr.UseProjectile(src)
			Spirit_Ball
				NewCost = TIER_3_COST
				NewCopyable = 4
				SkillCost=40
				Copyable=2
				Distance=30
				MenuIcon="SpiritBall"
				DamageMult=0.95
				Blasts=3
				AccMult=2
				Launcher=4
				Piercing=1
				Striking=1
				Homing=1
				HyperHoming=1
				HomingCharge=3
				HomingDelay=0.5
				EnergyCost=3
				Delay=3
				Speed=1
				IconChargeOverhead=1
				Hover=2
				Explode=1
				Cooldown=12
				IconLock=ENERGYFX_HIT_SPIRIT_BALL
				LockX=9
				LockY=9
				Variation=0
				verb/Spirit_Ball()
					set category="Skills"
					usr.UseProjectile(src)
			Crash_Burst
				NewCost = TIER_3_COST
				NewCopyable = 4
				SkillCost=40
				Copyable=2
				ZoneAttack=1
				StormFallHoming=1
				EnergyCost=3
				Distance=24
				DropDistance=22
				Blasts=20
				MenuIcon="CrashBurst"
				Charge=1
				DamageMult=0.25
				AccMult=0.8
				Homing=1
				Explode=1
				ZoneAttackX=5
				ZoneAttackY=5
				Deflectable = 1
				Hover=10
				StormFall=1
				IconLock=ENERGYFX_HIT_CRASH_BURST
				LockX=-12
				LockY=-12
				IconSize=0.75
				Variation=4
				Cooldown=12
				verb/Crash_Burst()
					set category="Skills"
					usr.UseProjectile(src)
			Dragon_Nova
				SkillCost=TIER_1_COST
				Copyable=2
				Distance=50
				DamageMult=0.6
				MultiHit=3
				AccMult=25
				Radius=2
				Charge=0.5
				MenuIcon="DragonNova"
				Knockback=1
				Explode=2
				EnergyCost=1
				Cooldown=5
				IconLock=ENERGYFX_HIT_DRAGON_NOVA
				LockX=-18
				LockY=-18
				IconChargeOverhead=1
				IconSize=0.05
				IconSizeGrowTo=1
				Variation=0
				verb/Dragon_Nova()
					set category="Skills"
					usr.UseProjectile(src)
			Kienzan
				SkillCost=TIER_1_COST
				Copyable=2
				Distance=50
				DamageMult=1.5 // this shit ass, if u land it u deserve to do damage
				ComboMaster=1
				EnergyCost=1
				Deflectable=0
				FocusShifter=1
				FocusShiftBoost=1.5
				Charge=0.5
				IconChargeOverhead=1
				IconLock='Kienzan.dmi'
				LockX=0
				MenuIcon="Kienzan"
				LockY=0
				IconSize=0.1
				IconSizeGrowTo=2
				Cooldown=5
				Slashing=1
				Piercing=1
				Variation=0
				MortalBlow=0.25//If damage > 12.5%, maim
				verb/Kienzan()
					set category="Skills"
					usr.UseProjectile(src)
			Sudden_Storm
				LaunchForward=11.5
				LaunchUp=0.5
				NewCost = TIER_3_COST
				NewCopyable = 4
				SkillCost=90
				Copyable=3
				Blasts=10
				MenuIcon="SuddenStorm"
				HomingCharge=1
				RandomPath=1
				IconLock=ENERGYFX_HIT_SUDDEN_STORM
				DamageMult=0.45
				AccMult = 1.15
				Distance=25
				IconSize=0.5
				Variation=8
				ZoneAttack=1
				ZoneAttackX=0
				ZoneAttackY=0
				HyperHoming=1
				FireFromSelf=1
				FireFromEnemy=0
				Cooldown=12
				EnergyCost=3
				verb/Sudden_Storm()
					set category="Skills"
					usr.UseProjectile(src)
			Warp_Strike
				LaunchForward=-20.5
				LaunchUp=0.5
				NewCost = TIER_1_COST
				NewCopyable = 2
				SkillCost=TIER_1_COST
				Copyable=3
				Charge=0.5
				MenuIcon="WarpStrike"
				IconLock=ENERGYFX_HIT_WARP_STRIKE
				Variation=4
				Distance=20
				Stunner=0.8
				Deflectable = FALSE
				DamageMult=1
				WarpUser=1
				FollowUp="/obj/Skills/AutoHit/Warp_Storm"
				FollowUpDelay=-1
				Cooldown=5
				EnergyCost=1
				verb/Warp_Strike()
					set category="Skills"
					usr.UseProjectile(src)
			Energy_Bomb
				SkillCost=80
				Copyable=2
				DamageMult=5
				Knockback=5
				Radius=1
				AccMult=50
				Deflectable=0
				Static=1
				Distance=100
				IconSize=1.5
				IconLock='Blast31.dmi'
				LockX=0
				LockY=0
				FireFromSelf=1
				FireFromEnemy=0
				Cooldown=60
				Explode=2
				EnergyCost=2.5
				verb/Energy_Bomb()
					set category="Skills"
					usr.UseProjectile(src)
			Energy_Minefield
				NewCost = TIER_1_COST
				NewCopyable = 2
				SkillCost=80
				Copyable=3
				Blasts=12
				DamageMult=0.25
				Radius=1
				AccMult=3
				Deflectable=0
				Static=1
				MenuIcon="EnergyMinefield"
				Distance=100
				IconLock=ENERGYFX_HIT_ENERGY_MINEFIELD
				LockX=0
				LockY=0
				ZoneAttack=1
				ZoneAttackX=4
				ZoneAttackY=4
				Hover=24
				FireFromSelf=1
				FireFromEnemy=0
				Cooldown=5
				Explode=1
				EnergyCost=1
				verb/Energy_Minefield()
					set category="Skills"
					if(!Using)
						FireFromEnemy = 0
						FireFromSelf = 1
						ZoneAttackX=4
						ZoneAttackY=4
					usr.UseProjectile(src)
				verb/Energy_Minefield_Target()
					set category="Skills"
					if(!Using)
						FireFromEnemy = 1
						FireFromSelf = 0
						ZoneAttackX=5
						ZoneAttackY=5
					usr.UseProjectile(src)
			Tracking_Bomb
				NewCost = TIER_3_COST
				NewCopyable = 4
				SkillCost=80
				Copyable=3
				MenuIcon="TrackingBomb"
				DamageMult=3.1
				Knockback=5
				Radius=1
				AccMult=50
				Deflectable=0
				Speed=1.5
				RandomPath=2
				LosesHoming=9
				HomingCharge=100
				Distance=100
				IconLock=ENERGYFX_HIT_TRACKING_BOMB
				LockX=9
				LockY=9
				IconChargeOverhead=1
				Hover=2.5
				IconSize=3
				IconSizeGrowTo=1
				Cooldown=12
				Explode=3
				EnergyCost=3
				verb/Tracking_Bomb()
					set category="Skills"
					usr.UseProjectile(src)
			Stealth_Bomb
				SkillCost=TIER_2_COST
				Copyable=3
				DamageMult=3.05
				Knockback=3
				Radius=1
				AccMult=2
				Deflectable=0
				Speed=1
				MenuIcon="StealthBomb"
				Static=1
				MultiHit=1
				ignoreBetterAim=TRUE
				Distance=600
				IconLock='BLANK.dmi'
				LockX=0
				LockY=0
				IconChargeOverhead=1
				IconSize=3
				IconSizeGrowTo=1
				Cooldown=8
				Explode=3
				EnergyCost=2
				Hover=10
				ContactFuse=1
				verb/Stealth_Bomb()
					set category="Skills"
					usr.UseProjectile(src)
			Pillar_Bomb
				SkillCost=TIER_2_COST
				Copyable=3
				Launcher=3
				DamageMult=2.85
				Knockback=0
				AccMult=50
				FocusShifter=1
				FocusShiftBoost=1.5
				Deflectable=0
				Static=1
				Radius=1
				MultiHit=1
				ignoreBetterAim=TRUE
				Speed=1
				Distance=600
				Hover=10
				MenuIcon="PillarBomb"
				IconLock=ENERGYFX_HIT_PILLAR_BOMB
				LockX=10
				LockY=10
				IconChargeOverhead=1
				IconSize=3
				IconSizeGrowTo=1
				Cooldown=8
				Explode=2
				EnergyCost=2
				ContactFuse=1
				verb/Pillar_Bomb()
					set category="Skills"
					usr.UseProjectile(src)

//T3 is further down, in Beams.

//T4 gets damage mult 4 - 6.
			GunKataShot //BIG SHOT mechanic coming sooner or later
				Buster=0//rate that blast charges
				DamageMult=0.5
				BusterDamage=0//max damage when fully charged
				BusterRadius=1//max radius from charging
				AccMult=4
				BusterAccuracy=10
				BusterSize=2//purely aesthetic
				Knockback=0
			//	Explode=2
				EnergyCost=0
				Cooldown=0
				IconLock='Blast - Small.dmi'
				LockX=0
				LockY=0
				Cooldown=0.15
			SmallLemonThing //BIG SHOT mechanic coming sooner or later
				Buster=0//rate that blast charges
				DamageMult=1
				BusterDamage=0//max damage when fully charged
				BusterRadius=1//max radius from charging
				AccMult=1//2.5
				BusterAccuracy=10
				BusterSize=2//purely aesthetic
				Knockback=0
			//	Explode=2
				EnergyCost=0
				Cooldown=0
				IconLock='Blast12.dmi'
				LockX=0
				LockY=0
				Cooldown=0.15
				Variation=0
			BIG_SHOT //It pulls the strings and makes them ring
				Buster=0//rate that blast charges
				DamageMult=7.5
				BusterDamage=0//max damage when fully charged
				MultiHit=3
				BusterRadius=1//max radius from charging
				AccMult=2.5
				BusterAccuracy=10
				BusterSize=2//purely aesthetic
				Knockback=0
				Explode=2
				EnergyCost=0
				Cooldown=0
				IconLock='Blast12.dmi'
				LockX=0
				LockY=0
				Variation=0
			Power_Buster
				Copyable=4
				SkillCost=TIER_4_COST
				Buster=0//rate that blast charges
				DamageMult=4
				BusterDamage=0//max damage when fully charged
				MultiHit=3
				BusterRadius=1//max radius from charging
				AccMult=2.5
				BusterAccuracy=10
				BusterSize=2//purely aesthetic
				Knockback=1
				Explode=2
				EnergyCost=2.5
				Cooldown=120
				IconLock='Blast12.dmi'
				LockX=0
				LockY=0
				Variation=0
				verb/Power_Buster()
					set category="Skills"
					usr.UseProjectile(src)
			Burst_Buster
				LaunchForward=-20.5
				LaunchUp=0.5
				Copyable=5
				SkillCost=TIER_4_COST
				MenuIcon="BurstBuster"
				DamageMult=0.6
				AccMult=1.25
				Radius=1
				Buster=0.5
				BusterRadius=2
				Stream=2
				BusterStream=3
				Blasts=10
				Explode=1
				EnergyCost=5
				Cooldown=18
				IconLock=ENERGYFX_HIT_BURST_BUSTER
				LockX=0
				LockY=0
				Variation=32
				HeldSkill=TRUE
				NoFizzle=1
				ChargePeriod=5
				OnHeldStart(mob/p)
					p.UseProjectile(src)
					if(!Charging)
						p.ForceClearHeldChargeState()
				OnHeldRelease(mob/p, benefit, sweet_spot_hit)
					if(Charging)
						p.UseProjectile(src, noGCD = TRUE)
				OnHeldFizzle(mob/p)
					if(Charging)
						Charging = 0
						p.BusterTech = null
						p.BusterCharging = 0
						p.Chargez("Remove")
				verb/Burst_Buster()
					set category="Skills"
					usr.BeginHeldSkill(src)
			Warp_Buster
				LaunchForward=-20.5
				LaunchUp=0.5
				Copyable=5
				SkillCost=TIER_4_COST
				Knockback=1
				DamageMult=1.45
				MultiHit=1
				MenuIcon="WarpBuster"
				AccMult=2.5
				Explode=3
				WarpUser=1
				WarpResetCD=1
				EnergyCost=5
				Cooldown=18
				FollowUp="/obj/Skills/AutoHit/Warp_Bomb"
				FollowUpDelay=-1
				IconLock=ENERGYFX_HIT_WARP_BUSTER
				LockX=0
				LockY=0
				Variation=0
				verb/Warp_Buster()
					set category="Skills"
					var/mob/c = usr
					for(var/obj/Skills/Projectile/_Projectile/P in c.active_projectiles)
						if(P.SkillPath == src.type && !P.Killed && P.loc && P.Area != "Beam")
							P.ProjectileFinish()
							return
					c.UseProjectile(src)
			Scatter_Burst
				Copyable=5
				SkillCost=TIER_4_COST
				Blasts=8
				DamageMult=0.9
				AccMult=0.5
				MenuIcon="ScatterBurst"
				IconLock=ENERGYFX_HIT_SCATTER_BURST
				LockX=0
				LockY=0
				Variation=0
				Cooldown=18
				EnergyCost=5
				ActiveMessage="erupts with a ring of energy!"
				verb/Scatter_Burst()
					set category="Skills"
					var/mob/caster = usr
					if(caster.Stasis || caster.Airborne)
						return
					if(caster.Secret=="Heavenly Restriction" && (caster.secretDatum?:hasRestriction("Projectiles") || caster.secretDatum?:hasRestriction("All Skills")))
						return
					if(!caster.CanUseSkill(src))
						return
					src.Cooldown(1, null, caster)
					var/drain = caster.passive_handler["Drained"] ? EnergyCost * (1 + caster.passive_handler["Drained"]/10) : EnergyCost
					caster.LoseEnergy(drain)
					OMsg(caster, caster.SkillActivationMsg(src, "<b><font color='[ActiveColor]'>[caster] [ActiveMessage]</font color></b>"))
					for(var/d in list(NORTH, NORTHEAST, EAST, SOUTHEAST, SOUTH, SOUTHWEST, WEST, NORTHWEST))
						var/turf/t = get_step(caster, d)
						if(!t || t.density)
							continue
						var/obj/Skills/Projectile/Scatter_Burst/RZ = new
						RZ.SpawnPosition = t
						new /obj/Skills/Projectile/_Projectile(caster, RZ, t, 0.5, 0, 0, d)
			Counter_Buster
				DriveTarget=1
				LaunchForward=-20.5
				LaunchUp=0.5
				Copyable=5
				SkillCost=TIER_4_COST
				Buster=0.5//rate that blast charges
				BusterDamage=1//max damage when fully charged
				BusterHits=10//multihits when fully charged
				BusterRadius=1//max radius from charging
				BusterAccuracy=10
				BusterSize=2//purely aesthetic
				Knockback=1
				MenuIcon="CounterBuster"
				DamageMult=0.65
				MultiHit=5
				Instinct=1
				AccMult=2.5
				Explode=2
				EnergyCost=5
				Cooldown=18
				IconLock=ENERGYFX_HIT_COUNTER_BUSTER
				LockX=0
				LockY=0
				Variation=0
				CounterShot=1
				CounterNova=1//makes things fire when you're bopped
				HeldSkill=TRUE
				NoFizzle=1
				ChargePeriod=5
				OnHeldStart(mob/p)
					p.UseProjectile(src)
					if(!Charging)
						p.ForceClearHeldChargeState()
				OnHeldRelease(mob/p, benefit, sweet_spot_hit)
					if(Charging)
						p.UseProjectile(src, noGCD = TRUE)
				OnHeldFizzle(mob/p)
					if(Charging)
						Charging = 0
						p.BusterTech = null
						p.BusterCharging = 0
						p.Chargez("Remove")
				verb/Counter_Buster()
					set category="Skills"
					usr.BeginHeldSkill(src)

//T5 (Sig 1) has damage mult 5, usually.

			Cluster_Bomb
				Distance=5
				DamageMult=5
				AccMult = 1.15
				Charge=1
				EnergyCost=1
				Cooldown=30
				RandomPath=1
				Cluster=new/obj/Skills/Projectile/Cluster_Bits
				ClusterCount=5
				verb/Cluster_Bomb()
					set category="Skills"
					usr.UseProjectile(src)
			Raijin
				Distance=30
				DamageMult=5
				AccMult=1
				Homing=5
				HyperHoming=1
				Dodgeable=0
				Explode=1
				IconLock='Blast - Basic.dmi'
				Cooldown=120
				EnergyCost=3
				SurroundBurst=new/obj/Skills/Projectile/Raijin_Surge
				ChargeMessage="channels the wrath of Raijin..."
				ActiveMessage="unleashes a bolt of divine thunder!"
				verb/Raijin()
					set category="Skills"
					usr.UseProjectile(src)
			Buster_Barrage
				LaunchForward=-20.5
				LaunchUp=0.5
				SignatureTechnique=1
				Distance=15
				AccMult=2
				DamageMult=0.5
				BlastRamp=0.05
				BlastRampFloor=0.7
				EnergyCost=4
				Cooldown=15
				Explode=1
				Homing=1
				Knockback=1
				MenuIcon="BusterBarrage"
				Charge=1
				Delay=0.85
				IconLock=ENERGYFX_HIT_BUSTER_BARRAGE
				Stream=-1
				Deflectable = 1
				Homing=1
				LosesHoming=3
				Blasts=12
				Continuous=1
				Variation=24
				verb/Buster_Barrage()
					set category="Skills"
					usr.UseProjectile(src)

			Makosen
				SignatureTechnique=1
				Distance=50
				DamageMult=1.9
				AccMult = 1.15
				Blasts=1
				MenuIcon="Makosen"
				EnergyCost=3
				Cooldown=12
				Radius=2
				Explode=1
				Knockback=1
				LosesHoming=0
				Speed=1
				LaunchForward=11.5
				LaunchUp=0.5
				IconLock=ENERGYFX_HIT_MAKOSEN
				IconSize=3.4
				ActiveMessage="fires a staggered double wave of demon light!"
				verb/Makosen()
					set category="Skills"
					var/mob/caster = usr
					if(!caster.CanUseSkill(src))
						return
					src.Cooldown(1, null, caster)
					var/drain = caster.passive_handler["Drained"] ? EnergyCost * (1 + caster.passive_handler["Drained"]/10) : EnergyCost
					caster.LoseEnergy(drain)
					OMsg(caster, caster.SkillActivationMsg(src, "<b><font color='[ActiveColor]'>[caster] [ActiveMessage]</font color></b>"))
					var/turf/o = get_turf(caster)
					var/d = caster.dir
					if(!o || !d)
						return
					var/obj/Skills/Projectile/Makosen/W1 = new
					W1.TempDamage = 0.95
					W1.SpawnPosition = o
					new /obj/Skills/Projectile/_Projectile(caster, W1, o, 0.5, 0, 0, d)
					spawn(7)
						if(!caster || caster.KO)
							return
						var/obj/Skills/Projectile/Makosen/W2 = new
						W2.TempDamage = 2.85
						W2.SpawnPosition = o
						new /obj/Skills/Projectile/_Projectile(caster, W2, o, 0.5, 0, 0, d)
			Jecht_Shot
				IconLock=ENERGYFX_HIT_JECHT_SHOT
				LockX=9
				LockY=9
				SignatureTechnique=1

				StrScaling=0.3
				ForScaling=0.7
				EndEffectiveness=1
				Distance=15
				DamageMult=0.3
				Blasts=2
				MenuIcon="JechtShot"
				AccMult = 1.15
				Homing=1
				HomingDelay=2
				HomingCharge=4
				EnergyCost=3
				Charge=1
				Piercing=1
				Dodgeable=1
				Deflectable=1
				Launcher=1
				MultiHit=4
				Knockback=15
				IconChargeOverhead=1
				Cooldown=12
				Variation=0
				verb/Jecht_Shot()
					set category="Skills"
					usr.UseProjectile(src)
			Death_Saucer
				SignatureTechnique=1
				Blasts=4
				Delay=2.25
				Speed=1.45
				Crippling=1
				Distance=50
				DamageMult=1.55
				EnergyCost=4
				Deflectable=0
				AccMult=0.75
				FollowFacing=1
				MenuIcon="DeathSaucer"
				BackfireShot=1
				Charge=2
				IconChargeOverhead=1
				IconLock='Saucer.dmi'
				LockX=0
				LockY=0
				IconSize=0.1
				IconSizeGrowTo=1.25
				Cooldown=15
				Slashing=1
				Piercing=0
				Variation=0
				Dodgeable=0
				verb/Death_Saucer()
					set category="Skills"
					usr.UseProjectile(src)
			Blaster_Shell
				LaunchForward=-20.5
				LaunchUp=0.5
				SignatureTechnique=1
				Distance=25
				DamageMult= 1.05
				AccMult = 1.15
				Dodgeable=0
				Instinct=1
				ArcShot=1
				MenuIcon="BlasterShell"
				MultiShot=3
				EnergyCost=2
				Knockback=1
				Homing=1
				IconLock=ENERGYFX_HIT_BLASTER_SHELL
				LockX=-12
				LockY=-12
				IconSize=0.6
				Variation=8
				Cooldown=10
				verb/Blaster_Shell()
					set category="Skills"
					usr.UseProjectile(src)
			Spirit_Gun
				LaunchForward=-0.5
				LaunchUp=0.5
				SignatureTechnique=1
				Distance=50
				DamageMult=2.95
				AccMult=25
				MultiShot=5
				MultiFatigueExponent=2
				Explode=3
				ComboMaster=1
				Radius=1
				Dodgeable=0
				Deflectable=0
				AllOutAttack=1
				MenuIcon="SpiritGun"
				Charge=0.5
				StrScaling=1
				ForScaling=1
				EndEffectiveness=1
				IconLock=ENERGYFX_HIT_SPIRIT_GUN
				LockX=-12
				LockY=-12
				Variation=0
				Cooldown=12
				adjust(mob/p)
					EnergyCost=3+(MultiShots*2)
					DamageMult=2.95*(1+(0.125*MultiShots))
				verb/Spirit_Gun()
					set category="Skills"
					adjust(usr)
					usr.UseProjectile(src)

			Spirit_Gun_Mega
				PreRequisite=list("/obj/Skills/Projectile/Spirit_Gun")
				SignatureTechnique=2
				Distance=50
				DamageMult=12
				AccMult=25
				Explode=5
				ComboMaster=1
				Radius=2
				Dodgeable=0
				MenuIcon="SpiritGunMega"
				Deflectable=0
				AllOutAttack=1
				Charge=0.75
				StrScaling=1
				ForScaling=1
				EndEffectiveness=1
				IconLock=ENERGYFX_HIT_SPIRIT_GUN_MEGA
				IconSize=1
				LockX=-36
				LockY=-36
				Hover=1
				FireOffsetX=2
				FireOffsetY=-29.4
				Variation=0
				Cooldown=60
				adjust(mob/p)
					WoundCost=min(p.TotalFatigue*0.5, 40)
					HealthCost=WoundCost*0.5
					if(WoundCost>=30)
						ActiveMessage="<b>puts everything they have into this one final blast, casting aside concern for their lives!</b>"
					DamageMult=12+(WoundCost*0.3125)
				verb/Spirit_Gun_Mega()
					set category="Skills"
					adjust(usr)
					usr.UseProjectile(src)
			Sekiha_Tenkyoken
				SignatureTechnique=2
				Charge=1
				Distance=50
				DamageMult=2.75
				MenuIcon="SekihaTenkyoken"
				AccMult=30
				MultiHit=9
				Knockback=1
				StrScaling=1
				ForScaling=1
				EndEffectiveness=1
				Explode=2
				Radius=1
				ZoneAttack=1
				ZoneAttackX=0
				ZoneAttackY=0
				FireFromSelf=1
				FireFromEnemy=0
				Dodgeable=-1
				IconLock=ENERGYFX_HIT_SEKIHA
				DriveTarget=1
				Trail='Hit Effect Ripple.dmi'
				TrailX=-32
				TrailY=-32
				Variation=0
				Cooldown=60
				Instinct=1
				EnergyCost=12
				adjust(mob/p)
					DamageMult = p.Energy >= p.EnergyMax * 9/10 ? 2.75 : 1.65
				verb/Sekiha_Tenkyoken()
					set category="Skills"
					adjust(usr)
					usr.UseProjectile(src)
			Big_Bang_Attack
				SignatureTechnique=2
				Launcher=1
				Charge=1.5
				Dodgeable=-1
				Distance=8
				DamageMult=3.25
				AccMult=30
				MultiHit=5
				Knockback=1
				MenuIcon="BigBangAttack"
				ZoneAttack=1
				ZoneAttackX=0
				ZoneAttackY=0
				FireFromSelf=1
				FireFromEnemy=0
				Explode=3
				Variation=0
				IconLock=ENERGYFX_HIT_BIG_BANG
				IconSize=1/3
				IconChargeOverhead=1/32
				FireOffsetX=1
				FireOffsetY=-26.4
				IconSizeGrowTo=1
				Cooldown=45
				Instinct=2
				EnergyCost=10
				verb/Big_Bang_Attack()
					set category="Skills"
					usr.UseProjectile(src)
			Omega_Blaster
				SignatureTechnique=2
				Distance=200
				GrowingLife=1
				ComboMaster=1
				IgnoreStun=1
				IconSizeGrowTo=1
				IconSize=0.3
				IconLock=ENERGYFX_HIT_OMEGA_BLASTER
				FireOffsetX=2
				FireOffsetY=-26.45
				LockX=-25
				MenuIcon="OmegaBlaster"
				LockY=-25
				Radius=1
				ZoneAttack=1
				ZoneAttackX=0
				ZoneAttackY=0
				FireFromSelf=1
				FireFromEnemy=0
				Dodgeable=-1
				Knockback=1
				DamageMult=1.5
				AccMult=30
				MultiHit=9
				Explode=5
				Variation=0
				Cooldown=60
				Instinct=2
				EnergyCost=12
				HeldSkill=TRUE
				InfiniteHold=TRUE
				FireRate=10
				OnHeldStart(mob/p)
					p.UseProjectile(src)
				OnHeldTick(mob/p)
					if(!p)
						return
					if(world.time - p.held_charge_start < src.FireRate)
						return
					for(var/obj/Skills/Projectile/_Projectile/o in p.active_projectiles)
						if(o.SkillPath == src.type && !o.Killed)
							if(o.DamageMult < 2.5)
								o.DamageMult = min(o.DamageMult + 0.25, 2.5)
								o.Radius = min(o.Radius + 0.25, 2)
								p.LoseEnergy(1)
								o.BeginHitboxGrow(o.hb_scale, (o.vhb_g0 ? o.vhb_gto : o.hb_scale) * 1.1, 1)
							break
				verb/Omega_Blaster()
					set category="Skills"
					usr.BeginHeldSkill(src)
			Genki_Dama
				Dodgeable=-1
				Distance=100
				IconSize=0.05
				Deflectable=0
				Cooldown=-1
				Knockback=1
				Homing=1
				HyperHoming=1
				Destructive=0
				StrScaling=0.5
				ForScaling=0.5
				EndEffectiveness=1
				IconLock='SupernovaBlue.dmi'
				LockX=-158
				LockY=-169
				Variation=0
				ZoneAttack=1
				ZoneAttackX=0
				FireFromSelf=1
				FireFromEnemy=0
				verb/Genki_Dama()
					set category="Skills"
					src.Charge=5*src.Mastery
					src.IconChargeOverhead=(1/32)*(src.Mastery**4)
					src.IconSizeGrowTo=0.125*(src.Mastery**2)
					src.DamageMult=2.5*src.Mastery
					src.MultiHit=5*src.Mastery
					src.Radius=1*(src.Mastery-1)
					src.ZoneAttackY=round(2.5*src.Mastery)
					src.Explode=1*(src.Mastery**2)
					usr.UseProjectile(src)
			Death_Ball
				SignatureTechnique=2
				Dodgeable=-1
				Static=1
				Distance=1
				MenuIcon="DeathBall"
				Deflectable=1
				Cooldown=60
				Knockback=1
				EndEffectiveness=1
				IconLock=ENERGYFX_HIT_DEATH_BALL
				IconSize=0.07
				IconSizeGrowTo=1
				LockX=-46
				LockY=-46
				Variation=0
				IconChargeOverhead=1
				DamageMult=19.5
				AccMult=25
				Radius=2
				ZoneAttack=1
				ZoneAttackX=0
				ZoneAttackY=0
				FireFromSelf=0
				FireFromEnemy=1
				Hover=40
				ContactFuse=1.5
				Explode=4
				Instinct=2
				EnergyCost=12
				ActiveMessage="plants a seething death ball - the ground begins to crack!"
				verb/Death_Ball()
					set category="Skills"
					usr.UseProjectile(src)
			Supernova
				PreRequisite=list("/obj/Skills/Projectile/Death_Ball")
				SignatureTechnique=2
				Dodgeable=-1
				Distance=150
				Deflectable=1
				PushBack=3
				Cooldown=60
				Knockback=1
				MenuIcon="Supernova"
				Homing=1
				HyperHoming=1
				EndEffectiveness=1
				IconLock=ENERGYFX_HIT_SUPERNOVA
				IconSize=0.1
				IconSizeGrowTo=1
				LockX=-154
				LockY=-154
				Variation=0
				Charge=0.5
				IconChargeOverhead=1
				DamageMult=4
				AccMult=25
				MultiHit=5
				Radius=2
				ZoneAttack=1
				ZoneAttackX=0
				ZoneAttackY=0
				FireFromSelf=1
				FireFromEnemy=0
				Explode=5
				ExplodeRadiusPx=170
				ContactFuse=1
				Instinct=2
				EnergyCost=12
				verb/Supernova()
					set category="Skills"
					usr.UseProjectile(src)

			Goblin_Greed
				Distance=20
				DamageMult=6
				AccMult = 1.15
				Knockback=5
				EnergyCost=3
				Cooldown=120
				Homing=1
				IconLock='GoldPile.dmi'
				IconSize=0.35
				LockX=-32
				LockY=-32
				Variation=0
				GoldScatter = 1

				verb/Goblin_Greed()
					set category="Skills"
					usr.UseProjectile(src)

//SHIT THAT AINT USED
			Feint_Shot//this boi currently isnt used
				/*SkillCost=4
				Copyable=
				PreRequisite=list("/obj/Skills/Projectile/Charge")
				LockOut=list("/obj/Skills/Projectile/Crash_Burst", "/obj/Skills/Projectile/Dragon_Nova", "/obj/Skills/Queue/Counter_Cannon")
				Copyable=2*/
				Distance=30
				DamageMult=0.5
				MultiHit=4
				Knockback=1
				AccMult = 1.175
				Explode=1
				Charge=0.2
				EnergyCost=3
				Cooldown=30
				Feint=1
				IconLock='Blast - Charged.dmi'
				LockX=-12
				LockY=-12
				IconSize=0.5
				Variation=0
				verb/Feint_Shot()
					set category="Skills"
					usr.UseProjectile(src)
			Counter_Cannon_Shot
				Distance=30
				DamageMult=0.4
				MultiHit=5
				AccMult = 1.175
				Explode=1
				IconLock='Blast - Charged.dmi'
				LockX=-12
				LockY=-12
				IconSize=0.7
				Variation=0
			Crusher_Ball
				SkillCost=80
				Copyable=5
				Distance=40
				DamageMult=5
				AccMult=1
				Launcher=1
				Piercing=1
				Striking=1.5
				Homing=1
				HomingCharge=1
				HomingDelay=4
				EnergyCost=10
				Charge=0.5
				IconChargeOverhead=1
				Explode=2
				Cooldown=200
				IconLock='Blast31.dmi'
				Variation=0
				verb/Crusher_Ball()
					set category="Skills"
					usr.UseProjectile(src)
			Chasing_Bullet
				SkillCost=80
				Copyable=5
				Distance=40
				DamageMult=5
				AccMult=2
				Speed=2
				Launcher=0
				Piercing=0
				Homing=1
				LosesHoming=10
				HomingCharge=10
				EnergyCost=8
				Charge=1
				IconChargeOverhead=1
				Explode=2
				Cooldown=200
				IconLock='Plasma0.dmi'
				IconSize=1.5
				Variation=0
				verb/Chasing_Bullet()
					set category="Skills"
					usr.UseProjectile(src)
			Consecutive_Kienzan
				SkillCost=80
				Copyable=5
				Blasts=3
				Distance=50
				DamageMult=6
				EnergyCost=30
				Deflectable=0
				Charge=0.5
				Delay=2
				IconChargeOverhead=1
				IconLock='Kienzan.dmi'
				LockX=0
				LockY=0
				IconSize=0.1
				IconSizeGrowTo=1.5
				Cooldown=450
				Slashing=1
				Piercing=1
				Variation=0
				MaimStrike=2//If damage > 12.5%, maim
				verb/Consecutive_Kienzan()
					set category="Skills"
					usr.UseProjectile(src)
			Split_Slicer
				SkillCost=80
				Copyable=5
				Distance=7
				DamageMult=6
				EnergyCost=30
				Deflectable=0
				Charge=1
				IconChargeOverhead=1
				IconLock='Kienzan.dmi'
				LockX=0
				LockY=0
				IconSize=0.1
				IconSizeGrowTo=1
				Cooldown=300
				Slashing=1
				Piercing=1
				Cluster=new/obj/Skills/Projectile/Kienzan_Bits
				ClusterCount=2
				Variation=0
				MaimStrike=1.25//If damage > 20, maim
				verb/Split_Slicer()
					set category="Skills"
					usr.UseProjectile(src)

//General App
			MegiddoMeteor
				ZoneAttack=1
				ZoneAttackX=0
				ZoneAttackY=0
				IconLock='Boulder Normal2.dmi'
				LockX=-36
				LockY=-36
				FireFromEnemy=1
				HyperHoming=1
				Homing=1
				Radius=1
				DamageMult=10
				Scorching=10
				Shattering=10
				Distance=200
				Variation=0
				StrScaling=1
				ForScaling=0
				EndEffectiveness=1
				Explode=2
				Dodgeable=-1
				Hover=20
				//No verb because set by queue

////Unarmed
			KinshasaProjectile
				IconLock='Boosting Winds.dmi'
				IconSize=1
				Dodgeable=-1
				Radius=1
				Striking=1
				ZoneAttack=1
				ZoneAttackX=0
				ZoneAttackY=0
				FireFromSelf=1
				FireFromEnemy=0
				Variation=0
				StrScaling=1
				EndEffectiveness=1
				Knockback=10
				MultiHit=1
				DamageMult=0.2
				AccMult = 1.25
				Deflectable=1
				Distance=10
				Instinct=2

			DarkKinshasaProjectile
				IconLock='shadowflameball.dmi'
				IconSize=0.75
				Dodgeable=-1
				Radius=0.5
				Striking=1
				ZoneAttack=1
				ZoneAttackX=0
				ZoneAttackY=0
				FireFromSelf=1
				FireFromEnemy=0
				Variation=0
				StrScaling=0.5
				EndEffectiveness=0.5
				ForScaling=0.5
				Knockback=5
				MultiHit=1
				DamageMult=0.2
				AccMult = 1.25
				Deflectable=0
				Distance=8
				Instinct=2
				CorruptionGain=1

			CorruptKinshasaProjectile
				IconLock='shadowflameball.dmi'
				IconSize=0.75
				Dodgeable=-1
				Radius=0.5
				Striking=1
				ZoneAttack=1
				ZoneAttackX=0
				ZoneAttackY=0
				FireFromSelf=1
				FireFromEnemy=0
				Variation=0
				StrScaling=0.5
				EndEffectiveness=0.5
				ForScaling=0.5
				Knockback=5
				MultiHit=1
				DamageMult=0.2
				AccMult = 1.25
				Deflectable=0
				Distance=8
				Instinct=2
				RuinOnHit=1

			GaleStrikeProjectile
				IconLock='Boosting Winds.dmi'
				IconSize=2
				Dodgeable=-1
				Radius=1
				Striking=1
				ZoneAttack=1
				ZoneAttackX=0
				ZoneAttackY=0
				FireFromSelf=1
				FireFromEnemy=0
				Variation=0
				StrScaling=1
				ForScaling=0
				EndEffectiveness=0.75
				Knockback=2
				MultiHit=8
				DamageMult=0.25
				AccMult = 1.25
				Deflectable=0
				Distance=10
				Instinct=2
				//No verb becuase this is set from a Queue.
			Flash_Fist_Crush
				UnarmedOnly=1
				SignatureTechnique=2
				StrScaling=1
				ForScaling=0
				Radius=1
				MenuIcon="FlashFistCrush"
				Distance=20
				DamageMult=4.05
				MultiHit=9
				Speed=0
				InstantTravel=1
				LaunchForward=-20.5
				LaunchUp=0.5
				Knockback=0
				Striking=1
				MortalBlow=0.35
				IconLock=ENERGYFX_HIT_FLASH_FIST_CRUSH
				Trail='FlashFist.dmi'
				Cooldown=-1
				EnergyCost=10
				Variation=0
				verb/Flash_Fist_Crush()
					set category="Skills"
					var/mob/T = usr.Target
					if(!T || !ismob(T) || T == usr)
						usr << "<font color='red'>You need a target to execute.</font>"
						return
					if(T.HealthPct() >= 40)
						usr << "<font color='red'>[T] is not weakened enough to execute - below 40% health only.</font>"
						return
					usr.UseProjectile(src)
			Void_Dragon_Fist
				UnarmedOnly=1
				SignatureTechnique=2
				StrScaling=1
				ForScaling=1
				DamageMult=1.65
				Speed=0
				InstantTravel=1
				LaunchForward=-20.5
				LaunchUp=0.5
				Dodgeable=-1
				MenuIcon="VoidDragonFist"
				Deflectable=-1
				Distance=10
				Blasts=10
				Delay=1
				Radius=1
				Knockback=2
				Striking=1
				Piercing=1
				IconLock=ENERGYFX_HIT_VOID_DRAGON_FIST
				IconSize=1
				Trail='VDF-Trail.dmi'
				TrailSize=1
				Variation=24
				Cooldown=45
				EnergyCost=10
				ActiveMessage="unleashes an instant flurry of hypersonic blows!"
				verb/Void_Dragon_Fist()
					set category="Skills"
					usr.UseProjectile(src)
			AsaKujaku
				Distance=5
				DamageMult=0.5
				AccMult = 1.175
				Stream=2
				Radius=1
				Piercing=1
				RandomPath=1
				Scorching=1
				Dodgeable=-1
				Deflectable=-1
				StrScaling=1
				ForScaling=0
				EndEffectiveness=1
				Deflectable=0
				IconLock='FireBlast.dmi'
				IconSize=1
				Variation=8
				Cooldown=0
			Evening_Elephant
				GateNeeded=8
				MultiShot=5
				MultiHit=5
				IconLock='SekiZou.dmi'
				IconSize=0.75
				LockX=-50
				LockY=-50
				Trail='SekiZou.dmi'
				TrailSize=0.75
				TrailX=-50
				TrailY=-50
				DamageMult=25
				AccMult = 5
				Speed=0
				Radius=1
				Dodgeable=-1
				Deflectable=-1
				Feint=1
				Launcher=1
				StrScaling=4
				ForScaling=0
				EndEffectiveness=0.0001
				Knockback=10
				Variation=0
				Distance=20
				Cooldown=-1
				verb/Evening_Elephant()
					set category="Skills"
					usr.UseProjectile(src)

////Sword

			Tornado
				FlickBlast=0
				AttackReplace=1
				Distance=15
				DamageMult=5.25
				Dodgeable=0
				Deflectable=0
				Instinct=2
				Radius=1
				ZoneAttack=1
				ZoneAttackX=0
				ZoneAttackY=0
				FireFromSelf=1
				FireFromEnemy=0
				Knockback=0
				Piercing=1
				Launcher=3
				IconLock='TornadoDirected.dmi'
				IconSize=3
				LockX=-8
				LockY=-8
				Variation=0
				Trail='TornadoDirected.dmi'
				TrailDuration=20
				TrailSize=3
				TrailX=-8
				TrailY=-8



//Tier 1


			Rasenshuriken
				Charge=3
				ChargeMessage="focuses their chakra into a spiraling sphere!"
				ActiveMessage="releases their chakra into a spiraling sphere!"
				Distance=50
				DamageMult=1.5
				MultiHit=10
				AccMult = 1.25
				Explode=4
				Knockback=1
				Radius=3
				Homing = 3
				Dodgeable=1
				Deflectable=0
				StrScaling=1.25
				ForScaling=1
				EndEffectiveness=0.75
				IconLock='SpiritGun2.dmi'
				IconSize=0.5
				IconSizeGrowTo=1.5
				Variation=0
				Cooldown=-1
				Shearing=6
				MortalBlow=0.1
				verb/Rasenshuriken()
					set category="Skills"
					usr.UseProjectile(src)



//Tier S

///Saint Seiya
			Pegasus_Comet_Fist
				CosmoPowered=1
				Distance=50
				DamageMult=1.1
				AccMult=20
				MultiHit=10
				Knockback=1
				Charge=0.1
				StrScaling=1
				EndEffectiveness=1
				IconLock='SpiritGun2.dmi'
				IconSize=0.8
				LockX=-12
				LockY=-12
				Variation=0
				ChargeIcon=1
				Striking=1
				Radius=1
				Dodgeable=0
				Deflectable=-1
				ChargeMessage="focuses their Cosmo in a form of a majestic steed!"
				ActiveMessage="unleashes a comet strike soaring with Pegasus' power!"
				Cooldown=150
				verb/Pegasus_Comet_Fist()
					set category="Skills"
					set name="Pegasus Suisei Ken"
					usr.UseProjectile(src)
			Diamond_Dust
				CosmoPowered=1
				Distance=20
				Deflectable=-1
				Charge=0.5
				DamageMult=1.1
				AccMult = 1.15
				Freezing=1
				Blasts=10
				Stream=2
				Piercing=1
				Striking=1
				IconLock='SnowBurst.dmi'
				Variation=18
				ChargeIcon=1
				ChargeMessage="focuses their Cosmo in a form of a graceful fowl!"
				ActiveMessage="unleashes a burst of frigid crystal rivaling Swan's beauty!"
				Cooldown=150
				verb/Diamond_Dust()
					set category="Skills"
					usr.UseProjectile(src)
			Diamond_Dust_Storm
				CosmoPowered=1
				Distance=20
				Deflectable=-1
				Charge=0.1
				DamageMult=1.1
				AccMult = 1.15
				Freezing=1
				Blasts=10
				Stream=2
				Radius=1
				Piercing=1
				Striking=1
				IconLock='SnowBurst.dmi'
				IconSize=1.25
				Variation=18
				ChargeIcon=1
				ChargeMessage="focuses their Cosmo into a storm of diamond dust!"
				ActiveMessage="unleashes a burst of frigid crystal at the point of absolute zero!"
				Cooldown=150
				verb/Diamond_Dust_Storm()
					set category="Skills"
					set name="Diamond Dust"
					usr.UseProjectile(src)
			Nebula_Stream
				CosmoPowered=1
				UnarmedOnly=1
				FlickBlast=0
				AttackReplace=1
				Distance=15
				DamageMult=14
				Dodgeable=0
				Deflectable=0
				Charge=0.5
				Radius=1
				ZoneAttack=1
				ZoneAttackX=0
				ZoneAttackY=0
				FireFromSelf=1
				FireFromEnemy=0
				Knockback=0
				Piercing=1
				Launcher=3
				IconLock='TornadoNebula.dmi'
				IconSize=3
				LockX=-8
				LockY=-8
				Variation=0
				Trail='TornadoNebula.dmi'
				TrailDuration=20
				TrailSize=3
				TrailX=-8
				TrailY=-8
				ChargeIcon=1
				ChargeMessage="spirals their Cosmo into a galaxian tempest!"
				ActiveMessage="releases their restrained Cosmo into a burst of magnetic wind!"
				Cooldown=150
				verb/Nebula_Stream()
					set category="Skills"
					usr.UseProjectile(src)
			Phoenix_Feathers
				Distance=15
				DamageMult=1.8
				MultiShot=5
				Piercing=1
				Striking=1
				Homing=1
				LosesHoming=3
				IconLock='BlastTracer.dmi'
				Cooldown=30
				verb/Phoenix_Feather()
					set category="Skills"
					usr.UseProjectile(src)
			Phoenix_Wing
				CosmoPowered=1
				FlickBlast=0
				AttackReplace=1
				Distance=15
				DamageMult=2.5
				Dodgeable=0
				Deflectable=-1
				Radius=1
				ZoneAttack=1
				ZoneAttackX=0
				ZoneAttackY=0
				FireFromSelf=1
				FireFromEnemy=0
				Knockback=0
				Piercing=1
				Launcher=2
				IconLock='TornadoPhoenix.dmi'
				IconSize=3
				LockX=-8
				LockY=-8
				Variation=0
				Trail='TornadoPhoenix.dmi'
				TrailDuration=20
				TrailSize=3
				TrailX=-8
				TrailY=-8
////Gold Cloth
			Stardust_Revolution
				CosmoPowered=1
				GodPowered=0.25
				Blasts=50
				Distance=50
				DamageMult=0.25
				Radius=1
				Charge=0.5
				Delay=1
				ChargeIcon=1
				Hover=2
				ZoneAttack=1
				ZoneAttackX=2
				ZoneAttackY=2
				FireFromSelf=1
				FireFromEnemy=0
				Deflectable=-1
				Piercing=1
				Striking=1
				Dodgeable=0
				Cooldown=150
				IconLock='Blast - Charged.dmi'
				LockX=-12
				LockY=-12
				IconSize=0.4
				Trail='Hit Effect Ripple.dmi'
				TrailDuration=1
				TrailX=-32
				TrailY=-32
				Variation=16
				ChargeMessage="strains their Cosmo to bend dimensions..."
				ActiveMessage="unleashes a storm of stardust channeled from the depths of space!"
				verb/Stardust_Revolution()
					set category="Skills"
					if(usr.SagaLevel<5 && usr.HealthPct()>15 && !usr.InjuryAnnounce)
						usr << "You can't use this technique except when in a dire pinch!"
						return
					usr.UseProjectile(src)
			Galaxian_Explosion
				CosmoPowered=1
				GodPowered=0.25
				Blasts=10
				Distance=14
				DistanceVariance=1
				MultiHit=5
				DamageMult=0.9
				Explode=2
				Charge=2
				Delay=2
				ChargeIcon=1
				ZoneAttack=1
				ZoneAttackX=1
				ZoneAttackY=1
				FireFromSelf=1
				FireFromEnemy=0
				Deflectable=0
				HomingCharge=1
				HomingDelay=3
				HyperHoming=1
				TurfShift='StarPixel.dmi'
				Knockback=1
				RandomPath=1
				Radius=1
				Dodgeable=-1
				Deflectable=-1
				Cooldown=150
				IconLock='PlanetBurst.dmi'
				IconVariance=6
				IconSize=0.6
				LockX=-32
				LockY=-32
				Variation=16
				ChargeMessage="expands their Cosmo to an immense size..."
				ActiveMessage="unleashes an eruption of power on galactic scale!"
				verb/Galaxian_Explosion()
					set category="Skills"
					if(usr.SagaLevel<5 && usr.HealthPct()>15 && !usr.InjuryAnnounce)
						usr << "You can't use this technique except when in a dire pinch!"
						return
					usr.UseProjectile(src)
			Praesepe_Demonic_Blue_Flames
				CosmoPowered=1
				GodPowered=0.25
				Blasts=10
				Distance=20
				DamageMult=1.1
				Charge=1
				Delay=2
				ChargeIcon=1
				ZoneAttack=1
				ZoneAttackX=1
				ZoneAttackY=1
				FireFromSelf=1
				FireFromEnemy=0
				Deflectable=0
				HomingCharge=4
				HomingDelay=2
				HyperHoming=1
				Piercing=1
				SoulFire=10
				Dodgeable=-1
				Deflectable=-1
				Cooldown=150
				IconLock='CrossbowBolt.dmi'
				LockX=-32
				LockY=-32
				Trail='SparkleBlue.dmi'
				TrailDuration=1
				TrailSize=0.5
				Variation=16
				ChargeMessage="ignites their Cosmo into a burial pyre..."
				ActiveMessage="unleashes a cloud of will-o-wisps, flames that burn soul itself!"
				verb/Praesepe_Demonic_Blue_Flames()
					set category="Skills"
					set name="Sekishiki Kisoen"
					if(usr.SagaLevel<5 && usr.HealthPct()>15 && !usr.InjuryAnnounce)
						usr << "You can't use this technique except when in a dire pinch!"
						return
					usr.UseProjectile(src)
			Lightning_Bolt
				CosmoPowered=1
				Distance=100
				MultiHit=10
				DamageMult=1.1
				Knockback=1
				Radius=1
				Dodgeable=-1
				Deflectable=-1
				ZoneAttack=1
				ZoneAttackX=0
				ZoneAttackY=0
				FireFromSelf=1
				FireFromEnemy=0
				StrScaling=1
				ForScaling=1
				IconLock='LightningBolt2.dmi'
				LockX=-33
				LockY=-33
				IconChargeOverhead=(1/32)
				IconSize=1
				IconSizeGrowTo=0.5
				Variation=0
				Striking=1
				ChargeMessage="focuses their Cosmo into a bolt of plasma!"
				ActiveMessage="tears through space with a thunderous roaring blow!"
				Cooldown=150
				verb/Lightning_Bolt()
					set category="Skills"
					set name="Lightning Bolt"
					usr.UseProjectile(src)
			Libra_Slash
				AttackReplace=1
				IconLock='Excaliblast.dmi'
				IconSize=0.6
				LockX=-50
				LockY=-50
				DamageMult=0.4
				AccMult=25
				MultiHit=10
				Knockback=1
				Radius=1
				Dodgeable=0
				ZoneAttack=1
				ZoneAttackX=0
				ZoneAttackY=0
				FireFromSelf=1
				FireFromEnemy=0
				StrScaling=1
				ForScaling=1
				EndEffectiveness=1
				Distance=15
			Scarlet_Needle
				CosmoPowered=1
				GodPowered=0.25
				MultiShot=4
				Area="Blast"
				StrScaling=0
				ForScaling=1
				Distance=20
				DamageMult=3
				Dodgeable=-1
				Deflectable=-1
				Speed=0
				Knockback=0
				Piercing=1
				Striking=1
				Crippling=1
				Excruciating=0.5
				IconLock='Trail - Scorpio.dmi'
				Trail='Trail - Scorpio.dmi'
				ActiveMessage="launches a piercing sting at their opponents!"
				Cooldown=150
				Variation=8
				verb/Scarlet_Needle()
					set category="Skills"
					if(usr.SagaLevel<5 && usr.HealthPct()>15 && !usr.InjuryAnnounce)
						usr << "You can't use this technique except when in a dire pinch!"
						return
					usr.UseProjectile(src)
			Sacred_Sword
				CosmoPowered=1
				Distance=40
				DamageMult=2.75
				AccMult = 1.175
				Piercing=1
				Striking=1
				Homing=1
				HyperHoming=1
				HomingCharge=10
				MultiHit = 4
				Dodgeable=-1
				Deflectable=-1
				Charge=0.5
				ChargeIcon=1
				Cooldown=150
				IconLock='BLANK.dmi'
				Variation=0
				Trail='Seiken2.dmi'
				ActiveMessage="trails a path of slicing Cosmo chasing down the opponent!"
				verb/Sacred_Sword()
					set category="Skills"
					usr.UseProjectile(src)
			Royal_Demon_Rose
				CosmoPowered=1
				GodPowered=0.25
				Blasts=20
				Distance=20
				DamageMult=0.55
				Charge=1
				Delay=1
				ChargeIcon=1
				ZoneAttack=1
				ZoneAttackX=1
				ZoneAttackY=1
				FireFromSelf=1
				FireFromEnemy=0
				Deflectable=0
				Homing=1
				HyperHoming=1
				Piercing=1
				Striking=1
				Excruciating=0.1
				Cooldown=150
				IconLock='RosePetals.dmi'
				LockX=-32
				LockY=-32
				Trail='RosePetals.dmi'
				TrailX=-32
				TrailY=-32
				TrailDuration=1
				TrailSize=0.5
				Variation=8
				ActiveMessage="casts a handful of poisonous crimson roses at their target!"
				verb/Royal_Demon_Rose()
					set category="Skills"
					if(usr.SagaLevel<5 && usr.HealthPct()>15 && !usr.InjuryAnnounce)
						usr << "You can't use this technique except when in a dire pinch!"
						return
					usr.UseProjectile(src)
			Light_Impulse
				CosmoPowered=1
				GodPowered=0.25
				Distance=20
				DamageMult=16
				ChargeIcon=1
				ZoneAttack=1
				ZoneAttackX=1
				ZoneAttackY=1
				FireFromSelf=1
				FireFromEnemy=0
				Deflectable=0
				Homing=1
				HyperHoming=1
				Piercing=1
				Striking=1
				Cooldown=150
				Radius = 3
				IconLock='LightImpulse.dmi'
				LockX=-32
				LockY=-32
				Trail='LightImpulseTrail.dmi'
				TrailX=-32
				TrailY=-32
				TrailDuration=1
				TrailSize=1
				Variation=8
				Charge = 1
				IconChargeOverhead=1
				IconSize=0.01
				IconSizeGrowTo=2
				ActiveMessage="roars their Cosmos across their wings into a brilliant display of light towards their enemy!"
				verb/Light_Impulse()
					set category="Skills"
					if(usr.SagaLevel<5 && usr.HealthPct()>15 && !usr.InjuryAnnounce)
						usr << "You can't use this technique except when in a dire pinch!"
						return
					usr.UseProjectile(src)
			Infinity_Break
				CosmoPowered=1
				Blasts = 250 //i see no way this could go wrong !
				Distance=20
				DamageMult=0.1
				ZoneAttack=1
				ZoneAttackX=4
				ZoneAttackY=4
				FireFromSelf=1
				FireFromEnemy=0
				Deflectable=0
				Homing=8
				HyperHoming=1
				Piercing=1
				Striking=1
				Cooldown=200
				Radius = 1
				IconLock='LightImpulse.dmi'
				LockX=-32
				LockY=-32
				Trail='LightImpulseTrail.dmi'
				TrailDuration=1
				TrailSize=0.75
				ActiveMessage="begins firing off countless darts of Cosmos-infused light!"
				verb/Infinity_Break()
					set category="Skills"
					usr.UseProjectile(src)

////KoB

			King_of_Braves
				Broken_Magnum//t5
					Distance=25
					DamageMult=2.2
					AccMult = 1.25
					MultiHit=5
					Knockback=1
					Charge=0
					StrScaling=1
					ForScaling=1
					EndEffectiveness=1
					Explode=1
					IconLock='SYO!.dmi'
					IconSize=0.75
					Variation=0
					Cooldown=38
					EnergyCost=8
					SBuffNeeded="King of Braves"
					verb/Broken_Magnum()
						set category="Skills"
						usr.UseProjectile(src)
				Broken_Phantom
					Distance=25
					DamageMult=2.15
					AccMult = 1.25
					Deflectable=-1
					MultiHit=5
					Knockback=1
					Charge=0.5
					StrScaling=1
					ForScaling=1
					EndEffectiveness=1
					Explode=2
					Homing=1
					IconLock='SYO!.dmi'
					IconSize=0.75
					Variation=0
					Cooldown=45
					EnergyCost=8
					SBuffNeeded="King of Braves"
					verb/Broken_Phantom()
						set category="Skills"
						usr.UseProjectile(src)
				Brave_Tornado
					FlickBlast=0
					AttackReplace=1
					Distance=15
					DamageMult=5
					Dodgeable=-1
					Deflectable=-1
					Radius=1
					ZoneAttack=1
					ZoneAttackX=0
					ZoneAttackY=0
					FireFromSelf=1
					FireFromEnemy=0
					Knockback=0
					Piercing=1
					Launcher=2
					Cooldown=150
					IconLock='TornadoDirectedBrave-A.dmi'
					IconSize=3
					LockX=-8
					LockY=-8
					Variation=0
					Trail='TornadoDirectedBrave-A.dmi'
					TrailDuration=30
					TrailSize=3
					TrailX=-8
					TrailY=-8

////Ansatsuken
			Ansatsuken

				StrScaling=1
				ForScaling=1
				EndEffectiveness=1
				AccMult = 1.25
				Striking=1
				IconLock='Hadoken.dmi'
				LockX=-4
				LockY=-4
				HyperHoming=1
				Variation=0
				StyleNeeded="Ansatsuken"
				Instinct=1
				proc/ResetVars()
					StrScaling = initial(StrScaling)
					ForScaling = initial(ForScaling)
					EndEffectiveness = initial(EndEffectiveness)
					AccMult = initial(AccMult)
					Striking = initial(Striking)
					HyperHoming = initial(HyperHoming)
					Variation = initial(Variation)
					Instinct = initial(Instinct)
					DamageMult = initial(DamageMult)
					Distance = initial(Distance)
					MultiHit = initial(MultiHit)
					Knockback = initial(Knockback)
					Cooldown = initial(Cooldown)
					IconSize = initial(IconSize)
					Radius = initial(Radius)
					Stunner = initial(Stunner)
					ManaCost = initial(ManaCost)
				proc/activate(mob/player)

				Denjin_Hadoken
					Cooldown = -1
					SBuffNeeded="Denjin Renki"
					Paralyzing=1
					ActiveMessage = "Denjin...HADOKEN!"
					activate(mob/player)
						var/sagaLevel = player.SagaLevel
						var/damage = clamp(5*(sagaLevel/2), 5, 15)
						var/ansatsukenPath = player.AnsatsukenPath == "Hadoken" ? 1 : 0
						var/distance = 40
						var/charge = 0.1
						var/manaCost = 0
						var/radius = 3
						var/multiHit = 1
						var/iconSize = 2
						var/stunner = 2
						if(ansatsukenPath)
							charge = 0.05
							damage =  clamp(5.5*(sagaLevel/2), 5.5, 20)
							radius = 5
							iconSize = 3
							stunner = 3
						DamageMult = damage
						Distance = distance
						Charge = charge
						ManaCost = manaCost
						Radius = radius
						MultiHit = multiHit
						IconSize = iconSize
						Stunner = stunner
					verb/Denjin_Hadoken()
						set category="Skills"
						if(usr.SpecialBuff && usr.SpecialBuff.BuffName=="Denjin Renki")
							ResetVars()
							activate(usr)
							ZoneAttack=0
							ZoneAttackX=0
							ZoneAttackY=0
							FireFromSelf=1
							FireFromEnemy=0
							usr.UseProjectile(src)
				Hadoken
					Cooldown=15
					ActiveMessage = "HADOKEN!"
					activate(mob/player)
						var/cooldown = 15
						var/sagaLevel = player.SagaLevel
						var/damage = 0.5 + (0.25 * sagaLevel)
						var/ansatsukenPath = player.AnsatsukenPath == "Hadoken" ? 1 : 0
						var/distance = 30
						var/charge = 0.25
						var/iconSize = 1
						var/stunner = 0
						Knockback = 2
						if(ansatsukenPath)
							cooldown -= 5
							damage = 1 + (0.25 * sagaLevel)
							Knockback = 3
						if(player.AnsatsukenAscension == "Satsui" && src.IconLock == 'Hadoken.dmi')
							src.IconLock = 'Hadoken - Satsui.dmi'
						DamageMult = damage
						Distance = distance
						Charge = charge
						MultiHit = 3
						IconSize = iconSize
						Radius = 1
						Stunner = stunner
						Cooldown = cooldown
					verb/Hadoken()
						set category="Skills"
						ResetVars()
						activate(usr)
						ZoneAttack=0
						ZoneAttackX=0
						ZoneAttackY=0
						FireFromSelf=1
						FireFromEnemy=0
						usr.UseProjectile(src)

				Hadoken_EX
					DamageMult = 3
					MultiHit = 3
					Stunner = 2
					Radius = 1
					ComboMaster=1
					IconSize = 1.25
					Dodgeable=0
					Cooldown = 150
					ManaCost = 25
					adjust(mob/p)
						Charge=1.5
						Distance = 20
						Knockback = 4
						DamageMult = 2 + (1 * p.SagaLevel)
						MultiHit = 5
						Radius = 1
						IconSize = 1.25
						if(p.AnsatsukenPath == "Hadoken")
							Charge = 1
							DamageMult = 3 + (1.5 * p.SagaLevel)
							Radius = 2
							IconSize = 2
							Distance = 25
					verb/EX_Hadoken()
						set category = "Skills"
						adjust(usr)
						usr.UseProjectile(src)
				Shinku_Hadoken
					Distance=40
					Charge=0.5
					ManaCost=100
					DamageMult=1
					Shearing=1
					AccMult=50
					MultiHit=15
					HyperHoming=1
					Dodgeable=0
					Deflectable=0
					Knockback=1
					Cooldown=180
					IconSize=3
					Radius=1
					Homing=1
					ZoneAttack=1
					ZoneAttackX=0
					ZoneAttackY=0
					FireFromSelf=1
					FireFromEnemy=0
					Striking=1
					verb/Shinku_Hadoken()
						set category="Skills"
						set name="Shinku-Hadoken"
						if(usr.AnsatsukenAscension=="Satsui" && src.IconLock=='Hadoken.dmi')
							IconLock='Hadoken - Satsui.dmi'
						usr.UseProjectile(src)
				Tenma_Gozanku
					Distance=40
					Blasts=5
					Charge=1
					ManaCost=50
					DamageMult=4
					MultiHit=5
					Knockback=1
					IconSize=2
					Dodgeable=-1
					Deflectable=-1
					Radius=1
					Delay=1
					ZoneAttack=1
					ZoneAttackX=0
					ZoneAttackY=0
					FireFromSelf=1
					FireFromEnemy=0
					Variation=16
					IconLock='Hadoken - Satsui.dmi'
					verb/Tenma_Gozanku()
						set category="Skills"
						set name="Tenma-Gozanku"
						usr.UseProjectile(src)

			Zone_Attacks

				ZoneAttack=1

				RockBreakerCoffin
					Homing=0
					Speed=1
					Charge=0
					Delay=1
					FatigueCost=0
					DamageMult=2
					Distance=0
					Cluster=new/obj/Skills/Projectile/Rock_Bits
					ClusterCount=10
					Hover=30
					Blasts=3
					ZoneAttackX=3
					ZoneAttackY=3
					FireFromSelf=1
					FireFromEnemy=0
					IconLock='Boulder Normal2.dmi'
					LockX=-36
					LockY=-36
					IconSize=0.5
					ActiveMessage="invokes three mighty boulders from the ground and smashes them apart!"
					//No verb because it is set from melee
				Hellzone_Grenade
					SignatureTechnique=1
					EnergyCost=4
					Speed = 0.25
					Distance=20
					Blasts=12
					DamageMult=0.45
					Instinct=1
					AccMult=2
					MenuIcon="HellzoneGrenade"
					Homing=3
					Explode=1
					Hover=10
					Variation=0
					IconLock=ENERGYFX_HIT_HELLZONE_GRENADE
					Cooldown = 15
					ActiveMessage="surrounds their prey with a ring of seeking blasts!"
					verb/Hellzone_Grenade()
						set category="Skills"
						var/mob/caster = usr
						var/mob/T = caster.Target
						if(!T || !ismob(T) || T == caster || T.z != caster.z)
							caster << "<font color='red'>You need a target to encircle.</font>"
							return
						if(!caster.CanUseSkill(src))
							return
						src.Cooldown(1, null, caster)
						var/drain = caster.passive_handler["Drained"] ? EnergyCost * (1 + caster.passive_handler["Drained"]/10) : EnergyCost
						caster.LoseEnergy(drain)
						OMsg(caster, caster.SkillActivationMsg(src, "<b><font color='[ActiveColor]'>[caster] [ActiveMessage]</font color></b>"))
						var/turf/c = get_turf(T)
						if(!c)
							return
						for(var/d in list(NORTH, NORTHEAST, EAST, SOUTHEAST, SOUTH, SOUTHWEST, WEST, NORTHWEST))
							var/turf/t1 = get_step(c, d)
							var/turf/t2 = t1 ? get_step(t1, d) : null
							if(!t2 || t2.density)
								continue
							var/obj/Skills/Projectile/Zone_Attacks/Hellzone_Grenade/HZ = new
							HZ.SpawnPosition = t2
							var/obj/Skills/Projectile/_Projectile/pj = new /obj/Skills/Projectile/_Projectile(caster, HZ, t2, 0.5, 0, 0, get_dir(t2, c) || NORTH)
							if(pj)
								pj.Homing = T
						for(var/d in list(NORTH, EAST, SOUTH, WEST))
							var/turf/t1 = get_step(c, d)
							var/turf/t2 = t1 ? get_step(t1, d) : null
							var/turf/t3 = t2 ? get_step(t2, d) : null
							if(!t3 || t3.density)
								continue
							var/obj/Skills/Projectile/Zone_Attacks/Hellzone_Grenade/HZ2 = new
							HZ2.SpawnPosition = t3
							var/obj/Skills/Projectile/_Projectile/pj2 = new /obj/Skills/Projectile/_Projectile(caster, HZ2, t3, 0.5, 0, 0, get_dir(t3, c) || NORTH)
							if(pj2)
								pj2.Homing = T
				Homing_Finisher
					SignatureTechnique=2
					EnergyCost=50
					Blasts=25
					Charge=2
					DamageMult=0.6
					Instinct=1
					AccMult=1
					Explode=1
					Distance=100
					ZoneAttackX=10
					ZoneAttackY=10
					Hover=10
					Variation=0
					Homing=3
					HyperHoming=1
					Cooldown=180
					verb/Homing_Finisher()
						set category="Skills"
						usr.UseProjectile(src)
				Global_Devastation
					IconLock='Meteor.dmi'
					LockX=0
					LockY=0
					IconSize=1
					ManaCost=100
					Distance=50
					DamageMult=1.5
					Dodgeable=-1
					Speed=3
					Variation=0
					ZoneAttack=1
					ZoneAttackX=10
					ZoneAttackY=10
					Homing=1
					LosesHoming=5
					HyperHoming=1
					FireFromEnemy=1
					Radius=1
					Shattering=10
					Scorching=10
					Hover=1
					Blasts=100
					Hover=5
					Explode=3
					AccMult = 1.175
					Cooldown=6000
					ActiveMessage="channels the flames of creation to cause a meteor storm!"
					verb/Global_Devastation()
						set category="Skills"
						usr.UseProjectile(src)

				Shattered_Heaven
					Blasts=1
					Speed=1
					Distance=240
					StormFall=30
					DamageMult=30
					AccMult=30
					Radius=5
					Explode=10
					Dodgeable=-1
					HyperHoming=1
					Striking=1
					FireFromEnemy=1
					ZoneAttackX=0
					ZoneAttackY=0
					IconLock='Boulder Normal2.dmi'
					IconSize=3
					LockX=-36
					LockY=-36
					Trail='SekiZou.dmi'
					TrailSize=5
					TrailDuration=3
					TrailX=-50
					TrailY=-50
					Variation=0

				Caladbolg
					Distance=50
					DamageMult=8.5
					Dodgeable=-1
					AccMult = 1.175
					Speed=2
					ManaCost=15
					Cooldown=120
					IconLock='Caladbolg.dmi'
					IconSize=1
					LockX=-36
					LockY=-36
					Variation=0
					ZoneAttack=1
					ZoneAttackX=6
					ZoneAttackY=6
					Homing=1
					LosesHoming=100
					HyperHoming=1
					Radius=1
					Shattering=10
					Scorching=10
					Variation=0
					Explode=2
					Hover=1
					ActiveMessage="projects the Spiraled Sword into the shape of a an arrow: <b>Caladbolg II</b>!"
					verb/Caladbolg_II()
						set category="Skills"
						if(!usr.getAriaCount())
							usr << "You can't project without your circuits active!"
							return
						ManaCost = usr.getUBWCost(2)
						DamageMult = clamp(4,(usr.getAriaCount()*2.5), 30)
						if(usr.getAriaCount() >= 4)
							Dodgeable = -1
						else
							Dodgeable = 1
						usr.UseProjectile(src)

				Gae_Bolg
					Distance=50
					DamageMult=8.5
					Dodgeable=-1
					AccMult = 1.175
					Speed=4
					Instinct = 4
					ManaCost=15
					Cooldown=120
					IconLock='Gae Bolg Projectile.dmi'
					IconSize=1
					LockX=-36
					LockY=-36
					Variation=0
					ZoneAttack=1
					ZoneAttackX=6
					ZoneAttackY=6
					Trail = 'Trail - Scorpio.dmi'
					Homing=1
					LosesHoming=100
					HyperHoming=1
					Radius=1
					Shattering=10
					Scorching=10
					Variation=0
					Explode=2
					Charge=3
					ChargeMessage="suddenly pours off mana like a fountain, the red spear in their grasp glinting menacingly as they lift it over their shoulder..."
					ActiveMessage="reverses casualty as the glowing red spear aims straight for their target's heart!!"
					proc/alter(mob/player)
						DamageMult = clamp(2,1.5*player.getAriaCount(),8)

			Magic
				MagicNeeded=1
				Fire	// NEW VERSION: DON'T GIVE FIRA/FIRAGA, THEY ARE INCLUDED IN THIS ONE VIA CHARGE LEVELS
					ElementalClass="Fire"
					SpellElement="Fire"
					SkillCost=TIER_2_COST
					Copyable=2
					DamageMult=1
					AccMult=2
					Homing=0
					Scorching=1
					Explode=1
					Deflectable=1
					HeldSkill=1
					MasteryGain=1
					var/FirstLevelAchieved=0
					var/SecondLevelAchieved=0
					var/ThirdLevelAchieved=0
					ManaCost=1
					Cooldown=0.5
					NoGCD=1
					ChargePeriod=2
					MaxChargeLevel=0
					ExtraChargePeriod2=2
					MasteryRank1=5200
					MasteryRank2=13000
					MasteryRank3=26000
					MasteryRank1Name="Fira"
					MasteryRank2Name="Firaga"
					MasteryRank3Name="Firaza"
					IconLock='Fireball.dmi'
					ActiveMessage="invokes: <font size=+1>FIRE!</font size>"
					adjust(mob/p)
						if(FightingSeriously(usr, usr.Target))
							MasteryGain=26
						else
							MasteryGain=1
						if(Mastery >= MasteryRank1 && !FirstLevelAchieved)
							p << "You've unlocked Fira! Charging Fire fully will enhance Fire into Fira."
							FirstLevelAchieved=1
							MaxChargeLevel=1
						if(Mastery >= MasteryRank2 && !SecondLevelAchieved)
							p << "You've unlocked Firaga! Charging Fira fully will enhance Fira into Firaga."
							SecondLevelAchieved=1
							MaxChargeLevel=2
						if(Mastery >= MasteryRank3 && !ThirdLevelAchieved)
							p << "You've unlocked Firaza! Charging Firaga fully will enhance Firaga into Firaza."
							ThirdLevelAchieved=1
							MaxChargeLevel=3
					OnHeldRelease(mob/p, var/benefit,var/sweet_spot_hit, var/level)
						switch(level)
							if(0)
								ManaCost=1
								DamageMult=1+(2*benefit)
								ActiveMessage="invokes: <font size=+1>FIRE!</font size>"
								Homing=0
								Blasts=1
								IconSize=1
								Explode=1
								NoGCD=1
								Scorching=1
								Cooldown=0.5
							if(1)
								ManaCost=5
								DamageMult=4+(2*benefit)
								ActiveMessage="invokes: <font size=+1>FIRA!</font size>"
								Blasts=2
								Homing=0
								Explode=1.5
								IconSize=2
								NoGCD=0
								Scorching=2
								Cooldown=4
							if(2)
								ManaCost=10
								ActiveMessage="invokes: <font size=+1>FIRAGA!</font size>"
								DamageMult=6+(3*benefit)
								Blasts=3
								Explode=3
								Homing=0
								IconSize=3
								NoGCD=0
								Scorching=3
								Cooldown=12
							if(3)
								ManaCost=10
								ActiveMessage="invokes: <font size=+1>FIRAZA!</font size>"
								DamageMult=10+(3*benefit)
								Blasts=3
								Explode=5
								Homing=1
								IconSize=4
								NoGCD=0
								Scorching=10
								Cooldown=30

						p.UseProjectile(src)
					verb/Fire()
						set category = "Skills"
						adjust(usr)
						usr.BeginHeldSkill(src)


				Fira
					ElementalClass="Fire"
					SpellElement="Fire"
					SkillCost=TIER_2_COST
					Copyable=3
					PreRequisite=list("/obj/Skills/Projectile/Magic/Fire")
					DamageMult=4
					AccMult=2
					IconSize=2
					Homing=1
					Scorching=1
					Knockback=3
					Explode=2
					Charge=1
					ManaCost=5
					Cooldown=45
					IconLock='Fireball.dmi'
					ActiveMessage="invokes: <font size=+1>FIRA!</font size>"
					adjust(mob/p)
						DamageMult = initial(DamageMult)
					verb/Fira()
						set category="Skills"
						adjust(usr)
						usr.UseProjectile(src)
				Firaga
					ElementalClass="Fire"
					SpellElement="Fire"
					SkillCost=TIER_2_COST
					Copyable=4
					PreRequisite=list("/obj/Skills/Projectile/Magic/Fira")
					DamageMult=2
					AccMult = 1.15
					IconSize=1.5
					Homing=1
					Scorching=1
					Explode=1.5
					Distance=20
					Knockback=1
					Blasts=3
					Charge=2
					ManaCost=7
					Cooldown=45
					IconLock='Fireball.dmi'
					ActiveMessage="invokes: <font size=+1>FIRAGA!</font size>"
					adjust(mob/p)
						DamageMult = initial(DamageMult)
					verb/Firaga()
						set category="Skills"
						adjust(usr)
						usr.UseProjectile(src)


				Disintegrate
					ElementalClass="Fire"
					SpellElement="Fire"
					SkillCost=TIER_4_COST
					Copyable=5
					Distance=50
					DamageMult=10
					Radius=1
					Piercing=1
					PiercingBang=1
					AccMult = 1.175
					EndEffectiveness = 0.5
					Dodgeable=-1
					Deflectable=-1
					Speed=0
					ManaCost=15
					Cooldown=60
					IconLock='BLANK.dmi'
					Trail='Trail - Plasma.dmi'
					Variation=0
					ActiveMessage="invokes: <font size=+1>ERASE!</font size>"
					verb/Disable_Innovate()
						set category = "Other"
						set hidden = 1
						disableInnovation(usr)
					adjust(mob/p)
						var/asc = p.AscensionsAcquired
						if(!altered)
							if(p.isInnovative(KEYBLADE_MAGIC, "Any") && !isInnovationDisable(p))
								if(p.passive_handler.Get("HotHundred") || p.passive_handler.Get("Warping"))
									EndEffectiveness = 0.5
									Radius=1
									MultiShot=0
									Distance = 50
									DamageMult=6
								else
									EndEffectiveness = 0.25
									Radius = 2
									MultiShot = 2 + asc
									Distance = 5
									DamageMult = 3 + asc
									DamageMult /= MultiShot
							else
								EndEffectiveness = 0.5
								Radius=1
								MultiShot=0
								Distance = 50
								DamageMult=6


					verb/Disintegrate()
						set category="Skills"
						adjust(usr)
						usr.UseProjectile(src)
				Meteor
					ElementalClass="Fire"
					SpellElement="Earth"
					SkillCost=TIER_4_COST
					Copyable=5
					Distance=50
					DamageMult=12
					Dodgeable=-1
					AccMult = 1.175
					Speed=2
					EndEffectiveness = 0.5
					ManaCost=15
					Cooldown=60
					IconLock='Boulder Normal.dmi'
					IconSize=1
					LockX=-36
					LockY=-36
					Variation=0
					ZoneAttack=1
					ZoneAttackX=6
					ZoneAttackY=6
					Homing=1
					LosesHoming=100
					HyperHoming=1
					FireFromEnemy=1
					Radius=1
					Shattering=10
					Scorching=10
					Variation=0
					Explode=2
					Hover=1
					ActiveMessage="invokes: <font size=+1>METEO!</font size>"
					verb/Disable_Innovate()
						set category = "Other"
						set hidden = 1
						disableInnovation(usr)
					adjust(mob/p)
						if(!altered)
							if(p.isInnovative(KEYBLADE_MAGIC, "Any") && !isInnovationDisable(p))
								var/asc = p.AscensionsAcquired
								ManaCost = clamp(p.ManaAmount, 15,100)
								Blasts = ManaCost/(4+asc)
								ZoneAttack=1
								ZoneAttackX=18
								ZoneAttackY=18
								Homing=1
								LosesHoming=75
								HyperHoming=1
								Speed=1.25
								EndEffectiveness=0.75
								IconSize=randValue(0.8,1.5)
								DamageMult = 7 + (asc)
								DamageMult/=Blasts
							else
								ManaCost=15
								Blasts = 0
								ZoneAttack=1
								ZoneAttackX=6
								ZoneAttackY=6
								Homing=1
								LosesHoming=100
								HyperHoming=1
								Speed=2
								IconSize=1
								DamageMult=11
					verb/Meteor()
						set category="Skills"
						adjust(usr)
						usr.UseProjectile(src)


				Uber_Shots
					Cooldown=150
					AccMult=25
					Distance=50
					ManaCost=15
					Charge=1
					Dodgeable=0
					Deflectable=0
					Variation=0
					Hellfire_Nova
						ElementalClass="Fire"
						SpellElement="Fire"
						SignatureTechnique=1
						SignatureName="Advanced Fire Magic"
						Distance=50
						DamageMult=4
						MultiHit=5
						MenuIcon="HellfireNova"
						Instinct=2
						Radius=1
						Knockback=10
						Explode=2
						Scorching=3
						Toxic=3
						Cooldown=150
						IconLock='Hellnova.dmi'
						LockX=-158
						LockY=-169
						IconChargeOverhead=2
						IconSize=0.01
						IconSizeGrowTo=0.2
						Variation=0
						adjust(mob/p)
							DamageMult = initial(DamageMult)
						verb/Hellfire_Nova()
							set category="Skills"
							adjust(usr)
							usr.UseProjectile(src)


			Sword
				NeedsSword=1
				StrScaling=1
				ForScaling=0
				EndEffectiveness=1
				Slashing=1
				ChargeIcon='BLANK.dmi'
				ChargeMessage="grips the handle of their blade strongly!"

				TougaHyoujin
					NoTransplant=1
					Distance=30
					DamageMult=2//big boi damage that was from multihits
					MultiHit=5;
					Knockback=1
					Dodgeable=0
					Freezing=10
					Stunner=3;
					Cooldown=60
					IconLock='Air Render.dmi'
					Radius=2
					IconSize=2
					Charge=0.5
					ManaCost=10;
					ChargeMessage="evokes the power of Yukianesa into a freezing slash!"
					verb/Touga_Hyoujin()
						set category="Skills"
						usr.UseProjectile(src)

				KokujinShippu
					NoTransplant=1
					name="Void Formation: Gale"
					Distance=30
					DamageMult=3
					MultiHit=5
					Knockback=1
					Dodgeable=0
					Cooldown=60
					IconLock='Air Render.dmi'
					Radius=2
					IconSize=3
					StrScaling=1
					Charge=0.5
					Stunner=3
					ManaCost=10;
					ActiveMessage="aims to rend their opponents apart with <b>Kokujin: SHIPPU</b>!"
					verb/Kokujin_Shippu()
						set category="Skills"
						set name="Void Formation: Gale"
						usr.UseProjectile(src)

				AirRender
					SkillCost=10
					Copyable=1
					Distance=10
					DamageMult=0.2
					MultiShot=5
					EnergyCost=0.5
					Cooldown=5
					IconLock='Air Render.dmi'
					verb/Air_Render()
						set category="Skills"
						usr.UseProjectile(src)
				UnerringSlice
					SkillCost=20
					Copyable=2
					Distance=10
					DamageMult=0.5
					Radius=1
					MultiShot=3
					EnergyCost=1
					Cooldown=5
					IconLock='Air Render.dmi'
					IconSize=1.5
					verb/Unerring_Slice()
						set category="Skills"
						usr.UseProjectile(src)
				BoundlessCut
					SkillCost=20
					Copyable=2
					Distance=10
					DamageMult=0.2
					MultiShot=5
					Piercing=1
					EnergyCost=1
					IconLock='Air Render.dmi'
					EndEffectiveness=1
					Cooldown=0.5
					verb/Boundless_Cut()
						set category="Skills"
						usr.UseProjectile(src)

				Scathing_Breeze
					SkillCost=TIER_4_COST
					Copyable=4
					Distance=20
					DamageMult=1.8
					AccMult = 1.25
					Radius=1
					ZoneAttack=1
					ZoneAttackX=0
					ZoneAttackY=0
					FireFromSelf=1
					FireFromEnemy=0
					MultiHit=5
					Knockback=1
					Charge=0.5
					EnergyCost=2
					Cooldown=75
					IconSize=2
					Variation=0
					IconLock='Air Render.dmi'
					verb/Scathing_Breeze()
						set category="Skills"
						usr.UseProjectile(src)
				Wind_Scar
					SkillCost=TIER_4_COST
					Copyable=5
					Distance=120
					DamageMult=1.05
					AccMult = 1.5
					Radius=1
					MenuIcon="WindScar"
					ZoneAttack=1
					ZoneAttackX=0
					ZoneAttackY=0
					FireFromSelf=1
					FireFromEnemy=0
					Blasts=5
					Delay=1
					Knockback=1
					Charge=1
					EnergyCost=5
					Cooldown=18
					IconSize=2
					Variation=8
					IconLock='Air Render.dmi'
					verb/Wind_Scar()
						set category="Skills"
						usr.UseProjectile(src)
				Backlash_Wave
					SkillCost=TIER_4_COST
					Copyable=5
					Distance=30
					DamageMult=2.0
					AccMult = 1.5
					Radius=1
					ZoneAttack=1
					ZoneAttackX=0
					ZoneAttackY=0
					FireFromSelf=1
					FireFromEnemy=0
					MultiHit=2
					Devour=1
					Knockback=1
					MenuIcon="BacklashWave"
					EnergyCost=5
					Cooldown=18
					IconLock='TornadoDirected.dmi'
					IconSize=2
					LockX=-8
					LockY=-8
					Variation=0
					Trail='TornadoDirected.dmi'
					TrailSize=2
					TrailX=-8
					TrailY=-8
					verb/Backlash_Wave()
						set category="Skills"
						if(world.time - usr.last_ranged_hit_time > 15)
							usr << "<font color='red'>There is nothing to turn back - Backlash Wave answers only a ranged attack that just struck you.</font>"
							return
						DamageMult = 2.0 + min(usr.last_ranged_hit_power, 4) / 3
						usr.last_ranged_hit_power = 0
						usr.UseProjectile(src)
				Air_Carve
					SkillCost=TIER_4_COST
					Copyable=5
					Distance=20
					DamageMult=1.6
					AccMult = 1.5
					MultiShot=3
					Knockback=1
					EnergyCost=5
					Cooldown=18
					Homing=1
					MenuIcon="AirSlash"
					Hover=15
					DartAtAttacker=1
					IconLock='Scarring Breeze.dmi'
					IconSize=0.35
					LockX=-32
					LockY=-32
					Variation=0
					verb/Air_Carve()
						set category="Skills"
						usr.UseProjectile(src)
				Phantom_Howl
					SkillCost=TIER_4_COST
					Copyable=5
					Distance=20
					DamageMult=4.75
					AccMult = 1.25
					Radius=1
					ZoneAttack=1
					ZoneAttackX=0
					MenuIcon="PhantomHowl"
					ZoneAttackY=0
					FireFromSelf=1
					FireFromEnemy=0
					Knockback=1
					Charge=0.5
					EnergyCost=5
					Cooldown=18
					EnergyBurn=6
					IconSize=2
					Variation=0
					IconLock='Air Render.dmi'
					verb/Phantom_Howl()
						set category="Skills"
						usr.UseProjectile(src)

				Bard
					StrScaling=1
					ForScaling=1
					EndEffectiveness=1
					IconLock='Soundwave.dmi'
					LockX=0
					LockY=0
					Slashing=0
					Bardic_Riff
						Distance=15
						DamageMult=1
						MultiShot=5
						Homing=1
						EnergyCost=0.5
						Explode=1
						Cooldown=30
						verb/Bardic_Riff()
							set category="Skills"
							usr.UseProjectile(src)
					Bardic_Scream
						Distance=30
						DamageMult=1.15
						AccMult=2
						Radius=1
						MultiHit=5
						Knockback=1
						Charge=1
						EnergyCost=5
						Explode=1
						Cooldown=60
						IconSize=2
						Variation=0
						ChargeMessage="clears their throat..."
						ActiveMessage="lets loose with a bardic wail!!"
						verb/Bardic_Scream()
							set category="Skills"
							usr.UseProjectile(src)

			Beams
				Area="Beam"
				NoGCD=1
				Variation=0
				IconLock='Beam14.dmi'
				IconSize=1
				AccMult = 1.175
				Knockback=1
				Deflectable=-1
				Distance=50
				density=0
				BeamTime=50
				OnHeldRelease(mob/p, benefit, sweet_spot_hit)
					if(!HeldBeam || !p)
						return
					if(p.Beaming)
						return
					src.Charging = 1
					p.Beaming = 1
					p.BeamCharging = 0.5 + max(benefit, 0) * glob.HELD_BEAM_SPAN_PER_SEC * ChargePeriod
					p.UseProjectile(src)
					if(p.Beaming == 1)
						p.Beaming = 0
						p.BeamFiringVolley = 0
						src.Charging = 0
						p.BeamCharging = 0.5
				//Racial ish if it ever works
				MysticAttack
					CritEffectiveness=0
					density=1
					StrScaling=1
					ForScaling=0
					DamageMult=0.0286
					AccMult=2
					BeamTime=5
					Distance=5
					Immediate=1
					ChainBeam=1
					Striking=1
					Cooldown=90
					IconLock='namekarm.dmi'
					verb/Mystic_Attack()
						set category="Skills"
						if(usr.Beaming==2)
							return
						usr.UseProjectile(src)
				//relic
				BeamPunchProjectile
					CritEffectiveness=0
					DamageMult=0.0286
					Dodgeable=0
					Knockback=2
					BeamTime=20
					Distance=20
					IconLock='Beam21.dmi'

////UNIVERSAL
//T1 is up above
//T2 is up above
//T3 has damage mult 3 - 5.
				Ray
					CritEffectiveness=0
					SkillCost=120
					Copyable=3
					Distance=30
					DamageMult=0.0857
					Knockback=1
					BeamTime=20
					IconLock='Beam8.dmi'
					Cooldown=45
					EnergyCost=1
					HeldSkill=TRUE
					HeldBeam=TRUE
					ChargePeriod=2
					verb/Ray()
						set category="Skills"
						usr.BeginHeldSkill(src)
				Eraser_Gun
					NewCost = TIER_2_COST
					NewCopyable = 3
					SkillCost=120
					Copyable=4
					MenuIcon="EraserGun"
					Distance=50
					DamageMult=0.62
					HeldVulnerability=0.25
					Knockback=1
					BeamTime=10
					IconLock=EFX92_HIT_ERASER
					Cooldown=18
					EnergyCost=2
					HeldSkill=TRUE
					HeldBeam=TRUE
					ChargePeriod=2.5
					CritEffectiveness=0
					verb/Eraser_Gun()
						set category="Skills"
						usr.BeginHeldSkill(src)
				Shine_Ray
					NewCost = TIER_2_COST
					NewCopyable = 3
					SkillCost=120
					Copyable=4
					Distance=15
					MenuIcon="ShineRay"
					DamageMult=0.28
					Knockback=0
					BeamTime=10
					IconLock=EFX92_HIT_SHINE
					Cooldown=12
					EnergyCost=2
					HeldSkill=TRUE
					HeldBeam=TRUE
					ChargePeriod=1.5
					CritEffectiveness=0
					verb/Shine_Ray()
						set category="Skills"
						usr.BeginHeldSkill(src)
				Shine_Ray_Prism
					Copyable=0
					Distance=6
					DamageMult=0.24
					Knockback=0
					Cooldown=0
					EnergyCost=0
					IconLock=EFX92_HIT_SHINE
					CritEffectiveness=0
				Gamma_Ray
					NewCost = TIER_2_COST
					NewCopyable = 3
					SkillCost=120
					Copyable=4
					DamageMult=0.46
					MenuIcon="GammaRay"
					Distance=50
					Knockback=1
					BeamTime=10
					IconLock=EFX92_HIT_GAMMA
					Cooldown=10
					EnergyCost=2
					CritChanceBonus=15
					CritEffectiveness=1
					HeldSkill=TRUE
					HeldBeam=TRUE
					ChargePeriod=1
					verb/Gamma_Ray()
						set category="Skills"
						usr.BeginHeldSkill(src)
				Piercer_Ray
					NewCost = TIER_2_COST
					NewCopyable = 3
					SkillCost=120
					Copyable=4
					DamageMult=0.55
					MenuIcon="PiercerRay"
					Distance=50
					Knockback=0
					BeamTime=10
					IconLock=EFX92_HIT_PIERCER
					Cooldown=25
					EnergyCost=2
					Piercing=1
					EndEffectiveness=0.75
					HeldSkill=TRUE
					HeldBeam=TRUE
					ChargePeriod=3
					CritEffectiveness=0
					verb/Piercer()
						set category="Skills"
						usr.BeginHeldSkill(src)
//T4 is above and also in Autohits.

//T5 has damage mult 5, usually. Divine_Atonement moved to Races/Makaioshins/MakaioshinRacials.dm
				The_Original_Kamehameha
					CritEffectiveness=0
					DamageMult=0.0571
					ChargeRate = 8
					MenuIcon = "Kamehameha"
					Dodgeable = 0
					IconLock='BeamKHH.dmi'
					Instinct=4
					Knockback=2
					BeamTime=12
					Distance=30
					Immediate=1
				Kamehameha//Well rounded
					SignatureTechnique=1
					DamageMult=0.38
					Dodgeable=0
					MenuIcon = "Kamehameha"
					IconLock=EFX92_HIT_KAME
					Cooldown=12
					EnergyCost=3
					Instinct=1
					BeamTime=10
					HeldSkill=TRUE
					HeldBeam=TRUE
					ChargePeriod=2
					CritEffectiveness=0
					ClashBonus=0.15
					verb/Kamehameha()
						set category="Skills"
						usr.BeginHeldSkill(src)
				Motionless_Kamehameha//Well rounded
					PreRequisite=list("/obj/Skills/Projectile/Beams/Kamehameha")
					SignatureTechnique=1
					DamageMult=0.45
					MenuIcon="MotionlessKamehameha"
					Dodgeable=0
					IconLock=EFX92_HIT_MOTIONLESS
					Cooldown=15
					EnergyCost=4
					Instinct=1
					BeamTime=10
					HeldSkill=TRUE
					HeldBeam=TRUE
					ChargePeriod=2.5
					CritEffectiveness=0
					OnHeldRelease(mob/p, benefit, sweet_spot_hit)
						if(p && p.last_ranged_hit_time && world.time - p.last_ranged_hit_time <= 15)
							benefit = 1
						..(p, benefit, sweet_spot_hit)
					verb/Motionless_Kamehameha()
						set category="Skills"
						usr.BeginHeldSkill(src)

				Galic_Gun
					SignatureTechnique=1
					DamageMult=0.56
					Dodgeable=0
					IconLock=EFX92_HIT_GALIC
					Cooldown=15
					EnergyCost=4
					MenuIcon="GalicGun"
					Instinct=1
					BeamTime=10
					HeldSkill=TRUE
					HeldBeam=TRUE
					ChargePeriod=2.5
					CritEffectiveness=0
					OnHeldRelease(mob/p, benefit, sweet_spot_hit)
						if(!p)
							return
						var/b = min(max(benefit, 0), 1)
						var/efrac = p.EnergyMax > 0 ? min(p.Energy / p.EnergyMax, 1) : 0
						var/spend = p.Energy * 0.25 * b
						if(spend > 0)
							p.LoseEnergy(spend)
						..(p, b * efrac, sweet_spot_hit)
					verb/Galic_Gun()
						set category="Skills"
						usr.BeginHeldSkill(src)
				Final_Crash
					PreRequisite=list("/obj/Skills/Projectile/Beams/Galic_Gun")
					SignatureTechnique=1
					DamageMult=0.54
					Dodgeable=0
					IconLock=EFX92_HIT_FINAL_CRASH
					Cooldown=12
					EnergyCost=3
					Instinct=1
					MenuIcon="FinalCrash"
					BeamTime=10
					HeldSkill=TRUE
					HeldBeam=TRUE
					ChargePeriod=1
					CritEffectiveness=0
					verb/Final_Crash()
						set category="Skills"
						usr.BeginHeldSkill(src)

				Dodompa//Penetrate, high charge and low distance
					SignatureTechnique=1
					DamageMult=0.32
					EndEffectiveness=0.75
					Dodgeable=0
					Distance=10
					IconLock=EFX92_HIT_DODOMPA
					Cooldown=12
					EnergyCost=3
					Instinct=1
					MenuIcon="Dodompa"
					BeamTime=10
					HeldSkill=TRUE
					HeldBeam=TRUE
					ChargePeriod=2
					CritEffectiveness=0
					OnHeldRelease(mob/p, benefit, sweet_spot_hit)
						..(p, 0.9 + min(max(benefit, 0), 1) * 0.1, sweet_spot_hit)
					verb/Dodompa()
						set category="Skills"
						usr.BeginHeldSkill(src)
				Killer_Shine
					PreRequisite=list("/obj/Skills/Projectile/Beams/Dodompa")
					SignatureTechnique=1
					var/tmp/feint_last = 0
					DamageMult=0.38
					EndEffectiveness=0.75
					Dodgeable=0
					Distance=10
					MenuIcon="KillerShine"
					IconLock=EFX92_HIT_KILLER
					Cooldown=12
					EnergyCost=3
					Instinct=1
					BeamTime=10
					HeldSkill=TRUE
					HeldBeam=TRUE
					ChargePeriod=2
					CritEffectiveness=0
					OnHeldRelease(mob/p, benefit, sweet_spot_hit)
						if(p && benefit < 0.25)
							if(world.time - feint_last >= 10)
								feint_last = world.time
								if(!EnergyFXFeint(p))
									KenShockwave(p, icon='KenShockwaveFocus.dmi', Size=0.5, Blend=2, Time=2)
								OMsg(p, "<b>[p] flashes a blinding feint!</b>")
							return
						..(p, benefit, sweet_spot_hit)
					verb/Killer_Shine()
						set category="Skills"
						usr.BeginHeldSkill(src)
//T6 will be in Big Beams.

//FUSION TECH
				Galic_Kamehameha
					CritEffectiveness=0
					DamageMult=0.2286
					IconLock='BeamGKH.dmi'
					ChargeIcon=1
					EnergyCost=15
					Cooldown=300
					Instinct=2
					HeldSkill=TRUE
					HeldBeam=TRUE
					ChargePeriod=4
					verb/Galic_Kamehameha()
						set category="Skills"
						usr.BeginHeldSkill(src)
//TIER S
//SAINT SEIYA
				Saint_Seiya
					Soaring_Mountain_Dragon
						CritEffectiveness=0
						AttackReplace=1
						CosmoPowered=1
						EndEffectiveness=0.25
						DamageMult=0.6
						MultiHit=4
						BeamTime=7
						Immediate=1
						Dodgeable=0
						Piercing=0
						Striking=0
						Knockback=3
						Distance=20
						IconLock='Rozan_Beam.dmi'
						IconSize=1
						LockX=0
						LockY=0
						ChargeIcon=1
						ChargeMessage="focuses their Cosmo in a form of a fierce beast!"
						ActiveMessage="unleashes the power of the Dragon with a straight strike!"
						Cooldown=150
						verb/Soaring_Mountain_Dragon()
							set category="Skills"
							set name="Rozan Ryu Hishou"
							usr.UseProjectile(src)
					Soaring_Dragon_Lord
						CritEffectiveness=0
						CosmoPowered=1
						StrScaling=1
						EndEffectiveness=0.25
						DamageMult=0.6
						BeamTime=15
						Dodgeable=0
						Deflectable=0
						Immediate=1
						Piercing=1
						Striking=1
						Knockback=1
						Distance=50
						IconLock='Rozan_Beam.dmi'
						IconSize=1
						LockX=0
						LockY=0
						ChargeIcon=1
						ChargeMessage="focuses their Cosmo in a form of a fierce beast!"
						ActiveMessage="unleashes the power of the Dragon with a straight strike!"
						Cooldown=150
						verb/Soaring_Dragon_Lord()
							set category="Skills"
							set name="Rozan Ryu Hishou"
							usr.UseProjectile(src)
					Nebula_Chain
						CritEffectiveness=0
						NeedsSword=1
						density=1
						StrScaling=0.75
						ForScaling=0.75
						DamageMult=0.1714
						Speed=1
						AccMult = 1.15
						Crippling = 5
						BeamTime=7
						Distance=7
						Immediate=1
						ChainBeam=1
						Striking=1
						IconLock='Chain.dmi'
						ActiveMessage="unleashes their Nebula Chain to keep their foes away!"
						Cooldown=30
						verb/Nebula_Chain()
							set category="Skills"
							if(usr.Beaming==4)
								return
							usr.UseProjectile(src)
				Big
					AllOutAttack=1
					Radius=1
					Dodgeable=-1
					Knockback=1
					ComboMaster=1
					Super_Dodompa//Penetrate, high charge and low distance
						PreRequisite=list("/obj/Skills/Projectile/Beams/Dodompa")
						SignatureTechnique=2
						DamageMult=1.35
						Distance=15
						IconLock=EFX92_HIT_SUPER_DODOMPA
						IconSize=1.5
						Cooldown=45
						EnergyCost=10
						BeamTime=10
						MenuIcon="SuperDodompa"
						HeldSkill=TRUE
						HeldBeam=TRUE
						ChargePeriod=3
						HomingBeam=1
						CritEffectiveness=0
						verb/Super_Dodompa()
							set category="Skills"
							usr.BeginHeldSkill(src)

					Super_Kamehameha
						PreRequisite=list("/obj/Skills/Projectile/Beams/Kamehameha")
						StrScaling = 0
						ForScaling = 1
						SignatureTechnique=2
						DamageMult=1.56
						MenuIcon="SuperKamehameha"
						Distance=60
						IconLock=EFX92_HIT_SUPER
						IconSize=2
						Cooldown=60
						BeamTime=10
						EnergyCost=12
						HeldSkill=TRUE
						HeldBeam=TRUE
						ChargePeriod=4
						SustainPour=10
						CritEffectiveness=0
						verb/Super_Kamehameha()
							set category="Skills"
							usr.BeginHeldSkill(src)
					True_Kamehameha
						AttackReplace=1
						StrScaling = 0
						ForScaling = 1
						DamageMult=2.95
						Distance=60
						IconLock=EFX92_HIT_TRUE
						IconSize=2
						EnergyCost=0
						Cooldown=0
						BeamTime=10
						CritEffectiveness=0
						ClashBonus=0.3

					Final_Flash
						SignatureTechnique=2
						DamageMult=1.3
						Distance=60
						IconLock=EFX92_HIT_FINAL_FLASH
						IconSize=2
						MenuIcon="FinalFlash"
						EnergyCost=12
						Cooldown=60
						BeamTime=10
						HeldSkill=TRUE
						HeldBeam=TRUE
						HeldBeamUncapped=TRUE
						ChargePeriod=5
						CritEffectiveness=0
						verb/Final_Flash()
							set category="Skills"
							usr.BeginHeldSkill(src)
					Final_Shine
						DamageMult=2.8
						Distance=60
						StrScaling = 1
						ForScaling = 0
						IconLock=EFX92_HIT_FINAL_SHINE
						IconSize=2
						EnergyCost=0
						Cooldown=0
						BeamTime=10
						HomingBeam=1
						CritEffectiveness=0

					Super_Dragon_Beam
						CritEffectiveness=0
						AttackReplace=1
						StrScaling=1
						ForScaling=1
						DamageMult=0.3429
						BeamTime=50
						Immediate=1
						ComboMaster=0
						Knockback=1
						Piercing=1
						Stunner=1
						Distance=150
						IconLock='DragonFist.dmi'
						IconSize=1
						LockX=-16
						LockY=-16

//FUSION TECHS
					Final_Kamehameha
						CritEffectiveness=0
						DamageMult=0.4286
						Distance=150
						IconLock='BeamKHH.dmi'
						IconSize=2
						ChargeIcon=1
						EnergyCost=30
						Cooldown=360
						HeldSkill=TRUE
						HeldBeam=TRUE
						ChargePeriod=5
						verb/Final_Kamehameha()
							set category="Skills"
							usr.BeginHeldSkill(src)

					Big_Bang_Kamehameha
						AttackReplace=1
						Area="Blast"
						Charge=1
						DamageMult=0.4571
						Speed=0
						Knockback=30
						Piercing=1
						Variation=0
						IconLock='SupernovaBlue.dmi'
						IconSize=0.05
						LockX=-158
						LockY=-169
						IconChargeOverhead=1/32
						IconSizeGrowTo=0.3
						Trail='TrailBBK.dmi'
						TrailSize=1
						Cooldown=360
						verb/Big_Bang_Kamehameha()
							set category="Skills"
							usr.UseProjectile(src)

					Saint_Seiya
						Aurora_Execution
							CosmoPowered=1
							GodPowered=0.25
							Stream=2
							EndEffectiveness=1
							DamageMult=0.2857
							Knockback=0
							Radius=0
							Piercing=1
							Stunner=4
							Freezing=4
							Distance=50
							BeamTime=50
							IconLock='SnowBurst.dmi'
							IconSize=1
							IconVariance=1
							LockX=0
							LockY=0
							Variation=16
							ChargeIcon='AquariusPot.dmi'
							ChargeIconX=-8
							ChargeIconY=14
							ChargeMessage="raises their arms and locks their hands above their head..."
							ActiveMessage="unleashes the power of Aquarius, flooding their opponent with absolute zero cold!"
							Cooldown=150
							HeldSkill=TRUE
							HeldBeam=TRUE
							ChargePeriod=4
							verb/Aurora_Execution()
								set category="Skills"
								if(usr.SagaLevel<5 && usr.HealthPct()>15 && !usr.InjuryAnnounce)
									usr << "You can't use this technique except when in a dire pinch!"
									return
								usr.BeginHeldSkill(src)
						Beam_of_Libra
							UnarmedOnly=1
							GodPowered=0.25
							DamageMult=0.2571
							StrScaling=1
							ForScaling=0
							EndEffectiveness=1
							Dodgeable=-1
							Radius=1
							density=1
							ChainBeam=1
							Striking=1
							Immediate=1
							ComboMaster=0
							Distance=3
							BeamTime=3
							Knockback=1
							ActiveMessage="uses the three-pronged staff to deliver a light-speed thrust!"
							IconLock='ChainLibra.dmi'
							Cooldown=150
							verb/Beam_of_Libra()
								set category="Skills"
								usr.UseProjectile(src)
					Jagan
						Dragon_of_the_Darkness_Flame
							DamageMult=0.2
							StrScaling=1
							ForScaling=1
							EndEffectiveness=1
							Distance=40
							Dodgeable=-1
							WoundCost=5
							MaimCost=1
							IconSize=1.5
							Scorching=1
							Toxic=1
							IconLock='DOTDF-Beam.dmi'
							LockX=0//these are
							LockY=0//fkcuk
							Cooldown=300
							HeldSkill=TRUE
							HeldBeam=TRUE
							ChargePeriod=4
							verb/Dragon_of_the_Darkness_Flame()
								set category="Skills"
								usr.BeginHeldSkill(src)
					Vaizard
						Cero
							DamageMult=0.4286
							Cooldown=150
							ManaCost=10
							Distance=40
							IconLock='Cero2.dmi'
							IconSize=2
							LockX=0
							LockY=0
							SBuffNeeded="Vaizard Mask"
							HeldSkill=TRUE
							HeldBeam=TRUE
							ChargePeriod=3
							verb/Cero()
								set category="Skills"
								usr.BeginHeldSkill(src)
					Eight_Gates
						Daytime_Tiger
							UnarmedOnly=1
							DamageMult=0.1143
							StrScaling=1
							ForScaling=0
							EndEffectiveness=1
							BeamTime=10
							Immediate=1
							GateNeeded=7
							Distance=60
							Dodgeable=-1
							Deflectable=-1
							IconLock='BeamBig8.dmi'
							LockX=-16
							LockY=-16
							Cooldown=10800
							adjust(mob/p)
								DamageMult = (4 + (p.SagaLevel * 1)) / 35
								Cooldown = 240 - (p.SagaLevel * 15)
							verb/Daytime_Tiger()
								set category="Skills"
								usr.UseProjectile(src)
					Ansatsuken
						Denjin_Hadookie
							ManaCost=100
							UnarmedOnly=1
							DamageMult=0.1714
							ChargeRate=3
							StrScaling=1
							ForScaling=1
							EndEffectiveness=1
							Distance=60
							Dodgeable=-1
							Deflectable=-1
							BeamTime=50
							IconLock='BeamBig5.dmi'
							LockX=-16
							LockY=-16
							Cooldown=-1
							SBuffNeeded="Denjin Renki"
							Paralyzing=1
							verb/Denjin_Hadookie()
								set category="Skills"
								usr<<"Why? lol"


////Racials
				Ice_Dragon
					Dodgeable=0
					BeamTime=5
					Immediate=1
					DamageMult=5
					Distance=20
					Freezing=0.2
					Cooldown=90
					IconLock='Ice Beam.dmi'
					IconSize=1
					LockX=0
					LockY=0
					verb/Ice_Dragon()
						set category="Skills"
						usr.UseProjectile(src)



mob
	proc
		UseProjectile(var/obj/Skills/Projectile/Z, noGCD = FALSE)
			CharacterRigStop()
			. = TRUE
			if(HeldSkillBlocksAction(Z)) return FALSE
			if(Z.Continuous && Z.ContinuousOn)
				Z.ContinuousOn = 0
				src.ContinuousAttacking = 0
				Z.Cooldown()
				return TRUE
			if(!noGCD && GCDBlocked(Z)) return FALSE
			if(src.passive_handler.Get("Silenced"))
				src << "You can't use [Z] you are silenced!"
				return FALSE
			if(src.passive_handler.Get("HotHundred") || src.passive_handler.Get("Warping") || (src.AttackQueue && src.AttackQueue.Combo))
				Z.while_warping = TRUE
			else
				Z.while_warping = FALSE
			if(src.Stasis)
				return FALSE
			if(src.Airborne)
				return FALSE
			if(src.OnMagicalVehicle())
				src << "<font color='red'>You can't use skills while on a magical vehicle!</font>"
				return FALSE
			if(!Z.heavenlyRestrictionIgnore&&Secret=="Heavenly Restriction" && secretDatum?:hasRestriction("Projectiles"))
				return FALSE
			if(!Z.heavenlyRestrictionIgnore&&Secret=="Heavenly Restriction" && secretDatum?:hasRestriction("All Skills"))
				return FALSE
			if(!Z.heavenlyRestrictionIgnore&&Z.NeedsSword && Secret=="Heavenly Restriction" && secretDatum?:hasRestriction("Armed Skills"))
				return FALSE
			if(!Z.heavenlyRestrictionIgnore&&Z.UnarmedOnly && Secret=="Heavenly Restriction" && secretDatum?:hasRestriction("Unarmed Skills"))
				return FALSE
			if(Z.Sealed)
				src << "You can't use [Z] it is sealed!"
				return FALSE
			if(Z.RequiresWill)
				if(src.Will < Z.RequiresWill)
					src << "Your Will isn't high enough to use [Z]!"
					return FALSE
			var/obj/Items/check = EquippedFlyingDevice()
			if(istype(check))
				check.ObjectUse(src)
				src << "You are knocked off your flying device!"
			if(Z.PartyReq) //I'll throw this into a PartyReqCheck() proc when I have more things use this
				var/HeroPresent = 0
				for(var/mob/player in src.party.members)
					if(player == src)
						continue
					if(player.RebirthHeroType=="Cyan") //it might be possible to pass on abilities to the other hero type in the future, so I think this is the most graceful way to handle it
						HeroPresent++
				if(!HeroPresent)
					src<<"You lack the required party member to use this."
					return
			if(Z.MagicNeeded&&!src.HasLimitlessMagic())
				if(src.HasMechanized()&&src.HasLimitlessMagic()!=1)
					src << "You lack the ability to use magic!"
					return
				if(src.HasMagicTaken())
					src << "Your mana circuits are too damaged to use magic! (until [time2text(src.MagicTaken, "DDD MMM DD hh:mm:ss")])"
					return;
				if(Z.Copyable>=3||!Z.Copyable)
					if(!src.HasSpellFocus(Z))
						src << "You need a spell focus to use [Z]."
						return 0
			if(Z.AssociatedGear)
				if(!Z.AssociatedGear.InfiniteUses)
					if(Z.Integrated)
						if(Z.AssociatedGear.IntegratedUses<=0)
							usr << "Your [Z] is out of power!"
							if(src.ManaAmount>10)
								src << "Your integrated [Z] automatically replinishes its power!"
								src.LoseMana(10)
								Z.AssociatedGear.IntegratedUses=Z.AssociatedGear.IntegratedMaxUses
							return 0
					else
						if(Z.AssociatedGear.Uses<=0)
							usr << "Your [Z] is out of power!"
							return 0
			if(!Z.Charging)//Only beams get this exception
				if(!src.CanAttack(3)&&!Z.AttackReplace)
					return 0
				if(Z.Using)
					return 0
				if(Z.ZoneAttack&&Z.FireFromEnemy)
					if(!src.Target)
						src << "You need a target to use this."
						return FALSE
					if(src.z!=src.Target.z)
						src << "You have to be on the same z-plane to use this technique."
						return FALSE
					if(src.Target.x>src.x+50||src.Target.x<src.x-50||src.Target.y>src.y+50||src.Target.y<src.y-50)
						src << "They're out of range..."
						return FALSE
					if(src.Target==src)
						src << "You can't target yourself to use this."
						return FALSE
				if(Z.MultiShots==0)
					if(!Z.AllOutAttack)
						if(Z.HealthCost)
							if(src.HealthPct()<Z.HealthCost*glob.WorldDamageMult)
								return 0
						if(Z.WoundCost)
							if(src.TotalInjury+Z.WoundCost*glob.WorldDamageMult>99)
								return 0
						if(Z.EnergyCost)
							var/drain = passive_handler["Drained"] ? Z.EnergyCost * (1 + passive_handler["Drained"]/10) : Z.EnergyCost
							if(src.Energy<drain)
								if(!src.CheckSpecial("One Hundred Percent Power")&&!src.CheckSpecial("Fifth Form")&&!CheckActive("Eight Gates"))
									return 0
						if(Z.FatigueCost)
							if(src.TotalFatigue+Z.FatigueCost>99)
								return 0
						if(Z.IsSpell && !src.SpellPreCast(Z))
							return FALSE
						if(Z.ManaCost && !src.HasDrainlessMana())
							var/drain = Z.ManaCost
							drain *= src.ChakraCostMult(Z) * src.SpellCostMult(Z)
							if(drain <= 0)
								drain = 0.5
							if(!src.TomeSpell(Z))
								if(src.ManaAmount<drain)
									src << "You don't have enough mana to activate [Z]."
									return FALSE
							else
								if(src.ManaAmount<drain*(1-(0.45*src.TomeSpell(Z))))
									src << "You don't have enough mana to activate [Z]."
									return FALSE
						if(Z.CapacityCost)
							if(src.TotalCapacity+Z.CapacityCost>99)
								return
						if(Z.CorruptionCost)
							if(Corruption - Z.CorruptionCost < 0)
								src << "You don't have enough Corruption to activate [Z]"
								return FALSE

			if(Z.NeedsHealth)
				if(src.HealthPct() > Z.NeedsHealth*(1-src.HealthCut))
					src << "You can't use [Z] before you're below [Z.NeedsHealth*(1-src.HealthCut)]% health!"
					return
			if(Z.NeedsSword)
				if(!src.EquippedSword())
					if(!src.HasBladeFisting()&& !src.UsingBattleMage())
						src << "You need a sword to use this technique!"
						return
			if(Z.NeedsGun)
				if(!src.EquippedGun())
					src << "You need a gun to use this technique!"
					return
			if(Z.NoGun)
				if(src.EquippedGun())
					src << "You can't use a gun with this technique!"
					return

			if(Z.FocusShifter)
				src.ActivateFocusShift(Z.FocusShiftType, Z.FocusShiftBoost, Z.FocusShiftTimer, Z.FocusStatIdentity())

			if(Z.UnarmedOnly)
				if(src.EquippedSword())
					if(!src.HasBladeFisting())
						src << "You can't use a sword with this technique!"
						return
				if(src.UsingBattleMage())
					src << "You can't use unarmed moves while using Battle Mage!"
					return
			if(Z.StaffOnly)
				var/obj/Items/Sword/s=src.EquippedSword()
				var/Pass=0
				if(src.EquippedStaff())
					Pass=1
				if(s)
					if(s.MagicSword)
						Pass=1
				if(!Pass)
					src << "You need a staff to use this technique!"
					return
			if(Z.StanceNeeded)
				if(src.StanceActive!=Z.StanceNeeded)
					src << "You have to be in [Z.StanceNeeded] stance to use this!"
					return
			if(Z.StyleNeeded)
				if(src.StyleActive!=Z.StyleNeeded && !src.CheckSlotless(Z.StyleNeeded))
					src << "You have to be using [Z.StyleNeeded] style to use this!"
					return
			if(Z.ABuffNeeded)
				if(!src.ActiveBuff||src.ActiveBuff.BuffName!=Z.ABuffNeeded)
					src << "You have to be in [Z.ABuffNeeded] state!"
					return
			if(Z.SBuffNeeded)
				if(Z.SBuffNeeded==-1)
					if(src.SpecialBuff)
						src << "You need to shed your special empowerments!"
						return
				else
					if(!src.SpecialBuff||src.SpecialBuff.BuffName!=Z.SBuffNeeded)
						src << "You have to be in [Z.SBuffNeeded] state!"
						return
			if(Z.GateNeeded)
				if(src.GatesActive<Z.GateNeeded)
					src << "You have to open at least Gate [Z.GateNeeded] to use this skill!"
					return
			if(Z.ClassNeeded)
				var/obj/Items/Sword/s=src.EquippedSword()
				if(s.Class!=Z.ClassNeeded && (istype(Z.ClassNeeded, /list) && !(s.Class in Z.ClassNeeded)))
					src << "You need a [istype(Z.ClassNeeded, /list) ? Z.ClassNeeded[1] : Z.ClassNeeded]-class weapon to use this technique."
					return
			if(passive_handler["WaveDancer"])
				if(can_use_style_effect("WaveDancer")) // could tie this simply to the ability. but w/e
					// we throw here
					var/obj/Skills/AutoHit/Water_Wave/ww = FindSkill(/obj/Skills/AutoHit/Water_Wave)
					if(!ww)
						ww = new()
						AddSkill(ww)
					Activate(ww)
					last_style_effect = world.time
			if(passive_handler["BloodEruption"] && Target)
				if(can_use_style_effect("BloodEruption"))
					var/be = passive_handler["BloodEruption"]
					for(var/turf/T in Turf_Circle(Target, be))
						if(!T.density)
							CHECK_TICK
							var/obj/leftOver/Blood/b = new(T, src, be)
							T.applyLeftOver(src, b, b.lifetime)
					last_style_effect = world.time
			if(Z.StormFall && !Z.StormFallHoming)
				Z.Homing=0//You can't home if you're just going down, down, in an earlier round...
			if(Z.IsSpell)
				src.SpellWeave(Z)
			if(Z.Blasts<1)
				Z.Blasts=1
			src.KiStampPassives(Z)
			if(Z.Area=="Blast"&&(!Z.Continuous))
				if(Z.MultiShot||Z.ki_shots)
					Z.MultiShots++
					if(Z.MultiFatigueExponent)
						src.GainFatigue(Z.MultiShots**Z.MultiFatigueExponent)
					if(Z.MultiShots>=(Z.ki_shots||Z.MultiShot))
						Z.MultiShots=0
						if(src.TomeSpell(Z))
							Z.Cooldown()
						else
							Z.Cooldown(p = src)
				else
					if(src.TomeSpell(Z))
						Z.Cooldown()
					else
						Z.Cooldown(p = src)
			if(Z.IsSpell && !Z.HeldSkill && !Z.Continuous)
				src.CloseCastCircles()
			if(Z.Copyable)
				spawn() for(var/mob/m in view(10, src))
					if(m.CheckSpecial("Sharingan"))
						var/copy = Z.Copyable
						var/copyLevel = getSharCopyLevel(m.SagaLevel)
						if(Z.NewCopyable)
							copy = Z.NewCopyable
						else
							copy = Z.Copyable
						if(copyLevel < copy)
							continue
						if(m.client&&m.client.address==src.client.address)
							continue
						if(!locate(Z.type, m))
							var/obj/Skills/copiedSkill = new Z.type
							m.AddSkill(copiedSkill)
							copiedSkill.Copied = TRUE
							copiedSkill.copiedBy = "Sharingan"
							m << "Your Sharingan analyzes and stores the [Z] technique you've just viewed."
				spawn() for(var/mob/m in view(2, src))
					for(var/obj/Items/Wearables/Guardian/Belt_of_Truth/W in m.contents)
						if(findtext(W.suffix, "*Equipped*"))
							var/insightLevel = m.AscensionsAcquired+1 || 1
							var/techTier = Z.Copyable
							if(insightLevel < techTier)
								continue
							if(m.client && m.client.address == src.client.address)
								continue
							if(!locate(Z.type, m))
								var/obj/Skills/copiedSkill = new Z.type
								m.AddSkill(copiedSkill)
								copiedSkill.Copied = TRUE
								copiedSkill.copiedBy = "Belt of Truth"
								m << "<font color='#bfefff'><b>Your Belt of Truth reveals divine understanding of [Z]!</b></font>"

				spawn()
					for(var/obj/Items/Tech/Security_Camera/SC in view(10, src))
						if(Z.PreRequisite.len<1)
							SC.ObservedTechniques["[Z.type]"]=Z.Copyable
			if(Z.Charge)
				if(Z.TurfShift)
					for(var/turf/t in Turf_Circle(src, Z.Distance/2))
						sleep(-1)
						TurfShift(Z.TurfShift, t, (Z.Delay*Z.Blasts), src)
				if(!Z.IconChargeOverhead)
					if(Z.CustomCharge)
						OMsg(src, "[Z.CustomCharge]")
					else
						if(Z.ChargeMessage)
							OMsg(src, "<b><font color='[Z.ChargeColor]'>[src] [Z.ChargeMessage]</font color></b>")
					src.Beaming=0.5
					if(!Z.ChargeIcon)
						if(!src.EnergyFXChargeHook(Z))
							src.Chargez("Add")
						if(src.HasQuickCast())
							sleep(10*Z.Charge/((src.GetQuickCast()+1)*(1+(src.GetKiControlMastery()*0.1))))
						else
							sleep(10*Z.Charge/(1+(src.GetKiControlMastery()*0.1)))
						src.Chargez("Remove")
					else
						if(Z.ChargeIcon!=1)
							if(!src.EnergyFXChargeHook(Z))
								if(Z.ChargeIconUnder)
									src.Chargez("Add", image(icon=Z.ChargeIcon, pixel_x=Z.ChargeIconX, pixel_y=Z.ChargeIconY), 1)
								else
									src.Chargez("Add", image(icon=Z.ChargeIcon, pixel_x=Z.ChargeIconX, pixel_y=Z.ChargeIconY), 0)
							if(src.HasQuickCast())
								sleep(10*Z.Charge/((src.GetQuickCast()+1)*(1+(src.GetKiControlMastery()*0.1))))
							else
								sleep(10*Z.Charge/(1+(src.GetKiControlMastery()*0.1)))
							src.Chargez("Remove", image(icon=Z.ChargeIcon, pixel_x=Z.ChargeIconX, pixel_y=Z.ChargeIconY))
						else
							if(!src.AuraLocked&&!src.HasKiControl())
								src.Auraz("Add")
							else
								KenShockwave(src,icon='KenShockwaveFocus.dmi',Size=0.3, Blend=2, Time=2)
							if(src.HasQuickCast())
								sleep(10*Z.Charge/((src.GetQuickCast()+1)*(1+(src.GetKiControlMastery()*0.1))))
							else
								sleep(10*Z.Charge/(1+(src.GetKiControlMastery()*0.1)))

							if(!src.AuraLocked&&!src.HasKiControl())
								src.Auraz("Remove")
					src.Beaming=0
			if(Z.Continuous)
				if(Z.CustomActive)
					OMsg(src, SkillActivationMsg(Z, "[Z.CustomActive]"))
				else
					if(Z.ActiveMessage)
						OMsg(src, SkillActivationMsg(Z, "<b><font color='[Z.ActiveColor]'>[src] [Z.ActiveMessage]</font color></b>"))

			var/atom/Origin=src//This is the mob or turf that an attack will come from.
			if(Z.SpawnPosition)
				Origin = Z.SpawnPosition

			if(Z.XSpawnOffset || Z.YSpawnOffset)
				var/turf/T = get_turf(Origin)
				if(T)
					var/turf/OffsetTurf = locate(
						T.x + Z.XSpawnOffset,
						T.y + Z.YSpawnOffset,
						T.z
					)
					if(OffsetTurf)
						Origin = OffsetTurf

			var/obj/Items/Enchantment/Staff/staf=src.EquippedStaff()
			var/obj/Items/Sword/sord=src.EquippedSword()
			var/obj/Items/Armor/armr = src.EquippedArmor()
			var/Drain
			if(staf)
				Drain=src.GetStaffDrain(staf)
			else if(sord&&sord.MagicSword)
				Drain=src.GetSwordDelay(sord)
			else
				Drain=1
			if(armr)
				Drain/=src.GetArmorDelay(armr)
			if(Z.Buster&&Z.Area=="Beam")
				src << "[Z] has been flagged as a buster technique as well as a beam. These two traits are not meant to be combined."
				return
			if(Z.Buster)
				if(!Z.Charging)
					src.BusterCharging=1
					src.BusterTech=Z
					Z.Charging=1

					if(!src.EnergyFXChargeHook(Z))
						if(Z.ChargeIcon)
							src.Chargez("Add", image(icon=Z.ChargeIcon, pixel_x=Z.ChargeIconX, pixel_y=Z.ChargeIconY))
						else
							src.Chargez("Add")

					if(Z.CustomCharge)
						OMsg(src, "[Z.CustomCharge]")
					else
						if(Z.ChargeMessage)
							OMsg(src, "<b><font color='[Z.ChargeColor]'>[src] [Z.ChargeMessage]</font color></b>")

				else if(Z.Charging)
					Z.Charging=0
					if(Z.ChargeIcon)
						src.Chargez("Remove", image(icon=Z.ChargeIcon, pixel_x=Z.ChargeIconX, pixel_y=Z.ChargeIconY))
					else
						src.Chargez("Remove")

					if(Z.CustomActive)
						OMsg(src, SkillActivationMsg(Z, "[Z.CustomActive]"))
					else
						if(Z.ActiveMessage)
							OMsg(src, SkillActivationMsg(Z, "<b><font color='[Z.ActiveColor]'>[src] [Z.ActiveMessage]</font color></b>"))

					if(src.BusterCharging==100)//100% charge only!!
						Z.TempRadius=Z.BusterRadius
						Z.TempSize=Z.BusterSize
						Z.TempStream=Z.BusterStream
					//these will always be used
					// Z.TempDamage=Z.DamageMult+((Z.BusterDamage-Z.DamageMult) * (src.BusterCharging/100))
					// Z.TempHits=round(Z.MultiHit+(Z.BusterHits-Z.MultiHit) * (src.BusterCharging/100))
					// Z.TempAccuracy=Z.AccMult+((Z.BusterAccuracy-Z.AccMult) * (src.BusterCharging/100))

					src.BusterTech=null
					src.BusterCharging=0

			if(Z.Area=="Beam")
				if(src.AttackQueue && (src.AttackQueue.Counter + src.AttackQueue.CounterTemp))
					src << "<b>You drop [src.AttackQueue.name] from your queue.</b>"
					src.QueueOverlayRemove()
					src.ClearQueue()
				if(!src.Beaming&&!Z.Immediate)
					src.BeamCharge(Z)
					if(Z.CustomCharge)
						OMsg(src, "[Z.CustomCharge]")
					else
						if(Z.ChargeMessage)
							OMsg(src, "<b><font color='[Z.ChargeColor]'>[src] [Z.ChargeMessage]</font color></b>")
				else if(Z.Charging&&src.Beaming==1||Z.Immediate&&!src.Beaming)
					if(Z.Immediate)
						Z.Charging=1
						src.BeamCharging=1
					if(Z.BeamTime)
						Z.BeamTimeUsed = -round(Z.sustain_pour_bank)
						Z.sustain_clash = round(Z.sustain_pour_bank)
						Z.sustain_pour_bank = 0
					src.BeamVolleyHitPlayer=0
					src.BeamFiringVolley=1
					src.Beaming=2
					if(Z.ChargeIcon)
						src.Chargez("Remove", image(icon=Z.ChargeIcon, pixel_x=Z.ChargeIconX, pixel_y=Z.ChargeIconY))
					else
						src.Chargez("Remove")
					if(Z.CustomActive)
						OMsg(src, SkillActivationMsg(Z, "[Z.CustomActive]"))
					else
						if(Z.ActiveMessage)
							OMsg(src, SkillActivationMsg(Z, "<b><font color='[Z.ActiveColor]'>[src] [Z.ActiveMessage]</font color></b>"))
					if(Z.FlickBlast)
						src.icon_state="Blast"
					var/list/fire_directions
					if(Z.ExcludeFacingDir)
						fire_directions = list(NORTH, NORTHEAST, NORTHWEST, EAST, WEST, SOUTHEAST, SOUTHWEST, SOUTH) - list(src.dir)
					else if(Z.FixedDirections && Z.FixedDirections.len)
						fire_directions = Z.FixedDirections
					var/v2 = (glob.BEAM_V2 && Z.Area == "Beam" && !Z.Stream)
					if(v2)
						if(fire_directions && fire_directions.len)
							var/datum/beam/first_arm
							for(var/d in fire_directions)
								var/datum/beam/VB = new(src, Z, d)
								VB.fixed_dir = 1 //a volley arm keeps its own heading
								if(!first_arm) first_arm = VB
							if(first_arm)
								spawn() FlashBeamIgnite(first_arm, omni = 1)
						else
							var/datum/beam/NB = new(src, Z, src.dir)
							spawn() FlashBeamIgnite(NB)
					while(src.Beaming==2)
						if(src.beam_clash) //struggling: hold the pour, no new segments, BeamTime paused
							sleep(Z.Speed * SlowMoDelayMult(src))
							if(src.KO||src.Knockbacked||Z.ManaCost&&src.ManaAmount<=0||Z.EnergyCost&&src.Energy<=5)
								src.UseProjectile(Z)
							continue
						if(v2)
							; //the datum grows itself; the pour spawns nothing
						else if(fire_directions && fire_directions.len)
							for(var/d in fire_directions)
								src.Blast(Z, Origin, DirOverride=d)
						else
							src.Blast(Z, Origin)
							var/StreamEffective=Z.Stream
							if(Z.TempStream)
								StreamEffective=Z.TempStream
							for(var/s=StreamEffective-1, s>0, s--)
								src.Blast(Z, Origin)//Higher levels of stream shoot more blasts.
						sleep(Z.Speed * SlowMoDelayMult(src))
						if(Z.BeamTime)
							Z.BeamTimeUsed++
						if(src.KO||src.Knockbacked||Z.ManaCost&&src.ManaAmount<=0||Z.EnergyCost&&src.Energy<=5||(Z.BeamTime>0&&Z.BeamTimeUsed>=Z.BeamTime*glob.BEAM_TIME_MULT))
							src.BeamStop(Z)
					if(Z.Charging)
						src.BeamStop(Z)
					src.BeamCharging=0
				else if(src.Beaming==2)
					if(src.beam_clash && !src.beam_clash.done) //no voluntary bail-out mid-struggle
						return FALSE
					src.BeamStop(Z)
					if(Z.EnergyCost)
						var/drain = passive_handler["Drained"] ? Z.EnergyCost * (1 + passive_handler["Drained"]/10) : Z.EnergyCost
						src.LoseEnergy((drain)/Drain)
					if(Z.ManaCost)
						var/drain = Z.ManaCost
						drain *= src.ChakraCostMult(Z) * src.SpellCostMult(Z)
						if(drain <= 0)
							drain = 0.5
						if(src.TomeSpell(Z))
							src.LoseMana(drain*(1-(0.45*src.TomeSpell(Z)))/Drain)
						else
							src.LoseMana(drain/Drain)
			if(Z.Stream&&Z.Area=="Blast")
				src.Beaming=2
				spawn(10)
					src.Beaming=0
				if(Z.FlickBlast)
					src.icon_state="Blast"
			if(Z.Continuous)
				if(!Z.ContinuousOn)
					Z.ContinuousOn=1
					src.ContinuousAttacking=1
					Z.BlastsShot=0
			if(Z.Area=="Blast" && (!Z.Buster||(Z.Buster&&Z.Charging==0)))
				var/BlastCount=Z.Blasts+Z.ki_blasts
				if(Z.MagicNeeded&&src.HasDualCast())
					BlastCount *= 1 + src.HasDualCast()
					BlastCount = floor(BlastCount)
				if(BlastCount > 1 || Z.Continuous)
					FlashVolleyHand(src, Z, 1)
				for(var/i=0, i<BlastCount, i++)
					BlastAgain
					if(Z.Continuous && !Z.ContinuousOn && i > 0)
						break
				//	if(!src.Target) break
					if(Z.Homing||Z.LosesHoming)
						if(Target)
							src.dir=get_dir(src,src.Target)
					if(Z.Feint&&src.Target&&src.Target!=src)
						AfterImage(src)
						src.Comboz(src.Target)
						src.dir=get_dir(src,src.Target)
					if(Z.ZoneAttack)
						var/LocateAttempts=0
						Relocate
						if(Z.FireFromEnemy && Target)
							Origin=locate(src.Target.x+rand((-1*Z.ZoneAttackX),Z.ZoneAttackX), src.Target.y+rand((-1*Z.ZoneAttackY),Z.ZoneAttackY), src.z)
						else if(Z.FireFromSelf)
							Origin=locate(src.x+rand((-1*Z.ZoneAttackX),Z.ZoneAttackX), src.y+rand((-1*Z.ZoneAttackY),Z.ZoneAttackY), src.z)
						if(!istype(Origin,/turf))
							LocateAttempts++
							if(LocateAttempts<5)
								goto Relocate
					if(i==0)
						src.Blast(Z, Origin, GivesMessage=1)
					else
						src.Blast(Z, Origin, GivesMessage=0)
					if(i > 0 && i % 4 == 0)
						FlashVolleyRecoil(src)
					if(Z.Stream)
						var/StreamEffective=Z.Stream
						if(Z.TempStream)
							StreamEffective=Z.TempStream
						for(var/s=StreamEffective-1, s>0, s--)
							src.Blast(Z, Origin)//Higher levels of stream shoot more blasts.
					if(Z.Continuous)
						if(Z.ContinuousOn)
							if(Z.EnergyCost)
								var/drain = passive_handler["Drained"] ? Z.EnergyCost * (1 + passive_handler["Drained"]/10) : Z.EnergyCost
								src.LoseEnergy(drain/10/Drain)
							if(Z.ManaCost)
								if(Z.ManaCost)
									var/drain = Z.ManaCost
									drain *= src.ChakraCostMult(Z) * src.SpellCostMult(Z)
									if(drain <= 0)
										drain = 0.5
									if(src.TomeSpell(Z))
										src.LoseMana(drain*(1-(0.45*src.TomeSpell(Z)))/10/Drain)
									else
										src.LoseMana(drain/10/Drain)
							if(Z.AssociatedGear)
								if(Z.Integrated)
									Z.AssociatedGear.IntegratedUses--
									if(Z.AssociatedGear.IntegratedUses<1)
										Z.ContinuousOn=0
										if(Z.AssociatedGear.InfiniteUses)
											Z.AssociatedGear.IntegratedUses=Z.AssociatedGear.IntegratedMaxUses
										else if(src.ManaAmount>=10)
											src << "Your [Z] automatically replenishes itself!"
											src.LoseMana(10)
											Z.AssociatedGear.IntegratedUses=Z.AssociatedGear.IntegratedMaxUses
								else
									Z.AssociatedGear.Uses--
									if(Z.AssociatedGear.Uses<1)
										Z.ContinuousOn=0
										if(Z.AssociatedGear.InfiniteUses)
											Z.AssociatedGear.Uses=Z.AssociatedGear.MaxUses
							if(Z.Blasts)
								Z.BlastsShot++
							if(src.KO||Z.ManaCost>=src.ManaAmount||Z.EnergyCost>=src.Energy||Z.BlastsShot>=Z.Blasts)
								src.UseProjectile(Z)//turn off
								break
							else
								flick("Blast", src)
								src.ContinuousAttacking=1
								if(Z.BlastsShot % 4 == 2)
									FlashVolleyRecoil(src)
							sleep(SlowMoDelayMult(src))
							goto BlastAgain
					if(!Z.Stream)
						if(Z.FlickBlast)
							flick("Blast", src)
					if(BlastCount>1&&!Z.Instant)
						sleep(Z.Delay * SlowMoDelayMult(src))
				FlashVolleyHand(src, Z, 0)
			if(Z.Stream&&Z.Area=="Blast")
				src.Beaming=0
				src.icon_state=""
			if(Z.MultiShots==0 && !(Z.Buster && Z.Charging))
				if(Z.Area!="Beam")
					if(Z.TempDamage)
						Z.TempDamage=0
					if(Z.TempAccuracy)
						Z.TempAccuracy=0
					if(Z.TempRadius)
						Z.TempRadius=0
					if(Z.TempHits)
						Z.TempHits=0
					if(Z.TempStream)
						Z.TempStream=0
					if(Z.TempSize)
						Z.TempSize=0
					if(Z.HealthCost)
						src.DoDamage(src, src.PctToHP(Z.HealthCost*glob.WorldDamageMult/Drain))
					if(Z.WoundCost)
						src.WoundSelf(Z.WoundCost*glob.WorldDamageMult/Drain)
					if(Z.EnergyCost)
						var/drain = passive_handler["Drained"] ? Z.EnergyCost * (1 + passive_handler["Drained"]/10) : Z.EnergyCost
						src.LoseEnergy(drain/Drain)
					if(Z.FatigueCost)
						src.GainFatigue(Z.FatigueCost/Drain)
					if(Z.ManaCost)
						var/drain = Z.ManaCost
						drain *= src.ChakraCostMult(Z) * src.SpellCostMult(Z)
						if(drain <= 0)
							drain = 0.5
						if(src.TomeSpell(Z))
							src.LoseMana(drain*(1-(0.45*src.TomeSpell(Z)))/Drain)
						else
							src.LoseMana(drain/Drain)
						if(Z.CorruptionGain)
							gainCorruption((drain) * glob.CORRUPTION_GAIN)
					if(Z.CorruptionCost)
						gainCorruption(-Z.CorruptionCost)
					if(Z.CapacityCost)
						src.LoseCapacity(Z.CapacityCost/Drain)
					if(Z.MaimCost)
						src.MaimApply("Arms", Z.MaimCost)
						src.recordMaim(src, "Skill Cost: [Z]")
						src << "You have been maimed by using the overwhelming power of [Z]!"
					if(Z.AssociatedGear)
						if(!Z.AssociatedGear.InfiniteUses)
							if(Z.Integrated)
								Z.AssociatedGear.IntegratedUses--
								if(Z.AssociatedGear.IntegratedUses<=0)
									src << "Your [Z] is out of power!"
									if(src.ManaAmount>=10)
										src << "Your [Z] automatically draws on new power to reload!"
										src.LoseMana(10)
										Z.AssociatedGear.IntegratedUses=Z.AssociatedGear.IntegratedMaxUses
							else
								Z.AssociatedGear.Uses--
								if(Z.AssociatedGear.Uses<=0)
									src << "[Z] is out of power!"
				else
					if(Z.Charging==0&&src.BeamCharging==0)
						if(Z.HealthCost)
							src.DoDamage(src, src.PctToHP(Z.HealthCost*glob.WorldDamageMult/Drain))
						if(Z.WoundCost)
							src.WoundSelf(Z.WoundCost*glob.WorldDamageMult/Drain)
						if(Z.EnergyCost)
							var/drain = passive_handler["Drained"] ? Z.EnergyCost * (1 + passive_handler["Drained"]/10) : Z.EnergyCost
							src.LoseEnergy(drain/Drain)
						if(Z.FatigueCost)
							src.GainFatigue(Z.FatigueCost/Drain)
						if(Z.ManaCost)
							var/drain = Z.ManaCost
							drain *= src.ChakraCostMult(Z) * src.SpellCostMult(Z)
							if(drain <= 0)
								drain = 0.5
							if(src.TomeSpell(Z))
								src.LoseMana(drain*(1-(0.45*src.TomeSpell(Z)))/Drain)
							else
								src.LoseMana(drain/Drain)
						if(Z.CapacityCost)
							src.LoseCapacity(Z.CapacityCost/Drain)
						if(Z.MaimCost)
							src.MaimApply("Arms", Z.MaimCost)
							src.recordMaim(src, "Skill Cost: [Z]")
							src << "You have been maimed by using the overwhelming power of [Z]!"
						if(Z.AssociatedGear)
							if(!Z.AssociatedGear.InfiniteUses)
								if(Z.Integrated)
									Z.AssociatedGear.IntegratedUses--
									if(Z.AssociatedGear.IntegratedUses<=0)
										src << "Your [Z] is out of power!"
										if(src.ManaAmount>=10)
											src << "Your [Z] automatically draws on new power to reload!"
											src.LoseMana(10)
											Z.AssociatedGear.IntegratedUses=Z.AssociatedGear.IntegratedMaxUses
								else
									Z.AssociatedGear.Uses--
									if(Z.AssociatedGear.Uses<=0)
										src << "[Z] is out of power!"

		Blast(var/obj/Skills/Projectile/Z, var/atom/Origin, var/GivesMessage, var/IconUsed, var/DirOverride=0, var/datum/beam/BeamOwner=null)
			return new/obj/Skills/Projectile/_Projectile(src, Z, Origin, src.BeamCharging, GivesMessage, IconUsed, DirOverride, BeamOwner)


mob/var/tmp/list/active_projectiles = list()
obj
	Skills
		Projectile
			_Projectile//This is the type of the object that actually has an icon and bumps into things.
				var
					Damage//The actual value of the damage
					KillDelay//handles when the projectile is deleted
					Backfire//can the projectile hit the user after certain conditions have been met?
					Killed=0
					VariationX
					VariationY
					list/AlreadyHit
					BeamCharge
					BreathCost
					LingeringTornadoSpawned=0
					SkillPath//type path of the skill that created this projectile (for Warp Strike weapon hide)
					tmp/ProjectileAfterimageCounter=0
					mob/MasteryOwner
				Savable=0
				density=1
				Grabbable=0
				Health=1#INF
				MultiTrail = 0
				New(var/mob/m, var/obj/Skills/Projectile/Z, var/atom/Origin, var/BeamCharging=0.5, var/GivesMessage, var/IconUsed=0, var/DirOverride=0, var/datum/beam/BeamOwner=null)
					QuincyProjectileNew(m, Z)
					if(m==null||Origin==null)
						endLife()
					AlreadyHit = list()
					animate_movement=SLIDE_STEPS
					if(BeamCharging<0.5)
						BeamCharging=0.5
					src.Owner=m
					src.MasteryOwner=m // this is so projectiles being deflected/reflected don't re-attribute mastery ownership
					src.beam_owner=BeamOwner
					src.SkillPath=Z.type
					src.DirOverride=DirOverride ? DirOverride : Z.DirOverride
					if(Owner)
						Owner.active_projectiles |= src
					if(istype(Origin, /turf))
						if(Z.SpawnPosition)
							src.loc = Origin
						else if(!Z.IconChargeOverhead && !Z.HyperHoming && !Z.Continuous && !Z.ClusterBit)
							src.loc = src.Owner.loc
							walk_to(src, Origin, 0, 0, world.icon_size)
						else
							src.loc = Origin
					else
						if(DirOverride)
							src.loc=get_step(Origin, DirOverride)
						else
							src.loc=get_step(Origin, Origin.dir)
					src.density=Z.density
					src.Area=Z.Area
					src.DistanceMax=Z.Distance
					src.Distance=Z.Distance
					FoxFire = Z.FoxFire
					if(Z.ChainBeam)
						src.Distance=Z.Distance-Z.BeamTimeUsed
						src.KillDelay=Z.BeamTimeUsed
					if(Z.DistanceVariance)
						src.Distance=round(Z.Distance*GoCrand(0.8,1.2))
					// SpellRange passive: flat tile bonus to range when projectile is a spell
					if(Z.SpellElement && src.Owner && src.Owner.passive_handler.Get("SpellRange"))
						var/spellRangeBonus = src.Owner.getSpellRangeBonus()
						src.DistanceMax += spellRangeBonus
						src.Distance += spellRangeBonus
					src.Radius=Z.Radius
					if(Z.TempRadius)
						src.Radius=Z.TempRadius
					if(Z.Bounce)
						Bounce = Z.Bounce
						TotalBounce = Z.TotalBounce
						CurrentBounce = 0
					src.HomingCharge=Z.HomingCharge
					src.HomingChargeSpent=0
					src.HomingDelay=Z.HomingDelay
					src.LosesHoming=Z.LosesHoming
					src.DamageMult=Z.DamageMult
					src.DamageFalloff=Z.DamageFalloff
					src.SpreadArc=Z.SpreadArc
					src.NoInjury=Z.NoInjury
					src.FlightAngle=Z.FlightAngle
					src.fa_launch=Z.FlightAngle
					if(Z.TempDamage)
						src.DamageMult=Z.TempDamage
					if(Z.BlastRamp)
						src.DamageMult *= Z.BlastRampFloor + Z.BlastRamp * Z.BlastsShot
					src.PushBack=Z.PushBack
					src.FollowFacing=Z.FollowFacing
					src.ArcShot=Z.ArcShot
					src.InstantTravel=Z.InstantTravel
					src.ClashBonus = Z.ClashBonus + (Z.sustain_clash ? 0.03 * Z.sustain_clash : 0)
					if(Owner)
						src.DamageMult *= Owner.GetDisarmedProjectileDamageFactor(Z)
					if(Z.while_warping)
						DamageMult /= glob.WHILEWARPINGNERF
						Z.while_warping = FALSE
					src.AccMult=Z.AccMult
					if(Z.TempAccuracy)
						src.AccMult=Z.TempAccuracy
					Snaring = Z.Snaring
					src.ChargeRate=Z.ChargeRate
					src.ChargeMessage=Z.ChargeMessage
					src.CustomCharge=Z.CustomCharge
					src.ChargeColor=Z.ChargeColor
					src.ActiveMessage=Z.ActiveMessage
					src.CustomActive=Z.CustomActive
					src.ActiveColor=Z.ActiveColor
					src.Deflectable=Z.Deflectable
					src.Dodgeable=Z.Dodgeable
					src.Speed=Z.Speed
					src.Static=Z.Static
					src.StrScaling=Z.StrScaling
					src.ForScaling=Z.ForScaling
					src.SpdScaling=Z.SpdScaling
					src.OffScaling=Z.OffScaling
					src.DefScaling=Z.DefScaling
					src.EndScaling=Z.EndScaling
					src.UsesStr=Z.UsesStr
					src.UsesFor=Z.UsesFor
					src.UsesSpd=Z.UsesSpd
					src.UsesEnd=Z.UsesEnd
					src.UsesDef=Z.UsesDef
					src.UsesOff=Z.UsesOff
					src.EndEffectiveness=Z.EndEffectiveness
					src.SpellElement=Z.SpellElement
					src.MaxMultiHit=Z.MultiHit
					src.MultiHit=Z.MultiHit
					if(Z.TempHits)
						src.MaxMultiHit=Z.TempHits
						src.MultiHit=Z.TempHits
					src.Stunner=Z.Stunner
					src.ComboMaster=Z.ComboMaster
					src.Launcher=Z.Launcher
					src.Knockback=Z.Knockback
					if(Z.KBRamp)
						src.Knockback = Z.Knockback + Z.KBRamp * Z.BlastsShot
					src.MiniDivide=Z.MiniDivide
					src.CorruptionGain = Z.CorruptionGain
					src.RuinOnHit = Z.RuinOnHit
					src.Divide=Z.Divide
					src.Trail=Z.Trail
					src.MultiTrail=Z.MultiTrail
					src.Shearing = Z.Shearing
					src.Crippling = Z.Crippling
					src.Bloodletting = Z.Bloodletting
					src.NerveOverload = Z.NerveOverload
					src.CriticalParalyze = Z.CriticalParalyze
					src.CriticalSpark = Z.CriticalSpark
					src.Whirlwind = Z.Whirlwind
					src.TrueToxic = Z.TrueToxic
					src.Rust = Z.Rust
					src.TurfMud = Z.TurfMud
					src.Reinforcement = Z.Reinforcement
					src.TurfBurn = Z.TurfBurn
					src.from_skill = Z
					src.gun_energy = Z.gun_energy
					src.gun_ammo = Z.gun_ammo
					src.mech_splash = Z.mech_splash
					src.TrailX=Z.TrailX
					src.TrailY=Z.TrailY
					src.TrailSize=Z.TrailSize
					src.TrailDuration=Z.TrailDuration

					src.ProjectileAfterimages=Z.ProjectileAfterimages
					src.ProjectileAfterimageSpacing=Z.ProjectileAfterimageSpacing
					src.ProjectileAfterimageAlpha=Z.ProjectileAfterimageAlpha
					src.ProjectileAfterimageDelay=Z.ProjectileAfterimageDelay
					src.ProjectileAfterimageDuration=Z.ProjectileAfterimageDuration

					src.Explode=Z.Explode
					src.ExplodeRadiusPx=Z.ExplodeRadiusPx
					src.ContactFuse=Z.ContactFuse
					src.ExplodeIcon=Z.ExplodeIcon
					src.Striking=Z.Striking
					src.Slashing=Z.Slashing
					src.Piercing=Z.Piercing
					src.PiercingBang=Z.PiercingBang
					src.Cluster=Z.Cluster
					src.ClusterCount=Z.ClusterCount
					src.ClusterAdjust=Z.ClusterAdjust
					src.ClusterDelay=Z.ClusterDelay
					src.EmitChild=Z.EmitChild
					src.EmitCount=Z.EmitCount
					src.EmitEvery=Z.EmitEvery
					src.EmitStagger=Z.EmitStagger
					src.KickPath=Z.KickPath
					src.SurroundBurst=Z.SurroundBurst
					src.Stream=Z.Stream
					src.Burning=Z.Burning
					src.Scorching=Z.Scorching
					src.Combustion=Z.Combustion
					src.Disarm=Z.Disarm
					src.Chilling=Z.Chilling
					src.Freezing=Z.Freezing
					src.Drenching=Z.Drenching
					src.Soaking=Z.Soaking
					src.Crushing=Z.Crushing
					src.Shattering=Z.Shattering
					src.Shocking=Z.Shocking
					src.Paralyzing=Z.Paralyzing
					src.Exposing=Z.Exposing
					src.Shredding=Z.Shredding
					src.Poisoning=Z.Poisoning
					src.Silencing=Z.Silencing
					src.EnergyBurn=Z.EnergyBurn
					src.DrainToSelf=Z.DrainToSelf
					src.WarpResetCD=Z.WarpResetCD
					src.MasteryGain=Z.MasteryGain
					src.Toxic=Z.Toxic
					src.SlayerMod=Z.SlayerMod
					src.CritEffectiveness=Z.CritEffectiveness
					src.BlockEffectiveness=Z.BlockEffectiveness
					src.CritChanceBonus=Z.CritChanceBonus
					src.AngelMagicCompatible=Z.AngelMagicCompatible
					src.Devour=Z.Devour
					src.Overpowering=Z.Overpowering
					src.SoulFire=Z.SoulFire
					src.Stasis=Z.Stasis
					src.StormFall=Z.StormFall
					src.StormFallHoming=Z.StormFallHoming
					src.Excruciating=Z.Excruciating
					src.MaimStrike=Z.MaimStrike
					src.BuffSelf=Z.BuffSelf
					src.BuffSelfDelay=Z.BuffSelfDelay
					src.MortalBlow=Z.MortalBlow
					src.InstantDamageChance=Z.InstantDamageChance
					src.Destructive=Z.Destructive
					src.FollowUp=Z.FollowUp
					src.FollowUpDelay=Z.FollowUpDelay
					src.OnMobHit=Z.OnMobHit
					src.WarpUser=Z.WarpUser
					src.WarpUserBehind=Z.WarpUserBehind
					src.WarpUserFlashChange=Z.WarpUserFlashChange
					src.LingeringTornado=Z.LingeringTornado
					if(Z.BackfireShot)
						spawn(1)
							while(src && src.loc && src.Owner && !src.Killed && get_dist(src, src.Owner) < 2)
								sleep(1)
							if(src) src.Backfire=1
					src.FadeOut=Z.FadeOut
					src.GoldScatter = Z.GoldScatter
					src.Primordial = Z.Primordial
					CooldownDrag = Z.CooldownDrag
					BeamCharge = BeamCharging
					var/OldVary=Z.Variation
					if(Z.TempStream)
						Z.Variation/=Z.Stream
						Z.Variation*=Z.TempStream
					src.VariationX=rand((-1*Z.Variation), Z.Variation)
					src.VariationY=rand((-1*Z.Variation), Z.Variation)
					Z.Variation=OldVary
					src.TurfShiftEnd = Z.TurfShiftEnd
					src.TurfShiftEndSize = Z.TurfShiftEndSize
					var/ShiftOdds=(Owner.passive_handler.Get("Unreality")*100)
					if(Owner.passive_handler.Get("Half Manifestation"))
						if(prob(ShiftOdds))
							Z.Trail=Owner.EldritchTrail
							Z.TrailDuration=5
							if(prob(50) && Owner.passive_handler.Get("Full Manifestation"))
								DarknessFlash(Owner)
							Z.ActiveMessage="<font color='red'><font size=+1><b>You cannot grasp the true form of [Owner]'s attack...</font color></font size></b>"
					if(Z.Homing)
						if(src.Owner.Target!=src.Owner)
							src.Homing=src.Owner.Target
					else
						if(!Z.ignoreBetterAim&&Z.Area!="Beam"&&src.Owner.HasBetterAim()&&src.Owner.Target!=src.Owner)
							src.Homing=src.Owner.Target
							src.LosesHoming=src.Owner.GetBetterAim()
					src.HyperHoming=Z.HyperHoming
					if(Z.StormFall)
						src.pixel_z = Z.Hover ? 180 : 8*Z.StormFall
					if(!IconUsed)
						src.icon=Z.IconLock
						src.pixel_x=Z.LockX
						src.pixel_y=Z.LockY
						if(Z.IconVariance)
							src.icon_state="[rand(1,Z.IconVariance)]"
							src.icon_var_scale=GoCrand(0.75,1.25)//so the pixel hitbox scales with the random art
							src.transform*=src.icon_var_scale
						if(Z.takeAppearance)
							appearance = m.appearance
					else
						src.icon=IconUsed
						src.pixel_x=Z.LockX
						src.pixel_y=Z.LockY
					if(Z.IconSize!=1)
						if(Z.TempSize)
							src.transform*=Z.TempSize
						else
							src.transform*=Z.IconSize
					src.ProjectileSpin=Z.ProjectileSpin
					if(Z.ki_stamp && Owner)
						Owner.KiStampShot(src, Z)
					src.UsesPixelCollision = TRUE
					if(src.UsesPixelCollision)
						src.SetupPixelHitbox(Z, DirOverride)
					if(Z.LaunchOffX || Z.LaunchOffY)
						src.step_x += Z.LaunchOffX
						src.step_y += Z.LaunchOffY
					if(Z.LaunchForward || Z.LaunchUp)
						var/ld = src.DirOverride || (src.Owner ? src.Owner.dir : src.dir)
						var/lg = dir2angle(ld)
						var/lf = Z.LaunchForward
						if(src.Owner && (ld & (ld - 1)) && src.loc == get_step(src.Owner, ld)) lf -= 13.25
						src.step_x += round(lf * sin(lg) - Z.LaunchUp * cos(lg), 1)
						src.step_y += round(lf * cos(lg) + Z.LaunchUp * sin(lg), 1)
					EnergyFXShotAttach(src, Z)
					if(EnergyFXProjectileSpawn(src))
						src.alpha = 0

					if(src.Owner.RippleActive())
						BreathCost=1*src.DamageMult
						if(Z.AttackReplace==1)
							BreathCost=0.2
						if(src.DamageMult<=1||src.Area=="Beam")
							BreathCost/=20
						src.Owner.Oxygen-=BreathCost
						if(src.Owner.Oxygen<=0)
							src.Owner.Oxygen=0

					if(Z.IconChargeOverhead)//Raise it above ya head like ya just dont caaaahhh
						var/mob/overhead_caster = src.Owner
						overhead_caster.Beaming=0.5
						var/T
						if(src.Owner.HasQuickCast())
							T=10*Z.Charge/((src.Owner.GetQuickCast()+1)*(1+(src.Owner.GetKiControlMastery()*0.1)))*(1/(src.Owner.GetRecov()**(1/2)))
						else
							T=10*Z.Charge/(1+(src.Owner.GetKiControlMastery()*0.1))*(1/(src.Owner.GetRecov()**(1/2)))
						EnergyFXProjectileCharge(src, T)
						if(src.CustomCharge)
							OMsg(src.Owner, "[src.CustomCharge]")
						else
							if(src.ChargeMessage)
								OMsg(src.Owner, "<b><font color='[src.ChargeColor]'>[src.Owner] [src.ChargeMessage]</font color></b>")
						src.loc=locate(src.Owner.x, src.Owner.y, src.Owner.z)
						if(PmActive() && src.Owner) //the re-place wiped the spawn-copied step offsets
							src.step_x = src.Owner.step_x
							src.step_y = src.Owner.step_y
						if(Z.IconSizeGrowTo)
							spawn()animate(src, transform=matrix()*Z.IconSizeGrowTo, pixel_z=((Z.IconChargeOverhead*32)-1), time=T, easing=CUBIC_EASING)
							src.BeginHitboxGrow(src.pc_basescale, Z.IconSizeGrowTo, T)
						else
							src.pixel_z=(Z.IconChargeOverhead*32)-1
						sleep(T)
						if(overhead_caster)
							overhead_caster.Beaming=0
						if(src.Owner && src)
							src.dir=src.Owner.dir
						if(Z.Static && istype(Origin, /turf) && src.loc)
							src.loc = Origin
							src.step_x = 0
							src.step_y = 0
					if(src.CustomActive&&GivesMessage&&!Z.Continuous)
						OMsg(src.Owner, m.SkillActivationMsg(Z, "[src.CustomActive]"))
					else
						if(src.ActiveMessage&&GivesMessage&&!Z.Continuous&&!(Z.MultiShots))
							OMsg(src.Owner, m.SkillActivationMsg(Z, "<b><font color='[src.ActiveColor]'>[src.Owner] [src.ActiveMessage]</font color></b>"))
					spawn()
						if(Z.Hover || Hover)
							if(Z.Hover) sleep(Z.Hover)
							else sleep(Hover)
						if(Z.DartAtAttacker && src.Owner && src.Owner.last_attacker && ismob(src.Owner.last_attacker) && src.Owner.last_attacker != src.Owner && !src.Owner.last_attacker.KO && src.Owner.last_attacker.z == src.z && world.time - src.Owner.last_damaged_time <= 100)
							src.Homing = src.Owner.last_attacker
							src.forcedTarget = src.Owner.last_attacker
						if(src.StormFall && src.pixel_z > 0)
							src.storm_dropped = 1
							if(Z.DropDistance) src.Distance = Z.DropDistance
							spawn()
								while(src && src.loc && src.pixel_z > 0 && !src.Killed)
									src.pixel_z = max(0, src.pixel_z - 15)
									sleep(1)
						if(Z.Variation)
							if(src.UsesPixelCollision)//record the jitter so dir refits re-apply it (art only, not the box)
								src.vhb_varx = src.VariationX
								src.vhb_vary = src.VariationY
							animate(src, pixel_x=src.pixel_x+src.VariationX, pixel_y=src.pixel_y+src.VariationY, time=3)
						walk(src,0)
						if(src.DirOverride)
							src.dir=src.DirOverride
						else if(Z.RandomPath)
							src.RandomPath=Z.RandomPath
							src.dir=pick(NORTH, NORTHEAST, NORTHWEST, EAST, WEST, SOUTHEAST, SOUTHWEST, SOUTH)
						else if(Z.StormFall)
							src.dir=SOUTH
						else if(Owner)
							src.dir=src.Owner.dir
						if(!isnull(src.FlightAngle))
							if(src.SpreadArc>0 && !src.StormFall)
								src.FlightAngle += src.SpreadArc * (rand() * 2 - 1)
							src.dir = GunAngleDir(src.FlightAngle)
						else if(src.SpreadArc>0 && !src.StormFall)
							var/steps=round(src.SpreadArc/45)
							if(steps>0)
								src.dir=turn(src.dir, 45*rand(-steps, steps))
						if(src.pixel_z>0&&!src.StormFall)
							spawn()
								animate(src,pixel_z=0, time=2)
						if(Z.GrowingLife)
							spawn()
								animate(src,transform=matrix()*Z.IconSizeGrowTo, time=10, easing=CUBIC_EASING)
							src.BeginHitboxGrow(src.pc_basescale, Z.IconSizeGrowTo, 10)
						if(Z.takeAppearance)
							appearance = m.appearance
						if(src.Area != "Beam" && !src.efx_shot && !EnergyFXProjectileOwned(src)) //beam heads glow via the chain/BeamGraphics hooks
							FxAttachLight(src, Z)
						EnergyFXProjectileLaunch(src)
						src.Life()
					if(FollowUp)
						if(FollowUpDelay != -1)
							var/mob/fu_owner = Owner
							var/fu_path = FollowUp
							spawn(FollowUpDelay)
								if(fu_owner)
									fu_owner.throwFollowUp(fu_path)
					if(Z.BuffSelf)
						spawn(Z.BuffSelfDelay)
							Owner.buffSelf(Z.BuffSelf)
				Bump(var/atom/a)
					a.onBumped(src)
					Hit(a)
					..()
				proc/endLife()
					if(clash_lock && !clash_lock.ended) return //frozen mid-struggle: a death here is a hole in the beam
					try
						Distance = 0
						if(chain)
							chain.Unregister(src)
							chain = null
						animate(src)
						if(Homing)
							Homing = null
						if(Owner)
							if(SkillPath == /obj/Skills/Projectile/Warp_Strike_MasterOfArms)
								Owner.WarpStrikeHidingWeapon = 0
								Owner.AppearanceOff()
								Owner.AppearanceOn()
							if(SkillPath)
								var/obj/Skills/Projectile/source = locate(SkillPath) in Owner
								if(source && source.HeldSkill)
									source.ResetHeldConfig()
							Owner.active_projectiles -= src
							Owner = null
						loc = null
						for(var/i in vis_contents)
							vis_contents -= i //never del fx children, del scans the whole world
						for(var/obj/i in vis_locs)
							i.vis_contents -= src
						AlreadyHit = null
						overlays = null
						underlays = null
						filters = null
						transform = null
						AssociatedLegend = null
						AssociatedGear = null
						loc = null
						MasteryOwner = null
					catch()
					return
				proc/LeaveProjectileAfterimage(turf/old_loc, old_step_x=0, old_step_y=0)
					if(!src.ProjectileAfterimages || !old_loc || src.Killed)
						return

					src.ProjectileAfterimageCounter++

					if(src.ProjectileAfterimageCounter < max(1, src.ProjectileAfterimageSpacing))
						return

					src.ProjectileAfterimageCounter=0

					var/obj/ProjectileAfterimage/I=new
					I.appearance=src.appearance
					I.dir=src.dir
					I.loc=old_loc
					I.step_x=old_step_x
					I.step_y=old_step_y
					I.alpha=min(src.alpha, src.ProjectileAfterimageAlpha)
					I.FadeDelay=src.ProjectileAfterimageDelay
					I.FadeDuration=src.ProjectileAfterimageDuration
					I.BeginFade()
				proc/GainProjectileMastery(mob/target)
					if(!target || src.MasteryGain <= 0 || !src.MasteryOwner || !src.SkillPath)
						return
					var/obj/Skills/Projectile/sourceSkill = locate(src.SkillPath) in src.MasteryOwner
					if(sourceSkill)
						var/gain = src.MasteryGain
						if(istype(target, /mob/Player/AI))
							gain = initial(sourceSkill.MasteryGain)
						sourceSkill.Mastery += gain

				proc/Hit(atom/a, MultDamage=1)
					if(!QuincyHitPass) return QuincyHit(a, MultDamage)
					QuincyHitPass = 0
					if(istype(a, /obj/Skills/Projectile/_Projectile))
						if(a.Owner==src.Owner)
							src.loc=a.loc
							return
						else
							if(src.clash_victor&&src.clash_pierce&&a:Owner==src.clash_pierce) //breakthrough: sweep the loser's remnants aside
								if(a:Area=="Beam")
									a:Distance=0
									a:endLife()
								else
									a:ProjectileFinish()
								return
							if(BeamClashTry(src, a)) //struggle entry + frozen-beam swallow, BEFORE any relabel/quake runs
								return
							if(src.Area=="Beam")
								if(UsesPixelCollision)
									if(chain)
										chain.UpdateStates(TRUE)
								else
									src.BeamGraphics()
								if(a:Area=="Beam")
									if(src.Owner)
										spawn()
											if(src.Owner)
												src.Owner.Earthquake()
									spawn()
										if(prob(1*src.DamageMult))
											KenShockwave(src,Size=GoCrand(src.DamageMult, 2*src.DamageMult))
							if(src.Overpowering)
								if(a:Area=="Beam")
									a:Distance=0
									a:endLife()
								else
									a:ProjectileFinish()
								return
							if(isnull(src.Damage)) src.Damage = src.DamageMult * max(src.BeamCharge, 0.5)
							if(isnull(a:Damage)) a:Damage = a:DamageMult * max(a:BeamCharge, 0.5)
							if(src.Devour&&!a:Devour)
								src.Damage+=a:Damage
								a:Damage=0
							else if(a:Devour&&!src.Devour)
								a:Damage+=src.Damage
								src.Damage=0
							else
								src.Damage-=a:Damage

							if(a:PushBack && a:Damage > 0 && (src.Area == "Beam" || src.DamageMult >= 1))
								ProjectilePushBack(a, src)
							var/efx_pb = 0
							if(src.PushBack && src.Damage > 0 && (a:Area == "Beam" || a:DamageMult >= 1))
								ProjectilePushBack(src, a)
								efx_pb = 1
							EnergyFXProjectileClash(src, a)
							if(efx_pb && a:Area != "Beam" && a:Damage <= 0)
								EnergyFXProjectileDiedAgainst(a, src)
								a:ProjectileFinish()

							if(src.Damage<=0)
								EnergyFXProjectileDiedAgainst(src, a)
								ProjectileFinish()
								return
					else if(istype(a, /mob))
						var/mob/m = a;
						if(src.Area=="Beam") BeamDbg("enter [src.SkillPath] vs [m] ([m.type]) dens=[m.density] air=[m.Airborne] stasis=[m.Stasis] ko=[m.KO] pimm=[m.proj_immune_until>world.time]")
						if(Owner && Owner in m.ai_followers)
							if(src.Area=="Beam") BeamDbg("BAIL ai_followers")
							return 1
						if(istype(Owner, /mob/Player/AI) && Owner != m)
							var/mob/Player/AI/ai = Owner
							if(!ai.ai_team_fire && ai.AllianceCheck(m))
								return 1

						if(src.HyperHoming&&src.Homing)
							if(a!=src.Owner.Target)
								if(UsesPixelCollision) //no tile snaps; pass through non-targets
									if(!forcedTarget)
										return
								else if(forcedTarget)
									src.loc = forcedTarget?:loc
								else
									src.loc=a.loc
									return
						if(a==src.Owner&&!src.Backfire)
							if(!UsesPixelCollision)
								src.loc=a.loc
							return
						if(istype(a, /mob) && a:guardian && a:guardian.TryIntercept(src))
							src.Killed = 1
							src.ProjectileFinish()
							return
						if(istype(a, /mob) && a:Airborne)
							if(src.Area=="Beam") BeamDbg("BAIL Airborne")
							return
						if(istype(a, /mob) && a:proj_immune_until > world.time)
							if(src.Area=="Beam") BeamDbg("BAIL proj_immune")
							return
						if(!UsesPixelCollision)
							if(!src.Radius&&src.loc!=a.loc)
								src.loc=a.loc
								return

						if(src.Area=="Beam")
							if(UsesPixelCollision)
								if(chain)
									chain.UpdateStates(TRUE)
							else
								src.BeamGraphics()

						if(src.Area!="Beam")
							if(a:HasBulletKill()&&a:dir==turn(src.dir, 180))
								var/obj/o=new/obj/Effects/Slash()
								o.loc=src.loc
								src.Killed=1
								ProjectileFinish()
								return

						if(a:EnergyAssimilators&&a:dir==turn(src.dir, 180))
							a:HealMana(1)
							src.Killed=1
							ProjectileFinish()
							return

						var/accmult = AccMult
						var/obj/Items/Enchantment/Staff/staf=Owner.EquippedStaff()
						var/obj/Items/Sword/sord=Owner.EquippedSword()
						var/list/itemMods = list(0,0,0)
						var/issord = FALSE
						var/isproj = FALSE
						if(src.NeedsSword)
							if(sord)
								issord = TRUE
						else
							if(sord&&sord.MagicSword)
								issord = TRUE
							else if(staf)
								isproj = TRUE
						itemMods = Owner.getItemDamage(list(sord,FALSE,FALSE,staf), 0, AccMult, FALSE, FALSE, issord, isproj )
						if(itemMods[2]>0)
							accmult *= itemMods[2]
						var/deflectMult = 1
						if(!a:Stasis)
							if(a:aisArmed()&&src.Dodgeable>0&&src.Area!="Beam")
								if(src.Area=="Beam") BeamDbg("BAIL ais dodge")
								var/dir=get_dir(src,a)
								a:aisConsume()
								if(!m.HasNoDodge())
									AfterImage(a)
									if(src.Area=="Beam")
										for(var/obj/Skills/Projectile/Beams/Z in src.Owner)
											if(Z.Charging)
												src.Owner.BeamStop(Z)
									a:Move(get_step(src.Owner,turn(dir,pick(-45,45,-90,90,180))))
									StunClear(a)
									WildSense(a, src.Owner,1)
								else
									StunClear(a)
									spawn()
										Jump(a)
								if(src.Homing)
									src.dir=dir
									src.Homing=0
									if(src.Area!="Beam")
										src.Backfire=1
								return


							if(src.Owner.RippleActive())
								if(src.Owner.Oxygen>=BreathCost)
									var/RipplePower=(1+(0.25*src.Owner.GetRipple()*max(1,src.Owner.PoseEnhancement*2)))
									accmult*=RipplePower
								else if(src.Owner.Oxygen>=src.Owner.OxygenMax*0.3)
									var/RipplePower=(1+(0.125*src.Owner.GetRipple()*max(1,src.Owner.PoseEnhancement*2)))
									accmult*=RipplePower


							if(src.Area!="Beam"&&Accuracy_Formula(src.Owner, a, accmult*(src.MultiHit+1), BaseChance=glob.WorldDefaultAcc, Backfire=src.Backfire) == MISS &&!a:KO&&!src.Radius&&src.Dodgeable>=0)
								a:QuincyEvaded(src.Owner)
								if(!UsesPixelCollision)
									src.loc = a.loc
								var/dir=get_dir(src,a)
								spawn()Prediction(a)
								if(src.Homing)
									src.dir=dir
									src.Homing=0
									src.Backfire=1
								return
							else
								// Mirror Reflection parry/reflect
								if(istype(a, /mob))
									var/mob/def = a
									if(def.mirror_reflect_active)
										def.mirror_reflect_active = FALSE
										KenShockwave(def, icon='Icons/Effects/KenShockwave.dmi', Size=1.5, Blend=2, Time=8)
										var/mob/attacker = src.Owner
										src.TransferOwner(def)
										src.Homing   = attacker
										src.HyperHoming = 1
										src.Distance = max(src.Distance, 20)
										return
									if(def.mirror_parry_active)
										def.mirror_parry_active = FALSE
										KenShockwave(def, icon='Icons/Effects/KenShockwave.dmi', Size=1.5, Blend=2, Time=8)
										return
								if(ismob(a) && a:GunIntercept(src))
									return
								var/Deflect=0
								if(src.Deflectable>0&&!a:KO)
									if(istype(a, /mob)) m = a;
									if(a:HasDeflection())
										if(!Deflection_Formula(src.Owner, a, (accmult /** Rate*/ * ( min(0.1,1 - (src.MultiHit * 0.025) ) ) /(1+a:GetDeflection())), BaseChance=(glob.WorldDefaultAcc), Backfire=src.Backfire))
											Deflect=1
									else
										if(!Deflection_Formula(src.Owner, a, accmult /** Rate*/ * min(0.1,1 - (src.MultiHit * 0.025)), BaseChance=(glob.WorldDefaultAcc), Backfire=src.Backfire))
											Deflect=1
									if(Deflect)
										var/list/Dirs=list(NORTH, NORTHEAST, NORTHWEST, EAST, WEST, SOUTHEAST, SOUTHWEST, SOUTH)
										Dirs.Remove(src.dir)
										Dirs.Remove(turn(a:dir,180))
										src.dir=pick(Dirs)
										if(!isnull(src.FlightAngle))
											src.FlightAngle += 180
											if(src.FlightAngle >= 360)
												src.FlightAngle -= 360
											src.dir = GunAngleDir(src.FlightAngle)
										if(ismob(a))
											FlashDeflect(a, src)
										if(a:CheckSlotless("Deflector Shield"))
											if(!a:Shielding)
												a:Shielding=1
												spawn()
													a:ForceField()
										else if(!a:CheckSlotless("Ki Shield"))
											flick("Attack", a)
										if(src.Homing)
											src.dir=get_dir(src, src.Homing)
											src.Homing=0
										if(!src.HomingCharge)
											src.TransferOwner(a)
											src.Distance=src.DistanceMax
										else
											if(src.Area!="Beam")
												src.Backfire=1
										if(a:UsingAnsatsuken())
											a:HealMana(a:SagaLevel)
										if(a:SagaLevel>1&&a:Saga=="Path of a Hero: Rebirth")
											if(a:passive_handler["Determination(Purple)"]||a:passive_handler["Determination(White)"])
												a:HealMana(a:SagaLevel / 2, 1)
												if(a:ManaAmount>=100 && a:RebirthHeroType=="Cyan"&&!a:passive_handler["Determination(White)"])
													a:passive_handler.Set("Determination(Green)", 1)
													a:passive_handler.Set("Determination(Purple)", 0)
													a<<"Your SOUL color shifts to green!"
											if(a:passive_handler["Determination"])
												a:HealMana(a:SagaLevel / 4)
											else
												a:HealMana(a:SagaLevel)
										return
								else
									if(a:HasDeflection())
										if(a:CheckSlotless("Deflector Shield"))
											if(!a:Shielding)
												a:Shielding=1
												spawn()
													a:ForceField()
										deflectMult = clamp(1 - (glob.DEFLECTION_DAMAGE_MULT*a:GetDeflection()) - a:GetDef(glob.DEF_DEFLECT_RATE) + Owner.GetFor(glob.FOR_BLAST_DENSITY_MIT), 0.25, 1)
									else if(!Deflection_Formula(src.Owner, a, accmult*(src.MultiHit+1)/**(max(atkIntim, 1)/max(defIntim,1))*/, BaseChance=glob.WorldDeflectBase, Backfire=src.Backfire))
										deflectMult = 0.5



						if(GodPowered)
							src.Owner.transcend(GodPowered)
						if(CosmoPowered)
							if(!src.Owner.SpecialBuff)
								src.DamageMult*=1+(src.Owner.SenseUnlocked-5)
						var/pIdnt = FocusStatIdentity()
						var/strScale = Owner.FocusShiftScaling(pIdnt, "STR", StrScaling)
						var/forScale = Owner.FocusShiftScaling(pIdnt, "FOR", ForScaling)
						var/str = strScale ? Owner.GetStr(strScale) : 0
						var/force = forScale ? Owner.GetFor(forScale) : 0
						var/powerDif = Owner.Power / a:Power
						// + Owner.getIntimDMGReduction(m)
						if(glob.CLAMP_POWER)
							if(!Owner.ignoresPowerClamp(a))
								powerDif = clamp(powerDif, glob.MIN_POWER_DIFF, glob.MAX_POWER_DIFF)
						var/atk = BaseStatOverride(Owner) || Owner.GetFor(1)
						var/endScale = EndEffectiveness
						if(Owner.isSuperCharged(Owner))
							endScale -= clamp(glob.SUPERCHARGERATE * Owner.passive_handler["SuperCharge"], 0, 1)
							Owner.StyleBuff.last_super_charge = world.time
						if(Owner.passive_handler["Atomizer"])
							endScale = clamp(endScale - (endScale * (Owner.passive_handler["Atomizer"] * glob.ATOMIZERRATE)), 0.0001, 2)
						var/def = a:getEndStat(1) * endScale
						if(force)
							atk += force
						if(str)
							atk += str
						if(SpdScaling)
							atk += Owner.GetSpd(SpdScaling)
						if(OffScaling)
							atk += Owner.GetOff(OffScaling)
						if(DefScaling)
							atk += Owner.GetDef(DefScaling)
						if(EndScaling)
							atk += Owner.GetEnd(EndScaling)
						Damage = strikeCoreDamage(powerDif, atk, def)
						if(src.Area=="Beam") BeamDbg("core pdif=[powerDif] atk=[atk] def=[def] endScale=[endScale] raw=[Damage] deflect=[deflectMult] dmgmult=[DamageMult] bcharge=[BeamCharge]")
						Damage *= deflectMult
						#if DEBUG_PROJECTILE
						Owner.log2text("PROJ Damage after", Damage, "damageDebugs.txt", Owner.ckey)
						#endif
						Damage *= DamageMult
						if(DamageFalloff>0)
							Damage *= max(1 - DamageFalloff * max(0, DistanceMax - Distance), 0)
						#if DEBUG_PROJECTILE
						Owner.log2text("PROJ Damage after mult", Damage, "damageDebugs.txt", Owner.ckey)
						#endif
						Damage = ProjectileDamage(Damage)
						#if DEBUG_PROJECTILE
						Owner.log2text("PROJ Damage final", Damage, "damageDebugs.txt", Owner.ckey)
						#endif
						if(Owner.HasUnarmedDamage()&&!Owner.EquippedSword()&&!Owner.EquippedStaff())
							Damage *= 1 + (Owner.GetUnarmedDamage()/glob.UNARMED_DAMAGE_DIVISOR)
						else if(Owner.HasMagicSword())
							Damage *= 1 + (Owner.GetMagicSwordAscension()/glob.UNARMED_DAMAGE_DIVISOR)
						if(Bounce)
							Damage *= max(1-glob.BOUNCE_REDUCTION * CurrentBounce, 0.25)
						if(Primordial)
							var/missingHealth = 100-a:HealthPct()
							Damage *= 1 + (((Primordial*glob.PRIMORDIAL_EFFECTIVENESS) * missingHealth)/100)
						if(src.Owner.RippleActive())
							if(src.Owner.Oxygen>=BreathCost)
								var/RipplePower=(1+(0.25*src.Owner.GetRipple()*max(1,src.Owner.PoseEnhancement*2)))
								Damage*=RipplePower
							else if(src.Owner.Oxygen>=src.Owner.OxygenMax*0.3)
								var/RipplePower=(1+(0.125*src.Owner.GetRipple()*max(1,src.Owner.PoseEnhancement*2)))
								Damage*=RipplePower
							#if DEBUG_PROJECTILE
							Owner.log2text("PROJ Damage RIPPLE", Damage, "damageDebugs.txt", Owner.ckey)
							#endif
						if(itemMods[3]>0)
							#if DEBUG_PROJECTILE
							Owner.log2text("item damage1", itemMods[3], "damageDebugs.txt", Owner.ckey)
							#endif
							Damage *= (itemMods[3])
							#if DEBUG_PROJECTILE
							Owner.log2text("item damage2", Damage, "damageDebugs.txt", Owner.ckey)
							#endif
						if(src.Area=="Beam")
							src.Damage*=(BeamCharge)
							BeamCharge = max(Immediate ? 1 : 0.5, BeamCharge - 0.2)
							src.Damage*=GoCrand(0.75,1)
							src.AccMult*=5

						var/EffectiveDamage=Damage
						EffectiveDamage *= a:ccProrationMult(Owner, 0, src.ComboMaster)
						if(src.Area=="Beam") BeamDbg("final dmg=[Damage] eff=[EffectiveDamage] proration=[a:ccProrationMult(Owner, 0, src.ComboMaster)] toStrike=[EffectiveDamage/glob.GLOBAL_BEAM_DAMAGE_DIVISOR] kb=[src.Knockback*EffectiveDamage*glob.WorldDamageMult]")
						if(src.clash_victor == 1 && (!src.beam_owner || src.beam_owner.victor == 1))
							src.clash_victor = 2
							if(src.beam_owner) src.beam_owner.victor = 2
							m.Knockback(glob.CLASH_WIN_KB, src.Owner, src.dir, 1, 1)

						if(GoldScatter||Owner.CheckSlotless("Hoarders Riches"))
							for(var/obj/Money/money in a.contents)
								if(money.Level>0)
									var/newX = a.x + rand(-3, 3)
									var/newY = a.y + rand(-3, 3)
									for(var/i = 0, i < 10, i++)
										var/turf/t = locate(newX,newY,a.z)
										if(t.density)
											if(i == 9) break
											newX = a.x + rand(-3, 3)
											newY = a.y + rand(-3, 3)
											continue
										else
											break
									var/obj/gold/gold = new()
									gold.createPile(m, src.Owner, newX, newY, m.z)
									a << "You feel a need to go collect your coins before they're stolen!"

						if(Crippling)
							a:AddCrippling(Crippling, src.Owner)
						if(Shearing)
							a:AddShearing(Shearing, src.Owner)
						if(istype(a, /mob))
							var/mob/spellTarget = a
							if(src.Owner && src.Owner != spellTarget && src.DamageMult >= 0.5)
								spellTarget.last_ranged_hit_time = world.time
								spellTarget.last_ranged_hit_power = min(EffectiveDamage, 4)
							if(src.Owner)
								spellTarget.NoteSkillHit(src.Owner, src.SkillPath)
							if(NerveOverload)
								spellTarget.AddShock(NerveOverload, src.Owner)
							if(CriticalParalyze && prob(CriticalParalyze))
								Stun(spellTarget, 2)
							if(CriticalSpark && prob(CriticalSpark))
								EffectiveDamage *= 1.5
								animate(spellTarget, color = "#fff757")
								animate(spellTarget, color = spellTarget.MobColor, time = 5)
							if(Whirlwind && prob(Whirlwind))
								spellTarget.Knockback(2, src.Owner, Direction=pick(NORTH, SOUTH, EAST, WEST))
							if(TrueToxic)
								spellTarget.AddPoison(TrueToxic, src.Owner)
							if(Bloodletting)
								spellTarget.AddBleed(Bloodletting, src.Owner)
							if(Rust)
								spellTarget.AddShearing(Rust, src.Owner)
							if(TurfMud)
								spellTarget.AddSlow(TurfMud, src.Owner)
							if(Reinforcement && src.Owner)
								src.Owner.HealHealth(Reinforcement/20)
							var/_spellConsumed = 0
							if(from_skill && from_skill.IsSpell && src.Owner)
								_spellConsumed = src.Owner.OnSpellHit(from_skill, spellTarget, src)
								var/obj/Skills/Projectile/_fsp = from_skill
								if(_fsp.ExtendTiles && !extended && spellTarget.Burn > 0)
									extended = 1
									src.Distance += _fsp.ExtendTiles
							if(TurfBurn && !_spellConsumed)
								spellTarget.AddBurn(TurfBurn, src.Owner, (from_skill && from_skill.IsSpell) ? 1 : 0)
						if(Owner.Attunement == "Fox Fire")
							var/heal = EffectiveDamage * ( (1 + Owner.AscensionsAcquired + (FoxFire))/10)
							a:LoseEnergy(heal/2)
							a:LoseMana(heal/2)
							Owner.HealEnergy(heal/2)
							Owner.HealMana(heal/2)
						if(src.Burning&&!src.Owner.HasBurning())
							EffectiveDamage*=max(1,ProjectileDamage(ElementalCheck(src.Owner, a, bonusElements=list("Fire"), damageOnly = 1))/10)
						if(src.Scorching&&!src.Owner.HasScorching())
							EffectiveDamage*=max(1,ProjectileDamage(ElementalCheck(src.Owner, a, 1, bonusElements=list("Fire"), damageOnly = 1))/10)//Forces debuff
						if(src.Drenching&&!src.Owner.HasDrenching())
							EffectiveDamage*=max(1,ProjectileDamage(ElementalCheck(src.Owner, a, bonusElements=list("Water"), damageOnly = 1))/10)
						if(src.Soaking&&!src.Owner.HasSoaking())
							EffectiveDamage*=max(1,ProjectileDamage(ElementalCheck(src.Owner, a, 1, bonusElements=list("Water"), damageOnly = 1))/10)
						if(src.Chilling&&!src.Owner.GetChilling())
							EffectiveDamage*=max(1,ProjectileDamage(ElementalCheck(src.Owner, a, bonusElements=list("Ice"), damageOnly = 1))/10)
						if(src.Freezing&&!src.Owner.HasFreezing())
							EffectiveDamage*=max(1,ProjectileDamage(ElementalCheck(src.Owner, a, 1, bonusElements=list("Ice"), damageOnly = 1))/10)//Forces debuff
						if(src.Crushing&&!src.Owner.HasCrushing())
							EffectiveDamage*=max(1,ProjectileDamage(ElementalCheck(src.Owner, a, bonusElements=list("Earth"), damageOnly = 1))/10)
						if(src.Shattering&&!src.Owner.HasShattering())
							EffectiveDamage*=max(1,ProjectileDamage(ElementalCheck(src.Owner, a, 1, bonusElements=list("Earth"), damageOnly = 1))/10)//Forces debuff
						if(src.Exposing&&!src.Owner.HasExposing())
							EffectiveDamage*=max(1,ProjectileDamage(ElementalCheck(src.Owner, a, bonusElements=list("Wind"), damageOnly = 1))/10)
						if(src.Shredding&&!src.Owner.HasShredding())
							EffectiveDamage*=max(1,ProjectileDamage(ElementalCheck(src.Owner, a, 1, bonusElements=list("Wind"), damageOnly = 1))/10)
						if(src.Shocking&&!src.Owner.HasShocking())
							EffectiveDamage*=max(1,ProjectileDamage(ElementalCheck(src.Owner, a, bonusElements=list("Lightning"), damageOnly = 1))/10)
						if(src.Paralyzing&&!src.Owner.HasParalyzing())
							EffectiveDamage*=max(1,ProjectileDamage(ElementalCheck(src.Owner, a, 1, bonusElements=list("Lightning"), damageOnly = 1))/10)//Forces debuff
						if(src.Poisoning&&!src.Owner.HasPoisoning())
							EffectiveDamage*=max(1,ProjectileDamage(ElementalCheck(src.Owner, a, bonusElements=list("Poison"), damageOnly = 1))/10)
						if(src.Toxic&&!src.Owner.HasToxic())
							EffectiveDamage*=max(1,ProjectileDamage(ElementalCheck(src.Owner, a, 1, bonusElements=list("Poison"), damageOnly = 1))/10)//Forces debuff
						var/bonusElement = list()
						if(Burning||Scorching)
							bonusElement |= "Fire"
						if(Drenching||Soaking)
							bonusElement |= "Water"
						if(Chilling||Freezing)
							bonusElement |= "Ice"
						if(Crushing||Shattering)
							bonusElement |= "Earth"
						if(Exposing||Shredding)
							bonusElement |= "Wind"
						if(Paralyzing||Shocking)
							bonusElement |= "Lightning"
						if(Toxic||Poisoning)
							bonusElement |= "Poison"

						ElementalCheck(src.Owner, a, onlyTheseElements=bonusElement)

						if(src.Owner.inParty(m.ckey))
							EffectiveDamage *= glob.PARTY_DAMAGE_NERF
							if(src.Owner.passive_handler.Get("TeamFighter"))
								EffectiveDamage /= 1+src.Owner.passive_handler.Get("TeamFighter")
						if(src.Owner.party && src.Owner.passive_handler.Get("TeamHater"))
							if(m in src.Owner.party.members)
								EffectiveDamage *= 1+src.Owner.passive_handler.Get("TeamHater")
					/*	if(src.Owner.HasPurity()||src.Purity)//If damager is pure
							var/found=0//Assume you haven't found a proper target
							if(src.Owner.HasHolyMod())//Holy things
								if(a:IsEvil())//Kill evil things
									found=1
							if(!found)//If you don't find what you're supposed to hunt
								goto SkipDamage*/
						var/list/specDmgTypes = buildSpecDmgTypes(SlayerMod)
						if(src.AngelMagicCompatible && m.passive_handler.Get("Judged"))
							EffectiveDamage *= 1.25
						if(src.WarpUser)
							if(src.WarpUserFlashChange && src.Owner)
								animate(src.Owner, color=list(1,0,0, 0,1,0, 0,0,1, 1,1,1), time=2)
								sleep(2)
							if(src.WarpUserBehind)
								src.Owner.Comboz(a, FALSE, TRUE, TRUE)
							else
								src.Owner.Comboz(a)
							if(src.WarpUserFlashChange && src.Owner)
								src.Owner.warp_strike_restore_color()
							if(SkillPath == /obj/Skills/Projectile/Warp_Strike_MasterOfArms && Owner)
								Owner.buffSelf(/obj/Skills/Buffs/SlotlessBuffs/Autonomous/WarpPoint_Buff)
							if(src.WarpResetCD && src.Owner)
								var/obj/Skills/WRS = locate(src.SkillPath) in src.Owner
								if(WRS)
									WRS.RefundCooldown(1)
						if(istype(src.Owner, /mob/Player/AI))
							if(istype(a, /mob/Player/AI))
								for(var/x in src.Owner:ai_alliances)
									if(x in a:ai_alliances)
										EffectiveDamage=0
										break//cancel allied damage
						if(EffectiveDamage>0)
							if(src.SkillPath == /obj/Skills/Projectile/Big_Bang_Attack && ismob(m) && m.HealthPct() < 25)
								EffectiveDamage *= 1.25
							if(from_skill && from_skill.BonusFromBehind && ismob(m) && src.Owner && getBackSide(src.Owner, m))
								EffectiveDamage *= 1 + from_skill.BonusFromBehind
							if(src.MortalBlow)

								if(prob(glob.MORTAL_BLOW_CHANCE * MortalBlow) && !m.MortallyWounded)
									var/mortalDmg = m.Health * 0.05 // 5% of current
									m.LoseHealth(mortalDmg)
									m.WoundSelf(m.HPToPct(mortalDmg))
									m.MortallyWounded += 1
									OMsg(m, "<b><font color=#ff0000>[src] has dealt a mortal blow to [m]!</font></b>")

							if(src.Area=="Beam")
								EffectiveDamage *= m.getRangedResistValue()
								if(src.SkillPath == /obj/Skills/Projectile/Beams/Eraser_Gun && ismob(m))
									if(m.ccActive() || m.HealthPct() <= 30)
										EffectiveDamage *= 1.75
								if(src.SkillPath == /obj/Skills/Projectile/Beams/Final_Crash && ismob(m) && src.Owner && get_dist(src.Owner, m) <= 1)
									EffectiveDamage *= 1.5
								if((istype(m, /mob/Players) || istype(m, /mob/Player/AI)) && m != src.Owner)
									src.Owner.BeamVolleyHitPlayer = 1
								// Skill-level Combustion: temporary attacker bump.
								if(src.Combustion)
									src.Owner.passive_handler.Increase("Combustion", src.Combustion)
								// Elemental absorb: if target absorbs this element, heal instead
								var/_beamAbsorb = 0
								if((src.SpellElement == "Water" || src.SpellElement == "Ice") && m.passive_handler.Get("ChillAbsorb"))
									_beamAbsorb = 1
									m.HealHealth((EffectiveDamage/glob.GLOBAL_BEAM_DAMAGE_DIVISOR) * (0.1 * m.passive_handler.Get("ChillAbsorb")))
								else if(src.Shocking && m.passive_handler.Get("ShockAbsorb"))
									_beamAbsorb = 1
									m.HealHealth((EffectiveDamage/glob.GLOBAL_BEAM_DAMAGE_DIVISOR) * (0.1 * m.passive_handler.Get("ShockAbsorb")))
								else if(src.Shearing && m.passive_handler.Get("WindAbsorb"))
									_beamAbsorb = 1
									m.HealHealth((EffectiveDamage/glob.GLOBAL_BEAM_DAMAGE_DIVISOR) * (0.1 * m.passive_handler.Get("WindAbsorb")))
								else if(EnergyAbsorbHit(m, EffectiveDamage/glob.GLOBAL_BEAM_DAMAGE_DIVISOR))
									_beamAbsorb = 1
								if(!_beamAbsorb)
									var/savedVH_b = 0
									var/savedBA_b = 0
									if(src.BypassTempHP)
										savedVH_b = m.VaizardHealth
										savedBA_b = m.BioArmor
										m.VaizardHealth = 0
										m.BioArmor = 0
									src.Owner.ProjectileAttacking = TRUE
									if(a:isCommitted())
										CounterHitReward(src.Owner, a, min(EffectiveDamage/glob.GLOBAL_BEAM_DAMAGE_DIVISOR, 14))
									var/strike/S = new(src.Owner, a, EffectiveDamage/glob.GLOBAL_BEAM_DAMAGE_DIVISOR)
									S.skill = from_skill
									BeamDbg("strike in=[S.val] hp_before=[a:Health]")
									S.spirit = 1
									S.destructive = src.Destructive
									S.element = src.SpellElement
									S.dmgTypes = specDmgTypes
									S.critEff = CritEffectiveness
									S.blockEff = BlockEffectiveness
									S.critBonus = CritChanceBonus
									S.resolve()
									src.GainProjectileMastery(m)
									if(!a)
										src.Owner.ProjectileAttacking = FALSE
										if(!src.Piercing && !src.beam_owner)
											ProjectileFinish()
										return
									a:ccCountHit()
									src.Owner.ProjectileAttacking = FALSE
									if(src.BypassTempHP)
										m.VaizardHealth = savedVH_b
										m.BioArmor = savedBA_b
								if(src.Combustion && m && !_beamAbsorb)
									var/combThresh = src.Owner.passive_handler["Combustion"]
									if(combThresh <= 80)
										if(m.Burn >= combThresh)
											m.implodeDebuff(combThresh, "Burn")
									else
										if(m.Burn >= 80)
											m.implodeDebuff(combThresh, "Burn")
								if(src.Disarm && m && !_beamAbsorb)
									src.Owner.DisarmTarget(m)
								if(src.Combustion)
									src.Owner.passive_handler.Decrease("Combustion", src.Combustion)
								if(src.InstantDamageChance && m && !m.KO)
									if(prob(src.InstantDamageChance))
										var/divine_dmg = m.Health * 0.1
										var/DefReduction=sqrt(m.GetDef())
										divine_dmg/=DefReduction
										m.LoseHealth(divine_dmg)
										spawn()
											LightningBolt(m)
										spawn()
											m.Earthquake(100, -8, 8, -8, 8)
										OMsg(m, "<b><font color=#FFD700>[m] is seared by divine judgment for [round(divine_dmg)] damage!</font></b>")
								if(src.Owner.UsingAnsatsuken())
									src.Owner.HealMana(src.Owner.SagaLevel/8)
								if(src.Owner.SagaLevel>1&&src.Owner.Saga=="Path of a Hero: Rebirth")
									if(src.Owner.passive_handler["Determination"])
										src.Owner.HealMana(src.Owner.SagaLevel/32)
									else
										src.Owner.HealMana(src.Owner.SagaLevel/8)
							else
								if(MultDamage > 1) EffectiveDamage *= MultDamage
								var/hk = m.ckey ? "[m.ckey]" : "\ref[m]"
								// if not (piercing and theres a mob and they are already hit by key and that value is over or equal multihit+1)
								if(!(Piercing && m && (AlreadyHit[hk] >= MultiHit + 1)) || Bounce)
									if(!AlreadyHit[hk]) AlreadyHit[hk] = 0
									//EffectiveDamage *= clamp((1 - (0.1 *AlreadyHit["[m.ckey]"])), 0.1, 1)
									var/_elemResist = m.getElementResistFor(src.SpellElement, src.ElementalClass)
									if(_elemResist != 1)
										EffectiveDamage *= _elemResist
									if(from_skill && from_skill.IsSpell && src.Owner)
										EffectiveDamage *= src.Owner.SpellHitMult(from_skill, m)
									EffectiveDamage *= m.getRangedResistValue()
									if(from_skill && from_skill.NeedsGun && src.Owner)
										EffectiveDamage *= src.Owner.GunHitMult(m, src)
									if(from_skill && src.Owner && IsKiSkill(from_skill))
										EffectiveDamage *= src.Owner.KiHitMult(m, src)

									// Skill-level Combustion: temporary attacker bump.
									if(src.Combustion)
										src.Owner.passive_handler.Increase("Combustion", src.Combustion)
									// Elemental absorb: if target absorbs this element, heal instead
									var/_stdAbsorb = 0
									if((src.SpellElement == "Water" || src.SpellElement == "Ice") && m.passive_handler.Get("ChillAbsorb"))
										_stdAbsorb = 1
										m.HealHealth(EffectiveDamage * (0.1 * m.passive_handler.Get("ChillAbsorb")))
									else if(src.SpellElement == "Lightning" && m.passive_handler.Get("ShockAbsorb"))
										_stdAbsorb = 1
										m.HealHealth(EffectiveDamage * (0.1 * m.passive_handler.Get("ShockAbsorb")))
									else if(src.SpellElement == "Wind" && m.passive_handler.Get("WindAbsorb"))
										_stdAbsorb = 1
										m.HealHealth(EffectiveDamage * (0.1 * m.passive_handler.Get("WindAbsorb")))
									else if(EnergyAbsorbHit(m, EffectiveDamage))
										_stdAbsorb = 1
									if(!_stdAbsorb)
										var/savedVH = 0
										var/savedBA = 0
										if(src.BypassTempHP)
											savedVH = m.VaizardHealth
											savedBA = m.BioArmor
											m.VaizardHealth = 0
											m.BioArmor = 0
										src.Owner.ProjectileAttacking = TRUE
										if(a:isCommitted())
											CounterHitReward(src.Owner, a, min(EffectiveDamage, 14))
										var/strike/S = new(src.Owner, a, EffectiveDamage)
										S.skill = from_skill
										S.spirit = 1
										S.destructive = src.Destructive
										S.element = src.SpellElement
										S.dmgTypes = specDmgTypes
										S.critEff = CritEffectiveness
										S.blockEff = BlockEffectiveness
										S.critBonus = CritChanceBonus
										S.nowound = src.NoInjury
										if(from_skill && from_skill.ShieldPierce)
											S.shieldPierce = 1
											S.pierce = 1
										if(blinked)
											S.pierce = 1
											if(from_skill && from_skill.last_consumed_total >= 20)
												S.critEff = 1
												S.critBonus = 100
										S.resolve()
										src.GainProjectileMastery(m)
										if(!a)
											src.Owner.ProjectileAttacking = FALSE
											if(!src.Piercing)
												ProjectileFinish()
											return
										a:ccCountHit()
										src.Owner.ProjectileAttacking = FALSE
										if(from_skill && from_skill.NeedsGun && src.Owner && m)
											src.Owner.GunOnHit(m, src)
										if(from_skill && src.Owner && m && IsKiSkill(from_skill))
											src.Owner.KiOnHit(m, src, EffectiveDamage)
										if(src.BypassTempHP)
											m.VaizardHealth = savedVH
											m.BioArmor = savedBA
									if(src.Combustion && m && !_stdAbsorb)
										var/combThresh = src.Owner.passive_handler["Combustion"]
										if(combThresh <= 80)
											if(m.Burn >= combThresh)
												m.implodeDebuff(combThresh, "Burn")
										else
											if(m.Burn >= 80)
												m.implodeDebuff(combThresh, "Burn")
									if(src.Disarm && m && !_stdAbsorb)
										src.Owner.DisarmTarget(m)
									if(src.Combustion)
										src.Owner.passive_handler.Decrease("Combustion", src.Combustion)
									if(CorruptionGain)
										Owner.gainCorruption((EffectiveDamage * 1.5) * glob.CORRUPTION_GAIN)
									if(RuinOnHit && m)
										var/obj/Skills/Buffs/SlotlessBuffs/Ruin/ruin = m.SlotlessBuffs["Ruin"]
										if(!ruin)
											ruin = new/obj/Skills/Buffs/SlotlessBuffs/Ruin()
										ruin.applyStack(m)
									if(m)
										AlreadyHit[hk]++
									if(Piercing && PiercingBang)
										Bang(src.loc, Size=src.PiercingBang, Offset=0, PX=src.VariationX+vhb_ax+step_x, PY=src.VariationY+vhb_ay+step_y, icon_override = ExplodeIcon, color_override = FxBlastTint(src))
								if(src.Owner.UsingAnsatsuken())
									src.Owner.HealMana(src.Owner.SagaLevel/15)
								if(src.Owner.SagaLevel>1&&src.Owner.Saga=="Path of a Hero: Rebirth")
									if(src.Owner.passive_handler["Determination"])
										src.Owner.HealMana(src.Owner.SagaLevel/60)
									else
										src.Owner.HealMana(src.Owner.SagaLevel/15)

							if(a:SenseRobbed<a:SenseUnlocked&&src.Excruciating)
								a:SenseRobbed+=src.Excruciating
								if(a:SenseRobbed>5)
									a:SenseRobbed=5
								if(a:SenseRobbed==1)
									RecoverImage(a)
									a << "You've been stripped of your sense of touch! You find it harder to move!"
								else if(a:SenseRobbed==2)
									RecoverImage(a)
									a << "You've been stripped of your sense of smell! You find it harder to breathe!"
								else if(a:SenseRobbed==3)
									RecoverImage(a)
									a << "You've been stripped of your sense of taste! You find it harder to speak!"
								else if(a:SenseRobbed==4)
									RecoverImage(a)
									a << "You've been stripped of your sense of hearing! You find it harder to hear!"
								else if(a:SenseRobbed==5)
									RecoverImage(a)
									a << "You've been stripped of your sense of sight! You find it harder to see!"
									animate(a:client, color = list(-1,0,0, 0,-1,0, 0,0,-1, 1,1,1), time = 5)
							src.Backfire=0

						if(src.Owner.Grab||a:Grab)
							src.Owner.Grab_Release()
							a:Grab_Release()
					//	SkipDamage
						if(Snaring)
							m.applySnare(Snaring, 'root.dmi')
						if(CooldownDrag)
							m:addCooldownDrag(CooldownDrag, src.Owner)


						if(src.OnMobHit)
							call(text2path(src.OnMobHit))(m, src)
						if(src.Stunner)
							if(src.IgnoreStun)
								a:StunImmune=0
							Stun(a, src.Stunner+src.Owner.GetStunningStrike())
							if(src.Stunner>=5)
								a << "Your mind is under attack!"
								animate(a:client, color = list(-1,-1,-1, -1,-1,-1, -1,-1,-1, 1,1,1), time = 5)
								spawn(10*(src.Stunner-1))
									animate(a:client, color = null, time = 5)
						if(src.Launcher && (!src.HomingCharge || src.HomingChargeSpent >= src.HomingCharge))
							spawn()
								LaunchEffect(src.Owner, a, Launcher )
						if(src.Stasis&&!a:StasisFrozen)
							a:SetStasis(src.Stasis * world.tick_lag)

						if(src.Silencing)
							applySilence(a, src.Silencing * 10)

						if(src.EnergyBurn)
							a:LoseEnergy(src.EnergyBurn)
							if(src.DrainToSelf && src.Owner)
								src.Owner.HealEnergy(src.EnergyBurn)

						if(src.Striking && !EnergyFXProjectileOwned(src))
							src.Owner.HitEffect(a)
							if(src.DamageMult>=0.4)
								KenShockwave(a, Size=max((src.DamageMult+src.Knockback)*max(2*(!src.Owner.HasNullTarget() ? src.Owner.GetGodKi() : 0),1)*GoCrand(0.04,0.4),0.2),PixelX=src.VariationX,PixelY=src.VariationY)
						if(src.Slashing)
							Slash(a, src.Owner.EquippedSword())

						if(FollowUp)
							if(FollowUpDelay == -1)
								Owner.throwFollowUp(FollowUp)
						if(src.LingeringTornado && src.Owner && !src.LingeringTornadoSpawned)
							src.LingeringTornadoSpawned = 1
							var/turf/T = get_turf(src)
							if(T)
								var/obj/leftOver/LingeringTornado/lt = new(T, src.Owner, a)
								lt.init(src.Owner)

						if(src.Knockback && !src.DriveHit(a))
							if(src.Area=="Beam")
								var/KB=src.Knockback*EffectiveDamage*glob.WorldDamageMult
								src.Owner.Knockback(KB, a, src.dir, Forced=0.5, Ki=1, override_speed=src.Speed)
							else
								if(src.MultiHit)
									if(!a:Knockbacked)
										src.Owner.Knockback(1*src.MultiHit, a, src.dir, Forced=2, Ki=1, override_speed=src.Speed)
									else
										src.Owner.Knockback(1, a, src.dir, Ki=1, Forced=2, override_speed=src.Speed)
								else
									src.Owner.Knockback(src.Knockback, a, src.dir, Ki=1)
						//						NoKB

						EnergyFXProjectileHit(src, a)
						if(src.beam_owner)
							return
						if(!src.Piercing)
							if(src.MultiHit)
								src.MultiHit--
								src.Distance++
								if(UsesPixelCollision && src.Homing && a == src.Homing)
									//re-center on the homing target so multi-hit hovers instead of orbiting
									src.loc = a.loc
									src.step_x = a:step_x
									src.step_y = a:step_y
								if(src.MultiHit<0)
									src.MultiHit=0
									ProjectileFinish()
									return
							else
								if(Bounce && CurrentBounce++ < TotalBounce)
									forcedTarget = findNextTarget(a, Owner)
									if(forcedTarget == 0)
										ProjectileFinish()
								else
									ProjectileFinish()
								return
						else
							if(src.Homing && !src.LingeringTornado)
								var/list/Dirs=list(NORTH, NORTHEAST, NORTHWEST, EAST, WEST, SOUTHEAST, SOUTHWEST, SOUTH)
								Dirs.Remove(turn(src.dir, 135))
								Dirs.Remove(turn(src.dir, 180))
								Dirs.Remove(turn(src.dir, 225))
								src.dir=pick(Dirs)
								src.Homing=0
					else
						if(isobj(a))
							if(a:Destructable)
								if(src.Dodgeable<0||src.MiniDivide||src.Divide)
									ReleaseProp(a)
									return
						else if(isturf(a))
							if(src.HyperHoming&&src.Homing||src.HomingCharge&&!src.Homing||src.MiniDivide)
								src.loc=a
								return
							else if(src.Divide)
								return
							else
								ProjectileFinish()
								return
						else
							ProjectileFinish()
							return
				Move()
					var/turf/gfx_water_before = get_turf(src)
					if(pm_substep) //per-tile effects only when a tile line is crossed
						if(src.EdgeOfMapProjectile())
							ProjectileFinish()
							return
						var/turf/pre = loc
						var/pre_step_x = src.step_x
						var/pre_step_y = src.step_y
						. = ..()
						if(loc == pre) return
						src.LeaveProjectileAfterimage(pre, pre_step_x, pre_step_y)
						GfxProjectileWaterMove(src, gfx_water_before)
						if(src.MiniDivide)
							if(istype(pre, /turf))
								Destroy(pre, 9001)
						if(src.Divide)
							for(var/turf/t in view(src.Divide, src))
								Destroy(t, 9001)
						if(src.Trail)
							if(src.MultiTrail)
								WaveTrail(src.Trail, src.VariationX+src.TrailX, src.VariationY+src.TrailY, src.dir, pre, src.TrailDuration, src.TrailSize)
							else
								LeaveTrail(src.Trail, src.VariationX+src.TrailX, src.VariationY+src.TrailY, src.dir, pre, src.TrailDuration, src.TrailSize)
						if(isnull(src.FlightAngle))
							src.Distance--
						return
					if(src.EdgeOfMapProjectile())
						ProjectileFinish()
						return
					var/turf/afterimage_loc = src.loc
					var/afterimage_step_x = src.step_x
					var/afterimage_step_y = src.step_y
					if(src.MiniDivide)
						if(istype(src.loc, /turf))
							Destroy(src.loc, 9001)
					if(src.Divide)
						for(var/turf/t in view(src.Divide, src))
							Destroy(t, 9001)
					if(src.Trail)
						if(src.MultiTrail)
							WaveTrail(src.Trail, src.VariationX+src.TrailX, src.VariationY+src.TrailY, src.dir, src.loc, src.TrailDuration, src.TrailSize)
						else
							LeaveTrail(src.Trail, src.VariationX+src.TrailX, src.VariationY+src.TrailY, src.dir, src.loc, src.TrailDuration, src.TrailSize)

					src.Distance--
					. = ..() //pixel movers need the real px-moved return for glide hints
					if(src.loc && src.loc != afterimage_loc)
						src.LeaveProjectileAfterimage(afterimage_loc, afterimage_step_x, afterimage_step_y)
					GfxProjectileWaterMove(src, gfx_water_before)
				var/tmp/mob/forcedTarget
				proc/findNextTarget(mob/p, mob/o)
					for(var/mob/a in view(Bounce, p))
						if(a == p || a == o || a.PureRPMode || a.Stasis || o.inParty(a.ckey))
							continue
						return a
					return 0
				proc/ProjectileFinish() //This function should allow the garbage collector to take care of projectiles. For this to work, make sure all references TOWARD the projectile are cleansed.
					//Or it will persist even in the void
					if(!QuincyFinishPass) return QuincyFinish()
					QuincyFinishPass = 0
					if(clash_lock && !clash_lock.ended) return
					walk(src, 0)
					if(0 > Distance) return
					Distance=-1
					if(src.efx_shot) src.efx_shot.Finish(src, src.Killed)
					if(src.drive_mob) src.DriveEnd()
					var/efx_drew = EnergyFXProjectileFinish(src)

					if(!Killed && (MultiHit > 0) && Area != "Beam")
						if(UsesPixelCollision)
							if(src.Explode)
								var/pr = src.ExplodeRadiusPx ? src.ExplodeRadiusPx : 16*src.Explode
								var/pcx = LowerX() + Width()/2 + vhb_ax //FireOffset skills detonate where the art died
								var/pcy = LowerY() + Height()/2 + vhb_ay
								if(glob.PIXEL_DEBUG) world.log << "PXC: [src] endpoint blast at ([x],[y]) r=[pr]"
								for(var/mob/m in view(round(pr/world.icon_size)+2, src) | BigBodiesNear(src, round(pr/world.icon_size)+2, TRUE))
									if(src.Killed || !src.Owner)
										break
									if(CircleHitsBody(pcx, pcy, pr, m))
										if(glob.PIXEL_DEBUG) world.log << "PXC: [src] blast hit -> [m] at ([m.x],[m.y])"
										Hit(m, MultDamage = MultiHit)
						else
							for(var/mob/m in view(max(1, Radius), src))
								Hit(m, MultDamage = MultiHit)

					if(Owner)
						Owner.Frozen = 0
					if(src.TurfShiftEnd)
						if(src.TurfShiftEndSize)
							for(var/turf/t in Turf_Circle(src, TurfShiftEndSize))
								TurfShift(TurfShiftEnd, t, 10+Delay, src, OBJ_LAYER+0.01)

					if(src.Trail && isnull(src.bfx_plane))
						if(src.MultiTrail)
							WaveTrail(src.Trail, src.VariationX+src.TrailX, src.VariationY+src.TrailY, src.dir, src.loc, src.TrailDuration, src.TrailSize)
						else
							LeaveTrail(src.Trail, src.VariationX+src.TrailX, src.VariationY+src.TrailY, src.dir, src.loc, src.TrailDuration, src.TrailSize)
					if(!src.Killed && src.Owner)
						if(from_skill && src.Owner)
							src.Owner.OnSpellImpact(from_skill, src)
						if(src.Explode)
							if(isnull(src.bfx_plane) && !efx_drew)
								Bang(src.loc, Size=src.Explode, Offset=0, PX=src.VariationX+vhb_ax+step_x, PY=src.VariationY+vhb_ay+step_y, icon_override = ExplodeIcon, color_override = FxBlastTint(src))
							if(src.loc && src.ImpactFrame)
								FxHeavyImpact(src.loc, src)
						if(src.Cluster)
							for(var/c=src.ClusterCount, c>0, c--)
								var/obj/Skills/Projectile/_Projectile/cb
								if(src.ClusterAdjust)
									cb = src.Owner.Blast(src.Cluster, src.loc, 0, src.icon)
								else
									cb = src.Owner.Blast(src.Cluster, src.loc, 0)
								if(PmActive() && cb && cb.loc == src.loc)//inherit the impact point's mid-tile offset
									cb.step_x = src.step_x
									cb.step_y = src.step_y
								sleep(src.ClusterDelay)
						if(src.SurroundBurst)
							var/list/burst_dirs = list(NORTH, NORTHEAST, EAST, SOUTHEAST, SOUTH, SOUTHWEST, WEST, NORTHWEST)
							for(var/d in burst_dirs)
								var/turf/T = get_step(src, d)
								if(T)
									var/obj/Skills/Projectile/_Projectile/sb = src.Owner.Blast(src.SurroundBurst, T, 0, 0, d)
									if(PmActive() && sb && sb.loc == T)//center the ring on the impact sprite
										sb.step_x = src.step_x
										sb.step_y = src.step_y
						if(!src.MaxMultiHit&&!src.Piercing&&!src.Striking&&!src.Slashing&&!src.Explode&&!src.Cluster&&src.Area!="Beam"&&!efx_drew)
							if(!src.Trail)
								Bang(src.loc, Size=0.5, Offset=0, PX=src.VariationX+vhb_ax+step_x, PY=src.VariationY+vhb_ay+step_y, color_override = FxBlastTint(src))
							else
								Bang(src.loc, Size=0.5, Offset=0, PX=src.VariationX+src.TrailX+vhb_ax+step_x, PY=src.VariationY+src.TrailY+vhb_ay+step_y, color_override = FxBlastTint(src))
					endLife()
				proc
					Life()
						if(UsesPixelCollision)
							return PixelLife()
						if(beam_owner)
							return
						Cooldown=-1 //Keeps active projectiles from moving onto the player during their movements.
						//locked segments must never exit this loop - see projectile_pixel.dm
						while(src.Distance>0 || (src.clash_lock && !src.clash_lock.ended))
							if(src.clash_lock)
								if(src.clash_lock.ended) //struggle over and never cleared us: self-heal
									src.clash_lock = null
								else //frozen: hold position, no scans, no walk
									walk(src, 0)
									sleep(world.tick_lag) //tick-rate poll: the column resumes together
									continue
							if(src.Area=="Beam")
								src.BeamGraphics()
							if(src.EdgeOfMapProjectile())
								Distance=0
								break
							if(src.Homing)
								if(!src.Owner.Target && !forcedTarget)
									Distance=0
								if(forcedTarget)
									Homing = forcedTarget
								if(src.LosesHoming)
									var/Time=src.LosesHoming
									spawn(Time)
										if(src.RandomPath)
											var/list/Dirs=list(NORTH, NORTHEAST, NORTHWEST, EAST, WEST, SOUTHEAST, SOUTHWEST, SOUTH)
											Dirs.Remove(turn(src.dir, 135))
											Dirs.Remove(turn(src.dir, 180))
											Dirs.Remove(turn(src.dir, 225))
											src.dir=pick(Dirs)
										src.Homing=0
										src.LosesHoming=Time
									src.LosesHoming=0
								if(!src.Backfire)
									spawn(30)
										src.Backfire=1
							if(src.HomingCharge&&!src.Homing&&!src.HomingChargeSpent)
								src.HomingCharge-=1
								src.HomingChargeSpent=1
								spawn(src.HomingDelay)
									if(src.Owner)
										if(src.Owner.Target&&src.Owner.Target!=src.Owner)
											src.Homing=src.Owner.Target
										src.Distance=src.DistanceMax
										src.HomingChargeSpent=0
							if(src.HyperHoming&&src.Homing||src.HomingCharge&&!src.Homing)
								if(src.Owner)

									if(forcedTarget || (src.Owner.Target&&ismob(src.Owner.Target)))
										var/target = forcedTarget ? forcedTarget : src.Owner.Target
										if(target in view(src.Radius, src))
											src.Bump(target)
							else
								for(var/atom/a in view(src.Radius, src))
									if(src.StormFall&&a.pixel_z!=src.pixel_z)
										continue
									if(a==src.Owner&&!src.Backfire)
										continue
									if(a.Owner==src.Owner)
										continue
									if(a==src)
										continue
									if(istype(a, /mob)&&a.density)
										src.Bump(a)
									else
										if(a.density)
											if(src.loc==a||src.loc==a.loc)
												src.Bump(a)
								for(var/obj/Skills/Projectile/_Projectile/p in view(src.Radius, src))
									if(p.Owner==src.Owner)
										continue
									if(p==src)
										continue
									src.Bump(p)
							if(src.ProjectileSpin)
								if(!src.transform)
									src.transform = matrix()
								src.transform = src.transform.Turn(src.ProjectileSpin)
							sleep(src.Speed * SlowMoDelayMult(src))
							if(FadeOut && FadeOut>=Distance)
								animate(src, alpha=0, time=max(1,FadeOut*Speed), flags=ANIMATION_PARALLEL)
								FadeOut=0

							if(0>=Distance)
								break
							if(src.Area!="Beam")
								if(from_skill) SpellFlightStep()
								if(src.Homing)
									src.dir=get_dir(src, src.Homing)
								else
									if(src.RandomPath==2)
										var/ODir=src.dir
										while(src.dir==ODir)
											src.dir=pick(NORTH, NORTHEAST, NORTHWEST, EAST, WEST, SOUTHEAST, SOUTHWEST, SOUTH)
								if(!src.Static&&(!src.StormFall||(src.StormFallHoming&&src.Homing&&src.pixel_z<=0)))
									step(src, src.dir)
								else//for statics
									if(!(src.StormFallHoming && src.Homing && src.pixel_z > 0))
										src.Distance--
									if(src.StormFall && !src.storm_dropped)
										animate(src, pixel_z=-1, flags=ANIMATION_RELATIVE)
							if(src.Area=="Beam"&&!src.clash_lock) //a clash formed mid-iteration: no extra step
								walk(src, src.dir, src.Speed)
						if(Owner) Owner.active_projectiles -= src
						ProjectileFinish()
						return

mob
	proc
		BeamCharge(var/obj/Skills/Projectile/Z)
			set waitfor=0
			src.BeamFiringVolley=0
			src.Beaming=1
			src.BeamCharging=0.5
			if(!src.EnergyFXChargeHook(Z))
				if(Z.ChargeIcon)
					if(Z.ChargeIconUnder)
						src.Chargez("Add", image(icon=Z.ChargeIcon, pixel_x=Z.ChargeIconX, pixel_y=Z.ChargeIconY), 1)
					else
						src.Chargez("Add", image(icon=Z.ChargeIcon, pixel_x=Z.ChargeIconX, pixel_y=Z.ChargeIconY), 0)
				else
					src.Chargez("Add")
			Z.Charging=1
		BeamStop(var/obj/Skills/Projectile/Z)
			set waitfor=0
			src.icon_state=""
			src.Beaming=0
			Z.Charging=0
			src.BeamsRelease(Z) //V2: the beam detaches and flies on; it is never orphaned
			if(src.BeamFiringVolley && !src.BeamVolleyHitPlayer && Z.Cooldown > 0 && Z.Area=="Beam")
				Z.halve_next_cd=1
			src.BeamFiringVolley=0
			src.BeamVolleyHitPlayer=0
			if(src.TomeSpell(Z))
				Z.Cooldown()
			else
				Z.Cooldown()
obj
	Skills
		Projectile
			proc
				BeamGraphics()
					src.animate_movement=NO_STEPS
					if(src.Stream)
						return
					var/turf/behind = get_step(src, turn(src.dir, 180))
					if(behind == src.Owner?.loc || src.loc == src.Owner?.loc)
						src.icon_state="origin"
						src.layer=5
					else
						var/Found=0
						for(var/mob/m in get_step(src, src.dir))
							Found=1
						for(var/obj/Skills/Projectile/p in get_step(src, src.dir))
							if(p.Owner==src.Owner)
								continue
							Found=1
						if(Found==1&&src.Distance&&!src.Piercing)
							src.icon_state="struggle"
							src.layer=5
						else
							src.layer=4
							src.icon_state="head"
							if(locate(src.type, get_step(src, src.dir)))
								src.icon_state="tail"
							if(!locate(src.type, get_step(src, turn(src.dir, 180))))
								src.icon_state="end"
								src.layer=5
					if(src.icon_state == "head")
						if(!src._fx_glowed)
							src._fx_glowed = 1
							FxAttachLight(src, null)
					else if(src._fx_glowed)
						src._fx_glowed = 0
						FxDetachLight(src)

/obj/Skills/Projectile/_Projectile/proc/TransferOwner(mob/m)
	if(Owner == m) return
	if(ismob(Owner)) Owner.active_projectiles -= src
	Owner = m
	if(ismob(m)) m.active_projectiles |= src

/obj/Skills/Projectile/_Projectile/proc/EnergyAbsorbHit(mob/m, dmg)
	if(!istype(m) || !m.passive_handler || dmg <= 0) return 0
	var/v = m.passive_handler.Get("EnergyAbsorb")
	if(v <= 0) return 0
	if(SpellElement || Shocking || Shearing) return 0
	if(from_skill && (from_skill.ElementalClass || (from_skill.NeedsGun && !gun_energy))) return 0
	if(StrScaling > ForScaling) return 0
	if(m.dir != turn(dir, 180)) return 0
	m.HealEnergy(dmg * 0.1 * v)
	return 1
