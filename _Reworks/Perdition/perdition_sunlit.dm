#define PERDITION_SUNLIT_PLANE -50
#define PERDITION_SUNLIT_SHADE_PLANE -51
#define PERDITION_SUNLIT_ART_PLANE -49
#define PERDITION_SUNLIT_LEVEL_PLANE -61
#define PERDITION_SUNLIT_WATER_PLANE -65
#define PERDITION_SUNLIT_YIELD_PLANE -69
#define PERDITION_SUNLIT_LAYER 2

globalTracker
	var/tmp
		PERDITION_SUNLIT_GAIN = 0.5
		PERDITION_SUNLIT_WARMTH = 0.5
		PERDITION_SUNLIT_BASE_FLOOR = 0.22
		PERDITION_SUNLIT_BASE_FULL = 0.32
		PERDITION_SUNLIT_GLIDE = 20
		PERDITION_SUNLIT_CEILING = 0.92
		PERDITION_SUNLIT_GROW = 3
		PERDITION_SUNLIT_SHRINK = 3
		PERDITION_SUNLIT_ART_SHARE = 0.6
		PERDITION_SUNLIT_LEVEL_SHARE = 0.8
		PERDITION_SUNLIT_MEMBER_FRAC = 0.6
		PERDITION_SUNLIT_MATERIAL_SPREAD = 0.094
		PERDITION_SUNLIT_WATER_SHARE = 0.3
		PERDITION_SUNLIT_WATER_MARGIN = 0.06
		PERDITION_SUNLIT_WATER_PURE = 0.06
		PERDITION_SUNLIT_WATER_EDGE = 200
		PERDITION_SUNLIT_DRY_RED = 0.7
		PERDITION_SUNLIT_CRISP = 4
		PERDITION_SUNLIT_RECHECK = 2
		PERDITION_SUNLIT_LAMP_YIELD = 40
		PERDITION_SUNLIT_CORE_FLOOR = 0.05
		PERDITION_SUNLIT_DUSK_MARGIN = 1
		list/PERDITION_SUNLIT_CHANNELS = list(1)

client/var/tmp
	obj/perdition_sunlit_shade_master/perdition_sunlit_shade_master
	obj/perdition_sunlit_art_master/perdition_sunlit_art_master
	obj/perdition_sunlit_level_master/perdition_sunlit_level_master
	obj/perdition_sunlit_water_master/perdition_sunlit_water_master
	perdition_sunlit_mask_key
	obj/perdition_sunlit_master/perdition_sunlit_master
	obj/perdition_sunlit_inner/perdition_sunlit_inner
	obj/perdition_sunlit_relay/perdition_sunlit_relay
	perdition_sunlit_key
	perdition_sunlit_base_key
	perdition_sunlit_amount = 0
	perdition_sunlit_glide_until = 0
	obj/perdition_sunlit_yield_master/perdition_sunlit_yield_master
	list/perdition_sunlit_yields

/obj/perdition_sunlit_shade_master
	plane = PERDITION_SUNLIT_SHADE_PLANE
	appearance_flags = PLANE_MASTER | PIXEL_SCALE
	screen_loc = "LEFT,BOTTOM"
	mouse_opacity = 0
	layer = BACKGROUND_LAYER
	render_target = "*perditionnosun"

/obj/perdition_sunlit_art_master
	plane = PERDITION_SUNLIT_ART_PLANE
	appearance_flags = PLANE_MASTER | PIXEL_SCALE
	screen_loc = "LEFT,BOTTOM"
	mouse_opacity = 0
	layer = BACKGROUND_LAYER
	render_target = "*perditionsunart"

/obj/perdition_sunlit_level_master
	plane = PERDITION_SUNLIT_LEVEL_PLANE
	appearance_flags = PLANE_MASTER | PIXEL_SCALE
	screen_loc = "LEFT,BOTTOM"
	mouse_opacity = 0
	layer = BACKGROUND_LAYER
	render_target = "*perditionsunlevel"

/obj/perdition_sunlit_water_master
	plane = PERDITION_SUNLIT_WATER_PLANE
	appearance_flags = PLANE_MASTER | PIXEL_SCALE
	screen_loc = "LEFT,BOTTOM"
	mouse_opacity = 0
	layer = BACKGROUND_LAYER
	render_target = "*perditionsunwater"

/obj/perdition_sunlit_yield_master
	plane = PERDITION_SUNLIT_YIELD_PLANE
	appearance_flags = PLANE_MASTER | PIXEL_SCALE
	screen_loc = "LEFT,BOTTOM"
	mouse_opacity = 0
	layer = BACKGROUND_LAYER
	render_target = "*perditionsunyield"

/obj/perdition_sunlit_yield
	plane = PERDITION_SUNLIT_YIELD_PLANE
	screen_loc = "SOUTHWEST"
	layer = 1
	mouse_opacity = 0

/obj/perdition_sunlit_copy
	plane = PERDITION_SUNLIT_ART_PLANE
	layer = 3
	mouse_opacity = 0
	density = 0
	Savable = 0
	gfx_transient_visual = 1
	appearance_flags = RESET_COLOR | RESET_ALPHA | RESET_TRANSFORM | KEEP_APART
	vis_flags = VIS_INHERIT_ICON | VIS_INHERIT_ICON_STATE | VIS_INHERIT_DIR

/obj/perdition_sunlit_copy/New()
	..(null)
	loc = null
	color = list(0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 0)

/obj/perdition_sunlit_copy/level
	plane = PERDITION_SUNLIT_LEVEL_PLANE

/obj/perdition_sunlit_copy/water
	plane = PERDITION_SUNLIT_WATER_PLANE
	var/tmp/ratio = -1
	var/tmp/list/mat
	var/tmp/list/shores = list()

/obj/perdition_sunlit_shore
	plane = PERDITION_SUNLIT_WATER_PLANE
	layer = 3
	mouse_opacity = 0
	density = 0
	Savable = 0
	gfx_transient_visual = 1
	appearance_flags = KEEP_TOGETHER | RESET_COLOR | RESET_ALPHA | RESET_TRANSFORM | KEEP_APART

/obj/perdition_sunlit_shore/New()
	..(null)
	loc = null

