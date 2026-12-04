/atom/movable/gameui_piece
	var/tmp/bx = 0
	var/tmp/by = 0
	var/tmp/icx = 0
	var/tmp/icy = 0
	var/tmp/art_key
	var/tmp/sub = 0
	var/tmp/mult = 1
	var/tmp/list/carry
	var/tmp/list/carry_box
	var/tmp/carry_res
	var/tmp/carry_state
	var/tmp/carry_blank
	var/tmp/carry_pre = 0
	var/tmp/carry_post = 0

/obj/gameui_carry
	plane = FLOAT_PLANE
	layer = FLOAT_LAYER
	appearance_flags = PIXEL_SCALE
	vis_flags = VIS_INHERIT_ID

/datum/gameui_state/var/list/ipieces = list()

/datum/gameui_state/proc/ListDoc(lid)
	var/list/Ls = doc ? doc["lists"] : null
	if(Ls && Ls[lid])
		return Ls[lid]
	var/list/L = doc ? doc["list"] : null
	if(L && L["id"] == lid)
		return L
	return null

/datum/gameui_state/proc/ListsInit()
	var/list/Ls = doc["lists"]
	for(var/lid in Ls)
		sel[lid] = GameUINum(Ls[lid]["start"], 0)
		vis[lid] = sel[lid]

/datum/gameui_state/proc/RowPivot(lid, row)
	for(var/atom/movable/gameui_piece/P in pieces)
		if(P.lid == lid && P.row == row && P.role == "sel")
			return list(P.icx, P.icy)
	return list(0, 0)

/datum/gameui_state/proc/Build()
	for(var/atom/movable/gameui_piece/P in pieces)
		C.screen -= P
		P.st = null
	ipieces = list()
	pieces = list()
	laid_key = null

/datum/gameui_state/proc/NewPiece(list/it, kind)
	var/atom/movable/gameui_piece/P = new
	P.st = src
	P.it = it
	P.kind = kind
	P.group = it["group"]
	P.role = it["role"]
	P.lid = it["list"]
	P.row = GameUINum(it["row"], -1)
	P.rest_alpha = GameUINum(it["alpha"], 255)
	P.sel_alpha = GameUINum(it["sel_alpha"], 0)
	P.mo = GameUINum(it["mo"], 0)
	P.chev = GameUINum(it["chev"], 0)
	P.alpha = 0
	return P

/datum/gameui_state/proc/Reuse(list/have, n, list/it, kind)
	if(have.len >= n)
		var/atom/movable/gameui_piece/P = have[n]
		if(P.kind == kind)
			P.it = it
			return P
	return NewPiece(it, kind)

/datum/gameui_state/proc/Layout(show_now = 0)
	if(!Factor())
		return
	var/key = "[geo_key]|[geo["set"]]|[screen.id]"
	if(key == laid_key)
		return
	laid_key = key
	PlaneTransform()
	var/list/neworder = list()
	var/list/items = doc["items"]
	for(var/list/it in items)
		var/id = it["id"]
		var/list/have = ipieces[id]
		if(!have)
			have = list()
		var/list/want = LayoutItem(it, have)
		for(var/atom/movable/gameui_piece/O in have)
			if(!(O in want))
				C.screen -= O
				O.st = null
		for(var/atom/movable/gameui_piece/P in want)
			P.layer = 1 + it["z"] * 0.001 + P.sub * 0.000001
		ipieces[id] = want
		neworder += want
	pieces = neworder
	if(open && show_now)
		ApplyLive()
		for(var/atom/movable/gameui_piece/P in pieces)
			if(!(P in C.screen))
				C.screen += P
			if(!P.hidden && P.shown != 1)
				animate(P)
				P.transform = BaseXf(P)
				P.alpha = RestAlpha(P)
				P.mouse_opacity = P.mo
				P.shown = 1
	Log("layout [key] pieces=[pieces.len]")

/datum/gameui_state/proc/PlaneTransform()
	var/t = geo["t"]
	if(abs(t - 1) < 1e-6)
		if(pm)
			C.screen -= pm
		return
	if(!pm)
		pm = new
	pm.transform = matrix(t, 0, 0, 0, t, 0)
	if(!(pm in C.screen))
		C.screen += pm

/datum/gameui_state/proc/BaseXf(atom/movable/gameui_piece/P)
	if(P.kind == "master" && abs(geo["t"] - 1) >= 1e-6)
		return matrix(geo["t"], 0, 0, 0, geo["t"], 0)
	return matrix()

