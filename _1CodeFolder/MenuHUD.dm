// Menu HUD. CollectMenuVerbs() removes Other/Utility verbs from the verbs list
#define MHUD_LAYER (FLY_LAYER+3)
#define MHUD_PRESS_STEP 1
#define MHUD_PAGE1_ROWS 3        // page 1 reserves the bottom for the FPS row + Audio switch + CHAT toggles
#define MHUD_FULL_ROWS 8         // later pages have no fixed footer, so they fill the panel
#define MHUD_PAGE1_SIZE (MHUD_PAGE1_ROWS * 2)
#define MHUD_FULL_SIZE (MHUD_FULL_ROWS * 2)
#define MHUD_PANEL_W 336
#define MHUD_PANEL_H 256
#define SKMENU_PANEL_H 288
#define MHUD_COL1_X -140
#define MHUD_COL2_X 22
// monogram's native grid is 16px = 12pt, other sizes degrade pixel fonts
#define MHUD_FONT "font-family:'monogram'; font-size:12pt"

// referencing the font here bundles it into the rsc for maptext
/var/MHUD_FONT_RESOURCE = 'HUD/monogram.ttf'

// verbs kept out of the Options menu. The verbs stay typeable
/var/list/MENU_VERB_EXCLUDE = list("OOC", "Say", "Emote", "Think", "Whisper", \
	"Clear Skill Shortcut", "Ping", "Set Skill Shortcuts", "Toggle Channels", \
	"Access Enchantment", "Access Technology", "Acquire Knowledge", "Acquire Skills", "Change Client FPS", \
	"Signature Check", "Technology")

// stripped from the mob entirely, handled by the Character menu or other UI now
/var/list/MENU_VERB_REMOVE = list("Change Pronouns", "Character Sheet", "Enable Old Zanzoken", \
	"View Current Passives", "Toggle Pronouns", "Skill Descriptions", "Set Catchline", "Hide Information")

/var/list/ROWHIT_ICONS = list('HUD/rowhit_016.png', 'HUD/rowhit_032.png', 'HUD/rowhit_048.png', 'HUD/rowhit_064.png', 'HUD/rowhit_080.png', 'HUD/rowhit_096.png', 'HUD/rowhit_112.png', 'HUD/rowhit_128.png', 'HUD/rowhit_144.png', 'HUD/rowhit_160.png', 'HUD/rowhit_176.png', 'HUD/rowhit_192.png', 'HUD/rowhit_208.png', 'HUD/rowhit_224.png', 'HUD/rowhit_240.png', 'HUD/rowhit_256.png', 'HUD/rowhit_272.png', 'HUD/rowhit_288.png', 'HUD/rowhit_304.png', 'HUD/rowhit_320.png', 'HUD/rowhit_336.png', 'HUD/rowhit_352.png', 'HUD/rowhit_368.png', 'HUD/rowhit_384.png')

/proc/RowHitIndex(px)
	var/i = round((px + 15) / 16)
	if(i < 1) i = 1
	else if(i > ROWHIT_ICONS.len) i = ROWHIT_ICONS.len
	return i

/proc/RowHitIcon(px)
	return ROWHIT_ICONS[RowHitIndex(px)]

/proc/RowHitW(px)
	return RowHitIndex(px) * 16

mob/var/tmp/list/hud_menu_verbs
mob/var/tmp/list/hud_customize_verbs

/datum/__verbmeta_compile_helper/var/hidden

client/Click(atom/A, location, control, params)
	if(params && findtext(params, "right=1"))
		if(istype(A, /atom/movable/shud) || istype(A, /atom/movable/gameui_piece))
			return ..()
		var/list/cands = RightClickCandidates(RightClickTurf(A, location), A)
		if(cands.len > 1)
			ShowStackPicker(cands)
			return
		RightClickOpen(cands.len ? cands[1] : null)
		return
	if(DismissPopupsOutside(A)) return
	return ..()

