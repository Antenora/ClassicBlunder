#define PERDITION_FACE_RUN_MAX 22

atom/var/tmp/datum/perdition_caster/perdition_caster

var/global/list/perdition_atlas_text
var/global/list/perdition_atlas_masks
var/global/list/perdition_atlas_rows = list()
var/global/list/perdition_shapes = list()
var/global/perdition_shapes_baked = 0
var/global/perdition_shapes_measured = 0

/datum/perdition_shape
	var
		icon
		icon_state = ""
		width = 0
		height = 0
		bx1 = -1
		by1 = -1
		bx2 = -1
		by2 = -1
		baseline = 0
		foot_x1 = 0
		foot_x2 = 0
		cast_height = 0
		emissive = 0
		emitter_only = 0
		terrain = 0
		top = 0
		face = 0
		stairs = 0
		painted_shadow = 0
		no_cast = 0
		art_drops = 0
		list/outline
		list/lips
		list/outlines
		list/lips_of
		list/face_outline
		list/face_outlines
		list/ground_outlines
		role = "none"
		high_side = 0
		mask_icon
		mask_state
		glow_icon
		glow_state
		glow_filter_icon
		stand_in = 0

/datum/perdition_shape/proc/Silhouette()
	return bx1 >= 0 && !emitter_only

/datum/perdition_shape/proc/FullSquare()
	if(!outline || outline.len != 8)
		return 0
	return outline[1] == 0 && outline[2] == 0 && outline[3] == width && outline[4] == 0 && outline[5] == width && outline[6] == height && outline[7] == 0 && outline[8] == height

/datum/perdition_caster
	var
		kind = PERDITION_CASTER_NONE
		datum/perdition_shape/shape
		profile = ""
		emitter = 0
		height = 0
		baseline = 0
		foot_x1 = 0
		foot_x2 = 0
		drop_sides = 0
		mask_icon
		mask_state
		mask_x = 0
		mask_y = 0
		mask_dir = SOUTH
		list/outline
		list/lips
		list/outlines
		list/lips_of
		list/face_outline
		list/face_outlines
		list/ground_outlines
		role = "none"
		high_side = 0
		painted_shadow = 0
		casts_shadow = 0
		stairs = 0
		step_height = 0
		k_icon
		k_state
		k_dir
		k_px
		k_py
		k_side
		k_light

proc/PerditionAtlasLoad()
	if(perdition_atlas_text)
		return
	perdition_atlas_text = PerditionAtlasSource()
	perdition_atlas_masks = PerditionAtlasMaskSource()

proc/PerditionAtlasRowsFor(ic)
	PerditionAtlasLoad()
	var/list/R = perdition_atlas_rows[ic]
	if(R)
		return R
	R = list()
	perdition_atlas_rows[ic] = R
	var/t = perdition_atlas_text[ic]
	if(!t)
		return R
	for(var/row in splittext(t, ";"))
		var/p = findtext(row, "|")
		if(p > 1)
			R[copytext(row, 1, p)] = row
	return R

proc/PerditionParseNums(t)
	if(!length(t))
		return null
	var/list/out = list()
	for(var/part in splittext(t, " "))
		if(!length(part))
			continue
		for(var/n in splittext(part, ","))
			out += text2num(n)
	return out.len ? out : null

