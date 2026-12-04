// Collection Log menu: quality-slot grid per category + a detail panel with withdraw-to-trade.

#define LOG_LAYER (FLY_LAYER + 3.87)
#define LOG_W 624
#define LOG_H 344
#define LOG_COLS 4
#define LOG_ROWS 3
#define LOG_CELL 60
#define LOG_PITCH_X 70
#define LOG_PITCH_Y 74
#define LOG_GX 18
#define LOG_GY 84

/atom/movable/shud/logbg
	layer = LOG_LAYER
	mouse_opacity = 2
	mouse_drag_pointer = MOUSE_INACTIVE_POINTER
	MouseDown(location, control, params)
		if(usr) usr.client.LogPanelStart(params)
	MouseDrag(over, src_loc, over_loc, src_ctrl, over_ctrl, params)
		if(usr) usr.client.LogPanelMove(params)
	MouseUp(location, control, params)
		if(usr) usr.client.LogPanelEnd()

/atom/movable/shud/logpic
	layer = LOG_LAYER + 0.3
	mouse_opacity = 0

/atom/movable/shud/logtext
	layer = LOG_LAYER + 0.6
	mouse_opacity = 0
	New()
		..()
		filters = filter(type="outline", size=1, color="#000000")

/atom/movable/shud/logbtn
	layer = LOG_LAYER + 0.6
	mouse_opacity = 2
	var/action
	var/arg
	var/atom/movable/shud/logtext/lbl
	MouseEntered(location, control, params)
		filters = filter(type="drop_shadow", x=0, y=0, size=2, color="#8be9ff")
	MouseExited(location, control, params)
		filters = null
	Click()
		if(usr) usr.client.LogButton(action, arg)

/atom/movable/shud/logslot
	layer = LOG_LAYER + 0.35
	mouse_opacity = 2
	var/matclass
	MouseEntered(location, control, params)
		filters = filter(type="drop_shadow", x=0, y=0, size=2, color="#8be9ff")
	MouseExited(location, control, params)
		filters = null
	Click()
		if(usr && matclass) usr.client.LogSlotClick(matclass)

/atom/movable/shud/logwidget          // pressable close X (presses, not just glows)
	parent_type = /atom/movable/shud/pressbtn
	layer = LOG_LAYER + 0.65
	mouse_opacity = 2
	DoAction()
		if(usr && usr.client) usr.client.LogButton(action, null)

client
	var/tmp
		logmenu_open = 0
		log_cat = "Ores"
		log_sel = ""
		log_scroll = 0
		log_wd_class = ""
		log_wd_quality = 0
		log_wd_amount = 1
		log_atx = 1
		log_aty = 1
		obj/LifeSkills/MaterialBuyer/log_buyer
		log_pan_x = 0
		log_pan_y = 0
		log_pan_mx = 0
		log_pan_my = 0
		log_pan_ox = 0
		log_pan_oy = 0
		log_pan_dragged = 0
		list/log_chrome
		list/log_tabbtns
		atom/movable/shud/panelholder/log_holder
		atom/movable/shud/panelholder/log_pagebox

client/proc/LOGput(atom/movable/o, dx, dyTop, h = 0)
	o.pixel_x = dx
	o.pixel_y = LOG_H - dyTop - h

client/proc/LogHolderSync()
	PanelMoveTo(log_holder, (log_atx - 1) * world.icon_size + log_pan_x, (log_aty - 1) * world.icon_size + log_pan_y)

client/proc/LogObj(path, chrome = 0)
	if(chrome)
		var/atom/movable/o = new path
		if(!log_chrome) log_chrome = list()
		log_chrome += o
		log_holder.vis_contents += o
		return o
	return PanelNew(log_pagebox, path)

client/proc/LogText(dx, dyTop, w, h, txt, chrome = 0, lay = 0.6)
	var/atom/movable/shud/logtext/T = LogObj(/atom/movable/shud/logtext, chrome)
	T.layer = LOG_LAYER + lay
	T.maptext_width = w
	T.maptext_height = h
	LOGput(T, dx, dyTop, h)
	T.maptext = txt
	return T

