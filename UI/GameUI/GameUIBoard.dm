#define GAMEUI_BOARD_PAN_TIME 2.8
#define GAMEUI_BOARD_FADE_TIME 2
#define GAMEUI_BOARD_DRAG_SLOP 6

var/global/list/gameui_board_els = list()
var/global/list/gameui_board_keys = list()

/obj/gameui_bkid
	plane = FLOAT_PLANE
	layer = FLOAT_LAYER
	appearance_flags = PIXEL_SCALE
	mouse_opacity = 0
	var/tmp/eid
	var/tmp/bw = 0
	var/tmp/bh = 0
	var/tmp/want_alpha = 255
	var/tmp/want_color

/atom/movable/gameui_piece/gameui_pad
	var/tmp/drag_params

/atom/movable/gameui_piece/gameui_pad/MouseDrag(over_object, src_location, over_location, src_control, over_control, params)
	if(st && st.open)
		drag_params = params
		st.screen.Mouse(st.C, st, src, "drag")

/atom/movable/gameui_piece/gameui_pad/MouseDown(location, control, params)
	drag_params = params
	..()

/atom/movable/gameui_piece/gameui_pad/MouseUp(location, control, params)
	if(st && st.open)
		drag_params = params
		st.screen.Mouse(st.C, st, src, "dragend")

/atom/movable/gameui_piece/gameui_pad/MouseDrop(atom/over_object, atom/src_location, atom/over_location, src_control, over_control, params)
	if(st && st.open)
		drag_params = params
		st.screen.Mouse(st.C, st, src, "dragend")

/proc/GameUIElTables(name, els_proc, keys_proc)
	if(!gameui_board_els[name])
		gameui_board_els[name] = call(els_proc)()
		gameui_board_keys[name] = json_decode(call(keys_proc)())

/datum/gameui_layer
	var/datum/gameui_state/S
	var/list/els
	var/list/keys
	var/atom/movable/gameui_piece/holder
	var/atom/movable/root
	var/list/kids = list()
	var/list/looks = list()
	var/list/order = list()
	var/ox = 0
	var/oy = 0
	var/oh = 1

/datum/gameui_layer/New(datum/gameui_state/s, name, els_proc, keys_proc)
	S = s
	GameUIElTables(name, els_proc, keys_proc)
	els = gameui_board_els[name]
	keys = gameui_board_keys[name]

/datum/gameui_layer/proc/ElAt(eid)
	var/list/e = els[eid]
	if(!e)
		return null
	var/list/vl = e[S.geo["set"]]
	var/list/v = S.Variant(vl, "CC")
	var/key = keys[v[1] + 1]
	var/list/sz = GameUIArtSize(key)
	return list(key, v[2], v[3], sz[1], sz[2])

/datum/gameui_layer/proc/Attach(atom/movable/gameui_piece/P)
	var/moved = (holder != P)
	if(moved)
		for(var/key in kids)
			for(var/obj/gameui_bkid/K in kids[key])
				if(root)
					root.vis_contents -= K
				P.vis_contents += K
	holder = P
	root = P
	P.appearance_flags = PIXEL_SCALE | KEEP_TOGETHER
	P.icon = GameUIBlankIcon(1, 1)
	P.fx = 0
	P.fy = 0
	P.fw = 1
	P.fh = 1
	P.icx = GameUINum(P.it["pivot_x"], 0)
	P.icy = GameUINum(P.it["pivot_y"], 0)
	S.Place(P)
	if(moved || ox != 0 || oy != 0 || oh != 1)
		ox = 0
		oy = 0
		oh = 1
	for(var/key in looks)
		PlaceKey(key)
	return 1

/datum/gameui_layer/proc/SetLook(key, list/entries, ord, fade = 0)
	order[key] = ord
	var/list/old = looks[key]
	if(old && LookSame(old, entries) && kids[key])
		return 0
	looks[key] = entries
	PlaceKey(key, fade)
	return 1

/datum/gameui_layer/proc/LookSame(list/a, list/b)
	if(a.len != b.len)
		return 0
	for(var/i = 1 to a.len)
		var/list/x = a[i]
		var/list/y = b[i]
		if(x[1] != y[1] || x[2] != y[2] || x[3] != y[3])
			return 0
	return 1

