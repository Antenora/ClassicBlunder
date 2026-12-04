//occluded lighting

//emissive reveal tiers
#define EMISSIVE_REVEAL 1 //sprite draws at full color through darkness
#define EMISSIVE_GLOW 2 //reveal + soft halo, scaled by the clock

turf/var/blocks_light = 0 //occluder flag for walls that aren't the 'Walls.dmi' tree

turf/MidgarTiles
	MidgarWall1/blocks_light = 1
	MidgarWall2/blocks_light = 1
	MidgarWall3/blocks_light = 1
	MidgarWall4/blocks_light = 1
	Midgarwall5/blocks_light = 1
	MidgarLightWall1/blocks_light = 1
	MidgarLightWall2/blocks_light = 1
	MidgarLightWall3/blocks_light = 1
turf/Special/Midgar_IchorWall/blocks_light = 1

globalTracker
	var/tmp
		LIGHTING = TRUE //master switch
		LIGHT_DEFAULT_RADIUS = 6
		LIGHT_DEFAULT_COLOR = "#ffcf9e" //warm torch
		LIGHT_MAX_ALPHA = 170 //additive strength at the source
		LIGHT_DAY_STRENGTH = 0.25 //present but deliberately subtle under full daylight
		LIGHT_BLUR = 10 //blur size on the lighting plane master - smooths the per-tile grid
		EMISSIVES = TRUE //tagged props (fire, glow decor) punch through darkness at full color
		LIGHT_PAINT_CEILING = 225
		LIGHT_PAINT_LIFT = 42
		LIGHT_ART_TARGET = 190
		GOD_RAYS = TRUE //visible beams: window lights with directional cookies + tagged canopy trees
		FLICKER_MIN = 95 //flame-glow alpha low (waver floor)
		FLICKER_MAX = 195 //flame-glow alpha high (waver ceiling)
		//occluded blast lights: big/slow blasts cast a wall-blocked light while flying, capped + throttled
		OCCLUDED_BLASTS = TRUE //feature switch (only meaningful when LIGHTING is on)
		OCCLUDED_BLAST_MAX = 4 //hard global cap on simultaneous occluded footprints
		OCCLUDED_BLAST_RADIUS = 4 //footprint radius in tiles (smaller = cheaper)
		OCCLUDED_BLAST_INTERVAL = 2 //min ticks between repaints of one footprint

var/list/_light_sources = list()
var/list/_light_buckets = list()
var/_lights_settled = 0 //boot sweep done; gates the attach/detach neighbor repaints (soft-clip)
var/_light_fov_builds = 0
var/_light_fov_cells = 0

#define LIGHT_BUCKET_SIZE 8

//a light source: either a fixed world point (lx/ly/lz) or tied to a prop (src_obj, follows it)
/datum/lightsource
	var/lx
	var/ly
	var/lz
	var/atom/movable/src_obj //if set, the light lives at this prop's turf (torch/campfire/lamp)
	var/radius = 6
	var/lcolor = "#ffcf9e"
	var/maxalpha = 170
	var/off_x = 0 //light origin in pixels from the prop's tile center (+y up)
	var/off_y = 0
	var/cookie //light_cookies.dmi state: the pool takes that shape instead of the plain radial
	var/cookie_dir = SOUTH //where a directional cookie's pool falls (window light spills this way)
	var/list/applied //turf -> the additive overlay image we put on it
	var/list/uni_objs //unified renderer: the light's composite + spill objects
	var/list/reflection_applied //reflective turf -> pooled-looking glint image on reflection plane
	var/list/visible_turfs //cached occlusion geometry; dusk/dawn repaints do not raycast again
	var/geometry_key
	var/bucket_key
	var/painted_dark = -1 //LightDarkFrac at last paint; the loop re-tints on material change
	var/turf/painted_at
	var/last_recompute = 0 //world.time of last wall-change recompute (burst dedup)
	var/flicker = 0 //flame prop: carry a wavering flame glow at the source
	var/obj/flamelight/flame //the flame glow obj