client/proc/LogBG(icon_file, dx, dyTop, h, lay = 0.15, chrome = 0)
	var/atom/movable/shud/logbg/o = LogObj(/atom/movable/shud/logbg, chrome)
	o.icon = icon_file
	o.layer = LOG_LAYER + lay
	LOGput(o, dx, dyTop, h)
	return o

// pbtn slices per button size
/proc/LogBtnIcon(w, h)
	if(w == 66 && h == 18) return 'HUD/log_btn_sm.png'
	if(w == 180 && h == 24) return 'HUD/log_btn_md.png'
	if(w == 96 && h == 24) return 'HUD/log_btn_no.png'
	if(w == 284 && h == 18) return 'HUD/log_row_btn.png'
	return null

client/proc/LogBtn(label, action, arg, dx, dyTop, w, h = 18, fill = null, tcol = "#8be9ff")
	var/atom/movable/shud/logbtn/b = LogObj(/atom/movable/shud/logbtn)
	var/ic = LogBtnIcon(w, h)
	b.icon = ic ? ic : AqCoverIcon(w, h)
	b.action = action
	b.arg = arg
	LOGput(b, dx, dyTop, h)
	LogText(dx, dyTop + round((h - 8) / 2) - 5, w, 14, "<center><span style=\"[LS_FONT_BODY]; color:[tcol]\">[label]</span></center>", 0, 0.62)   // maptext bottom-anchors, this centers the ink in h
	return b

client/proc/ToggleLogMenu()
	if(logmenu_open) CloseLogMenu()
	else OpenLogMenu()

client/proc/OpenLogMenu(obj/LifeSkills/MaterialBuyer/buyer = null)
	if(logmenu_open) CloseLogMenu()
	if(!mob) return
	CloseMenu()
	CloseInventory()
	CloseCharacterMenu()
	CloseSkillMenu()
	CloseTechMenu()
	CloseAcquireMenu()
	CloseStationMenu()
	CloseArcaneMenu()
	CloseArcaneAcquire(0)
	CloseLifeSkillsMenu()
	logmenu_open = 1
	log_buyer = buyer
	log_cat = "Ores"
	log_sel = ""
	log_scroll = 0

	var/list/vd = splittext("[view]", "x")
	var/vw = (vd.len >= 1) ? text2num(vd[1]) : 20
	var/vh = (vd.len >= 2) ? text2num(vd[2]) : 15
	if(isnull(vw)) vw = 20
	if(isnull(vh)) vh = 15
	var/mtw = round(LOG_W / world.icon_size); if(mtw * world.icon_size < LOG_W) mtw++
	var/mth = round(LOG_H / world.icon_size); if(mth * world.icon_size < LOG_H) mth++
	log_atx = max(1, round((vw - mtw) / 2) + 1)
	log_aty = max(1, round((vh - mth) / 2) + 1)
	log_pan_x = getPref("logPanX"); if(isnull(log_pan_x)) log_pan_x = 0
	log_pan_y = getPref("logPanY"); if(isnull(log_pan_y)) log_pan_y = 0
	var/list/b = LOGPanBounds()
	log_pan_x = clamp(log_pan_x, b[1], b[2])
	log_pan_y = clamp(log_pan_y, b[3], b[4])

	log_holder = PanelHolderNew(LOG_LAYER)
	LogHolderSync()
	log_pagebox = PanelHolderNew(LOG_LAYER)
	BuildLogChrome()
	log_holder.vis_contents += log_pagebox
	RefreshLogPage()
	screen += log_holder
	PanelFade(log_holder)

client/proc/CloseLogMenu()
	if(!logmenu_open && !log_chrome) return
	logmenu_open = 0
	log_buyer = null
	PanelRelease(log_pagebox)
	PanelRelease(log_holder)
	log_pagebox = null
	log_holder = null
	log_chrome = null
	log_tabbtns = null

client/proc/ResetLogHUD()
	CloseLogMenu()

// short tab labels so all ten categories fit one row
/proc/LogShortCat(cat)
	switch(cat)
		if("Monster Parts") return "PARTS"
	return uppertext(cat)

