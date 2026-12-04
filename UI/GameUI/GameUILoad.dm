/atom/movable/gameui_load_piece
	plane = GAMEUI_LOAD_PLANE
	appearance_flags = PIXEL_SCALE
	mouse_opacity = 0
	alpha = 0

/atom/movable/gameui_load_tile
	plane = FLOAT_PLANE
	layer = FLOAT_LAYER
	appearance_flags = PIXEL_SCALE
	vis_flags = VIS_INHERIT_ID
	mouse_opacity = 0

/atom/movable/gameui_load_holder
	plane = GAMEUI_LOAD_PLANE
	screen_loc = "1,1"
	mouse_opacity = 0

/client/var/tmp/datum/gameui_load/gameui_load

/datum/gameui_load
	var/client/C
	var/mode = 0
	var/token = 0
	var/laid = 0
	var/frac = 0
	var/tip_i = 0
	var/tip_at = 0
	var/mob/tip_mob
	var/geo_key
	var/lifting = 0
	var/hid_at = 0
	var/bg = 0
	var/atom/movable/gameui_load_holder/holder
	var/atom/movable/gameui_load_piece/veil
	var/atom/movable/gameui_load_piece/root
	var/list/parts = list()
	var/list/g

/proc/GameUILoadMacroSet()
	return GAMEUI_MACRO_SET

/proc/GameUILoadOf(client/C, make = 1)
	if(!C)
		return null
	var/datum/gameui_load/L = C.gameui_load
	if(!L && make)
		L = new
		L.C = C
		C.gameui_load = L
	return L

/datum/gameui_load/proc/Holder()
	if(!holder)
		holder = new
	if(!(holder in C.screen))
		C.screen += holder
	return holder

/datum/gameui_load/proc/Veil()
	if(!veil)
		veil = new
		veil.icon = GameUICrSolidIcon()
		veil.color = LOAD_VEIL_COLOR
		veil.layer = 1
		veil.mouse_opacity = 2
		veil.transform = matrix(512, 0, 0, 0, 512, 0)
	if(!(veil in Holder().vis_contents))
		holder.vis_contents += veil
	return veil

/datum/gameui_load/proc/Root()
	if(!root)
		root = new
		root.layer = 2
		root.alpha = 255
	if(!(root in Holder().vis_contents))
		holder.vis_contents += root
	return root

/datum/gameui_load/proc/Part(name, layer = 3)
	var/atom/movable/gameui_load_piece/P = parts[name]
	if(!P)
		P = new
		P.layer = layer
		parts[name] = P
	if(!(P in Root().vis_contents))
		root.vis_contents += P
	return P

/datum/gameui_load/proc/DropParts(prefix)
	for(var/name in parts.Copy())
		if(!prefix || findtext(name, prefix) == 1)
			var/atom/movable/gameui_load_piece/P = parts[name]
			if(root)
				root.vis_contents -= P
			parts -= name

/datum/gameui_load/proc/Clear()
	token++
	laid = 0
	hid_at = 0
	lifting = 0
	mode = 0
	frac = 0
	DropParts()
	if(C)
		if(bg)
			winset(C, "mapwindow.map", "background-color=[LOAD_MAP_BG]")
		bg = 0
		C.screen -= holder

/datum/gameui_load/proc/Fade(atom/movable/P, a, t)
	animate(P)
	if(t <= 0)
		P.alpha = a
		return
	animate(P, alpha = a, time = t)

/datum/gameui_load/proc/ArmFailsafe()
	Holder()
	animate(holder)
	holder.alpha = 255
	animate(holder, alpha = 0, time = 5, delay = LOAD_CAP_MAX_DS + 20)

/proc/GameUILoadShow(client/C, mode, event)
	var/datum/gameui_load/L = GameUILoadOf(C)
	if(!L)
		return
	L.token++
	L.lifting = 0
	L.mode = mode
	L.frac = 0
	L.ArmFailsafe()
	if(!L.bg)
		L.bg = 1
		winset(C, "mapwindow.map", "background-color=[LOAD_VEIL_COLOR]")
	var/atom/movable/gameui_load_piece/V = L.Veil()
	if(event == "jump" || event == "zchange" || event == "travel")
		L.Fade(V, 255, 0)
	else
		L.Fade(V, 255, (event == "view") ? 1 : 2)
	if(mode == LOAD_MODE_FULL && event != "view")
		spawn()
			GameUILoadGeometry(C)