//daylight floor keeps lamps from switching off; smoothstep grows them into dusk
proc/LightRenderStrength(turf/T)
	var/dark = clamp(LightDarkFrac(T), 0, 1)
	var/eased = dark * dark * (3 - 2 * dark)
	var/floor = glob ? clamp(glob.LIGHT_DAY_STRENGTH, 0, 0.35) : 0.25
	return floor + (1 - floor) * eased

proc/LightAmbientRGB(turf/T)
	var/area/A = T ? T.loc : null
	if(!A) return list(255, 255, 255)
	if(A.dark_cave) return _FxRGB(glob ? glob.LIGHT_CAVE_COLOR : "#2b2b33")
	if(!A.icon) return list(255, 255, 255)
	if(A.plane != BASE_LIGHTING_PLANE && A.blend_mode != BLEND_MULTIPLY) return list(255, 255, 255)
	var/list/c = _FxRGB(A.color)
	return c ? c : list(255, 255, 255)

proc/LightPaintCeiling(list/amb)
	if(!amb) return 244
	var/mx = max(amb[1], max(amb[2], amb[3]))
	var/c = glob ? glob.LIGHT_PAINT_CEILING : 225
	var/lift = glob ? glob.LIGHT_PAINT_LIFT : 42
	return min(244, max(c, mx + lift))

proc/LightBudgetAlpha(turf/T, col, want, artlum = 0)
	if(want <= 0) return want
	var/list/amb = LightAmbientRGB(T)
	if(!amb) return want
	var/list/c = _FxRGB(col)
	if(!c) c = list(255, 255, 255)
	var/mx = max(amb[1], max(amb[2], amb[3]))
	var/ceiling = LightPaintCeiling(amb)
	if(artlum > 0)
		var/target = glob ? glob.LIGHT_ART_TARGET : 190
		ceiling = min(ceiling, max(target * 255 / artlum, mx))
	var/lim = want
	for(var/i = 1, i <= 3, i++)
		if(c[i] <= 0) continue
		lim = min(lim, (ceiling - amb[i]) * 255 / c[i])
	return max(0, round(min(want, lim)))

proc/LightStaticPaintAt(turf/T)
	if(!T || !glob || !glob.LIGHTING) return 0
	var/datum/perdition_local_lights/D = PerditionLightsDriver()
	return D.StaticPaintAt(T)

proc/LightArtTolerance(artlum)
	if(artlum <= 0) return 255
	var/target = glob ? glob.LIGHT_ART_TARGET : 190
	return min(255, target * 255 / artlum)

proc/LightLocalLevel(turf/T)
	var/list/amb = LightAmbientRGB(T)
	var/mx = amb ? max(amb[1], max(amb[2], amb[3])) : 255
	return mx + LightStaticPaintAt(T)

proc/LightGlowBudget(turf/T, col, want, artlum = 0)
	var/b = LightBudgetAlpha(T, col, want, artlum)
	if(b <= 0) return 0
	return max(0, round(b - LightStaticPaintAt(T)))

proc/LightSrcTurf(datum/lightsource/L)
	if(!L) return null
	if(L.src_obj) return isturf(L.src_obj.loc) ? L.src_obj.loc : null
	return locate(L.lx, L.ly, L.lz)

proc/LightBucketKey(turf/T)
	if(!T) return null
	return "[T.z]:[floor((T.x - 1) / LIGHT_BUCKET_SIZE)]:[floor((T.y - 1) / LIGHT_BUCKET_SIZE)]"

proc/LightBucketUnregister(datum/lightsource/L)
	if(!L || !L.bucket_key) return
	var/list/B = _light_buckets[L.bucket_key]
	if(B)
		B -= L
		if(!B.len) _light_buckets -= L.bucket_key
	L.bucket_key = null

proc/LightBucketRegister(datum/lightsource/L)
	if(!L) return
	var/key = LightBucketKey(LightSrcTurf(L))
	if(key == L.bucket_key) return
	LightBucketUnregister(L)
	if(!key) return
	var/list/B = _light_buckets[key]
	if(!B)
		B = list()
		_light_buckets[key] = B
	B |= L
	L.bucket_key = key

