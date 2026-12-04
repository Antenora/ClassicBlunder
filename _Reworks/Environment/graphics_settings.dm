var/global/list/GFX_SETTINGS = list(
	list("sec" = "Overall"),
	list("id" = "graphicsQuality", "name" = "Quality Preset", "kind" = "choice", "default" = "High",
		"options" = list("Low" = "Low", "Medium" = "Medium", "High" = "High", "Ultra" = "Ultra"),
		"desc" = "Higher presets enable more particles, soft shadows, bloom, distortion, and reflections.",
		"apply" = /proc/GfxSettingReapply),
	list("sec" = "Perdition Lighting Engine"),
	list("id" = "shadowLevel", "name" = "Shadows", "kind" = "choice", "default" = "Full",
		"options" = list("Off" = 0, "Contact Only" = 1, "Sun" = 2, "Full" = 3),
		"desc" = "Sun adds sun and moon shadows. Full also adds shadows from lamps and fires. Needs Medium or higher.",
		"var" = "gfx_shadow_level", "apply" = /proc/GfxApplyShadowPass),
	list("id" = "bloom", "name" = "Bloom", "kind" = "choice", "default" = "Standard",
		"options" = list("Off" = 0, "Subtle" = 0.5, "Standard" = 1, "Strong" = 1.6),
		"desc" = "The soft glow around lamps, fires and other bright light. Needs Medium or higher.",
		"var" = "perdition_bloom_scale", "apply" = /proc/GfxSettingBloomApply),
	list("id" = "lightShafts", "name" = "Light Shafts", "kind" = "switch", "default" = "On",
		"desc" = "Sunbeams that slant in through real openings, like gaps in the trees and windows. Needs Medium or higher.",
		"apply" = /proc/GfxSettingReapply),
	list("sec" = "Effects"),
	list("id" = "tiltShift", "name" = "Tilt-Shift", "kind" = "choice", "default" = "Standard",
		"options" = list("Off" = "off", "Subtle" = "subtle", "Standard" = "standard", "Strong" = "strong"),
		"desc" = "Softens the top and bottom of the screen, like a photo of a miniature. Needs High or higher.",
		"var" = "hd2d_tilt_level", "read" = /proc/GfxSettingTiltRead, "write" = /proc/GfxSettingTiltWrite, "apply" = /proc/Hd2dApplyClient),
	list("id" = "vignette", "name" = "Vignette", "kind" = "switch", "default" = "On",
		"desc" = "Darkens the corners of the screen, more at night and in caves. Needs Medium or higher.",
		"apply" = /proc/GfxSettingReapply),
	list("id" = "reflections", "name" = "Reflections", "kind" = "switch", "default" = "On",
		"desc" = "Mirrors scenery and characters in water, with lamplight on the waves. Needs High or higher.",
		"apply" = /proc/GfxSettingReapply),
	list("id" = "horizonVistas", "name" = "Horizon Vistas", "kind" = "switch", "default" = "On",
		"desc" = "Far mountains and sky past the edge of the map, where the land opens up.",
		"var" = "horizon_vista_on", "apply" = /proc/HorizonVistaUpdate),
	list("id" = "foregroundFade", "name" = "Foreground Fading", "kind" = "switch", "default" = "On",
		"desc" = "Fades tall scenery that stands in front of your character. Needs Medium or higher.",
		"apply" = /proc/GfxSettingReapply),
	list("sec" = "Comfort"),
	list("id" = "reducedMotion", "name" = "Reduced Motion", "kind" = "switch", "default" = "Off",
		"desc" = "Stops camera shake and screen ripples, holds the camera Locked, and swaps the sliding wipes of Ougi scenes for plain fades.",
		"apply" = /proc/GfxSettingReapply),
	list("id" = "reducedFlashes", "name" = "Reduced Flashes", "kind" = "switch", "default" = "Off",
		"desc" = "Skips the impact flash frames and the zoom punch on heavy hits.",
		"apply" = /proc/GfxSettingReapply),
	list("id" = "cameraFollow", "name" = "Camera Follow", "kind" = "choice", "default" = "Smooth",
		"options" = list("Locked" = "locked", "Smooth" = "spring", "Look-Ahead" = "lookahead"),
		"desc" = "Smooth trails a step behind you, Look-Ahead leads the way you walk, and Locked stays fixed on you.",
		"var" = "gfx_camera_follow", "apply" = /proc/GfxCameraSync),
	list("sec" = "Tools"),
	list("name" = "Graphics Diagnostics", "kind" = "action", "button" = "Run", "note" = "Prints to chat", "outcome" = "Prints the report in chat", "state" = "idle",
		"desc" = "Prints a graphics report: preset, view, client FPS, lights, weather and more."))

