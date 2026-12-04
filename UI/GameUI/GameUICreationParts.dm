#define GAMEUI_CR_PLANE 98

/atom/movable/gameui_piece/var/tmp/cr_cdx = 0
/atom/movable/gameui_piece/var/tmp/cr_cdy = 0
/atom/movable/gameui_piece/var/tmp/cr_w = 0
/atom/movable/gameui_piece/var/tmp/cr_h = 0
/atom/movable/gameui_piece/var/tmp/cr_tag

/datum/gameui_state/var/list/cr_own = list()

/datum/gameui_state/proc/CrPiece(id, plane = GAMEUI_CR_PLANE)
	var/atom/movable/gameui_piece/P = cr_own[id]
	if(!P)
		P = new
		P.st = src
		P.kind = "cr"
		P.it = list("id" = id)
		P.alpha = 0
		P.mouse_opacity = 0
		P.appearance_flags = PIXEL_SCALE
		cr_own[id] = P
	P.plane = plane
	P.cr_tag = id
	if(!(P in C.screen))
		C.screen += P
	return P

/datum/gameui_state/proc/CrHas(id)
	return cr_own[id]

/datum/gameui_state/proc/CrDrop(id)
	var/atom/movable/gameui_piece/P = cr_own[id]
	if(!P)
		return
	C.screen -= P
	P.st = null
	cr_own -= id

/datum/gameui_state/proc/CrDropAll(prefix)
	for(var/id in cr_own.Copy())
		if(!prefix || findtext(id, prefix) == 1)
			CrDrop(id)

/datum/gameui_state/proc/CrPlace(atom/movable/gameui_piece/P, x, y, w, h)
	var/X = geo["vis_x"] + x
	var/Y = geo["vis_y"] + y
	var/cx = clamp(X, 0, max(0, geo["vw"] - w))
	var/cy = clamp(Y, 0, max(0, geo["vh"] - h))
	P.screen_loc = "1:[round(cx)],1:[round(geo["vh"] - cy - h)]"
	P.cr_cdx = X - cx
	P.cr_cdy = Y - cy
	P.cr_w = w
	P.cr_h = h

/datum/gameui_state/proc/CrXf(atom/movable/gameui_piece/P, dx = 0, dy = 0)
	return matrix(1, 0, P.cr_cdx + dx, 0, 1, -(P.cr_cdy + dy))

/proc/GameUICrSolidIcon()
	var/key = "crsolid"
	if(!gameui_built[key])
		var/icon/I = icon('UI/Blank.dmi')
		I.Scale(32, 32)
		I.DrawBox("#ffffff", 1, 1, 32, 32)
		gameui_built[key] = fcopy_rsc(I)
	return gameui_built[key]

/datum/gameui_state/proc/CrSolid(atom/movable/gameui_piece/P, color, a, x, y, w, h)
	P.icon = GameUICrSolidIcon()
	P.icon_state = ""
	P.color = color
	var/cx = x + w / 2
	var/cy = y + h / 2
	CrPlace(P, round(cx) - 16, round(cy) - 16, 32, 32)
	P.transform = matrix(w / 32, 0, P.cr_cdx + (cx - round(cx)), 0, h / 32, -(P.cr_cdy + (cy - round(cy))))
	P.cr_w = w
	P.cr_h = h
	return a

/datum/gameui_state/proc/CrFade(atom/movable/gameui_piece/P, a, t, delay = 0, e = QUAD_EASING | EASE_OUT)
	if(t <= 0 && delay <= 0)
		animate(P)
		P.alpha = a
		return
	animate(P, alpha = a, time = t, delay = delay, easing = e)

/datum/gameui_state/proc/CrTextW(t, role, px, track = 0)
	var/list/A = doc["adv"][geo["set"]]
	var/list/R = A ? A[role] : null
	var/list/W = R ? R["[px]"] : null
	var/list/AX = doc["adv_x"] ? doc["adv_x"][geo["set"]] : null
	var/list/RX = AX ? AX[role] : null
	var/ew = RX ? RX["[px]"] : null
	var/n = length_char(t)
	if(!W)
		return n * px * 0.6
	var/w = 0
	for(var/i = 1 to n)
		var/c = text2ascii_char(t, i)
		if(c >= 32 && c <= 126)
			w += W[c - 31]
		else if(c == 8230 && !isnull(ew))
			w += ew
		else
			w += W[46]
	return w + track * max(0, n - 1)

/datum/gameui_state/proc/CrWrap(t, room, role, px)
	var/list/out = list()
	if(!t)
		return out
	var/cur = ""
	var/lim = room * geo["ss"]
	for(var/word in splittext("[t]", " "))
		var/trial = cur ? "[cur] [word]" : word
		if(cur && CrTextW(trial, role, px) > lim)
			out += cur
			cur = word
		else
			cur = trial
	if(cur)
		out += cur
	return out

/datum/gameui_state/proc/CrEllipsis(t, room, role, px)
	var/lim = room * geo["ss"]
	while(findtext(t, " ") && CrTextW("[t]…", role, px) > lim)
		var/at = findlasttext(t, " ")
		t = copytext(t, 1, at)
	while(length_char(t) > 1 && CrTextW("[t]…", role, px) > lim)
		t = copytext_char(t, 1, -1)
	return "[t]…"

/datum/gameui_state/var/tmp/list/cr_fitspec
/datum/gameui_state/var/tmp/list/cr_fitdoc

/datum/gameui_state/proc/CrFit(t, id, room)
	t = "[t]"
	if(!t)
		return t
	if(cr_fitdoc != doc)
		cr_fitdoc = doc
		cr_fitspec = list()
		for(var/list/it in doc["items"])
			var/list/L = it["live_text"]
			if(L && L["fit"])
				cr_fitspec["[it["id"]]"] = list(L["role"], L["fit"]["sizes"])
	var/list/F = cr_fitspec[id]
	if(!F)
		return t
	var/list/sz = F[2][geo["set"]]
	var/px = sz[sz.len]
	if(CrTextW(t, F[1], px) <= room * geo["ss"])
		return t
	return CrEllipsis(t, room, F[1], px)

/datum/gameui_state/proc/CrRef(px)
	var/ss = geo["ss"]
	return (ss == 1) ? px : max(1, round(px * ss + 0.5))