proc/LightsNearTurf(turf/T, radius = 24)
	var/list/out = list()
	if(!T) return out
	var/bx = floor((T.x - 1) / LIGHT_BUCKET_SIZE)
	var/by = floor((T.y - 1) / LIGHT_BUCKET_SIZE)
	var/br = ceil(max(1, radius) / LIGHT_BUCKET_SIZE) + 1
	for(var/ix = bx - br, ix <= bx + br, ix++)
		for(var/iy = by - br, iy <= by + br, iy++)
			var/list/B = _light_buckets["[T.z]:[ix]:[iy]"]
			if(B) out |= B
	return out

//occluder = engine opacity, blocks_light, or the turf's surface profile.
//never match on icon filename
proc/IsLightOccluder(turf/T)
	if(!T) return 1
	if(T.opacity) return 1
	if(T.blocks_light) return 1
	return SurfaceOcclusion(T) >= OCCLUDE_FULL

//clear line of light from A to B; sealed diagonal corners block the ray
proc/LightClearLine(turf/A, turf/B)
	var/datum/perdition_local_lights/D = PerditionLightsDriver()
	return D.ClearLine(A, B)

proc/LightInvalidateGeometry(datum/lightsource/L)
	if(!L) return
	L.visible_turfs = null
	L.geometry_key = null

proc/GfxPaintLightReflections(datum/lightsource/L, list/visible, turf/s, light_strength)
	if(!L || !visible || !s || light_strength < 0.06) return
	L.reflection_applied = list()
	var/cap = max(12, round(56 * GfxBudgetScale()))
	for(var/turf/T in visible)
		var/surface = GfxTurfReflectionStrength(T)
		if(surface <= 0.1) continue
		//rain-wet ground gets a sparse checker; real water stays continuous
		if(!GfxIsPermanentReflectiveSurface(T) && (T.x + T.y) % 2) continue
		var/ddx = T.x - s.x
		var/ddy = T.y - s.y
		var/d = sqrt(ddx*ddx + ddy*ddy)
		var/falloff = 1 - d / (L.radius + 0.5)
		if(falloff <= 0) continue
		var/a = round(L.maxalpha * falloff * falloff * light_strength * surface * 0.48)
		if(a < 3) continue
		var/image/I = image(_gfx_light_reflection_icon, T)
		I.plane = REFLECTION_PLANE
		I.layer = 1.2
		I.blend_mode = BLEND_ADD
		I.color = L.lcolor
		I.alpha = a
		I.pixel_x = 7 + clamp((s.x - T.x) * 2, -9, 9)
		I.pixel_y = 1 + clamp((s.y - T.y), -5, 5)
		I.appearance_flags = RESET_COLOR | RESET_ALPHA | KEEP_APART
		T.overlays += I
		L.reflection_applied[T] = I
		if(--cap <= 0) break

//corner-gradient lighting
var/icon/_corner_light_icon = BAKED_LIGHT_CORNER
proc/CornerLightIcon()
	return _corner_light_icon

//shadow volumes: two affine triangles per occluder, so edges stay straight at any angle
var/icon/_uni_tri_icon = BAKED_LIGHT_TRI //32px black right triangle, anti-aliased hypotenuse
var/icon/_uni_tri_dapple = BAKED_LIGHT_TRI_DAPPLE //same triangle, broken up - foliage shadows read as leaf-litter

proc/UniShadowTriIcon(dapple = 0)
	return dapple ? _uni_tri_dapple : _uni_tri_icon

//map the icon's unit triangle (P0 bottom-left, P1 bottom-right, P2 top-left; hypotenuse
//P1-P2 carries the soft edge) onto any 3 points, in px relative to the light obj's center
proc/_UniShadowTri(obj/O, p0x, p0y, p1x, p1y, p2x, p2y, strength = 1, dapple = 0)
	var/image/T = image(UniShadowTriIcon(dapple))
	T.blend_mode = BLEND_MULTIPLY
	T.layer = 2
	T.alpha = round(255 * clamp(strength, 0, 1)) //partial occluders keep some light
	T.appearance_flags = RESET_COLOR | RESET_ALPHA
	T.transform = matrix((p1x - p0x) / 32, (p2x - p0x) / 32, p0x + (p1x - p0x) / 2 + (p2x - p0x) / 2 + world.icon_size / 2 - 16,
	                     (p1y - p0y) / 32, (p2y - p0y) / 32, p0y + (p1y - p0y) / 2 + (p2y - p0y) / 2 + world.icon_size / 2 - 16)
	O.overlays += T

