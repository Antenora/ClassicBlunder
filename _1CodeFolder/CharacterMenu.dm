#define CMENU_W 624

#define CMENU_H 344

#define CMENU_FONT "font-family:'monogram'; font-size:12pt"

#define CMENU_LAYER (FLY_LAYER + 3.6)

/var/list/CUSTOM_DESC = list(
	"Hair" = "Choose a built-in hairstyle",
	"Clothes" = "Choose built-in clothing",
	"Customize" = "Blasts, auras & charge effects",
	"Customize: Hair" = "Upload a custom hair sprite",
	"Customize: Hair Details" = "Hair underlay & overlay offset",
	"Customize: Icon" = "Replace your body sprite",
	"Customize: Forms" = "Per-transformation looks",
	"Customize: Ki Charge" = "Charge-up effect",
	"Customize: Skills" = "Skill icons, messages & looks",
	"Customize: PU Charging" = "Custom power-up line",
	"Customize: Buff Portraits" = "Set portrait tags for your buffs",
	"Customize: Energy Colors" = "Main, core & glow per energy skill"
)

/var/list/CUST_SPRITE_CFG = list(
	"Customize: Hair" = list("spr" = "Hair_Base", "col" = "Hair_Color", "ox" = "HairX", "oy" = "HairY", "apply" = "hair"),
	"Customize: Hair Details" = list("spr" = "Hair_Base", "ox" = "HairX", "oy" = "HairY", "apply" = "hair"),
	"Customize: Icon" = list("spr" = "icon", "ox" = "pixel_x", "oy" = "pixel_y", "apply" = "icon", "posoffset" = 1)
)

/var/list/CUST_ITEM_CFG = list("spr" = "EquipIcon", "ox" = "pixel_x", "oy" = "pixel_y", "col" = "color", "apply" = "item")

/proc/IsCustomizableItem(obj/Items/it)
	return istype(it, /obj/Items/Sword) || istype(it, /obj/Items/Armor) || istype(it, /obj/Items/Enchantment/Staff) || istype(it, /obj/Items/Wearables)

/proc/CanBeHat(obj/Items/it)
	return istype(it, /obj/Items/Sword) || istype(it, /obj/Items/Enchantment/Staff) || istype(it, /obj/Items/Wearables) || istype(it, /obj/Items/Armor)

/proc/StripBalanceNote(d)
	if(!d) return d
	var/cut = findtext(d, "<hr>")
	if(cut) return copytext(d, 1, cut)
	return d

/proc/WrapDescLines(d, maxchars)
	var/list/out = list()
	if(!d) return out
	d = replacetext(d, "<ul>", "")
	d = replacetext(d, "</ul>", "@BR@")
	d = replacetext(d, "<li>", "@BR@@LI@")
	d = replacetext(d, "</li>", "@BR@")
	d = replacetext(d, "<br/>", "@BR@")
	d = replacetext(d, "<br>", "@BR@")
	d = replacetext(d, "<b>", "")
	d = replacetext(d, "</b>", "")
	for(var/p in splittext(d, "@BR@"))
		var/bullet = FALSE
		if(findtext(p, "@LI@") == 1)
			bullet = TRUE
			p = copytext(p, 5)
		var/wrapw = maxchars - (bullet ? 2 : 0)
		var/list/words = splittext(p, " ")
		var/cur = ""
		var/first = TRUE
		for(var/w in words)
			if(!length(w)) continue
			if(length(cur) && length(cur) + 1 + length(w) > wrapw)
				out += "[bullet ? (first ? "&#9670; " : "&nbsp;&nbsp;") : ""][cur]"
				first = FALSE
				cur = w
			else
				cur = length(cur) ? "[cur] [w]" : w
		if(length(cur))
			out += "[bullet ? (first ? "&#9670; " : "&nbsp;&nbsp;") : ""][cur]"
	return out

/var/list/CUST_SWATCHES = list("#e84a4a", "#f0c040", "#5fc05f", "#5b9be8", "#ffffff", "#202028")

/mob/var/list/cust_recent_colors

/var/list/HAT_TGL_OFF = list('HUD/toggle_off_1.png', 'HUD/toggle_off_2.png', 'HUD/toggle_off_3.png', 'HUD/toggle_off_4.png', 'HUD/toggle_off_5.png')

