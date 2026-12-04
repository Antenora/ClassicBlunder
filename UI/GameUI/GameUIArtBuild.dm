var/global/list/gameui_art_table
var/global/list/gameui_art_size
var/global/list/gameui_built = list()

/proc/GameUIArtLoad()
	if(!gameui_art_table)
		gameui_art_table = GameUIArtTable()
		gameui_art_size = GameUIArtSizes()

/proc/GameUIArt(key)
	GameUIArtLoad()
	return gameui_art_table[key]

/proc/GameUIArtSize(key)
	GameUIArtLoad()
	var/list/s = gameui_art_size[key]
	return s ? s : list(32, 32)

/proc/GameUICanvas(w, h)
	var/icon/I = icon('UI/Blank.dmi')
	I.Scale(w, h)
	return I

/proc/GameUIBlankIcon(w, h)
	var/key = "blank:[w]x[h]"
	if(!gameui_built[key])
		gameui_built[key] = fcopy_rsc(GameUICanvas(max(1, w), max(1, h)))
	return gameui_built[key]

/proc/GameUIChunks(res, w, h, vw, vh)
	if(w <= vw && h <= vh)
		return list(list(res, 0, 0, w, h))
	var/list/out = list()
	var/cw = min(w, vw)
	var/ch = min(h, vh)
	for(var/y = 0, y < h, y += ch)
		for(var/x = 0, x < w, x += cw)
			var/pw = min(cw, w - x)
			var/ph = min(ch, h - y)
			var/key = "chunk:\ref[res]:[x]:[y]:[pw]:[ph]"
			if(!gameui_built[key])
				var/icon/I = icon(res)
				I.Crop(x + 1, h - (y + ph) + 1, x + pw, h - y)
				gameui_built[key] = fcopy_rsc(I)
			out += list(list(gameui_built[key], x, y, pw, ph))
	return out

/proc/GameUIRuns(list/widths, need)
	var/total = 0
	var/n = 0
	while(total < need)
		total += widths[(n % widths.len) + 1]
		n++
	return total

/proc/GameUIFieldPieces(list/doc, list/geo)
	var/list/F = doc["stretch"]["field"]
	var/rw = geo["rw"]
	var/rh = geo["rh"]
	var/ey = geo["ey"]
	var/list/out = list()
	if(geo["set"] == "1080" && rw == GAMEUI_DESIGN_W && rh <= GAMEUI_DESIGN_H)
		var/r0 = -round(ey / 2)
		for(var/list/sl in F["asdrawn"]["F"])
			out += list(list(sl[1], sl[2], sl[3] - r0, 0, 0))
		return out
	var/list/f = F[geo["set"]]
	var/k = geo["ss"]
	var/w = (k == 1) ? rw : GameUIRoundHalfEven(rw * k)
	var/hh = (k == 1) ? rh : GameUIRoundHalfEven(rh * k)
	var/W = f["w"]
	var/H = f["h"]
	var/split = f["split"]
	var/y0 = f["y0"]
	var/list/cols = list()
	if(w > W)
		var/total = GameUIRuns(f["cells"], w - W)
		var/left = round((total - (w - W)) / 2)
		cols += list(list("A", -left))
		var/n = 0
		while(n * f["period_x"] < total)
			cols += list(list("B", split - left + n * f["period_x"]))
			n++
		cols += list(list("B", split - left + total))
	else
		var/x0 = round((W - w) / 2)
		cols += list(list("A", -x0))
		cols += list(list("B", split - x0))
	var/list/rows = list()
	if(hh > H)
		var/extra = hh - H
		var/tot = GameUIRuns(f["tall"], max(extra, f["y1"] - y0))
		var/top = round((tot - extra) / 2)
		rows += list(list("top", -top))
		var/m = 0
		while(m * f["period_y"] < tot)
			rows += list(list("low", m * f["period_y"] - top))
			m++
		rows += list(list("low", tot - top))
	else if(hh < H)
		var/r1 = (k == 1) ? -round(ey / 2) : -GameUIRoundHalfEven(round(ey / 2) * k)
		r1 = max(0, min(r1, H - hh))
		rows += list(list("all", -r1))
	else
		rows += list(list("all", 0))
	var/ci = 0
	for(var/list/cc in cols)
		var/ri = 0
		for(var/list/rr in rows)
			for(var/list/sl in f[cc[1]])
				if(rr[1] == "top" && sl[3] >= y0)
					continue
				if(rr[1] == "low" && sl[3] < y0)
					continue
				out += list(list(sl[1], cc[2] + sl[2], rr[2] + sl[3], ci, ri))
			ri++
		ci++
	return out

