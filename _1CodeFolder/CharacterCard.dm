#define MCARD_LAYER (FLY_LAYER+2)
#define MCARD_FONT "font-family:'monogram'; font-size:12pt"
#define PORTRAIT_SIZE 38

// bundles the default portrait into the rsc
/var/PORTRAIT_DEFAULT_RESOURCE = 'HUD/portrait_default.png'

mob/var/icon/CharPortrait // null = use placeholder, saves with mob

mob/var/PortraitDefault = ""
mob/var/PortraitHold = 0
mob/var/tmp/portrait_state = ""
mob/var/tmp/list/portrait_states
mob/var/tmp/list/portrait_lookup

mob/proc/GetPortrait()
	return GetPortraitState(PortraitState())

mob/proc/GetPortraitState(state)
	if(!CharPortrait) return 'HUD/portrait_default.png'
	if(!istext(state) || !length(state)) return CharPortrait
	return icon(CharPortrait, state)

mob/proc/PortraitStates()
	if(portrait_states) return portrait_states
	portrait_states = list()
	portrait_lookup = list()
	if(CharPortrait)
		for(var/s in icon_states(CharPortrait))
			if(!istext(s)) continue
			portrait_states += s
			if(length(s)) portrait_lookup[lowertext(s)] = s
	var/b = portrait_states.Find("")
	if(!b) portrait_states.Insert(1, "")
	else if(b > 1)
		portrait_states.Cut(b, b + 1)
		portrait_states.Insert(1, "")
	return portrait_states

mob/proc/PortraitCanon(name)
	if(!istext(name) || !length(name)) return ""
	PortraitStates()
	var/l = lowertext(name)
	if(l == "blank") return ""
	var/c = portrait_lookup[l]
	return istext(c) ? c : null

mob/proc/PortraitNumbered(prefix, n)
	for(var/i = n, i >= 1, i--)
		var/c = PortraitCanon("[prefix][i]")
		if(istext(c) && length(c)) return c
	return null

mob/proc/PortraitCombo(f, a)
	for(var/i = f, i >= 1, i--)
		for(var/j = a, j >= 1, j--)
			var/c = PortraitCanon("form[i]anger[j]")
			if(istext(c) && length(c)) return c
	return null

mob/proc/PortraitBuffTag() //Buff Tag, lets you essentially do BuffNameForm1Anger1 and get real silly with it if u want. Picks the first buff that has a tag, so no stacking those, let's be reasonable
	var/list/active_buffs = list()
	if(ActiveBuff) active_buffs += ActiveBuff
	if(SpecialBuff) active_buffs += SpecialBuff
	if(StanceBuff) active_buffs += StanceBuff
	if(StyleBuff) active_buffs += StyleBuff

	for(var/buff_name in SlotlessBuffs)
		var/obj/Skills/Buffs/B = SlotlessBuffs[buff_name]
		if(B) active_buffs += B

	for(var/obj/Skills/Buffs/B in active_buffs)
		if(istext(B.PortraitTag) && length(B.PortraitTag))
			return B.PortraitTag
	return null


mob/proc/PortraitAuto()
	if(!CharPortrait) return null
	var/f = transActive > 0 ? transActive : 0
	var/a = AngerTier > 0 ? AngerTier : 0
	var/tag = PortraitBuffTag()
	if(tag)
		if(f && a)
			for(var/i = f, i >= 1, i--)
				for(var/j = a, j >= 1, j--)
					var/c = PortraitCanon("[tag]form[i]anger[j]")
					if(istext(c) && length(c)) return c
		if(f)
			var/s = PortraitNumbered("[tag]form", f)
			if(s) return s
		if(a)
			var/s2 = PortraitNumbered("[tag]anger", a)
			if(s2) return s2
		var/base = PortraitCanon(tag)
		if(istext(base) && length(base)) return base
	if(KO || Dead)
		var/k = PortraitCanon("ko")
		if(istext(k) && length(k)) return k
	if(f && a)
		var/c = PortraitCombo(f, a)
		if(c) return c
	if(f)
		var/s = PortraitNumbered("form", f)
		if(s) return s
	if(a)
		var/s2 = PortraitNumbered("anger", a)
		if(s2) return s2
	if(HealthPct() <= 25)
		var/h = PortraitCanon("hurt")
		if(istext(h) && length(h)) return h
	return null

