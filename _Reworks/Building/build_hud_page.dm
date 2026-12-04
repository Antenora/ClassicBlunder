#define BFONT_SM "font-family:'Pixel Operator 8'; font-size:6pt"
#define BUILDPAGE_CTL "mapwindow.buildoverlay"
#define BUILDPAGE_W 318
#define BUILDPAGE_H 544
#define BUILDPAGE_X 4
#define BUILDPAGE_Y 24
#define BUILDPAGE_CHUNK 800
#define BUILDPAGE_ICON_BATCH 40
#define BUILDPAGE_WAIT 100
#define BUILDPAGE_DATA_CHUNK 8000

Options/var/bpanX = 0
Options/var/bpanY = 0

var/global/buildPageRun = ""
var/global/buildPageSerial = 0
var/global/list/buildPageIcons = list()
var/global/list/buildPageIconData = list()
var/global/list/buildPageStates = list()
var/global/list/buildPageGlyphs = null
var/global/list/buildPageTools = list(BUILD_PAINT, BUILD_SPRAY, BUILD_LINE, BUILD_CURVE, BUILD_RECT, BUILD_RECT_HOLLOW, BUILD_ELLIPSE, BUILD_FILL, BUILD_PICK, BUILD_SELECT)
var/global/list/buildPageToggles = list("varied", "overwrite", "spacing")

/datum/build_entry/var/webKey = ""

client/var/tmp
	buildpage_made = 0
	buildpage_loaded = 0
	buildpage_ready = 0
	buildpage_open = 0
	buildpage_seq = 0
	buildpage_shown = 0
	buildpage_assets = 0
	buildpage_zoom = 1
	buildpage_x0 = 0
	buildpage_y0 = 0
	buildpage_listseq = 0
	list/buildpage_list
	list/buildpage_sent

/proc/BuildPageGlyph(i)
	if(!buildPageGlyphs)
		buildPageGlyphs = list()
		for(var/g in list("paint", "spray", "line", "curve", "rect_fill", "rect_hollow", "ellipse", "fill", "dropper", "select"))
			if(g == "spray")
				buildPageGlyphs += icon('HUD/build_spray.png')
			else if(g == "curve")
				buildPageGlyphs += icon('HUD/build_curve.png')
			else
				buildPageGlyphs += icon('build mode buttons.dmi', g)
	return buildPageGlyphs[i]

/proc/BuildPagePlain(datum/build_entry/E)
	return E && !E.thumb && length(E.swatchColor) && E.iconF == 'HUD/build_white.png'

/proc/BuildPageHasIcon(datum/build_entry/E)
	return E && (E.thumb || E.iconF) && !BuildPagePlain(E)

/proc/BuildPageHasState(f, st)
	var/list/L = buildPageStates["[f]"]
	if(!L)
		L = list()
		for(var/s in icon_states(f))
			L["[s]"] = 1
		buildPageStates["[f]"] = L
	return L[st] ? 1 : 0

/proc/BuildPageAnimated(datum/build_entry/E)
	if(E.thumb)
		return length(icon_states(icon(E.thumb, null, SOUTH, 2, 0))) ? 1 : 0
	var/st = E.icon_state ? "[E.icon_state]" : ""
	if(!E.iconF || !BuildPageHasState(E.iconF, st))
		return 0
	return length(icon_states(icon(E.iconF, st, SOUTH, 2, 0))) ? 1 : 0

/proc/BuildPageKey(datum/build_entry/E)
	if(!E)
		return ""
	if(!length(E.webKey))
		if(!length(buildPageRun))
			buildPageRun = copytext(md5("[world.realtime]-[rand(1, 999999)]"), 1, 7)
		buildPageSerial++
		E.webKey = "bp_[buildPageRun]_[buildPageSerial].[BuildPageAnimated(E) ? "dmi" : "png"]"
	return E.webKey

/proc/BuildPageIcon(datum/build_entry/E)
	BuildEntryFit(E)
	var/k = BuildPageKey(E)
	var/icon/I = buildPageIcons[k]
	if(I)
		return I
	var/st = E.icon_state ? "[E.icon_state]" : ""
	if(E.thumb)
		I = icon(E.thumb, null, SOUTH, null, 0)
	else if(E.iconF && BuildPageHasState(E.iconF, st))
		I = icon(E.iconF, st, SOUTH, null, 0)
	else
		I = icon('HUD/build_white.png')
		I.Blend(rgb(0, 0, 0, 0), ICON_MULTIPLY)
	if(length(E.swatchColor))
		I.Blend(E.swatchColor, ICON_MULTIPLY)
	buildPageIcons[k] = I
	return I

/proc/BuildPageIconData(datum/build_entry/E)
	var/k = BuildPageKey(E)
	var/d = buildPageIconData[k]
	if(d)
		return d
	var/savefile/S = new
	S["i"] << BuildPageIcon(E)
	var/t = S.ExportText("/")
	var/a = findtext(t, "{\"")
	var/b = a ? findtext(t, "\"}", a + 2) : 0
	d = ""
	if(a && b)
		for(var/part in splittext(copytext(t, a + 2, b), regex("\\s+")))
			d += part
	buildPageIconData[k] = d
	return d

/proc/BuildPageEntryRow(datum/build_entry/E)
	if(!BuildPageHasIcon(E))
		return list("[E.name]", "", BuildPagePlain(E) ? E.swatchColor : "")
	if(length(E.webKey))
		return list("[E.name]", E.webKey, "", E.pxOff, E.pyOff)
	return list("[E.name]", 1)

client/proc/BuildPageSendIcon(datum/build_entry/E)
	if(!BuildPageHasIcon(E))
		return ""
	BuildEntryFit(E)
	var/k = BuildPageKey(E)
	if(!buildpage_sent)
		buildpage_sent = list()
	if(!buildpage_sent[k])
		buildpage_sent[k] = 1
		if(copytext(k, -4) == ".dmi")
			BuildPageSendData(k, BuildPageIconData(E))
		else
			src << browse_rsc(BuildPageIcon(E), k)
	return k

client/proc/BuildPageSendData(k, d)
	var/n = length(d)
	var/i = 1
	while(i <= n)
		var/j = min(i + BUILDPAGE_DATA_CHUNK, n + 1)
		src << output(list2params(list(k, copytext(d, i, j), (j > n) ? 1 : 0)), "[BUILDPAGE_CTL]:iconData")
		i = j

client/proc/BuildPageEnsureControl()
	if(buildpage_made)
		return 1
	winset(src, "buildoverlay", "parent=mapwindow;type=browser;pos=0,0;size=[BUILDPAGE_W]x[BUILDPAGE_H];anchor1=-1,-1;anchor2=-1,-1;is-visible=false")
	if(!length(winget(src, BUILDPAGE_CTL, "type")))
		return 0
	buildpage_made = 1
	PromptRestackSoon()
	return 1