/proc/GameUILoadEscalate(client/C)
	var/datum/gameui_load/L = GameUILoadOf(C, 0)
	if(!L || L.lifting)
		return
	L.mode = LOAD_MODE_FULL
	if(!L.laid)
		spawn()
			GameUILoadGeometry(C)

/proc/GameUILoadHidePieces(client/C)
	var/datum/gameui_load/L = GameUILoadOf(C, 0)
	if(!L)
		return
	L.laid = 0
	L.hid_at = world.time
	for(var/name in L.parts)
		var/atom/movable/gameui_load_piece/P = L.parts[name]
		animate(P)
		P.alpha = 0

/proc/GameUILoadGeoState(client/C)
	var/datum/gameui_state/hud/H = C.gameui_hud
	var/datum/gameui_state/S = C.GameUI()
	if(H && H.started && H.geo && !S.open)
		return H
	return S

/proc/GameUILoadGeometry(client/C)
	var/datum/gameui_load/L = GameUILoadOf(C, 0)
	if(!L || L.lifting || L.mode != LOAD_MODE_FULL)
		return
	var/tok = L.token
	var/datum/gameui_state/S = GameUILoadGeoState(C)
	if(!S.geo || S == C.gameui && !S.open)
		S.ReadGeometry()
	if(!C || L.token != tok || L.lifting || !S.geo)
		return
	L.geo_key = S.geo_key
	var/list/G = S.geo
	var/W = G["W"]
	var/H = G["H"]
	var/zs = G["zoom"]
	var/s = GameUIScaleFor(W, H)
	var/set_name = (s == 1) ? "1080" : "1440"
	var/ss = (set_name == "1080") ? 1 : 4 / 3
	var/list/g = list()
	g["vw"] = G["vw"]
	g["vh"] = G["vh"]
	g["vis_x"] = G["vis_x"]
	g["vis_y"] = G["vis_y"]
	g["mw"] = G["mw"]
	g["mh"] = G["mh"]
	g["set"] = set_name
	g["ss"] = ss
	g["rw"] = W / s
	g["rh"] = H / s
	g["t"] = s / (ss * zs)
	L.g = g
	L.Layout()

/datum/gameui_load/proc/Art(name)
	return gameui_load_art["[g["set"]]:[name]"]

/datum/gameui_load/proc/Put(name, art, w, h, dx, dy, sx = 1, sy = 1, layer = 3)
	if(w <= g["vw"] && h <= g["vh"])
		var/atom/movable/gameui_load_piece/P = Part(name, layer)
		var/k = g["ss"] * g["t"]
		PlaceOne(P, art, w, h, dx * k, -dy * k, g["t"] * sx, g["t"] * sy)
		return P
	return Group(name, layer, list(list(art, w, h, 0, 0, w, h, 0, 0)), w, h, dx, dy, sx, sy)

/datum/gameui_load/proc/Group(name, layer, list/tiles, gw, gh, dx, dy, sx = 1, sy = 1)
	var/atom/movable/gameui_load_piece/P = Part(name, layer)
	var/bw = (gw > 32) ? 32 + gw % 2 : gw
	var/bh = (gh > 32) ? 32 + gh % 2 : gh
	var/d = (gw - bw) / 2
	var/e = (gh - bh) / 2
	var/k = g["ss"] * g["t"]
	var/fx = g["t"] * sx
	var/fy = g["t"] * sy
	var/ox = round(dx * k - bw / 2)
	var/oy = round(-dy * k - bh / 2)
	var/cxm = Root().pixel_w + ox + bw / 2
	var/cym = root.pixel_z + oy + bh / 2
	var/ax0 = ceil(gw / 2 - cxm / fx)
	var/ax1 = floor(gw / 2 + (g["vw"] - cxm) / fx)
	var/ay0 = ceil(gh / 2 - (g["vh"] - cym) / fy)
	var/ay1 = floor(gh / 2 + cym / fy)
	var/scaled = abs(fx - 1) >= 1e-6 || abs(fy - 1) >= 1e-6
	P.appearance_flags = scaled ? (PIXEL_SCALE | KEEP_TOGETHER) : PIXEL_SCALE
	P.vis_contents.Cut()
	var/cwm = g["vw"]
	var/chm = g["vh"]
	for(var/list/tl in tiles)
		var/x0 = max(tl[8], ax0)
		var/x1 = min(tl[8] + tl[6], ax1)
		var/y0 = max(tl[9], ay0)
		var/y1 = min(tl[9] + tl[7], ay1)
		if(x1 <= x0 || y1 <= y0)
			continue
		var/whole = !tl[4] && !tl[5] && tl[6] == tl[2] && tl[7] == tl[3] && x0 == tl[8] && y0 == tl[9] && x1 - x0 == tl[6] && y1 - y0 == tl[7] && tl[6] <= cwm && tl[7] <= chm
		for(var/cy = y0, cy < y1, cy += chm)
			for(var/cx = x0, cx < x1, cx += cwm)
				var/cw = min(cwm, x1 - cx)
				var/ch = min(chm, y1 - cy)
				var/atom/movable/gameui_load_tile/A = new
				A.icon = whole ? tl[1] : GameUILoadCrop(tl[1], tl[3], tl[4] + cx - tl[8], tl[5] + cy - tl[9], cw, ch)
				A.pixel_x = cx - d
				A.pixel_y = gh - cy - ch - e
				P.vis_contents += A
	P.icon = GameUIBlankIcon(bw, bh)
	P.icon_state = ""
	P.pixel_w = ox
	P.pixel_z = oy
	P.transform = scaled ? matrix(fx, 0, 0, 0, fy, 0) : null
	return P

