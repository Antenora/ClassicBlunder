/proc/GameUIPadArt(key, pad)
	var/k = "pad:[key]:[pad]"
	if(!gameui_built[k])
		var/list/sz = GameUIArtSize(key)
		var/icon/out = GameUICanvas(sz[1] + 2 * pad, sz[2] + 2 * pad)
		out.Blend(icon(GameUIArt(key)), ICON_OVERLAY, pad + 1, pad + 1)
		gameui_built[k] = fcopy_rsc(out)
	return gameui_built[k]

/datum/gameui_state/hud/var/list/ally_mobs = list()
/datum/gameui_state/hud/var/mob/tgt
/datum/gameui_state/hud/var/list/cells = list()

/datum/gameui_state/hud/proc/Face(name, mob/O, kind = "face")
	var/atom/movable/gameui_piece/hud/Q = P[name]
	if(!Q)
		return
	var/key = O ? "\ref[O]|\ref[O.CharPortrait]|[O.portrait_state]|[geo["set"]]" : ""
	if(Q.sig == key && !snap)
		return
	Q.sig = key
	if(!O)
		Show(name, 0)
		Q.overlays = null
		return
	var/list/v = LayerAt(name)
	if(!v)
		return
	var/list/sz = GameUIArtSize(v[1])
	var/pad = GAMEUI_HUD_PAD
	var/Wc = sz[1] + 2 * pad
	var/Hc = sz[2] + 2 * pad
	var/pic = O.GetPortrait()
	var/list/ps = GameUIIconSize(pic)
	var/pw = ps[1]
	var/ph = ps[2]
	var/cx
	var/cy
	var/k
	if(kind == "card")
		var/list/cf = doc["card"]["face"][geo["set"]]
		cx = cf["cx"]
		cy = cf["cy"]
		k = max(1, round(cf["slot"] / max(pw, ph) + 0.5))
	else
		cx = sz[1] / 2
		cy = sz[2] / 2
		k = max(1, round(2 * geo["ss"] + 0.5))
	var/image/I = image(pic)
	I.appearance_flags = PIXEL_SCALE
	I.plane = FLOAT_PLANE
	I.layer = FLOAT_LAYER
	I.transform = matrix(k, 0, 0, 0, k, 0)
	I.pixel_x = round(pad + cx - pw / 2)
	I.pixel_y = round(Hc - (pad + cy) - ph / 2)
	Q.icon = GameUIBlankIcon(Wc, Hc)
	Q.appearance_flags = PIXEL_SCALE | KEEP_TOGETHER
	Q.overlays = list(I)
	Q.filters = filter(type = "alpha", icon = GameUIPadArt(v[1], pad))
	Q.fx = v[2] - pad
	Q.fy = v[3] - pad
	Q.fw = Wc
	Q.fh = Hc
	Place(Q)
	Show(name, 1)

/datum/gameui_state/hud/proc/ClearGauge(g)
	V -= "g:[g]"
	for(var/suf in list("_track", "_fill", "_ghost", "_dead", "_shield", "_rim"))
		Show("[g][suf]", 0)

/datum/gameui_state/hud/proc/Frac(a, b)
	if(!b)
		return 0
	return clamp(a / b, 0, 1)