/datum/gameui_layer/proc/DropKey(key)
	var/list/have = kids[key]
	if(!have)
		return
	for(var/obj/gameui_bkid/K in have)
		if(root)
			root.vis_contents -= K
	kids -= key

/datum/gameui_layer/proc/PlaceKey(key, fade = 0)
	var/list/entries = looks[key]
	if(!entries || !root || !S.geo)
		return
	var/list/have = kids[key]
	if(!have)
		have = list()
		kids[key] = have
	var/base = 1 + GameUINum(order[key], 0) / 1000
	var/n = 0
	for(var/list/e in entries)
		var/list/at = ElAt(e[1])
		if(!at)
			continue
		n++
		var/obj/gameui_bkid/K
		var/fresh = 0
		if(have.len >= n)
			K = have[n]
		else
			K = new
			have += K
			root.vis_contents += K
			fresh = 1
		var/same = (K.eid == e[1])
		K.eid = e[1]
		K.icon = GameUIArt(at[1])
		K.bw = at[4]
		K.bh = at[5]
		K.pixel_x = at[2] - ox
		K.pixel_y = (oy + oh) - (at[3] + at[5])
		K.layer = base + n / 100000
		var/a = isnull(e[3]) ? 255 : e[3]
		K.want_alpha = a
		K.want_color = e[2]
		if(fade && (!same || fresh))
			animate(K)
			K.alpha = 0
			K.color = e[2]
			animate(K, alpha = a, time = fade, easing = CUBIC_EASING | EASE_OUT)
		else if(fade)
			animate(K, alpha = a, color = e[2], time = fade, easing = CUBIC_EASING | EASE_OUT)
		else
			animate(K)
			K.color = e[2]
			K.alpha = a
			K.transform = null
	while(have.len > n)
		var/obj/gameui_bkid/D = have[have.len]
		root.vis_contents -= D
		have.len--

/datum/gameui_layer/proc/KidsOf(key)
	var/list/l = kids[key]
	return l ? l : list()

/datum/gameui_layer/proc/Replace()
	for(var/key in looks)
		PlaceKey(key)

/datum/gameui_layer/proc/Clear()
	if(root)
		for(var/key in kids)
			for(var/obj/gameui_bkid/K in kids[key])
				root.vis_contents -= K
	kids = list()
	looks = list()
	holder = null
	root = null

/datum/gameui_board
	parent_type = /datum/gameui_layer
	var/list/bd
	var/obj/gameui_bkid/slider
	var/list/sec_of = list()
	var/list/built = list()
	var/focus = 1
	var/shift = 0
	var/hx = 0
	var/hy = 0
	var/hw = 0
	var/hh = 0
	var/laid
	var/pan_token = 0
	var/panning = 0
	var/list/pads = list()
	var/atom/movable/gameui_piece/gameui_pad/drag
	var/drag_y0
	var/drag_shift0
	var/dragging = 0

/datum/gameui_board/New(datum/gameui_state/s, name, els_proc, keys_proc, list/doc)
	..(s, name, els_proc, keys_proc)
	bd = doc

/datum/gameui_board/proc/G()
	return bd["geo"]

/datum/gameui_board/proc/Tops(i)
	var/list/secs = bd["sections"]
	var/list/sec = secs[i]
	return sec["top"]

/datum/gameui_board/proc/SecCount()
	var/list/secs = bd["sections"]
	return secs.len

/datum/gameui_board/proc/ShiftFor(i)
	var/t = Tops(i)
	return (S.geo["ss"] == 1) ? t : GameUIRoundHalfEven(t * S.geo["ss"])

/datum/gameui_board/proc/ClipRect()
	var/list/g = G()
	var/ss = S.geo["ss"]
	var/dx = S.DX("CC")
	var/dy = S.DY("CC")
	var/bot = S.geo["rh"] - dy
	var/bh = bot - g["top"]
	if(ss == 1)
		return list(g["bx"] + dx, g["top"] + dy, g["bw"], bh)
	var/l = GameUIRoundHalfEven((g["bx"] + dx) * ss)
	var/t = GameUIRoundHalfEven((g["top"] + dy) * ss)
	var/r = GameUIRoundHalfEven((g["bx"] + dx + g["bw"]) * ss)
	var/b = GameUIRoundHalfEven((g["top"] + dy + bh) * ss)
	return list(l, t, r - l, b - t)