/proc/GfxSettingsPage()
	var/list/out = list()
	for(var/list/e in GFX_SETTINGS)
		if(e["sec"])
			out += list(list("sec" = e["sec"], "raw" = uppertext(e["sec"])))
			continue
		var/list/r = list("name" = e["name"], "kind" = e["kind"], "desc" = e["desc"])
		if(e["kind"] == "action")
			for(var/k in list("button", "note", "outcome", "state"))
				r[k] = e[k]
		else
			r["gfx"] = e["id"]
			r["default"] = e["default"]
			r["note"] = null
			if(e["kind"] == "switch")
				r["icon"] = 0
			else
				var/list/labels = list()
				for(var/k in e["options"])
					labels += k
				r["options"] = labels
		out += list(r)
	return out

/proc/GfxSettingEntry(id)
	for(var/list/e in GFX_SETTINGS)
		if(e["id"] == id)
			return e
	return null

/proc/GfxSettingOptions(list/e)
	return (e["kind"] == "switch") ? list("On" = 1, "Off" = 0) : e["options"]

/proc/GfxSettingStored(client/C, id)
	var/Options/P = C ? C.prefs : null
	if(!istype(P, /Options))
		return null
	if(id in P.vars)
		return P.vars[id]
	var/list/d = P.graphicsSettings
	return islist(d) ? d[id] : null

/proc/GfxSettingStore(client/C, id, v)
	var/Options/P = C.prefs
	if(id in P.vars)
		P.vars[id] = v
		return
	if(!islist(P.graphicsSettings))
		P.graphicsSettings = list()
	P.graphicsSettings[id] = v

/proc/GfxSettingValue(client/C, list/e)
	if(e["read"])
		return call(e["read"])(C)
	var/v = GfxSettingStored(C, e["id"])
	if(isnull(v))
		var/list/o = GfxSettingOptions(e)
		v = o[e["default"]]
	return v

/proc/GfxSettingLabel(client/C, id)
	var/list/e = GfxSettingEntry(id)
	if(!e)
		return null
	var/v = GfxSettingValue(C, e)
	var/list/o = GfxSettingOptions(e)
	for(var/k in o)
		if("[o[k]]" == "[v]")
			return k
	return e["default"]

/proc/GfxSettingPick(client/C, id, label)
	var/list/e = GfxSettingEntry(id)
	if(!C || !e || !istype(C.prefs, /Options))
		return
	var/list/o = GfxSettingOptions(e)
	if(!(label in o))
		return
	var/v = o[label]
	if(e["write"])
		call(e["write"])(C, v)
	else
		GfxSettingStore(C, id, v)
		if(e["var"] && (e["var"] in C.vars))
			C.vars[e["var"]] = v
	if(C.mob)
		C.prefs.savePrefs(C.mob.ckey)
	if(e["apply"])
		call(e["apply"])(C)

/proc/GfxSettingsLoad(client/C)
	if(!C || !istype(C.prefs, /Options))
		return
	for(var/list/e in GFX_SETTINGS)
		var/n = e["var"]
		if(!n || !(n in C.vars))
			continue
		var/v = GfxSettingStored(C, e["id"])
		if(!isnull(v))
			C.vars[n] = v

/proc/GfxSettingReapply(client/C)
	C.ApplyGraphicsPreferences()

/proc/GfxSettingBloomApply(client/C)
	C.perdition_overbright_bloom_key = null
	PerditionOverbrightClient(C)

/proc/GfxSettingTiltRead(client/C)
	if(!C.prefs.farFieldBlur)
		return "off"
	var/v = GfxSettingStored(C, "tiltShift")
	return isnull(v) ? Hd2dTiltLevel(null) : v

/proc/GfxSettingTiltWrite(client/C, v)
	if(v == "off")
		C.prefs.farFieldBlur = 0
		return
	C.prefs.farFieldBlur = 1
	GfxSettingStore(C, "tiltShift", v)
	C.hd2d_tilt_level = v