/datum/gameui_state/hud/proc/SyncCard()
	var/mob/M = C.mob
	var/hp = 0
	try
		hp = M.HealthPct() / 100
	catch
		hp = M.Health / 100
	var/shield = max(0, (M.VaizardHealth + M.BioArmor) / 100)
	var/inj = clamp(M.TotalInjury / 100, 0, 0.9)
	var/en = Frac(M.Energy, M.EnergyMax)
	var/ftg = clamp(M.TotalFatigue / 100, 0, 0.9)
	var/cap = 0
	try
		cap = M.ManaCap()
	catch
		cap = M.ManaMax
	var/mp = Frac(M.ManaAmount, cap)
	var/watch = M.AllowObservers ? 1 : 0
	var/guarding = M.Guarding || M.GuardMeter > 0
	var/pw = 0
	if(!guarding)
		try
			pw = round(M.GetCardPower(), 1)
		catch
			pw = 100
	if(Unchanged("fp:card", "[hp]|[shield]|[inj]|[en]|[ftg]|[mp]|[watch]|[guarding]|[M.GuardMeter]|[pw]|[M.Lethal]|[M.WoundIntent]|[M.PureRPMode]|[M.StyleActive]|[M.name]|\ref[M.CharPortrait]|[M.portrait_state]"))
		return
	Show("card_back", 1)
	Show("card_front", 1)
	Show("card_hp_track", 1)
	Show("card_en_track", 1)
	Show("card_mp_track", 1)
	Face("card_face", M, "card")
	Gauge("card_hp", hp, inj, shield, 1, "card_front")
	Gauge("card_en", en, ftg, 0, 0)
	Gauge("card_mp", mp, 0, 0, 0)
	CardNumber("hp_pct", hp)
	CardNumber("en_pct", en)
	CardNumber("mp_pct", mp)
	Show("watchers", watch)
	var/list/N = doc["card"]["name"][geo["set"]]
	var/nm = Fit("[M.name]", "bold", N["px"], watch ? N["room_watchers"] : N["room"])
	Txt("tx_name", nm, "bold", N["px"], N["color"], "left", N["x"], N["cy"], 0, null, "LT")
	if(guarding)
		Show("guard_label", 1)
		Show("card_guard_track", 1)
		Gauge("card_guard", Frac(M.GuardMeter, glob.GUARD_METER_MAX), 0, 0, 0)
		for(var/i = 1 to 5)
			Txt("tx_cap[i]", null, "reg", 1, "#ffffff", "left", 0, 0, 0, null)
	else
		Show("guard_label", 0)
		ClearGauge("card_guard")
		Caption(M, pw)

/datum/gameui_state/hud/proc/CardNumber(bind, v)
	var/n = round(clamp(v, 0, 1) * 100 + 0.5)
	var/key = "n:[bind]"
	var/old = V[key]
	if(old == n && !snap)
		return
	V[key] = n
	Count("tx_[bind]", bind, old, n)

/datum/gameui_state/hud/proc/Caption(mob/M, pw)
	var/list/CP = doc["card"]["caption"][geo["set"]]
	var/list/words = list()
	words += list(list("Power [pw]%", "reg", CP["color"]))
	if(M.Lethal >= 1)
		words += list(list("Kill", "bold", CP["state_color"]))
	else if(M.WoundIntent >= 1)
		words += list(list("Injure", "bold", CP["state_color"]))
	if(M.PureRPMode == 1)
		words += list(list("RP", "bold", CP["state_color"]))
	var/ss = geo["ss"]
	var/px = CP["px"]
	var/gap = CP["gap"]
	var/fixed = 0
	for(var/list/w in words)
		fixed += TextW(w[1], w[2], px, 0) / ss
	fixed += gap * max(0, words.len - 1)
	var/style = M.StyleActive
	if(istext(style) && length(style))
		var/left = CP["room"] - fixed - (words.len ? gap : 0)
		if(left > 40)
			words.Insert(1, list(list(Fit(style, "reg", px, left), "reg", CP["color"])))
	var/x = CP["x"]
	for(var/i = 1 to 5)
		if(i > words.len)
			Txt("tx_cap[i]", null, "reg", px, "#ffffff", "left", 0, 0, 0, null)
			continue
		var/list/w = words[i]
		Txt("tx_cap[i]", w[1], w[2], px, w[3], "left", x, CP["cy"], 0, null, "LT")
		x += TextW(w[1], w[2], px, 0) / ss + gap

/datum/gameui_state/hud/proc/StatusItems(mob/M)
	var/list/out = list()
	for(var/obj/Skills/Buffs/b in M.GetTimedBuffs())
		var/list/it = list()
		if(istype(b, /obj/Skills/Buffs/SpiritCommands/Instant))
			it["icon"] = 'HUD/spirit_commands.dmi'
			it["state"] = "[b.name]"
			it["end"] = 0
		else
			it["icon"] = SkillMenuIcon(b)
			it["state"] = SkillMenuIconState(b)
			var/rem = b.TimerLimit - b.Timer
			it["end"] = (rem > 0) ? world.time + rem * 10 : 0
		it["k"] = 1
		it["key"] = "b\ref[b]"
		out += list(it)
	for(var/list/d in C.GetActiveDebuffs(M))
		var/list/it = list()
		it["icon"] = d[1]
		it["state"] = (d.len >= 4) ? d[4] : ""
		it["k"] = 2
		it["count"] = d[3]
		it["key"] = "d[d[2]]"
		it["end"] = 0
		out += list(it)
	return out