/datum/gameui_board/proc/HintCut()
	var/list/g = G()
	var/list/ba = g["band_at"]
	var/band = ba[1] + S.DX("RB") - S.DX("CC")
	var/t = GameUIRoundHalfEven((band - g["col0"]) / g["cpitch"])
	var/left = g["col0"] + g["cpitch"] * t - round(g["cpitch"] / 2) - g["bx"]
	var/zero = ba[2] + S.DY("RB") - (g["top"] + S.DY("CC")) - g["hint_gap"]
	return list(left, zero - g["hint_soft"], zero)

/datum/gameui_board/proc/MaskIcon(w, h)
	var/list/g = G()
	var/ss = S.geo["ss"]
	var/ft = (ss == 1) ? g["fade_t"] : GameUIRoundHalfEven(g["fade_t"] * ss)
	var/fb = (ss == 1) ? g["fade_b"] : GameUIRoundHalfEven(g["fade_b"] * ss)
	var/list/hc = HintCut()
	var/x0 = max(0, GameUIRoundHalfEven(hc[1] * ss))
	var/y0 = GameUIRoundHalfEven(hc[2] * ss)
	var/y1 = GameUIRoundHalfEven(hc[3] * ss)
	var/key = "bmask:[w]x[h]:[ft]:[fb]:[x0]:[y0]:[y1]"
	if(gameui_built[key])
		return gameui_built[key]
	var/icon/I = GameUICanvas(w, h)
	var/list/rows_l = list()
	var/list/rows_r = list()
	for(var/y = 0 to h - 1)
		var/a = 255
		if(y < ft)
			a = GameUIRoundHalfEven(255 * y / ft)
		var/fromb = h - 1 - y
		if(fromb < fb)
			a = min(a, GameUIRoundHalfEven(255 * fromb / fb))
		rows_l += a
		var/ar = a
		if(x0 < w && y >= max(0, y0))
			var/k = (y >= y1) ? 0 : (y1 - y) / max(1, y1 - y0)
			ar = GameUIRoundHalfEven(a * k)
		rows_r += ar
	GameUIMaskRuns(I, rows_l, 1, min(w, x0), h)
	if(x0 < w)
		GameUIMaskRuns(I, rows_r, x0 + 1, w, h)
	gameui_built[key] = fcopy_rsc(I)
	return gameui_built[key]

/proc/GameUIMaskRuns(icon/I, list/rows, xa, xb, h)
	if(xb < xa)
		return
	var/i = 1
	var/n = rows.len
	while(i <= n)
		var/a = rows[i]
		var/j = i
		while(j < n && rows[j + 1] == a)
			j++
		if(a > 0)
			I.DrawBox(rgb(255, 255, 255, a), xa, h - j + 1, xb, h - i + 1)
		i = j + 1

/datum/gameui_board/Attach(atom/movable/gameui_piece/P)
	holder = P
	var/list/r = ClipRect()
	hx = r[1]
	hy = r[2]
	hw = r[3]
	hh = r[4]
	P.icon = GameUIBlankIcon(hw, hh)
	P.appearance_flags = PIXEL_SCALE | KEEP_TOGETHER
	P.fx = hx
	P.fy = hy
	P.fw = hw
	P.fh = hh
	P.icx = hx + hw / 2
	P.icy = hy + hh / 2
	S.Place(P)
	P.filters = filter(type = "alpha", icon = MaskIcon(hw, hh))
	if(!slider)
		slider = new
	if(!(slider in P.vis_contents))
		P.vis_contents += slider
	root = slider
	ox = hx
	oy = hy
	oh = hh
	var/k = "[S.geo_key]|[S.geo["set"]]|[hx],[hy],[hw],[hh]"
	if(laid != k)
		laid = k
		Rebuild()
	if(!panning && !dragging)
		shift = ShiftFor(focus)
		animate(slider)
		slider.transform = matrix(1, 0, 0, 0, 1, shift)
	return 1

/datum/gameui_board/proc/SetSecLook(key, list/entries, ord, sec, fade = 0)
	sec_of[key] = sec
	order[key] = ord
	if(!Wanted(sec))
		looks[key] = entries
		DropKey(key)
		return 0
	return SetLook(key, entries, ord, fade)

/datum/gameui_board/proc/Wanted(sec)
	if(built["[sec]"])
		return 1
	return abs(sec - focus) <= 1

/datum/gameui_board/proc/Rebuild()
	for(var/key in looks)
		if(Wanted(sec_of[key]))
			PlaceKey(key)
		else
			DropKey(key)

