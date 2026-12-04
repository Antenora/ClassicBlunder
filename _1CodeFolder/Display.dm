#define DISPLAY_ZOOM_ON 2
#define DISPLAY_MIN_VIEW 7
#define DISPLAY_BINO_TILE_BUDGET 4800

#define FPS_PLAYER_MIN 10
#define FPS_PLAYER_MAX 240

var/CLIENT_FPS_DEFAULT = 60

mob/proc/EffectiveClientFPS()
	if(ChosenFPS >= FPS_PLAYER_MIN && ChosenFPS <= FPS_PLAYER_MAX) return ChosenFPS
	return CLIENT_FPS_DEFAULT

mob/proc/SetClientFPS(n)
	ChosenFPS = (n > 0) ? clamp(round(n), FPS_PLAYER_MIN, FPS_PLAYER_MAX) : 0
	if(client && world.time >= _fps_hold_until)
		client.fps = EffectiveClientFPS()
	return EffectiveClientFPS()

client
	var/tmp
		hud_ox = 0
		hud_oy = 0
		view_fit_enabled = FALSE
		view_fit_queued = FALSE
		view_fit_watching = FALSE
		view_fit_last_pw = 0
		view_fit_last_ph = 0
		view_fit_last_zoom = 0
		atom/movable/cutscene_hud_hider
		cutscene_active = FALSE
		world_mag = 1
		obj/world_overlay_master/world_overlay_master

client/proc/CurrentZoom()
	return getPref("zoom2x") ? DISPLAY_ZOOM_ON : 1

client/proc/EffectiveZoom(pw = 0)
	if(mob?.Bino)
		var/list/bparts = splittext(winget(src, "mapwindow.map", "size"), "x")
		if(bparts.len >= 2)
			var/bw = text2num(bparts[1])
			var/bh = text2num(bparts[2])
			if(bw && bh)
				var/tiles = (bw / world.icon_size) * (bh / world.icon_size)
				return tiles >= DISPLAY_BINO_TILE_BUDGET * 0.85 ? 1 : 16 / world.icon_size
		return 16 / world.icon_size
	return 1

client/proc/WorldMag()
	if(mob?.Bino) return 1
	return max(CurrentZoom(), GfxCameraFitMag(src))

client/proc/ApplyMapZoom(z)
	view_fit_last_zoom = z
	winset(src, "mapwindow.map", "zoom=[z];zoom-mode=distort;letterbox=true")
	cursor_2x = (WorldMag() >= DISPLAY_ZOOM_ON)
	CursorNeutral(src)

/obj/world_overlay_master
	plane = WORLD_OVERLAY_PLANE
	appearance_flags = PLANE_MASTER | PIXEL_SCALE
	screen_loc = "LEFT,BOTTOM"
	mouse_opacity = 0
	layer = BACKGROUND_LAYER

client/proc/WorldMagMatrix()
	var/matrix/M = matrix()
	if(world_mag != 1) M.Scale(world_mag)
	return M

client/proc/ApplyWorldMag()
	world_mag = view_fit_enabled ? WorldMag() : 1
	var/matrix/M = WorldMagMatrix()
	if(client_plane_master) client_plane_master.transform = M
	if(fx_relay) fx_relay.transform = M
	if(fxnb_relay) fxnb_relay.transform = M
	if(!world_overlay_master)
		world_overlay_master = new
		screen += world_overlay_master
	world_overlay_master.transform = M

client/proc/ApplyOverscan()
	var/list/pp = splittext(winget(src, "mapwindow", "size"), "x")
	if(pp.len < 2) return
	var/pw = text2num(pp[1])
	var/ph = text2num(pp[2])
	if(!pw || !ph) return
	var/z = EffectiveZoom(pw)
	if(z != 1)
		ClearOverscan(pw, ph)
		return
	var/tile = world.icon_size * z
	var/cw = pw - (pw % tile)
	if(cw < pw) cw += tile
	var/ch = ph - (ph % tile)
	if(ch < ph) ch += tile
	var/ox = cw - pw
	var/oy = ch - ph
	var/left = round(ox / 2)
	winset(src, "mapwindow.map", "anchor1=none;anchor2=none;pos=[-left],[-oy];size=[cw]x[ch]")
	hud_ox = round(left / z)
	hud_oy = round(oy / z)

client/proc/ClearOverscan(pw = 0, ph = 0)
	if(!pw || !ph)
		var/list/pp = splittext(winget(src, "mapwindow", "size"), "x")
		if(pp.len >= 2)
			pw = text2num(pp[1])
			ph = text2num(pp[2])
	if(!pw || !ph) return
	winset(src, "mapwindow.map", "anchor1=0,0;anchor2=100,100;pos=0,0;size=[pw]x[ph]")
	hud_ox = 0
	hud_oy = 0

