#define CONFIG_OPTIONS_JSON_FOLDER "Saves/options_json/"


client/var/Options/prefs = new()

Options/
    var/seePronouns = 1
    var/usePronouns = 1
    var/useSupporter = 0
    var/useDonator = 1
    var/currentFontFamily = "Gotham Book"
    var/currentFontSize = 8
    var/disableLoginAlert = 0
    var/CombatMessagesInIC = FALSE
    var/autoAttacking = FALSE
    var/oldZanzo = FALSE
    var/soundOn = 1
    var/zoom2x = 0          // off = 1x (default), on = 2x map zoom
    var/graphicsQuality = "High"
    var/reducedMotion = 0
    var/reducedFlashes = 0
    var/foregroundFade = 1
    var/reflections = 1
    var/lightShafts = 1
    var/farFieldBlur = 1
    var/vignette = 1
    var/list/graphicsSettings
    var/cmPanX = 0          // saved menu drag offsets (px) from each panel's default anchor
    var/cmPanY = 0
    var/optPanX = 0
    var/optPanY = 0
    var/invPanX = 0
    var/invPanY = 0
    var/skPanX = 0
    var/skPanY = 0
    var/ppPanX = 0          // right-click player/admin panel
    var/ppPanY = 0
    var/ttPanX = 0          // tech tree
    var/ttPanY = 0
    var/descPanX = 0        // inventory item-description popup
    var/descPanY = 0
    var/aqPanX = 0          // acquire skills menu
    var/aqPanY = 0
    var/lsPanX = 0          // life skills menu
    var/lsPanY = 0
    var/stPanX = 0          // forge/anvil station menu
    var/stPanY = 0
    var/arPanX = 0
    var/arPanY = 0
    var/acPanX = 0
    var/acPanY = 0
    var/npPanX = 0
    var/npPanY = 0
    var/npMsgW = 0
    var/npMsgH = 0
    var/npRecentColors = ""
    var/shPanX = 0
    var/shPanY = 0
    var/shSizes = ""
    var/gdPanX = 0
    var/gdPanY = 0
    var/logPanX = 0
    var/logPanY = 0
    var/ahPanX = 0
    var/ahPanY = 0
    var/oppPanX = 0
    var/oppPanY = 0
    var/arChapter = "Spells"
    var/chatGeom = null
    var/chatLock = 0
    var/chatFold = 0
    var/chatFonts = 1
    var/adminGeom = null
    var/adminLock = 0
    var/adminFold = 0
    var/adminTab = null
    var/adminFavs = null
    var/adminRecent = null
    var/rpGeom = null
    var/rpLock = 0
    var/rpFold = 0
    var/rpMode = "wysiwyg"
    var/rpKeep = 0
    var/rpThird = 0
    var/rpSlot = 0
    var/rpColors = null
    var/rpDrafts = null
    var/rpHistory = null
    var/rpSnippets = null
    var/displayMode = "windowed"
    var/faceGeom = null
    var/logGeom = null
    var/logLock = 0
    var/logFold = 0
    var/list/disableInnovate = list()
    var/list/savableVars = list("oldZanzo","soundOn","zoom2x","graphicsQuality","reducedMotion","reducedFlashes","foregroundFade","reflections","lightShafts","farFieldBlur","vignette","graphicsSettings","cmPanX","cmPanY","optPanX","optPanY","invPanX","invPanY","skPanX","skPanY","ppPanX","ppPanY","ttPanX","ttPanY","descPanX","descPanY","aqPanX","aqPanY","lsPanX","lsPanY","stPanX","stPanY","arPanX","arPanY","acPanX","acPanY","arChapter","seePronouns", "usePronouns", "useSupporter", "useDonator", "disableLoginAlert", "currentFontFamily", "currentFontSize", "ShowOOC", "LOOCinIC", "AllTabOOC", "LOOCinAll", "AdminAlerts", "CombatMessagesInIC", "disableInnovate", "chatGeom", "chatLock", "chatFold", "adminGeom", "adminLock", "adminFold", "adminTab", "adminFavs", "adminRecent", "rpGeom", "rpLock", "rpFold", "rpMode", "rpKeep", "rpThird", "rpSlot", "rpColors", "rpDrafts", "rpHistory", "rpSnippets", "displayMode", "faceGeom", "chatFonts", "logGeom", "logLock", "logFold", "npPanX", "npPanY", "npMsgW", "npMsgH", "npRecentColors", "shPanX", "shPanY", "shSizes", "bpanX", "bpanY", "gdPanX", "gdPanY", "logPanX", "logPanY", "ahPanX", "ahPanY", "oppPanX", "oppPanY")
    proc/savePrefs(ckey)
        . = list()
        for(var/opt in savableVars - autoAttacking)
            .["[opt]"] += vars[opt]
        if(deleteOldPrefs(ckey))
            var/write = file("[CONFIG_OPTIONS_JSON_FOLDER][ckey].json")
            write << json_encode(.)
    proc/loadPrefs(ckey)
        var/thing2Return
        if(fexists("[CONFIG_OPTIONS_JSON_FOLDER][ckey].json"))
            var/read = file("[CONFIG_OPTIONS_JSON_FOLDER][ckey].json")
            if(read)
                thing2Return = json_decode(file2text(read))
                for(var/opt in vars)
                    if(!isnull(thing2Return[opt]))
                        vars[opt] = thing2Return[opt]
    proc/deleteOldPrefs(ckey)
        . = 1
        if(fexists("[CONFIG_OPTIONS_JSON_FOLDER][ckey].json"))
            if(!fdel("[CONFIG_OPTIONS_JSON_FOLDER][ckey].json"))
                world.log << "Failed to delete old preferences for [ckey]."
                return 0






/client/proc/togglePref(pref)
    if (pref == "seePronouns")
        prefs.seePronouns = !prefs.seePronouns
    else
        setPref(pref, !getPref(pref))

/client/proc/setPref(pref, value)
    if(!prefs || !("[pref]" in prefs.vars))
        return
    prefs.vars["[pref]"] = value
    prefs.savePrefs(mob.ckey)

/client/proc/getPref(pref)
    if(!prefs || !("[pref]" in prefs.vars))
        return null
    return prefs.vars["[pref]"]

/client/proc/ApplyAudioPref()
    winset(src, null, list("command" = ".configure sound [prefs.soundOn ? "on" : "off"]"))

/mob/verb/Gamepad_Mapping()
    set category = "Utility"
    set hidden = 1
    set name = "Gamepad Mapping"
    winset(src, null, list("command" = ".gamepad-mapping"))

// this fires the same client command that control freak got rid of
/mob/verb/Reconnect()
    set category = "Utility"
    set hidden = 1
    set name = "Reconnect"
    winset(src, null, list("command" = ".reconnect"))


