#if fexists("../../Icons/Private/Map48/winlu_fantasy_exterior/default/A2.dmi") || fexists("Icons/Private/Map48/winlu_fantasy_exterior/default/A2.dmi")
#define MAP48_DEFAULT_GROUND_ICON 'Icons/Private/Map48/winlu_fantasy_exterior/default/A2.dmi'
#else
#define MAP48_DEFAULT_GROUND_ICON 'Icons/CharacterRig/blank.dmi'
#endif

/turf/Map48Default
	name = "Grass"
	icon = MAP48_DEFAULT_GROUND_ICON
	icon_state = "k0_0"
	PrimaryTurfType = "Floor"
	SecondaryTurfType = "Grass"
	Buildable = 0
