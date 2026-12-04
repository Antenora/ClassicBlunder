/datum/gameui_state/proc/OptBuildRows(page)
	if(page == "keybinds")
		return OptKeyRows()
	var/list/out = list()
	for(var/list/e in ((page == "graphics") ? GfxSettingsPage() : opt_doc["pages"][page]))
		var/list/r = e.Copy()
		if(page == "display" && OptSectionOf(out) == "Screen")
			r["screen"] = 1
		out += list(r)
	opt_misc_cache = null
	for(var/list/r in out)
		OptReadRow(r)
	return out

/datum/gameui_state/proc/OptSectionOf(list/rows)
	for(var/i = rows.len to 1 step -1)
		var/list/e = rows[i]
		if(e["sec"])
			return e["sec"]
	return ""

/datum/gameui_state/var/list/opt_misc_cache

/datum/gameui_state/proc/OptReadRows()
	opt_misc_cache = null
	for(var/list/r in opt_rows)
		if(!r["sec"])
			OptReadRow(r)

/datum/gameui_state/proc/OptSw(list/r, on)
	r["on"] = on ? 1 : 0
	r["val"] = on ? "On" : "Off"

/datum/gameui_state/proc/OptCh(list/r, v)
	var/list/o = r["options"]
	var/i = o.Find(v)
	if(!i)
		i = 1
	r["sel"] = i
	r["val"] = o[i]

/datum/gameui_state/proc/OptSl(list/r, n)
	n = clamp(n, r["lo"], r["hi"])
	r["num"] = n
	r["val"] = Commas(n)
	r["unit_title"] = GameUIOptTitle(r["unit"])
	var/frac = (r["hi"] > r["lo"]) ? (n - r["lo"]) / (r["hi"] - r["lo"]) : 0
	r["fill_n"] = GameUIRoundHalfEven(frac * (opt_g["FILL_STEPS"] - 1))

/proc/GameUIOptTitle(t)
	var/list/minor = list("a", "an", "and", "as", "at", "by", "for", "in", "of", "on", "or", "per", "the", "to")
	var/list/out = list()
	var/first = 1
	for(var/w in splittext("[t]", " "))
		if(!first && (lowertext(w) in minor))
			out += lowertext(w)
		else
			out += uppertext(copytext(w, 1, 2)) + copytext(w, 2)
		first = 0
	return jointext(out, " ")

/proc/GameUIOptTimeParts(sec)
	sec = round(sec + 0.5)
	var/h = round(sec / 3600)
	var/rest = sec - h * 3600
	var/m = round(rest / 60)
	var/s = rest - m * 60
	var/list/out = list()
	if(h)
		out += list(list("[h]", "h"))
	if(m)
		out += list(list("[m]", "min"))
	if(s)
		out += list(list("[s]", "s"))
	if(!out.len)
		out += list(list("0", "s"))
	return out

/proc/GameUIOptTimeWords(sec)
	var/list/w = list()
	for(var/list/p in GameUIOptTimeParts(sec))
		w += "[p[1]] [p[2]]"
	return jointext(w, " ")

/datum/gameui_state/proc/OptTime(list/r, n)
	n = clamp(n, r["lo"], r["hi"])
	r["num"] = n
	var/per = world.tick_lag
	r["time_parts"] = GameUIOptTimeParts(n * per)
	r["val"] = GameUIOptTimeWords(n * per)
	r["lo_text"] = GameUIOptTimeWords(r["lo"] * per)
	r["hi_text"] = GameUIOptTimeWords(r["hi"] * per)
	r["default"] = GameUIOptTimeWords(24000 * per)

/datum/gameui_state/proc/OptReadColor(name)
	var/mob/M = C.mob
	if(!M)
		return "#ffffff"
	switch(name)
		if("Text Color: IC")
			return M.Text_Color
		if("Text Color: Emote")
			return M.Emote_Color
		if("Text Color: OOC")
			return M.OOC_Color
	return "#ffffff"

/datum/gameui_state/proc/OptMiscKey(name)
	var/mob/M = C.mob
	if(!M)
		return null
	if(!opt_misc_cache)
		opt_misc_cache = C.MiscVerbs()
	var/list/misc = opt_misc_cache
	if(!misc[name])
		return null
	var/k = (M.shortcuts && M.shortcuts.keybinds) ? M.shortcuts.keybinds["misc:[name]"] : null
	return k ? GameUIOptShowKey(k) : "Unbound"

