var/global/list/buildFixtureTypes
turf/var/custom_def = ""

/proc/BuildFixtureTypesInit()
	if(buildFixtureTypes)
		return
	buildFixtureTypes = list()
	for(var/p in list(/turf/MidgarTiles/MidgarStairs, /turf/KatieTurf/Space/Floors/Floor_11, /turf/KatieTurf/Space/Floors/Floor_12, /turf/KatieTurf/Space/Floors/Floor_13, /turf/KatieTurf/Space/Floors/Floor_14, /turf/KatieTurf/Space/Floors/Floor_15, /turf/KatieTurf/Floor/Floor_23, /obj/KatieObj/Misc/Misc_95))
		for(var/q in typesof(p))
			buildFixtureTypes[q] = "stairs"
	for(var/p in list(/obj/Turfs/IconsXLBig/Icon46))
		for(var/q in typesof(p))
			buildFixtureTypes[q] = "ladder"
	for(var/p in list(/obj/Turfs/IconsX/Icon139, /obj/Turfs/IconsX/Icon140))
		for(var/q in typesof(p))
			buildFixtureTypes[q] = "bridge"

/proc/BuildFixtureKindOf(atom/A)
	if(!A)
		return ""
	if(istype(A, /turf/CustomTurf))
		var/datum/build_custom_def/D = BuildCustomDefForTurf(A)
		return D ? BuildCustomFixture(D) : ""
	if(istype(A, /obj/Turfs/CustomObj1))
		var/datum/build_custom_def/D2 = BuildCustomDefForObj(A)
		return D2 ? BuildCustomFixture(D2) : ""
	var/mech = ""
	if(isturf(A))
		var/turf/MT = A
		mech = MT.m48_mech
	else if(isobj(A))
		var/obj/MO = A
		mech = MO.m48_mech
	if(mech == "stairs" || mech == "ladder" || mech == "bridge")
		return mech
	BuildFixtureTypesInit()
	return buildFixtureTypes[A.type] || ""

/proc/BuildFixtureObj(obj/O)
	return istype(O, /obj/Turfs) || istype(O, /obj/KatieObj) || length(O.m48_mech)

/proc/BuildFixtureAt(turf/T, kind)
	if(!T)
		return 0
	if(kind == "bridge" && Map48DeckAt(T))
		return 1
	if(BuildFixtureKindOf(T) == kind)
		return 1
	for(var/obj/O in T)
		if(BuildFixtureObj(O))
			if(BuildFixtureKindOf(O) == kind)
				return 1
	return 0

/proc/BuildWalkableFixtureAt(turf/T)
	if(!T)
		return 0
	if(length(BuildFixtureKindOf(T)))
		return 1
	for(var/obj/O in T)
		if(BuildFixtureObj(O))
			if(length(BuildFixtureKindOf(O)))
				return 1
	return 0

/proc/BuildBridgeAt(turf/T)
	return BuildFixtureAt(T, "bridge")

turf/Enter(atom/movable/O, atom/oldloc)
	. = ..()
	if(!. && ismob(O) && BuildWalkableFixtureAt(src))
		. = 1