/datum/gameui_board/proc/Pan(sec, time = GAMEUI_BOARD_PAN_TIME)
	sec = clamp(sec, 1, SecCount())
	var/from = focus
	if(sec == from && !dragging)
		return 0
	focus = sec
	for(var/i = min(from, sec) to max(from, sec))
		built["[i]"] = 1
	Rebuild()
	var/target = ShiftFor(sec)
	var/tok = ++pan_token
	panning = 1
	PadsOff()
	if(slider)
		animate(slider, transform = matrix(1, 0, 0, 0, 1, target), time = time, easing = CUBIC_EASING | EASE_OUT)
	shift = target
	spawn(round(time, 1) + 1)
		if(tok == pan_token)
			PanSettled()
	return 1

/datum/gameui_board/proc/PanSettled()
	panning = 0
	built = list()
	Rebuild()
	S.screen.Mouse(S.C, S, null, "settled")

/datum/gameui_board/proc/NodeRect(list/nd)
	var/list/hb = nd["hit"]
	var/ss = S.geo["ss"]
	var/dx = S.DX("CC")
	var/dy = S.DY("CC") - Tops(focus)
	if(ss == 1)
		return list(hb[1] + dx, hb[2] + dy, hb[3], hb[4])
	var/l = GameUIRoundHalfEven((hb[1] + dx) * ss)
	var/t = GameUIRoundHalfEven((hb[2] + dy) * ss)
	return list(l, t, GameUIRoundHalfEven((hb[1] + dx + hb[3]) * ss) - l, GameUIRoundHalfEven((hb[2] + dy + hb[4]) * ss) - t)

/datum/gameui_board/proc/PadsPlace(list/nodes, list/names, layer_base)
	if(!S.geo || !holder)
		return
	while(pads.len < names.len)
		var/atom/movable/gameui_piece/gameui_pad/N = new
		N.st = S
		N.role = "hit"
		N.lid = "node"
		N.kind = "hit"
		N.alpha = 0
		N.mo = 2
		pads += N
	if(!drag)
		drag = new
		drag.st = S
		drag.role = "drag"
		drag.lid = "drag"
		drag.kind = "hit"
		drag.alpha = 0
		drag.mo = 2
		drag.it = list("z" = 0)
	var/list/g = G()
	var/ss = S.geo["ss"]
	var/ft = GameUIRoundHalfEven(g["fade_t"] * ss)
	var/fb = GameUIRoundHalfEven(g["fade_b"] * ss)
	drag.icon = GameUIBlankIcon(hw, hh)
	drag.fx = hx
	drag.fy = hy
	drag.fw = hw
	drag.fh = hh
	drag.layer = layer_base
	drag.mouse_opacity = 2
	drag.shown = 1
	S.Place(drag)
	if(!(drag in S.C.screen))
		S.C.screen += drag
	for(var/i = 1 to names.len)
		var/atom/movable/gameui_piece/gameui_pad/P = pads[i]
		P.row = i - 1
		P.it = list("node" = names[i], "z" = 0)
		var/list/nd = nodes[names[i]]
		var/list/r = NodeRect(nd)
		var/cy = r[2] + r[4] / 2
		var/ok = (nd["sec"] + 1 == focus) && cy > hy + ft && cy < hy + hh - fb
		P.icon = GameUIBlankIcon(max(1, r[3]), max(1, r[4]))
		P.fx = r[1]
		P.fy = r[2]
		P.fw = r[3]
		P.fh = r[4]
		P.layer = layer_base + 0.0001
		S.Place(P)
		P.shown = ok
		P.mouse_opacity = (ok && !panning && !dragging) ? 2 : 0
		if(!(P in S.C.screen))
			S.C.screen += P

/datum/gameui_board/proc/PadsOff()
	for(var/atom/movable/gameui_piece/gameui_pad/P in pads)
		P.mouse_opacity = 0

/datum/gameui_board/proc/PadsDrop()
	if(!S.C)
		return
	for(var/atom/movable/gameui_piece/gameui_pad/P in pads)
		S.C.screen -= P
	if(drag)
		S.C.screen -= drag