proc/PerditionShapeFromAtlas(ic, st)
	var/list/R = PerditionAtlasRowsFor(ic)
	if(!R.len)
		return null
	var/row = R[st]
	if(!row)
		var/u = findlasttext(st, "_")
		if(u)
			row = R["[copytext(st, 1, u + 1)]*"]
	if(!row)
		return null
	var/list/f = splittext(row, "|")
	if(f.len < 17)
		return null
	var/flags = text2num(f[2])
	var/datum/perdition_shape/S = new
	S.icon = ic
	S.icon_state = st
	S.width = text2num(f[3])
	S.height = text2num(f[4])
	S.bx1 = text2num(f[5])
	S.by1 = text2num(f[6])
	S.bx2 = text2num(f[7])
	S.by2 = text2num(f[8])
	S.baseline = text2num(f[9])
	S.foot_x1 = text2num(f[10])
	S.foot_x2 = text2num(f[11])
	S.cast_height = text2num(f[12])
	S.art_drops = text2num(f[13])
	if(length(f[14]))
		S.outlines = list()
		S.lips_of = list()
		var/list/LS = splittext(f[15], "/")
		var/list/OS = splittext(f[14], "/")
		for(var/i = 1 to OS.len)
			var/list/poly = PerditionParseNums(OS[i])
			if(!poly)
				continue
			S.outlines[++S.outlines.len] = poly
			var/list/lp = (i <= LS.len) ? PerditionParseNums(LS[i]) : null
			S.lips_of[++S.lips_of.len] = lp || list()
		if(S.outlines.len)
			S.outline = S.outlines[1]
			S.lips = S.lips_of[1]
	if(length(f[16]))
		S.face_outlines = list()
		for(var/fp in splittext(f[16], "/"))
			var/list/poly = PerditionParseNums(fp)
			if(poly)
				S.face_outlines[++S.face_outlines.len] = poly
		if(S.face_outlines.len)
			S.face_outline = S.face_outlines[1]
	S.emissive = (flags & PERDITION_ATLAS_EMISSIVE) ? 1 : 0
	S.emitter_only = (flags & PERDITION_ATLAS_EMITTER_ONLY) ? 1 : 0
	S.terrain = (flags & PERDITION_ATLAS_TERRAIN) ? 1 : 0
	S.face = (flags & PERDITION_ATLAS_FACE) ? 1 : 0
	S.top = (flags & PERDITION_ATLAS_TOP) ? 1 : 0
	S.stairs = (flags & PERDITION_ATLAS_STAIRS) ? 1 : 0
	S.painted_shadow = (flags & PERDITION_ATLAS_PAINTED) ? 1 : 0
	S.no_cast = (flags & PERDITION_ATLAS_NO_CAST) ? 1 : 0
	if(f.len >= 19)
		S.high_side = text2num(f[19]) || 0
	if(f.len >= 18 && length(f[18]))
		S.ground_outlines = list()
		for(var/gp in splittext(f[18], "/"))
			var/list/gpoly = PerditionParseNums(gp)
			if(gpoly)
				S.ground_outlines[++S.ground_outlines.len] = gpoly
	if(S.terrain)
		if(S.stairs)
			S.role = "stairs"
		else if(S.top)
			S.role = "top"
		else if(S.ground_outlines && S.ground_outlines.len)
			S.role = "foot"
		else if(S.face)
			S.role = "face"
	if(S.Silhouette())
		if((flags & PERDITION_ATLAS_MASK) && perdition_atlas_masks[ic])
			S.mask_icon = perdition_atlas_masks[ic]
			S.mask_state = st
		else if(!S.emissive)
			S.mask_icon = ic
			S.mask_state = st
	if((flags & PERDITION_ATLAS_GLOW_MASK) && perdition_atlas_masks[ic])
		S.glow_icon = perdition_atlas_masks[ic]
		S.glow_state = "[st][PERDITION_GLOW_SUFFIX]"
	perdition_shapes_baked++
	return S

proc/PerditionPixelSolid(icon/I, x, y)
	var/c = I.GetPixel(x, y)
	if(!c)
		return 0
	if(length(c) < 9)
		return 1
	var/a = text2num(copytext(c, 8, 10), 16)
	if(a < 200 && copytext(c, 2, 8) == "000000")
		return 0
	return a >= 96

proc/PerditionShapeMeasure(ic, st, measure_dir = SOUTH)
	var/datum/perdition_shape/S = new
	S.icon = ic
	S.icon_state = st
	S.stand_in = 1
	perdition_shapes_measured++
	var/icon/I = icon(ic, st, measure_dir, 1)
	if(!I)
		return S
	var/w = I.Width()
	var/h = I.Height()
	S.width = w
	S.height = h
	var/stride = 1
	if(w * h > 16384)
		stride = ceil(sqrt(w * h / 16384))
	var/x1 = 1e9
	var/y1 = 1e9
	var/x2 = -1
	var/y2 = -1
	for(var/y = 1, y <= h, y += stride)
		for(var/x = 1, x <= w, x += stride)
			if(!PerditionPixelSolid(I, x, y))
				continue
			if(x < x1) x1 = x
			if(x > x2) x2 = x
			if(y < y1) y1 = y
			if(y > y2) y2 = y
	if(x2 < 0)
		return S
	S.bx1 = x1 - 1
	S.by1 = y1 - 1
	S.bx2 = min(w, x2 + stride - 1) - 1
	S.by2 = min(h, y2 + stride - 1) - 1
	S.baseline = S.by1
	var/band = clamp(round((S.by2 - S.by1 + 1) * 0.08), 2, 6)
	var/fx1 = 1e9
	var/fx2 = -1
	for(var/y = y1, y <= min(h, y1 + band - 1), y += stride)
		for(var/x = 1, x <= w, x += stride)
			if(!PerditionPixelSolid(I, x, y))
				continue
			if(x < fx1) fx1 = x
			if(x > fx2) fx2 = x
	S.foot_x1 = (fx2 < 0) ? S.bx1 : fx1 - 1
	S.foot_x2 = (fx2 < 0) ? S.bx2 : min(w, fx2 + stride - 1) - 1
	S.cast_height = S.by2 - S.baseline + 1
	S.mask_icon = ic
	S.mask_state = st
	return S