client/proc/BuildLogChrome()
	RegisterLifeMaterials()
	log_chrome = list()
	log_tabbtns = list()
	LogBG('HUD/tech_panel.png', 0, 0, LOG_H, 0, 1)
	var/atom/movable/shud/logpic/tp = LogObj(/atom/movable/shud/logpic, 1)
	tp.icon = 'HUD/tech_titleplate.png'
	tp.layer = LOG_LAYER + 0.3
	LOGput(tp, 212, 6, 32)
	LogText(212, 12, 200, 16, "<center><span style=\"[LS_FONT]; color:#ffffff\">[log_buyer ? "MATERIAL BUYER" : "COLLECTION LOG"]</span></center>", 1)
	var/atom/movable/shud/logwidget/X = LogObj(/atom/movable/shud/logwidget, 1)
	X.widget_kind = "cross"
	X.icon = 'HUD/ui_cross_1.png'
	X.action = "close"
	LOGput(X, 590, 12, 24)
	// category tabs
	var/tx = 18
	for(var/cat in LifeMatCategories)
		var/atom/movable/shud/logbtn/b = LogObj(/atom/movable/shud/logbtn, 1)
		b.icon = 'HUD/log_tab.png'
		b.action = "cat"
		b.arg = cat
		LOGput(b, tx, 44, 32)
		log_tabbtns[cat] = b
		var/atom/movable/shud/logtext/L = LogObj(/atom/movable/shud/logtext, 1)
		L.layer = LOG_LAYER + 0.62
		L.maptext_width = 58
		L.maptext_height = 16
		LOGput(L, tx, 50, 16)
		b.lbl = L
		tx += 60
	RefreshLogTabs()

client/proc/RefreshLogTabs()
	if(!log_tabbtns) return
	for(var/cat in log_tabbtns)
		var/atom/movable/shud/logbtn/b = log_tabbtns[cat]
		if(!b) continue
		var/sel = (cat == log_cat)
		b.icon = sel ? 'HUD/log_tab_on.png' : 'HUD/log_tab.png'
		if(b.lbl) b.lbl.maptext = "<center><span style=\"[LS_FONT]; color:[sel ? "#06283b" : "#cfe3f5"]\">[LogShortCat(cat)]</span></center>"

client/proc/RefreshLogPage()
	if(!log_pagebox) return
	PanelBegin(log_pagebox)
	LogPageBuild()
	PanelEnd(log_pagebox)

