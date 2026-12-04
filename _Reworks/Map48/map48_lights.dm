#if fexists("../../Icons/Private/Map48Lights/map48_flicker.dmi") || fexists("Icons/Private/Map48Lights/map48_flicker.dmi")
#define MAP48_LIGHT_FLICKER_ICON 'Icons/Private/Map48Lights/map48_flicker.dmi'
#else
#define MAP48_LIGHT_FLICKER_ICON 'Icons/CharacterRig/blank.dmi'
#endif

#define MAP48_NIGHT_DARK 0.3
#define MAP48_GLOW_SCALE 0.9

var/global/list/map48_light_areas = list()
var/global/list/map48_light_area_night = list()
var/global/list/map48_light_pending = list()
var/global/list/map48_icon_states = list()
var/global/list/map48_pack_index = list()
var/global/map48_light_clock_busy = 0
var/global/map48_light_recheck_due = 0

obj/var/tmp
	m48_lit_now = -1
	area/m48_light_area

/obj/flamelight/map48
	appearance_flags = KEEP_APART | RESET_COLOR | RESET_ALPHA

/proc/Map48LightAttach(atom/A)
	if(!istype(A, /obj))
		return 0
	var/obj/O = A
	if(!length(O.m48_id))
		return 0
	if(!isturf(O.loc) || O.gfx_transient_visual)
		return 1
	if(O.m48_light_mode == "night" && O.sp_light_type)
		Map48LightTrack(O)
	Map48LightSet(O, Map48LightWanted(O))
	return 1

/proc/Map48LightWanted(obj/O)
	if(!O.sp_light_type || !LightTypes()[O.sp_light_type])
		return 0
	if(O.m48_light_mode == "night")
		return Map48NightAt(O.loc)
	return 1

/proc/Map48NightAt(turf/T)
	if(!isturf(T))
		return 0
	return LightDarkFrac(T) >= MAP48_NIGHT_DARK

/proc/Map48LightSet(obj/O, on)
	if(on)
		if(O.m48_lit_now == 1 && O.attached_light)
			return 0
		Map48LightArt(O, 1)
		var/list/T = LightTypes()[O.sp_light_type]
		var/col = O.sp_light_color ? O.sp_light_color : T["c"]
		var/rad = (O.sp_light_radius != null) ? O.sp_light_radius : T["r"]
		var/ox = (O.sp_light_off_x != null) ? O.sp_light_off_x : 0
		var/oy = (O.sp_light_off_y != null) ? O.sp_light_off_y : 0
		var/ck = O.sp_light_cookie ? O.sp_light_cookie : T["ck"]
		O.m48_lit_now = 1
		LightPropAttach(O, rad, col, T["a"], (O.m48_light_mode == "flicker"), ox, oy, ck, O.dir)
		Map48EmberSeat(O)
		if(T["em"] != 0)
			FxEmissiveAttach(O, EMISSIVE_REVEAL)
		Map48RevealTrack(O, 1)
		return 1
	if(O.m48_lit_now == 0 && !O.attached_light && !O.attached_emissive && !O.emissive_tier)
		return 0
	O.m48_lit_now = 0
	LightPropDetach(O)
	FxEmissiveDetach(O)
	Map48RevealTrack(O, 0)
	O.emissive_tier = 0
	Map48LightArt(O, 0)
	return 1

/proc/Map48LightArt(obj/O, lit)
	if(O.m48_light_mode != "night")
		return
	if(lit)
		O.icon = initial(O.icon)
		O.icon_state = initial(O.icon_state)
		return
	if(!length(O.m48_unlit_state))
		return
	O.icon = Map48StateIcon(O, O.m48_unlit_state)
	O.icon_state = O.m48_unlit_state

/proc/Map48EmberSeat(obj/O)
	var/datum/lightsource/L = O.attached_light
	if(!L || !O.hd2d_embers)
		return
	O.hd2d_embers.pixel_x = L.off_x - O.pixel_x
	O.hd2d_embers.pixel_y = L.off_y - O.pixel_y

/proc/Map48GlowSync(datum/lightsource/L, lightStrength)
	if(!L)
		return 0
	var/obj/O = L.src_obj
	if(!istype(O) || !length(O.m48_id))
		return 0
	if(L.flicker)
		if(lightStrength > 0 && isturf(O.loc))
			Map48GlowShow(O, L, lightStrength)
		else
			KillFlame(L)
	return 1