proc/PerditionShapeOf(ic, st, measure_dir = SOUTH)
	if(!ic)
		return null
	st = isnull(st) ? "" : "[st]"
	if(istype(ic, /icon))
		return PerditionShapeMeasure(ic, st, measure_dir)
	var/list/byIcon = perdition_shapes[ic]
	if(!byIcon)
		byIcon = list()
		perdition_shapes[ic] = byIcon
	var/datum/perdition_shape/S = byIcon[st]
	if(S)
		return S
	S = PerditionShapeFromAtlas(ic, st)
	if(!S)
		S = PerditionShapeMeasure(ic, st, measure_dir)
	byIcon[st] = S
	return S

proc/PerditionAtlasShape(ic, st)
	if(!ic || istype(ic, /icon))
		return null
	st = isnull(st) ? "" : "[st]"
	var/list/byIcon = perdition_shapes[ic]
	var/datum/perdition_shape/S = byIcon ? byIcon[st] : null
	if(S)
		return S.stand_in ? null : S
	S = PerditionShapeFromAtlas(ic, st)
	if(!S)
		return null
	if(!byIcon)
		byIcon = list()
		perdition_shapes[ic] = byIcon
	byIcon[st] = S
	return S

proc/PerditionRevealShown(obj/O)
	var/datum/perdition_shape/S = PerditionAtlasShape(O.icon, O.icon_state)
	return !S || S.emissive

proc/PerditionRevealFilter(obj/O)
	var/datum/perdition_shape/S = PerditionAtlasShape(O.icon, O.icon_state)
	if(!S || !S.glow_state)
		return null
	if(!S.glow_filter_icon)
		S.glow_filter_icon = icon(S.glow_icon, S.glow_state, SOUTH, 1)
	return filter(type = "alpha", icon = S.glow_filter_icon)

proc/PerditionShapeForget()
	perdition_shapes = list()
	perdition_atlas_rows = list()
	perdition_atlas_text = null
	perdition_atlas_masks = null
	perdition_shapes_baked = 0
	perdition_shapes_measured = 0

proc/PerditionHostsLight(atom/A)
	if(!A)
		return 0
	if(A._sp_light)
		return 1
	if(ismob(A))
		var/mob/M = A
		return (M.charge_fxlight || M.charge_glow) ? 1 : 0
	if(istype(A, /obj))
		var/obj/O = A
		return O.attached_light ? 1 : 0
	return 0

proc/PerditionLightHost(datum/D)
	if(istype(D, /datum/lightsource))
		var/datum/lightsource/L = D
		return L.src_obj
	if(istype(D, /datum/fx_light))
		var/datum/fx_light/F = D
		return F.src_atom
	return null

proc/PerditionEmissiveAppearance(a)
	if(!a)
		return 0
	var/image/I = a
	if(I.blend_mode == BLEND_ADD)
		return 1
	return I.plane == LIGHTING_PLANE || I.plane == BASE_LIGHTING_PLANE

proc/PerditionIsEmitter(atom/A)
	var/datum/perdition_caster/C = PerditionCasterOf(A)
	if(!C)
		return 0
	if(C.kind == PERDITION_CASTER_EMITTER)
		return 1
	return C.emitter && !(C.shape && C.shape.Silhouette() && !C.shape.stand_in)

proc/PerditionCasterInvalidate(atom/A)
	if(A && A.perdition_caster)
		var/datum/perdition_caster/C = A.perdition_caster
		C.k_icon = null
		C.k_state = null

proc/PerditionSideOf(atom/A)
	if(isturf(A))
		var/turf/T = A
		return T.m48_side
	if(istype(A, /obj))
		var/obj/O = A
		return O.m48_side
	return 0

proc/PerditionNoneProfile(pr)
	switch(pr)
		if("floor", "sky_void", "flat_decal", "wall_decor", "wall_mounted", "cliff_cover", "tabletop", "ground_flat", "emissive_screen", "water", "drop_edge")
			return 1
	return 0

