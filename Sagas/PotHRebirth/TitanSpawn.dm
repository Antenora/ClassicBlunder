#define TITAN_SPAWN_EVERY 15 SECONDS
#define TITAN_SPAWN_MAX 6
#define TITAN_SPAWN_STAT 0.1
#define TITAN_SPAWN_LEASH 15
#define TITAN_LEAK_PER 1

mob/var/tmp/list/TitanSpawns
mob/var/tmp/TitanNextSpawn = 0
mob/var/tmp/TitanLastTick = 0

/mob/proc/TitanSpawnEligible()
	if(Saga != "Path of a Hero: Rebirth") return 0
	if(RebirthHeroType != "Cyan" || FinalHeroChoice != "Roaring Knight") return 0
	if(!TheCalamity || KO || Dead) return 0
	return 1

/mob/proc/TitanSpawnsLive()
	var/list/keep = list()
	for(var/mob/Player/AI/Titan_Spawn/t in TitanSpawns)
		if(!t.titan_gone && t.loc)
			keep += t
	TitanSpawns = keep.len ? keep : null
	return keep


/mob/proc/TitanCalamityTick()
	if(!TitanSpawnEligible())
		if(TitanSpawns) TitanSpawnsClear()
		TitanLastTick = 0
		return

	if(TitanLastTick && world.time - TitanLastTick > 3 SECONDS)
		TitanNextSpawn += world.time - TitanLastTick
	TitanLastTick = world.time
	if(PureRPMode)
		TitanNextSpawn = max(TitanNextSpawn, world.time + TITAN_SPAWN_EVERY)
		return
	if(!TitanNextSpawn)
		TitanNextSpawn = world.time + TITAN_SPAWN_EVERY
	var/list/live = TitanSpawnsLive()
	if(world.time >= TitanNextSpawn)
		TitanNextSpawn = world.time + TITAN_SPAWN_EVERY
		if(live.len < TITAN_SPAWN_MAX)
			TitanSpawnRaise()
			live = TitanSpawnsLive()
	if(live.len)
		TitanDreadPulse(live.len)

/mob/proc/TitanSpawnRaise() // watch us grow twin
	if(PureRPMode) return null
	var/turf/center = get_turf(src)
	if(!center) return null
	var/mob/Player/AI/Titan_Spawn/t = new
	ticking_ai.Remove(t)
	t.loc = QuincyFingerSpot(center)
	t.name = "Titan Spawn"
	t.icon = 'TitanSpawn.dmi'
	var/matrix/M = matrix()
	M.Scale(1)
	t.transform = M
	t.ai_owner = src
	t.ai_follow = 1
	t.ai_hostility = 2
	t.ai_focus_owner_target = 1
	t.ai_protection = 20
	t.companion_def_mode = 0
	t.prev_owner_health = Health
	t.Timeless = 1
	t.ai_team_fire = 0
	t.ai_alliances = NamekPokoAlliances()
	t.StrMod = round(TITAN_SPAWN_STAT * (StrMod + StrAscension), 0.001)
	t.EndMod = round(TITAN_SPAWN_STAT * (EndMod + EndAscension), 0.001)
	t.ForMod = round(TITAN_SPAWN_STAT * (ForMod + ForAscension), 0.001)
	t.OffMod = round(TITAN_SPAWN_STAT * (OffMod + OffAscension), 0.001)
	t.DefMod = round(TITAN_SPAWN_STAT * (DefMod + DefAscension), 0.001)
	t.SpdMod = round(TITAN_SPAWN_STAT * (SpdMod + SpdAscension), 0.001)
	t.VitMod = t.EndMod
	t.RecovMod = RecovMod
	t.Potential = Potential
	t.SetHealthPct(50)
	ai_followers += t
	companion_ais += t
	if(!TitanSpawns) TitanSpawns = list()
	TitanSpawns += t
	t.AIAvailablePower()
	t.last_powercheck = world.time
	t.aiGain()
	if(ismob(Target) && Target != src && !(Target.ckey && inParty(Target.ckey)))
		t.SetTarget(Target)
	KenShockwave(t, Size = 0.6, Blend = 2, Time = 6)
	OMsg(src, "<font color='#aa60db'>Ink spills across the world further, and takes form beside [src]...</font>")
	return t