/datum/gameui_state/hud/proc/CellIcon(name, list/it, x, y)
	var/atom/movable/gameui_piece/hud/Q = P[name]
	if(!Q)
		return
	var/sig = "[it["key"]]|[it["icon"]]|[it["state"]]|[x],[y]|[geo["set"]]"
	if(Q.sig == sig && !snap)
		return
	var/fresh = !Q.want
	Q.sig = sig
	Q.icon = it["icon"]
	Q.icon_state = it["state"]
	var/k = it["k"]
	var/list/sz = GameUIIconSize(it["icon"])
	var/ss = geo["ss"]
	var/cell = doc["status"]["cell"]
	var/cx = round((x + cell / 2) * ss + 0.5)
	var/cy = round((y + cell / 2) * ss + 0.5)
	Q.fx = cx - sz[1] / 2
	Q.fy = cy - sz[2] / 2
	Q.fw = sz[1]
	Q.fh = sz[2]
	Q.icx = cx
	Q.icy = cy
	Q.transform = matrix(k, 0, 0, 0, k, 0)
	Place(Q)
	Show(name, 1)
	if(fresh && !snap)
		var/list/M = doc["motion"]
		Q.alpha = 0
		Q.transform = matrix(k * 0.92, 0, 0, 0, k * 0.92, 0)
		animate(Q, alpha = 255, transform = matrix(k, 0, 0, 0, k, 0), time = GameUINum(M["buff_in"], 1.6), easing = BACK_EASING | EASE_OUT)

/datum/gameui_state/hud/proc/SecChain(name, end, x, cy, px)
	var/atom/movable/gameui_piece/hud/Q = P[name]
	if(!Q)
		return
	var/key = "c:[name]"
	var/list/old = V[key]
	var/now = world.time
	if(old && abs(old[1] - end) < 10 && old[2] > now + 20 && !snap)
		return
	var/rem = end - now
	if(rem <= 0)
		V -= key
		Txt(name, null, "bold", px, "#ffffff", "center", 0, 0, 0, null)
		return
	var/secs = -round(-rem / 10)
	Txt(name, "[secs]", "bold", px, "#ffffff", "center", x, cy, 0, doc["ink_color"], "LT")
	var/first = rem - (secs - 1) * 10
	var/steps = min(secs - 1, GAMEUI_HUD_SEC_STEPS)
	var/fam_color = "#ffffff"
	var/t = first
	for(var/i = 1 to steps)
		var/txt = "[secs - i]"
		if(i == 1)
			animate(Q, maptext = MapText(txt, "bold", px, fam_color, "center"), time = first)
		else
			animate(maptext = MapText(txt, "bold", px, fam_color, "center"), time = 10)
			t += 10
	Q.sig = null
	var/list/mine = list(end, now + t)
	V[key] = mine
	if(secs - 1 > steps)
		spawn(t - 20)
			if(started && V[key] == mine)
				SecChain(name, end, x, cy, px)

/datum/gameui_state/hud/proc/Blink(name, end)
	var/atom/movable/gameui_piece/hud/Q = P[name]
	if(!Q)
		return
	var/key = "bl:[name]"
	var/list/M = doc["motion"]
	var/lead = GameUINum(M["blink"], 5) * 10
	if(!end)
		if(V[key])
			V -= key
			animate(Q, alpha = 255, time = 1)
		return
	if(V[key] == end && !snap)
		return
	V[key] = end
	var/wait = end - lead - world.time
	if(wait > 0)
		animate(Q, alpha = 255, time = 1)
		spawn(wait)
			if(Q && started && V[key] == end)
				BlinkNow(Q)
		return
	BlinkNow(Q)

/datum/gameui_state/hud/proc/BlinkNow(atom/movable/gameui_piece/hud/Q)
	var/low = round(255 * GameUINum(doc["motion"]["blink_low"], 0.45))
	animate(Q, alpha = low, time = 2.5, loop = -1, easing = SINE_EASING)
	animate(alpha = 255, time = 2.5, easing = SINE_EASING)