//cookies are baked facing SOUTH; matrix.Turn is clockwise, so S -> W -> N -> E
proc/_LightCookieAngle(d)
	switch(d)
		if(WEST) return 90
		if(NORTH) return 180
		if(EAST) return 270
	return 0

/obj/gfx_uni_light
	gfx_transient_visual = 1
	mouse_opacity = 0
	blend_mode = BLEND_ADD
	plane = BASE_LIGHTING_PLANE
	layer = 6.6
	appearance_flags = KEEP_TOGETHER | KEEP_APART
	pixel_x = 0
	pixel_y = 0

//compute + paint a light's occluded footprint
proc/LightCompute(datum/lightsource/L)
	var/datum/perdition_local_lights/D = PerditionLightsDriver()
	D.Compute(L)

proc/LightClear(datum/lightsource/L)
	if(L && L.uni_objs)
		for(var/obj/O in L.uni_objs)
			O.loc = null //refcount-free, never del
		L.uni_objs = null
	if(L && L.applied)
		for(var/turf/T in L.applied)
			if(T) T.overlays -= L.applied[T]
		L.applied = null
	if(L && L.reflection_applied)
		for(var/turf/T in L.reflection_applied)
			if(T) T.overlays -= L.reflection_applied[T]
		L.reflection_applied = null

//budgeted worker - repainting every light in one tick froze the server ~20s
var/_light_applyall_state = 0

proc/LightingApplyAll()
	Map48LightsRecheck()
	if(_light_applyall_state)
		_light_applyall_state = 2 //state jumped again mid-pass: restart with fresh values
		return
	_light_applyall_state = 1
	spawn(-1) _LightApplyAllWorker()

proc/_LightApplyAllWorker()
	set waitfor = 0
	set background = 1
	do
		_light_applyall_state = 1
		var/n = 0
		for(var/datum/lightsource/L in _light_sources.Copy())
			if(_light_applyall_state == 2) break
			if(!(L in _light_sources)) continue //removed while we slept
			if(world.tick_usage > 70) sleep(2)
			LightCompute(L)
			if(++n % 6 == 0) sleep(1)
	while(_light_applyall_state == 2)
	_light_applyall_state = 0

//re-tint lights as dusk/dawn moves; clock jumps call LightingApplyAll directly
var/_light_boot = _LightBoot()
proc/_LightBoot()
	spawn(95)
		_LightLoop()
	return 1

proc/_LightLoop()
	set waitfor = 0
	set background = 1
	while(1)
		if(glob && glob.LIGHTING)
			var/n = 0
			for(var/datum/lightsource/L in _light_sources.Copy()) //Copy: we sleep mid-pass now
				if(!(L in _light_sources)) continue
				var/turf/s = LightSrcTurf(L)
				if(!s)
					if(L.painted_at)
						var/turf/was = L.painted_at
						L.painted_at = null
						LightClear(L)
						KillFlame(L)
						if(_lights_settled) LightingRecomputeNear(was)
						if(++n % 8 == 0) sleep(1)
					continue
				if(s != L.painted_at || abs(LightDarkFrac(s) - L.painted_dark) > 0.02)
					LightCompute(L)
					if(++n % 8 == 0) sleep(1) //a clock jump stales EVERY light - never burst one tick
		sleep(10)

proc/LightingClearAll()
	for(var/datum/lightsource/L in _light_sources)
		LightClear(L)
		KillFlame(L) //lighting off: also stop + drop the flame glows