client/proc/LogPageBuild()
	if(!mob) return
	var/mob/M = mob
	RegisterLifeMaterials()
	var/list/mats = LifeMatsInCategory(log_cat)
	// mapping progress in this category
	var/mapped = 0
	for(var/mc in mats)
		if(M.MatLogLifetime(mc) > 0) mapped++
	if(log_buyer)
		LogText(18, 14, 220, 16, "<span style=\"[LS_FONT]; color:[LS_C_COST]\">BUDGET $[Commas(mob.MatSellRemaining())] TODAY</span>", 0)
	else
		LogText(18, 14, 180, 16, "<span style=\"[LS_FONT]; color:[LS_C_COST]\">[LogShortCat(log_cat)] [mapped] / [mats.len]</span>", 0)

	// slot grid - scrollable window of LOG_COLS*LOG_ROWS
	var/maxrows = round(mats.len / LOG_COLS); if(maxrows * LOG_COLS < mats.len) maxrows++
	var/maxscroll = max(0, maxrows - LOG_ROWS)
	log_scroll = clamp(log_scroll, 0, maxscroll)
	var/start = log_scroll * LOG_COLS
	var/shown = min(mats.len - start, LOG_COLS * LOG_ROWS)
	for(var/i = 1 to shown)
		var/mc = mats[start + i]
		var/col = (i - 1) % LOG_COLS
		var/row = round((i - 1) / LOG_COLS)
		var/x = LOG_GX + col * LOG_PITCH_X
		var/y = LOG_GY + row * LOG_PITCH_Y
		var/datum/matdef/d = LifeMatDef(mc)
		var/have = M.MatLogCount(mc)
		var/best = M.MatLogBest(mc)
		var/owned = M.MatLogLifetime(mc) > 0
		var/atom/movable/shud/logslot/s = LogObj(/atom/movable/shud/logslot)
		s.icon = owned ? 'HUD/log_slot.png' : 'HUD/log_slot_off.png'
		s.matclass = mc
		LOGput(s, x, y, LOG_CELL)
		if(owned && best)
			var/atom/movable/shud/logpic/rng = LogObj(/atom/movable/shud/logpic)
			rng.icon = 'HUD/log_ring.png'
			rng.color = QualityColor(best)
			rng.layer = LOG_LAYER + 0.4
			rng.mouse_opacity = 0
			LOGput(rng, x, y, LOG_CELL)
		var/atom/movable/shud/logpic/ic = LogObj(/atom/movable/shud/logpic)
		ic.icon = d ? StIcon16(d.icon, d.icon_state) : null
		ic.layer = LOG_LAYER + 0.45
		LOGput(ic, x + LOG_CELL / 2 - 8, y + 8, 16)
		if(!owned) ic.alpha = 60
		LogText(x, y + LOG_CELL - 26, LOG_CELL, 16, "<center><span style=\"[LS_FONT_BODY]; color:[owned ? "#ffffff" : LS_C_HINT]\">[owned ? "[d ? d.name : mc]" : "???"]</span></center>", 0, 0.5)
		if(owned)
			LogText(x, y + LOG_CELL - 14, LOG_CELL, 14, "<center><span style=\"[LS_FONT_BODY]; color:[LS_C_COST]\">[have]</span></center>", 0, 0.5)
	if(maxscroll > 0)
		LogText(LOG_GX, LOG_GY + LOG_ROWS * LOG_PITCH_Y - 12, 280, 14, "<span style=\"[LS_FONT_BODY]; color:[LS_C_HINT]\">scroll-wheel here - rows [log_scroll + 1]-[min(maxrows, log_scroll + LOG_ROWS)] / [maxrows]</span>", 0)

	// detail panel (right side, with breathing room from the grid)
	LogBG('HUD/log_detail.png', 302, 84, 246, 0.15, 0)
	if(log_wd_class)
		LogDrawWithdraw()
		return
	if(!log_sel || !(log_sel in mats))
		LogText(312, 190, 280, 40, "<center><span style=\"[LS_FONT_BODY]; color:[LS_C_HINT]\">Pick a material to inspect it.</span></center>", 0)
		return
	var/datum/matdef/sd = LifeMatDef(log_sel)
	var/atom/movable/shud/logpic/di = LogObj(/atom/movable/shud/logpic)
	di.icon = sd ? StIcon16(sd.icon, sd.icon_state) : null
	di.layer = LOG_LAYER + 0.45
	LOGput(di, 316, 98, 16)
	LogText(340, 96, 250, 18, "<span style=\"[LS_FONT]; color:#ffffff\">[sd ? sd.name : log_sel]</span>", 0)
	LogText(340, 118, 250, 14, "<span style=\"[LS_FONT_BODY]; color:[LS_C_HINT]\">[log_cat]</span>", 0)
	var/dy = 142
	LogText(316, dy, 240, 14, "<span style=\"[LS_FONT]; color:#8be9ff\">HELD - click to [log_buyer ? "sell" : "withdraw"]</span>", 0); dy += 20
	var/anyq = 0
	for(var/q = QUAL_LEGENDARY to QUAL_POOR step -1)
		var/n = M.MatLogCountQ(log_sel, q)
		if(n <= 0) continue
		anyq = 1
		var/atom/movable/shud/logbtn/wb = LogObj(/atom/movable/shud/logbtn)
		wb.icon = 'HUD/log_row_btn.png'
		wb.action = "wd_start"
		wb.arg = list(log_sel, q)
		LOGput(wb, 310, dy, 18)
		LogText(320, dy, 140, 14, "<span style=\"[LS_FONT_BODY]; color:[QualityColor(q)]\">[QualityName(q)]</span>", 0)
		LogText(426, dy, 160, 14, "<span style=\"[LS_FONT_BODY]; color:#ffffff; text-align:right\">x[n][log_buyer ? " &#183; $[Commas(LifeSellPrice(M, log_sel, q))] ea" : ""]  &gt;</span>", 0)
		dy += 22
	if(!anyq)
		LogText(316, dy, 260, 14, "<span style=\"[LS_FONT_BODY]; color:[LS_C_HINT]\">none held right now</span>", 0); dy += 22
	dy += 8
	LogText(316, dy, 160, 14, "<span style=\"[LS_FONT]; color:#8be9ff\">LIFETIME</span>", 0)
	LogText(446, dy, 140, 14, "<span style=\"[LS_FONT]; color:[LS_C_COST]; text-align:right\">[Commas(M.MatLogLifetime(log_sel))]</span>", 0); dy += 24
	LogText(316, dy, 160, 14, "<span style=\"[LS_FONT]; color:#8be9ff\">BEST QUALITY</span>", 0)
	var/bq = M.MatLogBest(log_sel)
	LogText(446, dy, 140, 14, "<span style=\"[LS_FONT]; color:[bq ? QualityColor(bq) : LS_C_HINT]; text-align:right\">[bq ? QualityName(bq) : "-"]</span>", 0)

// the withdraw quantity chooser, drawn into the detail panel
client/proc/LogDrawWithdraw()
	var/mob/M = mob
	if(!M) return
	var/held = M.MatLogCountQ(log_wd_class, log_wd_quality)
	if(held <= 0)
		log_wd_class = ""
		RefreshLogPage()
		return
	log_wd_amount = clamp(log_wd_amount, 1, held)
	var/datum/matdef/d = LifeMatDef(log_wd_class)
	LogText(316, 96, 284, 18, "<span style=\"[LS_FONT]; color:#ffffff\">[log_buyer ? "SELL" : "WITHDRAW"]</span>", 0)
	var/unit = log_buyer ? LifeSellPrice(mob, log_wd_class, log_wd_quality) : 0
	LogText(316, 118, 284, 16, "<span style=\"[LS_FONT_BODY]; color:[QualityColor(log_wd_quality)]\">[QualityName(log_wd_quality)] [d ? d.name : log_wd_class] &nbsp;-&nbsp; held [held][log_buyer ? " &nbsp;-&nbsp; $[Commas(unit)] ea" : ""]</span>", 0)
	if(log_buyer)
		LogText(316, 178, 272, 14, "<center><span style=\"[LS_FONT_BODY]; color:[LS_C_OK]\">= $[Commas(unit * log_wd_amount)]</span></center>", 0)
	// the amount itself is a button - click it to type an exact value
	var/atom/movable/shud/logbtn/amt = LogObj(/atom/movable/shud/logbtn)
	amt.action = "wd_type"
	amt.maptext_width = 284
	amt.maptext_height = 32
	amt.maptext = "<center><span style=\"font-family:'monogram'; font-size:24pt; color:[LS_C_COST]\">[log_wd_amount]</span></center>"
	LOGput(amt, 310, 146, 32)
	// steppers
	LogBtn("-10", "wd_adj", -10, 310, 186, 66)
	LogBtn("-1",  "wd_adj", -1,  382, 186, 66)
	LogBtn("+1",  "wd_adj", 1,   454, 186, 66)
	LogBtn("+10", "wd_adj", 10,  526, 186, 66)
	// presets
	LogBtn("1",   "wd_set", 1,    310, 210, 66)
	LogBtn("10",  "wd_set", 10,   382, 210, 66)
	LogBtn("100", "wd_set", 100,  454, 210, 66)
	LogBtn("MAX", "wd_set", held, 526, 210, 66)
	// confirm / cancel
	LogBtn(log_buyer ? "SELL" : "WITHDRAW", "wd_ok", null, 310, 244, 180, 24, null, "#78eb78")
	LogBtn("CANCEL", "wd_cancel", null, 496, 244, 96, 24, null, "#ff6464")

// consumed-flag dispatch off the global client/MouseWheel chain (CharacterMenu.dm)
client/proc/LogWheelScroll(delta_y)
	if(!logmenu_open) return 0
	log_scroll += (delta_y > 0 ? -1 : 1)   // wheel up = earlier rows
	RefreshLogPage()                        // re-clamps log_scroll
	return 1

client/proc/LogSlotClick(mc)
	if(!logmenu_open) return
	log_sel = mc
	log_wd_class = ""
	RefreshLogPage()

client/proc/LogButton(action, arg)
	if(!logmenu_open) return
	switch(action)
		if("close")
			CloseLogMenu()
		if("cat")
			log_cat = arg
			log_sel = ""
			log_scroll = 0
			log_wd_class = ""
			RefreshLogTabs()
			RefreshLogPage()
		if("wd_start")
			if(islist(arg))
				var/list/wl = arg
				if(wl.len >= 2)
					log_wd_class = wl[1]
					log_wd_quality = wl[2]
					log_wd_amount = 1
					RefreshLogPage()
		if("wd_adj")
			log_wd_amount += arg
			RefreshLogPage()
		if("wd_type")
			spawn()
				var/n = mob.HUDNumPrompt("ENTER AMOUNT", log_wd_amount)
				if(isnull(n) || !logmenu_open || !log_wd_class) return
				log_wd_amount = round(n)
				RefreshLogPage()   // LogDrawWithdraw clamps to 1..held
		if("wd_set")
			log_wd_amount = arg
			RefreshLogPage()
		if("wd_ok")
			if(mob && log_wd_class)
				if(log_buyer)
					if(get_dist(mob, log_buyer) > 3)
						mob << "You've wandered from the buyer."
						CloseLogMenu()
						return
					mob.DoLogSell(log_wd_class, log_wd_quality, log_wd_amount)
				else
					mob.DoLogWithdraw(log_wd_class, log_wd_quality, log_wd_amount)
				log_wd_class = ""
				RefreshLogPage()
		if("wd_cancel")
			log_wd_class = ""
			RefreshLogPage()

// pull `amount` of a material quality out of the log as a tradeable ground stack; pickup re-deposits it
mob/proc/DoLogWithdraw(matclass, quality, amount)
	if(!matclass || amount <= 0) return
	quality = QualityClamp(quality)
	var/datum/matdef/d = LifeMatDef(matclass)
	if(!d) return
	amount = min(amount, MatLogCountQ(matclass, quality), INV_STACK_MAX)
	var/taken = MatLogTakeQ(matclass, quality, amount)
	if(taken <= 0) return
	var/turf/T = get_step(src, dir)
	var/obj/Items/Material/w = new d.mtype (T ? T : loc)
	w.CraftQuality = quality
	w.TotalStack = taken
	w.suffix = "[taken]"
	if(quality != QUAL_NORMAL) w.name = "[QualityName(quality)] [w.name]"
	src << "<font color=#78eb78>You set down [taken]x [w.name] to trade. Anyone who picks it up banks it in their log.</font>"

client/proc/LOGPanBounds()
	var/list/vd = splittext("[view]", "x")
	var/vw = (vd.len >= 1) ? text2num(vd[1]) : 20
	var/vh = (vd.len >= 2) ? text2num(vd[2]) : 15
	var/bx = (log_atx - 1) * world.icon_size
	var/by = (log_aty - 1) * world.icon_size
	var/minx = -bx; if(minx > 0) minx = 0
	var/maxx = vw * world.icon_size - LOG_W - bx; if(maxx < 0) maxx = 0
	var/miny = -by; if(miny > 0) miny = 0
	var/maxy = vh * world.icon_size - LOG_H - by; if(maxy < 0) maxy = 0
	return list(minx, maxx, miny, maxy)

client/proc/LogPanelStart(params)
	log_pan_dragged = 0
	var/list/m = MouseAbs(params)
	if(!m) return
	log_pan_mx = m[1]; log_pan_my = m[2]
	log_pan_ox = log_pan_x; log_pan_oy = log_pan_y

client/proc/LogPanelMove(params)
	if(!logmenu_open) return
	var/list/m = MouseAbs(params)
	if(!m) return
	var/list/b = LOGPanBounds()
	var/wantx = clamp(log_pan_ox + (m[1] - log_pan_mx), b[1], b[2])
	var/wanty = clamp(log_pan_oy + (m[2] - log_pan_my), b[3], b[4])
	var/dx = wantx - log_pan_x
	var/dy = wanty - log_pan_y
	if(!dx && !dy) return
	log_pan_x = wantx; log_pan_y = wanty
	log_pan_dragged = 1
	LogHolderSync()

client/proc/LogPanelEnd()
	if(!log_pan_dragged) return
	log_pan_dragged = 0
	setPref("logPanX", log_pan_x)
	setPref("logPanY", log_pan_y)