/datum/gameui_state/proc/Place(atom/movable/gameui_piece/P)
	FitScreen(P)
	var/list/b = P.carry_box
	if(b)
		P.screen_loc = ScreenLoc(P.fx + b[1], P.fy + b[2], b[3], b[4])
	else
		P.screen_loc = ScreenLoc(P.fx, P.fy, P.fw, P.fh)

/datum/gameui_state/proc/FitScreen(atom/movable/gameui_piece/P)
	if(P.carry_box && (P.icon != P.carry_blank || !(P.carry[1] in P.vis_contents)))
		Uncarry(P)
	var/fits = P.fw <= geo["vw"] && P.fh <= geo["vh"]
	if(P.carry_box)
		if(!fits && P.carry_box[5] == "[P.fw]x[P.fh]|[geo["vw"]]x[geo["vh"]]")
			return
		P.icon = P.carry_res
		P.icon_state = P.carry_state
		Uncarry(P)
	if(fits || !P.icon || P.gauge_full || length(P.filters) || length(P.overlays) || length(P.vis_contents))
		return
	Carry(P)

/datum/gameui_state/proc/Carry(atom/movable/gameui_piece/P)
	var/list/parts = GameUIChunks(P.icon, P.fw, P.fh, geo["vw"], geo["vh"])
	var/bw = (P.fw > 32) ? 32 + P.fw % 2 : P.fw
	var/bh = (P.fh > 32) ? 32 + P.fh % 2 : P.fh
	var/d = (P.fw - bw) / 2
	var/e = (P.fh - bh) / 2
	P.carry_res = P.icon
	P.carry_state = P.icon_state
	P.carry_blank = GameUIBlankIcon(bw, bh)
	P.carry_box = list(d, e, bw, bh, "[P.fw]x[P.fh]|[geo["vw"]]x[geo["vh"]]")
	if(!P.carry)
		P.carry = list()
	var/n = 0
	for(var/list/c in parts)
		n++
		var/obj/gameui_carry/A
		if(P.carry.len >= n)
			A = P.carry[n]
		else
			A = new /obj/gameui_carry()
			P.carry += A
		A.icon = c[1]
		A.pixel_x = c[2] - d
		A.pixel_y = P.fh - c[3] - c[5] - e
		P.vis_contents += A
	P.carry_pre = P.appearance_flags
	if(!P.mo && !P.mouse_opacity && MotionScales(P))
		P.appearance_flags |= KEEP_TOGETHER
	P.carry_post = P.appearance_flags
	P.icon = P.carry_blank
	P.icon_state = null
	P.carry_blank = P.icon

/datum/gameui_state/proc/MotionScales(atom/movable/gameui_piece/P)
	if(P.role == "sel" || P.role == "cursor")
		return 1
	var/list/GS = doc ? doc["groups"] : null
	var/list/G = (GS && P.group) ? GS[P.group] : null
	for(var/k in G)
		var/list/s = G[k]
		if(islist(s) && (GameUINum(s["s"], 1) != 1 || GameUINum(s["sx"], 1) != 1))
			return 1
	return 0

/datum/gameui_state/proc/Uncarry(atom/movable/gameui_piece/P)
	if(!P.carry_box)
		return
	if(P.appearance_flags == P.carry_post)
		P.appearance_flags = P.carry_pre
	for(var/obj/gameui_carry/A in P.carry)
		P.vis_contents -= A
	P.carry_box = null
	P.carry_res = null
	P.carry_state = null
	P.carry_blank = null