mob/proc/PortraitState()
	if(!CharPortrait) return ""
	var/d = PortraitCanon(PortraitDefault)
	if(!istext(d)) d = ""
	if(PortraitHold) return d
	var/a = PortraitAuto()
	return istext(a) ? a : d

mob/proc/PortraitSync(force = 0)
	if(!CharPortrait && !force) return 0
	var/s = PortraitState()
	if(!force && s == portrait_state) return 0
	portrait_state = s
	PortraitRefresh()
	return 1

mob/proc/PortraitRefresh()
	if(client)
		client.UpdateCharacterCard()
		if(client.cm_portrait) client.cm_portrait.icon = GetPortrait()
		client.FacePageState()
		client.RPBoxFaceState()
	if(party)
		for(var/mob/mm in party.members)
			if(mm.client) mm.client.RefreshPartyPortrait(src)
	for(var/client/c)
		if(c.gameui_hud && c.gameui_hud.tgt == src) c.GameUIHudSync()

mob/proc/PortraitPictureChanged()
	portrait_states = null
	portrait_lookup = null
	var/d = PortraitCanon(PortraitDefault)
	if(!istext(d)) PortraitDefault = ""
	ChatPortraitReset()
	PortraitSync(1)
	client?.FacePagePush()
	client?.ChatPanelFaces()
	client?.RPBoxFaces()
	client?.RPBoxFaceState()

mob/proc/PortraitDefaultChanged()
	if(!PortraitSync())
		client?.FacePageState()
		client?.RPBoxFaceState()

mob/proc/PortraitSetDefault(name)
	var/c = PortraitCanon(name)
	if(!istext(c))
		src << "No expression named '[html_encode(name)]'. Yours: [PortraitNameList()]."
		return 0
	PortraitDefault = c
	PortraitDefaultChanged()
	src << "Expression set to [length(c) ? c : "blank"]."
	return 1

mob/proc/PortraitPickIndex(i)
	var/list/st = PortraitStates()
	if(isnull(i) || i < 1 || i > st.len) return 0
	PortraitDefault = st[i]
	PortraitDefaultChanged()
	return 1

mob/proc/PortraitNameList()
	var/list/out = list()
	for(var/s in PortraitStates()) out += length(s) ? s : "blank"
	return jointext(out, ", ")

mob/proc/PortraitFaceList()
	var/list/out = list()
	var/list/st = PortraitStates()
	for(var/i = 1, i <= st.len, i++)
		var/s = st[i]
		out += "[i]|[url_encode(length(s) ? s : "blank")]|[url_encode(PortraitTrigger(s))]"
	return jointext(out, ";")

mob/proc/PortraitTrigger(s)
	if(!istext(s) || !length(s)) return ""
	var/l = lowertext(s)
	for(var/obj/Skills/Buffs/B in src) // for buffs
		if(!istext(B.PortraitTag) || !length(B.PortraitTag)) continue
		var/tag = lowertext(B.PortraitTag)
		var/buff_name = B.BuffName ? B.BuffName : B.name
		if(l == tag) return "while [buff_name] is active"
		for(var/f = 1, f <= 20, f++)
			if(l == "[tag]form[f]") return "[PortraitFormName(f)] while [buff_name] is active"
			for(var/a = 1, a <= 10, a++)
				if(l == "[tag]form[f]anger[a]") return "[PortraitFormName(f)] at [PortraitAngerName(a)] while [buff_name] is active"
		for(var/a = 1, a <= 10, a++)
			if(l == "[tag]anger[a]") return "[PortraitAngerName(a)] while [buff_name] is active"

	if(l == "ko") return "knocked out"
	if(l == "hurt") return "below 25% HP"
	for(var/f = 1, f <= 20, f++)
		if(l == "form[f]") return PortraitFormName(f)
		for(var/a = 1, a <= 10, a++)
			if(l == "form[f]anger[a]") return "[PortraitFormName(f)] at [PortraitAngerName(a)]"
	for(var/a = 1, a <= 10, a++)
		if(l == "anger[a]") return PortraitAngerName(a)
	return ""