/datum/gameui_state/proc/OptReadRow(list/r)
	var/mob/M = C.mob
	if(!M || r["sec"])
		return
	if(r["kind"] == "key")
		OptReadKeyRow(r)
		return
	if(r["gfx"])
		var/gl = GfxSettingLabel(C, r["gfx"])
		if(r["kind"] == "switch")
			OptSw(r, gl == "On")
		else
			OptCh(r, gl)
		return
	switch(r["name"])
		if("Audio")
			OptSw(r, C.getPref("soundOn"))
		if("Ping Sound")
			OptSw(r, M.PingSound)
		if("Ping Volume")
			OptSl(r, M.PingVolume)
		if("Cooldown Announcement")
			OptSw(r, M.cooldownAnnounce)
		if("Force Heavy Strike")
			OptSw(r, M.ForceHeavyStrike)
		if("AFK Time Limit")
			OptTime(r, M.AFKTimeLimit)
		if("AFK Icon")
			r["custom"] = (M.AFKIcon && M.AFKIcon != 'afk.dmi') ? 1 : 0
			r["val"] = r["custom"] ? "Custom" : "Default"
		if("Modular Animation")
			OptCh(r, (M.CharacterRigMode == "Frisky male") ? "Frisky Male" : "[M.CharacterRigMode]")
		if("Display Mode")
			var/dm = C.getPref("displayMode")
			OptCh(r, (dm == "fullscreen") ? "Full Screen" : ((dm == "borderless") ? "Borderless" : "Windowed"))
		if("Zoom 2x")
			OptSw(r, C.getPref("zoom2x"))
		if("Max View")
			r["custom"] = M.ScreenSize ? 1 : 0
			r["val"] = M.ScreenSize ? "[M.ScreenSize] Tiles" : "Fill Window"
		if("FPS")
			OptSl(r, M.EffectiveClientFPS())
			r["default"] = "[CLIENT_FPS_DEFAULT]"
		if("OOC")
			OptSw(r, C.getPref("ShowOOC"))
		if("All Tab OOC")
			OptSw(r, C.getPref("AllTabOOC"))
		if("IC Tab LOOC")
			OptSw(r, C.getPref("LOOCinIC"))
		if("All Tab LOOC")
			OptSw(r, C.getPref("LOOCinAll"))
		if("Post Fonts")
			OptSw(r, C.getPref("chatFonts"))
		if("Text Color: IC", "Text Color: Emote", "Text Color: OOC")
			var/h = lowertext("[OptReadColor(r["name"])]")
			r["hex"] = h
			r["val"] = uppertext(h)
			r["default"] = uppertext(r["default"])
		if("Chat Overlay")
			OptSw(r, C.chatpanel_open)
		if("Admin Panel")
			r["state"] = C.AdminPageAllowed() ? null : "locked"
	if(r["kind"] == "action")
		r["misc_key"] = OptMiscKey(r["name"])

/datum/gameui_state/proc/OptRow(name)
	for(var/list/r in opt_rows)
		if(r["name"] == name)
			return r
	return null

/datum/gameui_state/proc/OptAfterChange(list/r, kick = 0)
	OptReadRow(r)
	OptRefresh(0)
	if(kick)
		var/atom/movable/gameui_piece/P = OptSlotOf(opt_sel)
		if(P && P.opt_kids)
			var/atom/movable/gameui_piece/A = P.opt_kids[(kick < 0) ? "arrL" : "arrR"]
			if(A)
				var/d = Scaled(5) * kick
				animate(A, transform = matrix().Translate(d, 0), time = 0.6, easing = CUBIC_EASING | EASE_OUT)
				animate(transform = matrix(), time = 1.2, easing = BACK_EASING | EASE_OUT)
			var/atom/movable/gameui_piece/V = P.opt_kids["val"]
			if(V && r["kind"] != "slider")
				animate(V)
				V.transform = matrix().Translate(Scaled(20) * kick, 0)
				V.alpha = 0
				animate(V, transform = matrix(), alpha = 255, time = 1.2, easing = CUBIC_EASING | EASE_OUT)
			var/atom/movable/gameui_piece/D = FirstOf("det:body")
			if(D && D.opt_kids && D.opt_kids["chk"])
				var/atom/movable/gameui_piece/Ck = D.opt_kids["chk"]
				Ck.transform = matrix(0.92, 0, 0, 0, 0.92, 0)
				animate(Ck, transform = matrix(1.06, 0, 0, 0, 1.06, 0), time = 0.55, easing = CUBIC_EASING | EASE_OUT)
				animate(transform = matrix(), time = 0.45, easing = CUBIC_EASING | EASE_OUT)