/obj/perdition_sunlit_copy/dry
	plane = PERDITION_SUNLIT_WATER_PLANE
	layer = 4

/datum/perdition_sunlit_material
	var/key
	var/list/top = list(0, 0, 0)
	var/list/first
	var/lum = 0
	var/engaged = 0
	var/dusk = 0
	var/list/mem
	var/arts = 0
	var/cut = -1
	var/dirty = 1
	var/obj/perdition_sunlit_copy/member
	var/obj/perdition_sunlit_copy/level/level

/datum/perdition_sunlit_material/New(k)
	key = k
	member = new
	level = new

/obj/perdition_sunlit_master
	plane = PERDITION_SUNLIT_PLANE
	appearance_flags = PLANE_MASTER | PIXEL_SCALE
	screen_loc = "LEFT,BOTTOM"
	mouse_opacity = 0
	layer = BACKGROUND_LAYER
	render_target = "*perditionsunlit"

/obj/perdition_sunlit_inner
	plane = PERDITION_SUNLIT_PLANE
	screen_loc = "SOUTHWEST"
	layer = 1
	mouse_opacity = 0
	render_source = "*fxbase"

/obj/perdition_sunlit_relay
	plane = PERDITION_OVERBRIGHT_GAIN_PLANE
	screen_loc = "SOUTHWEST"
	layer = PERDITION_SUNLIT_LAYER
	mouse_opacity = 0
	blend_mode = BLEND_ADD
	render_source = "*perditionsunlit"

/proc/PerditionSunlitBaseMatrix()
	var/lo = glob.PERDITION_SUNLIT_BASE_FLOOR
	var/s = 1 / max(0.01, glob.PERDITION_SUNLIT_BASE_FULL - lo)
	var/r = 0.2126 * s
	var/g = 0.7152 * s
	var/b = 0.0722 * s
	return list(r, r, r, 0, g, g, g, 0, b, b, b, 0, 0, 0, 0, 1, -lo * s, -lo * s, -lo * s, 0)

/proc/PerditionSunlitTintOf(col)
	var/list/u = PerditionColorUnit(col)
	var/w = clamp(glob.PERDITION_SUNLIT_WARMTH, 0, 1)
	var/list/t = list(1 - w * (1 - u[1]), 1 - w * (1 - u[2]), 1 - w * (1 - u[3]))
	var/y = max(0.05, 0.2126 * t[1] + 0.7152 * t[2] + 0.0722 * t[3])
	return list(t[1] / y, t[2] / y, t[3] / y)

/proc/PerditionSunlitTint(datum/perdition_sun/S)
	var/col = S ? S.sun_color : "#ffffff"
	var/tkey = "[col]|[glob.PERDITION_SUNLIT_WARMTH]"
	if(tkey == perdition_sunlit_tint_key && perdition_sunlit_tint)
		return perdition_sunlit_tint
	perdition_sunlit_tint_key = tkey
	perdition_sunlit_tint = PerditionSunlitTintOf(col)
	return perdition_sunlit_tint

/proc/PerditionSunlitScaleMatrix(k, list/t)
	return list(k * t[1], 0, 0, 0, 0, k * t[2], 0, 0, 0, 0, k * t[3], 0, 0, 0, 0, 1, 0, 0, 0, 0)

/proc/PerditionSunlitShaded(area/A)
	return A && (A.dn_indoor || A.dark_cave || !A.sees_sky)

/proc/PerditionSunlitRoof()
	if(!perdition_sunlit_roof)
		var/image/I = image(EnvWhiteIcon())
		I.plane = PERDITION_SUNLIT_SHADE_PLANE
		I.layer = 1
		I.appearance_flags = RESET_COLOR | RESET_ALPHA | RESET_TRANSFORM | KEEP_APART
		perdition_sunlit_roof = I
	return perdition_sunlit_roof

/proc/PerditionSunlitMarkAreas()
	var/image/R = PerditionSunlitRoof()
	for(var/area/A in perdition_sunlit_marked)
		if(!PerditionSunlitShaded(A))
			A.overlays -= R
			perdition_sunlit_marked -= A
	for(var/area/A in _dn_sky_areas | _dn_indoor_areas | _dn_cave_areas)
		if(!(A in perdition_sunlit_marked) && PerditionSunlitShaded(A))
			A.overlays += R
			perdition_sunlit_marked += A

/proc/PerditionSunlitTop(list/counts, total, share)
	var/want = total * (1 - share)
	var/seen = 0
	for(var/i = counts.len, i >= 1, i--)
		seen += counts[i]
		if(seen >= want)
			return (i - 0.5) / counts.len
	return 0

/proc/PerditionSunlitBins(n)
	var/list/h = new /list(n)
	for(var/i = 1 to n)
		h[i] = 0
	return h

/proc/PerditionSunlitMaterial(atom/T)
	var/key = "[T.icon]|[T.icon_state]"
	if(key in perdition_sunlit_arts)
		return perdition_sunlit_arts[key]
	var/datum/perdition_sunlit_material/K = PerditionSunlitArtRead(T)
	perdition_sunlit_arts[key] = K
	return K

/proc/PerditionSunlitMaterialKey(atom/T)
	var/st = "[T.icon_state]"
	var/cut = findlasttext(st, "_")
	return "[T.icon]|[cut > 1 ? copytext(st, 1, cut) : st]"