/datum/gameui_board/proc/DragY(params)
	var/list/p = params2list(params)
	var/sl = p["screen-loc"]
	if(!sl)
		return null
	var/list/parts = splittext(sl, ",")
	if(parts.len < 2)
		return null
	var/list/yp = splittext(parts[parts.len], ":")
	var/ty = text2num(yp[1])
	var/py = (yp.len > 1) ? text2num(yp[2]) : 0
	if(isnull(ty))
		return null
	return (ty - 1) * world.icon_size + py

/datum/gameui_board/proc/DragStart(params)
	var/y = DragY(params)
	if(!isnull(y))
		drag_y0 = y
		drag_shift0 = shift

/datum/gameui_board/proc/DragMove(params)
	var/y = DragY(params)
	if(isnull(y))
		return
	if(!dragging)
		if(isnull(drag_y0))
			drag_y0 = y
			drag_shift0 = shift
		if(abs(y - drag_y0) < GAMEUI_BOARD_DRAG_SLOP)
			return
		dragging = 1
		pan_token++
		panning = 1
		PadsOff()
		for(var/i = 1 to SecCount())
			built["[i]"] = 1
		Rebuild()
		return
	var/t = S.geo["t"]
	var/d = (y - drag_y0) / max(0.01, t)
	shift = clamp(drag_shift0 + d, ShiftFor(1), ShiftFor(SecCount()))
	if(slider)
		animate(slider, transform = matrix(1, 0, 0, 0, 1, shift), time = 0.5)

/datum/gameui_board/proc/DragEnd()
	if(!dragging)
		drag_y0 = null
		return 0
	dragging = 0
	drag_y0 = null
	var/best = focus
	var/far = 1e9
	for(var/i = 1 to SecCount())
		var/d = abs(ShiftFor(i) - shift)
		if(d < far)
			far = d
			best = i
	focus = best
	var/target = ShiftFor(best)
	var/tok = ++pan_token
	if(slider)
		animate(slider, transform = matrix(1, 0, 0, 0, 1, target), time = GAMEUI_BOARD_PAN_TIME, easing = CUBIC_EASING | EASE_OUT)
	shift = target
	spawn(round(GAMEUI_BOARD_PAN_TIME, 1) + 1)
		if(tok == pan_token)
			PanSettled()
	return best

/datum/gameui_board/proc/DragFraction()
	var/lo = ShiftFor(1)
	var/hi = ShiftFor(SecCount())
	return (hi > lo) ? (shift - lo) / (hi - lo) : 0

/datum/gameui_board/proc/Step(list/nodes, cur, dir)
	var/list/a = nodes[cur]
	if(!a)
		return cur
	var/ax = a["x"]
	var/ay = a["y"]
	var/best = cur
	var/score = 1e9
	for(var/n in nodes)
		if(n == cur)
			continue
		var/list/b = nodes[n]
		var/dx = b["x"] - ax
		var/dy = b["y"] - ay
		var/along
		var/across
		switch(dir)
			if("UP")
				along = -dy
				across = abs(dx)
			if("DOWN")
				along = dy
				across = abs(dx)
			if("LEFT")
				along = -dx
				across = abs(dy)
			if("RIGHT")
				along = dx
				across = abs(dy)
		if(along <= 0)
			continue
		if((dir == "LEFT" || dir == "RIGHT") && b["sec"] != a["sec"])
			continue
		var/sc = along + across * 2
		if(sc < score)
			score = sc
			best = n
	return best

/datum/gameui_board/Clear()
	pan_token++
	panning = 0
	dragging = 0
	PadsDrop()
	if(slider)
		slider.vis_contents.Cut()
		animate(slider)
	kids = list()
	looks = list()
	laid = null
	built = list()
	holder = null

/datum/gameui_board/proc/BackdropStop(sec)
	var/list/g = G()
	var/key = "[S.geo["rw"]]x[S.geo["rh"]]:[S.geo["set"]]"
	var/list/st = g["stops"][key]
	if(st)
		return st[sec]
	var/last = 0
	for(var/i = 1 to SecCount())
		last = max(last, Tops(i))
	var/rate = max(0, min(g["parallax"], (g["art_h"] - S.geo["rh"] - g["bg_rest"]) / max(1, last)))
	return g["bg_rest"] + GameUIRoundHalfEven(Tops(sec) * rate)

/datum/gameui_backdrop
	var/datum/gameui_state/S
	var/list/nd
	var/atom/movable/gameui_piece/holder
	var/obj/gameui_bkid/slider
	var/list/kids = list()
	var/y = 0
	var/laid
	var/token = 0