client/proc/PlaceTopButton(atom/movable/b, n)
	if(b) b.screen_loc = "EAST:-[4 + hud_ox],NORTH:-[n + hud_oy]"

client/proc/RepositionTopStrip()

client/proc/RepositionHudStack()
	for(var/id in hud_ids)
		var/obj/bar/B = hud_ids[id]
		if(istype(B))
			B.Place()
			continue
		var/obj/hud/H = hud_ids[id]
		if(istype(H))
			H.Place()
			continue
		var/obj/orohud/O = hud_ids[id]
		if(istype(O))
			O.Place()

mob/proc/UserMaxView()
	if(!ScreenSize) return 0
	var/list/parts = splittext("[ScreenSize]", "x")
	var/n = text2num(parts[1])
	return n ? n : 0

var/list/DISPLAY_MODES = list("windowed", "borderless", "fullscreen")

proc/DisplayModeName(m)
	switch("[m]")
		if("borderless") return "Borderless"
		if("fullscreen") return "Full screen"
	return "Windowed"

client/proc/ApplyDisplayMode(m, refit = TRUE)
	if(!(m in DISPLAY_MODES)) m = "windowed"
	switch(m)
		if("fullscreen")
			winset(src, "mainwindow", "is-fullscreen=true")
		if("borderless")
			winset(src, "mainwindow", "is-fullscreen=false")
			winset(src, "mainwindow", "titlebar=false")
			winset(src, "mainwindow", "is-maximized=true")
		else
			winset(src, "mainwindow", "is-fullscreen=false")
			winset(src, "mainwindow", "titlebar=true")
	if(refit)
		spawn(3)
			FitViewNow()

client/proc/SetDisplayMode(m)
	if(!(m in DISPLAY_MODES)) m = "windowed"
	setPref("displayMode", m)
	ApplyDisplayMode(m)

client/proc/CycleDisplayMode()
	var/i = DISPLAY_MODES.Find(getPref("displayMode"))
	if(!i) i = 1
	SetDisplayMode(DISPLAY_MODES[(i % DISPLAY_MODES.len) + 1])
	return getPref("displayMode")

mob/Players/verb/Display_Mode()
	set name = "Display Mode"
	set category = "Utility"
	var/mode = PromptArgList(usr, args, 1, "Display Mode", list("Windowed", "Borderless", "Full screen"))
	if(isnull(mode)) return
	if(!client) return
	switch(mode)
		if("Borderless") client.SetDisplayMode("borderless")
		if("Full screen") client.SetDisplayMode("fullscreen")
		else client.SetDisplayMode("windowed")

client/proc/SetupGameDisplay()
	if(!mob) return
	ApplyDisplayMode(getPref("displayMode"), FALSE)
	ApplyMapZoom(EffectiveZoom())
	view_fit_enabled = TRUE
	FitViewNow()
	StartViewFitWatchdog()

client/proc/SetupTitleDisplay()
	GfxCameraDestroy(src)
	ApplyDisplayMode(getPref("displayMode"), FALSE)
	ApplyMapZoom(EffectiveZoom())
	view_fit_enabled = TRUE
	FitViewNow()
	StartViewFitWatchdog()

client/proc/ApplyZoomPref()
	if(!mob) return
	ApplyMapZoom(EffectiveZoom())
	FitViewNow()

/atom/movable/cutscene_hud_hider
	plane = HUD_PLANE
	appearance_flags = PLANE_MASTER
	alpha = 0
	screen_loc = "1,1"
	mouse_opacity = 0

client/proc/SetupCutsceneDisplay()
	LoadEnd(src, "cutscene")
	cutscene_active = TRUE
	GfxCameraSync(src)
	HideWebOverlays()
	view_fit_enabled = FALSE
	ApplyWorldMag()
	view_fit_last_zoom = 0
	winset(src, "mapwindow.map", "zoom=0;zoom-mode=distort;letterbox=true")
	view = "[672 / world.icon_size]x[672 / world.icon_size]"
	PositionSkillHUD()
	GameUIHudCutscene(1)
	if(!cutscene_hud_hider)
		cutscene_hud_hider = new /atom/movable/cutscene_hud_hider()
		screen += cutscene_hud_hider
	CutsceneApplyFx()

client/proc/EndCutsceneDisplay()
	ApplyMapZoom(EffectiveZoom())
	view_fit_enabled = TRUE
	if(cutscene_hud_hider)
		screen -= cutscene_hud_hider
		cutscene_hud_hider = null
	GameUIHudCutscene(0)
	cutscene_active = FALSE
	CutsceneApplyFx()
	FitViewNow()
	RestoreWebOverlays()
	GfxCameraSync(src)