client/proc/BuildPageSendAssets()
	if(buildpage_assets)
		return
	buildpage_assets = 1
	src << browse_rsc('HUD/monogram.ttf', "monogram.ttf")
	src << browse_rsc('HUD/PixelOperator8.ttf', "pixeloperator8.ttf")
	src << browse_rsc('HUD/chatpanel/lc_cur_neutral.png', "lc_cur_neutral.png")
	src << browse_rsc('HUD/chatpanel/lc_cur_neutral2.png', "lc_cur_neutral2.png")
	src << browse_rsc('HUD/chatpanel/lc_cur_drag.png', "lc_cur_drag.png")
	src << browse_rsc('HUD/chatpanel/lc_cur_drag2.png', "lc_cur_drag2.png")
	src << browse_rsc('HUD/build_rail.png', "bp_rail.png")
	src << browse_rsc('HUD/build_drawer.png', "bp_drawer.png")
	src << browse_rsc('HUD/build_title.png', "bp_title.png")
	src << browse_rsc('HUD/pbtn.png', "bp_pbtn.png")
	src << browse_rsc('HUD/build_dropdown.png', "bp_dropdown.png")
	src << browse_rsc('HUD/build_search.png', "bp_search.png")
	src << browse_rsc('HUD/scroll_track.png', "bp_track.png")
	src << browse_rsc('HUD/scroll_thumb.png', "bp_thumb.png")
	src << browse_rsc('HUD/build_sprayband.png', "bp_sprayband.png")
	src << browse_rsc('HUD/build_btn84.png', "bp_btn84.png")
	src << browse_rsc('HUD/build_btn52.png', "bp_btn52.png")
	src << browse_rsc('HUD/build_digit.png', "bp_digit.png")
	src << browse_rsc('HUD/build_droplist.png', "bp_droplist.png")
	src << browse_rsc('HUD/build_droplist8.png', "bp_droplist8.png")
	src << browse_rsc('HUD/build_row.png', "bp_row.png")
	src << browse_rsc('HUD/toggle_on_5.png', "bp_ton.png")
	src << browse_rsc('HUD/toggle_off_5.png', "bp_toff.png")
	src << browse_rsc('HUD/ui_slot_available.png', "bp_slot.png")
	src << browse_rsc('HUD/ui_slot_selected.png', "bp_slot_on.png")
	src << browse_rsc('HUD/ui_arrow_left.png', "bp_undo.png")
	src << browse_rsc('HUD/ui_arrow_right.png', "bp_redo.png")
	for(var/i = 1 to buildPageTools.len)
		src << browse_rsc(BuildPageGlyph(i), "bp_g[i].png")

client/proc/BuildPageBoot()
	BuildPageSendAssets()
	buildpage_loaded = 1
	buildpage_ready = 0
	buildpage_sent = null
	winset(src, BUILDPAGE_CTL, "inner-background-color=transparent")
	src << browse(BuildPageHTML(), "window=[BUILDPAGE_CTL]")

client/proc/BuildPageOpen(datum/build_session/S)
	if(!BuildPageEnsureControl())
		BuildPageFallback(S, "the panel control could not be created")
		return
	buildpage_open = 1
	buildpage_seq++
	var/seq = buildpage_seq
	spawn(BUILDPAGE_WAIT)
		if(src)
			BuildPageCheckShown(seq)
	if(!buildpage_loaded)
		BuildPageBoot()
		return
	if(buildpage_ready)
		BuildPagePushAll()

client/proc/BuildPageClose()
	buildpage_open = 0
	buildpage_list = null
	if(!buildpage_made)
		return
	src << output("", "[BUILDPAGE_CTL]:hide")
	winset(src, BUILDPAGE_CTL, "is-visible=false")
	MapFocus()

client/proc/BuildPageCheckShown(seq)
	if(!buildpage_open || seq != buildpage_seq || buildpage_shown >= seq)
		return
	BuildPageFallback(bsession, buildpage_ready ? "the panel did not appear within 10 seconds" : "the panel page was not ready after 10 seconds")

client/proc/BuildPageFallback(datum/build_session/S, why)
	world.log << "\[build] panel fallback for [ckey]: [why]"
	if(!buildpage_ready)
		buildpage_loaded = 0
	buildpage_open = 0
	buildpage_list = null
	if(buildpage_made)
		winset(src, BUILDPAGE_CTL, "is-visible=false")
	if(S?.active)
		S.Deactivate()
	src << "<font color=#ff9a8a>The build panel could not start: [why]. Build mode is off. To fix it, close every BYOND window including the pager, then relaunch. If it keeps happening, send an admin Documents\\BYOND\\cfg\\webview-debug.txt.</font>"

client/proc/BuildPagePlace()
	if(!buildpage_made)
		return
	var/list/r = PanelViewRect()
	if(!r)
		return
	var/x0 = r[1]
	var/y0 = r[2]
	var/x1 = r[3]
	var/y1 = r[4]
	var/z = r[5]
	buildpage_zoom = z
	buildpage_x0 = x0 - hud_ox * z
	buildpage_y0 = y0 - hud_oy * z
	var/w = BUILDPAGE_W * z
	var/h = BUILDPAGE_H * z
	var/x = buildpage_x0 + round((BUILDPAGE_X + (text2num("[getPref("bpanX")]") || 0)) * z)
	var/y = buildpage_y0 + round((BUILDPAGE_Y - (text2num("[getPref("bpanY")]") || 0)) * z)
	if(x + w > x1)
		x = x1 - w
	if(y + h > y1)
		y = y1 - h
	if(x < x0)
		x = x0
	if(y < y0)
		y = y0
	winset(src, BUILDPAGE_CTL, "pos=[x],[y];size=[w]x[h]")
	src << output(list2params(list(x, y, w, h, z, x0, y0, x1, y1)), "[BUILDPAGE_CTL]:setGeom")

client/proc/BuildPageStoreGeom(gx, gy)
	var/x = text2num(gx)
	var/y = text2num(gy)
	if(isnull(x) || isnull(y))
		return
	var/z = buildpage_zoom ? buildpage_zoom : 1
	setPref("bpanX", round((x - buildpage_x0) / z - BUILDPAGE_X))
	setPref("bpanY", round(BUILDPAGE_Y - (y - buildpage_y0) / z))

client/proc/BuildPagePushAll()
	var/datum/build_session/S = bsession
	if(!buildpage_open || !S?.active)
		return
	BuildPagePlace()
	BuildPageState(S)
	BuildPagePushList(S)
	BuildPageDirty(S)
	src << output(list2params(list(S.brush ? S.brush.name : "")), "[BUILDPAGE_CTL]:setSel")
	src << output(list2params(list(buildpage_seq)), "[BUILDPAGE_CTL]:show")
	WebOverlayShow(BUILDPAGE_CTL)

client/proc/BuildPageLive()
	return buildpage_open && buildpage_ready && bsession?.active

/proc/BuildPagePackOptions()
	var/list/packs = list(list("id" = "all", "name" = "ALL PACKS", "full" = "All Packs"))
	for(var/list/pk in Map48PackList())
		packs += list(pk)
	packs += list(list("id" = "legacy", "name" = "LEGACY", "full" = "Legacy Tiles"))
	return packs

client/proc/BuildPageState(datum/build_session/S)
	if(!BuildPageLive())
		return
	var/list/cats = list()
	for(var/cn in buildCategories)
		if(cn == BUILD_CAT_SPECIAL && !mob?.Admin)
			continue
		cats += cn
	var/list/tog = list("varied" = S.varied ? 1 : 0, "overwrite" = mob?.BuildOverwrite ? 1 : 0, "spacing" = S.spraySpace ? 1 : 0)
	var/list/b = null
	if(S.brush)
		var/datum/build_entry/E = S.brush
		var/k = BuildPageSendIcon(E)
		b = list("n" = "[E.name]", "k" = k, "c" = (!length(k) && BuildPagePlain(E)) ? "#ffffff" : "", "x" = E.pxOff, "y" = E.pyOff, "t" = E.thumb ? 1 : 0)
	var/list/st = list("tool" = max(1, buildPageTools.Find(S.tool)), "size" = S.brushSize, "brush" = b, "cat" = S.category, "pack" = S.packFilter, "packs" = BuildPagePackOptions(), "ed" = S.editionFilter, "sheets" = stamppage_open ? 1 : 0, "filter" = S.filter, "tog" = tog, "den" = S.sprayDensity, "gap" = S.sprayGap, "cats" = cats)
	src << output(list2params(list(url_encode(json_encode(st)))), "[BUILDPAGE_CTL]:setState")

client/proc/BuildPageDirty(datum/build_session/S)
	if(!BuildPageLive())
		return
	src << output(list2params(list(S.dirty, S.history.len, S.redoStack.len)), "[BUILDPAGE_CTL]:setDirty")

