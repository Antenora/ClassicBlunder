obj/var
	m48_uid = ""

var/global/list/map48_mech_uids
var/global/list/map48_link_tokens
var/global/map48_mech_scan_state = -1
var/global/map48_mech_uid_n = 0
var/global/list/map48_mech_icon_states = list()

/proc/Map48MechScan()
	if(!map48_mech_uids)
		map48_mech_uids = list()
	if(!map48_link_tokens)
		map48_link_tokens = list()
	map48_mech_scan_state = objectLoadState
	for(var/obj/O in worldObjectList)
		if(istype(O, /obj/Map48Link))
			map48_link_tokens |= O
		else if(length(O.m48_uid))
			map48_mech_uids[O.m48_uid] = O

/proc/Map48MechReady()
	if(!map48_mech_uids || map48_mech_scan_state != objectLoadState)
		Map48MechScan()

/proc/Map48MechUid(obj/O)
	Map48MechReady()
	if(!length(O.m48_uid))
		map48_mech_uid_n++
		O.m48_uid = "[num2text(world.realtime, 12)]-[map48_mech_uid_n]-[rand(1000, 9999)]"
	map48_mech_uids[O.m48_uid] = O
	return O.m48_uid

/proc/Map48MechFind(uid)
	if(!length(uid))
		return null
	Map48MechReady()
	var/obj/O = map48_mech_uids[uid]
	if(!O || !isturf(O.loc))
		return null
	return O

/proc/Map48MechHasState(ic, st)
	if(!ic)
		return 0
	var/k = "[ic]"
	var/list/S = map48_mech_icon_states[k]
	if(!S)
		S = list()
		for(var/s in icon_states(ic))
			S[s] = 1
		map48_mech_icon_states[k] = S
	return S[st] ? 1 : 0

/proc/Map48MechParse(st)
	var/r = findtext(st, "_r")
	if(!r)
		return null
	var/f = findtext(st, "_f", r + 2)
	if(!f)
		return null
	return list(copytext(st, 1, r), text2num(copytext(st, r + 2, f)), text2num(copytext(st, f + 2)))

/proc/Map48MechState(list/p, row, col)
	return "[p[1]]_r[row]_f[col]"

/proc/Map48MechRowStates(atom/A)
	var/list/out = list()
	var/list/p = Map48MechParse("[A.icon_state]")
	if(!p)
		return out
	for(var/r = 0 to 7)
		var/s = Map48MechState(p, r, p[3])
		if(Map48MechHasState(A.icon, s))
			out += s
	return out

/proc/Map48MechReversed(list/L)
	var/list/out = list()
	for(var/i = L.len, i >= 1, i--)
		out += L[i]
	return out

/proc/Map48MechPlay(atom/A, list/states, step)
	if(!A || !states || !states.len)
		return
	animate(A, icon_state = states[1], time = step)
	for(var/i = 2 to states.len)
		animate(icon_state = states[i], time = step)

/proc/Map48MechRun(atom/A, forward, step)
	var/list/R = Map48MechRowStates(A)
	if(R.len < 2)
		return
	if(!forward)
		R = Map48MechReversed(R)
	R.Cut(1, 2)
	Map48MechPlay(A, R, step)

/obj/Map48Link
	name = "link"
	density = 0
	mouse_opacity = 0
	Buildable = 0
	Grabbable = 0
	Destructable = 0
	layer = TURF_LAYER

/obj/Map48Link/proc/Sw()
	var/i = findtext("[icon_state]", ">")
	return i ? copytext("[icon_state]", 1, i) : ""

/obj/Map48Link/proc/Tg()
	var/i = findtext("[icon_state]", ">")
	return i ? copytext("[icon_state]", i + 1) : ""

/proc/Map48LinkTokens(obj/O, as_switch)
	var/list/out = list()
	if(!O || !length(O.m48_uid))
		return out
	Map48MechReady()
	for(var/obj/Map48Link/K in map48_link_tokens)
		if(!isturf(K.loc))
			continue
		if((as_switch ? K.Sw() : K.Tg()) == O.m48_uid)
			out += K
	return out

/proc/Map48LinkToken(obj/S, obj/T)
	if(!S || !T || !length(S.m48_uid) || !length(T.m48_uid))
		return null
	for(var/obj/Map48Link/K in Map48LinkTokens(S, 1))
		if(K.Tg() == T.m48_uid)
			return K
	return null

/proc/Map48MechTargets(obj/S)
	var/list/out = list()
	for(var/obj/Map48Link/K in Map48LinkTokens(S, 1))
		var/obj/T = Map48MechFind(K.Tg())
		if(T && !(T in out))
			out += T
	return out

/proc/Map48MechSwitches(obj/T)
	var/list/out = list()
	for(var/obj/Map48Link/K in Map48LinkTokens(T, 0))
		var/obj/S = Map48MechFind(K.Sw())
		if(S && !(S in out))
			out += S
	return out

/proc/Map48MechLinked(obj/T)
	return length(Map48MechSwitches(T)) ? 1 : 0

/proc/Map48MechLinkable(obj/O)
	return istype(O, /obj/Turfs/Door/Map48) || istype(O, /obj/MapProp/Map48Mech/Drawbridge)

/proc/Map48MechIsOpen(obj/O)
	if(istype(O, /obj/Turfs/Door))
		return O.density ? 0 : 1
	if(istype(O, /obj/MapProp/Map48Mech/Drawbridge))
		var/obj/MapProp/Map48Mech/Drawbridge/B = O
		return B.m48_lowered
	return 0

/proc/Map48MechDrive(obj/O, open)
	open = open ? 1 : 0
	if(Map48MechIsOpen(O) == open)
		return
	if(istype(O, /obj/Turfs/Door))
		var/obj/Turfs/Door/D = O
		D.DoorToggle(null, open)
	else if(istype(O, /obj/MapProp/Map48Mech/Drawbridge))
		var/obj/MapProp/Map48Mech/Drawbridge/B = O
		B.SetLowered(open)

/proc/Map48MechWhere(obj/O)
	return "[O.name] ([O.x],[O.y],[O.z])"

/obj/MapProp/Map48Mech
	Buildable = 0
	Grabbable = 0
	Destructable = 0
	var/m48_step_ds = 1

/obj/MapProp/Map48Mech/New()
	..()
	if(m48_side && isturf(loc))
		var/turf/T = loc
		T.m48_edge |= m48_side