/datum/gameui_state/proc/OptDenySel(part = null)
	var/atom/movable/gameui_piece/P = OptSlotOf(opt_sel)
	if(part && P && P.opt_kids && P.opt_kids[part])
		OptDeny(P.opt_kids[part])
	else
		OptDeny(P)

/datum/gameui_state/proc/OptAdjust(d)
	var/list/r = OptSelRow()
	if(!r || r["state"] == "locked")
		return
	var/mob/M = C.mob
	if(!M)
		return
	switch(r["kind"])
		if("switch")
			OptSetSwitch(r, !r["on"])
		if("choice")
			var/list/o = r["options"]
			var/i = GameUIMod(r["sel"] - 1 + d, o.len) + 1
			OptSetChoice(r, o[i])
		if("slider")
			var/step = r["step"] ? r["step"] : 1
			var/n = r["num"] + d * step
			if(r["time"])
				n = r["num"] + d * step
			if((d < 0 && r["num"] <= r["lo"]) || (d > 0 && r["num"] >= r["hi"]))
				OptDenySel((d < 0) ? "arrL" : "arrR")
				return
			OptSetNumber(r, clamp(n, r["lo"], r["hi"]))
		if("number")
			OptStepView(r, d)
		else
			return
	OptAfterChange(r, d)

/datum/gameui_state/proc/OptSetSwitch(list/r, on)
	var/mob/M = C.mob
	on = on ? 1 : 0
	if(r["gfx"])
		GfxSettingPick(C, r["gfx"], on ? "On" : "Off")
		return
	switch(r["name"])
		if("Audio")
			C.setPref("soundOn", on)
			C.ApplyAudioPref()
		if("Ping Sound")
			M.PingSound = on
		if("Cooldown Announcement")
			M.cooldownAnnounce = on
		if("Force Heavy Strike")
			M.ForceHeavyStrike = on
		if("Zoom 2x")
			C.setPref("zoom2x", on)
			spawn(0)
				C.ApplyZoomPref()
		if("OOC")
			C.setPref("ShowOOC", on)
		if("All Tab OOC")
			C.setPref("AllTabOOC", on)
		if("IC Tab LOOC")
			C.setPref("LOOCinIC", on)
		if("All Tab LOOC")
			C.setPref("LOOCinAll", on)
		if("Post Fonts")
			C.setPref("chatFonts", on)
			C.ChatPanelFontsPush()
		if("Chat Overlay")
			if(on)
				C.ChatPanelShow()
				if(web_hidden)
					winset(C, CHATPANEL_CTL, "is-visible=false")
			else
				C.ChatPanelHide()

/datum/gameui_state/proc/OptSetChoice(list/r, v)
	if(r["gfx"])
		GfxSettingPick(C, r["gfx"], v)
		return
	var/mob/M = C.mob
	switch(r["name"])
		if("Modular Animation")
			M.CharacterRigMode = (v == "Frisky Male") ? "Frisky male" : v
			M.CharacterRigInvalidate()
		if("Display Mode")
			var/m = (v == "Full Screen") ? "fullscreen" : ((v == "Borderless") ? "borderless" : "windowed")
			spawn(0)
				C.SetDisplayMode(m)

/datum/gameui_state/proc/OptSetNumber(list/r, n)
	var/mob/M = C.mob
	switch(r["name"])
		if("Ping Volume")
			M.PingVolume = n
		if("AFK Time Limit")
			M.AFKTimeLimit = n
			if(M.AFKTimer > n)
				M.AFKTimer = n
		if("FPS")
			M.SetClientFPS(n)

/datum/gameui_state/proc/OptStepView(list/r, d)
	var/mob/M = C.mob
	var/cur = M.ScreenSize ? text2num(M.ScreenSize) : 0
	if(!cur)
		if(d > 0)
			OptDenySel("arrR")
			return
		var/list/vt = C.PanelViewTiles()
		cur = max(vt[1], vt[2])
	var/n = cur + d
	if(n < DISPLAY_MIN_VIEW)
		OptDenySel("arrL")
		return
	M.ScreenSize = "[n]"
	spawn(0)
		C.FitViewNow()