/proc/GameUILoadCrop(res, h, x, y, cw, ch)
	var/key = "loadcrop:\ref[res]:[x]:[y]:[cw]:[ch]"
	if(!gameui_built[key])
		var/icon/I = icon(res)
		I.Crop(x + 1, h - (y + ch) + 1, x + cw, h - y)
		gameui_built[key] = fcopy_rsc(I)
	return gameui_built[key]

/datum/gameui_load/proc/PlaceOne(atom/movable/gameui_load_piece/P, art, w, h, cx, cy, tx, ty)
	P.icon = art
	P.icon_state = ""
	P.pixel_w = round(cx - w / 2)
	P.pixel_z = round(cy - h / 2)
	P.transform = (abs(tx - 1) < 1e-6 && abs(ty - 1) < 1e-6) ? null : matrix(tx, 0, 0, 0, ty, 0)

/datum/gameui_load/proc/PutArt(name, key, cx, cy, sx = 1, sy = 1, layer = 3)
	var/list/A = Art(key)
	if(!A)
		return null
	return Put(name, A[1], A[2], A[3], cx, cy, sx, sy, layer)

/datum/gameui_load/proc/Layout()
	if(!g || !C)
		return
	var/qx = g["vis_x"] + g["mw"] / 2
	var/qy = g["vh"] - g["vis_y"] - g["mh"] / 2
	Root().pixel_w = round(qx)
	root.pixel_z = round(qy)
	var/rw = g["rw"]
	var/rh = g["rh"]
	DropParts()
	LayBackdrop(rw, rh)
	LayBand(rw)
	PutArt("tag", "tag", 961 - 960, 308 - 540, layer = 6)
	var/list/dx = list(884, 922, 960, 998, 1036)
	for(var/i = 1 to 5)
		PutArt("dot[i]", "dot", dx[i] - 960, 748 - 540, layer = 6)
	LaySpinner(rw, rh)
	LayBar()
	Text("tiptag", "Tips", "Rounded Mplus 1c", 30, "#ffffff", 961 - 960, 308 - 540, 200, "center")
	ShowTip(tip_i ? tip_i : GameUILoadNextTip(C.mob, rand(0, gameui_load_tips.len - 1)))
	SetBar(frac, 0)
	laid = 1
	var/ft = hid_at ? LOAD_RESHOW_DS : LOAD_FADE_IN_DS
	hid_at = 0
	for(var/name in parts)
		var/atom/movable/gameui_load_piece/P = parts[name]
		Fade(P, 255, ft)
	Dots()

/datum/gameui_load/proc/LayBackdrop(rw, rh)
	var/list/L = Art("back_l")
	var/list/F = Art("back_fill")
	var/list/R = Art("back_r")
	if(!L || !F || !R)
		return
	var/k = max(1, (rh + 8) / 1080)
	var/need = (rw + 8) / k * g["ss"]
	var/n = max(0, ceil((need - L[2] - R[2]) / F[2]))
	var/list/tiles = list(list(L[1], L[2], L[3], 0, 0, L[2], L[3], 0, 0))
	var/x = L[2]
	for(var/i = 1 to n)
		tiles += list(list(F[1], F[2], F[3], 0, 0, F[2], F[3], x, 0))
		x += F[2]
	tiles += list(list(R[1], R[2], R[3], 0, 0, R[2], R[3], x, 0))
	x += R[2]
	Group("back", 3, tiles, x, L[3], 0, 0, k, k)