client/proc/BuildPageSelIndex(datum/build_session/S)
	var/list/L = buildpage_list
	if(!L)
		return 0
	return S.brush ? L.Find(S.brush) : 0

client/proc/BuildPagePushList(datum/build_session/S)
	if(!BuildPageLive())
		return
	buildpage_list = S.filteredEntries
	buildpage_listseq++
	src << output(list2params(list(buildpage_listseq)), "[BUILDPAGE_CTL]:listBegin")
	var/list/chunk = list()
	for(var/datum/build_entry/E in buildpage_list)
		chunk[++chunk.len] = BuildPageEntryRow(E)
		if(chunk.len >= BUILDPAGE_CHUNK)
			src << output(list2params(list(url_encode(json_encode(chunk)))), "[BUILDPAGE_CTL]:listAdd")
			chunk = list()
	if(chunk.len)
		src << output(list2params(list(url_encode(json_encode(chunk)))), "[BUILDPAGE_CTL]:listAdd")
	src << output(list2params(list(buildpage_listseq, BuildPageSelIndex(S))), "[BUILDPAGE_CTL]:listEnd")

client/proc/BuildPageSendNeeded(seqText, idxText)
	var/seq = text2num(seqText)
	var/list/L = buildpage_list
	if(!L || seq != buildpage_listseq)
		return
	var/list/ready = list()
	var/done = 0
	var/work = 0
	for(var/t in splittext("[idxText]", ","))
		if(done >= BUILDPAGE_ICON_BATCH)
			break
		var/i = text2num(t)
		if(!isnum(i) || i < 1 || i > L.len || i != round(i))
			continue
		var/datum/build_entry/E = L[i]
		var/hadKey = length(E.webKey)
		var/k = BuildPageSendIcon(E)
		done++
		if(length(k))
			ready[++ready.len] = list(i, k, E.pxOff, E.pyOff)
		if(!hadKey)
			work++
			if(work % 8 == 0)
				if(ready.len)
					src << output(list2params(list(seq, url_encode(json_encode(ready)))), "[BUILDPAGE_CTL]:iconsReady")
					ready = list()
				sleep(-1)
				if(!src || !buildpage_open || seq != buildpage_listseq || buildpage_list != L)
					return
	if(ready.len)
		src << output(list2params(list(seq, url_encode(json_encode(ready)))), "[BUILDPAGE_CTL]:iconsReady")

client/proc/BuildPageTopic(list/h)
	var/datum/build_session/S = bsession
	switch(h["buildpage"])
		if("ready")
			buildpage_ready = 1
			BuildPagePushAll()
			return
		if("shown")
			var/s = text2num(h["s"])
			if(isnum(s) && s > buildpage_shown)
				buildpage_shown = s
			return
		if("geom")
			BuildPageStoreGeom(h["x"], h["y"])
			return
		if("need")
			BuildPageSendNeeded(h["s"], h["i"])
			return
	if(!S?.active || !buildpage_open)
		return
	switch(h["buildpage"])
		if("tool")
			var/i = text2num(h["t"])
			if(!isnum(i) || i < 1 || i > buildPageTools.len)
				return
			var/t = buildPageTools[i]
			if(t == BUILD_SPRAY && S.tool == BUILD_SPRAY)
				S.PromptSprayDensity()
				return
			S.SetTool(t)
		if("size")
			S.CycleBrushSize(1)
			BuildHUDSetSelName(S, "BRUSH SIZE [S.brushSize]")
		if("undo")
			BuildUndo(src)
		if("redo")
			BuildRedo(src)
		if("drop")
			S.dropOpen = text2num(h["o"]) ? 1 : 0
		if("cat")
			var/c = h["c"]
			if(!(c in buildCategories) || (c == BUILD_CAT_SPECIAL && !mob?.Admin))
				return
			S.category = c
			S.RefreshFiltered()
			BuildHUDRefreshGrid(S)
			BuildHUDRefreshDrop(S)
			BuildHUDCloseDrop(S)
		if("pack")
			var/p = h["p"]
			var/ok = 0
			for(var/list/pk in BuildPagePackOptions())
				if(pk["id"] == p)
					ok = 1
					break
			if(!ok)
				return
			S.packFilter = p
			S.RefreshFiltered()
			BuildHUDRefreshGrid(S)
			BuildPageState(S)
			if(stamppage_open)
				StampPagePush()
		if("ed")
			var/e = h["e"]
			if(!(e in list("default", "green", "red", "all")))
				return
			S.editionFilter = e
			S.RefreshFiltered()
			BuildHUDRefreshGrid(S)
			BuildPageState(S)
			if(stamppage_open && e != "all" && (e in Map48Editions()))
				stamppage_ed = e
				StampPageSendSheet()
		if("search")
			spawn
				var/t = mob?.HUDTextPrompt("Search tiles", S.filter)
				if(isnull(t) || !S.active)
					return
				S.filter = t
				S.RefreshFiltered()
				BuildHUDRefreshGrid(S)
				BuildHUDRefreshSearch(S)
		if("searchclear")
			S.filter = ""
			S.RefreshFiltered()
			BuildHUDRefreshGrid(S)
			BuildHUDRefreshSearch(S)
		if("pick")
			var/list/L = buildpage_list
			var/i = text2num(h["i"])
			if(!L || text2num(h["s"]) != buildpage_listseq || !isnum(i) || i < 1 || i > L.len)
				return
			var/datum/build_entry/E = L[i]
			S.SetBrush(E)
			BuildHUDRefreshGrid(S)
		if("toggle")
			var/m = h["m"]
			if(!(m in buildPageToggles))
				return
			switch(m)
				if("overwrite")
					mob.BuildOverwrite = !mob.BuildOverwrite
				if("varied")
					S.varied = !S.varied
				if("spacing")
					S.spraySpace = !S.spraySpace
			BuildHUDRefreshToggles(S)
		if("save")
			spawn BuildSaveMap(src)
		if("newcustom")
			spawn BuildCustomDesigner(src)
		if("den")
			S.PromptSprayDensity()
		if("gap")
			S.PromptSprayGap()

client/Topic(href, href_list[], hsrc)
	if(href_list && href_list["buildpage"])
		BuildPageTopic(href_list)
		return
	return ..()

/proc/BuildHUDShow(datum/build_session/S)
	S?.C?.BuildPageOpen(S)

/proc/BuildHUDHide(datum/build_session/S)
	if(!S)
		return
	S.dropOpen = 0
	S.C?.BuildPageClose()

/proc/BuildHUDRefreshTools(datum/build_session/S)
	S?.C?.BuildPageState(S)

/proc/BuildHUDRefreshHand(datum/build_session/S)
	if(!S)
		return
	S.C?.BuildPageState(S)
	BuildHUDSetSelName(S, S.brush ? S.brush.name : "")

/proc/BuildHUDRefreshDigit(datum/build_session/S)
	S?.C?.BuildPageState(S)

/proc/BuildHUDRefreshSpray(datum/build_session/S)
	S?.C?.BuildPageState(S)

/proc/BuildHUDRefreshToggles(datum/build_session/S)
	S?.C?.BuildPageState(S)

/proc/BuildHUDRefreshOverwrite(datum/build_session/S)
	S?.C?.BuildPageState(S)

/proc/BuildHUDRefreshDrop(datum/build_session/S)
	S?.C?.BuildPageState(S)

/proc/BuildHUDRefreshSearch(datum/build_session/S)
	S?.C?.BuildPageState(S)

/proc/BuildHUDRefreshDirty(datum/build_session/S)
	S?.C?.BuildPageDirty(S)

/proc/BuildHUDSetSelName(datum/build_session/S, txt)
	var/client/C = S?.C
	if(!C?.BuildPageLive())
		return
	C << output(list2params(list("[txt]")), "[BUILDPAGE_CTL]:setSel")

/proc/BuildHUDSetCoord(datum/build_session/S, turf/T)
	var/client/C = S?.C
	if(!T || !C?.BuildPageLive())
		return
	C << output(list2params(list(T.x, T.y, T.z)), "[BUILDPAGE_CTL]:setCoord")