client/proc/WebOverlayShow(ctl, params = "is-visible=true")
	if(!cutscene_active) winset(src, ctl, params)

client/proc/WebOverlayStates()
	. = list("mapwindow.chatoverlay" = chatpanel_open, "mapwindow.adminoverlay" = adminpage_open, "mapwindow.rpoverlay" = rpbox_open, "mapwindow.faceoverlay" = facepage_open, "mapwindow.logoverlay" = logpage_open)
	if(signpage_made) .["mapwindow.signoverlay"] = signpage_open
	for(var/datum/sheetwin/W in sh_wins)
		.[W.ctl] = W.open
	if(np_made) .["mapwindow.promptoverlay"] = np_open && np_ready
	if(buildpage_made) .["mapwindow.buildoverlay"] = buildpage_open

client/proc/HideWebOverlays()
	for(var/ctl in WebOverlayStates())
		winset(src, ctl, "is-visible=false")
	MapFocus()

client/proc/RestoreWebOverlays()
	var/list/states = WebOverlayStates()
	for(var/ctl in states)
		if(states[ctl]) winset(src, ctl, "is-visible=true")
	if(np_open && np_ready)
		winset(src, "mapwindow.promptoverlay", "focus=true")
		src << output("", "mapwindow.promptoverlay:focusInput")

client/proc/CutsceneApplyFx()
	if(client_plane_master) CpmApply(src) 
	else FxApplyBloom(src)                

client/verb/FitView()
	set hidden = 1
	set name = "FitView"
	QueueViewFit()

client/proc/QueueViewFit()
	if(!view_fit_enabled || view_fit_queued) return
	view_fit_queued = TRUE
	spawn(3)
		view_fit_queued = FALSE
		FitViewNow()

client/proc/StartViewFitWatchdog()
	if(view_fit_watching) return
	view_fit_watching = TRUE
	spawn()
		while(src)
			sleep(25)
			if(!view_fit_enabled || !mob) continue
			var/list/parts = splittext(winget(src, "mapwindow.map", "size"), "x")
			if(parts.len < 2) continue
			var/pw = text2num(parts[1])
			var/ph = text2num(parts[2])
			if(!pw || !ph) continue
			if(pw != view_fit_last_pw || ph != view_fit_last_ph)
				FitViewNow()

client/proc/FitViewNow()
	if(!view_fit_enabled || !mob) return
	var/load_before = LoadViewBegin(src)
	ApplyOverscan()
	var/list/parts = splittext(winget(src, "mapwindow.map", "size"), "x")
	if(parts.len < 2) return
	var/pw = text2num(parts[1])
	var/ph = text2num(parts[2])
	if(!pw || !ph) return
	view_fit_last_pw = pw
	view_fit_last_ph = ph
	var/z = EffectiveZoom(pw)
	if(z != view_fit_last_zoom)
		ApplyMapZoom(z)
	var/tile = world.icon_size * z
	var/pref = mob.UserMaxView()
	var/zmul = DISPLAY_ZOOM_ON / z
	var/tw = max(round(pw / tile), DISPLAY_MIN_VIEW * zmul)
	var/th = max(round(ph / tile), DISPLAY_MIN_VIEW * zmul)
	if(pref)
		tw = min(tw, pref * zmul)
		th = min(th, pref * zmul)
	if(mob.Bino && z < 1)
		var/k = sqrt(DISPLAY_BINO_TILE_BUDGET / (tw * th))
		if(k < 1)
			tw = max(round(tw * k), DISPLAY_MIN_VIEW)
			th = max(round(th * k), DISPLAY_MIN_VIEW)
	view = "[tw]x[th]"
	ApplyWorldMag()
	if(cursor_2x != (world_mag >= DISPLAY_ZOOM_ON))
		cursor_2x = (world_mag >= DISPLAY_ZOOM_ON)
		CursorNeutral(src)
	GfxResizeScreenOverlays(src, pw, ph)
	PositionSkillHUD()
	Hd2dApplyClient(src)
	RepositionTopStrip()
	RepositionHudStack()
	RepositionPartyCards()
	GameUIViewChanged()
	GameUIHudViewChanged()
	if(party_invite_from) ShowPartyInvite(party_invite_from)
	if(buildpage_open) spawn(2) BuildPagePlace()
	if(chatpanel_open || adminpage_open)
		spawn(2)
			if(chatpanel_open) ChatPanelPlace()
			if(adminpage_open) AdminPagePlace()
	LoadViewDone(src, load_before)

var/list/_disp_icon_dims = list()
proc/_DispIconDims(f)
	if(!f) return list(32, 32)
	var/key = "\ref[f]"
	var/list/d = _disp_icon_dims[key]
	if(!d)
		var/icon/I = new(f)
		d = list(I.Width() || 32, I.Height() || 32)
		_disp_icon_dims[key] = d
	return d