/datum/gameui_state/hud/proc/SyncStatus()
	var/mob/M = C.mob
	var/list/items = StatusItems(M)
	var/list/fp = list()
	for(var/list/it in items)
		fp += "[it["key"]]|[it["icon"]]|[it["state"]]|[it["end"] ? round(it["end"] / 10) : 0]|[it["count"]]"
	if(Unchanged("fp:status", jointext(fp, ";")))
		return
	var/list/S = doc["status"]
	var/cap = S["cap"]
	var/n = items.len
	var/shown = (n <= cap) ? n : cap - 1
	var/px = S["px"][geo["set"]]
	for(var/i = 1 to cap)
		var/col = (i - 1) % S["per_row"]
		var/row = round((i - 1) / S["per_row"])
		var/x = S["x"] + col * S["pitch"]
		var/y = S["y"] + row * S["row"]
		if(i > shown)
			Show("st[i]", 0)
			var/atom/movable/gameui_piece/hud/SQ = P["st[i]"]
			SQ.sig = null
			V -= "bl:st[i]"
			V -= "c:st[i]_n"
			Txt("st[i]_n", null, "bold", px, "#ffffff", "center", 0, 0, 0, null)
			continue
		var/list/it = items[i]
		CellIcon("st[i]", it, x, y)
		Blink("st[i]", it["end"])
		if(it["end"])
			SecChain("st[i]_n", it["end"], x + S["cell"] / 2, y + S["count_dy"], px)
		else
			V -= "c:st[i]_n"
			Txt("st[i]_n", it["count"], "bold", px, "#ffffff", "center", x + S["cell"] / 2, y + S["count_dy"], 0, doc["ink_color"], "LT")
	if(n > cap)
		var/col = (cap - 1) % S["per_row"]
		var/row = round((cap - 1) / S["per_row"])
		Txt("st_plus", "+[n - shown]", "bold", S["plus_px"][geo["set"]], "#ffffff", "center", S["x"] + col * S["pitch"] + S["cell"] / 2, S["y"] + row * S["row"] + S["cell"] / 2, 0, doc["ink_color"], "LT")
	else
		Txt("st_plus", null, "bold", 1, "#ffffff", "center", 0, 0, 0, null)

/datum/gameui_state/hud/proc/AllyNames(i)
	return list("a[i]_dia", "a[i]_face", "a[i]_brk", "a[i]_leader")

/datum/gameui_state/hud/proc/SyncAllies()
	var/mob/M = C.mob
	var/list/mobs = list()
	var/Party/PT = M.party
	if(PT && PT.members)
		for(var/mob/O in PT.members)
			if(O != M && mobs.len < 3)
				mobs += O
	ally_mobs = mobs
	var/list/hps = list()
	var/list/ens = list()
	var/list/fp = list()
	for(var/mob/O in mobs)
		var/ohp = 0
		try
			ohp = O.HealthPct() / 100
		catch
			ohp = O.Health / 100
		var/oen = Frac(O.Energy, O.EnergyMax)
		hps += ohp
		ens += oen
		fp += "\ref[O]|[O.name]|[PT && PT.leader == O]|[ohp]|[oen]|[M.Target == O]|\ref[O.CharPortrait]|[O.portrait_state]"
	if(Unchanged("fp:allies", jointext(fp, ";")))
		return
	var/list/A = doc["allies"]
	for(var/i = 0 to 2)
		var/mob/O = (i < mobs.len) ? mobs[i + 1] : null
		var/key = "ally[i]"
		var/was = V[key]
		if(!O)
			if(was)
				V -= key
				AllyHide(i)
			continue
		var/fresh = (was != "\ref[O]")
		V[key] = "\ref[O]"
		Show("a[i]_dia", 1)
		Show("a[i]_hp_track", 1)
		Show("a[i]_en_track", 1)
		ShowHit("a[i]_hit", 1)
		var/atom/movable/gameui_piece/hud/H = P["a[i]_hit"]
		H.row = i
		Face("a[i]_face", O)
		var/lead = (PT && PT.leader == O) ? 1 : 0
		Show("a[i]_leader", lead)
		var/list/R = A["rows"]["[i]"]
		var/list/T = doc["texts"]["a[i]_name"]
		var/nm = Fit("[O.name]", T["role"], T["set"][geo["set"]]["px"], lead ? R["room_leader"] : R["room"])
		TextSpec("tx_a[i]_name", "a[i]_name", nm)
		var/hp = hps[i + 1]
		var/en = ens[i + 1]
		if(fresh)
			V -= "g:a[i]_hp"
			V -= "g:a[i]_en"
		Gauge("a[i]_hp", hp, 0, 0, 1)
		Gauge("a[i]_en", en, 0, 0, 0)
		TextSpec("tx_a[i]_hp_pct", "a[i]_hp_pct", Pct(hp))
		TextSpec("tx_a[i]_en_pct", "a[i]_en_pct", Pct(en))
		Show("a[i]_brk", M.Target == O)
		if(fresh && !snap)
			AllyFade(i, 1)

