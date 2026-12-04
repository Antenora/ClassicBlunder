turf/var
	m48_id = ""
	m48_kind = ""
	m48_stem = ""
	m48_class = 0
	m48_side = 0
	m48_roof = 0
	m48_mech = ""
	m48_join = ""
	m48_shore_icon = null
	m48_shore_stem = ""
	tmp/m48_edge = 0
	tmp/m48_shore_art = null

obj/var
	m48_id = ""
	m48_kind = ""
	m48_stem = ""
	m48_class = 0
	m48_side = 0
	m48_rim = 0
	m48_mech = ""
	m48_light_mode = ""
	m48_unlit_state = ""
	m48_puddle = 0
	tmp/m48_rimside = 0

/turf/Map48
	Buildable = 0
	PrimaryTurfType = "Floor"
	surface_profile = "floor"

/turf/Map48Default
	m48_id = "A2_k0"
	m48_kind = "winlu_fantasy_exterior/default/A2_k0"
	m48_stem = "k0_"
	m48_class = MAP48_FLOOR
	surface_profile = "floor"

/obj/Map48Flat
	Buildable = 0
	density = 0
	layer = TURF_LAYER + 0.2

/obj/Map48Flat/New()
	..()
	if(m48_side && isturf(loc))
		var/turf/T = loc
		T.m48_edge |= m48_side

/obj/Map48Above
	Buildable = 0
	density = 0
	layer = MOB_LAYER + 0.035
	gfx_structure_role = GFX_STRUCTURE_FOREGROUND

/obj/Map48Above/New()
	..()
	if(m48_side && isturf(loc))
		var/turf/T = loc
		T.m48_edge |= m48_side

/obj/MapProp/Map48
	Buildable = 0

/obj/MapProp/Map48/New()
	if(m48_class && density)
		Map48ApplyAutoBounds(src, 0)
	..()
	if(m48_side && isturf(loc))
		var/turf/T = loc
		T.m48_edge |= m48_side
