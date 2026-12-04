#if fexists("../../Icons/Private/Map48Stamp/prefabs.dmi") || fexists("Icons/Private/Map48Stamp/prefabs.dmi")
#define MAP48_PREFAB_THUMBS_WINLU_FANTASY_EXTERIOR 'Icons/Private/Map48Stamp/prefabs.dmi'
#else
#define MAP48_PREFAB_THUMBS_WINLU_FANTASY_EXTERIOR 'Icons/CharacterRig/blank.dmi'
#endif

/datum/map48_prefab_pack/winlu_fantasy_exterior
	id = "winlu_fantasy_exterior"
	thumbs = MAP48_PREFAB_THUMBS_WINLU_FANTASY_EXTERIOR

/datum/map48_prefab_pack/winlu_fantasy_exterior/Defs()
	return list(
		"tree_big_autumn|Big Autumn Tree|put chr_Big_Trees_NoShadow_c0#9 2 4",
		"tree_oak|Tall Oak|put D_NoShadow_p0 0 4",
		"tree_pine_tall|Tall Pine|put D_NoShadow_p57 0 5",
		"tree_pine_short|Short Pine|put D_NoShadow_p76 0 3",
		"tree_wide_oak|Wide Oak|put D_NoShadow_p9 0 5"
	)