proc/PerditionStairsTurf(turf/T)
	if(!T)
		return 0
	if(T.m48_mech == "stairs")
		return 1
	if(!T.icon)
		return 0
	var/list/R = PerditionAtlasRowsFor(T.icon)
	if(!R.len || !R["[T.icon_state]"])
		return 0
	var/datum/perdition_shape/S = PerditionShapeOf(T.icon, T.icon_state)
	return S && S.stairs

proc/PerditionTerrainTurf(turf/T)
	if(!T)
		return 0
	if(T.m48_roof)
		return 1
	if(PerditionStairsTurf(T))
		return 1
	var/pr = SurfaceProfileOf(T)
	if(pr == "wall" || pr == "edge_tile")
		return 1
	return T.density && length(T.m48_id)

/datum/perdition_caster/proc/Fresh(atom/A)
	if(k_icon != A.icon || k_state != A.icon_state || k_dir != A.dir)
		return 0
	if(k_px != A.pixel_x || k_py != A.pixel_y || k_side != PerditionSideOf(A))
		return 0
	if(k_light != PerditionHostsLight(A))
		return 0
	return 1

/datum/perdition_caster/proc/Reset(atom/A)
	k_icon = A.icon
	k_state = A.icon_state
	k_dir = A.dir
	k_px = A.pixel_x
	k_py = A.pixel_y
	k_side = PerditionSideOf(A)
	k_light = PerditionHostsLight(A)
	kind = PERDITION_CASTER_NONE
	shape = null
	emitter = k_light
	height = 0
	baseline = 0
	foot_x1 = 0
	foot_x2 = 0
	drop_sides = 0
	mask_icon = null
	mask_state = null
	mask_x = 0
	mask_y = 0
	mask_dir = A.dir
	outline = null
	lips = null
	outlines = null
	lips_of = null
	face_outline = null
	face_outlines = null
	ground_outlines = null
	role = "none"
	high_side = 0
	painted_shadow = 0
	casts_shadow = 0
	stairs = 0
	step_height = 0
	profile = SurfaceProfileOf(A)

/datum/perdition_caster/proc/Build(atom/A)
	Reset(A)
	if(ismob(A))
		BuildSprite(A)
		return
	if(A.invisibility)
		return
	if(isturf(A))
		if(PerditionTerrainTurf(A))
			BuildTerrain(A)
		else if(emitter || profile == "emissive_hazard")
			kind = PERDITION_CASTER_EMITTER
		return
	if(istype(A, /obj))
		var/obj/O = A
		if(O.gfx_transient_visual || (O.perdition_piece_on && !istype(O, /obj/MapProp)))
			return
	if(profile == "emissive_hazard")
		kind = PERDITION_CASTER_EMITTER
		return
	if(PerditionNoneProfile(profile))
		if(emitter)
			kind = PERDITION_CASTER_EMITTER
		return
	BuildSprite(A)

/datum/perdition_caster/proc/BuildSprite(atom/A)
	shape = PerditionShapeOf(A.icon, A.icon_state, ismob(A) ? SOUTH : A.dir)
	if(!shape)
		return
	if(shape.emissive)
		emitter = 1
	if(shape.emitter_only || !shape.Silhouette())
		kind = emitter ? PERDITION_CASTER_EMITTER : PERDITION_CASTER_NONE
		return
	if(profile == "light_source" && shape.stand_in)
		emitter = 1
		kind = PERDITION_CASTER_EMITTER
		return
	if(shape.emissive && !shape.mask_icon)
		kind = PERDITION_CASTER_EMITTER
		return
	kind = PERDITION_CASTER_SPRITE
	painted_shadow = shape.painted_shadow
	casts_shadow = !painted_shadow && !shape.no_cast
	mask_icon = shape.mask_icon
	mask_state = shape.mask_state
	var/sx = 0
	var/sy = 0
	if(ismovable(A))
		var/atom/movable/M = A
		sx = M.step_x
		sy = M.step_y
	mask_x = A.pixel_x + sx
	mask_y = A.pixel_y + sy
	baseline = mask_y + shape.baseline
	foot_x1 = mask_x + shape.foot_x1
	foot_x2 = mask_x + shape.foot_x2
	height = shape.cast_height

