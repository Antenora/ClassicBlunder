var/global/list/map48_deck_turfs = list()
var/global/map48_deck_state = -1

/proc/Map48DrawbridgeSpec(id, col)
	switch(id)
		if("chr_Big_drawbridge_animated_c0")
			return list("deck" = list(70, 2, 101, 143), "hinge" = NORTH, "turn" = 1)
		if("chr_Bigger_drawbridge_animated_c0")
			return list("deck" = list(17, 2, 156, 143), "hinge" = NORTH, "turn" = 1)
		if("chr_Big_drawbridge_c0")
			if(col == 2)
				return list("deck" = list(24, 47, 143, 97), "hinge" = WEST, "turn" = 0)
			return list("deck" = list(25, 47, 143, 97), "hinge" = EAST, "turn" = 0)
	return null

/proc/Map48DeckSpan(a, b)
	var/ts = world.icon_size
	var/half = ts / 2
	var/list/out = list()
	for(var/i = round(a / ts) - 1 to round(b / ts) + 1)
		if(min(b, (i + 1) * ts) - max(a, i * ts) >= half)
			out += i
	return out

/proc/Map48DecksReady()
	if(map48_deck_state == objectLoadState)
		return
	map48_deck_state = objectLoadState
	for(var/obj/MapProp/Map48Mech/Drawbridge/B in worldObjectList)
		B.DeckRegister()

/proc/Map48DeckAt(turf/T)
	Map48DecksReady()
	var/obj/MapProp/Map48Mech/Drawbridge/B = map48_deck_turfs[T]
	if(!B || !isturf(B.loc) || !B.m48_lowered)
		return 0
	return 1

/obj/MapProp/Map48Mech/Drawbridge
	var/m48_lowered = 1
	m48_step_ds = 3
	var/tmp/m48_busy = 0

/obj/MapProp/Map48Mech/Drawbridge/New()
	..()
	if(isturf(loc))
		ApplyState()
		DeckRegister()

/obj/MapProp/Map48Mech/Drawbridge/proc/Spec()
	var/list/p = Map48MechParse("[icon_state]")
	return Map48DrawbridgeSpec(m48_id, p ? p[3] : 0)

/obj/MapProp/Map48Mech/Drawbridge/proc/DeckTiles()
	var/list/out = list()
	var/list/S = Spec()
	if(!S || !isturf(loc))
		return out
	var/list/d = S["deck"]
	var/x0 = pixel_x + d[1]
	var/y0 = pixel_y + d[2]
	for(var/i in Map48DeckSpan(x0, x0 + d[3]))
		for(var/j in Map48DeckSpan(y0, y0 + d[4]))
			var/turf/T = locate(x + i, y + j, z)
			if(T)
				out += T
	return out

/obj/MapProp/Map48Mech/Drawbridge/proc/DeckRegister()
	for(var/turf/T in DeckTiles())
		map48_deck_turfs[T] = src

/obj/MapProp/Map48Mech/Drawbridge/proc/Frames()
	var/list/S = Spec()
	var/list/p = Map48MechParse("[icon_state]")
	var/list/out = list()
	if(!S || !p)
		return out
	if(S["turn"])
		for(var/c = 0 to 2)
			for(var/k = 0 to 3)
				out += Map48MechState(p, (c == 1) ? 3 - k : k, c)
	else
		out += Map48MechState(p, 0, p[3])
		out += Map48MechState(p, 1, p[3])
	return out

/obj/MapProp/Map48Mech/Drawbridge/proc/ApplyState()
	var/ts = world.icon_size
	var/list/S = Spec()
	if(m48_lowered || !S)
		density = 0
		return
	var/list/xs = list()
	var/list/ys = list()
	for(var/turf/T in DeckTiles())
		xs |= T.x - x
		ys |= T.y - y
	if(!xs.len || !ys.len)
		density = 0
		return
	var/x1 = min(xs)
	var/x2 = max(xs)
	var/y1 = min(ys)
	var/y2 = max(ys)
	var/strip = ts / 2
	switch(S["hinge"])
		if(NORTH)
			bound_x = x1 * ts
			bound_width = (x2 - x1 + 1) * ts
			bound_y = (y2 + 1) * ts
			bound_height = strip
		if(EAST)
			bound_x = (x2 + 1) * ts
			bound_width = strip
			bound_y = y1 * ts
			bound_height = (y2 - y1 + 1) * ts
		if(WEST)
			bound_x = x1 * ts - strip
			bound_width = strip
			bound_y = y1 * ts
			bound_height = (y2 - y1 + 1) * ts
	density = 1

/obj/MapProp/Map48Mech/Drawbridge/Click()
	if(!usr || !usr.client || m48_busy || Map48MechLinked(src))
		return
	if(get_dist(usr, src) > 3)
		return
	SetLowered(!m48_lowered)

/obj/MapProp/Map48Mech/Drawbridge/proc/SetLowered(down)
	down = down ? 1 : 0
	if(down == m48_lowered)
		return
	var/list/F = Frames()
	if(down)
		F = Map48MechReversed(F)
	if(F.len > 1)
		F.Cut(1, 2)
		Map48MechPlay(src, F, m48_step_ds)
	m48_busy = 1
	var/t = max(1, F.len) * m48_step_ds
	if(down)
		spawn(t)
			if(src)
				m48_lowered = 1
				ApplyState()
				m48_busy = 0
	else
		m48_lowered = 0
		spawn(t)
			if(src)
				ApplyState()
				m48_busy = 0
