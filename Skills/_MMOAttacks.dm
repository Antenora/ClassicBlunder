/obj/Skills/Projectile/ChaosSaberWave/MMOFallbackWave
	name = "ChaosSaberWave"
	DamageMult = 20

obj/AttackMarker
	icon = 'MMOAttackMarker.dmi'
	icon_state = "WarningBox"
	layer = EFFECTS_LAYER
	mouse_opacity = 0

	var/mob/owner
	var/obj/Skills/Projectile/template
	var/fire_dir
	var/x_spawn_offset = 0
	var/y_spawn_offset = 0

	New(loc, mob/O, obj/Skills/Projectile/T, delay = 0, dir_ = null, xo = 0, yo = 0)
		..()
		owner = O
		template = T
		fire_dir = dir_
		x_spawn_offset = xo
		y_spawn_offset = yo
		spawn(delay) Fire()

	proc/Fire()
		if(!loc) return
		if(owner && owner.loc && owner.z == z && template)
			var/turf/T = locate(x + x_spawn_offset, y + y_spawn_offset, z)
			if(!T) T = loc
			owner.Blast(template, T, GivesMessage = 0, DirOverride = fire_dir || template.DirOverride)
		Clear()

	proc/Clear()
		owner = null
		template = null
		loc = null


mob/proc/GetMMOProjectileOffset(direction, offset_amount = 4)
	var/list/offsets = list("x" = 0, "y" = 0)
	switch(direction)
		if(EAST)  offsets["x"] = -offset_amount
		if(WEST)  offsets["x"] = offset_amount
		if(NORTH) offsets["y"] = -offset_amount
		if(SOUTH) offsets["y"] = offset_amount
	return offsets


mob/proc/MakeMMOTemplate(projectile_path, turf/anchor)
	if(!ispath(projectile_path, /obj/Skills/Projectile))
		projectile_path = /obj/Skills/Projectile/ChaosSaberWave/MMOFallbackWave
	var/obj/Skills/Projectile/P = new projectile_path
	P.adjust(src)
	P.SpawnPosition = anchor
	P.XSpawnOffset = 0
	P.YSpawnOffset = 0
	return P


mob/proc/SpawnMMOMarkers(projectile_path, Target, list/points, base_delay = 20, delay_step = 0, offset_amount = 4)
	if(!Target || !points || !points.len) return FALSE
	var/turf/Center = get_turf(Target)
	if(!Center) return FALSE

	var/obj/Skills/Projectile/T = MakeMMOTemplate(projectile_path, Center)
	var/count = 0
	for(var/entry in points)
		if(!islist(entry)) continue
		var/turf/at = locate(Center.x + entry["x"], Center.y + entry["y"], Center.z)
		if(!at) continue
		var/fire_dir = entry["dir"]
		var/list/off = GetMMOProjectileOffset(fire_dir, offset_amount)
		var/d = base_delay + (delay_step ? count * delay_step : round(count / 2))
		new /obj/AttackMarker(at, src, T, d, fire_dir, off["x"], off["y"])
		count++
	return count > 0


// Patterns

mob/proc/SpawnMMOSingleMarker(projectile_path, Target, base_delay = 20)
	var/list/points = list()

	points += list(list(
		"x" = 0,
		"y" = 0,
		"dir" = null
	))

	return SpawnMMOMarkers(projectile_path, Target, points, base_delay)

mob/proc/SpawnMMOCheckerboardMarkers(projectile_path, Target, marker_range = 3, base_delay = 20, delay_step = 0)
	var/list/points = list()

	for(var/dx = -marker_range to marker_range)
		for(var/dy = -marker_range to marker_range)
			if((abs(dx) + abs(dy)) % 2 != 0)
				continue

			points += list(list(
				"x" = dx,
				"y" = dy,
				"dir" = null
			))

	return SpawnMMOMarkers(projectile_path, Target, points, base_delay, delay_step)