//place a light at a world point and paint it
proc/AddLightSource(turf/T, radius, lcolor, maxalpha)
	if(!T) return null
	var/datum/lightsource/L = new
	L.lx = T.x
	L.ly = T.y
	L.lz = T.z
	L.radius = clamp(radius || glob.LIGHT_DEFAULT_RADIUS, 1, 20) //cap: bound the range() scan + LOS length
	L.lcolor = lcolor || glob.LIGHT_DEFAULT_COLOR
	L.maxalpha = maxalpha || glob.LIGHT_MAX_ALPHA
	_light_sources += L
	LightBucketRegister(L)
	LightCompute(L)
	if(_lights_settled) LightingRecomputeNear(T) //neighbors re-attenuate
	return L

proc/RemoveLightSource(datum/lightsource/L)
	if(!L) return
	var/turf/st = LightSrcTurf(L)
	LightClear(L)
	KillFlame(L)
	if(L.src_obj) Hd2dEmberClear(L.src_obj)
	LightBucketUnregister(L)
	_light_sources -= L
	if(_lights_settled && st) LightingRecomputeNear(st) //survivors brighten back

obj/var/tmp/datum/lightsource/attached_light

proc/LightPropAttach(obj/O, radius, lcolor, maxalpha, flicker = 0, off_x = 0, off_y = 0, cookie = null, cookie_dir = 0)
	if(!O || O.attached_light) return
	if(!isturf(O.loc) || O.gfx_transient_visual) return //build-panel phantom (Add_Builds new()s every prop with no loc) - don't register a dead light
	PurgeStaleFlameVisuals(O) //old saves can carry baked-in flame visuals - scrub them
	var/datum/lightsource/L = new
	L.src_obj = O
	L.radius = clamp(radius || glob.LIGHT_DEFAULT_RADIUS, 1, 20)
	L.lcolor = lcolor || glob.LIGHT_DEFAULT_COLOR
	L.maxalpha = maxalpha || glob.LIGHT_MAX_ALPHA
	L.flicker = flicker
	L.off_x = off_x
	L.off_y = off_y
	L.cookie = cookie
	L.cookie_dir = cookie_dir || SOUTH
	_light_sources += L
	O.attached_light = L
	LightBucketRegister(L)
	LightCompute(L)
	if(_lights_settled) LightingRecomputeNear(get_turf(O)) //neighbors re-attenuate
	Hd2dEmberAttach(O, L) //fire-type lights (flicker) shed color-matched embers

// flame flicker
/obj/flamelight
	plane = LIGHTING_PLANE
	blend_mode = BLEND_ADD
	mouse_opacity = 0
	layer = 6.56
	gfx_transient_visual = 1
	var/tmp/active = 0
	var/tmp/dark = 1 //current ambient darkness - scales the flicker so it dims at dusk

proc/KillFlame(datum/lightsource/L) //drop refs, refcount-free (never del)
	if(!L || !L.flame) return
	L.flame.active = 0
	if(L.src_obj) L.src_obj.vis_contents -= L.flame
	L.flame.loc = null
	L.flame = null

proc/PurgeStaleFlameVisuals(atom/movable/O)
	if(!O) return
	var/list/stale = list()
	for(var/obj/flamelight/F in O.vis_contents)
		stale += F
	for(var/obj/flamelight/F in stale)
		F.active = 0
		O.vis_contents -= F
		F.loc = null

proc/UpdateFlameGlow(datum/lightsource/L, lightStrength)
	if(Map48GlowSync(L, lightStrength))
		return
	if(!L) return
	if(!L.flicker) return
	var/atom/movable/O = L.src_obj
	if(!O) return
	if(lightStrength > 0)
		if(!L.flame)
			PurgeStaleFlameVisuals(O)
			var/obj/flamelight/F = new
			F.icon = _fx_glow_icon //radial alpha stays soft even when a client's blur pass is disabled
			F.color = L.lcolor
			var/list/gd = _Hd2dLensDims(_fx_glow_icon)
			F.pixel_x = round(world.icon_size / 2 - gd[1] / 2 + L.off_x - O.pixel_x)
			F.pixel_y = round(world.icon_size / 2 - gd[2] / 2 + L.off_y - O.pixel_y)
			F.transform = matrix() * 0.9
			F.active = 1
			F.dark = min(lightStrength, LightBudgetAlpha(get_turf(O), L.lcolor, glob.FLICKER_MAX) / max(glob.FLICKER_MAX, 1))
			F.alpha = round((glob.FLICKER_MIN + glob.FLICKER_MAX) / 2 * F.dark) //start at settled brightness, not default 255
			O.vis_contents += F
			L.flame = F
			FlameFlicker(F)
		else
			L.flame.dark = min(lightStrength, LightBudgetAlpha(get_turf(O), L.lcolor, glob.FLICKER_MAX) / max(glob.FLICKER_MAX, 1)) //re-tint amplitude as the clock changes
	else
		KillFlame(L)