/proc/PerditionSunlitArtRead(atom/T)
	if(!T.icon)
		return null
	var/list/px = list()
	try
		var/icon/I = icon(T.icon, T.icon_state, SOUTH, 1)
		for(var/py = 1, py <= I.Height(), py += 2)
			for(var/qx = 1, qx <= I.Width(), qx += 2)
				var/c = I.GetPixel(qx, py)
				if(!c)
					continue
				var/list/p = rgb2num(c)
				if(p.len >= 4 && p[4] < 128)
					continue
				px[++px.len] = p
	catch
		return null
	if(px.len < 8)
		return null
	var/lshare = clamp(glob.PERDITION_SUNLIT_LEVEL_SHARE, 0.5, 0.999)
	var/bshare = clamp(glob.PERDITION_SUNLIT_ART_SHARE, 0.5, 0.999)
	var/list/hl = PerditionSunlitBins(256)
	var/list/ar = PerditionSunlitBins(256)
	var/list/ag = PerditionSunlitBins(256)
	var/list/ab = PerditionSunlitBins(256)
	for(var/list/p in px)
		hl[1 + min(255, round(0.2126 * p[1] + 0.7152 * p[2] + 0.0722 * p[3]))]++
		ar[1 + min(255, round(p[1]))]++
		ag[1 + min(255, round(p[2]))]++
		ab[1 + min(255, round(p[3]))]++
	var/lum = PerditionSunlitTop(hl, px.len, lshare)
	var/edge = clamp(glob.PERDITION_SUNLIT_MEMBER_FRAC, 0, 1) * lum
	var/list/hr = PerditionSunlitBins(256)
	var/list/hg = PerditionSunlitBins(256)
	var/list/hb = PerditionSunlitBins(256)
	var/n = 0
	for(var/list/p in px)
		if((0.2126 * p[1] + 0.7152 * p[2] + 0.0722 * p[3]) / 255 < edge)
			continue
		hr[1 + min(255, round(p[1]))]++
		hg[1 + min(255, round(p[2]))]++
		hb[1 + min(255, round(p[3]))]++
		n++
	var/list/mt = n >= 8 ? list(PerditionSunlitTop(hr, n, bshare), PerditionSunlitTop(hg, n, bshare), PerditionSunlitTop(hb, n, bshare)) : null
	var/engaged = mt && PerditionSunlitEngages(mt)
	var/list/top = list(PerditionSunlitTop(ar, px.len, lshare), PerditionSunlitTop(ag, px.len, lshare), PerditionSunlitTop(ab, px.len, lshare))
	var/datum/perdition_sunlit_material/K = PerditionSunlitMaterialFor(PerditionSunlitMaterialKey(T), top)
	K.arts++
	if(mt)
		if(!K.mem)
			K.mem = mt.Copy()
		else
			for(var/i = 1 to 3)
				K.mem[i] = max(K.mem[i], mt[i])
	var/changed = 0
	for(var/i = 1 to 3)
		if(top[i] > K.top[i])
			K.top[i] = top[i]
			changed = 1
	if(lum > K.lum)
		K.lum = lum
		K.member.color = PerditionSunlitMemberMatrix(clamp(glob.PERDITION_SUNLIT_MEMBER_FRAC, 0, 1) * lum)
	if(engaged && !K.engaged)
		K.engaged = 1
		changed = 1
		perdition_sunlit_chunks = list()
	if(changed)
		K.dirty = max(K.dirty, 1)
	return K

/proc/PerditionSunlitMaterialFor(stem, list/top)
	var/list/same = perdition_sunlit_stems[stem]
	if(!same)
		same = list()
		perdition_sunlit_stems[stem] = same
	var/spread = max(0, glob.PERDITION_SUNLIT_MATERIAL_SPREAD)
	for(var/datum/perdition_sunlit_material/M in same)
		if(abs(M.first[1] - top[1]) <= spread && abs(M.first[2] - top[2]) <= spread && abs(M.first[3] - top[3]) <= spread)
			return M
	var/datum/perdition_sunlit_material/K = new("[stem]|[same.len + 1]")
	K.first = top.Copy()
	same += K
	perdition_sunlit_materials[K.key] = K
	return K

/proc/PerditionSunlitMemberMatrix(edge)
	var/lo = 0.85 * edge
	var/s = 1 / max(0.002, edge - lo)
	return list(0, 0, 0, 0.2126 * s, 0, 0, 0, 0.7152 * s, 0, 0, 0, 0.0722 * s, 0, 0, 0, 0, 1, 1, 1, -lo * s)

/proc/PerditionSunlitLevelMatrix(cut)
	return list(0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, clamp(cut, 0, 1), 1, 1, 1, 0)

/proc/PerditionSunlitSunK(datum/perdition_sun/S)
	if(!S || S.is_moon)
		return 0
	var/full = max(0.001, glob.PERDITION_SUN_STRENGTH)
	return max(0, glob.PERDITION_SUNLIT_GAIN) * clamp(S.strength / full, 0, 1) * (1 - DnDarknessFrac())

/proc/PerditionSunlitGrades()
	var/list/out = list()
	var/list/seen = list()
	for(var/client/C)
		var/list/M = null
		if(C.client_plane_master && C.client_plane_master.filters)
			var/F = C.client_plane_master.filters["hd2dgrade"]
			if(F)
				M = F:color
		if(!islist(M) || M.len < 20)
			M = list(1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0)
		var/key = ""
		for(var/i = 1 to 20)
			key += "[round(M[i], 0.02)],"
		if(seen[key])
			continue
		seen[key] = 1
		out[++out.len] = M
	if(!out.len)
		out[++out.len] = list(1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0)
	perdition_sunlit_grade_key = jointext(seen, "|")
	return out

/proc/PerditionSunlitShoulder(list/sky, list/t, k, list/M, c)
	var/a1 = sky[1] * M[c]
	var/a2 = sky[2] * M[4 + c]
	var/a3 = sky[3] * M[8 + c]
	var/sa = a1 + a2 + a3
	var/sb = a1 * t[1] + a2 * t[2] + a3 * t[3]
	if(k <= 0 || sa <= 0.001 || sb <= 0)
		return null
	var/q = k * sb / sa
	var/room = glob.PERDITION_SUNLIT_CEILING - M[16 + c]
	return list(a1, a2, a3, room / (1 + q), room)

/proc/PerditionSunlitCut(list/P, list/sky, list/t, k, list/G)
	var/best = 0
	for(var/list/M in G)
		for(var/c in glob.PERDITION_SUNLIT_CHANNELS)
			var/list/S = PerditionSunlitShoulder(sky, t, k, M, c)
			if(!S)
				continue
			var/u = P[1] * S[1] + P[2] * S[2] + P[3] * S[3]
			if(u <= S[4])
				continue
			var/q = S[5] / S[4] - 1
			if(q <= 0.001)
				continue
			best = max(best, 1 - (S[5] / u - 1) / q)
	return clamp(best, 0, 1)