/var/list/HAT_TGL_ON  = list('HUD/toggle_on_1.png', 'HUD/toggle_on_2.png', 'HUD/toggle_on_3.png', 'HUD/toggle_on_4.png', 'HUD/toggle_on_5.png')

client/proc/CmPopRelease(atom/movable/shud/panelholder/H)
	if(!H) return
	if(cm_holder) cm_holder.vis_contents -= H
	PanelRelease(H)

/atom/movable/shud/cmframe

/atom/movable/shud/hattoggle
	mouse_opacity = 2
	var/obj/Items/item
	var/ctx
	Click(location, control, params)
		if(usr && item) usr.client.ToggleHatClick(src)

/atom/movable/shud/cmdesc
	layer = CMENU_LAYER + 0.6
	mouse_opacity = 2
	mouse_drag_pointer = MOUSE_INACTIVE_POINTER
	var/draggable = 0
	Click(location, control, params)
		if(params && findtext(params, "right=1"))
			if(usr) usr.client.HideDescPanel()
	MouseDown(location, control, params)
		if(draggable && usr) usr.client.PanelDragStart(src, params)
	MouseDrag(over_object, src_location, over_location, src_control, over_control, params)
		if(draggable && usr) usr.client.PanelDragMove(params)
	MouseUp(location, control, params)
		if(draggable && usr) usr.client.PanelDragEnd()

client/var/tmp/gd_pan_x = 0

client/var/tmp/gd_pan_y = 0

client
	var/tmp
		cmenu_open = FALSE
		cm_atx = 0
		cm_aty = 0
		cm_pan_x = 0
		cm_pan_y = 0
		list/cmenu_desc_objs
		list/cmenu_gearpass_objs
		list/cmenu_cust_list
		cust_sel = 1
		cust_panel_opt
		atom/cust_target
		atom/movable/shud/menubtn/btn_character
		atom/movable/shud/menulabel/btn_character_label
		atom/movable/cm_portrait
		atom/movable/shud/panelholder/cm_holder
		atom/movable/shud/panelholder/cm_descbox
		atom/movable/shud/panelholder/cm_gpbox

client/proc/ToggleCharacterMenu()
	var/datum/gameui_state/S = GameUI()
	if(S.open)
		return
	GameUICloseOldMenus()
	S.Open("character")

client/proc/CloseCharacterMenu()
	if(gameui && gameui.open && gameui.screen && gameui.screen.id == "character")
		gameui.Close()

client/MouseWheel(object, delta_x, delta_y, location, control, params)
	if(AdminWheelScroll(delta_y))
		return
	if(AtomWheelScroll(delta_y))
		return
	if(StackWheelScroll(delta_y))
		return
	if(BuffWheelScroll(delta_y))
		return
	if(AqWheelScroll(delta_y))
		return
	if(StWheelScroll(delta_y))
		return
	if(LogWheelScroll(delta_y))
		return
	if(FarmWheelScroll(delta_y))
		return
	if(AhWheelScroll(delta_y))
		return
	..()

client/proc/UpdateCharacterMenu()
	if(!gameui || !gameui.open || !gameui.screen || gameui.screen.id != "character")
		return
	gameui.data = gameui.screen.LiveData(src)
	gameui.ApplyLive(1)

client/proc/HideDescPanel()
	HideGearPassiveInfo()
	CmPopRelease(cm_descbox)
	cm_descbox = null
	cmenu_desc_objs = null

client/proc/HideGearPassiveInfo()
	CmPopRelease(cm_gpbox)
	cm_gpbox = null
	cmenu_gearpass_objs = null

client/proc/RenameItem(obj/Items/it, ctx)
	set waitfor = 0
	if(!istype(it) || !mob) return
	var/nn = Ask(mob, "Enter a new name for [it.name].", "Rename", it.name, "text", null, 1)
	if(isnull(nn) || !length(nn)) return
	it.name = nn
	BuildInvPage()
	ShowItemDesc(it)

client/proc/gspan(txt, col, align = "left")
	return "<span style=\"[CMENU_FONT]; color:[col]; text-align:[align]\">[txt]</span>"

/var/list/CroppedIconCache = list()