client/proc/DismissPopupsOutside(atom/A)
	. = 0
	var/in_buffdesc = (buffdesc_objs && (A in buffdesc_objs))
	if(buffdesc_objs && !in_buffdesc)
		CloseBuffPassDesc()
		. = 1
	if(skinfo_objs && !in_buffdesc && !(A in skinfo_objs))
		CloseSkillInfo()
		. = 1
	var/in_gearpass = (cmenu_gearpass_objs && (A in cmenu_gearpass_objs))
	if(cmenu_gearpass_objs && !in_gearpass)
		HideGearPassiveInfo()
		. = 1
	if(cmenu_desc_objs && !in_gearpass && !(A in cmenu_desc_objs))
		HideDescPanel()
		. = 1
	if(inv_desc_objs && !(A in inv_desc_objs))
		HideItemDesc()
		. = 1
	if(craft_desc_objs && !(A in craft_desc_objs))
		HideCraftDesc()
		. = 1
	if(debuff_panel_objs && !(A in debuff_panel_objs))
		HideDebuffPanel()
		. = 1
	if(stack_panel_objs && !(A in stack_panel_objs))
		HideStackPicker()
		. = 1
	if(player_panel_objs || admin_panel_objs || atom_panel_objs)
		var/list/dock = list()
		if(player_panel_objs) dock += player_panel_objs
		if(admin_panel_objs) dock += admin_panel_objs
		if(atom_panel_objs) dock += atom_panel_objs
		if(!(A in dock))
			HidePlayerPanel()
			HideAtomPanel()
			. = 1

mob/proc/CollectMenuVerbs()
	hud_menu_verbs = list()
	hud_customize_verbs = list()
	CollectMenuVerbsFrom(verbs, TRUE)              // own verbs (allowed to strip MENU_VERB_REMOVE)
	if(client) CollectMenuVerbsFrom(client.verbs, FALSE)
	for(var/obj/o in contents)
		if(istype(o, /obj/Skills)) continue   // skills are hotbar/keybind-driven
		CollectMenuVerbsFrom(o.verbs, FALSE)

mob/proc/CollectMenuVerbsFrom(list/vlist, can_remove)
	if(!vlist) return
	var/list/toremove = list()   // strip after the loop
	for(var/p in vlist)
		if(!p) continue
		if(p:category != "Other" && p:category != "Utility") continue
		var/pn = "[p:name]"
		if(can_remove && (pn in MENU_VERB_REMOVE))
			toremove += p
			continue
		if(pn in MENU_VERB_EXCLUDE) continue
		// these go to the Character menu's Customization tab instead of Options
		var/is_cust = (pn == "Hair" || pn == "Clothes" || pn == "Reset Overlays" || pn == "Reset Appearance" || findtext(pn, "Customize"))
		var/list/target = is_cust ? hud_customize_verbs : hud_menu_verbs
		if(p in target) continue   // guard against dupes
		var/inserted = FALSE
		for(var/i = 1 to target.len)
			var/q = target[i]
			if(sorttext("[p:name]", "[q:name]") == 1)
				target.Insert(i, p)
				inserted = TRUE
				break
		if(!inserted)
			target += p
	for(var/v in toremove)
		vlist -= v

// shared top-bar button (gear=Options, backpack=Inventory), glyph and id set
// per instance
/atom/movable/shud/menubtn
	icon = 'HUD/ui_slot_available.png'
	mouse_opacity = 1
	layer = MHUD_LAYER
	var/atom/movable/shud/orbpart/glyph
	var/btn_id = "options"
	var/atom/movable/shud/menulabel/label
	New(glyph_icon = 'HUD/ui_icon_gear.png')
		..()
		glyph = new
		glyph.icon = glyph_icon
		glyph.pixel_x = 8
		glyph.pixel_y = 8
		// above the button face at rest, drops below the translucent Unavailable
		// face when the panel opens so it dims with the button
		glyph.layer = MHUD_LAYER + 0.01
		vis_contents += glyph
	Del()
		if(glyph)
			vis_contents -= glyph
			del glyph
		if(label)
			vis_contents -= label
			del label
		..()
	proc/SetGlyphDimmed(dimmed)
		if(glyph)
			glyph.layer = MHUD_LAYER + (dimmed ? -0.01 : 0.01)
	MouseEntered(location, control, params)
		usr?.client?.BtnHover(src, TRUE)
	MouseExited(location, control, params)
		usr?.client?.BtnHover(src, FALSE)
	Click()
		switch(btn_id)
			if("options")
				usr?.client?.ToggleOptionsMenu()
			if("inventory")
				usr?.client?.ToggleInventory()
			if("character")
				usr?.client?.ToggleCharacterMenu()
			if("skills")
				usr?.client?.ToggleSkillMenu()
			if("tech")
				usr?.client?.ToggleTechMenu()
			if("acquire")
				usr?.client?.ToggleAcquireMenu()
			if("lifeskills")
				usr?.client?.ToggleLifeSkillsMenu()
			if("arcane")
				usr?.client?.ToggleArcaneMenu()
			if("admin")
				usr?.client?.AdminPageToggle()