mob/proc/PortraitFormName(f)
	if(race && race.transformations && f <= race.transformations.len)
		var/transformation/T = race.transformations[f]
		if(T)
			var/path = "[T.type]"
			var/i = findlasttext(path, "/")
			var/tail = i ? copytext(path, i + 1) : path
			return PortraitTitleCase(replacetext(tail, "_", " "))
	return "form [f]"

mob/proc/PortraitAngerName(a)
	var/list/curve = GetAngerCurve()
	if(a <= curve.len)
		var/list/tier = curve[a]
		if(islist(tier) && tier.len >= 1) return "[tier[1]]% HP"
	return "anger tier [a]"

proc/PortraitTitleCase(t)
	var/list/out = list()
	for(var/w in splittext(t, " "))
		if(!length(w)) continue
		out += uppertext(copytext(w, 1, 2)) + copytext(w, 2)
	return jointext(out, " ")

mob/proc/PortraitSummary()
	var/list/st = PortraitStates()
	if(st.len <= 1) return "No icon states were found, so there are no expressions. A .dmi with states named anger1, form1, form1anger1, ko or hurt switches on its own, and any other state name is a manual expression."
	var/list/auto = list()
	var/list/manual = list()
	for(var/s in st)
		if(!length(s)) continue
		var/t = PortraitTrigger(s)
		if(length(t)) auto += "[s] ([t])"
		else manual += s
	var/msg = "Expressions found: [st.len]."
	if(auto.len) msg += " Automatic: [jointext(auto, ", ")]."
	if(manual.len) msg += " Manual: [jointext(manual, ", ")]."
	return msg

mob/proc/GetCardPower()
	if(!EnergyMax) return 0
	if(!Kaioken && !passive_handler.Get("Red Hot Rage"))
		return round((Energy / EnergyMax) * 100) * round(GetPowerUpRatioVisble(), 0.01)
	return round((100 / EnergyMax) * 100) * round(GetPowerUpRatioVisble(), 0.01) * KaiokenBP

mob/proc/ChoosePortrait()
	set waitfor = 0
	var/chosen = input(usr, "Choose a portrait image. Intended size is [PORTRAIT_SIZE]x[PORTRAIT_SIZE]. Accepts .png, .bmp, .jpg or .dmi. A .dmi with icon states named anger1, form1, form1anger1, ko or hurt gives you automatic expressions, and any other state name is a manual one.", "Set Portrait") as null|file
	if(!chosen) return
	var/icon/I = icon(chosen)
	if(!I)
		usr << "<font color=red>That file couldn't be loaded as an image.</font>"
		return
	I.Scale(PORTRAIT_SIZE, PORTRAIT_SIZE)
	CharPortrait = I
	PortraitPictureChanged()
	usr << "Portrait updated. [PortraitSummary()]"

/atom/movable/shud/cardbg
	mouse_opacity = 1
	layer = MCARD_LAYER
	Click(location, control, params)
		if(!usr) return
		var/list/pl = params2list(params)
		var/ix = text2num(pl["icon-x"])
		var/iy = text2num(pl["icon-y"])
		if(ix >= 21 && ix <= 60 && iy >= 29 && iy <= 68)
			spawn() usr.client?.FacePageToggle()

/atom/movable/shud/cardtext
	mouse_opacity = 0
	New()
		..()
		filters = filter(type="outline", size=1, color="#000000")

/atom/movable/shud/intentchip
	layer = MCARD_LAYER + 0.55
	mouse_opacity = 2
	icon = 'HUD/intent_chip.png'
	var/action
	var/labeltext
	var/atom/movable/shud/cardtext/lbl   // outlined label rides above the chip, clicks pass through it
	Click(location, control, params)
		if(usr) usr.client.IntentChipAction(action)