/proc/GameUIColumnRows(list/Cs, view_h, ss, cell_ref)
	var/H = Cs["h"]
	if(view_h == GAMEUI_DESIGN_H)
		return null
	var/cells = GameUIRoundHalfEven((view_h - GAMEUI_DESIGN_H) / cell_ref)
	var/target = (ss == 1) ? view_h : GameUIRoundHalfEven(view_h * ss)
	var/join = Cs["join"]
	var/cell = Cs["cell"]
	var/reach = Cs["reach"]
	var/top = join + min(0, cells * cell)
	var/list/rows = list()
	for(var/r = 0 to top - 1)
		rows += r
	var/list/slots = list()
	for(var/b in Cs["joins"])
		if(b <= top)
			slots += b
	if(cells > 0)
		for(var/j = 1 to cells)
			for(var/r = join - cell to join - 1)
				rows += r
		for(var/j = 1 to cells)
			slots += top + cell * j
	var/spare = target - rows.len - (H - join)
	var/list/uniq = list()
	for(var/s in slots)
		if(!(s in uniq))
			uniq += s
	var/list/desc = list()
	while(uniq.len)
		var/best = uniq[1]
		for(var/s in uniq)
			if(s > best)
				best = s
		desc += best
		uniq -= best
	if(desc.len && spare)
		var/each = round(abs(spare) / desc.len)
		var/extra = abs(spare) - each * desc.len
		for(var/i = 1 to desc.len)
			var/at = desc[i]
			var/n = min(each + ((i - 1) < extra ? 1 : 0), reach)
			if(n <= 0)
				continue
			if(spare > 0)
				for(var/q = 1 to n)
					rows.Insert(at + 1, join)
			else
				rows.Cut(at - n + 1, at + 1)
	var/left = target - rows.len - (H - join)
	if(left > 0)
		for(var/q = 1 to left)
			rows += join
	else if(left < 0)
		rows.Cut(rows.len + left + 1, 0)
	for(var/r = join to H - 1)
		rows += r
	return rows

/proc/GameUIColumnArt(list/doc, list/geo)
	var/list/Cs = doc["stretch"]["column"][geo["set"]]
	var/key = "col:[doc["screen"]]:[geo["set"]]:[geo["rh"]]"
	if(gameui_built[key])
		return gameui_built[key]
	var/res = GameUIArt(Cs["art"])
	var/list/rows = GameUIColumnRows(Cs, geo["rh"], geo["ss"], GameUINum(doc["stretch"]["column_cell"], 76))
	if(!rows)
		gameui_built[key] = list(res, Cs["w"], Cs["h"])
		return gameui_built[key]
	var/W = Cs["w"]
	var/H = Cs["h"]
	var/n = rows.len
	var/icon/srcicon = icon(res)
	var/icon/out = GameUICanvas(W, n)
	var/i = 1
	while(i <= n)
		var/a = rows[i]
		var/j = i
		if(i < n && rows[i + 1] == a)
			while(j < n && rows[j + 1] == a)
				j++
			var/icon/one = icon(srcicon)
			one.Crop(1, H - a, W, H - a)
			one.Scale(W, j - i + 1)
			out.Blend(one, ICON_OVERLAY, 1, n - j + 1)
		else
			while(j < n && rows[j + 1] == rows[j] + 1)
				j++
			var/L = j - i + 1
			var/icon/run = icon(srcicon)
			run.Crop(1, H - (a + L) + 1, W, H - a)
			out.Blend(run, ICON_OVERLAY, 1, n - j + 1)
		i = j + 1
	gameui_built[key] = list(fcopy_rsc(out), W, n)
	return gameui_built[key]

/proc/GameUIRibbonArt(list/doc, list/geo)
	var/list/R = doc["stretch"]["ribbon"][geo["set"]]
	var/need = (geo["ss"] == 1) ? geo["rw"] : GameUIRoundHalfEven(geo["rw"] * geo["ss"])
	var/key = "ribbon:[doc["screen"]]:[geo["set"]]:[need]"
	if(gameui_built[key])
		return gameui_built[key]
	var/res = GameUIArt(R["art"])
	var/W = R["w"]
	var/H = R["h"]
	var/more = need - W
	if(more <= 0)
		gameui_built[key] = list(res, W, H)
		return gameui_built[key]
	var/split = R["split"]
	var/icon/srcicon = icon(res)
	var/icon/out = GameUICanvas(need, H)
	var/icon/L = icon(srcicon)
	L.Crop(1, 1, split, H)
	out.Blend(L, ICON_OVERLAY, 1, 1)
	var/icon/M = icon(srcicon)
	M.Crop(split + 1, 1, split + 1, H)
	M.Scale(more, H)
	out.Blend(M, ICON_OVERLAY, split + 1, 1)
	var/icon/Rt = icon(srcicon)
	Rt.Crop(split + 1, 1, W, H)
	out.Blend(Rt, ICON_OVERLAY, split + more + 1, 1)
	gameui_built[key] = list(fcopy_rsc(out), need, H)
	return gameui_built[key]