var/list/_hd2d_lens_dims = list()

proc/_Hd2dLensDims(ic)
	if(!ic) return list(world.icon_size, world.icon_size)
	var/k = isfile(ic) ? "[ic]" : "\ref[ic]"
	var/list/d = _hd2d_lens_dims[k]
	if(d) return d
	var/icon/I = icon(ic)
	d = list(I.Width(), I.Height())
	_hd2d_lens_dims[k] = d
	return d

proc/FlameFlicker(obj/flamelight/F)
	set waitfor = 0
	set background = 1
	while(F && F.active)
		var/na = round(rand(glob.FLICKER_MIN, glob.FLICKER_MAX) * F.dark)
		animate(F, alpha = na, time = rand(2, 4))
		sleep(rand(2, 5))

//emissive reveal: a vis child that keeps the sprite at full color through darkness
//MR on = white stamp into the unblurred base buffer; off = fullbright copy above the blanket
obj/var/emissive_tier = 0 //set per type or per map instance; boot sweep picks up tagged props
obj/var/tmp/obj/gfx_emissive/attached_emissive

var/list/_gfx_emissives = list() //child -> host prop
var/list/_fx_emissive_white

/obj/gfx_emissive
	vis_flags = VIS_INHERIT_ICON | VIS_INHERIT_ICON_STATE | VIS_INHERIT_DIR
	appearance_flags = KEEP_APART //a KEEP_TOGETHER parent would flatten the stamp off its plane
	gfx_transient_visual = 1
	mouse_opacity = 0
	var/tmp/obj/fx_lightglow/halo

proc/FxEmissiveWhite() //constant-row matrix: every visible pixel -> pure white, alpha kept
	if(!_fx_emissive_white) _fx_emissive_white = list(0,0,0,0, 0,0,0,0, 0,0,0,0, 0,0,0,1, 1,1,1,0)
	return _fx_emissive_white

proc/FxEmissiveConfig(obj/gfx_emissive/E, obj/O)
	if(!E) return
	if(glob && glob.MULTIPLY_REVEAL)
		E.plane = BASE_LIGHTING_PLANE 
		E.layer = 6.56
		E.blend_mode = BLEND_ADD
		E.color = FxEmissiveWhite()
	else
		E.plane = 0
		E.layer = 6.52 //above the 6.5 blanket, below the 6.55 glows
		E.blend_mode = BLEND_OVERLAY
		E.color = (O && istext(O.color)) ? O.color : null //keep mapper tints on the redraw
	E.alpha = (glob && glob.EMISSIVES) ? 255 : 0

proc/PurgeStaleEmissives(atom/movable/O)
	if(!O) return
	var/list/stale = list()
	for(var/obj/gfx_emissive/E in O.vis_contents)
		stale += E
	for(var/obj/gfx_emissive/E in stale)
		_gfx_emissives -= E
		O.vis_contents -= E
		E.loc = null

proc/FxEmissiveAttach(obj/O, tier = 0)
	if(!O || O.attached_emissive) return
	if(!isturf(O.loc)) return //build-panel phantom guard, same as the light props
	if(tier) O.emissive_tier = tier
	if(!O.emissive_tier) return
	PurgeStaleEmissives(O)
	if(O.emissive_tier < EMISSIVE_GLOW && !PerditionRevealShown(O)) return
	var/obj/gfx_emissive/E = new
	FxEmissiveConfig(E, O)
	E.filters = PerditionRevealFilter(O)
	O.vis_contents += E
	O.attached_emissive = E
	_gfx_emissives[E] = O
	var/reveal_recut = text2path("/proc/Map48RevealReattach")
	if(reveal_recut) call(reveal_recut)(O)
	if(O.emissive_tier >= EMISSIVE_GLOW)
		if(_fx_glow_icon)
			var/obj/fx_lightglow/H = new
			H.icon = _fx_glow_icon
			H.color = FxIconColor(O.icon, O.icon_state) || "#cfe4ff"
			H.alpha = 0 //the loop fades it with the clock
			H.transform = matrix() * 0.8
			H.pixel_x = -16
			H.pixel_y = -16
			if(glob && glob.MULTIPLY_REVEAL) H.plane = LIGHTING_PLANE
			O.vis_contents += H
			E.halo = H