client
	var/tmp
		atom/movable/shud/cardbg/card
		atom/movable/shud/cardtext/cardtext   // line 1: name
		atom/movable/shud/cardtext/cardstatus // line 2: PWR / INJ-LTL / RP
		list/intent_chips
		list/debuff_icons                     // pool of /atom/movable/shud/debufficon
		list/tbuff_icons                      // pool of /atom/movable/shud/tbufficon (timed buffs)
		list/debuff_panel_objs
		debuff_panel_name                     // which debuff the panel is showing, for toggle
		// target card
		atom/movable/shud/cardbg/tcard
		atom/movable/shud/cardtext/tcardtext
		atom/movable/shud/cardtext/tcardstatus
		mob/tcard_last                        // target the composite was last built for, rebuild on change
		atom/movable/shud/tbar_hp_track
		atom/movable/shud/tbar_hp_fill
		atom/movable/shud/cardtext/tbar_hp_text
		atom/movable/shud/tbar_en_track
		atom/movable/shud/tbar_en_fill
		atom/movable/shud/cardtext/tbar_en_text
		atom/movable/shud/tbar_gd_track
		atom/movable/shud/tbar_gd_fill
		atom/movable/shud/tdebuff_icon
		atom/movable/shud/debuffnum/tdebuff_num
		tcard_hp_last = 0
		tcard_en_last = 0
		tcard_gd_last = 0
		tcard_basetile = 1                    // cached card anchor so bars place relative to it
		tcard_basepix = 0
		tcard_row = 1

#define MCARD_W 264        // card icon width
#define MCARD_TILES_TALL 3
#define MCARD_MARGIN_X (6 + hud_ox)   // px inset from the left edge
#define MCARD_MARGIN_Y (4 + hud_oy)   // px down from the top
// target card resource bars
#define TBAR_OUTER_W 160   // track icon width
#define TBAR_X 23          // card-local x of the track's left edge
#define TBAR_HP_Y 35
#define TBAR_EN_Y 22
#define TBAR_GD_Y 9
#define TBAR_FILL_W 158
#define TBAR_FILL_INSET 1  // fill offset from the track border
#define TBAR_FONT "font-family:'Pixel Operator 8'; font-size:6pt"
#define TDBUFF_X 204
#define TDBUFF_Y 20
#define INTENT_CHIP_W 58
#define INTENT_CHIP_H 18
#define INTENT_CHIP_GAP 4
#define INTENT_CHIP_BELOW 3 // gap between the card's bottom edge and the chip row
#define INTENT_FONT "font-family:'monogram'; font-size:12pt"

client/proc/InitCharacterCard()
	ResetCharacterCard()
	if(!mob) return
	InitPartyHUD()

client/proc/ResetTargetCard()
	for(var/atom/movable/o in list(tcard, tcardtext, tcardstatus, tbar_hp_track, tbar_hp_fill, tbar_hp_text, tbar_en_track, tbar_en_fill, tbar_en_text, tbar_gd_track, tbar_gd_fill, tdebuff_icon, tdebuff_num))
		if(o)
			screen -= o
			del o
	tcard = null
	tcardtext = null
	tcardstatus = null
	tbar_hp_track = null
	tbar_hp_fill = null
	tbar_hp_text = null
	tbar_en_track = null
	tbar_en_fill = null
	tbar_en_text = null
	tbar_gd_track = null
	tbar_gd_fill = null
	tdebuff_icon = null
	tdebuff_num = null
	tcard_last = null
	tcard_hp_last = 0
	tcard_en_last = 0
	tcard_gd_last = 0
	ScannerCardReset()

client/proc/ScannerCardRows(mob/T)
	return

client/proc/ScannerCardReset()
	return

client/proc/TargetChildLoc(bx, by)
	return "[tcard_basetile]:[tcard_basepix + bx],[tcard_row]:[by - MCARD_MARGIN_Y]"

client/proc/UpdateTargetCard()
	GameUIHudSync()