/proc/PerditionSunlitRefPhase(hk)
	return hk == "noon" ? 0.23 : 0.4

/proc/PerditionSunlitLive(datum/perdition_sunlit_material/K)
	return K && (K.engaged || K.dusk)

/proc/PerditionSunlitDusk(datum/perdition_sun/S, list/su, list/t, k, list/G)
	var/datum/perdition_sun/GS = PerditionSunAt(PerditionSunlitRefPhase("golden"))
	var/low = S && !S.is_moon && GS && S.elevation < GS.elevation - max(0, glob.PERDITION_SUNLIT_DUSK_MARGIN)
	var/changed = 0
	for(var/key in perdition_sunlit_materials)
		var/datum/perdition_sunlit_material/K = perdition_sunlit_materials[key]
		var/want = 0
		if(low && !K.engaged && K.mem)
			for(var/list/M in G)
				for(var/c in glob.PERDITION_SUNLIT_CHANNELS)
					var/list/SH = PerditionSunlitShoulder(su, t, k, M, c)
					if(SH && K.mem[1] * SH[1] + K.mem[2] * SH[2] + K.mem[3] * SH[3] >= SH[4])
						want = 1
		if(want == K.dusk)
			continue
		K.dusk = want
		K.dirty = max(K.dirty, 1)
		if(!want)
			K.cut = -1
		changed = 1
	if(changed)
		perdition_sunlit_chunks = list()

/proc/PerditionSunlitChunkKey(z, cx, cy)
	return "[z]:[cx]:[cy]"

/proc/PerditionSunlitAnchorChunk(client/C)
	var/atom/anchor = GfxViewAnchor(C)
	var/turf/E = anchor ? get_turf(anchor) : null
	if(!E)
		return null
	return list(E.z, floor((E.x - 1) / HD2D_CHUNK), floor((E.y - 1) / HD2D_CHUNK))

/proc/PerditionSunlitRefs()
	if(perdition_sunlit_refs)
		return perdition_sunlit_refs
	var/list/out = list()
	var/list/SC = glob.PERDITION_GRADE_SCENES
	var/list/HO = glob.PERDITION_GRADE_HOURS
	for(var/hk in list("noon", "golden"))
		var/phase = PerditionSunlitRefPhase(hk)
		var/datum/perdition_sun/S = PerditionSunAt(phase)
		var/list/sky = PerditionColorUnit(PerditionSkyPhaseColor(phase))
		var/list/t = PerditionSunlitTintOf(S.sun_color)
		var/list/H = HO[hk]
		for(var/sk in list("open", "town", "forest", "water"))
			var/list/E = SC[sk]
			var/list/P = list("contrast" = E["contrast"] * H["contrast"], "pivot" = E["pivot"] * H["pivot"], "sat" = E["sat"] * H["sat"], "hi_warm" = E["hi_warm"] + H["hi_warm"], "sh_warm" = E["sh_warm"] + H["sh_warm"])
			out[++out.len] = list(sky, t, PerditionGradeMatrixOf(P))
	perdition_sunlit_refs = out
	return out

/proc/PerditionSunlitEngages(list/a)
	var/key = "[a[1]],[a[2]],[a[3]]"
	var/v = perdition_sunlit_engage[key]
	if(!isnull(v))
		return v
	v = 0
	var/k = max(0, glob.PERDITION_SUNLIT_GAIN)
	for(var/list/R in PerditionSunlitRefs())
		for(var/c in glob.PERDITION_SUNLIT_CHANNELS)
			var/list/S = PerditionSunlitShoulder(R[1], R[2], k, R[3], c)
			if(S && a[1] * S[1] + a[2] * S[2] + a[3] * S[3] >= S[4])
				v |= c
	perdition_sunlit_engage[key] = v
	return v

/proc/PerditionSunlitWet(turf/T)
	return T && (T.Deluged || istype(T, /turf/Waters) || istype(T, /turf/Special/Ichor_Water) || istype(T, /turf/Special/Midgar_Ichor))

/proc/PerditionSunlitWaterRatio(atom/T)
	var/list/h = PerditionSunlitBins(256)
	var/n = 0
	try
		var/icon/I = icon(T.icon, T.icon_state, SOUTH, 1)
		for(var/py = 1, py <= I.Height(), py += 2)
			for(var/qx = 1, qx <= I.Width(), qx += 2)
				var/c = I.GetPixel(qx, py)
				if(!c)
					continue
				var/list/q = rgb2num(c)
				if((q.len >= 4 && q[4] < 128) || q[2] < 25)
					continue
				h[1 + min(255, round(q[3] / q[2] * 128))]++
				n++
	catch
		return -1
	if(n < 8)
		return -1
	var/lo = PerditionSunlitTop(h, n, 0.1) * 2
	var/hi = PerditionSunlitTop(h, n, 0.9) * 2
	if(hi - lo > max(0, glob.PERDITION_SUNLIT_WATER_PURE))
		return -1
	return lo

/proc/PerditionSunlitWaterFor(turf/T)
	var/stem = PerditionSunlitMaterialKey(T)
	var/obj/perdition_sunlit_copy/water/W = perdition_sunlit_water_stems[stem]
	if(!W)
		W = new
		perdition_sunlit_water_stems[stem] = W
	var/key = "[T.icon]|[T.icon_state]"
	if(!(key in perdition_sunlit_water_arts))
		perdition_sunlit_water_arts[key] = 1
		var/r = PerditionSunlitWaterRatio(T)
		if(r > W.ratio)
			W.ratio = r
			W.mat = PerditionSunlitWaterMatrix(r - max(0, glob.PERDITION_SUNLIT_WATER_MARGIN))
			W.color = W.mat
			for(var/obj/perdition_sunlit_shore/S in W.shores)
				S.filters = filter(type = "color", color = W.mat)
	return W

/proc/PerditionSunlitShore(turf/T)
	return T && T.m48_mech == "shore" && T.m48_shore_art