mob/Admin1/verb/Display_Report()
	set category = "Debug"
	set name = "Display Report"
	var/client/C = client
	if(!C) return
	var/list/c = splittext(winget(C, "mapwindow.map", "size"), "x")
	var/list/p = splittext(winget(C, "mapwindow", "size"), "x")
	var/list/vs = splittext(winget(C, "mapwindow.map", "view-size"), "x")
	var/list/v = splittext("[C.view]", "x")
	var/cw = c.len >= 2 ? text2num(c[1]) : 0
	var/ch = c.len >= 2 ? text2num(c[2]) : 0
	var/pw = p.len >= 2 ? text2num(p[1]) : 0
	var/ph = p.len >= 2 ? text2num(p[2]) : 0
	var/vw = vs.len >= 2 ? text2num(vs[1]) : 0
	var/vh = vs.len >= 2 ? text2num(vs[2]) : 0
	var/z = C.view_fit_last_zoom || C.CurrentZoom()
	C << "--- display report ---"
	C << "mainwindow: size [winget(C, "mainwindow", "size")] pos [winget(C, "mainwindow", "pos")]"
	C << "mapwindow pane: size [pw]x[ph] pos [winget(C, "mapwindow", "pos")]"
	C << "map control: size [cw]x[ch] pos [winget(C, "mapwindow.map", "pos")]"
	C << "map view-size: [vw]x[vh] (rendered area, no letterbox)"
	C << "splitter: [winget(C, "mainwindow.mainvsplit", "splitter")]"
	C << "view [C.view] | zoom pref [C.CurrentZoom()] applied [z] | expected [v.len >= 2 ? text2num(v[1]) * world.icon_size * z : 0]x[v.len >= 2 ? text2num(v[2]) * world.icon_size * z : 0]px"
	C << "world magnification [C.world_mag] (map control zoom stays [z], the HUD never scales)"
	C << "padding inside map control: [cw - vw] wide, [ch - vh] tall"
	C << "control vs pane gap: [pw - cw] wide, [ph - ch] tall (0 = control fills pane)"
	var/vtw = v.len >= 2 ? text2num(v[1]) : 0
	var/vth = v.len >= 2 ? text2num(v[2]) : 0
	if(vtw && vth)
		var/n = 0
		for(var/atom/movable/O in C.screen)
			var/sl = O.screen_loc
			if(!sl) continue
			if(findtext(sl, "CENTER") || findtext(sl, "NORTH") || findtext(sl, "SOUTH") || findtext(sl, "EAST") || findtext(sl, "WEST") || findtext(sl, "TOP") || findtext(sl, "BOTTOM") || findtext(sl, "LEFT") || findtext(sl, "RIGHT")) continue
			var/list/bits = splittext(sl, " to ")
			var/list/xy = splittext(bits[bits.len], ",")
			if(xy.len < 2) continue
			var/list/xp = splittext(xy[1], ":")
			var/list/yp = splittext(xy[2], ":")
			var/tx = text2num(xp[1])
			var/ty = text2num(yp[1])
			if(isnull(tx) || isnull(ty)) continue
			var/list/idim = _DispIconDims(O.icon)
			var/iw = idim[1]
			var/ih = idim[2]
			for(var/ov in O.overlays)
				if(ov:icon)
					var/list/odim = _DispIconDims(ov:icon)
					iw = max(iw, odim[1])
					ih = max(ih, odim[2])
			for(var/atom/movable/V in O.vis_contents)
				if(V.icon)
					var/list/vdim = _DispIconDims(V.icon)
					iw = max(iw, vdim[1])
					ih = max(ih, vdim[2])
			var/fx = tx + max(0, -round(-(iw - world.icon_size) / world.icon_size))
			var/fy = ty + max(0, -round(-(ih - world.icon_size) / world.icon_size))
			if(tx < 1 || ty < 1 || fx > vtw || fy > vth)
				n++
				if(n <= 10) C << "OUTSIDE VIEW: [O.type] loc \"[sl]\" icon [iw]x[ih]px"
		C << "screen objects outside the view: [n] (each one stretches the rendered area)"

mob/verb
	Max_View()
		set category = "Other"
		set name = "Max View"
		set hidden = 1
		if(!(world.time > verb_delay)) return
		verb_delay = world.time + 1
		var/n = Ask(usr, "Maximum tiles of view (at least [DISPLAY_MIN_VIEW]). Enter 0 to always fill the window.", "Max View", UserMaxView(), "num", null, 1)
		if(isnull(n)) return
		if(n <= 0)
			ScreenSize = null
		else
			ScreenSize = "[max(round(n), DISPLAY_MIN_VIEW)]"
		client?.FitViewNow()