/proc/FitIconToBox(atom/movable/disp, atom/source, box)
	disp.overlays = null
	disp.underlays = null
	if(!source || !source.icon)
		disp.icon = null
		disp.alpha = 0
		return
	var/ckey = "[source.icon]_[source.icon_state]"
	var/icon/base = CroppedIconCache[ckey]
	if(!base)
		base = icon(source.icon, source.icon_state)
		var/w = base.Width()
		var/h = base.Height()
		var/minx = 0
		var/miny = 0
		var/maxx = 0
		var/maxy = 0
		var/found = 0
		for(var/x = 1 to w)
			for(var/y = 1 to h)
				if(base.GetPixel(x, y) != null)
					if(!found)
						minx = x; maxx = x; miny = y; maxy = y; found = 1
					else
						if(x < minx) minx = x
						if(x > maxx) maxx = x
						if(y < miny) miny = y
						if(y > maxy) maxy = y
		if(found)
			base.Crop(minx, miny, maxx, maxy)
		CroppedIconCache[ckey] = base
	var/icon/I = icon(base)
	var/iw = I.Width()
	var/ih = I.Height()
	var/m = max(iw, ih)
	if(m > box)
		var/sc = box / m
		I.Scale(max(1, round(iw * sc)), max(1, round(ih * sc)))
		iw = I.Width(); ih = I.Height()
	var/cox = round((box - iw) / 2)
	var/coy = round((box - ih) / 2)
	I.Crop(1 - cox, 1 - coy, box - cox, box - coy)
	disp.icon = I
	disp.icon_state = ""
	disp.color = source.color
	disp.pixel_x = 0
	disp.pixel_y = 0
	disp.alpha = 255

/proc/GearCat(obj/Items/it)
	if(istype(it, /obj/Items/Armor)) return "Armor"
	if(istype(it, /obj/Items/Enchantment/Staff)) return "Catalyst"
	return "Weapon"

/var/list/IconVisCache = list()

/proc/IconVisCenter(ic, state)
	if(!ic) return null
	var/key = "[ic]_[state]"
	var/list/c = IconVisCache[key]
	if(c) return c
	var/icon/I = icon(ic, state)
	var/w = I.Width()
	var/h = I.Height()
	var/minx = 0
	var/miny = 0
	var/maxx = 0
	var/maxy = 0
	var/found = 0
	for(var/x = 1 to w)
		for(var/y = 1 to h)
			if(I.GetPixel(x, y) != null)
				if(!found)
					minx = x; maxx = x; miny = y; maxy = y; found = 1
				else
					if(x < minx) minx = x
					if(x > maxx) maxx = x
					if(y < miny) miny = y
					if(y > maxy) maxy = y
	c = found ? list((minx + maxx) / 2, (miny + maxy) / 2) : list(w / 2, h / 2)
	IconVisCache[key] = c
	return c

/proc/GetFlatIcon(atom/A, exclude_icon)
	if(!A || !A.icon) return null
	var/icon/flat = icon(A.icon, A.icon_state, SOUTH)
	if(A.color) flat.Blend(A.color, ICON_MULTIPLY)
	var/list/sorted = list()
	for(var/image/O in A.overlays)
		if(!O.icon) continue
		if(exclude_icon && O.icon == exclude_icon) continue
		var/placed = 0
		for(var/i = 1 to sorted.len)
			var/image/S = sorted[i]
			if(O.layer < S.layer)
				sorted.Insert(i, O)
				placed = 1
				break
		if(!placed) sorted += O
	for(var/image/O in sorted)
		var/icon/oi = icon(O.icon, O.icon_state, (O.dir ? O.dir : SOUTH))
		if(O.color) oi.Blend(O.color, ICON_MULTIPLY)
		flat.Blend(oi, ICON_OVERLAY, O.pixel_x + 1, O.pixel_y + 1)
	return flat

