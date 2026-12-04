#define MAP48_OCCLUDER_REACH 4
#define MAP48_CUT_MASK_CAP 512

var/global/list/map48_lit_reveals = list()
var/global/list/map48_cut_masks = list()
var/global/list/map48_cut_pending = list()
var/global/map48_cut_flush_due = 0
var/global/map48_cut_sweep_busy = 0

obj/var/tmp/m48_cut_key

/proc/Map48IconKey(ic)
	return isfile(ic) ? "[ic]" : "\ref[ic]"

/proc/Map48RevealTrack(obj/O, on)
	O.m48_cut_key = null
	if(on && O.attached_emissive)
		map48_lit_reveals |= O
		Map48RevealCut(O)
		return
	map48_lit_reveals -= O

/proc/Map48RevealReattach(obj/O)
	if(O in map48_lit_reveals)
		O.m48_cut_key = null
		Map48RevealCut(O)

/proc/Map48RevealSpan(obj/O)
	var/list/od = _Hd2dLensDims(O.icon)
	var/t = world.icon_size
	var/r = MAP48_OCCLUDER_REACH
	return list(O.x - r, O.y - r, O.x + ceil(od[1] / t), O.y + ceil(od[2] / t))

/proc/Map48RevealOccluders(obj/O)
	var/list/found = list()
	var/t = world.icon_size
	var/list/od = _Hd2dLensDims(O.icon)
	var/ox = (O.x - 1) * t + O.pixel_x + O.pixel_w + O.step_x
	var/oy = (O.y - 1) * t + O.pixel_y + O.pixel_z + O.step_y
	var/list/s = Map48RevealSpan(O)
	var/turf/A = locate(max(1, s[1]), max(1, s[2]), O.z)
	var/turf/B = locate(min(world.maxx, s[3]), min(world.maxy, s[4]), O.z)
	for(var/turf/T in block(A, B))
		for(var/obj/Q in T)
			if(Q == O || Q.plane != O.plane || Q.layer <= O.layer || !Q.icon || Q.invisibility || Q.alpha < 8 || Q.gfx_transient_visual)
				continue
			var/list/qd = _Hd2dLensDims(Q.icon)
			var/dx = (Q.x - 1) * t + Q.pixel_x + Q.pixel_w + Q.step_x - ox
			var/dy = (Q.y - 1) * t + Q.pixel_y + Q.pixel_z + Q.step_y - oy
			if(dx >= od[1] || dy >= od[2] || dx + qd[1] <= 0 || dy + qd[2] <= 0)
				continue
			found["[Map48IconKey(Q.icon)]|[Q.icon_state]|[Q.dir]|[dx]|[dy]"] = list(Q, dx, dy)
	return found

/proc/Map48RevealCut(obj/O)
	var/obj/gfx_emissive/E = O.attached_emissive
	if(!E || !isturf(O.loc))
		return 0
	var/list/found = Map48RevealOccluders(O)
	var/list/parts = list()
	for(var/k in found)
		parts += k
	var/occ = jointext(parts, ";")
	var/key = "\ref[E]|[Map48IconKey(O.icon)]|[O.icon_state]|[occ]"
	if(key == O.m48_cut_key)
		return 0
	O.m48_cut_key = key
	if(!parts.len)
		E.filters = PerditionRevealFilter(O)
		return 1
	var/mk = "[Map48IconKey(O.icon)]|[O.icon_state]|[O.dir]|[occ]"
	var/icon/M = map48_cut_masks[mk]
	if(!M)
		var/datum/perdition_shape/S = PerditionAtlasShape(O.icon, O.icon_state)
		if(S && S.glow_state && !S.glow_filter_icon)
			PerditionRevealFilter(O)
		M = (S && S.glow_filter_icon) ? new /icon(S.glow_filter_icon) : icon(O.icon, O.icon_state, O.dir, 1)
		for(var/k in found)
			var/list/e = found[k]
			var/obj/Q = e[1]
			var/icon/I = icon(Q.icon, Q.icon_state, Q.dir, 1)
			I.MapColors(0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 1, 1, 1, 1)
			M.Blend(I, ICON_MULTIPLY, e[2] + 1, e[3] + 1)
		if(map48_cut_masks.len >= MAP48_CUT_MASK_CAP)
			map48_cut_masks.Cut()
		map48_cut_masks[mk] = M
	E.filters = filter(type = "alpha", icon = M)
	return 1

/proc/Map48RevealNear(atom/A)
	if(!map48_lit_reveals.len)
		return
	var/turf/T = get_turf(A)
	if(!T)
		return
	map48_cut_pending[T] = 1
	if(!map48_cut_flush_due)
		map48_cut_flush_due = 1
		Map48RevealFlush()

/proc/Map48RevealFlush()
	set waitfor = 0
	sleep(2)
	map48_cut_flush_due = 0
	var/list/pend = map48_cut_pending
	map48_cut_pending = list()
	var/list/zs = list()
	for(var/turf/T in pend)
		zs["[T.z]"] = 1
	for(var/obj/O in map48_lit_reveals.Copy())
		if(!O.z || !zs["[O.z]"])
			continue
		var/list/s = Map48RevealSpan(O)
		var/hit = 0
		for(var/turf/T in pend)
			if(T.z == O.z && T.x >= s[1] && T.x <= s[3] && T.y >= s[2] && T.y <= s[4])
				hit = 1
				break
		if(hit)
			Map48RevealCut(O)
		if(world.tick_usage > 70)
			sleep(1)

/proc/Map48RevealSweep()
	set waitfor = 0
	if(map48_cut_sweep_busy)
		return
	map48_cut_sweep_busy = 1
	var/n = 0
	while(null in map48_lit_reveals)
		map48_lit_reveals -= null
	for(var/obj/O in map48_lit_reveals.Copy())
		if(!O.attached_emissive || !isturf(O.loc) || O.m48_lit_now != 1)
			map48_lit_reveals -= O
			O.m48_cut_key = null
			continue
		Map48RevealCut(O)
		n++
		if(n % 16 == 0 || world.tick_usage > 70)
			sleep(1)
	map48_cut_sweep_busy = 0

/obj/MapProp/New()
	. = ..()
	if(map48_lit_reveals.len && isturf(loc))
		Map48RevealNear(src)

/obj/MapProp/Del()
	if(map48_lit_reveals.len && isturf(loc))
		Map48RevealNear(src)
	. = ..()

/obj/Map48Flat/New()
	. = ..()
	if(map48_lit_reveals.len && isturf(loc))
		Map48RevealNear(src)

/obj/Map48Flat/Del()
	if(map48_lit_reveals.len && isturf(loc))
		Map48RevealNear(src)
	. = ..()

/obj/Map48Above/New()
	. = ..()
	if(map48_lit_reveals.len && isturf(loc))
		Map48RevealNear(src)

/obj/Map48Above/Del()
	if(map48_lit_reveals.len && isturf(loc))
		Map48RevealNear(src)
	. = ..()
