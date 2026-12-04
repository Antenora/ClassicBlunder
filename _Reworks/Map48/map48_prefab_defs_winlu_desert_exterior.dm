#if fexists("../../Icons/Private/Map48Stamp/prefabs_winlu_desert_exterior.dmi") || fexists("Icons/Private/Map48Stamp/prefabs_winlu_desert_exterior.dmi")
#define MAP48_PREFAB_THUMBS_WINLU_DESERT_EXTERIOR 'Icons/Private/Map48Stamp/prefabs_winlu_desert_exterior.dmi'
#else
#define MAP48_PREFAB_THUMBS_WINLU_DESERT_EXTERIOR 'Icons/CharacterRig/blank.dmi'
#endif

/datum/map48_prefab_pack/winlu_desert_exterior
	id = "winlu_desert_exterior"
	thumbs = MAP48_PREFAB_THUMBS_WINLU_DESERT_EXTERIOR

/datum/map48_prefab_pack/winlu_desert_exterior/Defs()
	return list(
		"desert_tree_curved_palm|Curved Date Palm|put E_p7 0 5",
		"desert_tree_tall_palm|Tall Date Palm|put E_p18 0 5",
		"desert_tree_twin_palm|Twin Date Palm|put chr_Big_Trees_desert_c0#5 2 5",
		"desert_tree_triple_palm|Triple Date Palms|put chr_Big_Trees_desert_c0#6 2 5",
		"desert_tree_tall_acacia|Tall Desert Acacia|put E_p47 0 3"
	)