/proc/FitIconToBoxIcon(atom/movable/disp, iconref, state, box, nocache = 0)
	disp.overlays = null
	disp.underlays = null
	if(!iconref)
		disp.icon = null
		disp.alpha = 0
		return list(round(box / 2), round(box / 2))
	var/ckey = "[iconref]_[state]"
	var/icon/base = nocache ? null : CroppedIconCache[ckey]
	if(!base)
		base = icon(iconref, state)
		var/w = base.Width()
		var/h = base.Height()
		var/minx = 0
		var/miny = 0
		var/maxx = 0
		var/maxy = 0
		var/found = 0
		for(var/x = 1 to w)
			for(var/y = 1 to h)
				if(base.GetPixel(x, y) != null)
					if(!found)
						minx = x; maxx = x; miny = y; maxy = y; found = 1
					else
						if(x < minx) minx = x
						if(x > maxx) maxx = x
						if(y < miny) miny = y
						if(y > maxy) maxy = y
		if(found)
			base.Crop(minx, miny, maxx, maxy)
		if(!nocache) CroppedIconCache[ckey] = base
	var/icon/I = icon(base)
	var/iw = I.Width()
	var/ih = I.Height()
	var/m = max(iw, ih)
	if(m > box)
		var/sc = box / m
		I.Scale(max(1, round(iw * sc)), max(1, round(ih * sc)))
		iw = I.Width(); ih = I.Height()
	disp.icon = I
	disp.icon_state = ""
	disp.alpha = 255
	return list(round((box - iw) / 2), round((box - ih) / 2))

/proc/FlattenCharacter(mob/M, obj/Items/skip_item, skip_hair)
	var/icon/flat = icon(M.icon, M.icon_state, SOUTH, 1)
	if(M.color) flat.Blend(M.color, ICON_MULTIPLY)
	var/list/worn = list()
	for(var/obj/Items/I in M)
		if(!findtext(I.suffix, "Equipped")) continue
		if(skip_item && I == skip_item) continue
		if(I.EquipIcon || I.icon) worn += I
	var/list/sorted = list()
	for(var/obj/Items/I in worn)
		var/placed = 0
		for(var/k = 1 to sorted.len)
			var/obj/Items/S = sorted[k]
			if(I.LayerPriority > S.LayerPriority)
				sorted.Insert(k, I)
				placed = 1
				break
		if(!placed) sorted += I
	for(var/obj/Items/I in sorted)
		var/icon/ov = icon(I.EquipIcon ? I.EquipIcon : I.icon, "", SOUTH, 1)
		if(I.color) ov.Blend(I.color, ICON_MULTIPLY)
		flat.Blend(ov, ICON_OVERLAY, 1 + I.pixel_x, 1 + I.pixel_y)
	if(!skip_hair && M.Hair_Base)
		var/icon/h = icon(M.Hair_Base, "", SOUTH, 1)
		flat.Blend(h, ICON_OVERLAY, 1 + M.HairX, 1 + M.HairY)
	return flat

/proc/FlatVisCenter(icon/I)
	var/w = I.Width()
	var/h = I.Height()
	var/minx = 0
	var/miny = 0
	var/maxx = 0
	var/maxy = 0
	var/found = 0
	for(var/x = 1 to w)
		for(var/y = 1 to h)
			if(I.GetPixel(x, y) != null)
				if(!found)
					minx = x; maxx = x; miny = y; maxy = y; found = 1
				else
					if(x < minx) minx = x
					if(x > maxx) maxx = x
					if(y < miny) miny = y
					if(y > maxy) maxy = y
	return found ? list((minx + maxx) / 2, (miny + maxy) / 2) : list(w / 2, h / 2)

client/var/tmp/list/cmenu_cust_owners

client/proc/CustomizeItem(obj/Items/it)
	if(!it || !mob || !IsCustomizableItem(it))
		return
	cust_target = it
	cust_panel_opt = "Customize"
	CustBrowse()

client/proc/CurrentCustCfg()
	if(cust_panel_opt == "Customize") return CUST_ITEM_CFG
	return CUST_SPRITE_CFG[cust_panel_opt]

client/proc/CustButtonAction(action)
	switch(action)
		if("open")
			if(mob && cmenu_cust_list && cust_sel >= 1 && cust_sel <= cmenu_cust_list.len)
				var/vp = cmenu_cust_list[cust_sel]
				var/atom/owner = mob
				var/registered = FALSE
				if(cmenu_cust_owners && cmenu_cust_owners["[vp]"])
					owner = cmenu_cust_owners["[vp]"]
					registered = TRUE
				spawn()
					if(!mob || !owner) return
					if(owner != mob && !(owner in mob.contents)) return
					if(registered && !(vp in owner.verbs)) return
					if("[vp:name]" == "Customize: Forms")
						call(owner, vp)(mob)
					else
						call(owner, vp)()
		if("browse")
			CustBrowse()
		if("colorpick")
			CustColorPick()