/datum/gameui_state/proc/LayoutItem(list/it, list/have)
	var/set_name = geo["set"]
	if(it["part"])
		return PartLayout(it, have)
	var/stretch = it["stretch"]
	if(stretch == "field")
		return LayoutField(it, have)
	if(stretch == "column" || stretch == "ribbon")
		var/list/b = (stretch == "column") ? GameUIColumnArt(doc, geo) : GameUIRibbonArt(doc, geo)
		var/list/at = AtFinal(it["at"][1], it["at"][2])
		return PlaceRes(it, have, "art", b[1], b[2], b[3], at[1], at[2])
	if(it["hit"])
		var/list/r = it["hit"][set_name]
		var/atom/movable/gameui_piece/H = Reuse(have, 1, it, "hit")
		H.icon = GameUIBlankIcon(r[3], r[4])
		H.fx = r[1]
		H.fy = r[2]
		H.fw = r[3]
		H.fh = r[4]
		Place(H)
		return list(H)
	if(it["live_text"])
		var/atom/movable/gameui_piece/T = Reuse(have, 1, it, "text")
		T.icon = null
		return list(T)
	if(it["figure"])
		var/atom/movable/gameui_piece/F = Reuse(have, 1, it, "fig")
		F.appearance_flags = KEEP_TOGETHER | PIXEL_SCALE
		var/list/fv = it["figure"][set_name]
		var/list/v = fv[(fv.len == 1) ? 1 : VariantIndex(it["anchor"])]
		var/P = geo["period"]
		var/Q = geo["step"]
		var/dx = DX(it["anchor"])
		var/dy = DY(it["anchor"])
		if(fv.len == 1)
			F.bx = v[1] + dx
			F.by = v[2] + dy
		else
			F.bx = v[1] + Q * (dx - GameUIMod(dx, P)) / P
			F.by = v[2] + Q * (dy - GameUIMod(dy, P)) / P
		F.mult = v[3]
		return list(F)
	if(it["art"])
		var/list/vv = Variant(it["art"][set_name], it["anchor"])
		var/kind = it["live_gauge"] ? "gauge" : "art"
		var/list/sz = GameUIArtSize(vv[1])
		var/list/got = PlaceRes(it, have, kind, GameUIArt(vv[1]), sz[1], sz[2], vv[2], vv[3])
		for(var/atom/movable/gameui_piece/G in got)
			G.art_key = vv[1]
			if(kind == "gauge")
				var/list/masks = it["live_gauge"]["mask"][set_name]
				G.gauge_full = GameUIArt(vv[1])
				G.gauge_mask = GameUIArt(masks[(masks.len == 1) ? 1 : VariantIndex(it["anchor"])])
		return got
	return list()

/datum/gameui_state/proc/PlaceRes(list/it, list/have, kind, res, w, h, x, y)
	var/list/out = list()
	var/list/parts = GameUIChunks(res, w, h, geo["vw"], geo["vh"])
	var/n = 0
	for(var/list/c in parts)
		n++
		var/atom/movable/gameui_piece/P = Reuse(have, n, it, kind)
		P.icon = c[1]
		P.ox = c[2]
		P.oy = c[3]
		P.bx = x + c[2]
		P.by = y + c[3]
		P.fx = P.bx
		P.fy = P.by
		P.fw = c[4]
		P.fh = c[5]
		P.icx = x + w / 2
		P.icy = y + h / 2
		P.sub = n
		if(P.role == "cursor")
			CursorAt(P)
		else
			Place(P)
		out += P
	return out

/datum/gameui_state/proc/LayoutField(list/it, list/have)
	var/list/out = list()
	var/atom/movable/gameui_piece/M = Reuse(have, 1, it, "master")
	M.appearance_flags = PLANE_MASTER
	M.plane = GAMEUI_BACK_PLANE
	M.screen_loc = "1,1"
	M.mo = 1
	M.icon = null
	M.transform = BaseXf(M)
	out += M
	var/n = 1
	for(var/list/f in GameUIFieldPieces(doc, geo))
		n++
		var/atom/movable/gameui_piece/P = Reuse(have, n, it, "art")
		P.plane = GAMEUI_BACK_PLANE
		P.group = "bd_field"
		P.rest_alpha = 255
		P.icon = GameUIArt(f[1])
		var/list/sz = GameUIArtSize(f[1])
		P.bx = f[2]
		P.by = f[3]
		P.fx = f[2]
		P.fy = f[3]
		P.fw = sz[1]
		P.fh = sz[2]
		P.icx = geo["FW"] / 2
		P.icy = geo["FH"] / 2
		P.sub = f[4] * 100 + f[5]
		Place(P)
		out += P
	return out

/datum/gameui_state/proc/CursorAt(atom/movable/gameui_piece/P)
	var/list/L = ListDoc(P.lid)
	var/row = GameUINum(vis[P.lid], 0)
	var/list/r = L["rows"][row + 1]
	P.fx = P.bx
	P.fy = P.by + r["dy"][geo["set"]]
	Place(P)

/datum/gameui_state/proc/RestAlpha(atom/movable/gameui_piece/P)
	if(P.hidden)
		return 0
	if(P.lid && P.role && vis)
		var/v = vis[P.lid]
		if(P.role == "idle" && P.row == v)
			return P.sel_alpha
		if((P.role == "sel" || P.role == "guide") && P.row != v)
			return 0
	return P.rest_alpha

/datum/gameui_state/proc/Spec(group, kind)
	var/list/G = doc["groups"][group]
	return G ? G[kind] : null

/datum/gameui_state/proc/Center(atom/movable/gameui_piece/P)
	if(P.kind == "text" || P.kind == "fig")
		return list(P.fx + 16, P.fy + P.fh - 16)
	return list(P.fx + P.fw / 2, P.fy + P.fh / 2)