/proc/BuildHUDCloseDrop(datum/build_session/S)
	if(!S?.dropOpen)
		return
	S.dropOpen = 0
	var/client/C = S.C
	if(C?.BuildPageLive())
		C << output("", "[BUILDPAGE_CTL]:closeDrop")

/proc/BuildHUDRefreshGrid(datum/build_session/S)
	var/client/C = S?.C
	if(!C?.BuildPageLive())
		return
	if(S.filteredEntries != C.buildpage_list)
		C.BuildPagePushList(S)
		return
	C << output(list2params(list(C.buildpage_listseq, C.BuildPageSelIndex(S))), "[BUILDPAGE_CTL]:setGridSel")

client/proc/BuildPageHTML()
	return {"<!DOCTYPE html><html><head><meta charset='utf-8'><style>
 @font-face{font-family:'monogram';src:url('monogram.ttf')}
 @font-face{font-family:'po8';src:url('pixeloperator8.ttf')}
 html,body{margin:0;padding:0;background:transparent;overflow:hidden;width:100%;height:100%}
 body{user-select:none;-webkit-user-select:none}
 #shell{position:absolute;left:0;top:0;width:318px;height:544px;image-rendering:pixelated;opacity:0;will-change:opacity}
 #shell.on{opacity:1;transition:opacity .3s linear}
 .a{position:absolute;background-repeat:no-repeat}
 .x{pointer-events:none}
 .tx{position:absolute;pointer-events:none}
 .tx canvas{position:absolute;left:-2px;top:-2px;image-rendering:pixelated}
 .hl{filter:url(#hl)}
 .slot{width:32px;height:32px;background-image:url('bp_slot.png')}
 .slot.on{background-image:url('bp_slot_on.png')}
 .tool img{position:absolute;left:8px;top:8px;width:16px;height:16px;pointer-events:none}
 .cell{width:32px;height:32px;overflow:visible}
 .cell canvas,#hand canvas{position:absolute;pointer-events:none;image-rendering:pixelated}
 .cell .sw{position:absolute;left:0;top:0;width:32px;height:32px;pointer-events:none}
 .tog{width:23px;height:9px;background-image:url('bp_toff.png')}
 .tog.on{background-image:url('bp_ton.png')}
 .hs{box-sizing:border-box;border-style:solid;border-color:transparent;border-width:0 8px}
 .vs{box-sizing:border-box;border-style:solid;border-color:transparent;border-width:6px 0}
 #hand .sw{position:absolute;left:4px;top:4px;width:24px;height:24px;pointer-events:none}
 #drop,#pdrop{display:none}
 #drop.on,#pdrop.on{display:block}
 :root{--cur:url('lc_cur_neutral.png') 3 1, auto;--cur-drag:url('lc_cur_drag.png') 6 7, move}
 *{cursor:var(--cur) !important}
 .pan{cursor:var(--cur-drag) !important}
 </style></head><body>
 <svg width='0' height='0' style='position:absolute'><filter id='hl' x='-5' y='-5' width='200' height='200' filterUnits='userSpaceOnUse' color-interpolation-filters='sRGB'>
  <feFlood flood-color='#f98e36' result='c'/><feComposite in='c' in2='SourceAlpha' operator='in' result='s'/>
  <feOffset in='s' dx='1' dy='0' result='o1'/><feOffset in='s' dx='-1' dy='0' result='o2'/><feOffset in='s' dx='0' dy='1' result='o3'/><feOffset in='s' dx='0' dy='-1' result='o4'/>
  <feOffset in='s' dx='1' dy='1' result='d1'/><feOffset in='s' dx='-1' dy='1' result='d2'/><feOffset in='s' dx='1' dy='-1' result='d3'/><feOffset in='s' dx='-1' dy='-1' result='d4'/>
  <feMerge result='dm'><feMergeNode in='d1'/><feMergeNode in='d2'/><feMergeNode in='d3'/><feMergeNode in='d4'/></feMerge>
  <feComponentTransfer in='dm' result='dh'><feFuncA type='linear' slope='0.5'/></feComponentTransfer>
  <feMerge><feMergeNode in='dh'/><feMergeNode in='o1'/><feMergeNode in='o2'/><feMergeNode in='o3'/><feMergeNode in='o4'/><feMergeNode in='SourceGraphic'/></feMerge>
 </filter></svg>
 <div id='shell'>
  <div class='a pan' id='rail' style='left:0;top:16px;width:48px;height:506px;background-image:url(bp_rail.png)'></div>
  <div class='a pan' id='drawer' style='left:54px;top:0;width:264px;height:544px;background-image:url(bp_drawer.png)'></div>
  <div class='a slot on x' id='hand' style='left:8px;top:24px'></div>
  <div class='a' id='digit' style='left:12px;top:426px;width:24px;height:12px;background-image:url(bp_digit.png)'></div>
  <div class='tx c sm o' id='digitt' data-col='#f98e36' style='left:12px;top:424px;width:24px;height:12px'></div>
  <div class='a' id='undo' style='left:8px;top:448px;width:32px;height:32px;background-image:url(bp_undo.png)'></div>
  <div class='a' id='redo' style='left:8px;top:482px;width:32px;height:32px;background-image:url(bp_redo.png)'></div>
  <div class='a x' style='left:70px;top:10px;width:140px;height:32px;background-image:url(bp_title.png)'></div>
  <div class='tx c md o' data-t='BUILD PALETTE' style='left:70px;top:0;width:140px;height:32px'></div>
  <div class='a' id='newc' style='left:218px;top:14px;width:80px;height:24px;background-image:url(bp_pbtn.png)'></div>
  <div class='tx c sm o' data-t='NEW CUSTOM' style='left:218px;top:9px;width:80px;height:24px'></div>
  <div class='a hs' id='dropb' style='left:70px;top:46px;width:114px;height:18px;border-image:url(bp_dropdown.png) 0 8 fill repeat'></div>
  <div class='tx c sm o' id='dropt' data-col='#f98e36' style='left:70px;top:40px;width:114px;height:18px'></div>
  <div class='a hs' id='search' style='left:188px;top:46px;width:110px;height:18px;border-image:url(bp_search.png) 0 8 fill repeat'></div>
  <div class='tx c sm' id='searcht' style='left:188px;top:40px;width:110px;height:18px'></div>
  <div class='a hs' id='packb' style='left:70px;top:68px;width:108px;height:18px;border-image:url(bp_dropdown.png) 0 8 fill repeat'></div>
  <div class='tx c sm o' id='packt' data-col='#e6f0ff' style='left:70px;top:62px;width:108px;height:18px'></div>
  <div class='a hs' id='edb' style='left:182px;top:68px;width:58px;height:18px;border-image:url(bp_btn52.png) 0 8 fill repeat'></div>
  <div class='tx c sm o' id='edt' data-col='#b9c3cd' style='left:182px;top:62px;width:58px;height:18px'></div>
  <div class='a hs' id='sheetsb' style='left:244px;top:68px;width:54px;height:18px;border-image:url(bp_btn52.png) 0 8 fill repeat'></div>
  <div class='tx c sm o' id='sheetst' data-t='SHEETS' data-col='#f98e36' style='left:244px;top:62px;width:54px;height:18px'></div>
  <div class='a vs' id='track' style='left:274px;top:94px;width:14px;height:272px;border-image:url(bp_track.png) 6 0 fill repeat'></div>
  <div class='a x' id='thumb' style='left:275px;top:95px;width:12px;height:36px;background-image:url(bp_thumb.png)'></div>
  <div class='tx md o' id='sel' data-col='#f98e36' style='left:70px;top:392px;width:228px;height:16px'></div>
  <div class='a' id='save' style='left:206px;top:413px;width:80px;height:24px;background-image:url(bp_pbtn.png)'></div>
  <div class='tx c md' data-t='SAVE MAP' style='left:206px;top:408px;width:80px;height:24px'></div>
  <div class='tx sm o' id='dirty' style='left:206px;top:441px;width:110px;height:14px'></div>
  <div class='tx sm o' id='coord' data-col='#7f909f' style='left:206px;top:455px;width:110px;height:14px'></div>
  <div class='a x' style='left:70px;top:480px;width:232px;height:44px;background-image:url(bp_sprayband.png)'></div>
  <div class='tx sm o' data-t='SPRAY' data-col='#b9c3cd' style='left:78px;top:484px;width:60px;height:12px'></div>
  <div class='a' id='den' style='left:78px;top:500px;width:84px;height:18px;background-image:url(bp_btn84.png)'></div>
  <div class='tx c sm o' id='dent' style='left:78px;top:494px;width:84px;height:18px'></div>
  <div class='a' id='gap' style='left:242px;top:500px;width:52px;height:18px;background-image:url(bp_btn52.png)'></div>
  <div class='tx c sm o' id='gapt' style='left:242px;top:494px;width:52px;height:18px'></div>
  <div id='drop'></div>
  <div id='pdrop'></div>
 </div>
 <script>
 var shell=document.getElementById('shell');
 var CTL='mapwindow.buildoverlay', PW=318, PH=544, Z=1, G={x:0,y:0,w:318,h:544}, B=null, live=false;
 var S={tool:1,size:1,brush:null,cat:'',pack:'all',packs:\[],ed:'default',sheets:0,pick:0,filter:'',tog:{},den:50,gap:1,cats:\[]};
 var D={d:0,u:0,r:0};
 var L=\[], pend=null, lseq=0, sel=0, row=0, have={}, asked={}, dropOn=false, pdropOn=false, shownSeq=0;
 var EDS=\['default','green','red','all'], EDLAB={default:'ED:DEF',green:'ED:GRN',red:'ED:RED',all:'ED:ALL'}, EDFULL={default:'DEFAULT',green:'GREEN',red:'RED',all:'ALL'};
 var TOOLHINT=\['PAINT: DRAG. BRUSH SIZE APPLIES','','LINE: DRAG START TO END','CURVE: DRAG, MOVE TO BEND, CLICK','RECT: DRAG A BOX','HOLLOW RECT: DRAG A BOX','ELLIPSE: DRAG','FILL: CLICK TWICE TO CONFIRM','PICK: COPY A TILE OR OBJECT','SELECT: CLICK/BOX. DEL, CTRL+C'];
 var TOGS=\[\['varied','VARIED','VARIED: SCATTER TILE VARIANTS',70,437],\['overwrite','OVERWRITE','OVERWRITE: PLACING DELETES OBJS',70,451],\['spacing','SPACING','SPACING: KEEP SPRAYED OBJECTS APART',168,505]];
 function el(tag,cls,css){ var e=document.createElement(tag); if(cls) e.className=cls; if(css) e.style.cssText=css; return e; }
 function byId(i){ return document.getElementById(i); }
 function clampNum(v,lo,hi){ if(hi<lo) hi=lo; if(v<lo) return lo; if(v>hi) return hi; return v; }
 function rnd(v){ return Math.floor(v+0.5); }
 function dec(v){ try{ return decodeURIComponent(String(v).split('+').join(' ')); }catch(e){ return String(v); } }
 function ws(p){ if(window.BYOND) BYOND.winset(CTL,p); }
 function topic(p){ if(window.BYOND) BYOND.topic(p); }
 function focusMap(){ if(window.BYOND) BYOND.winset('mapwindow.map',{focus:true}); }
 function okKey(k){ return typeof k==='string'&&k.indexOf('bp_')===0&&(k.slice(-4)==='.png'||k.slice(-4)==='.dmi')&&k.indexOf('/')<0&&k.indexOf(':')<0&&k.length<64; }
 function applyCursor(){ var two=(Z>=2); var r=document.documentElement.style; r.setProperty('--cur',two?"url('lc_cur_neutral2.png') 7 2, auto":"url('lc_cur_neutral.png') 3 1, auto"); r.setProperty('--cur-drag',two?"url('lc_cur_drag2.png') 12 14, move":"url('lc_cur_drag.png') 6 7, move"); }
 var tools=\[], cells=\[], togEls={};
 for(var ti=0;ti<10;ti++){ (function(i){ var t=el('div','a slot tool','left:8px;top:'+(64+i*36)+'px'); var g=el('img'); g.src='bp_g'+(i+1)+'.png'; t.appendChild(g); shell.insertBefore(t,byId('drop')); tools.push(t);
  t.addEventListener('click',function(){ setTool(i+1); topic({buildpage:'tool',t:i+1}); focusMap(); });
  t.addEventListener('mouseenter',function(){ hint(i===1?('SPRAY '+S.den+'%: CLICK AGAIN = SET DENSITY'):TOOLHINT\[i]); });
  t.addEventListener('mouseleave',unhint); })(ti); }
 for(var ci=0;ci<35;ci++){ (function(i){ var c=el('div','a cell','left:'+(70+(i%5)*40)+'px;top:'+(94+Math.floor(i/5)*40)+'px'); var sw=el('div','sw'); var cv=el('canvas'); c.appendChild(sw); c.appendChild(cv); c.sw=sw; c.cv=cv; shell.insertBefore(c,byId('drop')); cells.push(c);
  c.addEventListener('click',function(){ var idx=row*5+i; if(idx>=L.length) return; if(!S.pick){ sel=idx+1; drawGrid(); } topic({buildpage:'pick',s:lseq,i:idx+1}); focusMap(); });
  c.addEventListener('mouseenter',function(){ var e=L\[row*5+i]; if(e) hint(e.n); });
  c.addEventListener('mouseleave',unhint); })(ci); }
 for(var gi=0;gi<TOGS.length;gi++){ (function(d){ var t=el('div','a tog','left:'+d\[3]+'px;top:'+d\[4]+'px'); var lab=el('div','tx sm o','left:'+(d\[3]+28)+'px;top:'+(d\[4]-3)+'px;width:100px;height:12px'); lab.setAttribute('data-t',d\[1]); lab.setAttribute('data-col','#b9c3cd'); shell.insertBefore(t,byId('drop')); shell.insertBefore(lab,byId('drop')); togEls\[d\[0]]=t;
  t.addEventListener('click',function(){ S.tog\[d\[0]]=S.tog\[d\[0]]?0:1; drawToggles(); topic({buildpage:'toggle',m:d\[0]}); focusMap(); });
  t.addEventListener('mouseenter',function(){ hint(d\[2]); });
  t.addEventListener('mouseleave',unhint); })(TOGS\[gi]); }
 function hover(id,txt,fn){ var e=byId(id); e.addEventListener('mouseenter',function(){ hint(typeof txt==='function'?txt():txt); }); e.addEventListener('mouseleave',unhint); if(fn) e.addEventListener('click',fn); }
 hover('digit',function(){ return 'BRUSH SIZE '+S.size+' - CLICK TO CYCLE'; },function(){ topic({buildpage:'size'}); focusMap(); });
 hover('undo',function(){ return 'UNDO ('+D.u+')'; },function(){ topic({buildpage:'undo'}); focusMap(); });
 hover('redo',function(){ return 'REDO ('+D.r+')'; },function(){ topic({buildpage:'redo'}); focusMap(); });
 hover('newc','CREATE A SHARED CUSTOM TILE/OBJECT',function(){ topic({buildpage:'newcustom'}); focusMap(); });
 hover('dropb','CATEGORY: CLICK TO OPEN THE LIST',function(){ setDrop(!dropOn); focusMap(); });
 hover('packb','PACK: FILTER BY TILESET PACK',function(){ setPackDrop(!pdropOn); focusMap(); });
 hover('edb',function(){ return 'EDITION: '+(EDFULL\[S.ed]||'DEFAULT')+' (CLICK CYCLE)'; },function(){ var cur=EDS.indexOf(S.ed); var nx=EDS\[(cur+1)%EDS.length]; topic({buildpage:'ed',e:nx}); focusMap(); });
 byId('edb').addEventListener('contextmenu',function(e){ e.preventDefault(); topic({buildpage:'ed',e:'default'}); focusMap(); });
 hover('sheetsb','SHEETS: VISUAL TILESHEET STAMPER',function(){ topic({buildpage:'sheets'}); focusMap(); });
 hover('search','SEARCH: NAME OR TAG (R-CLICK CLEAR)',function(){ topic({buildpage:'search'}); focusMap(); });
 byId('search').addEventListener('contextmenu',function(e){ e.preventDefault(); topic({buildpage:'searchclear'}); focusMap(); });
 hover('den','SPRAY DENSITY: CLICK TO SET 1-100%',function(){ topic({buildpage:'den'}); focusMap(); });
 hover('gap','GAP: MIN TILES BETWEEN SPRAYED OBJECTS',function(){ topic({buildpage:'gap'}); focusMap(); });
 byId('save').addEventListener('click',function(){ topic({buildpage:'save'}); focusMap(); });
 byId('track').addEventListener('click',function(e){ var r=this.getBoundingClientRect(); var mx=maxRow(); row=clampNum(rnd(((e.clientY-r.top)/r.height)*mx),0,mx); drawGrid(); focusMap(); });
 document.addEventListener('contextmenu',function(e){ e.preventDefault(); });
 shell.addEventListener('pointerdown',function(e){ if(dropOn&&!e.target.closest('#drop')&&e.target.id!=='dropb') setDrop(false); if(pdropOn&&!e.target.closest('#pdrop')&&e.target.id!=='packb') setPackDrop(false); },true);
 shell.addEventListener('wheel',function(e){ e.preventDefault(); if(dropOn||pdropOn) return; var mx=maxRow(); if(mx<=0) return; row=clampNum(row+(e.deltaY>0?1:-1),0,mx); drawGrid(); },{passive:false});
 var FONTS=false;
 var TUNE={smy:0,mdy:-1,smx:0,mdx:0,cut:200,diag:125};
 function hex(v){ v=String(v||'#e6f0ff').replace('#',''); return \[parseInt(v.substr(0,2),16)||0,parseInt(v.substr(2,2),16)||0,parseInt(v.substr(4,2),16)||0]; }
 function paint(d,txt,col){
  if(txt!==undefined&&txt!==null) d.setAttribute('data-t',String(txt));
  if(col) d.setAttribute('data-col',col);
  if(!FONTS) return;
  txt=d.getAttribute('data-t')||''; col=d.getAttribute('data-col')||'#e6f0ff';
  var W=parseInt(d.style.width)||0, H=parseInt(d.style.height)||0, w=W+4, h=H+4;
  var cv=d.firstChild; if(!cv){ cv=document.createElement('canvas'); d.appendChild(cv); }
  if(cv.width!==w) cv.width=w; if(cv.height!==h) cv.height=h;
  var g=cv.getContext('2d'); g.clearRect(0,0,w,h); if(!txt.length) return;
  var md=d.classList.contains('md'), LH=md?12:8;
  g.font=md?"16px monogram":"8px po8"; g.textBaseline='alphabetic'; g.fillStyle='#ffffff';
  var m=g.measureText(txt), asc=m.fontBoundingBoxAscent||0, des=m.fontBoundingBoxDescent||0;
  var base=Math.round(H-LH/2+(asc-des)/2)+(md?TUNE.mdy:TUNE.smy);
  var adv=\[], tw=0; for(var q=0;q<txt.length;q++){ var a=Math.round(g.measureText(txt.charAt(q)).width); adv.push(a); tw+=a; }
  var x=d.classList.contains('c')?Math.floor((W-tw)/2+(md?TUNE.mdx:TUNE.smx)):0;
  for(var q2=0;q2<txt.length;q2++){ g.fillText(txt.charAt(q2),2+x,2+base); x+=adv\[q2]; }
  var im=g.getImageData(0,0,w,h), p=im.data, n=w*h, on=new Uint8Array(n), c=hex(col), o=d.classList.contains('o');
  for(var i=0;i<n;i++) on\[i]=p\[i*4+3]>=TUNE.cut?1:0;
  for(var j=0;j<n;j++){ var k=j*4, x0=j%w, dc=0;
   if(on\[j]){ p\[k]=c\[0]; p\[k+1]=c\[1]; p\[k+2]=c\[2]; p\[k+3]=255; }
   else if(o&&((x0>0&&on\[j-1])||(x0<w-1&&on\[j+1])||(j>=w&&on\[j-w])||(j<n-w&&on\[j+w]))){ p\[k]=0; p\[k+1]=0; p\[k+2]=0; p\[k+3]=255; }
   else if(o&&(dc=(x0>0&&j>=w&&on\[j-w-1]?1:0)+(x0<w-1&&j>=w&&on\[j-w+1]?1:0)+(x0>0&&j<n-w&&on\[j+w-1]?1:0)+(x0<w-1&&j<n-w&&on\[j+w+1]?1:0))>0){ p\[k]=0; p\[k+1]=0; p\[k+2]=0; p\[k+3]=dc>1?255:TUNE.diag; }
   else p\[k+3]=0; }
  g.putImageData(im,0,0);
 }
 function repaint(){ var a=shell.querySelectorAll('.tx'); for(var i=0;i<a.length;i++) paint(a\[i]); }
 function fontsReady(){ FONTS=true; repaint(); }
 function hint(t){ paint(byId('sel'),t); }
 function unhint(){ paint(byId('sel'),S.brush?S.brush.n:''); }
 function setSel(t){ paint(byId('sel'),(t===undefined||t===null)?'':String(t)); }
 function setTool(i){ S.tool=i; for(var k=0;k<tools.length;k++){ var on=(k+1===i); tools\[k].classList.toggle('on',on); tools\[k].classList.toggle('hl',on); } }
 function drawToggles(){ for(var k in togEls){ togEls\[k].classList.toggle('on',!!S.tog\[k]); } }
 function maxRow(){ return Math.max(0,Math.ceil(L.length/5)-7); }
 var SPR={}, T0=performance.now(), RUN=false;
 function inflateText(u8){ try{ var ds=new DecompressionStream('deflate'); var wr=ds.writable.getWriter(); wr.write(u8).catch(function(){}); wr.close().catch(function(){}); return new Response(ds.readable).text().catch(function(){ return ''; }); }catch(e){ return Promise.resolve(''); } }
 function dmiText(buf){ var b=new Uint8Array(buf), dv=new DataView(buf), p=8; while(p+12<=b.length){ var len=dv.getUint32(p), t=String.fromCharCode(b\[p+4],b\[p+5],b\[p+6],b\[p+7]); if(t==='zTXt'){ var d=b.subarray(p+8,p+8+len), z=0; while(z<d.length&&d\[z]!==0) z++; if(String.fromCharCode.apply(null,d.subarray(0,z))==='Description') return inflateText(d.subarray(z+2)); } if(t==='IEND') break; p+=12+len; } return Promise.resolve(''); }
 function metaOf(txt){ var lines=String(txt).split(String.fromCharCode(10)), m=null, inState=false; for(var i=0;i<lines.length;i++){ var ln=lines\[i].trim(), eq=ln.indexOf('='); if(eq<0) continue; var k=ln.slice(0,eq).trim(), v=ln.slice(eq+1).trim(); if(!m) m={w:32,h:32,dirs:1,n:1,del:\[],loop:0,rew:0}; if(k==='state'){ if(inState) break; inState=true; continue; } if(k==='width') m.w=+v; else if(k==='height') m.h=+v; else if(inState){ if(k==='dirs') m.dirs=+v; else if(k==='frames') m.n=+v; else if(k==='delay') m.del=v.split(',').map(Number); else if(k==='loop') m.loop=+v; else if(k==='rewind') m.rew=+v; } } return (m&&inState)?m:null; }
 function applyMeta(s,m){ if(!m||!(m.w>0)||!(m.h>0)) return; var n=Math.max(1,m.n||1), seq=\[], dl=\[], tot=0; for(var f=0;f<n;f++) seq.push(f); if(m.rew&&n>2){ for(var g=n-2;g>0;g--) seq.push(g); } for(var q=0;q<seq.length;q++){ var dd=m.del\[seq\[q]]; var ms=(dd>0?dd:1)*100; dl.push(ms); tot+=ms; } s.w=m.w; s.h=m.h; s.dirs=Math.max(1,m.dirs||1); s.n=n; s.seq=seq; s.dl=dl; s.tot=tot; s.loop=m.loop||0; s.meta=true; if(s.img) s.cols=Math.max(1,Math.floor(s.img.naturalWidth/s.w)); }
 function frameAt(s,now){ if(!s.meta||s.n<=1) return 0; var t=now-T0; if(s.loop>0&&t>=s.tot*s.loop) return s.seq\[s.seq.length-1]; t=t%s.tot; for(var i=0;i<s.seq.length;i++){ t-=s.dl\[i]; if(t<0) return s.seq\[i]; } return s.seq\[0]; }
 function sprite(k){ var s=SPR\[k]; if(!s){ s=SPR\[k]={k:k,img:null,w:0,h:0,dirs:1,n:1,cols:1,seq:\[0],dl:\[100],tot:100,loop:0,meta:false,tries:0,mt:0}; loadSprite(s); } return s; }
 var DATA={}, DONE={};
 function iconData(k,part,last){ if(!okKey(k)) return; DATA\[k]=(DATA\[k]||'')+String(part||''); if(+last){ DONE\[k]=1; var s=SPR\[k]; if(s&&s.wait){ s.wait=false; loadSprite(s); } } }
 function b64buf(t){ var bin=atob(t), u=new Uint8Array(bin.length); for(var i=0;i<bin.length;i++) u\[i]=bin.charCodeAt(i); return u.buffer; }
 function useBuf(s,buf){ dmiText(buf).then(function(txt){ applyMeta(s,metaOf(txt)); var im=new Image(); im.onload=function(){ s.img=im; if(!s.meta){ s.w=Math.min(im.naturalWidth,32); s.h=Math.min(im.naturalHeight,32); } s.cols=Math.max(1,Math.floor(im.naturalWidth/(s.w||32))); s.mt=2; redrawAll(); }; im.onerror=function(){ s.mt=3; }; im.src=URL.createObjectURL(new Blob(\[buf],{type:'image/png'})); }); }
 function loadSprite(s){
  if(s.k.slice(-4)==='.dmi'){ if(!DONE\[s.k]){ s.wait=true; return; } try{ useBuf(s,b64buf(DATA\[s.k])); }catch(e){ s.mt=3; } return; }
  var im=new Image(); im.onload=function(){ s.img=im; s.w=Math.min(im.naturalWidth,32); s.h=Math.min(im.naturalHeight,32); s.cols=1; s.mt=2; redrawAll(); }; im.onerror=function(){ if(s.tries<10){ s.tries++; setTimeout(function(){ loadSprite(s); },300*s.tries); } }; im.src=s.k;
 }
 function drawSprite(cv,s,x,y,scale){ if(!s.img||s.mt<2){ cv.style.display='none'; cv.sk=''; return; } var f=frameAt(s,performance.now()); if(cv.sk===s.k&&cv.fr===f&&cv.px===x&&cv.py===y) return; cv.style.display='block'; if(cv.width!==s.w) cv.width=s.w; if(cv.height!==s.h) cv.height=s.h; cv.style.width=s.w+'px'; cv.style.height=s.h+'px'; cv.style.left=x+'px'; cv.style.bottom=y+'px'; cv.style.transform=scale?'scale(0.75)':''; var g=cv.getContext('2d'); g.imageSmoothingEnabled=false; g.clearRect(0,0,s.w,s.h); var idx=f*s.dirs; g.drawImage(s.img,(idx%s.cols)*s.w,Math.floor(idx/s.cols)*s.h,s.w,s.h,0,0,s.w,s.h); cv.sk=s.k; cv.fr=f; cv.px=x; cv.py=y; }
 function placeSprite(cv,k,x,y){ if(!have\[k]){ cv.style.display='none'; cv.sk=''; return; } drawSprite(cv,sprite(k),x,y,false); }
 function redrawAll(){ drawGrid(); drawHand(); }
 function tick(){ if(!RUN) return; var now=performance.now(); for(var i=0;i<35;i++){ var cv=cells\[i].cv; if(!cv.sk||cells\[i].style.display==='none') continue; var s=SPR\[cv.sk]; if(s&&s.n>1) drawSprite(cv,s,cv.px,cv.py,false); } var hc=byId('hand').firstChild; if(hc&&hc.sk){ var hs=SPR\[hc.sk]; if(hs&&hs.n>1) drawSprite(hc,hs,hc.px,hc.py,hc.sc); } requestAnimationFrame(tick); }
 function startAnim(){ if(!RUN){ RUN=true; requestAnimationFrame(tick); } }
 function drawGrid(){
  var mx=maxRow(); row=clampNum(row,0,mx);
  for(var i=0;i<35;i++){
   var idx=row*5+i, e=L\[idx], c=cells\[i];
   if(!e){ c.style.display='none'; continue; }
   c.style.display='block';
   if(e.k){ c.sw.style.display='none'; placeSprite(c.cv,e.k,e.x,e.y); }
   else if(e.has){ c.cv.style.display='none'; c.cv.sk=''; c.sw.style.display='none'; }
   else { c.cv.style.display='none'; c.cv.sk=''; c.sw.style.display='block'; c.sw.style.background=e.c||'transparent'; }
   c.classList.toggle('hl',idx+1===sel);
  }
  var f=mx?row/mx:0; byId('thumb').style.top=(95+rnd(f*234))+'px';
  need();
 }
 var needT=0;
 function need(){ if(needT) return; needT=setTimeout(function(){ needT=0; var a=\[]; var lo=row*5, hi=Math.min(L.length,(row+7)*5); for(var i=lo;i<hi&&a.length<35;i++){ var e=L\[i]; if(!e||!e.has) continue; if((!e.k||!have\[e.k])&&!asked\[i+1]){ asked\[i+1]=1; a.push(i+1); } } if(a.length) topic({buildpage:'need',s:lseq,i:a.join(',')}); },20); }
 function iconsReady(s,j){ if(+s!==lseq) return; var a=null; try{ a=JSON.parse(dec(j)); }catch(e){ a=null; } if(!a||!a.length) return; for(var i=0;i<a.length;i++){ var r=a\[i], idx=(+r\[0])-1, k=r\[1]; if(okKey(k)){ have\[k]=1; var e=L\[idx]; if(e){ e.k=k; e.x=+r\[2]||0; e.y=+r\[3]||0; } } } drawGrid(); drawHand(); }
 function drawHand(){
  var h=byId('hand'), b=S.brush;
  if(!b){ h.innerHTML=''; return; }
  if(b.k&&okKey(b.k)){ have\[b.k]=1; var cv=h.firstChild; if(!cv||cv.tagName!=='CANVAS'){ h.innerHTML=''; cv=el('canvas'); h.appendChild(cv); } cv.sc=!b.t; drawSprite(cv,sprite(b.k),b.t?b.x:0,b.t?b.y:0,!b.t); return; }
  h.innerHTML=''; if(b.c){ var sw=el('div','sw'); sw.style.background=b.c; h.appendChild(sw); }
 }
 function drawDrop(){
  var d=byId('drop'); d.innerHTML=''; d.classList.toggle('on',dropOn); if(!dropOn) return;
  var n=S.cats.length; if(n>9) d.appendChild(el('div','a','left:66px;top:64px;width:118px;height:'+(12+n*20)+'px;box-sizing:border-box;border:10px solid transparent;border-image:url(bp_droplist.png) 10 fill repeat'));
  else { var big=n>=9; d.appendChild(el('div','a','left:66px;top:64px;width:118px;height:'+(big?192:172)+'px;background-image:url('+(big?'bp_droplist.png':'bp_droplist8.png')+')')); }
  for(var i=0;i<S.cats.length;i++){ (function(cn,i){ var cur=(cn===S.cat); var r=el('div','a'+(cur?' hl':''),'left:73px;top:'+(70+i*20)+'px;width:104px;height:20px;background-image:url(bp_row.png)'); var t=el('div','tx sm o','left:81px;top:'+(65+i*20)+'px;width:96px;height:18px'); d.appendChild(r); d.appendChild(t); paint(t,cn,cur?'#f98e36':'#e6f0ff');
   r.addEventListener('click',function(){ dropOn=false; drawDrop(); topic({buildpage:'cat',c:cn}); focusMap(); });
   r.addEventListener('mouseenter',function(){ hint('CATEGORY: '+cn); }); r.addEventListener('mouseleave',unhint); })(S.cats\[i],i); }
 }
 function drawPackDrop(){
  var d=byId('pdrop'); d.innerHTML=''; d.classList.toggle('on',pdropOn); if(!pdropOn) return;
  var ps=S.packs||\[]; var n=Math.max(1,ps.length);
  d.appendChild(el('div','a','left:66px;top:86px;width:118px;height:'+(12+n*20)+'px;box-sizing:border-box;border:10px solid transparent;border-image:url(bp_droplist.png) 10 fill repeat'));
  for(var i=0;i<ps.length;i++){ (function(pk,i){ var cur=(pk.id===S.pack); var r=el('div','a'+(cur?' hl':''),'left:73px;top:'+(92+i*20)+'px;width:104px;height:20px;background-image:url(bp_row.png)'); var t=el('div','tx sm o','left:81px;top:'+(87+i*20)+'px;width:96px;height:18px'); d.appendChild(r); d.appendChild(t); paint(t,pk.name,cur?'#f98e36':'#e6f0ff');
   r.addEventListener('click',function(){ pdropOn=false; drawPackDrop(); topic({buildpage:'pack',p:pk.id}); focusMap(); });
   r.addEventListener('mouseenter',function(){ hint('PACK: '+String(pk.full||pk.name).toUpperCase()); }); r.addEventListener('mouseleave',unhint); })(ps\[i],i); }
 }
 function setDrop(on){ on=!!on; if(on&&pdropOn){ pdropOn=false; drawPackDrop(); } if(on===dropOn) return; dropOn=on; drawDrop(); topic({buildpage:'drop',o:on?1:0}); }
 function setPackDrop(on){ on=!!on; if(on&&dropOn) setDrop(false); if(on===pdropOn) return; pdropOn=on; drawPackDrop(); }
 function closeDrop(){ dropOn=false; drawDrop(); pdropOn=false; drawPackDrop(); }
 function packLabel(){
  var ps=S.packs||\[];
  for(var i=0;i<ps.length;i++){ if(ps\[i].id===S.pack) return ps\[i].name; }
  return 'ALL PACKS';
 }
 function drawState(){
  setTool(S.tool); drawToggles(); drawHand();
  paint(byId('digitt'),String(S.size));
  paint(byId('dropt'),S.pick?'PICK WALL':S.cat);
  paint(byId('packt'),packLabel(),(S.pack&&S.pack!=='all')?'#f98e36':'#e6f0ff');
  var ed=S.ed||'default';
  paint(byId('edt'),EDLAB\[ed]||'ED:DEF',ed!=='default'?'#f98e36':'#b9c3cd');
  byId('sheetsb').classList.toggle('hl',!!S.sheets);
  if(S.filter&&S.filter.length) paint(byId('searcht'),S.filter,'#e6f0ff'); else paint(byId('searcht'),'SEARCH...','#78969f');
  paint(byId('dent'),'DENSITY '+S.den+'%'); paint(byId('gapt'),'GAP '+S.gap);
  if(dropOn) drawDrop();
  if(pdropOn) drawPackDrop();
 }
 function setState(j){ var o=null; try{ o=JSON.parse(dec(j)); }catch(e){ o=null; } if(!o) return; S=o; if(!S.tog) S.tog={}; if(!S.cats) S.cats=\[]; if(!S.packs) S.packs=\[]; if(!S.pack) S.pack='all'; if(!S.ed) S.ed='default'; drawState(); }
 function setDirty(d,u,r){ D={d:+d,u:+u,r:+r}; if(D.d>0) paint(byId('dirty'),'UNSAVED: '+D.d,'#f98e36'); else paint(byId('dirty'),'SAVED','#7f909f'); }
 function setCoord(x,y,z){ paint(byId('coord'),'X '+x+'  Y '+y+'  Z '+z); }
 function listBegin(s){ pend=\[]; }
 function listAdd(j){ if(!pend) pend=\[]; var a=null; try{ a=JSON.parse(dec(j)); }catch(e){ a=null; } if(a&&a.length){ for(var i=0;i<a.length;i++){ var r=a\[i], rk=r\[1], k=okKey(rk)?rk:''; pend.push({n:String(r\[0]),k:k,has:k?1:(rk===1?1:0),c:String(r\[2]||''),x:+r\[3]||0,y:+r\[4]||0}); } } }
 function listEnd(s,sl){ L=pend||\[]; pend=null; lseq=+s; sel=+sl; row=0; asked={}; drawGrid(); }
 function setGridSel(s,sl){ if(+s!==lseq) return; sel=+sl; drawGrid(); }
 function clampG(){ if(!B) return; G.x=clampNum(G.x,B.x0,B.x1-G.w); G.y=clampNum(G.y,B.y0,B.y1-G.h); }
 function layout(){ document.body.style.zoom=Z; applyCursor(); }
 function setGeom(x,y,w,h,z,bx0,by0,bx1,by1){ G={x:+x,y:+y,w:+w,h:+h}; Z=+z; B={x0:+bx0,y0:+by0,x1:+bx1,y1:+by1}; layout(); }
 var pending=false;
 function flush(){ pending=false; clampG(); ws({pos:G.x+','+G.y}); }
 function sched(){ if(!pending){ pending=true; requestAnimationFrame(flush); } }
 var drag=null;
 shell.addEventListener('pointerdown',function(e){ if(e.button!==0||!e.target.classList.contains('pan')) return; drag={sx:e.screenX,sy:e.screenY,x:G.x,y:G.y}; try{ shell.setPointerCapture(e.pointerId); }catch(err){} e.preventDefault(); });
 shell.addEventListener('pointermove',function(e){ if(!drag) return; G.x=drag.x+(e.screenX-drag.sx); G.y=drag.y+(e.screenY-drag.sy); clampG(); sched(); });
 shell.addEventListener('pointerup',function(e){ if(!drag) return; drag=null; flush(); topic({buildpage:'geom',x:G.x,y:G.y}); focusMap(); });
 function show(s){ shell.classList.remove('on'); void shell.offsetWidth; shell.classList.add('on'); shownSeq=+s; startAnim(); topic({buildpage:'shown',s:shownSeq}); }
 function hide(){ shell.classList.remove('on'); RUN=false; dropOn=false; drawDrop(); pdropOn=false; drawPackDrop(); }
 function boot(){ live=true; topic({buildpage:'ready'}); }
 Promise.all(\[document.fonts.load("8px po8"),document.fonts.load("16px monogram")]).then(fontsReady,fontsReady);
 if(window.BYOND){ boot(); } else { window.addEventListener('byond-ready',boot); }
 </script></body></html>
"}