client/proc/ToggleHatClick(atom/movable/shud/hattoggle/sw)
	set waitfor = 0
	if(!sw || !mob) return
	var/obj/Items/it = sw.item
	if(!istype(it)) return
	it.IsHat = !it.IsHat
	if(findtext(it.suffix, "Equipped"))
		mob.AppearanceOff()
		mob.AppearanceOn()
	AnimateHatToggle(sw, it.IsHat)

client/proc/AnimateHatToggle(atom/movable/shud/hattoggle/sw, on)
	set waitfor = 0
	var/list/frames = on ? HAT_TGL_ON : HAT_TGL_OFF
	for(var/f = 1 to frames.len)
		if(!sw) return
		sw.icon = frames[f]
		sleep(0.8)

client/proc/CustColorPick()
	set waitfor = 0
	if(!cust_panel_opt || !mob) return
	var/col = Ask(mob, "Choose a color.", "Color", null, "color", null, 1)
	if(col) SetCustColor(col)

client/proc/CustBrowse()
	set waitfor = 0
	var/list/cfg = CurrentCustCfg()
	var/atom/tgt = cust_target ? cust_target : mob
	if(!cfg || !tgt) return
	var/Z = input(mob, "Choose an image.", "Browse Image") as icon|null
	if(!Z) return
	if(length(Z) > 102400)
		mob << "That file exceeds 100KB and can't be used."
		return
	switch(cfg["apply"])
		if("hair")
			mob.Hair_BaseRaw = Z
			var/Color = Ask(mob, "Choose a hair color, or cancel for none.", "Hair Color", null, "color", null, 1)
			var/icon/I = icon(Z)
			if(Color) I += Color
			mob.Hair_Base = I
			mob.Hair_Color = Color
			mob.Hairz("Add")
		if("item")
			var/obj/Items/it = tgt
			it.EquipIcon = Z
			it.icon = Z
			ApplyCustOption()
		else
			mob.CharacterRigStop()
			mob.icon = Z
			mob.CharacterRigInvalidate()

client/proc/SetCustColor(col)
	var/list/cfg = CurrentCustCfg()
	var/atom/tgt = cust_target ? cust_target : mob
	if(!cfg || !cfg["col"] || !tgt) return
	tgt.vars[cfg["col"]] = col
	if(!mob.cust_recent_colors) mob.cust_recent_colors = CUST_SWATCHES.Copy()
	mob.cust_recent_colors -= col
	mob.cust_recent_colors.Insert(1, col)
	if(mob.cust_recent_colors.len > 6) mob.cust_recent_colors.Cut(7)
	if(cfg["apply"] == "hair")
		var/base = mob.Hair_BaseRaw ? mob.Hair_BaseRaw : mob.Hair_Base
		if(base)
			var/icon/I = icon(base)
			if(col) I += col
			mob.Hair_Base = I
			mob.Hairz("Add")
	else if(cfg["apply"] == "item")
		ApplyCustOption()

client/proc/ApplyCustOption()
	var/list/cfg = CurrentCustCfg()
	if(!cfg || !mob) return
	if(cfg["apply"] == "hair")
		mob.Hairz("Add")
	else if(cfg["apply"] == "item")
		var/obj/Items/it = cust_target
		if(istype(it) && findtext(it.suffix, "Equipped"))
			mob.AppearanceOff()
			mob.AppearanceOn()

client/proc/MouseAbs(params)
	var/list/pl = params2list(params)
	var/sl = pl["screen-loc"]
	if(!sl) return null
	var/list/cm = splittext(sl, ",")
	if(cm.len < 2) return null
	var/list/xp = splittext(cm[1], ":")
	var/list/yp = splittext(cm[2], ":")
	if(xp.len < 2 || yp.len < 2) return null
	var/cx = text2num(xp[1]); var/px = text2num(xp[2])
	var/cy = text2num(yp[1]); var/py = text2num(yp[2])
	if(isnull(cx) || isnull(cy)) return null
	return list((cx - 1) * world.icon_size + px, (cy - 1) * world.icon_size + py)