/datum/gameui_state/proc/Xf(atom/movable/gameui_piece/P, list/s, px = null, py = null)
	var/matrix/M = matrix()
	if(!s)
		return M
	var/sc = GameUINum(s["s"], 1)
	var/sx = GameUINum(s["sx"], 1)
	var/dx = Scaled(GameUINum(s["dx"], 0))
	var/dy = Scaled(GameUINum(s["dy"], 0))
	if(sc == 1 && sx == 1)
		if(dx || dy)
			M.Translate(dx, -dy)
		return M
	var/list/c = Center(P)
	if(isnull(px))
		px = P.icx
		py = P.icy
	M.Scale(sc * sx, sc)
	M.Translate((sc * sx - 1) * (c[1] - px) + dx, -(sc - 1) * (c[2] - py) - dy)
	return M

/datum/gameui_state/proc/Enter(atom/movable/gameui_piece/P, kind, off)
	var/list/s = Spec(P.group, kind)
	P.token++
	if(P.mo)
		P.mouse_opacity = P.mo
	var/ra = RestAlpha(P)
	if(!s)
		animate(P)
		P.transform = BaseXf(P)
		P.alpha = ra
		P.shown = 1
		return 0
	var/delay = GameUINum(s["d"], 0) + off
	var/time = GameUINum(s["t"], 0)
	if(P.kind == "master")
		if(!P.shown)
			animate(P)
			P.alpha = 0
		else if(P.shown == 1)
			delay = 0
		P.transform = BaseXf(P)
		animate(P, alpha = ra, time = time, delay = delay, easing = GameUIEase(s["e"]))
		P.shown = 1
		P.enter_end = world.time + delay + time
		return delay + time
	if(!P.shown)
		animate(P)
		P.transform = Xf(P, s)
		P.alpha = round(GameUINum(s["a"], 0) * ra)
		P.color = null
	else if(P.shown == 1)
		delay = 0
	animate(P, transform = matrix(), alpha = ra, time = time, delay = delay, easing = GameUIEase(s["e"]))
	P.shown = 1
	P.enter_end = world.time + delay + time
	return delay + time

/datum/gameui_state/proc/Exit(atom/movable/gameui_piece/P, kind, off)
	if(!P.shown)
		return 0
	if(P.group == "bd_field" && !Spec(P.group, kind))
		P.mouse_opacity = 0
		return 0
	var/list/s = Spec(P.group, kind)
	P.token++
	var/tok = P.token
	P.mouse_opacity = 0
	var/end = 0
	if(s && P.kind == "master")
		var/mdelay = GameUINum(s["d"], 0) + off
		var/mtime = GameUINum(s["t"], 0)
		animate(P, alpha = 0, time = mtime, delay = mdelay, easing = GameUIEase(s["e"]))
		end = mdelay + mtime
	else if(s)
		var/delay = GameUINum(s["d"], 0) + off
		var/time = GameUINum(s["t"], 0)
		animate(P, transform = Xf(P, s), alpha = round(GameUINum(s["a"], 0) * P.alpha), time = time, delay = delay, easing = GameUIEase(s["e"]))
		end = delay + time
	else
		animate(P)
		P.alpha = 0
	P.shown = 2
	spawn(round(end, 1) + 1)
		if(P && P.token == tok)
			P.shown = 0
			animate(P)
			P.alpha = 0
			P.transform = BaseXf(P)
			P.color = null
	return end

/datum/gameui_state/proc/Select(lid, row, why)
	var/list/L = ListDoc(lid)
	var/list/rows = L["rows"]
	var/n = rows.len
	if(L["wrap"])
		row = GameUIMod(row, n)
	else
		row = clamp(row, 0, n - 1)
	var/old = sel[lid]
	if(row == old)
		return
	sel[lid] = row
	var/busy = 0
	for(var/atom/movable/gameui_piece/P in pieces)
		if(P.lid == lid && P.shown == 1 && P.enter_end > world.time)
			busy = max(busy, P.enter_end - world.time)
	Log("select [lid] [old]->[row] [why] wait=[busy]")
	if(busy > 0)
		spawn(busy + 0.5)
			SelectShow(lid)
		return
	SelectShow(lid)

