/obj/MapProp/Map48Mech/Switch
	var/m48_on = 0

/obj/MapProp/Map48Mech/Switch/proc/IsPlate()
	return initial(density) ? 0 : 1

/obj/MapProp/Map48Mech/Switch/Click()
	if(!usr || !usr.client || get_dist(usr, src) > 1 || IsPlate())
		return
	SetOn(!m48_on)

/obj/MapProp/Map48Mech/Switch/proc/SetOn(on)
	on = on ? 1 : 0
	if(on == m48_on)
		return
	m48_on = on
	Map48MechRun(src, on, m48_step_ds)
	var/plate = IsPlate()
	for(var/obj/T in Map48MechTargets(src))
		Map48MechDrive(T, plate ? on : !Map48MechIsOpen(T))

/obj/MapProp/Map48Mech/Switch/proc/PlateLoad(mob/skip)
	for(var/mob/M in obounds(src))
		if(M != skip && !M.Flying)
			return 1
	return 0

/obj/MapProp/Map48Mech/Switch/Crossed(atom/movable/AM)
	..()
	if(!IsPlate() || !ismob(AM))
		return
	var/mob/M = AM
	if(!M.Flying)
		SetOn(1)

/obj/MapProp/Map48Mech/Switch/Uncrossed(atom/movable/AM)
	..()
	if(!IsPlate() || !ismob(AM))
		return
	if(!PlateLoad(AM))
		SetOn(0)

/datum/build_session/var/tmp/m48_link_on = 0
/datum/build_session/var/tmp/obj/m48_link_sw

mob/Mapper/verb/Link_Mechanisms()
	set category = "Mapper"
	var/datum/build_session/S = usr.client?.bsession
	if(!S?.active)
		usr << "Turn on Build Mode first (ToggleBuildMode), then run this again."
		return
	S.CancelPending()
	S.m48_link_on = 1
	S.m48_link_sw = null
	usr << "LINK: click a switch, then click each door, gate or drawbridge to link or unlink it. Right-click ends."

/datum/build_session/CancelPending()
	if(m48_link_on)
		m48_link_on = 0
		m48_link_sw = null
	..()

/datum/build_session/HandleDown(object, location, control, params)
	if(m48_link_on && !istype(object, /atom/movable/shud))
		Map48LinkDown(object, location, params)
		return
	..()

/datum/build_session/proc/Map48LinkPick(object, turf/T)
	if(istype(object, /obj/MapProp/Map48Mech/Switch) || Map48MechLinkable(object))
		return object
	if(!T)
		return null
	for(var/obj/O in T)
		if(istype(O, /obj/MapProp/Map48Mech/Switch) || Map48MechLinkable(O))
			return O
	return null

/datum/build_session/proc/Map48LinkShow()
	var/list/L = list()
	if(m48_link_sw && isturf(m48_link_sw.loc))
		L += m48_link_sw.loc
		for(var/obj/T in Map48MechTargets(m48_link_sw))
			L += T.loc
	if(L.len)
		ShowHighlightSet(L)
	else
		ClearPreviews()

/datum/build_session/proc/Map48LinkDown(object, location, params)
	var/list/plist = params2list(params)
	if(plist["right"] == "1")
		m48_link_on = 0
		m48_link_sw = null
		ClearPreviews()
		UpdateGhost()
		C.mob << "Link tool closed."
		return
	var/turf/T = ResolveTurf(object, location)
	var/obj/O = Map48LinkPick(object, T)
	if(!O)
		C.mob << "LINK: nothing to link there. Click a switch, a door, a gate or a drawbridge."
		return
	if(istype(O, /obj/MapProp/Map48Mech/Switch))
		m48_link_sw = O
		Map48LinkShow()
		var/n = length(Map48MechTargets(O))
		C.mob << "LINK: [Map48MechWhere(O)] picked, [n] linked. Click targets to link or unlink them."
		return
	if(!m48_link_sw || !isturf(m48_link_sw.loc))
		C.mob << "LINK: click a switch first."
		return
	if(busy)
		C.mob << "Build engine is busy; try again in a moment."
		return
	Map48LinkToggle(m48_link_sw, O)
	Map48LinkShow()

/datum/build_session/proc/Map48LinkToggle(obj/S, obj/T)
	var/datum/build_action/A = new
	A.count = 1
	var/obj/Map48Link/K = Map48LinkToken(S, T)
	if(K)
		A.name = "unlink"
		A.deletedObjs += list(BuildLimboRec(K))
		worldObjectList -= K
		C.mob << "LINK: [Map48MechWhere(T)] unlinked from [S.name]."
	else
		A.name = "link"
		K = new /obj/Map48Link(S.loc)
		K.icon_state = "[Map48MechUid(S)]>[Map48MechUid(T)]"
		K.name = "link to [Map48MechWhere(T)]"
		K.Builder = C.ckey
		K.Savable = 1
		worldObjectList += K
		map48_link_tokens += K
		A.createdObjs += list(list("obj" = K, "x" = K.x, "y" = K.y, "z" = K.z))
		C.mob << "LINK: [Map48MechWhere(T)] linked to [S.name]."
	BuildPushAction(src, A)
	Log("Mapper", "[C.mob] ([C.ckey]) [A.name]ed [Map48MechWhere(T)] and [Map48MechWhere(S)].", 1)

/datum/build_session/InspectTile()
	..()
	var/turf/T = mouseTurf
	if(!T)
		return
	var/list/out = list()
	for(var/obj/O in T)
		if(istype(O, /obj/MapProp/Map48Mech/Switch))
			var/obj/MapProp/Map48Mech/Switch/S = O
			var/list/names = list()
			for(var/obj/X in Map48MechTargets(S))
				names += Map48MechWhere(X)
			out += "  switch [S.name]: [S.m48_on ? "on" : "off"], works [names.len ? jointext(names, ", ") : "nothing"]"
		else if(Map48MechLinkable(O))
			var/list/names2 = list()
			for(var/obj/X2 in Map48MechSwitches(O))
				names2 += Map48MechWhere(X2)
			out += "  [O.name]: [Map48MechIsOpen(O) ? "open" : "closed"], worked by [names2.len ? jointext(names2, ", ") : "hand"]"
		else if(istype(O, /obj/MapProp/Map48Mech/Chest))
			out += "  [O.name]: [Map48ChestCount(O)] item\s"
	if(out.len)
		C.mob << "<b>MECHANISMS</b>\n[jointext(out, "\n")]"