/proc/Map48GlowShow(obj/O, datum/lightsource/L, lightStrength)
	var/k = min(lightStrength, LightBudgetAlpha(O.loc, L.lcolor, glob.FLICKER_MAX) / max(glob.FLICKER_MAX, 1))
	var/obj/flamelight/G = L.flame
	if(!G)
		G = new /obj/flamelight/map48
		var/fs = "[Map48PackOf(O)].[O.m48_id]-[initial(O.icon_state)]"
		if(Map48IconHas(MAP48_LIGHT_FLICKER_ICON, fs))
			G.icon = MAP48_LIGHT_FLICKER_ICON
			G.icon_state = fs
			G.alpha = glob.FLICKER_MAX
		else
			G.icon = _fx_glow_icon
			G.alpha = round((glob.FLICKER_MIN + glob.FLICKER_MAX) / 2)
		G.transform = matrix() * (MAP48_GLOW_SCALE * world.icon_size / 32)
		G.pixel_x = round(world.icon_size / 2 - 32 + L.off_x - O.pixel_x)
		G.pixel_y = round(world.icon_size / 2 - 32 + L.off_y - O.pixel_y)
		G.active = 1
		L.flame = G
		O.vis_contents += G
	G.color = Map48ColorScale(L.lcolor, k)

/proc/Map48ColorScale(col, k)
	var/list/c = rgb2num(col)
	k = clamp(k, 0, 1)
	return rgb(round(c[1] * k), round(c[2] * k), round(c[3] * k))

/proc/Map48IconHas(ic, state)
	if(!ic)
		return 0
	var/k = "[ic]"
	var/list/S = map48_icon_states[k]
	if(!S)
		S = list()
		for(var/s in icon_states(ic))
			S[s] = 1
		map48_icon_states[k] = S
	return S[state] ? 1 : 0

/proc/Map48PackOf(obj/O)
	var/list/parts = splittext("[O.type]", "/")
	for(var/i = 1, i < parts.len, i++)
		if(parts[i] == "Map48Flat" || parts[i] == "Map48Above" || parts[i] == "Map48")
			return parts[i + 1]
	return null

/proc/Map48IndexEntry(obj/O)
	var/pack = Map48PackOf(O)
	if(!pack)
		return null
	var/list/L = map48_pack_index[pack]
	if(!L)
		var/p = text2path("/proc/Map48Pack_[pack]")
		if(!p)
			return null
		L = call(p)()
		map48_pack_index[pack] = L
	return L[O.m48_id]

/proc/Map48StateIcon(obj/O, state)
	var/ic = initial(O.icon)
	if(Map48IconHas(ic, state))
		return ic
	var/list/e = Map48IndexEntry(O)
	var/list/I = e ? e["icons"] : null
	var/d = I ? I["default"] : null
	return (d && Map48IconHas(d, state)) ? d : ic

/proc/Map48LightTrack(obj/O)
	var/turf/T = O.loc
	var/area/A = T.loc
	if(O.m48_light_area == A)
		return
	if(O.m48_light_area)
		var/list/old = map48_light_areas[O.m48_light_area]
		if(old)
			old -= O
	var/list/B = map48_light_areas[A]
	if(!B)
		B = list()
		map48_light_areas[A] = B
	B += O
	O.m48_light_area = A

/proc/Map48LightsClock()
	set waitfor = 0
	if(map48_light_clock_busy)
		return
	map48_light_clock_busy = 1
	var/settled = _lights_settled
	if(settled)
		_lights_settled = 0
	var/n = 0
	if(map48_light_pending.len)
		var/list/P = map48_light_pending
		map48_light_pending = list()
		for(var/obj/O in P)
			if(!isturf(O.loc))
				map48_light_pending += O
				continue
			Map48LightTrack(O)
			if(Map48LightSet(O, Map48LightWanted(O)))
				n = Map48LightsPace(n)
	for(var/area/A in map48_light_areas.Copy())
		var/list/B = map48_light_areas[A]
		if(!B)
			continue
		var/turf/T = null
		for(var/obj/O in B)
			if(isturf(O.loc) && O.loc.loc == A)
				T = O.loc
				break
		if(!T)
			continue
		var/night = Map48NightAt(T)
		if((A in map48_light_area_night) && map48_light_area_night[A] == night)
			continue
		map48_light_area_night[A] = night
		while(null in B)
			B -= null
		for(var/obj/O in B.Copy())
			if(!isturf(O.loc))
				map48_light_pending |= O
				continue
			var/changed = 0
			if(O.loc.loc != A)
				Map48LightTrack(O)
				changed = Map48LightSet(O, Map48LightWanted(O))
			else
				changed = Map48LightSet(O, night)
			if(changed)
				n = Map48LightsPace(n)
	if(settled)
		_lights_settled = 1
	map48_light_clock_busy = 0
	if(n && glob && glob.LIGHTING)
		LightingApplyAll()
	Map48RevealSweep()

/proc/Map48LightsPace(n)
	n++
	if(n % 8 == 0 || world.tick_usage > 70)
		sleep(1)
	return n

/proc/Map48LightsRecheck()
	set waitfor = 0
	if(map48_light_recheck_due)
		return
	map48_light_recheck_due = 1
	sleep(5)
	map48_light_recheck_due = 0
	var/list/all = list()
	for(var/area/A in map48_light_areas)
		all += map48_light_areas[A]
	for(var/obj/O in all)
		if(isturf(O.loc))
			Map48LightTrack(O)
	map48_light_area_night = list()
	Map48LightsClock()