client/proc/ResetCharacterCard()
	if(card)
		screen -= card
		del card
	card = null
	if(cardtext)
		screen -= cardtext
		del cardtext
	cardtext = null
	if(cardstatus)
		screen -= cardstatus
		del cardstatus
	cardstatus = null
	if(debuff_icons)
		for(var/atom/movable/o in debuff_icons)
			screen -= o
			del o
		debuff_icons = null
	if(tbuff_icons)
		for(var/atom/movable/o in tbuff_icons)
			screen -= o
			del o
		tbuff_icons = null
	ResetIntentChips()
	HideDebuffPanel()
	ResetTargetCard()
	ResetPartyHUD()

client/proc/UpdateCharacterCard()
	GameUIHudSync()

client/proc/UpdateCardText()
	return

client/proc/InitIntentChips()
	intent_chips = list()
	var/list/defs = list(list("injure", "Injure"), list("kill", "Kill"), list("rp", "RP"), list("count", "Count"))
	for(var/list/d in defs)
		var/atom/movable/shud/intentchip/c = new
		c.action = d[1]
		c.labeltext = d[2]
		c.lbl = new                       // cardtext type gives the outline and click-through
		c.lbl.layer = MCARD_LAYER + 0.56
		c.lbl.maptext_x = 0
		c.lbl.maptext_width = INTENT_CHIP_W
		c.lbl.maptext_height = INTENT_CHIP_H
		c.lbl.maptext_y = 4
		intent_chips += c
		screen += c
		screen += c.lbl

client/proc/ResetIntentChips()
	if(intent_chips)
		for(var/atom/movable/shud/intentchip/c in intent_chips)
			if(c.lbl)
				screen -= c.lbl
				del c.lbl
			screen -= c
			del c
		intent_chips = null

client/proc/PlaceIntentChips()
	if(!intent_chips) return
	var/list/v = splittext("[view]", "x")
	if(v.len < 2) return
	var/th = text2num(v[2])
	if(!th) return
	var/row = max(th - (MCARD_TILES_TALL - 1), 1)
	var/total = 4 * INTENT_CHIP_W + 3 * INTENT_CHIP_GAP
	var/start = MCARD_MARGIN_X + round((MCARD_W - total) / 2)
	var/ypix = -(MCARD_MARGIN_Y + INTENT_CHIP_BELOW + INTENT_CHIP_H)  // sit just below the card's bottom edge
	var/i = 0
	for(var/atom/movable/shud/intentchip/c in intent_chips)
		var/sl = "1:[start + i * (INTENT_CHIP_W + INTENT_CHIP_GAP)],[row]:[ypix]"
		c.screen_loc = sl
		if(c.lbl) c.lbl.screen_loc = sl
		i++

client/proc/UpdateIntentChips()
	if(!intent_chips || !mob) return
	for(var/atom/movable/shud/intentchip/c in intent_chips)
		var/col = "#8be9ff"
		switch(c.action)
			if("injure") col = (mob.WoundIntent >= 1) ? "#ff5050" : "#7f8c9a"
			if("kill")   col = (mob.Lethal >= 1) ? "#ff5050" : "#7f8c9a"
			if("rp")     col = (mob.PureRPMode == 1) ? "#55ee55" : "#7f8c9a"
		if(c.lbl) c.lbl.maptext = "<center><span style=\"[INTENT_FONT]; color:[col]\">[c.labeltext]</span></center>"

client/proc/IntentChipAction(action)
	if(!mob) return
	var/mob/Players/p = mob
	if(!istype(p)) return
	switch(action)
		if("injure") spawn() p.WoundIntent()
		if("kill")   spawn() p.LethalityToggle()
		if("rp")     spawn() p.ToggleRPMode()
		if("count")  spawn() p.Countdown()