/proc/PerditionSunlitShoreFor(turf/T)
	var/obj/perdition_sunlit_copy/water/W = PerditionSunlitWaterFor(T)
	var/image/A = T.m48_shore_art
	var/key = "[T.icon]|[T.icon_state]|[A.icon]|[A.icon_state]|[A.dir]"
	var/obj/perdition_sunlit_shore/S = perdition_sunlit_shores[key]
	if(!S)
		S = new
		S.icon = T.icon
		S.icon_state = T.icon_state
		S.overlays += A
		S.filters = filter(type = "color", color = W.mat ? W.mat : list(0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 0))
		W.shores += S
		perdition_sunlit_shores[key] = S
	return S

/proc/PerditionSunlitChunkSig(z, cx, cy)
	var/x0 = cx * HD2D_CHUNK + 1
	var/y0 = cy * HD2D_CHUNK + 1
	var/turf/A = locate(x0, y0, z)
	var/turf/B = locate(min(world.maxx, x0 + HD2D_CHUNK - 1), min(world.maxy, y0 + HD2D_CHUNK - 1), z)
	if(!A || !B)
		return ""
	var/list/parts = list()
	for(var/turf/T in block(A, B))
		parts += "[T.type][T.icon_state][T.Deluged]"
		for(var/obj/Map48Flat/F in T)
			parts += "[F.icon_state]"
	return md5(jointext(parts, ","))

/proc/PerditionSunlitWaterMatrix(tau)
	var/e = max(1, glob.PERDITION_SUNLIT_WATER_EDGE)
	return list(0, 0, 0, 0, -e * tau, -e * tau, -e * tau, 0, e, e, e, 0, 0, 0, 0, 1, 0.5, 0.5, 0.5, 0)

/proc/PerditionSunlitDryCopy()
	if(!perdition_sunlit_dry)
		perdition_sunlit_dry = new
		var/e = max(1, glob.PERDITION_SUNLIT_WATER_EDGE) / 2
		var/rho = max(0, glob.PERDITION_SUNLIT_DRY_RED)
		perdition_sunlit_dry.color = list(0, 0, 0, e, 0, 0, 0, -e * rho, 0, 0, 0, 0, 0, 0, 0, 10, 0, 0, 0, -9.5)
	return perdition_sunlit_dry

/proc/PerditionSunlitWaterMasterMatrix()
	var/c = 1 - clamp(glob.PERDITION_SUNLIT_WATER_SHARE, 0, 1)
	return list(0, 0, 0, c, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 0)

/proc/PerditionSunlitSame(list/a, list/b)
	if(!a || !b || a.len != b.len)
		return 0
	for(var/O in a)
		if(!(O in b))
			return 0
	return 1

/proc/PerditionSunlitCopiesSet(atom/A, list/objs, on)
	if(!objs)
		return
	var/list/V
	if(isturf(A))
		var/turf/T = A
		V = T.vis_contents
	else if(ismovable(A))
		var/atom/movable/M = A
		V = M.vis_contents
	if(!V)
		return
	if(on)
		V += objs
	else
		V -= objs

/proc/PerditionSunlitChunk(z, cx, cy)
	var/key = PerditionSunlitChunkKey(z, cx, cy)
	if(perdition_sunlit_chunks[key])
		return
	perdition_sunlit_chunks[key] = 1
	perdition_sunlit_chunk_sig[key] = PerditionSunlitChunkSig(z, cx, cy)
	var/list/had = perdition_sunlit_chunk_atoms[key]
	var/list/now = list()
	var/x0 = cx * HD2D_CHUNK + 1
	var/y0 = cy * HD2D_CHUNK + 1
	var/turf/A = locate(x0, y0, z)
	var/turf/B = locate(min(world.maxx, x0 + HD2D_CHUNK - 1), min(world.maxy, y0 + HD2D_CHUNK - 1), z)
	if(A && B)
		for(var/turf/T in block(A, B))
			if(T.m48_class == MAP48_WALL || PerditionSunlitShaded(T.loc))
				continue
			var/wet = PerditionSunlitWet(T)
			var/shore = !wet && PerditionSunlitShore(T)
			var/list/objs = list()
			var/datum/perdition_sunlit_material/K = PerditionSunlitMaterial(T)
			if(PerditionSunlitLive(K))
				objs += K.member
				objs += K.level
			if(wet)
				objs += PerditionSunlitWaterFor(T)
			else if(shore)
				objs += PerditionSunlitShoreFor(T)
			if(objs.len)
				now[T] = objs
			for(var/obj/Map48Flat/F in T)
				var/list/fo = list()
				var/datum/perdition_sunlit_material/FK = PerditionSunlitMaterial(F)
				if(PerditionSunlitLive(FK))
					fo += FK.member
					fo += FK.level
				if((wet || shore) && F.surface_profile == "ground_flat")
					fo += PerditionSunlitDryCopy()
				if(fo.len)
					now[F] = fo
			if(wet)
				for(var/obj/O in T)
					if(!istype(O, /obj/Map48Flat) && BuildFixtureObj(O) && BuildFixtureKindOf(O) == "bridge")
						now[O] = list(PerditionSunlitDryCopy())
	if(had)
		for(var/atom/O in had)
			if(!PerditionSunlitSame(had[O], now[O]))
				PerditionSunlitCopiesSet(O, had[O], 0)
	for(var/atom/O in now)
		if(!had || !PerditionSunlitSame(had[O], now[O]))
			PerditionSunlitCopiesSet(O, now[O], 1)
	if(now.len)
		perdition_sunlit_chunk_atoms[key] = now
	else
		perdition_sunlit_chunk_atoms -= key

/proc/PerditionSunlitTilesClear()
	for(var/key in perdition_sunlit_chunk_atoms)
		var/list/had = perdition_sunlit_chunk_atoms[key]
		for(var/atom/O in had)
			PerditionSunlitCopiesSet(O, had[O], 0)
	perdition_sunlit_chunk_atoms = list()
	perdition_sunlit_chunks = list()
	perdition_sunlit_chunk_sig = list()
	perdition_sunlit_tile_state = null