mob/proc/SpawnMMOCrossMarkers(projectile_path, Target, marker_range = 3, base_delay = 20, delay_step = 0.25, second_line_delay = 10)
	if(!Target)
		return FALSE

	var/turf/Center = get_turf(Target)
	if(!Center)
		return FALSE

	var/list/horizontal_points = list()
	var/list/vertical_points = list()

	for(var/dx = -marker_range to marker_range)
		var/fire_dir

		if(dx > 0)
			fire_dir = NORTH
		else
			fire_dir = SOUTH

		horizontal_points += list(list(
			"x" = dx,
			"y" = 0,
			"dir" = fire_dir
		))

	for(var/dy = -marker_range to marker_range)
		var/fire_dir

		if(dy > 0)
			fire_dir = EAST
		else
			fire_dir = WEST

		vertical_points += list(list(
			"x" = 0,
			"y" = dy,
			"dir" = fire_dir
		))

	SpawnMMOMarkers(projectile_path, Target, horizontal_points, base_delay, delay_step)

	spawn(second_line_delay)
		SpawnMMOMarkers(projectile_path, Target, vertical_points, base_delay, delay_step)

	return TRUE

mob/proc/SpawnMMOAlternatingHorizontalMarkers(projectile_path, Target, marker_range = 6, rounds = 4, base_delay = 20, round_delay = 10, delay_step = 0, offset_amount = 4)
	if(!Target)
		return FALSE

	var/turf/Center = get_turf(Target)
	if(!Center)
		return FALSE

	if(rounds <= 0)
		return FALSE

	for(var/round_index = 0 to rounds - 1)
		var/list/points = list()

		for(var/dx = -marker_range to marker_range)
			if((abs(dx) + round_index) % 2 != 0)
				continue

			points += list(list(
				"x" = dx,
				"y" = 0,
				"dir" = SOUTH
			))

		var/this_round_delay = base_delay + (round_index * round_delay)

		SpawnMMOMarkers(
			projectile_path,
			Target,
			points,
			this_round_delay,
			delay_step,
			offset_amount
		)

	return TRUE

obj/Skills
	Projectile
		Swords_of_Revealing_Light
			NewCost = TIER_3_COST
			NewCopyable = 4
			Copyable=2
			DamageMult=0.7
			Blasts=4
			AccMult=10
			MenuIcon="SwordsOfRevealingLight"
			Cooldown=12
			EnergyCost=3
			Crippling=10
			NoGCD=1
			Piercing=1
			Striking=1
			IconSize=1
			Dodgeable=0
			ManaCost=20
			adjust(mob/p)
				DamageMult = initial(DamageMult)
			verb/Swords_of_Revealing_Light()
				set category="Skills"
				set hidden=0
				if(Using || cooldown_remaining)
					return FALSE

				var/hyper_mana_cost = ManaCost
				if(usr.ManaAmount < hyper_mana_cost)
					usr << "You need [hyper_mana_cost] mana."
					return FALSE
				if(usr.Energy < EnergyCost)
					usr << "You need [EnergyCost] energy."
					return FALSE
				if(!usr.Target || usr.Target == usr)
					usr << "You need a valid target."
					return FALSE
				adjust(usr)
				usr.ManaAmount -= hyper_mana_cost
				if(usr.ManaAmount < 0)
					usr.ManaAmount = 0
				usr.LoseEnergy(EnergyCost)
				src.Cooldown(1, null, usr)
				usr.SpawnMMOAlternatingHorizontalMarkers(/obj/Skills/Projectile/SwordsOfRevealingLightProjectile, usr.Target, 16,4,15,10)
				return TRUE
		SwordsOfRevealingLightProjectile
			YSpawnOffset=10
			DamageMult=0.7
			AccMult=10
			Distance=20
			Cooldown=0
			IconSize=1
			Dodgeable=0
			DirOverride=2
			NoGCD=1
			Crippling=10
			ignoreBetterAim = TRUE // my fucking god tigers what did you do
			Piercing=1
			Striking=1
			ManaCost=0
			Cooldown=0
			Trail='Trail - Plasma.dmi'
			TrailSize=1
			IconLock='SwordOfRevealingLight.dmi'
			adjust(mob/p)
				DamageMult = initial(DamageMult) * glob.MMO_PROJ_DAMAGE_MULT
			verb/Sword_of_Revealing_Light_Fire()
				set category="Skills"
				set hidden=1
				return TRUE