proc/FxEmissiveDetach(obj/O)
	if(!O || !O.attached_emissive) return
	var/obj/gfx_emissive/E = O.attached_emissive
	_gfx_emissives -= E
	if(E.halo)
		O.vis_contents -= E.halo
		E.halo.loc = null //refcount-free, never del
		E.halo = null
	O.vis_contents -= E
	E.loc = null
	O.attached_emissive = null

//re-seat every stamp when multiply-reveal or the master toggle flips
proc/FxEmissiveApplyMode()
	for(var/obj/gfx_emissive/E in _gfx_emissives)
		var/obj/O = _gfx_emissives[E]
		FxEmissiveConfig(E, O)
		if(E.halo)
			E.halo.plane = (glob && glob.MULTIPLY_REVEAL) ? LIGHTING_PLANE : 0
			if(!glob || !glob.EMISSIVES) E.halo.alpha = 0

//one background tick scales glow halos with the clock; flame props ride the flicker system instead
proc/_FxEmissiveLoop()
	set waitfor = 0
	set background = 1
	while(1)
		for(var/obj/gfx_emissive/E in _gfx_emissives.Copy())
			var/obj/O = _gfx_emissives[E]
			if(!O || (!O.loc && O.gfx_transient_visual)) _gfx_emissives -= E
		if(glob && glob.EMISSIVES)
			for(var/obj/gfx_emissive/E in _gfx_emissives)
				if(!E.halo) continue
				var/obj/O = _gfx_emissives[E]
				var/turf/T = O ? get_turf(O) : null
				animate(E.halo, alpha = T ? LightGlowBudget(T, E.halo.color, round(120 * LightRenderStrength(T))) : 0, time = 10)
		sleep(100)

proc/_FxEmissiveBoot()
	spawn(80) //after build/load settles
		for(var/obj/O in world)
			if(O.emissive_tier && !O.attached_emissive && O.loc)
				FxEmissiveAttach(O)
		_FxEmissiveLoop()
	return 1
var/_fx_emissive_boot = _FxEmissiveBoot()

proc/LightPropDetach(obj/O)
	if(!O || !O.attached_light) return
	RemoveLightSource(O.attached_light)
	O.attached_light = null


obj/Turfs

//a turf's occluder state changed (wall destroyed/built): recompute the lights it could touch
proc/LightingRecomputeNear(turf/T)
	GfxAOInvalidateNear(T)
	if(!glob || !glob.LIGHTING || !T) return
	for(var/datum/lightsource/L in LightsNearTurf(T, 22))
		if(L.last_recompute == world.time) continue //a burst of wall changes this tick recomputes each light at most once
		var/turf/s = LightSrcTurf(L)
		if(!s || s.z != T.z) continue
		if(abs(s.x - T.x) <= L.radius + 1 && abs(s.y - T.y) <= L.radius + 1)
			L.last_recompute = world.time
			LightInvalidateGeometry(L)
			LightCompute(L)

//queued worker - the synchronous version stalled ~21s repainting every light in one tick
var/list/_light_refresh_areas = list()
var/_light_refresh_running = 0

proc/LightingRefreshReflectionsForArea(area/A)
	if(!A || !glob || !glob.LIGHTING) return
	_light_refresh_areas |= A
	if(!_light_refresh_running)
		_light_refresh_running = 1
		spawn(-1) _LightRefreshWorker()

