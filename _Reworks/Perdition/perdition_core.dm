var/global/perdition_boot = PerditionBoot()

proc/PerditionBoot()
	spawn(10)
		PerditionAtlasLoad()
		world.log << "BOOT Perdition Lighting Engine ready: [perdition_atlas_text.len] atlas sheets"
	return 1

/mob/Admin2/verb/Perdition_Inspector()
	set category = "Perdition Lighting Engine"
	set name = "Perdition Inspector"
	var/atom/A = PromptVerbAtom(usr, args, "Perdition Inspector", 6, "obj|turf|mob")
	if(!A)
		return
	PerditionInspect(src, A)

/mob/Admin2/verb/Perdition_Inspector_Overlay()
	set category = "Perdition Lighting Engine"
	set name = "Perdition Inspector Overlay"
	if(!client)
		return
	var/n = PerditionInspectOverlay(client, PERDITION_INSPECT_SECONDS)
	src << "Perdition Inspector overlay: [n] casters drawn for [PERDITION_INSPECT_SECONDS] seconds. Magenta = sprite silhouette, grey = sprite with a shadow painted in its art (casts no engine shadow), yellow = emitter (never casts), red = terrain lip, cyan = top surface edge, blue = face, green = lower ground at a cliff foot."

proc/PerditionInspect(mob/U, atom/A)
	if(!U || !A)
		return
	var/datum/perdition_caster/C = PerditionCasterOf(A)
	var/turf/T = get_turf(A)
	U << "<b>Perdition Inspector: [A.name]</b> ([A.type]) at [T ? "[T.x],[T.y],[T.z]" : "nowhere"]"
	U << "caster: [C.kind][C.emitter ? ", emitter" : ""][C.painted_shadow ? ", shadow painted in its art (casts no engine shadow)" : ""][C.shape && C.shape.no_cast ? ", casts no engine shadow (tree growing out of a cliff)" : ""] | profile [C.profile][PerditionIsEmitter(A) ? " | never occludes" : ""]"
	U << "height [C.height] px | baseline [C.baseline] px | footprint [C.foot_x1] to [C.foot_x2] px | drops [PerditionSidesText(C.drop_sides)]"
	var/datum/perdition_shape/S = C.shape
	if(S)
		U << "shape [S.width]x[S.height], [S.stand_in ? "measured at runtime" : "baked atlas row"]; silhouette box [S.bx1],[S.by1] to [S.bx2],[S.by2]; emissive [S.emissive ? "yes" : "no"][S.emitter_only ? " (all light)" : ""]; mask [C.mask_icon ? "[C.mask_state] ([C.mask_icon == A.icon ? "own art" : "baked"])" : "none"][S.glow_state ? "; night glow only on its light pixels ([S.glow_state])" : ""]"
	if(C.kind == PERDITION_CASTER_TERRAIN)
		var/nl = 0
		if(C.lips_of)
			for(var/list/LP in C.lips_of)
				nl += LP.len
		U << "terrain, role [C.role][C.stairs ? ", steps of [C.step_height] px" : ""][C.high_side ? ", high side [PerditionSidesText(C.high_side)]" : ""]: [C.outlines ? C.outlines.len : 0] top surface\s, [nl] lip edge\s, [C.face_outlines ? C.face_outlines.len : 0] face region\s"
	if(!T)
		return
	var/n = 0
	for(var/datum/lightsource/L in LightsNearTurf(T, 24))
		var/turf/s = LightSrcTurf(L)
		if(!s || s.z != T.z)
			continue
		var/d = sqrt((s.x - T.x) ** 2 + (s.y - T.y) ** 2)
		if(d > L.radius + 0.5)
			continue
		var/atom/H = PerditionLightHost(L)
		var/reach = !L.visible_turfs || (T in L.visible_turfs)
		U << "light: [H ? H.name : "placed light"] at [s.x],[s.y], [round(d, 0.1)] tiles of [L.radius], [L.lcolor], [reach ? "reaches this tile" : "blocked"][H == A ? ", hosted here" : ""]"
		n++
	for(var/datum/fx_light/F in _fx_lights)
		var/turf/s = FxLightTurf(F)
		if(!s || s.z != T.z)
			continue
		var/d = sqrt((s.x - T.x) ** 2 + (s.y - T.y) ** 2)
		if(d > F.radius + 0.5)
			continue
		var/atom/H = PerditionLightHost(F)
		U << "fx light: [H ? H.name : "pulse"] at [s.x],[s.y], [round(d, 0.1)] tiles of [F.radius][H == A ? ", hosted here (never shadows its host)" : ""]"
		n++
	if(!n)
		U << "lights: none reach this tile"