/datum/gameui_state/proc/OptActivate()
	var/list/r = OptSelRow()
	if(!r)
		return
	if(r["state"] == "locked")
		OptLockedAttempt()
		return
	var/atom/movable/gameui_piece/P = OptSlotOf(opt_sel)
	if(P)
		P.icx = P.fx + P.fw / 2
		P.icy = P.fy + P.fh / 2
		animate(P, transform = matrix().Translate(0, -Scaled(3)), color = list(1.3, 0, 0, 0, 1.3, 0, 0, 0, 1.3), time = 0)
		animate(transform = matrix(), color = null, time = 1.2, easing = BACK_EASING | EASE_OUT)
	switch(r["kind"])
		if("switch")
			OptAdjust(1)
		if("choice")
			OptAdjust(1)
		if("slider")
			OptButton(0)
		if("number")
			OptButton(0)
		if("file", "color", "action")
			OptButton(0)
		if("key")
			OptCaptureStart(1)

/datum/gameui_state/proc/OptLockedAttempt()
	var/atom/movable/gameui_piece/P = OptSlotOf(opt_sel)
	OptDeny(P)
	if(P && P.opt_kids && P.opt_kids["lock"])
		var/atom/movable/gameui_piece/L = P.opt_kids["lock"]
		animate(L, transform = matrix(1.15, 0, 0, 0, 1.15, 0), time = 0.8, easing = BACK_EASING | EASE_OUT)
		animate(transform = matrix(), time = 0.8, easing = CUBIC_EASING | EASE_OUT)
	var/atom/movable/gameui_piece/D = FirstOf("det:body")
	if(D && D.opt_kids && D.opt_kids["lockt"])
		var/atom/movable/gameui_piece/T = D.opt_kids["lockt"]
		animate(T, color = list(1.3, 0, 0, 0, 1.3, 0, 0, 0, 1.3), time = 0)
		animate(color = null, time = 1.2)

/datum/gameui_state/proc/OptKidMouse(atom/movable/gameui_piece/K, act)
	var/e = K.opt_entry
	var/nm = K.opt_name
	if(K.it && K.it["sp"] == "detail")
		if(act == "click" && copytext(nm, 1, 5) == "slot")
			OptCaptureStart(text2num(copytext(nm, 5)))
		return 1
	if(!e)
		return 1
	if(act == "hover" && e != opt_sel)
		OptSelect(e, "hover")
		return 1
	if(act == "click")
		if(e != opt_sel)
			OptSelect(e, "click")
			if(nm != "arrL" && nm != "arrR")
				return 1
		if(nm == "arrL")
			OptAdjust(-1)
		else if(nm == "arrR")
			OptAdjust(1)
		else
			OptActivate()
	return 1

/datum/gameui_state/proc/OptButton(slot)
	var/list/r = OptSelRow()
	if(!r || opt_cap)
		return
	var/list/b = OptButtons(r)
	if(slot + 1 > b.len)
		return
	var/list/bb = b[slot + 1]
	if(bb[2] == "off")
		if(r["state"] == "locked")
			OptLockedAttempt()
		else
			OptDeny(OptBtnPiece(slot))
		return
	var/mob/M = C.mob
	if(!M)
		return
	switch(bb[1])
		if("TurnOn")
			OptSetSwitch(r, 1)
			OptAfterChange(r, 1)
		if("TurnOff")
			OptSetSwitch(r, 0)
			OptAfterChange(r, -1)
		if("Change")
			OptAdjust(1)
		if("UseDefault")
			OptUseDefault(r)
		if("SetValueDots", "SetTimeDots", "SetTilesDots", "ChooseIconDots", "PickColorDots", "WriteDots", "PickDots")
			OptAsk(r, bb[1])
		if("Clear")
			OptKeyClear(r)
		else
			OptRunAction(r)

/datum/gameui_state/proc/OptUseDefault(list/r)
	var/mob/M = C.mob
	switch(r["kind"])
		if("key")
			OptKeyDefault(r)
			return
		if("switch")
			OptSetSwitch(r, r["default"] == "On")
		if("choice")
			OptSetChoice(r, r["default"])
		if("slider")
			if(r["name"] == "FPS")
				M.SetClientFPS(0)
			else if(r["name"] == "AFK Time Limit")
				OptSetNumber(r, 24000)
			else
				OptSetNumber(r, text2num(replacetext("[r["default"]]", ",", "")))
		if("number")
			M.ScreenSize = null
			spawn(0)
				C.FitViewNow()
		if("file")
			M.overlays -= M.AFKIcon
			M.AFKIcon = 'afk.dmi'
		if("color")
			var/h = lowertext(r["default"])
			switch(r["name"])
				if("Text Color: IC")
					M.Text_Color = h
				if("Text Color: Emote")
					M.Emote_Color = h
				if("Text Color: OOC")
					M.OOC_Color = h
	OptAfterChange(r)