/datum/gameui_state/hud/proc/AllyPieces(i)
	. = AllyNames(i)
	for(var/g in list("a[i]_hp", "a[i]_en"))
		for(var/suf in list("_track", "_fill", "_ghost", "_dead"))
			. += "[g][suf]"
	. += list("tx_a[i]_name", "tx_a[i]_hp_pct", "tx_a[i]_en_pct")

/datum/gameui_state/hud/proc/AllyFade(i, on)
	var/list/M = doc["motion"]
	for(var/name in AllyPieces(i))
		var/atom/movable/gameui_piece/hud/Q = P[name]
		if(!Q || !Q.want)
			continue
		var/a = Q.alpha
		Q.alpha = 0
		animate(Q, alpha = a, time = GameUINum(M["ally_in"], 1.6), easing = CUBIC_EASING | EASE_OUT)

/datum/gameui_state/hud/proc/AllyHide(i)
	ShowHit("a[i]_hit", 0)
	for(var/name in AllyPieces(i))
		var/atom/movable/gameui_piece/hud/Q = P[name]
		if(!Q)
			continue
		if(Q.kind == "text")
			Txt(name, null, "bold", 1, "#ffffff", "left", 0, 0, 0, null)
		else
			Show(name, 0)
		Q.sig = null
	V -= "g:a[i]_hp"
	V -= "g:a[i]_en"

/datum/gameui_state/hud/proc/AllyClick(i, right)
	var/list/mobs = list()
	var/mob/M = C.mob
	if(M.party && M.party.members)
		for(var/mob/O in M.party.members)
			if(O != M && mobs.len < 3)
				mobs += O
	if(i >= mobs.len)
		return
	var/mob/O = mobs[i + 1]
	if(right)
		C.TogglePartyManage(O)
	else
		C.TargetPartyMember(O)
		SyncAll()

/datum/gameui_state/hud/proc/TargetPieces()
	. = list("t_face", "t_dia", "t_info")
	for(var/g in list("t_hp", "t_en", "t_guard"))
		for(var/suf in list("_track", "_fill", "_ghost", "_dead", "_shield", "_rim"))
			. += "[g][suf]"
	. += list("tx_t_name", "tx_t_hp_pct", "tx_t_en_pct", "tx_t_status")
	for(var/k = 1 to 7)
		. += "td[k]"
		. += "td[k]_n"
	for(var/k = 1 to 4)
		. += "tr[k]"

/datum/gameui_state/hud/proc/TargetHide(fade)
	var/list/M = doc["motion"]
	for(var/name in TargetPieces())
		var/atom/movable/gameui_piece/hud/Q = P[name]
		if(!Q || !Q.want)
			continue
		Q.want = 0
		Q.sig = null
		Q.token++
		if(fade)
			animate(Q, alpha = 0, time = GameUINum(M["target_out"], 0.8), easing = QUAD_EASING | EASE_IN)
		else
			animate(Q)
			Q.alpha = 0
	for(var/g in list("t_hp", "t_en", "t_guard"))
		V -= "g:[g]"
	V -= "c:tdeb"
	V -= "t:rows"

/datum/gameui_state/hud/proc/ValidTarget(mob/T)
	var/mob/M = C.mob
	return T && ismob(T) && T != M && (isplayer(T) || istype(T, /mob/Player))