/var/MDEBUFF_FONT_RESOURCE = 'HUD/PixelOperator8.ttf'
#define MDEBUFF_FONT "font-family:'Pixel Operator 8'; font-size:6pt"
#define MDEBUFF_ICON 16
#define MDEBUFF_GAP 4
#define MDEBUFF_NUM_W 16   // reserved width for a stack count
#define MDEBUFF_START_X 76 // first row starts under the nameplate's left edge
#define MDEBUFF_ROW2_X 19  // rows below the first start near the portrait's left edge
#define MDEBUFF_END_X 254  // wrap before here, fits 5 icons on the top row
#define MDEBUFF_ROW0_Y 27
#define MDEBUFF_ROW1_Y 10  // 1px under row 1 so it never clips
#define MDEBUFF_ROW_H 19   // vertical pitch for rows below the second

/atom/movable/shud/debuffnum
	mouse_opacity = 0
	maptext_width = 28
	maptext_height = 16
	pixel_x = 17 // sits just right of the 16px icon
	pixel_y = 1
	New()
		..()
		filters = filter(type="outline", size=1, color="#000000")

/atom/movable/shud/debufficon
	mouse_opacity = 1 // right-clickable for the info panel
	layer = MCARD_LAYER + 0.6
	var/debuff_name
	var/debuff_desc
	var/atom/movable/shud/debuffnum/num
	New()
		..()
		num = new
		num.layer = MCARD_LAYER + 0.61
		vis_contents += num
	Del()
		if(num)
			vis_contents -= num
			del num
		..()
	Click(location, control, params)
		if(!usr) return
		if(params && findtext(params, "right=1"))
			if(usr.client && usr.client.debuff_panel_name == debuff_name)
				usr.client.HideDebuffPanel()
			else if(usr.client)
				usr.client.ShowDebuffPanel(src)

// timed-buff strip
#define TBUFF_ICON 32
#define TBUFF_GAP 4
#define TBUFF_PER_ROW 4
#define TBUFF_BELOW_INTENT 4   // gap between the intent chip row's bottom and the first buff row
#define TBUFF_NUM_FONT "font-family:'Pixel Operator 8'; font-size:6pt"

/atom/movable/shud/tbuffnum
	mouse_opacity = 0           // clicks fall through to the icon
	maptext_width = 30
	maptext_height = 9
	maptext_x = 1
	maptext_y = 1               // bottom-right corner of the 32px icon
	New()
		..()
		filters = filter(type="outline", size=1, color="#000000")

/atom/movable/shud/tbufficon
	mouse_opacity = 1           // right-clickable for the reused buff info panel
	layer = MCARD_LAYER + 0.6
	var/obj/Skills/Buffs/buff
	var/atom/movable/shud/tbuffnum/num
	New()
		..()
		num = new
		num.layer = MCARD_LAYER + 0.62
		vis_contents += num
	Del()
		if(num)
			vis_contents -= num
			del num
		..()
	Click(location, control, params)
		if(!usr || !usr.client || !buff) return
		if(params && findtext(params, "right=1"))
			if(usr.client.skinfo_skill == buff)
				usr.client.CloseSkillInfo()
			else
				usr.client.ShowBuffInfo(buff)   // same boosts + passives panel as the skill menu

mob/proc/GetTimedBuffs()
	var/list/out = list()
	for(var/obj/Skills/Buffs/b in GetMenuBuffs())
		if(IsStripBuff(b))
			out += b

	out += GetActiveSpiritCommands()
	return out

client/proc/UpdateTimedBuffs()
	return

