#if fexists("../../../Icons/Private/Backdrops/space_blue.dmi") || fexists("Icons/Private/Backdrops/space_blue.dmi")
#define OUGI_BD_SPACE_BLUE_ART 'Icons/Private/Backdrops/space_blue.dmi'
#else
#define OUGI_BD_SPACE_BLUE_ART OUGI_ART_FALLBACK
#endif

#if fexists("../../../Icons/Private/Backdrops/space_red.dmi") || fexists("Icons/Private/Backdrops/space_red.dmi")
#define OUGI_BD_SPACE_RED_ART 'Icons/Private/Backdrops/space_red.dmi'
#else
#define OUGI_BD_SPACE_RED_ART OUGI_ART_FALLBACK
#endif

#if fexists("../../../Icons/Private/Backdrops/space_dark.dmi") || fexists("Icons/Private/Backdrops/space_dark.dmi")
#define OUGI_BD_SPACE_DARK_ART 'Icons/Private/Backdrops/space_dark.dmi'
#else
#define OUGI_BD_SPACE_DARK_ART OUGI_ART_FALLBACK
#endif

#if fexists("../../../Icons/Private/Backdrops/space_green.dmi") || fexists("Icons/Private/Backdrops/space_green.dmi")
#define OUGI_BD_SPACE_GREEN_ART 'Icons/Private/Backdrops/space_green.dmi'
#else
#define OUGI_BD_SPACE_GREEN_ART OUGI_ART_FALLBACK
#endif

#if fexists("../../../Icons/Private/Backdrops/space_orange.dmi") || fexists("Icons/Private/Backdrops/space_orange.dmi")
#define OUGI_BD_SPACE_ORANGE_ART 'Icons/Private/Backdrops/space_orange.dmi'
#else
#define OUGI_BD_SPACE_ORANGE_ART OUGI_ART_FALLBACK
#endif

/datum/ougi_backdrop/space_blue
	id = "space_blue"
	icon = OUGI_BD_SPACE_BLUE_ART
	layer_w = 272
	layer_h = 160
	scale = 4
	overlap = 320
	layers = list(list("back", 0.04, 0), list("stars", 0.06, 0))

/datum/ougi_backdrop/space_red
	id = "space_red"
	icon = OUGI_BD_SPACE_RED_ART
	layer_w = 272
	layer_h = 160
	scale = 4
	overlap = 320
	layers = list(list("back", 0.04, 8), list("stars", 0.08, 18))

/datum/ougi_backdrop/space_dark
	id = "space_dark"
	icon = OUGI_BD_SPACE_DARK_ART
	layer_w = 272
	layer_h = 160
	scale = 4
	overlap = 320
	layers = list(list("back", 0.04, 6), list("stars", 0.09, 26))

/datum/ougi_backdrop/space_green
	id = "space_green"
	icon = OUGI_BD_SPACE_GREEN_ART
	layer_w = 272
	layer_h = 160
	scale = 4
	overlap = 320
	layers = list(list("back", 0.04, 8), list("stars", 0.08, 20))

/datum/ougi_backdrop/space_orange
	id = "space_orange"
	icon = OUGI_BD_SPACE_ORANGE_ART
	layer_w = 272
	layer_h = 160
	scale = 4
	overlap = 320
	layers = list(list("back", 0.04, 10), list("stars", 0.09, 24))