/proc/PerditionSunlitTilesTick()
	var/mkey = "[glob.PERDITION_SUNLIT_GAIN]|[glob.PERDITION_SUNLIT_WARMTH]|[glob.PERDITION_SUNLIT_CEILING]|[glob.PERDITION_SUNLIT_ART_SHARE]|[glob.PERDITION_SUNLIT_LEVEL_SHARE]|[glob.PERDITION_SUNLIT_MEMBER_FRAC]|[glob.PERDITION_SUNLIT_MATERIAL_SPREAD]|[glob.PERDITION_SUNLIT_WATER_MARGIN]|[glob.PERDITION_SUNLIT_WATER_PURE]|[glob.PERDITION_SUNLIT_WATER_EDGE]|[glob.PERDITION_SUNLIT_DRY_RED]|[jointext(glob.PERDITION_SUNLIT_CHANNELS, ",")]"
	if(mkey != perdition_sunlit_mark_key)
		PerditionSunlitTilesClear()
		perdition_sunlit_mark_key = mkey
		perdition_sunlit_refs = null
		perdition_sunlit_engage = list()
		perdition_sunlit_arts = list()
		perdition_sunlit_materials = list()
		perdition_sunlit_stems = list()
		perdition_sunlit_water_stems = list()
		perdition_sunlit_water_arts = list()
		perdition_sunlit_shores = list()
		perdition_sunlit_dry = null
	var/datum/perdition_sun/S = PerditionSunState()
	var/list/t = PerditionSunlitTint(S)
	var/sky = DnColorNow()
	var/k = PerditionSunlitSunK(S)
	var/list/G = PerditionSunlitGrades()
	var/state = "[sky]|[perdition_sunlit_tint_key]|[round(k, 0.01)]|[perdition_sunlit_grade_key]"
	var/list/su = PerditionColorUnit(sky)
	if(state != perdition_sunlit_tile_state)
		var/again = perdition_sunlit_tile_state ? 2 : 1
		perdition_sunlit_tile_state = state
		for(var/key in perdition_sunlit_materials)
			var/datum/perdition_sunlit_material/K = perdition_sunlit_materials[key]
			K.dirty = max(K.dirty, again)
		PerditionSunlitDusk(S, su, t, k, G)
	var/list/near = list()
	for(var/client/C)
		if(!PerditionSunlitWanted(C))
			continue
		var/list/at = PerditionSunlitAnchorChunk(C)
		if(!at)
			continue
		for(var/dy = -1 to 1)
			for(var/dx = -1 to 1)
				if(at[2] + dx >= 0 && at[3] + dy >= 0)
					PerditionSunlitChunk(at[1], at[2] + dx, at[3] + dy)
					near[PerditionSunlitChunkKey(at[1], at[2] + dx, at[3] + dy)] = list(at[1], at[2] + dx, at[3] + dy)
		if(world.tick_usage > 60)
			sleep(world.tick_lag)
	if(near.len)
		for(var/i = 1 to min(near.len, max(1, glob.PERDITION_SUNLIT_RECHECK)))
			perdition_sunlit_recheck_turn = perdition_sunlit_recheck_turn % near.len + 1
			var/ck = near[perdition_sunlit_recheck_turn]
			var/list/c = near[ck]
			if(perdition_sunlit_chunks[ck] && perdition_sunlit_chunk_sig[ck] != PerditionSunlitChunkSig(c[1], c[2], c[3]))
				perdition_sunlit_chunks -= ck
				PerditionSunlitChunk(c[1], c[2], c[3])
	var/glide = max(0, glob.PERDITION_SUNLIT_GLIDE)
	for(var/key in perdition_sunlit_materials)
		var/datum/perdition_sunlit_material/K = perdition_sunlit_materials[key]
		if(!K.dirty || !PerditionSunlitLive(K))
			continue
		var/slide = K.dirty == 2 && K.cut >= 0 ? glide : 0
		K.dirty = 0
		var/c = PerditionSunlitCut(K.top, su, t, k, G)
		if(K.cut >= 0 && abs(c - K.cut) < 0.002)
			continue
		K.cut = c
		if(slide > 0)
			animate(K.level, color = PerditionSunlitLevelMatrix(c), time = slide)
		else
			animate(K.level)
			K.level.color = PerditionSunlitLevelMatrix(c)

/proc/PerditionSunlitAmount(client/C, datum/perdition_sun/S)
	if(!C)
		return 0
	return PerditionSunlitSunK(S) * (1 - clamp(C.perdition_overcast, 0, 1))

/proc/PerditionSunlitWanted(client/C)
	return C && glob.MULTIPLY_REVEAL && C.perdition_overbright_applied

/proc/PerditionSunlitDrop(client/C)
	for(var/v in list("perdition_sunlit_relay", "perdition_sunlit_inner", "perdition_sunlit_master"))
		var/obj/O = C.vars[v]
		if(O)
			C.screen -= O
			C.vars[v] = null
	C.perdition_sunlit_key = null
	C.perdition_sunlit_base_key = null
	C.perdition_sunlit_amount = 0
	C.perdition_sunlit_glide_until = 0
	if(C.perdition_sunlit_yields)
		C.screen -= C.perdition_sunlit_yields
		C.perdition_sunlit_yields = null
	if(C.perdition_sunlit_yield_master)
		C.screen -= C.perdition_sunlit_yield_master
		C.perdition_sunlit_yield_master = null

/proc/PerditionSunlitLumaAlpha(s, off = 0)
	return list(0, 0, 0, 0.2126 * s, 0, 0, 0, 0.7152 * s, 0, 0, 0, 0.0722 * s, 0, 0, 0, 0, 1, 1, 1, -off * s)

/proc/PerditionSunlitAlphaOnly(k = 1)
	return list(0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, k, 1, 1, 1, 0)

/proc/PerditionSunlitAmbientLuma(client/C)
	var/atom/anchor = GfxViewAnchor(C)
	var/list/amb = LightAmbientRGB(anchor ? get_turf(anchor) : null)
	return (0.2126 * amb[1] + 0.7152 * amb[2] + 0.0722 * amb[3]) / 255

/proc/PerditionSunlitYieldKey(client/C)
	return "[round(DnDarknessFrac(), 0.01)]|[round(PerditionSunlitAmbientLuma(C), 0.005)]|[glob.PERDITION_SUNLIT_LAMP_YIELD]|[glob.PERDITION_SUNLIT_CORE_FLOOR]"