/datum/gameui_load/proc/LayBand(rw)
	var/list/L = Art("band_l")
	var/list/M = Art("band_c")
	var/list/R = Art("band_r")
	var/list/F = Art("band_fill")
	if(!L || !M || !R || !F)
		return
	var/gap = max(0, ceil((rw / 2 - 960) * g["ss"]))
	var/list/side = list()
	var/x = 0
	while(x < gap)
		var/cw = min(F[2], gap - x)
		side += list(list(cw, x))
		x += cw
	var/list/tiles = list(list(L[1], L[2], L[3], 0, 0, L[2], L[3], 0, 0))
	x = L[2]
	for(var/list/sd in side)
		tiles += list(list(F[1], F[2], F[3], 0, 0, sd[1], F[3], x + sd[2], 0))
	x += gap
	tiles += list(list(M[1], M[2], M[3], 0, 0, M[2], M[3], x, 0))
	x += M[2]
	for(var/list/sd in side)
		tiles += list(list(F[1], F[2], F[3], 0, 0, sd[1], F[3], x + sd[2], 0))
	x += gap
	tiles += list(list(R[1], R[2], R[3], 0, 0, R[2], R[3], x, 0))
	x += R[2]
	Group("band", 4, tiles, x, L[3], 0, 561 - 540)

/datum/gameui_load/proc/LaySpinner(rw, rh)
	var/set_name = g["set"]
	var/list/T = GameUIDoc("title")
	if(!T)
		return
	var/list/frames = T["title"]["frames"][set_name]
	var/key = "ttspin:[set_name]"
	if(!gameui_built[key])
		var/icon/A = new
		for(var/i = 1 to frames.len)
			A.Insert(icon(GameUIArt(frames[i])), "", SOUTH, i, 0, T["title"]["timing"]["load_step"])
		gameui_built[key] = fcopy_rsc(A)
	var/ox = rw / 2 - 1920
	var/oy = rh / 2 - 1080
	for(var/list/it in T["items"])
		var/id = it["id"]
		if(id != "t:load" && id != "t:loadtext")
			continue
		var/list/a = it["art"][set_name][1]
		var/list/b = it["art"]["1080"][1]
		var/list/tsz = GameUIArtSize(a[1])
		var/list/tsz1080 = GameUIArtSize(b[1])
		var/art = (id == "t:load") ? gameui_built[key] : GameUIArt(a[1])
		Put((id == "t:load") ? "spin" : "loadtext", art, tsz[1], tsz[2], b[2] + tsz1080[1] / 2 + ox, b[3] + tsz1080[2] / 2 + oy, layer = 6)

/datum/gameui_load/proc/LayBar()
	var/list/T = Art("track")
	var/list/F = Art("fill")
	if(!T || !F)
		return
	PutArt("track", "track", 0, 880 - 540, layer = 5)
	var/atom/movable/gameui_load_piece/P = PutArt("fill", "fill", 0, 880 - 540, layer = 6)
	var/key = "loadmask:[F[2]]x[F[3]]"
	if(!gameui_built[key])
		var/icon/I = icon('UI/Blank.dmi')
		I.Scale(F[2], F[3])
		I.DrawBox("#ffffff", 1, 1, F[2], F[3])
		gameui_built[key] = fcopy_rsc(I)
	P.filters = filter(type = "alpha", icon = gameui_built[key], x = -F[2])
	Text("pct", "0%", "Rounded Mplus 1c", 22, "#ffffff", 461 / 2 + 14 + 40, 880 - 540, 80, "left")

/datum/gameui_load/proc/Text(name, txt, fam, px, color, dx, dy, w, align)
	var/atom/movable/gameui_load_piece/P = Part(name, 7)
	var/k = g["ss"] * g["t"]
	var/pw = round(w * k)
	var/fs = px * k
	var/ph = round(fs * 1.6) + 4
	P.icon = null
	P.transform = null
	P.maptext_width = pw
	P.maptext_height = ph
	P.pixel_w = round(dx * k - pw / 2)
	P.pixel_z = round(-dy * k - ph / 2)
	P.maptext = "<span style=\"font-family:'[fam]'; font-size:[fs * 0.75]pt; color:[color]; text-align:[align];\">[html_encode(txt)]</span>"
	return P