/datum/gameui_state/hud/proc/SyncTarget()
	var/mob/M = C.mob
	var/mob/T = M.Target
	if(!ValidTarget(T))
		V -= "fp:target"
		if(tgt)
			tgt = null
			TargetHide(!snap)
		return
	var/hp = 0
	try
		hp = T.HealthPct() / 100
	catch
		hp = T.Health / 100
	var/fake = T.passive_handler && T.passive_handler.Get("Health Obfuscation")
	var/en = Frac(T.Energy, T.EnergyMax)
	var/gd = T.Guarding || T.GuardMeter > 0
	var/showinj = !(T.HasFakePeace() || (T.WoundIntent == 0 && !T.SwordWounds() && !T.CursedWounds() && !(M.IsEvil() && T.HasPurity())))
	var/showltl = !(T.HasFakePeace() || (T.Lethal == 0 && !T.CursedWounds() && !(M.IsEvil() && T.HasPurity())))
	var/d = get_dist(M, T)
	var/list/debs = C.GetActiveDebuffs(T)
	var/list/rows = ScannerRows(T)
	var/list/fp = list("\ref[T]|[T.name]|[hp]|[fake]|[en]|[gd]|[T.GuardMeter]|[showinj]|[showltl]|[T.PureRPMode]|[d]|\ref[T.CharPortrait]|[T.portrait_state]")
	for(var/list/dd in debs)
		fp += "[dd[1]]|[dd[2]]|[dd[3]]|[(dd.len >= 4) ? dd[4] : ""]"
	for(var/list/rr in rows)
		fp += "[rr[1]]|[rr[2]]"
	if(Unchanged("fp:target", jointext(fp, ";")) && T == tgt)
		return
	var/fresh = (T != tgt)
	if(fresh && tgt)
		TargetHide(0)
	tgt = T
	var/list/TG = doc["target"]
	Face("t_face", T)
	Show("t_dia", 1)
	Show("t_info", 1)
	Show("t_hp_track", 1)
	Show("t_en_track", 1)
	var/list/NT = doc["texts"]["t_name"]
	TextSpec("tx_t_name", "t_name", Fit("[T.name]", NT["role"], NT["set"][geo["set"]]["px"], TG["name_room"]))
	Gauge("t_hp", fake ? 1 : hp, 0, 0, 1)
	Gauge("t_en", en, 0, 0, 0)
	TextSpec("tx_t_hp_pct", "t_hp_pct", fake ? "???%" : Pct(hp))
	TextSpec("tx_t_en_pct", "t_en_pct", Pct(en))
	var/shift = 0
	if(gd)
		Show("t_guard_track", 1)
		Gauge("t_guard", Frac(T.GuardMeter, glob.GUARD_METER_MAX), 0, 0, 0)
		shift = TG["guard_shift"]
	else
		ClearGauge("t_guard")
	var/list/parts = list()
	if(showltl)
		parts += "Kill"
	else if(showinj)
		parts += "Injure"
	if(T.PureRPMode)
		parts += "RP"
	parts += "[d] [d == 1 ? "Tile" : "Tiles"]"
	var/list/ST = doc["texts"]["t_status"]
	var/list/sst = ST["set"][geo["set"]]
	Txt("tx_t_status", jointext(parts, "   "), ST["role"], sst["px"], ST["color"], ST["align"], sst["x"], sst["cy"] + shift, sst["w"], ST["stroke"], "RT")
	var/down = TG["y"] + TG["status"] + shift + 22
	var/per = TG["per_row"]
	var/nd = min(debs.len, per)
	var/list/S = doc["status"]
	var/px = S["px"][geo["set"]]
	for(var/k = 1 to 7)
		if(k > nd)
			Show("td[k]", 0)
			var/atom/movable/gameui_piece/hud/TQ = P["td[k]"]
			TQ.sig = null
			Txt("td[k]_n", null, "bold", px, "#ffffff", "center", 0, 0, 0, null)
			continue
		var/list/dd = debs[k]
		var/list/it = list("icon" = dd[1], "state" = (dd.len >= 4) ? dd[4] : "", "k" = 2, "key" = "t[dd[2]]")
		var/x = TG["debuff_left"] + (per - nd + k - 1) * S["pitch"]
		CellIcon("td[k]", it, x + DX("RT"), down)
		Txt("td[k]_n", dd[3], "bold", px, "#ffffff", "center", x + S["cell"] / 2, down + S["count_dy"], 0, doc["ink_color"], "RT")
	if(nd)
		down += S["row"]
	for(var/k = 1 to 4)
		if(k > rows.len)
			Txt("tr[k]", null, "reg", 1, "#ffffff", "right", 0, 0, 0, null)
			continue
		var/list/r = rows[k]
		Txt("tr[k]", r[1], TG["rows_role"], TG["rows_px_set"][geo["set"]], r[2], "right", TG["x"], down + 12 + (k - 1) * TG["row_pitch"], TG["right"], doc["ink_color"], "RT")
	if(fresh && !snap)
		TargetIn()