/atom/movable/shud/menulabel
	layer = MHUD_LAYER + 0.1
	alpha = 0
	maptext_width = 64
	maptext_height = 20
	New()
		..()
		filters = filter(type="outline", size=1, color="#000000")
	proc/SetText(t)
		maptext = "<center><span style=\"[MHUD_FONT]; color:#ffffff\">[t]</span></center>"

/atom/movable/shud/menupanel
	icon = 'HUD/ui_panel_options.png'
	layer = MHUD_LAYER + 0.2
	mouse_opacity = 2 // block clicks from reaching the map under the menu

/atom/movable/shud/menupanel/draggable
	mouse_drag_pointer = MOUSE_INACTIVE_POINTER
	MouseDown(location, control, params)
		if(usr) usr.client.PanelDragStart(src, params)
	MouseDrag(over_object, src_location, over_location, src_control, over_control, params)
		if(usr) usr.client.PanelDragMove(params)
	MouseUp(location, control, params)
		if(usr) usr.client.PanelDragEnd()

/atom/movable/shud/menupanel/draggable/skills
	icon = 'HUD/ui_panel_skills.png'

/atom/movable/shud/menutext
	layer = MHUD_LAYER + 0.4
	New()
		..()
		filters = filter(type="outline", size=1, color="#000000")

// chrome button (cross/arrows), plays a large > medium >small press animation
// and only runs its action once the press has fully played
/atom/movable/shud/pressbtn
	mouse_opacity = 1
	var/action
	var/widget_kind = "cross" // "cross" | "arrow_left" | "arrow_right"
	var/tmp/pressing = FALSE
	proc/DoAction()
		return
	proc/PressFrames()
		switch(widget_kind)
			if("arrow_left")
				return list('HUD/ui_arrow_left_1.png', 'HUD/ui_arrow_left_2.png', 'HUD/ui_arrow_left_3.png')
			if("arrow_right")
				return list('HUD/ui_arrow_right_1.png', 'HUD/ui_arrow_right_2.png', 'HUD/ui_arrow_right_3.png')
			else
				return list('HUD/ui_cross_1.png', 'HUD/ui_cross_2.png', 'HUD/ui_cross_3.png')
	Click()
		if(pressing) return
		pressing = TRUE
		var/list/f = PressFrames()
		icon = f[2]
		sleep(MHUD_PRESS_STEP)
		icon = f[3]
		sleep(MHUD_PRESS_STEP)
		var/closes = (action == "close")
		if(usr && usr.client)
			DoAction()
		if(!closes)
			icon = f[1]
			pressing = FALSE

client
	var/tmp
		menu_open = null // menu id string or null, one menu at a time
		menu_page = 1
		list/menu_objs
		list/menu_entry_objs
		atom/movable/shud/menubtn/btn_options
		atom/movable/shud/menulabel/btn_options_label
		atom/movable/shud/menutext/menu_pagetext
		// draggable-panel state
		pan_active = null
		pan_dragged = FALSE
		pan_drag_mx = 0
		pan_drag_my = 0
		pan_drag_ox = 0
		pan_drag_oy = 0
		pan_bminx = 0
		pan_bmaxx = 0
		pan_bminy = 0
		pan_bmaxy = 0
		opt_pan_x = 0
		opt_pan_y = 0
		inv_pan_x = 0
		inv_pan_y = 0
		sk_pan_x = 0
		sk_pan_y = 0
		desc_pan_x = 0
		desc_pan_y = 0

// called from ClearSkillHUD, the button objects are deleted with shud_parts
client/proc/ResetMenuHUD()
	CloseMenu()
	btn_options = null
	btn_options_label = null