mob/proc/GearStatList(obj/Items/it)
	var/list/out = list()
	if(!it) return out
	if(it.strAdd) out["Strength"] = it.strAdd
	if(it.endAdd) out["Endurance"] = it.endAdd
	if(it.spdAdd) out["Speed"] = it.spdAdd
	if(it.forAdd) out["Force"] = it.forAdd
	if(it.offAdd) out["Offense"] = it.offAdd
	if(it.defAdd) out["Defense"] = it.defAdd
	return out

mob/proc/GetMenuPassives()
	var/list/out = list()
	if(passive_handler && passive_handler.passives)
		for(var/p in passive_handler.passives)
			if(passive_handler.passives[p])
				out += p
	return out

mob/proc/GetCharMenuData()
	var/list/D = list()
	var/EffectiveAnger = AngerCurveValue()
	if(EffectiveAnger>1||Anger)
		if(AngerMult > 1)
			EffectiveAnger = (EffectiveAnger - 1) * AngerMult + 1
		if(CyberCancel > 0)
			EffectiveAnger -= (EffectiveAnger - 1) * CyberCancel
			if(EffectiveAnger < 1) EffectiveAnger = 1
	var/BaseDisplay = HasPowerReplacement() ? GetPowerReplacement() * PowerBoost * RPPower : potential_power_mult * PowerBoost * RPPower
	var/PotPow = GetPowerReplacement() ? GetPowerReplacement() : potential_power_mult
	var/denom = PowerBoost * RPPower * round(potential_power_mult, 0.05)
	var/PDam = 1 + (HasPureDamage() / 10)
	var/PRed = 1 + (HasPureReduction() / 10)
	var/gk = (HasGodKi() && !passive_handler.Get("Utterly Powerless")) ? GetGodKi() : 0
	var/mk = (HasMaouKi() && !passive_handler.Get("Utterly Powerless")) ? GetMaouKi() : 0
	D["power"] = "[Power]"
	D["frompot"] = "[round(PotPow, 0.05)]"
	D["frombuffs"] = "x[Power_Multiplier]"
	D["base"] = "[round(BaseDisplay, 0.05)] / [round(denom, 0.05)]"
	D["powermult"] = "[round(potential_power_mult, 0.05) + PowerBoost]%"
	D["angermax"] = "[(AngerMax + AngerAdd) * 100]%"
	D["curanger"] = "[round((EffectiveAnger + AngerAdd) * 100)]%"
	D["bp"] = "[Commas(Get_Scouter_Reading(src))]"
	D["godki"] = "x[gk]"
	D["maouki"] = "x[mk]"
	D["energy"] = "[Commas(round(EnergyMax))]"
	D["str"] = "[round(GetStr(), 0.01)] ([round(BaseStr() + GetEquippedWeaponStrAdd(), 0.01)])"
	D["end"] = "[round(GetEnd(), 0.01)] ([round(BaseEnd() + GetEquippedWeaponEndAdd(), 0.01)])"
	D["vit"] = "[round(GetVit(), 0.01)] ([round(BaseVit(), 0.01)])"
	D["spd"] = "[round(GetSpd(), 0.01)] ([round(BaseSpd() + GetEquippedWeaponSpdAdd(), 0.01)])"
	D["for"] = "[round(GetFor(), 0.01)] ([round(BaseFor() + GetEquippedWeaponForAdd(), 0.01)])"
	D["off"] = "[round(GetOff(), 0.01)] ([round(BaseOff() + GetEquippedWeaponOffAdd(), 0.01)])"
	D["def"] = "[round(GetDef(), 0.01)] ([round(BaseDef() + GetEquippedWeaponDefAdd(), 0.01)])"
	D["dboost"] = "x[PDam] ([PDam * 100]%)"
	D["dred"] = "x[PRed] ([PRed * 100]%)"
	D["recov"] = "[round(GetRecov(), 0.01)] ([BaseRecov()])"
	D["avg"] = "[round((GetStr() + GetEnd() + GetSpd() + GetFor() + GetOff() + GetDef() + GetVit()) / 7, 0.05)]"
	D["magic"] = "[getTotalMagicLevel()]"
	D["transpot"] = "[potential_trans]/150"
	D["chips"] = "[chipLoad]/[ChipCap()]"
	D["potential"] = "[Potential]"
	D["pronouns"] = "[subjectpronoun()] / [objectpronoun()]"
	var/mx = max(GetStr(), GetEnd(), GetSpd(), GetFor(), GetOff(), GetDef(), GetVit(), 0.0001)
	D["fstr"] = GetStr() / mx; D["fend"] = GetEnd() / mx; D["fspd"] = GetSpd() / mx
	D["ffor"] = GetFor() / mx; D["foff"] = GetOff() / mx; D["fdef"] = GetDef() / mx; D["fvit"] = GetVit() / mx
	var/list/parts = list()
	if(race && race.name) parts += race.name
	if(Secret)
		parts += secretDatum ? "[Secret] Tier [secretDatum.currentTier]" : "[Secret]"
	if(Saga) parts += "[Saga] Tier [SagaLevel]"
	D["identity"] = jointext(parts, " - ")
	D["rp"] = "[round(RPPSpendable)]"
	D["rpused"] = "[round(RPPSpent)]"
	return D