/datum/gameui_state/hud/proc/TargetIn()
	var/list/M = doc["motion"]
	var/t = GameUINum(M["target_in"], 1.2)
	for(var/name in TargetPieces())
		var/atom/movable/gameui_piece/hud/Q = P[name]
		if(!Q || !Q.want)
			continue
		var/a = Q.alpha
		Q.alpha = 0
		animate(Q, alpha = a, time = t, easing = CUBIC_EASING | EASE_OUT)
	var/atom/movable/gameui_piece/hud/N = P["tx_t_name"]
	if(N && N.want)
		var/matrix/A = matrix()
		A.Scale(0.92)
		N.transform = A
		animate(N, transform = null, alpha = 255, time = t, easing = BACK_EASING | EASE_OUT)

/datum/gameui_state/hud/proc/ScannerRows(mob/T)
	var/mob/M = C.mob
	var/list/cells = list()
	var/list/TG = doc["target"]
	var/err = TG["error_color"]
	if(M.scouter_scan_on)
		var/obj/Items/Tech/Scouter/S = M.EquippedScouter()
		if(S)
			if(M.InMagitekRestrictedRegion() || IsJammed(M))
				cells += list(list("Scanner Static", "#ffffff"))
			else if(T.z != M.z || get_dist(M, T) > S.ScouterRange())
				cells += list(list("Power Out of Range", "#ffffff"))
			else if(T.HasVoid() || T.HasMechanized() || T.HasGodKi() || T.HasMaouKi())
				cells += list(list("Power No Reading", "#ffffff"))
			else
				var/reading = M.Get_Scouter_Reading(T)
				if(reading > S.ScouterCeiling(M))
					cells += list(list("Power Error", err))
				else
					cells += list(list("Power [Commas(round(reading, 1))]", "#ffffff"))
				var/obj/Items/Gun/G = T.EquippedGun()
				if(G)
					cells += list(list("Ammo [G.Loaded] / [G.MagSize]", "#ffffff"))
	if(T.mech && M.MechHasSensorPackage())
		cells += list(list("Hull [Commas(round(T.Health))] / [Commas(round(T.MaxHP()))]", "#ffffff"))
		cells += list(list("Heat [round(T.HeatNow())] / [round(T.HeatMax())]", "#ffffff"))
	var/list/out = list()
	var/ss = geo["ss"]
	var/px = TG["rows_px_set"][geo["set"]]
	var/i = 1
	while(i <= cells.len)
		var/list/a = cells[i]
		if(i < cells.len)
			var/list/b = cells[i + 1]
			var/joined = "[a[1]]   [b[1]]"
			if(a[2] == b[2] && TextW(joined, TG["rows_role"], px, 0) / ss <= TG["right"])
				out += list(list(joined, a[2]))
				i += 2
				continue
		out += list(list(a[1], a[2]))
		i++
	return out

/datum/gameui_state/hud/proc/ManageLocs(mob/m)
	if(!started)
		return null
	var/i = ally_mobs.Find(m)
	if(!i)
		var/list/mobs = list()
		var/mob/M = C.mob
		if(M.party && M.party.members)
			for(var/mob/O in M.party.members)
				if(O != M && mobs.len < 3)
					mobs += O
		i = mobs.Find(m)
	if(!i)
		return null
	var/list/R = doc["allies"]["rows"]["[i - 1]"]
	var/list/box = R["box"]
	var/ss = geo["ss"]
	var/x = round((box["x"] + box["w"] + 8 + R["room"] + 24) * ss)
	var/y = round((box["y"] + 6) * ss)
	var/list/out = list()
	out += ScreenLoc(x, y, 116, 52)
	out += ScreenLoc(x + 4, y + 4, 108, 22)
	out += ScreenLoc(x + 4, y + 26, 108, 22)
	return out
