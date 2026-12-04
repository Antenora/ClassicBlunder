#if fexists("../../../Icons/Private/EnergyFX/Playback/PBOPuff.dmi") || fexists("Icons/Private/EnergyFX/Playback/PBOPuff.dmi")
#define EFXO_ICON_PUFF 'Icons/Private/EnergyFX/Playback/PBOPuff.dmi'
#else
#define EFXO_ICON_PUFF null
#endif
#if fexists("../../../Icons/Private/EnergyFX/Playback/PBOPuffDB.dmi") || fexists("Icons/Private/EnergyFX/Playback/PBOPuffDB.dmi")
#define EFXO_ICON_PUFF_DB 'Icons/Private/EnergyFX/Playback/PBOPuffDB.dmi'
#else
#define EFXO_ICON_PUFF_DB null
#endif
#if fexists("../../../Icons/Private/EnergyFX/Playback/PBOWSpiritWake.dmi") || fexists("Icons/Private/EnergyFX/Playback/PBOWSpiritWake.dmi")
#define EFXO_ICON_WAKE_SPIRIT 'Icons/Private/EnergyFX/Playback/PBOWSpiritWake.dmi'
#else
#define EFXO_ICON_WAKE_SPIRIT null
#endif
#if fexists("../../../Icons/Private/EnergyFX/Playback/PBOWBigBangWake.dmi") || fexists("Icons/Private/EnergyFX/Playback/PBOWBigBangWake.dmi")
#define EFXO_ICON_WAKE_BIGBANG 'Icons/Private/EnergyFX/Playback/PBOWBigBangWake.dmi'
#else
#define EFXO_ICON_WAKE_BIGBANG null
#endif
#if fexists("../../../Icons/Private/EnergyFX/Playback/PBOWSGMWake.dmi") || fexists("Icons/Private/EnergyFX/Playback/PBOWSGMWake.dmi")
#define EFXO_ICON_WAKE_SGM 'Icons/Private/EnergyFX/Playback/PBOWSGMWake.dmi'
#else
#define EFXO_ICON_WAKE_SGM null
#endif
#if fexists("../../../Icons/Private/EnergyFX/Playback/PBOWOmegaWake.dmi") || fexists("Icons/Private/EnergyFX/Playback/PBOWOmegaWake.dmi")
#define EFXO_ICON_WAKE_OMEGA 'Icons/Private/EnergyFX/Playback/PBOWOmegaWake.dmi'
#else
#define EFXO_ICON_WAKE_OMEGA null
#endif
#if fexists("../../../Icons/Private/EnergyFX/Playback/PBOWTrackWake.dmi") || fexists("Icons/Private/EnergyFX/Playback/PBOWTrackWake.dmi")
#define EFXO_ICON_WAKE_TRACK 'Icons/Private/EnergyFX/Playback/PBOWTrackWake.dmi'
#else
#define EFXO_ICON_WAKE_TRACK null
#endif
#if fexists("../../../Icons/Private/EnergyFX/Playback/PBOWNovaWake.dmi") || fexists("Icons/Private/EnergyFX/Playback/PBOWNovaWake.dmi")
#define EFXO_ICON_WAKE_NOVA 'Icons/Private/EnergyFX/Playback/PBOWNovaWake.dmi'
#else
#define EFXO_ICON_WAKE_NOVA null
#endif
#if fexists("../../../Icons/Private/EnergyFX/Playback/PBOWCatacWake.dmi") || fexists("Icons/Private/EnergyFX/Playback/PBOWCatacWake.dmi")
#define EFXO_ICON_WAKE_CATAC 'Icons/Private/EnergyFX/Playback/PBOWCatacWake.dmi'
#else
#define EFXO_ICON_WAKE_CATAC null
#endif
#if fexists("../../../Icons/Private/EnergyFX/Playback/PBOWJechtWake.dmi") || fexists("Icons/Private/EnergyFX/Playback/PBOWJechtWake.dmi")
#define EFXO_ICON_WAKE_JECHT 'Icons/Private/EnergyFX/Playback/PBOWJechtWake.dmi'
#else
#define EFXO_ICON_WAKE_JECHT null
#endif

var/list/EFXO_PUFF_ART = list("B3Smoke" = EFXO_ICON_PUFF, "B3SmokeDB" = EFXO_ICON_PUFF_DB)

var/list/EFXO_WAKE_ART = list("SpiritWake" = list(EFXO_ICON_WAKE_SPIRIT, 38, 34),
	"BigBangWake" = list(EFXO_ICON_WAKE_BIGBANG, 70, 40),
	"SGMWake" = list(EFXO_ICON_WAKE_SGM, 70, 126),
	"OmegaWake" = list(EFXO_ICON_WAKE_OMEGA, 70, 162),
	"TrackWake" = list(EFXO_ICON_WAKE_TRACK, 38, 36),
	"NovaWake" = list(EFXO_ICON_WAKE_NOVA, 70, 90),
	"CatacWake" = list(EFXO_ICON_WAKE_CATAC, 38, 58),
	"JechtWake" = list(EFXO_ICON_WAKE_JECHT, 70, 22))