client/proc/GetActiveDebuffs(mob/m)
	var/list/out = list()
	if(!m) m = mob
	if(!m) return out
	if(m.Bleed > 0) out += list(list('HUD/debuff_bleed.png', "Bleed", "[round(m.Bleed)]"))
	var/vb = max(0, m.Burn - m.SilentBurnAmount)
	if(vb > 0) out += list(list('HUD/debuff_burn.png', "Burn", "[round(vb)]"))
	var/vp = max(0, m.Poison - m.SilentPoisonAmount)
	if(vp > 0) out += list(list('HUD/debuff_poison.png', "Poison", "[round(vp)]"))
	if(m.Shatter > 0) out += list(list('HUD/debuff_shatter.png', "Shatter", "[round(m.Shatter)]"))
	if(m.Shock > 0) out += list(list('HUD/debuff_shock.png', "Shock", "[round(m.Shock)]"))
	if(m.Slow > 0) out += list(list('HUD/debuff_chill.png', "Chill", "[round(m.Slow)]"))
	if(m.Crippled > 0) out += list(list('HUD/debuff_cripple.png', "Cripple", "[round(m.Crippled)]"))
	if(m.Doomed > 0) out += list(list('HUD/debuff_doom.png', "Doom", "[round(m.Doomed)]"))
	if(m.DownToEarth > 0) out += list(list('HUD/debuff_downtoearth.png', "Down to Earth", "[round(m.DownToEarth)]"))
	if(m.Frenzy > 0) out += list(list('HUD/debuff_frenzy.png', "Frenzy", "[round(m.Frenzy)]"))
	if(m.Confused > 0) out += list(list('HUD/debuff_confuse.png', "Confuse", "[round(m.Confused)]"))
	if(m.Sheared > 0 && !(m.Frenzy > 0 && !m.IsDarkDragonPlayer())) out += list(list('HUD/debuff_sheared.png', "Sheared", "[round(m.Sheared)]"))
	if(m.Oxygen != 100) out += list(list('HUD/debuff_oxygen.png', "Oxygen", "[round(m.Oxygen)]"))
	if(m.Stunned) out += list(list('HUD/debuff_stun.png', "Stun", null))
	if(m.passive_handler && m.passive_handler.Get("Disarmed")) out += list(list('HUD/debuff_disarm.png', "Disarm", null))
	if(m.Stasis > 0) out += list(list('HUD/debuff_stasis.png', "Stasis", null))
	if(m.passive_handler && m.passive_handler.Get("Silenced")) out += list(list('HUD/debuff_silence.png', "Silence", null))
	if(m.FindSkill(/obj/Skills/Buffs/SlotlessBuffs/Autonomous/Debuff/Charmed)) out += list(list('HUD/debuff_charmed.png', "Charmed", null))
	if(m.FindSkill(/obj/Skills/Buffs/SlotlessBuffs/Autonomous/Blinded)) out += list(list('HUD/debuff_blind.png', "Blind", null))
	if(m.CheckSlotless("Tilted")) out += list(list('HUD/debuff_tilted.dmi', "Tilted", null))

	return out

client/proc/UpdateDebuffs()
	return

#define MDEBUFF_LINE_H 16    // px per wrapped description line
#define MDEBUFF_PANEL_GAP 4  // px gap between the card's bottom and the panel's top

/atom/movable/shud/dppart
	mouse_opacity = 0
	layer = MCARD_LAYER + 1.1
/atom/movable/shud/dptext
	parent_type = /atom/movable/shud/dppart
	New()
		..()
		filters = filter(type="outline", size=1, color="#000000")
/atom/movable/shud/debuffpanel
	mouse_opacity = 2 // right-click anywhere on the panel closes it
	layer = MCARD_LAYER + 1.0
	Click(location, control, params)
		if(params && findtext(params, "right=1"))
			if(usr && usr.client)
				usr.client.HideDebuffPanel()

client/proc/GetDebuffDesc(name)
	switch(name)
		if("Bleed") return "Deals damage over time, increases injury with each step taken."
		if("Burn") return "Deals damage over time."
		if("Poison") return "Deals damage over time."
		if("Shatter") return "Lowers endurance in proportion with stack amount."
		if("Shock") return "Lowers offense in proportion with stack amount. Paralyzes briefly when it nears full."
		if("Chill") return "Lowers speed in proportion with stack amount."
		if("Cripple") return "Reduces movement speed."
		if("Doom") return "Halves Vaizard Health, quarters mana, and reduces God Ki at max stacks."
		if("Down to Earth") return "Immune to Doom until this debuff expires."
		if("Frenzy") return "Deals damage over time, applies Shearing, only cleared by attacking. On Dark Dragons, increases STR/OFF/SPD."
		if("Confuse") return "Chance to move in a random direction on movement."
		if("Sheared") return "Reduces incoming healing."
		if("Oxygen") return "Lose energy and fatigue below 10 oxygen, KO at 0."
		if("Stun") return "Unable to act, can be cleansed with After Image Strike."
		if("Disarm") return "Skills that require weapons deal reduced damage."
		if("Charmed") return "Slowly move towards the charmer, unable to control movement. You can still attack."
		if("Tilted") return "Lowers endurance and offense, increases attack and Energy Charge speed."
		if("Stasis") return "Unable to act, immune to most other statuses and damage."
		if("Silence") return "Cannot use any skills."
		if("Blind") return "Reduced Flow, Instinct, FluidForm, and Defense stat."
	return ""