/datum/gameui_backdrop/New(datum/gameui_state/s, list/navy)
	S = s
	nd = navy

/datum/gameui_backdrop/proc/FinalY(stop)
	if(S.geo["ss"] == 1)
		return stop
	return GameUIRoundHalfEven(stop * S.geo["FW"] / S.geo["rw"])

/datum/gameui_backdrop/proc/Plan()
	var/list/n = nd[S.geo["set"]]
	var/FW = S.geo["FW"]
	var/W = n["w"]
	var/split = n["split"]
	var/list/out = list()
	var/left = 0
	var/total = 0
	var/list/cols = list()
	if(FW > W)
		var/extra = FW - W
		var/list/widths = n["cells"]
		var/k = 0
		while(total < extra)
			var/ci = (k % widths.len) + 1
			cols += list(list(ci, total))
			total += widths[ci]
			k++
		left = round((total - extra) / 2)
	for(var/list/sl in n["A"])
		out += list(list(sl[1], sl[2] - left, sl[3]))
	for(var/list/c in cols)
		for(var/list/sl in n["cell_art"][c[1]])
			out += list(list(sl[1], split - left + c[2] + sl[2], sl[3]))
	for(var/list/sl in n["B"])
		out += list(list(sl[1], split - left + total + sl[2], sl[3]))
	return out

/datum/gameui_backdrop/proc/Attach(atom/movable/gameui_piece/P, stop)
	holder = P
	var/FW = S.geo["FW"]
	var/FH = S.geo["FH"]
	P.appearance_flags = PIXEL_SCALE | KEEP_TOGETHER
	P.icon = GameUIBlankIcon(FW, FH)
	P.fx = 0
	P.fy = 0
	P.fw = FW
	P.fh = FH
	P.icx = FW / 2
	P.icy = FH / 2
	S.Place(P)
	if(!slider)
		slider = new
	if(!(slider in P.vis_contents))
		P.vis_contents += slider
	var/k = "[S.geo_key]|[S.geo["set"]]"
	if(laid != k)
		laid = k
		token++
		y = FinalY(stop)
		Build(y, y)
		animate(slider)
		slider.transform = matrix(1, 0, 0, 0, 1, y)
	return 1

/datum/gameui_backdrop/proc/Build(ya, yb)
	var/FH = S.geo["FH"]
	var/lo = min(ya, yb) - 8
	var/hi = max(ya, yb) + FH + 8
	var/n = 0
	for(var/list/p in Plan())
		var/key = p[1]
		var/list/sz = GameUIArtSize(key)
		if(p[3] + sz[2] < lo || p[3] > hi)
			continue
		n++
		var/obj/gameui_bkid/K
		if(kids.len >= n)
			K = kids[n]
		else
			K = new
			kids += K
			slider.vis_contents += K
		K.icon = GameUIArt(key)
		K.pixel_x = p[2]
		K.pixel_y = FH - (p[3] + sz[2])
		K.layer = 1 + n / 100000
	while(kids.len > n)
		var/obj/gameui_bkid/D = kids[kids.len]
		slider.vis_contents -= D
		kids.len--

/datum/gameui_backdrop/proc/Slide(stop, time = GAMEUI_BOARD_PAN_TIME)
	if(!slider || !S.geo)
		return
	var/ny = FinalY(stop)
	if(ny == y)
		return
	var/oy2 = y
	y = ny
	Build(oy2, ny)
	var/tok = ++token
	animate(slider, transform = matrix(1, 0, 0, 0, 1, ny), time = time, easing = CUBIC_EASING | EASE_OUT)
	spawn(round(time, 1) + 1)
		if(tok == token && slider)
			Build(ny, ny)

/datum/gameui_backdrop/proc/Follow(stop_a, stop_b, f)
	if(!slider || !S.geo)
		return
	var/ny = round(FinalY(stop_a) + (FinalY(stop_b) - FinalY(stop_a)) * f + 0.5)
	var/oy2 = y
	y = ny
	Build(oy2, ny)
	token++
	animate(slider, transform = matrix(1, 0, 0, 0, 1, ny), time = 0.5)

/datum/gameui_backdrop/proc/Clear()
	token++
	if(slider)
		slider.vis_contents.Cut()
		animate(slider)
	kids = list()
	laid = null
	holder = null