/mob/proc/TitanSpawnsClear()
	for(var/mob/Player/AI/Titan_Spawn/t in TitanSpawns)
		t.TitanCrumble()
	TitanSpawns = null
	TitanNextSpawn = 0

/mob/proc/TitanDreadPulse(n)
	var/leak = n * TITAN_LEAK_PER
	for(var/mob/Players/P in players)
		if(P == src || P.z != z || P.PureRPMode) continue
		if(P.ckey && inParty(P.ckey)) continue
		P.TitanDreadApply(leak)

/obj/Skills/Buffs/SlotlessBuffs/Autonomous/Debuff/Darkness_Falls
	AlwaysOn = 0
	NeedsPassword = 0
	TimerLimit = 5
	BuffName = "Darkness Falls"
	passives = list("EnergyLeak" = 1, "ManaLeak" = 1)
	ActiveMessage = null
	OffMessage = null
	var/tmp/dread_level = 0

	Trigger(mob/User, Override, reseting = FALSE)
		var/wasOn = User.BuffOn(src)
		. = ..()
		if(!wasOn && User.BuffOn(src))
			User << "<b>Darkness constricts you...</b><br><font color='#aa60db'>Energy and Mana will leak while Spawns remain on the field!</font>"
		else if(wasOn && !User.BuffOn(src))
			User << "<font color='#aa60db'>You feel the dread lift... for now.</font>"

/mob/proc/TitanDreadApply(leak)
	if(TitanSpawns) return
	var/obj/Skills/Buffs/SlotlessBuffs/Autonomous/Debuff/Darkness_Falls/d = FindSkill(/obj/Skills/Buffs/SlotlessBuffs/Autonomous/Debuff/Darkness_Falls)
	if(!d)
		d = new
		AddSkill(d)
	if(!BuffOn(d))
		d.dread_level = leak
		d.passives = list("EnergyLeak" = leak, "ManaLeak" = leak)
		d.Trigger(src, 1)
	else if(d.dread_level != leak)
		passive_handler.decreaseList(d.current_passives)
		d.passives = list("EnergyLeak" = leak, "ManaLeak" = leak)
		d.current_passives = d.passives
		passive_handler.increaseList(d.passives)
		d.dread_level = leak
	d.Timer = 0

/mob/Player/AI/Titan_Spawn
	var/tmp/titan_gone = 0

	Update()
		set waitfor = 0
		if(titan_gone) return
		var/mob/P = ai_owner
		if(!ismob(P) || !(src in P.TitanSpawns) || KO || Dead || !loc || !P.TitanSpawnEligible())
			TitanCrumble()
			return
		if(P.PureRPMode) return
		if(P.z != z || get_dist(src, P) > TITAN_SPAWN_LEASH)
			loc = get_turf(P)
			step_x = 0
			step_y = 0
			RemoveTarget()
			ai_state = "Idle"
		..()

	Unconscious(mob/P, text)
		TitanCrumble()

	Death(mob/P, text, SuperDead = 0, NoRemains = 0, extraChance, fakeDeath)
		TitanCrumble()

	AIAvailablePower()
		var/mob/P = ai_owner
		..()
		if(!ismob(P)) return
		if(istype(P, /mob/Players))
			temp_potential_power(P)
		var/want = P.potential_power_mult * TITAN_SPAWN_STAT
		if(potential_power_mult > 0)
			Power *= want / potential_power_mult
		potential_power_mult = want

	proc/TitanCrumble()
		if(titan_gone) return
		titan_gone = 1
		var/mob/P = ai_owner
		if(P)
			P.ai_followers -= src
			if(P.TitanSpawns) P.TitanSpawns -= src
		companion_ais -= src
		ticking_ai.Remove(src)
		ai_owner = null
		RemoveTarget()
		animate(src, alpha = 0, time = 5)
		spawn(6)
			loc = null
			del src