mob/proc/GetMenuBuffs()
	var/list/out = list()
	if(ActiveBuff) out += ActiveBuff
	if(SpecialBuff) out += SpecialBuff
	if(StanceBuff) out += StanceBuff
	if(StyleBuff) out += StyleBuff
	if(SlotlessBuffs)
		for(var/sb in SlotlessBuffs)
			var/obj/Skills/b = SlotlessBuffs[sb]
			if(b) out += b
	return out

mob/proc/ChooseMenuPronouns()
	set waitfor = 0
	if(!client) return
	var/subj = Ask(src, "Subject pronoun (He/She/They/It):", "Pronouns", subjectpronoun(), "pick", list("He", "She", "They", "It"), 1)
	if(!subj) return
	var/objp = Ask(src, "Object pronoun (Him/Her/Them/It):", "Pronouns", objectpronoun(), "pick", list("Him", "Her", "Them", "It"), 1)
	if(!objp) return
	information.pronouns = list(subj, objp)
	client.UpdateCharacterMenu()
	src << "Pronouns set to [subj] / [objp]."

mob/proc/RenameSelf()
	set waitfor = 0
	if(!client) return
	if(preventRename)
		src << "You cannot rename this."
		return
	var/blah = Ask(src, "Enter a new name.", "Rename", name, "text", null, 1)
	if(blah && blah != "" && blah != " ")
		name = copytext(blah, 1, 25)
		if(isplayer(src))
			setPlayerNameByUID(UniqueID, name)
		client.UpdateCharacterMenu()
		src << "You are now known as <b>[name]</b>."
		if(src.isRace(CHANGELING))
			src.ChangieTrueName=name

mob/verb/Customize_Buff_Portraits()
	set name = "Customize: Buff Portraits"
	set category = "Other"
	set hidden = 1
	var/list/buffs = list()
	for(var/obj/Skills/Buffs/B in src)
		buffs += B
	if(!buffs.len)
		src << "You have no buffs to customize."
		return
	var/obj/Skills/Buffs/B = Ask(src, "Choose a buff to set its portrait tag.", "Buff Portraits", null, "pick", buffs, 1)
	if(!B || !(B in src)) return
	var/tag = Ask(src, "Enter the portrait prefix for this buff.\nExample: Kaioken matches Kaioken, KaiokenForm1 and KaiokenForm1Anger1.\nLeave blank to remove the tag.", "Portrait Tag", B.PortraitTag, "text", null, 1)
	if(isnull(tag) || !B || !(B in src)) return
	B.PortraitTag = length(tag) ? tag : null
	PortraitSync(1)
	client?.FacePagePush()
	client?.ChatPanelFaces()
	client?.RPBoxFaces()
	client?.RPBoxFaceState()
	if(B.PortraitTag)
		src << "Portrait tag for [B] set to '[html_encode(B.PortraitTag)]'."
	else
		src << "Portrait tag for [B] removed."
