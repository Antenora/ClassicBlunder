#if fexists("../../Icons/Private/Map48/winlu_fantasy_exterior/default/A1.dmi") || fexists("Icons/Private/Map48/winlu_fantasy_exterior/default/A1.dmi")
#define MAP48_KEPT_WATER_ICON 'Icons/Private/Map48/winlu_fantasy_exterior/default/A1.dmi'
#endif
#if fexists("../../Icons/Private/Map48/winlu_fantasy_exterior/default/A2.dmi") || fexists("Icons/Private/Map48/winlu_fantasy_exterior/default/A2.dmi")
#define MAP48_KEPT_GROUND_ICON 'Icons/Private/Map48/winlu_fantasy_exterior/default/A2.dmi'
#endif

#ifdef MAP48_KEPT_WATER_ICON
/turf/Waters
	icon = MAP48_KEPT_WATER_ICON
	icon_state = "k0_0"
	m48_kind = "winlu_fantasy_exterior/default/A1_k0"
	m48_stem = "k0_"
	m48_class = MAP48_FLOOR

/turf/Waters/Water7
	icon_state = "k14_0"
	m48_kind = "winlu_fantasy_exterior/default/A1_k14"
	m48_stem = "k14_"

/turf/Waters/Water7/New()
	..()
	if(type == /turf/Waters/Water7)
		Map48RefreshAround(list(src))

/turf/Waters/Water7/LavaTile
	icon = MAP48_KEPT_WATER_ICON
	icon_state = "k14_0"

/turf/Waters/WaterD
	icon_state = "k12_0"
	m48_kind = "winlu_fantasy_exterior/default/A1_k12"
	m48_stem = "k12_"

/turf/Special/Ichor_Water
	icon = MAP48_KEPT_WATER_ICON
	icon_state = "k12_0"
	m48_kind = "winlu_fantasy_exterior/default/A1_k12"
	m48_stem = "k12_"
	m48_class = MAP48_FLOOR
#endif

#ifdef MAP48_KEPT_GROUND_ICON
/turf/Dirt1
	icon = MAP48_KEPT_GROUND_ICON
	icon_state = "k8_0"
	m48_kind = "winlu_fantasy_exterior/default/A2_k8"
	m48_stem = "k8_"
	m48_class = MAP48_FLOOR

/turf/Dirt1/New()
	..()
	Map48RefreshAround(list(src))

/turf/OugiStage/Ground/New()
	..()
	Map48RefreshAround(list(src))

/turf/OugiStage/Ground/Grass
	icon = MAP48_KEPT_GROUND_ICON
	icon_state = "k0_0"
	m48_kind = "winlu_fantasy_exterior/default/A2_k0"
	m48_stem = "k0_"
	m48_class = MAP48_FLOOR

/turf/OugiStage/Ground/Dirt
	icon = MAP48_KEPT_GROUND_ICON
	icon_state = "k8_0"
	m48_kind = "winlu_fantasy_exterior/default/A2_k8"
	m48_stem = "k8_"
	m48_class = MAP48_FLOOR
#endif