/proc/PerditionSunlitClientKey(client/C, k)
	return "[round(k, 0.005)]|[perdition_sunlit_tint_key]|[PerditionSunlitYieldKey(C)]"

/proc/PerditionSunlitYieldApply(client/C)
	if(!C.perdition_sunlit_yield_master)
		C.perdition_sunlit_yield_master = new
	if(!(C.perdition_sunlit_yield_master in C.screen))
		C.screen += C.perdition_sunlit_yield_master
	var/list/srcs = list("*fxbase", "*perditionoverbright", "*fogfield", "*fogveil", "*perditionshafts")
	if(length(C.perdition_sunlit_yields) != srcs.len)
		if(C.perdition_sunlit_yields)
			C.screen -= C.perdition_sunlit_yields
		C.perdition_sunlit_yields = list()
		for(var/s in srcs)
			var/obj/perdition_sunlit_yield/Y = new
			Y.render_source = s
			C.perdition_sunlit_yields += Y
	for(var/obj/O in C.perdition_sunlit_yields)
		if(!(O in C.screen))
			C.screen += O
	var/lift = 1 / max(0.01, glob.PERDITION_SUNLIT_CORE_FLOOR, C.perdition_sunlit_amount)
	var/list/colors = list(PerditionSunlitLumaAlpha(max(0, glob.PERDITION_SUNLIT_LAMP_YIELD) * DnDarknessFrac(), PerditionSunlitAmbientLuma(C)), PerditionSunlitLumaAlpha(lift), PerditionSunlitAlphaOnly(), PerditionSunlitAlphaOnly(), PerditionSunlitAlphaOnly(lift))
	for(var/i = 1 to colors.len)
		var/obj/O = C.perdition_sunlit_yields[i]
		O.color = colors[i]
	var/obj/perdition_sunlit_relay/R = C.perdition_sunlit_relay
	if(R && !length(R.filters))
		R.filters = filter(type = "alpha", render_source = "*perditionsunyield", flags = MASK_INVERSE)

/proc/PerditionSunlitClientSettled(client/C)
	if(!C)
		return 1
	if(!PerditionSunlitWanted(C))
		return !C.perdition_sunlit_master
	var/list/at = PerditionSunlitAnchorChunk(C)
	if(!at)
		return 1
	for(var/dy = -1 to 1)
		for(var/dx = -1 to 1)
			if(at[2] + dx >= 0 && at[3] + dy >= 0 && !perdition_sunlit_chunks[PerditionSunlitChunkKey(at[1], at[2] + dx, at[3] + dy)])
				return 0
	var/datum/perdition_sun/S = PerditionSunState()
	PerditionSunlitTint(S)
	var/k = PerditionSunlitAmount(C, S)
	if(k < 0.005)
		return !C.perdition_sunlit_master
	if(world.time < C.perdition_sunlit_glide_until)
		return 0
	return C.perdition_sunlit_key == PerditionSunlitClientKey(C, k)

/proc/PerditionSunlitEnsure(client/C)
	var/fresh = 0
	for(var/v in list("perdition_sunlit_master", "perdition_sunlit_inner", "perdition_sunlit_relay"))
		if(!C.vars[v])
			var/p = text2path("/obj/[v]")
			C.vars[v] = new p
			fresh = 1
		if(!(C.vars[v] in C.screen))
			C.screen += C.vars[v]
	return fresh

/proc/PerditionSunlitShadeMaster(client/C, on)
	if(on)
		if(!C.perdition_sunlit_shade_master)
			C.perdition_sunlit_shade_master = new
		if(!(C.perdition_sunlit_shade_master in C.screen))
			C.screen += C.perdition_sunlit_shade_master
		if(!C.perdition_sunlit_art_master)
			C.perdition_sunlit_art_master = new
			C.perdition_sunlit_mask_key = null
		if(!(C.perdition_sunlit_art_master in C.screen))
			C.screen += C.perdition_sunlit_art_master
		if(!C.perdition_sunlit_level_master)
			C.perdition_sunlit_level_master = new
		if(!(C.perdition_sunlit_level_master in C.screen))
			C.screen += C.perdition_sunlit_level_master
		if(!C.perdition_sunlit_water_master)
			C.perdition_sunlit_water_master = new
		if(!(C.perdition_sunlit_water_master in C.screen))
			C.screen += C.perdition_sunlit_water_master
		var/list/wm = PerditionSunlitWaterMasterMatrix()
		if(C.perdition_sunlit_water_master.color ~! wm)
			C.perdition_sunlit_water_master.color = wm
		var/mkey = "[max(0, glob.PERDITION_SUNLIT_GROW)]|[max(0, glob.PERDITION_SUNLIT_SHRINK)]|[max(1, glob.PERDITION_SUNLIT_CRISP)]"
		if(mkey != C.perdition_sunlit_mask_key)
			C.perdition_sunlit_mask_key = mkey
			var/grow = max(0, glob.PERDITION_SUNLIT_GROW)
			var/list/fl = list()
			var/shrink = clamp(glob.PERDITION_SUNLIT_SHRINK, 0, grow)
			if(grow > 0)
				fl += filter(type = "drop_shadow", x = 0, y = 0, size = 0, offset = grow, color = "#ffffff")
			if(shrink > 0)
				var/list/flip = list(1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, -1, 0, 0, 0, 1)
				fl += filter(type = "color", color = flip)
				fl += filter(type = "drop_shadow", x = 0, y = 0, size = 0, offset = shrink, color = "#ffffff")
				fl += filter(type = "color", color = flip)
			var/crisp = max(1, glob.PERDITION_SUNLIT_CRISP)
			fl += filter(type = "color", color = list(1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, crisp, 0, 0, 0, 0.5 - 0.6 * crisp))
			fl += filter(type = "alpha", render_source = "*perditionsunlevel")
			C.perdition_sunlit_art_master.filters = fl
	else
		if(C.perdition_sunlit_shade_master)
			C.screen -= C.perdition_sunlit_shade_master
			C.perdition_sunlit_shade_master = null
		if(C.perdition_sunlit_art_master)
			C.screen -= C.perdition_sunlit_art_master
			C.perdition_sunlit_art_master = null
		if(C.perdition_sunlit_level_master)
			C.screen -= C.perdition_sunlit_level_master
			C.perdition_sunlit_level_master = null
		if(C.perdition_sunlit_water_master)
			C.screen -= C.perdition_sunlit_water_master
			C.perdition_sunlit_water_master = null