/datum/gameui_state/proc/OptAsk(list/r, what)
	var/mob/M = C.mob
	if(opt_prompting)
		return
	spawn(0)
		OptPromptAround()
		switch(what)
			if("SetValueDots")
				var/n = Ask(M, "Enter a value from [Commas(r["lo"])] to [Commas(r["hi"])].", r["name"], r["num"], "num", null, 1)
				if(!isnull(n) && M)
					OptSetNumber(r, clamp(round(n), r["lo"], r["hi"]))
			if("SetTimeDots")
				var/n2 = Ask(M, "Enter a time limit in minutes, from [round(r["lo"] * world.tick_lag / 60, 1)] to [round(r["hi"] * world.tick_lag / 60, 1)].", r["name"], round(r["num"] * world.tick_lag / 60, 1), "num", null, 1)
				if(!isnull(n2) && M)
					OptSetNumber(r, clamp(round(n2 * 60 / world.tick_lag), r["lo"], r["hi"]))
			if("SetTilesDots")
				var/n3 = Ask(M, "Maximum tiles of view (at least [DISPLAY_MIN_VIEW]). Enter 0 to always fill the window.", "Max View", M.UserMaxView(), "num", null, 1)
				if(!isnull(n3) && M)
					M.ScreenSize = (n3 <= 0) ? null : "[max(round(n3), DISPLAY_MIN_VIEW)]"
					C.FitViewNow()
			if("PickColorDots")
				var/c = Ask(M, "Choose a color for [copytext(r["name"], 13)].", r["name"], r["hex"], "color", null, 1)
				if(c && M)
					switch(r["name"])
						if("Text Color: IC")
							M.Text_Color = c
						if("Text Color: Emote")
							M.Emote_Color = c
						if("Text Color: OOC")
							M.OOC_Color = c
			if("ChooseIconDots")
				OptChooseAfkIcon()
			if("WriteDots", "PickDots")
				OptRunVerb(r["name"])
		if(open && screen && screen.id == "options")
			OptAfterChange(r)

/datum/gameui_state/proc/OptChooseAfkIcon()
	var/mob/M = C.mob
	if(!M)
		return
	var/Z = input(M, "Choose an icon for your AFK icon!", "AFK Icon") as icon|null
	if(isnull(Z) || !M)
		return
	if(length(Z) > 50000)
		M << "This file exceeds the limit of 50KB. It cannot be used."
		return
	var/was = (M.AFKIcon in M.overlays)
	if(was)
		M.overlays -= M.AFKIcon
	M.AFKIcon = Z
	if(was)
		M.overlays += M.AFKIcon

/datum/gameui_state/proc/OptRunVerb(name)
	var/mob/M = C.mob
	if(!M)
		return
	M.RunVerb(name)

/datum/gameui_state/proc/OptRunAction(list/r)
	var/mob/M = C.mob
	var/name = r["name"]
	switch(name)
		if("Refund")
			if(GameUIScreen("skills"))
				Go("skills")
			else
				Close()
			return
		if("Graphics Diagnostics")
			OptRunVerb("Graphics Diagnostics")
		if("Reset Chat Position")
			OptRunVerb("Chat Overlay Reset Position")
			if(web_hidden)
				winset(C, CHATPANEL_CTL, "is-visible=false")
		if("Reset Logs Position")
			OptRunVerb("Logs Reset Position")
			if(web_hidden && C.logpage_open)
				winset(C, "mapwindow.logoverlay", "is-visible=false")
		if("Gamepad Mapping")
			winset(C, null, list("command" = ".gamepad-mapping"))
		if("Reset All Keybinds")
			OptAskResetAll()
			return
		if("Admin Panel")
			Close()
			spawn(0)
				if(M)
					OptRunVerb(name)
			return
		if("Reconnect")
			OptRunVerb(name)
			return
		if("Admin Help", "Preview Modular Animation")
			OptAsk(r, "WriteDots")
			return
		else
			OptRunVerb(name)
	OptDoneFlash(r)

/datum/gameui_state/proc/OptDoneFlash(list/r)
	var/atom/movable/gameui_piece/P = OptSlotOf(opt_sel)
	if(P)
		P.icx = P.fx + P.fw / 2
		P.icy = P.fy + P.fh / 2
		Pop(P, list("t" = 1.0, "from" = 0.97, "over" = 1.02, "flash" = 1.3))
