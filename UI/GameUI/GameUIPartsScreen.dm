/datum/gameui_screen/proc/PartApply(client/C, datum/gameui_state/S, atom/movable/gameui_piece/P)
	return 0

/datum/gameui_screen/proc/KeyMap(client/C, datum/gameui_state/S, list/out)

/datum/gameui_state/var/atom/drop_over

/atom/movable/gameui_piece/MouseDrop(atom/over_object, atom/src_location, atom/over_location, src_control, over_control, params)
	if(st && st.open)
		st.drop_over = over_object
		st.screen.Mouse(st.C, st, src, "drop")
		st.drop_over = null

/datum/gameui_state/proc/ScrBox(list/sp, anchor)
	return list(sp["cx"] + DX(anchor), sp["cy"] + DY(anchor))

/datum/gameui_state/proc/ScrMult(k, wide = 0)
	var/ss = geo["ss"]
	if(ss == 1)
		return k
	return max(1, GameUIRoundHalfEven((wide ? wide : k) * ss))

/datum/gameui_state/proc/ScrIconAt(atom/movable/gameui_piece/P, f, state, cx_ref, cy_ref, k, wide = 0)
	var/list/sz = GameUIIconSize(f)
	var/w = sz[1]
	var/h = sz[2]
	var/ss = geo["ss"]
	var/k2 = ScrMult(k, wide)
	var/left
	var/top
	if(ss == 1)
		left = round(cx_ref - w * k / 2 + 0.5)
		top = round(cy_ref - h * k / 2 + 0.5)
	else
		left = GameUIRoundHalfEven(cx_ref * ss - w * k2 / 2)
		top = GameUIRoundHalfEven(cy_ref * ss - h * k2 / 2)
	P.icon = null
	P.icon_state = null
	P.maptext = null
	var/obj/D = new
	D.icon = f
	D.icon_state = state
	D.plane = FLOAT_PLANE
	D.layer = FLOAT_LAYER
	D.mouse_opacity = 0
	D.appearance_flags = PIXEL_SCALE | KEEP_TOGETHER
	D.transform = matrix(k2, 0, (k2 - 1) * w / 2, 0, k2, (k2 - 1) * h / 2)
	P.vis_contents.Cut()
	P.vis_contents += D
	P.appearance_flags = PIXEL_SCALE | KEEP_TOGETHER
	P.fx = left
	P.fy = top
	P.fw = w * k2
	P.fh = h * k2
	P.icx = left + w * k2 / 2
	P.icy = top + h * k2 / 2
	P.mult = k2
	Place(P)

/datum/gameui_state/proc/ScrIcon(atom/movable/gameui_piece/P)
	var/list/sp = P.it["icon"]
	var/list/v = data[sp["bind"]]
	if(!islist(v) || !v[1])
		P.icon = null
		P.vis_contents.Cut()
		return 0
	var/cx = sp["cx"]
	if(sp["indent"] && data[sp["indent"]])
		cx += GameUINum(sp["indent_by"], 0)
	var/anchor = P.it["anchor"]
	ScrIconAt(P, v[1], v[2], cx + DX(anchor), sp["cy"] + DY(anchor), sp["k"], GameUINum(sp["wide"], 0))
	var/fade = sp["fade"] ? data[sp["fade"]] : null
	P.rest_alpha = isnum(fade) ? round(255 * fade) : 255
	if(P.shown == 1 && !P.hidden)
		P.alpha = P.rest_alpha
	return 1

/datum/gameui_state/proc/ScrStrip(key, w, h)
	var/k = "strip:[key]:[w]"
	if(!gameui_built[k])
		var/icon/I = icon(GameUIArt(key))
		I.Scale(max(1, w), h)
		gameui_built[k] = fcopy_rsc(I)
	return gameui_built[k]

/datum/gameui_state/proc/ScrFlat(atom/movable/gameui_piece/P, x, y, w, h, list/rgba)
	P.icon = GameUIColorBox(max(1, w), max(1, h), rgb(rgba[1], rgba[2], rgba[3]))
	P.icon_state = null
	P.color = null
	P.fx = x
	P.fy = y
	P.fw = w
	P.fh = h
	P.icx = x + w / 2
	P.icy = y + h / 2
	P.rest_alpha = (rgba.len >= 4) ? rgba[4] : 255
	if(P.shown == 1 && !P.hidden)
		P.alpha = P.rest_alpha
	Place(P)
	return 1

/datum/gameui_state/proc/ScrVeil(atom/movable/gameui_piece/P)
	return ScrFlat(P, 0, 0, geo["FW"], geo["FH"], P.it["veil"]["rgba"])

/datum/gameui_state/proc/ScrRowStrip(atom/movable/gameui_piece/P, list/src_art, y_ref)
	var/w = geo["FW"]
	var/y = RefFinal(y_ref + DY(P.it["anchor"]))
	P.icon = ScrStrip(src_art["art"], w, src_art["h"])
	P.icon_state = null
	P.color = null
	P.fx = 0
	P.fy = y
	P.fw = w
	P.fh = src_art["h"]
	P.icx = 0
	P.icy = y + P.fh / 2
	Place(P)
	return 1

/datum/gameui_state/proc/ScrArtAt(atom/movable/gameui_piece/P, key, x, y)
	var/list/sz = GameUIArtSize(key)
	P.icon = GameUIArt(key)
	P.icon_state = null
	P.fx = x
	P.fy = y
	P.fw = sz[1]
	P.fh = sz[2]
	P.icx = x + sz[1] / 2
	P.icy = y + sz[2] / 2
	Place(P)
	return 1

/proc/GameUIColorBox(w, h, c)
	var/key = "box:[w]x[h]:[c]"
	if(!gameui_built[key])
		var/icon/I = GameUICanvas(max(1, w), max(1, h))
		I.DrawBox(c, 1, 1, max(1, w), max(1, h))
		gameui_built[key] = fcopy_rsc(I)
	return gameui_built[key]

/datum/gameui_state/proc/GlyphTable()
	if(!doc)
		return null
	if(doc["skills"])
		return doc["skills"]["glyphs"]
	if(doc["popup"])
		return doc["popup"]["glyphs"]
	return null

/datum/gameui_state/proc/GTextW(t, role, pxf)
	var/list/G = GlyphTable()
	var/list/R = G ? G[geo["set"]] : null
	var/list/W = (R && R[role]) ? R[role]["[pxf]"] : null
	var/extra = 0
	if(W)
		for(var/g in W)
			var/n = 0
			var/i = findtext(t, g)
			while(i)
				n++
				i = findtext(t, g, i + length(g))
			if(n)
				t = replacetext(t, g, "")
				extra += n * W[g]
	return TextW(t, role, pxf, 0) + extra