/datum/gameui_load/proc/ShowTip(i)
	tip_i = i
	tip_at = world.time
	tip_mob = C ? C.mob : null
	var/txt = (i && C) ? GameUILoadTipText(C.mob, i) : null
	if(!g)
		return
	var/k = g["ss"] * g["t"]
	var/atom/movable/gameui_load_piece/P = Part("tip", 7)
	var/pw = round(812 * k)
	var/fs = 24 * k
	var/ph = round(229 * k)
	P.icon = null
	P.transform = null
	P.maptext_width = pw
	P.maptext_height = ph
	P.pixel_w = round((949 - 960) * k - pw / 2)
	P.pixel_z = round(-(553 - 540) * k - ph / 2)
	var/lines = max(1, round(length("[txt]") * fs * 0.52 / pw) + 1)
	P.maptext_y = round((ph - lines * fs * 1.5) / 2)
	P.maptext = txt ? "<span style=\"font-family:'Rounded Mplus 1c'; font-size:[fs * 0.75]pt; color:#ffffff; text-align:center; line-height:1.5;\">[html_encode(txt)]</span>" : null
	Dots()

/datum/gameui_load/proc/Dots()
	var/on = tip_i ? ((tip_i - 1) % 5) + 1 : 0
	for(var/i = 1 to 5)
		var/atom/movable/gameui_load_piece/P = parts["dot[i]"]
		if(!P)
			continue
		var/list/A = Art((i == on) ? "doton" : "dot")
		if(A)
			P.icon = A[1]

/datum/gameui_load/proc/SetBar(f, glide = 2)
	frac = f
	var/atom/movable/gameui_load_piece/P = parts["fill"]
	var/list/F = Art("fill")
	if(P && F && P.filters.len)
		var/x = round(-(1 - f) * F[2])
		if(glide > 0)
			animate(P.filters[1], x = x, time = glide)
		else
			P.filters[1].x = x
	var/atom/movable/gameui_load_piece/T = parts["pct"]
	if(T && g)
		var/k = g["ss"] * g["t"]
		T.maptext = "<span style=\"font-family:'Rounded Mplus 1c'; font-size:[22 * k * 0.75]pt; color:#ffffff; text-align:left;\">[round(f * 100)]%</span>"

/proc/GameUILoadProgress(client/C, f)
	var/datum/gameui_load/L = GameUILoadOf(C, 0)
	if(!L)
		return
	if(!L.laid)
		L.frac = f
		return
	L.SetBar(f)

/proc/GameUILoadTick(client/C)
	var/datum/gameui_load/L = GameUILoadOf(C, 0)
	if(!L || L.lifting)
		return
	if(!L.laid)
		if(L.hid_at && L.mode == LOAD_MODE_FULL && world.time - L.hid_at >= LOAD_RELAY_DS)
			L.hid_at = 0
			spawn()
				GameUILoadGeometry(C)
		return
	var/datum/gameui_state/S = GameUILoadGeoState(C)
	if(S && S.geo && S.geo_key != L.geo_key)
		GameUILoadHidePieces(C)
		GameUILoadGeometry(C)
		return
	if(L.tip_mob != C.mob)
		L.ShowTip(L.tip_i)
	else if(world.time - L.tip_at >= LOAD_TIP_DS)
		L.ShowTip(GameUILoadNextTip(C.mob, L.tip_i))

/proc/GameUILoadLift(client/C, fast)
	var/datum/gameui_load/L = GameUILoadOf(C, 0)
	if(!L || L.lifting)
		return
	L.lifting = 1
	var/tok = ++L.token
	if(fast)
		L.Clear()
		return
	for(var/name in L.parts)
		var/atom/movable/gameui_load_piece/P = L.parts[name]
		animate(P, alpha = 0, time = 2)
	if(L.veil)
		animate(L.veil, alpha = 0, time = LOAD_FADE_OUT_DS)
	spawn(LOAD_FADE_OUT_DS + 1)
		if(L && L.token == tok)
			L.Clear()

/proc/GameUILoadDip(client/C)
	var/datum/gameui_load/L = GameUILoadOf(C)
	if(!L || (L.mode && !L.lifting))
		return
	var/tok = ++L.token
	L.lifting = 1
	L.ArmFailsafe()
	var/atom/movable/gameui_load_piece/V = L.Veil()
	animate(V)
	V.alpha = 255
	animate(V, alpha = 0, time = LOAD_DIP_DS)
	spawn(LOAD_DIP_DS + 1)
		if(L && L.token == tok)
			L.Clear()