// hover highlight, dims while that button's own panel is open
client/proc/BtnHover(atom/movable/shud/menubtn/b, over)
	if(!b) return
	var/active = (b.btn_id == "options" && menu_open == "options") || (b.btn_id == "inventory" && inv_open) || (b.btn_id == "character" && cmenu_open) || (b.btn_id == "skills" && skmenu_open) || (b.btn_id == "tech" && tmenu_open) || (b.btn_id == "acquire" && aqmenu_open) || (b.btn_id == "lifeskills" && lsmenu_open) || (b.btn_id == "arcane" && armenu_open) || (b.btn_id == "admin" && adminpage_open)
	if(active)
		b.icon = 'HUD/ui_slot_unavailable.png'
		if(b.label) b.label.alpha = 0
		return
	b.icon = over ? 'HUD/ui_slot_selected.png' : 'HUD/ui_slot_available.png'
	if(b.label) b.label.alpha = over ? 255 : 0

client/proc/ToggleOptionsMenu()
	if(gameui && gameui.open && gameui.screen && gameui.screen.id == "options")
		gameui.Close()
	else
		GameUIOptionsOpen()


client/proc/CloseMenu()
	menu_open = null
	if(menu_entry_objs)
		while(menu_entry_objs.len)
			var/atom/movable/o = menu_entry_objs[menu_entry_objs.len]
			menu_entry_objs.len--
			screen -= o
			del o
		menu_entry_objs = null
	if(menu_objs)
		while(menu_objs.len)
			var/atom/movable/o = menu_objs[menu_objs.len]
			menu_objs.len--
			screen -= o
			del o
		menu_objs = null
	menu_pagetext = null
	if(btn_options)
		btn_options.icon = 'HUD/ui_slot_available.png'
		btn_options.SetGlyphDimmed(FALSE)

client/proc/KineticEntrance(list/objs, time = 3)
	if(!objs || !objs.len) return
	var/list/snap = objs.Copy()
	var/list/atgt = list()
	for(var/atom/movable/o in snap)
		atgt[o] = o.alpha
		o.alpha = 0
	spawn(1)
		for(var/atom/movable/o in snap)
			if(o) animate(o, alpha = atgt[o], time = time, easing = SINE_EASING)

/atom/movable/shud/proc/PanelReuse()
	return

/atom/movable/shud/panelholder
	mouse_opacity = 0
	var/tmp/list/pool
	var/tmp/list/cursor
	var/tmp/list/shown
	var/tmp/list/birth

client/proc/PanelHolderNew(lay)
	var/atom/movable/shud/panelholder/H = new
	H.layer = lay
	return H

client/proc/PanelMoveTo(atom/movable/H, ax, ay)
	if(!H) return
	var/axp = ((ax % world.icon_size) + world.icon_size) % world.icon_size
	var/ayp = ((ay % world.icon_size) + world.icon_size) % world.icon_size
	var/sl = "[1 + (ax - axp) / world.icon_size]:[axp],[1 + (ay - ayp) / world.icon_size]:[ayp]"
	if(H.screen_loc != sl) H.screen_loc = sl

client/proc/PanelFade(atom/movable/H, time = 3)
	if(!H) return
	H.alpha = 0
	spawn(1)
		if(H) animate(H, alpha = 255, time = time, easing = SINE_EASING)

client/proc/PanelRelease(atom/movable/H)
	if(!H) return
	H.vis_contents.Cut()
	screen -= H

client/proc/PanelBegin(atom/movable/shud/panelholder/H)
	if(H) H.cursor = list()

client/proc/PanelNew(atom/movable/shud/panelholder/H, path)
	if(!H.pool)
		H.pool = list()
		H.shown = list()
		H.birth = list()
		if(!H.cursor) H.cursor = list()
	var/list/L = H.pool[path]
	if(!L)
		L = list()
		H.pool += path
		H.pool[path] = L
	var/i = H.cursor[path] ? H.cursor[path] + 1 : 1
	if(i == 1) H.cursor += path
	H.cursor[path] = i
	var/atom/movable/o
	if(i <= L.len)
		o = L[i]
		o.appearance = H.birth[o]
		if(istype(o, /atom/movable/shud))
			var/atom/movable/shud/so = o
			so.PanelReuse()
	else
		o = new path
		L += o
		H.birth += o
		H.birth[o] = o.appearance
	if(!H.shown[o])
		H.shown += o
		H.shown[o] = 1
		H.vis_contents += o
	return o