client/proc/HideDebuffPanel()
	debuff_panel_name = null
	if(debuff_panel_objs)
		while(debuff_panel_objs.len)
			var/atom/movable/o = debuff_panel_objs[debuff_panel_objs.len]
			debuff_panel_objs.len--
			screen -= o
			del o
		debuff_panel_objs = null

client/proc/GetDebuffLines(name)
	switch(name)
		if("Burn", "Poison", "Cripple", "Sheared", "Silence") return 1
		if("Doom", "Charmed") return 3
		if("Frenzy") return 4
	return 2

client/proc/ShowDebuffPanel(atom/movable/shud/debufficon/di)
	HideDebuffPanel()
	if(!di || !card || !mob) return
	var/list/v = splittext("[view]", "x")
	if(v.len < 2) return
	var/th = text2num(v[2])
	if(!th) return
	var/lines = GetDebuffLines(di.debuff_name)
	var/content = lines * MDEBUFF_LINE_H
	var/ph = content + 36                            // panel height: 8 + 16 name + 4 gap + content + 8
	var/toprow = content + 12                        // panel-local y from the bottom of the symbol/name row
	var/ptop = MCARD_TILES_TALL * world.icon_size + MCARD_MARGIN_Y + MDEBUFF_PANEL_GAP // panel top, px below the view top
	var/pbot = ptop + ph
	var/ptiles = round(pbot / world.icon_size)
	if(ptiles * world.icon_size < pbot) ptiles++                                       // ceil to whole tiles
	var/prow = max(th - ptiles + 1, 1)
	var/poff = (th - prow + 1) * world.icon_size - pbot                                // slide up so the panel bottom lands at pbot
	debuff_panel_objs = list()
	debuff_panel_name = di.debuff_name
	var/icon/bg
	switch(lines)
		if(1) bg = 'HUD/debuff_panel_1.png'
		if(2) bg = 'HUD/debuff_panel_2.png'
		if(3) bg = 'HUD/debuff_panel_3.png'
		else  bg = 'HUD/debuff_panel_4.png'
	var/atom/movable/shud/debuffpanel/P = new
	P.icon = bg
	P.screen_loc = "1:[MCARD_MARGIN_X],[prow]:[poff]"
	debuff_panel_objs += P
	var/atom/movable/shud/dppart/S = new
	S.icon = di.icon
	S.screen_loc = "1:[MCARD_MARGIN_X + 12],[prow]:[poff + toprow]"
	debuff_panel_objs += S
	var/atom/movable/shud/dptext/N = new
	N.maptext_width = 195
	N.maptext_height = 16
	N.maptext_x = 33
	N.maptext_y = toprow
	N.screen_loc = P.screen_loc
	N.maptext = "<span style=\"[MCARD_FONT]; color:#ffffff\">[di.debuff_name]</span>"
	debuff_panel_objs += N
	var/atom/movable/shud/dptext/D = new
	D.maptext_width = 216
	D.maptext_height = content
	D.maptext_x = 12
	D.maptext_y = 8
	D.screen_loc = P.screen_loc
	D.maptext = "<span style=\"[MCARD_FONT]; color:#ffffff\">[GetDebuffDesc(di.debuff_name)]</span>"
	debuff_panel_objs += D
	for(var/atom/movable/o in debuff_panel_objs)
		screen += o
	KineticEntrance(debuff_panel_objs)