/datum/perdition_caster/proc/BuildTerrain(turf/T)
	kind = PERDITION_CASTER_TERRAIN
	shape = PerditionShapeOf(T.icon, T.icon_state)
	mask_icon = T.icon
	mask_state = T.icon_state
	mask_x = T.pixel_x
	mask_y = T.pixel_y
	var/top = 1
	var/face = 0
	if(shape && !shape.stand_in && shape.terrain)
		top = shape.top
		face = shape.face
	else
		var/pr = SurfaceProfileOf(T)
		if(T.m48_roof || pr == "edge_tile" || T.m48_class == 1)
			top = 1
		else
			top = 0
			face = 1
	drop_sides = T.m48_side
	if(shape && shape.stairs)
		stairs = 1
		step_height = shape.cast_height
	else if(T.m48_mech == "stairs")
		stairs = 1
	if(top && !drop_sides && T.density && !(shape && shape.stairs))
		for(var/d in list(NORTH, SOUTH, EAST, WEST))
			var/turf/N = get_step(T, d)
			if(N && !PerditionTerrainTurf(N))
				drop_sides |= d
	if(stairs)
		height = step_height
	else if(top)
		height = TopHeight(T)
	else
		height = PerditionFaceRun(T) * world.icon_size
	baseline = mask_y
	foot_x1 = mask_x
	foot_x2 = mask_x + world.icon_size - 1
	var/sz = world.icon_size
	outlines = list()
	lips_of = list()
	if(shape && shape.outlines && !shape.FullSquare())
		for(var/i = 1 to shape.outlines.len)
			outlines[++outlines.len] = PerditionShift(shape.outlines[i], mask_x, mask_y)
			var/list/LP = (i <= shape.lips_of.len) ? shape.lips_of[i] : null
			lips_of[++lips_of.len] = LP ? LP.Copy() : list()
	else if(top)
		var/list/SL = list()
		if(drop_sides & SOUTH) SL += 0
		if(drop_sides & EAST) SL += 1
		if(drop_sides & NORTH) SL += 2
		if(drop_sides & WEST) SL += 3
		outlines[++outlines.len] = PerditionShift(list(0, 0, sz, 0, sz, sz, 0, sz), mask_x, mask_y)
		lips_of[++lips_of.len] = SL
	if(outlines.len)
		outline = outlines[1]
		lips = lips_of[1]
	face_outlines = list()
	if(shape && shape.face_outlines)
		for(var/list/FP in shape.face_outlines)
			face_outlines[++face_outlines.len] = PerditionShift(FP, mask_x, mask_y)
	else if(face && !(shape && !shape.stand_in))
		face_outlines[++face_outlines.len] = PerditionShift(list(0, 0, sz, 0, sz, sz, 0, sz), mask_x, mask_y)
	if(face_outlines.len)
		face_outline = face_outlines[1]
	ground_outlines = list()
	if(shape && shape.ground_outlines)
		for(var/list/GP in shape.ground_outlines)
			ground_outlines[++ground_outlines.len] = PerditionShift(GP, mask_x, mask_y)
	if(shape)
		high_side = shape.high_side
	if(stairs)
		role = "stairs"
	else if(top)
		role = "top"
	else if(ground_outlines.len)
		role = "foot"
	else
		role = "face"

/datum/perdition_caster/proc/TopHeight(turf/T)
	return PerditionFaceRun(get_step(T, SOUTH)) * world.icon_size

proc/PerditionFaceRun(turf/T)
	var/n = 0
	while(T && n < PERDITION_FACE_RUN_MAX)
		if(!PerditionTerrainTurf(T))
			break
		var/datum/perdition_shape/S = PerditionShapeOf(T.icon, T.icon_state)
		var/isface
		if(S && !S.stand_in && S.terrain)
			isface = S.face && !S.top
		else
			isface = !(T.m48_roof || SurfaceProfileOf(T) == "edge_tile" || T.m48_class == 1)
		if(!isface)
			break
		n++
		T = get_step(T, SOUTH)
	return n

proc/PerditionShift(list/P, dx, dy)
	if(!P)
		return null
	var/list/out = P.Copy()
	for(var/i = 1, i < out.len, i += 2)
		out[i] += dx
		out[i + 1] += dy
	return out

proc/PerditionCasterOf(atom/A)
	if(!A)
		return null
	var/datum/perdition_caster/C = A.perdition_caster
	if(C && C.Fresh(A))
		return C
	if(!C)
		C = new
		A.perdition_caster = C
	C.Build(A)
	return C

proc/PerditionSidesText(s)
	if(!s)
		return "none"
	var/list/out = list()
	if(s & NORTH) out += "north"
	if(s & SOUTH) out += "south"
	if(s & EAST) out += "east"
	if(s & WEST) out += "west"
	return jointext(out, ", ")
