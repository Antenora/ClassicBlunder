#if fexists("../../Icons/Private/Map48Stamp/prefabs_winlu_winter_exterior.dmi") || fexists("Icons/Private/Map48Stamp/prefabs_winlu_winter_exterior.dmi")
#define MAP48_PREFAB_THUMBS_WINLU_WINTER_EXTERIOR 'Icons/Private/Map48Stamp/prefabs_winlu_winter_exterior.dmi'
#else
#define MAP48_PREFAB_THUMBS_WINLU_WINTER_EXTERIOR 'Icons/CharacterRig/blank.dmi'
#endif

/datum/map48_prefab_pack/winlu_winter_exterior
	id = "winlu_winter_exterior"
	thumbs = MAP48_PREFAB_THUMBS_WINLU_WINTER_EXTERIOR

/datum/map48_prefab_pack/winlu_winter_exterior/Defs()
	return list(
		"winter_tree_big_leaf|Big Snowy Autumn Tree|put chr_Big_Trees_NoShadow_c0#9 2 4",
		"winter_tree_oak|Tall Snowy Oak|put D_NoShadow_p0 0 4",
		"winter_tree_pine_tall|Tall Snowy Pine|put D_NoShadow_p58 0 5",
		"winter_tree_pine_short|Short Snowy Pine|put D_NoShadow_p76 0 3",
		"winter_tree_bare|Bare Winter Tree|put D_NoShadow_p9 0 4"
	)