/proc/PerditionSunlitPrimeClient(client/C)
	if(!C)
		return
	if(PerditionSunlitWanted(C))
		var/list/at = PerditionSunlitAnchorChunk(C)
		if(at)
			for(var/dy = -1 to 1)
				for(var/dx = -1 to 1)
					if(at[2] + dx >= 0 && at[3] + dy >= 0)
						PerditionSunlitChunk(at[1], at[2] + dx, at[3] + dy)
	PerditionSunlitClient(C, TRUE)

/proc/PerditionSunlitClient(client/C, instant = FALSE)
	if(!C)
		return
	var/wanted = PerditionSunlitWanted(C)
	PerditionSunlitShadeMaster(C, wanted)
	var/datum/perdition_sun/S = PerditionSunState()
	var/k = wanted ? PerditionSunlitAmount(C, S) : 0
	if(k < 0.005)
		if(C.perdition_sunlit_master)
			PerditionSunlitDrop(C)
		return
	var/list/t = PerditionSunlitTint(S)
	var/fresh = PerditionSunlitEnsure(C)
	var/bkey = "[glob.PERDITION_SUNLIT_BASE_FLOOR]|[glob.PERDITION_SUNLIT_BASE_FULL]"
	var/key = PerditionSunlitClientKey(C, k)
	var/obj/perdition_sunlit_inner/I = C.perdition_sunlit_inner
	if(fresh || bkey != C.perdition_sunlit_base_key || length(I.filters) != 7)
		C.perdition_sunlit_base_key = bkey
		C.perdition_sunlit_key = key
		C.perdition_sunlit_amount = k
		C.perdition_sunlit_glide_until = 0
		I.filters = list(filter(type = "color", color = PerditionSunlitBaseMatrix()), filter(type = "color", color = PerditionSunlitScaleMatrix(k, t)), filter(type = "alpha", render_source = "*perditionshadow", flags = MASK_INVERSE), PerditionStandingFilter(), filter(type = "alpha", render_source = "*perditionnosun", flags = MASK_INVERSE), filter(type = "alpha", render_source = "*perditionsunart", flags = MASK_INVERSE), filter(type = "alpha", render_source = "*perditionsunwater", flags = MASK_INVERSE))
		PerditionSunlitYieldApply(C)
		return
	if(key == C.perdition_sunlit_key && !(instant && world.time < C.perdition_sunlit_glide_until))
		return
	C.perdition_sunlit_key = key
	C.perdition_sunlit_amount = k
	var/glide = instant ? 0 : max(0, glob.PERDITION_SUNLIT_GLIDE)
	animate(I.filters[2], color = PerditionSunlitScaleMatrix(k, t), time = glide)
	C.perdition_sunlit_glide_until = world.time + glide
	PerditionSunlitYieldApply(C)

var/perdition_sunlit_tint_key
var/list/perdition_sunlit_tint
var/image/perdition_sunlit_roof
var/list/perdition_sunlit_marked = list()
var/list/perdition_sunlit_arts = list()
var/list/perdition_sunlit_materials = list()
var/list/perdition_sunlit_stems = list()
var/list/perdition_sunlit_water_stems = list()
var/list/perdition_sunlit_water_arts = list()
var/obj/perdition_sunlit_copy/dry/perdition_sunlit_dry
var/list/perdition_sunlit_chunks = list()
var/list/perdition_sunlit_chunk_sig
var/perdition_sunlit_recheck_turn = 0
var/list/perdition_sunlit_shores
var/list/perdition_sunlit_chunk_atoms = list()
var/perdition_sunlit_tile_state
var/perdition_sunlit_grade_key
var/perdition_sunlit_mark_key
var/list/perdition_sunlit_refs
var/list/perdition_sunlit_engage = list()
var/perdition_sunlit_ticks = 0
var/perdition_sunlit_boot = PerditionSunlitBoot()

/proc/PerditionSunlitBoot()
	perdition_sunlit_chunk_sig = list()
	perdition_sunlit_shores = list()
	spawn(130)
		_PerditionSunlitLoop()
	return 1

/proc/_PerditionSunlitLoop()
	set waitfor = 0
	set background = 1
	while(1)
		perdition_sunlit_ticks++
		if(perdition_sunlit_ticks % 10 == 1)
			PerditionSunlitMarkAreas()
		PerditionSunlitTilesTick()
		for(var/client/C)
			PerditionSunlitClient(C)
		sleep(10)

/mob/Admin2/verb/Perdition_Sunlit_Info()
	set category = "Perdition Lighting Engine"
	set name = "Perdition Sunlit Info"
	var/datum/perdition_sun/S = PerditionSunState()
	var/client/C = client
	var/list/t = PerditionSunlitTint(S)
	var/turf/T = get_turf(src)
	var/n = 0
	for(var/key in perdition_sunlit_chunk_atoms)
		var/list/L = perdition_sunlit_chunk_atoms[key]
		n += L.len
	var/m = 0
	for(var/key in perdition_sunlit_materials)
		var/datum/perdition_sunlit_material/K = perdition_sunlit_materials[key]
		if(K.engaged)
			m++
	src << "Perdition Sunlit Gain: here [T && PerditionSunlitShaded(T.loc) ? "no sun (indoor, cave or roofed area)" : "open sky"], areas without sun [perdition_sunlit_marked.len], bright materials [m] on [n] tiles and decals, gain plane [C ? C.perdition_overbright_applied : "-"], sun strength [round(S.strength, 0.01)][S.is_moon ? " (moon)" : ""], overcast [C ? round(C.perdition_overcast, 0.01) : "-"], lift now [C ? round(C.perdition_sunlit_amount, 0.01) : "-"] of [glob.PERDITION_SUNLIT_GAIN], tint [round(t[1], 0.01)] [round(t[2], 0.01)] [round(t[3], 0.01)] from [S.sun_color]."