proc/PerditionOverlayColor(r, g, b, a)
	return list(0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, a, r, g, b, 0)

proc/PerditionOverlayImage(turf/T, ic, st, px, py, list/col, d = SOUTH)
	var/image/I = image(ic, T, st)
	I.dir = d
	I.plane = WORLD_OVERLAY_PLANE
	I.layer = PERDITION_OVERLAY_LAYER
	I.pixel_x = px
	I.pixel_y = py
	I.color = col
	I.appearance_flags = RESET_COLOR | RESET_ALPHA | RESET_TRANSFORM | KEEP_APART
	I.mouse_opacity = 0
	return I

proc/PerditionOverlayLine(turf/T, x1, y1, x2, y2, col, w = 2)
	var/dx = x2 - x1
	var/dy = y2 - y1
	var/len = sqrt(dx * dx + dy * dy)
	if(len < 0.5)
		return null
	var/sz = world.icon_size
	var/image/I = image(EnvWhiteIcon(), T)
	I.plane = WORLD_OVERLAY_PLANE
	I.layer = PERDITION_OVERLAY_LAYER + 0.1
	I.color = col
	I.appearance_flags = RESET_COLOR | RESET_ALPHA | RESET_TRANSFORM | KEEP_APART
	I.mouse_opacity = 0
	var/matrix/M = matrix()
	M.Scale(len / sz, w / sz)
	M.Turn(-arctan(dx, dy))
	I.transform = M
	I.pixel_x = round((x1 + x2) / 2 - sz / 2)
	I.pixel_y = round((y1 + y2) / 2 - sz / 2)
	return I

proc/PerditionOverlayPoly(turf/T, list/P, list/hot, col, hotcol, list/out)
	if(!P || P.len < 6)
		return
	var/n = P.len / 2
	for(var/i = 0, i < n, i++)
		var/j = (i + 1) % n
		var/c = (hot && (i in hot)) ? hotcol : col
		var/image/I = PerditionOverlayLine(T, P[i * 2 + 1], P[i * 2 + 2], P[j * 2 + 1], P[j * 2 + 2], c, (c == hotcol) ? 3 : 1)
		if(I)
			out += I

proc/PerditionInspectOverlay(client/C, seconds)
	if(!C || !C.mob)
		return 0
	var/list/imgs = list()
	var/n = 0
	var/list/sil = PerditionOverlayColor(1, 0, 1, 0.55)
	var/list/emit = PerditionOverlayColor(1, 0.85, 0, 0.6)
	var/list/painted = PerditionOverlayColor(0.6, 0.6, 0.6, 0.55)
	for(var/atom/A in view(C.mob))
		if(isarea(A))
			continue
		var/datum/perdition_caster/K = PerditionCasterOf(A)
		if(!K || K.kind == PERDITION_CASTER_NONE)
			continue
		var/turf/T = get_turf(A)
		if(!T)
			continue
		n++
		switch(K.kind)
			if(PERDITION_CASTER_SPRITE)
				if(K.mask_icon)
					imgs += PerditionOverlayImage(T, K.mask_icon, K.mask_state, K.mask_x, K.mask_y, (K.painted_shadow || !K.casts_shadow) ? painted : sil, K.mask_dir)
				if(K.foot_x2 >= K.foot_x1)
					var/image/B = PerditionOverlayLine(T, K.foot_x1, K.baseline, K.foot_x2 + 1, K.baseline, "#ff40ff", 2)
					if(B)
						imgs += B
			if(PERDITION_CASTER_EMITTER)
				var/atom/movable/M = A
				var/sx = istype(M) ? M.step_x : 0
				var/sy = istype(M) ? M.step_y : 0
				imgs += PerditionOverlayImage(T, A.icon, A.icon_state, A.pixel_x + sx, A.pixel_y + sy, emit, A.dir)
			if(PERDITION_CASTER_TERRAIN)
				if(K.face_outlines)
					for(var/list/FP in K.face_outlines)
						PerditionOverlayPoly(T, FP, null, "#4060ff", "#4060ff", imgs)
				if(K.ground_outlines)
					for(var/list/GP in K.ground_outlines)
						PerditionOverlayPoly(T, GP, null, "#40c040", "#40c040", imgs)
				if(K.outlines)
					for(var/i = 1 to K.outlines.len)
						PerditionOverlayPoly(T, K.outlines[i], K.lips_of[i], "#40ffff", "#ff3030", imgs)
	C.images += imgs
	spawn(seconds * 10)
		if(C)
			C.images -= imgs
	return n