proc/_LightRefreshWorker()
	set waitfor = 0
	set background = 1
	while(_light_refresh_areas.len)
		var/area/A = _light_refresh_areas[1]
		_light_refresh_areas.Cut(1, 2)
		var/n = 0
		for(var/datum/lightsource/L in _light_sources.Copy()) //Copy: lights attach/remove while we sleep
			if(world.tick_usage > 70) sleep(2)
			var/turf/s = LightSrcTurf(L)
			if(!s) continue
			var/touches = s.loc == A
			if(!touches && L.visible_turfs)
				for(var/turf/T in L.visible_turfs)
					if(T.loc == A)
						touches = TRUE
						break
			if(!touches) continue
			if(!(L in _light_sources)) continue //removed while queued
			LightCompute(L)
			if(++n % 4 == 0) sleep(1)
	_light_refresh_running = 0

/mob/Admin2/verb/Lighting_Toggle()
	set category = "Admin"
	set name = "Lighting Toggle"
	glob.LIGHTING = !glob.LIGHTING
	if(glob.LIGHTING)
		LightingApplyAll()
	else
		LightingClearAll()
	for(var/client/C) //enable/disable the lighting-plane blur pass to match
		FxApplyLightBlur(C)
	AuraLightResyncAll()
	src << "Dynamic lighting: [glob.LIGHTING ? "ON" : "OFF"]."
	Log("Admin", "[ExtractInfo(src)] set lighting to [glob.LIGHTING].")

/mob/Admin2/verb/Place_Light()
	set category = "Admin"
	set name = "Place Light"
	if(!glob.LIGHTING)
		src << "Lighting is OFF - toggle it on first (Lighting Toggle)."
		return
	var/r = Ask(src, "Light radius (tiles, 1-20)?", "", null, "num", null, 1)
	if(isnull(r)) return
	var/datum/lightsource/L = AddLightSource(get_turf(src), r, glob.LIGHT_DEFAULT_COLOR, glob.LIGHT_MAX_ALPHA)
	src << "Placed a light (radius [L ? L.radius : "?"]) at your feet."
	Log("Admin", "[ExtractInfo(src)] placed a light.")

/mob/Admin2/verb/Clear_Lights()
	set category = "Admin"
	set name = "Clear Lights"
	for(var/datum/lightsource/L in _light_sources.Copy())
		if(L.src_obj) continue //leave prop-attached lights (torches/lamps); those clear via the prop's Del()
		RemoveLightSource(L)
	src << "Cleared all admin-placed lights."
	Log("Admin", "[ExtractInfo(src)] cleared all placed lights.")

/mob/Admin2/verb/Emissives_Toggle()
	set category = "Admin"
	set name = "Emissives Toggle"
	glob.EMISSIVES = !glob.EMISSIVES
	FxEmissiveApplyMode()
	src << "Emissives: [glob.EMISSIVES ? "ON" : "OFF"]."
	Log("Admin", "[ExtractInfo(src)] set emissives to [glob.EMISSIVES].")

/mob/Admin2/verb/God_Rays_Toggle()
	set category = "Admin"
	set name = "God Rays Toggle"
	glob.GOD_RAYS = !glob.GOD_RAYS
	src << "God rays: [glob.GOD_RAYS ? "ON (light shafts)" : "OFF"]."
	Log("Admin", "[ExtractInfo(src)] set god rays to [glob.GOD_RAYS].")

/mob/Admin2/verb/Make_Emissive() //tag any prop in reach for live testing; run again to untag
	set category = "Admin"
	set name = "Make Emissive"
	var/list/nearby = list()
	for(var/obj/O in oview(5, src))
		if(O.icon) nearby += O
	if(!nearby.len)
		src << "No props in view."
		return
	var/obj/O = Ask(src, "Toggle emissive on:", "", null, "pick", nearby, 1)
	if(!O) return
	if(O.attached_emissive)
		FxEmissiveDetach(O)
		O.emissive_tier = 0
		src << "[O.name]: emissive off."
	else
		FxEmissiveAttach(O, EMISSIVE_GLOW)
		src << "[O.name]: emissive + glow on."
	Log("Admin", "[ExtractInfo(src)] toggled emissive on [O.name].")