client/proc/PanelEnd(atom/movable/shud/panelholder/H)
	if(!H || !H.pool) return
	for(var/path in H.pool)
		var/list/L = H.pool[path]
		var/n = H.cursor[path] ? H.cursor[path] : 0
		for(var/i = n + 1 to L.len)
			var/atom/movable/o = L[i]
			if(H.shown[o])
				H.shown -= o
				H.vis_contents -= o

client/proc/PanAxis(part, d)
	var/list/p = splittext(part, ":")
	var/apx
	var/pix
	if(p.len >= 2)
		var/base = text2num(p[1])
		if(isnull(base))
			return "[p[1]]:[text2num(p[2]) + d]"          
		apx = (base - 1) * world.icon_size + text2num(p[2]) + d        
		pix = ((apx % world.icon_size) + world.icon_size) % world.icon_size
		return "[(apx - pix) / world.icon_size + 1]:[pix]"
	var/num = text2num(part)
	if(isnull(num)) return "[part]:[d]"                   
	apx = (num - 1) * world.icon_size + d
	pix = ((apx % world.icon_size) + world.icon_size) % world.icon_size
	return "[(apx - pix) / world.icon_size + 1]:[pix]"

client/proc/PanLoc(sl, dpx, dpy)
	if(!sl) return sl
	var/list/cm = splittext(sl, ",")
	if(cm.len < 2) return sl
	return "[PanAxis(cm[1], dpx)],[PanAxis(cm[2], dpy)]"

client/proc/PanShift(list/objs, dpx, dpy)
	if((!dpx && !dpy) || !objs) return
	for(var/atom/movable/o in objs)
		if(o.screen_loc) o.screen_loc = PanLoc(o.screen_loc, dpx, dpy)

client/proc/PanBounds(menu, atom/movable/panel)
	var/list/vd = splittext("[view]", "x")
	var/vw = (vd.len >= 1) ? text2num(vd[1]) : 20
	var/vh = (vd.len >= 2) ? text2num(vd[2]) : 15
	var/vwpx = vw * world.icon_size
	var/vhpx = vh * world.icon_size
	var/W = 32
	var/H = 32
	var/bx = 0   // panel default bottom-left, absolute px
	var/by = 0
	switch(menu)
		if("options")                       // centered panel, 336x256
			W = MHUD_PANEL_W
			H = MHUD_PANEL_H
			bx = vwpx / 2 - W / 2
			by = vhpx / 2 - H / 2
		if("skills")
			W = MHUD_PANEL_W
			H = SKMENU_PANEL_H
			bx = vwpx / 2 - W / 2
			by = vhpx / 2 - H / 2
		if("inventory")                     // X tile-anchored at InvXLoc(-144)=6, Y at CENTER:-160
			if(panel && panel.icon)
				var/icon/ic = icon(panel.icon)
				W = ic.Width()
				H = ic.Height()
			bx = 6
			by = vhpx / 2 - 160
		if("invdesc")                       // item-desc popup: X at InvXLoc(152)=302, Y at CENTER:-150
			if(panel && panel.icon)
				var/icon/ic = icon(panel.icon)
				W = ic.Width()
				H = ic.Height()
			bx = 302
			by = vhpx / 2 - 200
		if("geardesc")                      // character-menu gear popup: CMloc(120, 32+H)
			if(panel && panel.icon)
				var/icon/ic = icon(panel.icon)
				W = ic.Width()
				H = ic.Height()
			bx = (cm_atx - 1) * world.icon_size + 120 + cm_pan_x
			by = (cm_aty - 1) * world.icon_size + (CMENU_H - 32 - H) + cm_pan_y
	var/M = 20
	var/minx = -bx + M
	if(minx > 0) minx = 0
	var/maxx = vwpx - W - bx - M
	if(maxx < 0) maxx = 0
	var/miny = -by + M
	if(miny > 0) miny = 0
	var/maxy = vhpx - H - by - M
	if(maxy < 0) maxy = 0
	return list(minx, maxx, miny, maxy)