/datum/gameui_state/proc/SelectShow(lid)
	if(!doc || !open)
		return
	var/list/L = ListDoc(lid)
	if(!L)
		return
	var/row = sel[lid]
	var/old = vis[lid]
	if(row == old)
		return
	vis[lid] = row
	var/list/T = L["timing"]
	var/list/pop = T["pop"]
	var/list/cv = T["chev"]
	for(var/atom/movable/gameui_piece/P in pieces)
		if(P.lid != lid)
			continue
		if(P.role == "cursor")
			CursorAt(P)
		if(P.shown != 1)
			continue
		switch(P.role)
			if("guide")
				animate(P)
				P.alpha = (P.row == row) ? P.rest_alpha : 0
			if("cursor")
				animate(P)
				P.transform = matrix().Translate(P.chev * Scaled(GameUINum(cv["dx"], 36)), 0)
				P.color = null
				animate(P, transform = matrix(), time = GameUINum(cv["t"], 1.6), easing = GameUIEase(cv["e"]))
			if("idle")
				if(P.row == old)
					animate(P)
					P.alpha = P.rest_alpha
				else if(P.row == row)
					animate(P)
					P.alpha = P.sel_alpha
			if("sel")
				if(P.row == old)
					animate(P)
					P.alpha = 0
					P.transform = null
					P.color = null
				else if(P.row == row)
					animate(P)
					P.alpha = P.rest_alpha
					Pop(P, pop)

/datum/gameui_state/proc/Pop(atom/movable/gameui_piece/P, list/pop)
	var/t = GameUINum(pop["t"], 1)
	var/fl = GameUINum(pop["flash"], 1)
	var/fm = 1 + (fl - 1) * 0.45
	P.transform = Xf(P, list("s" = GameUINum(pop["from"], 1)))
	P.color = list(fl, 0, 0, 0, fl, 0, 0, 0, fl)
	animate(P, transform = Xf(P, list("s" = GameUINum(pop["over"], 1))), color = list(fm, 0, 0, 0, fm, 0, 0, 0, fm), time = t * 0.55, easing = CUBIC_EASING | EASE_OUT)
	animate(transform = matrix(), color = null, time = t * 0.45, easing = CUBIC_EASING | EASE_OUT)

/datum/gameui_state/proc/PressFx(lid, down)
	var/list/L = ListDoc(lid)
	var/list/T = L["timing"]
	var/row = vis[lid]
	var/list/rows_l = L["rows"]
	var/list/r = (row >= 0 && row < rows_l.len) ? rows_l[row + 1] : null
	var/list/pv = (r && r["pivot"]) ? r["pivot"][geo["set"]] : RowPivot(lid, row)
	var/list/pr = T["press"]
	var/list/fl = T["flash"]
	var/list/rl = T["release"]
	var/amt = GameUINum(fl["amt"], 0.4)
	var/list/flash = list(1, 0, 0, 0, 1, 0, 0, 0, 1, amt, amt, amt)
	for(var/atom/movable/gameui_piece/P in pieces)
		if(P.lid != lid || P.shown != 1)
			continue
		if(P.role != "cursor" && !(P.role == "sel" && P.row == row))
			continue
		if(down)
			var/matrix/M = Xf(P, list("s" = pr["s"], "dy" = pr["dy"]), pv[1], pv[2])
			var/hd = GameUINum(pr["hold"], 1)
			var/list/hc = (hd < 1) ? list(hd, 0, 0, 0, hd, 0, 0, 0, hd) : null
			animate(P, transform = M, alpha = RestAlpha(P), color = flash, time = GameUINum(pr["t"], 0), easing = GameUIEase(pr["e"]))
			animate(color = hc, time = GameUINum(fl["t"], 1), easing = GameUIEase(fl["e"]))
		else
			animate(P, transform = matrix(), alpha = RestAlpha(P), color = null, time = GameUINum(rl["t"], 1.2), easing = GameUIEase(rl["e"]))

/datum/gameui_state/proc/Deny(lid)
	var/list/L = ListDoc(lid)
	var/list/T = L["timing"]
	var/list/dn = T["deny"]
	var/t = GameUINum(dn["t"], 0.45)
	var/list/sw = dn["swings"]
	var/dim = GameUINum(dn["dim"], 1)
	var/list/dc = (dim < 1) ? list(dim, 0, 0, 0, dim, 0, 0, 0, dim) : null
	var/row = vis[lid]
	Log("deny [lid] [row]")
	for(var/atom/movable/gameui_piece/P in pieces)
		if(P.lid != lid || P.shown != 1)
			continue
		if(P.role != "cursor" && !(P.role == "sel" && P.row == row))
			continue
		animate(P, transform = matrix().Translate(Scaled(sw[1]), 0), color = dc, time = t, easing = QUAD_EASING | EASE_OUT)
		for(var/i = 2 to sw.len)
			animate(transform = matrix().Translate(Scaled(sw[i]), 0), time = t, easing = SINE_EASING)
		animate(transform = matrix(), color = null, time = t, easing = QUAD_EASING | EASE_OUT)