client/proc/PanelDragStart(atom/movable/panel, params)
	pan_active = null
	if(istype(panel, /atom/movable/shud/invdescpanel)) pan_active = "invdesc"   // the item-desc popup, by type
	else if(istype(panel, /atom/movable/shud/cmdesc)) pan_active = "geardesc"    // character-menu gear popup
	else if(menu_open == "options") pan_active = "options"
	else if(inv_open) pan_active = "inventory"
	else if(skmenu_open) pan_active = "skills"
	if(!pan_active) return
	pan_dragged = FALSE
	var/list/m = MouseAbs(params)
	if(!m)
		pan_active = null
		return
	pan_drag_mx = m[1]
	pan_drag_my = m[2]
	switch(pan_active)
		if("options")
			pan_drag_ox = opt_pan_x
			pan_drag_oy = opt_pan_y
		if("inventory")
			pan_drag_ox = inv_pan_x
			pan_drag_oy = inv_pan_y
		if("skills")
			pan_drag_ox = sk_pan_x
			pan_drag_oy = sk_pan_y
		if("invdesc")
			pan_drag_ox = desc_pan_x
			pan_drag_oy = desc_pan_y
		if("geardesc")
			pan_drag_ox = gd_pan_x
			pan_drag_oy = gd_pan_y
	var/list/b = PanBounds(pan_active, panel)
	pan_bminx = b[1]
	pan_bmaxx = b[2]
	pan_bminy = b[3]
	pan_bmaxy = b[4]

client/proc/PanelDragMove(params)
	if(!pan_active) return
	var/list/m = MouseAbs(params)
	if(!m) return
	var/wantx = clamp(pan_drag_ox + (m[1] - pan_drag_mx), pan_bminx, pan_bmaxx)
	var/wanty = clamp(pan_drag_oy + (m[2] - pan_drag_my), pan_bminy, pan_bmaxy)
	var/cx = 0
	var/cy = 0
	switch(pan_active)
		if("options")
			cx = opt_pan_x
			cy = opt_pan_y
		if("inventory")
			cx = inv_pan_x
			cy = inv_pan_y
		if("skills")
			cx = sk_pan_x
			cy = sk_pan_y
		if("invdesc")
			cx = desc_pan_x
			cy = desc_pan_y
		if("geardesc")
			cx = gd_pan_x
			cy = gd_pan_y
	var/dx = wantx - cx
	var/dy = wanty - cy
	if(!dx && !dy) return
	pan_dragged = TRUE
	switch(pan_active)
		if("options")
			opt_pan_x = wantx
			opt_pan_y = wanty
			PanShift(menu_objs, dx, dy)
			PanShift(menu_entry_objs, dx, dy)
		if("inventory")
			inv_pan_x = wantx
			inv_pan_y = wanty
			InvHolderSync()
		if("skills")
			sk_pan_x = wantx
			sk_pan_y = wanty
			PanShift(skmenu_objs, dx, dy)        // skmenu_objs already contains the tabs
			PanShift(skmenu_icon_objs, dx, dy)
		if("invdesc")
			desc_pan_x = wantx
			desc_pan_y = wanty
			InvDescSync()
		if("geardesc")
			gd_pan_x = wantx
			gd_pan_y = wanty
			if(cm_descbox)
				cm_descbox.pixel_x = gd_pan_x
				cm_descbox.pixel_y = gd_pan_y

client/proc/PanelDragEnd()
	if(!pan_active) return
	if(pan_dragged)
		switch(pan_active)
			if("options")
				setPref("optPanX", opt_pan_x)
				setPref("optPanY", opt_pan_y)
			if("inventory")
				setPref("invPanX", inv_pan_x)
				setPref("invPanY", inv_pan_y)
			if("skills")
				setPref("skPanX", sk_pan_x)
				setPref("skPanY", sk_pan_y)
			if("invdesc")
				setPref("descPanX", desc_pan_x)
				setPref("descPanY", desc_pan_y)
			if("geardesc")
				setPref("gdPanX", gd_pan_x)
				setPref("gdPanY", gd_pan_y)
	pan_active = null
	pan_dragged = FALSE

