#if fexists("../../Icons/Private/HD2DAtmosphere/hd2d_atmos_mote.dmi") || fexists("Icons/Private/HD2DAtmosphere/hd2d_atmos_mote.dmi")
#define HD2D_ATMOS_MOTE_ICON 'Icons/Private/HD2DAtmosphere/hd2d_atmos_mote.dmi'
#else
#define HD2D_ATMOS_MOTE_ICON 'Icons/CharacterRig/blank.dmi'
#endif
#if (fexists("../../Icons/Private/HD2DAtmosphere/fog/fog_body_a.png") || fexists("Icons/Private/HD2DAtmosphere/fog/fog_body_a.png")) && (fexists("../../Icons/Private/HD2DAtmosphere/fog/fog_wake_trail3.png") || fexists("Icons/Private/HD2DAtmosphere/fog/fog_wake_trail3.png"))
#define HD2D_FOG_ART 1
#define HD2D_FOG_BODY_A 'Icons/Private/HD2DAtmosphere/fog/fog_body_a.png'
#define HD2D_FOG_BODY_B 'Icons/Private/HD2DAtmosphere/fog/fog_body_b.png'
#define HD2D_FOG_WISP 'Icons/Private/HD2DAtmosphere/fog/fog_wisp.png'
#define HD2D_FOG_PATCH 'Icons/Private/HD2DAtmosphere/fog/fog_patch.png'
#define HD2D_FOG_CROP 'Icons/Private/HD2DAtmosphere/fog/fog_crop.png'
#define HD2D_FOG_WADE_MASK 'Icons/Private/HD2DAtmosphere/fog/fog_wade_mask.png'
#define HD2D_FOG_WAKE_POCKET 'Icons/Private/HD2DAtmosphere/fog/fog_wake_pocket.png'
#define HD2D_FOG_WAKE_TRAIL1 'Icons/Private/HD2DAtmosphere/fog/fog_wake_trail1.png'
#define HD2D_FOG_WAKE_TRAIL2 'Icons/Private/HD2DAtmosphere/fog/fog_wake_trail2.png'
#define HD2D_FOG_WAKE_TRAIL3 'Icons/Private/HD2DAtmosphere/fog/fog_wake_trail3.png'
#define HD2D_FOG_WAKE_EDDY_CCW 'Icons/Private/HD2DAtmosphere/fog/fog_wake_eddy_ccw.png'
#define HD2D_FOG_WAKE_EDDY_CW 'Icons/Private/HD2DAtmosphere/fog/fog_wake_eddy_cw.png'
#else
#define HD2D_FOG_ART 0
#define HD2D_FOG_BODY_A 'Icons/CharacterRig/blank.dmi'
#define HD2D_FOG_BODY_B 'Icons/CharacterRig/blank.dmi'
#define HD2D_FOG_WISP 'Icons/CharacterRig/blank.dmi'
#define HD2D_FOG_PATCH 'Icons/CharacterRig/blank.dmi'
#define HD2D_FOG_CROP 'Icons/CharacterRig/blank.dmi'
#define HD2D_FOG_WADE_MASK 'Icons/CharacterRig/blank.dmi'
#define HD2D_FOG_WAKE_POCKET 'Icons/CharacterRig/blank.dmi'
#define HD2D_FOG_WAKE_TRAIL1 'Icons/CharacterRig/blank.dmi'
#define HD2D_FOG_WAKE_TRAIL2 'Icons/CharacterRig/blank.dmi'
#define HD2D_FOG_WAKE_TRAIL3 'Icons/CharacterRig/blank.dmi'
#define HD2D_FOG_WAKE_EDDY_CCW 'Icons/CharacterRig/blank.dmi'
#define HD2D_FOG_WAKE_EDDY_CW 'Icons/CharacterRig/blank.dmi'
#endif
#if (fexists("../../Icons/Private/HD2DAtmosphere/fog/fog_base_mask_s.png") || fexists("Icons/Private/HD2DAtmosphere/fog/fog_base_mask_s.png")) && (fexists("../../Icons/Private/HD2DAtmosphere/fog/fog_base_mask_m.png") || fexists("Icons/Private/HD2DAtmosphere/fog/fog_base_mask_m.png")) && (fexists("../../Icons/Private/HD2DAtmosphere/fog/fog_base_mask_l.png") || fexists("Icons/Private/HD2DAtmosphere/fog/fog_base_mask_l.png")) && (fexists("../../Icons/Private/HD2DAtmosphere/fog/fog_leg_mask_soft.png") || fexists("Icons/Private/HD2DAtmosphere/fog/fog_leg_mask_soft.png"))
#define HD2D_FOG_BASE_ART 1
#define HD2D_FOG_BASE_MASK_S 'Icons/Private/HD2DAtmosphere/fog/fog_base_mask_s.png'
#define HD2D_FOG_BASE_MASK_M 'Icons/Private/HD2DAtmosphere/fog/fog_base_mask_m.png'
#define HD2D_FOG_BASE_MASK_L 'Icons/Private/HD2DAtmosphere/fog/fog_base_mask_l.png'
#define HD2D_FOG_LEG_MASK 'Icons/Private/HD2DAtmosphere/fog/fog_leg_mask_soft.png'
#else
#define HD2D_FOG_BASE_ART 0
#define HD2D_FOG_BASE_MASK_S 'Icons/CharacterRig/blank.dmi'
#define HD2D_FOG_BASE_MASK_M 'Icons/CharacterRig/blank.dmi'
#define HD2D_FOG_BASE_MASK_L 'Icons/CharacterRig/blank.dmi'
#define HD2D_FOG_LEG_MASK HD2D_FOG_WADE_MASK
#endif
#if fexists("../../Icons/Private/HD2DAtmosphere/fog/fog_rock_masks.dmi") || fexists("Icons/Private/HD2DAtmosphere/fog/fog_rock_masks.dmi")
#define HD2D_FOG_ROCK_ART 1
#define HD2D_FOG_ROCK_MASKS 'Icons/Private/HD2DAtmosphere/fog/fog_rock_masks.dmi'
#else
#define HD2D_FOG_ROCK_ART 0
#define HD2D_FOG_ROCK_MASKS 'Icons/CharacterRig/blank.dmi'
#endif
#define HD2D_ATMOS_LEAF_ICON 'Icons/NSE/spells/aura/forestleaves.dmi'
#define HD2D_ATMOS_LEAF_HALF 8
#define HD2D_FOG_TEX_SCALE 3
#define HD2D_FOG_LAYER 2.5
#define HD2D_FOG_VEIL_LAYER (MOB_LAYER + 0.04)
#define FOG_FIELD_PLANE 77
#define FOG_VEIL_PLANE 78
#define FOG_WAKE_PLANE -71
#define FOG_SWIRL_PLANE -72
#define FOG_BASE_PLANE -73
#define FOG_CUT_PLANE -74
#define HD2D_FOG_GRID 20
#define HD2D_FOG_MARGIN 2

globalTracker
	var/tmp
		MIST_POOLS = TRUE
		MIST_ALPHA = 210
		MIST_DAY_FLOOR = 0.3
		MIST_DAWN_BOOST = 0.45
		MIST_EVERYWHERE_FLOOR = 0.65
		FOLIAGE_TOUCH = TRUE
		FOLIAGE_KICK_PX = 8
		FOLIAGE_PROJECTILE_POWER = 1.5
		FOLIAGE_LEAVES = 3
		FOLIAGE_LEAF_CAP = 48
		FOG_W_DENSITY = 0.419
		FOG_W_BODY = 0.364
		FOG_W_WISP = 0.146
		FOG_W_PATCH = 0.043
		FOG_GAIN = 4.643
		FOG_CUT = 1.922
		FOG_DENSITY_SCALE = 1.3
		FOG_FIELD_ALPHA = 0.82
		FOG_VEIL_ALPHA = 0.32
		FOG_VEIL_LIFT = 26
		FOG_VEIL_PARALLAX = 1.06
		FOG_SHORE_REACH = 4.5
		FOG_EVERYWHERE_FLOOR = 0.42
		FOG_STRENGTH = 2
		FOG_NIGHT_THIN = 0.6
		FOG_NIGHT_WATER = 0.3
		FOG_DUSK_SHARE = 0.5
		FOG_WADE_LOW = 0.06
		FOG_WADE_HIGH = 0.1
		FOG_WADE_MOVING = 0.7
		FOG_WADE_GAIN = 1.1
		FOG_WADE_MAX = 0.92
		FOG_WADE_NIGHT_MAX = 0.75
		FOG_WADE_NIGHT_BRIGHT = 0.85
		FOG_WADE_DRIFT = 12
		FOG_BASE_LOW = 0.06
		FOG_BASE_HIGH = 0.08
		FOG_BASE_MIN_ART = 16
		FOG_WAKE_LIFE = 36
		FOG_WAKE_ALPHA = 0.55
		FOG_WAKE_POCKET_ALPHA = 0.7
		FOG_WAKE_HOLD = 0.15
		FOG_WAKE_END_W = 0.45
		FOG_WAKE_END_L = 0.15
		FOG_WAKE_EDDY_SCALE = 1.6
		FOG_WAKE_DRIFT_X = 8
		FOG_WAKE_DRIFT_Y = 1.5
		FOG_WAKE_VEIL_LIFT = 18
		FOG_WAKE_SWIRL_SIZE = 20
		FOG_WAKE_CAP = 300
		FOG_WAKE_TICK = 2

obj/var/tmp/hd2d_kick_at = 0
obj/var/tmp/hd2d_leaf_at = 0

var/list/_hd2d_mist_profiles = list(\
	"default" = list(0.55, "#eef3f6", 0),\
	"temperate" = list(0.6, "#eef3f6", 0),\
	"lush" = list(0.75, "#e5f0e2", 0),\
	"arid" = list(0, "#ffffff", 0),\
	"frozen" = list(0.55, "#f0f6ff", 0),\
	"volcanic" = list(0, "#ffffff", 0),\
	"coastal" = list(0.7, "#e8f2f8", 0),\
	"swamp" = list(1, "#d9e2c6", 1),\
	"subterranean" = list(0.5, "#dad8e2", 0),\
	"underwater" = list(0, "#ffffff", 0),\
	"industrial" = list(0.25, "#e2e0da", 0),\
	"ethereal" = list(0.8, "#efe8ff", 1),\
	"void" = list(0.6, "#cfc4e4", 0),\
	"toxic" = list(0.95, "#cfe6a6", 1),\
	"corrupted" = list(0.65, "#e6c8d6", 0))

var/list/_hd2d_atmos_iconw = list()
var/_hd2d_atmos_look_serial = 1
var/_hd2d_atmos_look_bucket
var/_hd2d_atmos_look_force_at = 0
var/list/_hd2d_atmos_mist_look = list()
var/list/_hd2d_leaf_pool = list()
var/_hd2d_leaf_live = 0
var/list/_hd2d_leaf_tints = list()

proc/Hd2dMistProfile(area/A)
	var/list/MP = _hd2d_mist_profiles[A ? A.env_profile_id : "default"]
	return MP ? MP : _hd2d_mist_profiles["default"]

proc/Hd2dAtmosIconWidth(atom/A)
	if(!A || !A.icon) return Hd2dTileW()
	var/key = "[A.icon]-[A.icon_state]"
	var/w = _hd2d_atmos_iconw[key]
	if(w) return w
	var/icon/I = new(A.icon, A.icon_state)
	w = I ? I.Width() : Hd2dTileW()
	_hd2d_atmos_iconw[key] = w
	return w

proc/Hd2dAtmosClearCaches()
	Hd2dFogClearCaches()
	_hd2d_atmos_seed_serial++
	_hd2d_atmos_look_bucket = null

proc/_Hd2dAtmosLookTick()
	var/wsig = ""
	for(var/area/WA in _dn_sky_areas)
		if(WA.wx_kind) wsig += "[ref(WA)][WA.wx_kind]"
	for(var/zi = 1, zi <= _wx_zlevels.len, zi++)
		var/datum/wx_zlevel/ZL = _wx_zlevels[zi]
		if(ZL && ZL.wx_kind) wsig += "z[zi][ZL.wx_kind]"
	var/bucket = "[wsig]-[round(DnDarknessFrac(), 0.05)]-[round(DnPhase(), 0.01)]-[Hd2dSharedDensity()]-[glob.MIST_ALPHA]-[glob.MIST_DAY_FLOOR]-[glob.MIST_DAWN_BOOST]-[glob.MIST_EVERYWHERE_FLOOR]"
	if(bucket == _hd2d_atmos_look_bucket && world.time < _hd2d_atmos_look_force_at) return
	_hd2d_atmos_look_bucket = bucket
	_hd2d_atmos_look_force_at = world.time + 600
	_hd2d_atmos_mist_look.Cut()
	_hd2d_atmos_look_serial++

proc/Hd2dMistLookAt(turf/T)
	var/area/A = T ? T.loc : null
	var/lkey = "[A ? ref(A) : "none"]:[T ? T.z : 0]"
	var/list/L = _hd2d_atmos_mist_look[lkey]
	if(L) return L
	var/list/MP = Hd2dMistProfile(A)
	var/dk = 0.5
	if(A)
		if(A.sees_sky) dk = DnAreaDark(A)
		else if(A.dark_cave) dk = 1
		else if(A.dn_indoor) dk = DnDarknessFrac() * (glob ? glob.INDOOR_DIM : 0.6)
	var/p = DnPhase()
	var/pd = abs(p - 0.97)
	if(pd > 0.5) pd = 1 - pd
	var/dawn = clamp(1 - pd / 0.11, 0, 1)
	var/k = glob.MIST_DAY_FLOOR + (1 - glob.MIST_DAY_FLOOR) * dk + glob.MIST_DAWN_BOOST * dawn
	if(MP[3]) k = max(k, glob.MIST_EVERYWHERE_FLOOR)
	switch(WxKindAt(T))
		if("rain", "storm") k *= 1.2
		if("snow", "blizzard") k *= 1.1
		if("dust") k = 0
	L = list(round(clamp(glob.MIST_ALPHA * MP[1] * k, 0, 255)), MP[2])
	_hd2d_atmos_mist_look[lkey] = L
	return L

proc/Hd2dTileW()
	var/s = world.icon_size
	if(isnum(s)) return s
	var/list/p = splittext("[s]", "x")
	return text2num(p[1])

proc/Hd2dTileH()
	var/s = world.icon_size
	if(isnum(s)) return s
	var/list/p = splittext("[s]", "x")
	return text2num(p[p.len])

/obj/hd2d_fog_layer
	plane = 0
	mouse_opacity = 0
	density = 0
	Savable = 0
	gfx_transient_visual = 1
	vis_flags = VIS_INHERIT_PLANE

/obj/hd2d_fog_master
	appearance_flags = PLANE_MASTER | PIXEL_SCALE
	screen_loc = "LEFT,BOTTOM"
	mouse_opacity = 0
	layer = BACKGROUND_LAYER

/obj/hd2d_fog_master/field
	plane = FOG_FIELD_PLANE
	render_target = "*fogfield"

/obj/hd2d_fog_master/veil
	plane = FOG_VEIL_PLANE
	render_target = "*fogveil"

/obj/hd2d_fog_master/wake
	plane = FOG_WAKE_PLANE
	render_target = "*fogwake"

/obj/hd2d_fog_master/swirl
	plane = FOG_SWIRL_PLANE
	render_target = "*fogswirl"

/obj/hd2d_fog_master/base
	plane = FOG_BASE_PLANE
	render_target = "*fogbase"

/obj/hd2d_fog_master/cut
	plane = FOG_CUT_PLANE
	render_target = "*fogcut"

/obj/hd2d_fog_relay
	plane = 0
	screen_loc = "SOUTHWEST"
	mouse_opacity = 0

/obj/hd2d_fog_relay/field
	layer = 6.552
	render_source = "*fogfield"

/obj/hd2d_fog_relay/veil
	layer = 6.556
	render_source = "*fogveil"

/obj/hd2d_fog_relay/base
	layer = 6.553
	render_source = "*fogfield"

/obj/hd2d_fog_relay/veilbase
	layer = 6.557
	render_source = "*fogveil"

/obj/hd2d_fog_field
	plane = FOG_FIELD_PLANE
	layer = HD2D_FOG_LAYER
	appearance_flags = KEEP_TOGETHER
	mouse_opacity = 0
	density = 0
	Savable = 0
	gfx_transient_visual = 1
	var/tmp/fkey
	var/tmp/sig
	var/tmp/mark = 0
	var/tmp/obj/hd2d_fog_layer/dens
	var/tmp/obj/hd2d_fog_layer/water
	var/tmp/wsig
	var/tmp/obj/hd2d_fog_field/veil
	var/tmp/obj_sig
	var/tmp/obj_at = 0

/obj/hd2d_fog_mask
	mouse_opacity = 0
	density = 0
	Savable = 0
	gfx_transient_visual = 1
	appearance_flags = KEEP_APART | RESET_COLOR | RESET_ALPHA
	vis_flags = VIS_INHERIT_ICON | VIS_INHERIT_ICON_STATE | VIS_INHERIT_DIR
	var/tmp/fill = -1
	var/tmp/t0 = 0

/obj/hd2d_fog_rock
	icon = HD2D_FOG_ROCK_MASKS
	plane = FOG_CUT_PLANE
	mouse_opacity = 0
	density = 0
	Savable = 0
	gfx_transient_visual = 1
	appearance_flags = KEEP_APART | RESET_COLOR | RESET_ALPHA | RESET_TRANSFORM

obj/var/tmp
	obj/hd2d_fog_mask/hd2d_fog_base
	obj/hd2d_fog_mask/hd2d_fog_ground
	obj/hd2d_fog_mask/hd2d_fog_cut

/obj/hd2d_fog_wade
	vis_flags = VIS_INHERIT_ICON | VIS_INHERIT_ICON_STATE | VIS_INHERIT_DIR | VIS_INHERIT_PLANE
	layer = FLOAT_LAYER
	mouse_opacity = 0
	density = 0
	Savable = 0
	gfx_transient_visual = 1
	var/tmp/col
	var/tmp/fill = -1
	var/tmp/want_alpha = -1
	var/tmp/t0 = 0

/obj/hd2d_fog_wake_stamp
	plane = FOG_WAKE_PLANE
	mouse_opacity = 0
	density = 0
	Savable = 0
	gfx_transient_visual = 1
	animate_movement = NO_STEPS
	appearance_flags = KEEP_APART | RESET_COLOR | RESET_ALPHA | RESET_TRANSFORM
	var/tmp/until = 0

/obj/hd2d_fog_wake_pocket
	plane = FOG_WAKE_PLANE
	icon = HD2D_FOG_WAKE_POCKET
	mouse_opacity = 0
	density = 0
	Savable = 0
	gfx_transient_visual = 1
	appearance_flags = KEEP_APART | RESET_COLOR | RESET_ALPHA | RESET_TRANSFORM
	pixel_x = -32
	pixel_y = -20
	alpha = 0
	var/tmp/shown = 0

client/var/tmp
	list/hd2d_fog_screen
	hd2d_fog_shown = 0
	hd2d_fog_parallax = 0
	list/hd2d_fog_wade_hide
	hd2d_fog_fsig

atom/movable/var/tmp
	obj/hd2d_fog_wade/hd2d_fog_wade_obj
	hd2d_fog_wade_pos
	hd2d_fog_wade_moved = -100
	obj/hd2d_fog_wake_pocket/hd2d_fog_pocket
	list/hd2d_fog_wake_last

var/list/_hd2d_fog_noise
var/list/_hd2d_fog_live = list()
var/list/_hd2d_fog_grids = list()
var/list/_hd2d_fog_grids_at = list()
var/list/_hd2d_fog_grid_sigs = list()
var/list/_hd2d_fog_water_grids = list()
var/list/_hd2d_fog_dens_icons = list()
var/list/_hd2d_fog_wading = list()
var/list/_hd2d_fog_wade_objs = list()
var/list/_hd2d_fog_reach_cache = list()
var/list/_hd2d_fog_wake_pool = list()
var/list/_hd2d_fog_wake_live = list()
var/obj/_hd2d_fog_chain_cut = new
var/list/_hd2d_fog_objects
var/list/_hd2d_fog_rock_states
var/list/_hd2d_fog_rock_masks
var/list/_hd2d_fog_rock_turfs
var/list/_hd2d_fog_art
var/_hd2d_fog_epoch = 0
var/_hd2d_fog_looked = 0
var/_hd2d_fog_standing_wanted = 0
var/_hd2d_fog_boot = _Hd2dFogBoot()
var/_hd2d_fog_wake_boot = _Hd2dFogWakeBoot()

proc/Hd2dFogChunkPx()
	return HD2D_CHUNK * world.icon_size

proc/_Hd2dFogWadeHide(client/C, hide)
	if(!C.hd2d_fog_wade_hide) C.hd2d_fog_wade_hide = list()
	for(var/obj/W in C.hd2d_fog_wade_hide.Copy())
		if(!hide || !_hd2d_fog_wade_objs[W])
			C.images -= C.hd2d_fog_wade_hide[W]
			C.hd2d_fog_wade_hide -= W
	if(!hide) return
	for(var/obj/W in _hd2d_fog_wade_objs)
		if(C.hd2d_fog_wade_hide[W]) continue
		var/image/I = image(null, W)
		I.override = 1
		C.images += I
		C.hd2d_fog_wade_hide[W] = I

proc/_Hd2dFogNoiseLayer(ic, w, h, vx, vy, weight, order)
	var/obj/hd2d_fog_layer/L = new
	L.icon = ic
	L.blend_mode = BLEND_ADD
	L.layer = HD2D_FOG_LAYER + order * 0.001
	var/g = round(clamp(weight, 0, 1) * 255)
	L.color = rgb(g, g, g)
	var/px = round(w * (HD2D_FOG_TEX_SCALE - 1) / 2)
	var/py = round(h * (HD2D_FOG_TEX_SCALE - 1) / 2)
	var/periodx = round(w * HD2D_FOG_TEX_SCALE / 3)
	var/periody = round(h * HD2D_FOG_TEX_SCALE / 3)
	if(ic == HD2D_FOG_BODY_A || ic == HD2D_FOG_PATCH)
		periodx = round(w * HD2D_FOG_TEX_SCALE / 2)
		periody = round(h * HD2D_FOG_TEX_SCALE / 2)
	if(ic == HD2D_FOG_WISP)
		periody = round(h * HD2D_FOG_TEX_SCALE / 4)
	var/sx = vx > 0 ? px - periodx : px
	var/ex = vx > 0 ? px : px - periodx
	var/sy = vy > 0 ? py - periody : py
	var/ey = vy > 0 ? py : py - periody
	if(!vx)
		sx = px
		ex = px
	if(!vy)
		sy = py
		ey = py
	var/tx = vx ? periodx / abs(vx) : 0
	var/ty = vy ? periody / abs(vy) : 0
	var/t = max(tx, ty) * 10
	L.transform = matrix(HD2D_FOG_TEX_SCALE, 0, sx, 0, HD2D_FOG_TEX_SCALE, sy)
	if(t > 0)
		animate(L, transform = matrix(HD2D_FOG_TEX_SCALE, 0, ex, 0, HD2D_FOG_TEX_SCALE, ey), time = t, loop = -1, flags = ANIMATION_LINEAR_TRANSFORM)
		animate(transform = matrix(HD2D_FOG_TEX_SCALE, 0, sx, 0, HD2D_FOG_TEX_SCALE, sy), time = 0, flags = ANIMATION_LINEAR_TRANSFORM)
	return L

proc/_Hd2dFogNoise()
	if(_hd2d_fog_noise) return _hd2d_fog_noise
	var/wb = glob.FOG_W_BODY
	_hd2d_fog_noise = list(\
		_Hd2dFogNoiseLayer(HD2D_FOG_BODY_A, 512, 512, 6, 0, wb * 0.55, 2),\
		_Hd2dFogNoiseLayer(HD2D_FOG_BODY_B, 384, 384, -4, 4, wb * 0.45, 3),\
		_Hd2dFogNoiseLayer(HD2D_FOG_WISP, 384, 256, 20, 0, glob.FOG_W_WISP, 4),\
		_Hd2dFogNoiseLayer(HD2D_FOG_PATCH, 512, 512, -2.4, 0, glob.FOG_W_PATCH, 5))
	return _hd2d_fog_noise

proc/_Hd2dFogReachOffsets(reach)
	var/list/O = _hd2d_fog_reach_cache["[reach]"]
	if(O) return O
	O = list()
	var/r = ceil(reach)
	for(var/dy = -r, dy <= r, dy++)
		for(var/dx = -r, dx <= r, dx++)
			var/d = sqrt(dx * dx + dy * dy)
			if(d > reach) continue
			var/at = O.len + 1
			for(var/k = 1, k <= O.len, k++)
				var/list/o = O[k]
				if(o[3] > d)
					at = k
					break
			O.Insert(at, null)
			O[at] = list(dx, dy, d)
	_hd2d_fog_reach_cache["[reach]"] = O
	return O

proc/_Hd2dFogWaterMap(z, x0, y0, w, h)
	var/list/W = new(w * h)
	for(var/j = 0, j < h, j++)
		var/ty = y0 + j
		if(ty < 1 || ty > world.maxy) continue
		for(var/i = 0, i < w, i++)
			var/tx = x0 + i
			if(tx < 1 || tx > world.maxx) continue
			var/turf/WT = locate(tx, ty, z)
			if(GfxIsWaterSurface(WT) && AmbientAllowed(WT, "water_fog")) W[j * w + i + 1] = 1
	return W

proc/_Hd2dFogWaterDist(list/W, list/O, w, i, j)
	for(var/list/o in O)
		if(W[(j + o[2]) * w + i + o[1] + 1]) return o[3]
	return 99

proc/_Hd2dFogLattice(xa, ya, z)
	return ((xa * 131 + ya * 317 + z * 53 + (xa * ya) % 89) % 997) / 997

proc/_Hd2dFogValueNoise(x, y, z)
	var/gx = x / 3
	var/gy = y / 3
	var/x0 = floor(gx)
	var/y0 = floor(gy)
	var/fx = gx - x0
	var/fy = gy - y0
	fx = fx * fx * (3 - 2 * fx)
	fy = fy * fy * (3 - 2 * fy)
	var/a = _Hd2dFogLattice(x0, y0, z)
	var/b = _Hd2dFogLattice(x0 + 1, y0, z)
	var/c = _Hd2dFogLattice(x0, y0 + 1, z)
	var/d = _Hd2dFogLattice(x0 + 1, y0 + 1, z)
	return (a + (b - a) * fx) + ((c + (d - c) * fx) - (a + (b - a) * fx)) * fy

proc/_Hd2dFogTileDensity(turf/T, list/W, list/O, w, i, j)
	if(!T || T.density || T.Lava) return 0
	var/area/A = T.loc
	if(!A) return 0
	var/list/MP = Hd2dMistProfile(A)
	if(!MP || MP[1] <= 0) return 0
	if(IsLightOccluder(T) || GfxElevationAt(T) > 0) return 0
	var/base = 0
	if(W[j * w + i + 1])
		base = 0.5
	else
		var/d = _Hd2dFogWaterDist(W, O, w, i, j)
		if(d <= 1) base = 1
		else if(d <= 2) base = 0.75
		else if(d <= 3) base = 0.45
		else if(d <= glob.FOG_SHORE_REACH) base = 0.2
	base *= max(0, 1.5 * _Hd2dFogValueNoise(T.x, T.y, T.z) - 0.2) * glob.FOG_DENSITY_SCALE
	if(MP[3] && AmbientAllowed(T, "inland_fog")) base = max(base, glob.FOG_EVERYWHERE_FLOOR)
	return base

proc/Hd2dFogGrid(z, cx, cy)
	var/key = "[z]:[cx]:[cy]"
	var/list/G = _hd2d_fog_grids[key]
	if(G && world.time - _hd2d_fog_grids_at[key] < 3000) return G
	var/n = HD2D_FOG_GRID
	var/list/raw = new(n * n)
	var/bx = cx * HD2D_CHUNK + 1 - HD2D_FOG_MARGIN
	var/by = cy * HD2D_CHUNK + 1 - HD2D_FOG_MARGIN
	var/r = ceil(glob.FOG_SHORE_REACH)
	var/w = n + 2 * r
	var/list/W = _Hd2dFogWaterMap(z, bx - r, by - r, w, w)
	var/list/O = _Hd2dFogReachOffsets(glob.FOG_SHORE_REACH)
	var/list/WG = new(n * n)
	for(var/j = 0, j < n, j++)
		for(var/i = 0, i < n, i++)
			var/turf/T = locate(clamp(bx + i, 1, world.maxx), clamp(by + j, 1, world.maxy), z)
			if(!T)
				raw[j * n + i + 1] = 0
				WG[j * n + i + 1] = 0
				continue
			raw[j * n + i + 1] = _Hd2dFogTileDensity(T, W, O, w, T.x - (bx - r), T.y - (by - r))
			WG[j * n + i + 1] = W[(T.y - (by - r)) * w + T.x - (bx - r) + 1] ? 1 : 0
		if(world.tick_usage >= 60) sleep(world.tick_lag)
	_hd2d_fog_water_grids[key] = WG
	G = new(n * n)
	var/peak = 0
	for(var/k = 1, k <= n * n, k++)
		var/v = clamp(raw[k] * 1.25, 0, 1)
		G[k] = v
		peak = max(peak, v)
	G += peak
	_hd2d_fog_grid_sigs[key] = Hd2dFogGridSig(G)
	_hd2d_fog_grids[key] = G
	_hd2d_fog_grids_at[key] = world.time
	return G

proc/Hd2dFogChunkInvalidate(turf/T)
	if(!T) return
	var/reach = HD2D_FOG_MARGIN + ceil(glob.FOG_SHORE_REACH)
	for(var/cy = floor((max(1, T.y - reach) - 1) / HD2D_CHUNK), cy <= floor((min(world.maxy, T.y + reach) - 1) / HD2D_CHUNK), cy++)
		for(var/cx = floor((max(1, T.x - reach) - 1) / HD2D_CHUNK), cx <= floor((min(world.maxx, T.x + reach) - 1) / HD2D_CHUNK), cx++)
			var/key = "[T.z]:[cx]:[cy]"
			_hd2d_fog_grids -= key
			_hd2d_fog_grids_at -= key
			_hd2d_fog_grid_sigs -= key
			_hd2d_fog_water_grids -= key

proc/Hd2dFogClearCaches()
	_hd2d_fog_grids.Cut()
	_hd2d_fog_grids_at.Cut()
	_hd2d_fog_grid_sigs.Cut()
	_hd2d_fog_water_grids.Cut()
	_hd2d_fog_dens_icons.Cut()

proc/_Hd2dFogPrune()
	for(var/key in _hd2d_fog_grids_at.Copy())
		if(_hd2d_fog_live[key]) continue
		if(world.time - _hd2d_fog_grids_at[key] < 3000) continue
		_hd2d_fog_grids -= key
		_hd2d_fog_grids_at -= key
		_hd2d_fog_grid_sigs -= key
		_hd2d_fog_water_grids -= key
	if(_hd2d_fog_dens_icons.len <= 64) return
	var/list/keep = list()
	for(var/key in _hd2d_fog_live)
		var/obj/hd2d_fog_field/F = _hd2d_fog_live[key]
		if(F && F.sig) keep[F.sig] = 1
		if(F && F.wsig) keep[F.wsig] = 1
	for(var/sig in _hd2d_fog_dens_icons.Copy())
		if(!keep[sig]) _hd2d_fog_dens_icons -= sig

proc/Hd2dFogGridSig(list/G)
	var/n = HD2D_FOG_GRID
	. = ""
	for(var/k = 1, k <= n * n, k++)
		. += ascii2text(65 + round(G[k] * 25))

proc/_Hd2dFogDensIcon(list/G, sig)
	var/n = HD2D_FOG_GRID
	var/icon/I = _hd2d_fog_dens_icons[sig]
	if(I) return I
	I = icon('Icons/CharacterRig/blank.dmi')
	I.Scale(n, n)
	for(var/j = 0, j < n, j++)
		for(var/i = 0, i < n, i++)
			var/g = round(G[j * n + i + 1] * 255)
			I.DrawBox(rgb(g, g, g, 255), i + 1, j + 1)
	_hd2d_fog_dens_icons[sig] = I
	return I

proc/_Hd2dFogMatrix(col)
	var/list/c = _FxRGB(col)
	if(!c) c = list(238, 243, 246)
	var/tr = c[1] / 255 * 0.78
	var/tg = c[2] / 255 * 0.78
	var/tb = c[3] / 255 * 0.78
	var/k = glob.FOG_GAIN
	var/cut = glob.FOG_CUT
	return list(tr * 0.7, tg * 0.7, tb * 0.7, k, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, tr * 0.5, tg * 0.5, tb * 0.5, -cut)

proc/_Hd2dFogNight()
	var/list/W = PerditionGradeHourWeights(DnPhase(), 0)
	if(!W) return 0
	return clamp(W["night"] + W["moon"] + W["dusk"] * glob.FOG_DUSK_SHARE, 0, 1)

proc/_Hd2dFogApplyLook(obj/hd2d_fog_field/F, turf/T)
	var/list/L = Hd2dMistLookAt(T)
	var/wn = _Hd2dFogNight()
	var/a = clamp(L[1] / max(1, glob.MIST_ALPHA) * glob.FOG_STRENGTH, 0, 1) * (1 - glob.FOG_NIGHT_THIN * wn)
	var/list/c = _FxRGB(L[2])
	if(!c) c = list(238, 243, 246)
	var/list/amb = LightAmbientRGB(T)
	var/list/M = _Hd2dFogMatrix(rgb(round(c[1] * amb[1] / 255), round(c[2] * amb[2] / 255), round(c[3] * amb[3] / 255)))
	if(F.water)
		var/wg = round(clamp(glob.FOG_NIGHT_WATER * wn, 0, 1) * 255)
		F.water.color = rgb(wg, wg, wg)
	var/cpx = Hd2dFogChunkPx()
	var/off = cpx / 2 - world.icon_size / 2
	F.filters = null
	F.filters += filter(type = "color", color = M)
	F.filters += filter(type = "alpha", icon = HD2D_FOG_CROP, x = off, y = off)
	F.alpha = round(clamp(a * glob.FOG_FIELD_ALPHA, 0, 1) * 255)
	if(F.veil)
		var/obj/hd2d_fog_field/V = F.veil
		V.filters = null
		V.filters += filter(type = "color", color = M)
		V.filters += filter(type = "blur", size = 3)
		V.filters += filter(type = "alpha", icon = HD2D_FOG_CROP, x = off, y = off)
		V.alpha = round(clamp(a * glob.FOG_VEIL_ALPHA, 0, 1) * 255)

proc/_Hd2dFogEnsure(z, cx, cy)
	var/key = "[z]:[cx]:[cy]"
	var/list/G = Hd2dFogGrid(z, cx, cy)
	var/obj/hd2d_fog_field/F = _hd2d_fog_live[key]
	if(G[G.len] < 0.05)
		if(F) _Hd2dFogRelease(F)
		return null
	var/turf/O = locate(cx * HD2D_CHUNK + 1, cy * HD2D_CHUNK + 1, z)
	if(!O) return null
	var/sig = _hd2d_fog_grid_sigs[key]
	if(F && F.sig == sig) return F
	var/icon/DI = _Hd2dFogDensIcon(G, sig)
	if(!F)
		F = new
		F.veil = new
		F.veil.plane = FOG_VEIL_PLANE
		F.veil.layer = HD2D_FOG_VEIL_LAYER
		F.veil.pixel_y = glob.FOG_VEIL_LIFT
		F.dens = new
		F.fkey = key
		_hd2d_fog_live[key] = F
		VisibleTilesRequest(z, cx, cy, "fog")
	var/obj/hd2d_fog_layer/D = F.dens
	var/n = HD2D_FOG_GRID
	var/cpx = Hd2dFogChunkPx()
	D.icon = DI
	D.layer = HD2D_FOG_LAYER
	D.blend_mode = BLEND_DEFAULT
	var/g = round(clamp(glob.FOG_W_DENSITY, 0, 1) * 255)
	D.color = rgb(g, g, g)
	D.pixel_x = cpx / 2 - n / 2
	D.pixel_y = cpx / 2 - n / 2
	D.transform = matrix(world.icon_size, 0, 0, 0, world.icon_size, 0)
	D.filters = filter(type = "blur", size = 1)
	if(!F.water) F.water = new
	var/obj/hd2d_fog_layer/R = F.water
	var/list/WG = _hd2d_fog_water_grids[key]
	F.wsig = "w" + (WG ? Hd2dFogGridSig(WG) : "")
	R.icon = WG ? _Hd2dFogDensIcon(WG, F.wsig) : null
	R.layer = HD2D_FOG_LAYER + 0.009
	R.blend_mode = BLEND_SUBTRACT
	R.pixel_x = D.pixel_x
	R.pixel_y = D.pixel_y
	R.transform = D.transform
	R.filters = filter(type = "blur", size = 1)
	F.sig = sig
	F.vis_contents.Cut()
	F.veil.vis_contents.Cut()
	F.vis_contents += D
	F.veil.vis_contents += D
	for(var/obj/hd2d_fog_layer/NL in _Hd2dFogNoise())
		F.vis_contents += NL
		F.veil.vis_contents += NL
	F.vis_contents += R
	F.veil.vis_contents += R
	F.loc = O
	F.veil.loc = O
	_Hd2dFogApplyLook(F, locate(O.x + HD2D_CHUNK / 2, O.y + HD2D_CHUNK / 2, z) || O)
	F.obj_sig = null
	return F

proc/_Hd2dFogRelease(obj/hd2d_fog_field/F)
	if(!F) return
	_hd2d_fog_live -= F.fkey
	var/list/kp = splittext(F.fkey, ":")
	if(kp.len == 3) VisibleTilesRelease(text2num(kp[1]), text2num(kp[2]), text2num(kp[3]), "fog")
	F.vis_contents.Cut()
	F.loc = null
	if(F.veil)
		F.veil.vis_contents.Cut()
		F.veil.loc = null

proc/Hd2dFogAlphaAt(turf/T)
	if(!T) return 0
	var/cx = floor((T.x - 1) / HD2D_CHUNK)
	var/cy = floor((T.y - 1) / HD2D_CHUNK)
	if(!_hd2d_fog_live["[T.z]:[cx]:[cy]"]) return 0
	var/list/G = Hd2dFogGrid(T.z, cx, cy)
	var/i = T.x - (cx * HD2D_CHUNK + 1 - HD2D_FOG_MARGIN)
	var/j = T.y - (cy * HD2D_CHUNK + 1 - HD2D_FOG_MARGIN)
	var/s = G[j * HD2D_FOG_GRID + i + 1]
	var/r = glob.FOG_W_DENSITY * s + 0.5 * (glob.FOG_W_BODY + glob.FOG_W_WISP + glob.FOG_W_PATCH)
	var/list/L = Hd2dMistLookAt(T)
	return clamp(glob.FOG_GAIN * r - glob.FOG_CUT, 0, 1) * clamp(L[1] / max(1, glob.MIST_ALPHA) * glob.FOG_STRENGTH, 0, 1) * (1 - glob.FOG_NIGHT_THIN * _Hd2dFogNight())

proc/_Hd2dFogBodyAlpha(turf/T)
	var/wn = _Hd2dFogNight()
	var/a = Hd2dFogAlphaAt(T) / max(0.05, 1 - glob.FOG_NIGHT_THIN * wn)
	if(GfxIsWaterSurface(T)) a *= 1 - wn
	return clamp(a, 0, 1)

proc/_Hd2dFogHue(col, turf/T)
	var/list/c = _FxRGB(col)
	var/list/amb = LightAmbientRGB(T)
	if(!c || !amb) return col
	var/m = max(1, amb[1], amb[2], amb[3])
	return rgb(round(c[1] * amb[1] / m), round(c[2] * amb[2] / m), round(c[3] * amb[3] / m))

proc/_Hd2dFogWadeColor(col, a, wn)
	var/list/c = _FxRGB(col)
	if(!c) c = list(238, 243, 246)
	var/br = (1 + (glob.FOG_WADE_NIGHT_BRIGHT - 1) * wn) / 255
	return list(0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, a, c[1] * br, c[2] * br, c[3] * br, 0)

proc/_Hd2dFogWadeSet(atom/movable/A, a, moving = 0, col = "#eef3f6")
	if(!A) return 0
	var/obj/hd2d_fog_wade/W = A.hd2d_fog_wade_obj
	if(a <= 0.02)
		if(W)
			A.vis_contents -= W
			A.hd2d_fog_wade_obj = null
			_hd2d_fog_wade_objs -= W
		_Hd2dFogPocket(A, 0)
		return 0
	var/h = SurfaceIconHeight(A)
	var/turf/T = GfxGroundTurf(A)
	var/la = _Hd2dFogBodyAlpha(T)
	if(!W)
		W = new
		W.t0 = world.time
		W.fill = round(min(h, 64) * glob.FOG_WADE_LOW)
		A.vis_contents += W
		A.hd2d_fog_wade_obj = W
		_hd2d_fog_wade_objs[W] = 1
	var/fill = round(min(h, 64) * (glob.FOG_WADE_LOW + (glob.FOG_WADE_HIGH - glob.FOG_WADE_LOW) * la) * (moving ? glob.FOG_WADE_MOVING : 1))
	var/step = moving ? 4 : 2
	var/next = W.fill + clamp(fill - W.fill, -step, step)
	var/wn = _Hd2dFogNight()
	var/cap = glob.FOG_WADE_MAX + (glob.FOG_WADE_NIGHT_MAX - glob.FOG_WADE_MAX) * wn
	var/want = round(clamp(la * glob.FOG_WADE_GAIN, 0, cap) * 255)
	var/hue = _Hd2dFogHue(col, T)
	if(next != W.fill || W.col != hue || abs(want - W.want_alpha) >= 3)
		W.fill = next
		W.col = hue
		W.want_alpha = want
		_Hd2dFogWadeMask(W, h, wn)
	return 1

proc/_Hd2dFogWadeMask(obj/hd2d_fog_wade/W, h, wn)
	var/speed = max(1, glob.FOG_WADE_DRIFT)
	var/x0 = -64 + round((world.time - W.t0) * speed / 10) % 128
	var/period = round(1280 / speed)
	W.filters = null
	W.filters += filter(type = "color", color = _Hd2dFogWadeColor(W.col, max(0, W.want_alpha) / 255, wn))
	W.filters += filter(type = "alpha", icon = HD2D_FOG_LEG_MASK, x = x0, y = W.fill - h / 2)
	animate(_hd2d_fog_chain_cut, pixel_x = 0, time = 0)
	animate(W.filters[2], x = x0 + 128, time = period, loop = -1)
	animate(x = x0, time = 0)

proc/_Hd2dFogArt(obj/O)
	var/key = "[O.icon]|[O.icon_state]|[O.dir]"
	var/list/R = _hd2d_fog_art[key]
	if(R) return R
	var/icon/I = icon(O.icon, O.icon_state, O.dir, 1)
	if(!I || !I.Width()) I = icon(O.icon, O.icon_state)
	var/w = I ? I.Width() : world.icon_size
	var/h = I ? I.Height() : world.icon_size
	var/bottom = -1
	var/top = -1
	if(I)
		for(var/y = 1, y <= h && bottom < 0, y++)
			for(var/x = 1, x <= w, x++)
				if(_Hd2dFogSolid(I.GetPixel(x, y)))
					bottom = y - 1
					break
		for(var/y = h, y >= 1 && top < 0, y--)
			for(var/x = 1, x <= w, x++)
				if(_Hd2dFogSolid(I.GetPixel(x, y)))
					top = y - 1
					break
	if(bottom < 0) bottom = 0
	if(top < bottom) top = h - 1
	R = list(bottom, top, h, I)
	_hd2d_fog_art[key] = R
	return R

proc/_Hd2dFogSolid(c)
	if(!c) return 0
	if(length(c) < 9) return 1
	return text2num(copytext(c, 8, 10), 16) >= 128

proc/_Hd2dFogObjectWants(obj/P)
	if(!P.icon || P.gfx_transient_visual || P.invisibility || ismob(P)) return 0
	if(istype(P, /obj/hd2d_fog_wade) || istype(P, /obj/hd2d_fog_field) || istype(P, /obj/hd2d_fog_mask) || istype(P, /obj/Items)) return 0
	if(istype(P, /obj/Map48Above) || P.blend_mode == BLEND_ADD || P.layer >= MOB_LAYER + 1) return 0
	var/pr = SurfaceProfileOf(P)
	var/auto_flat = pr == "ground_flat" && !P.surface_profile && !istype(P, /obj/Map48Flat)
	if(!auto_flat && (pr in list("floor", "ground_flat", "flat_decal", "wall_decor", "wall_mounted", "cliff_cover", "water", "canopy"))) return 0
	if(pr == "tree" || pr == "foliage") return 1
	if(_GfxMapStanding(P) || P.density) return 1
	if(pr == "light_source" || pr == "emissive_hazard") return 0
	var/list/R = _Hd2dFogArt(P)
	return (R[2] - R[1] + 1) >= (auto_flat ? 24 : glob.FOG_BASE_MIN_ART)

proc/_Hd2dFogDropMasks(obj/P)
	if(P.hd2d_fog_base)
		P.vis_contents -= P.hd2d_fog_base
		P.hd2d_fog_base = null
	if(P.hd2d_fog_ground)
		P.vis_contents -= P.hd2d_fog_ground
		P.hd2d_fog_ground = null
	if(P.hd2d_fog_cut)
		P.vis_contents -= P.hd2d_fog_cut
		P.hd2d_fog_cut = null
	_hd2d_fog_objects -= P

proc/_Hd2dFogBaseMask(arth)
	if(arth < 48) return HD2D_FOG_BASE_MASK_S
	if(arth < 120) return HD2D_FOG_BASE_MASK_M
	return HD2D_FOG_BASE_MASK_L

proc/_Hd2dFogObjectSet(obj/P, a)
	if(a <= 0.02)
		_Hd2dFogDropMasks(P)
		return
	var/list/R = _Hd2dFogArt(P)
	var/icon/art = R[4]
	if(!art)
		_Hd2dFogDropMasks(P)
		return
	var/arth = max(1, R[2] - R[1] + 1)
	var/h = R[3]
	var/fill = round(R[1] + arth * (glob.FOG_BASE_LOW + (glob.FOG_BASE_HIGH - glob.FOG_BASE_LOW) * clamp(a, 0, 1)))
	_hd2d_fog_objects[P] = 1
	var/obj/hd2d_fog_mask/B = P.hd2d_fog_base
	if(!B)
		B = new
		B.plane = FOG_BASE_PLANE
		B.t0 = world.time - rand(0, 100)
		P.vis_contents += B
		P.hd2d_fog_base = B
	if(B.fill != fill)
		B.fill = fill
		var/speed = max(1, glob.FOG_WADE_DRIFT)
		var/x0 = -64 + round((world.time - B.t0) * speed / 10) % 128
		B.filters = null
		B.filters += filter(type = "color", color = list(0, 0, 0, 12, 0, 0, 0, 23.6, 0, 0, 0, 4.4, 0, 0, 0, 20, 1, 1, 1, -14))
		B.filters += filter(type = "alpha", icon = art)
		B.filters += filter(type = "alpha", icon = _Hd2dFogBaseMask(arth), x = x0, y = fill - h / 2)
		animate(_hd2d_fog_chain_cut, pixel_x = 0, time = 0)
		animate(B.filters[3], x = x0 + 128, time = round(1280 / speed), loop = -1)
		animate(x = x0, time = 0)
	if(!P.hd2d_fog_ground)
		var/obj/hd2d_fog_mask/G = new
		G.plane = FOG_BASE_PLANE
		G.filters += filter(type = "color", color = list(0, 0, 0, -12, 0, 0, 0, -23.6, 0, 0, 0, -4.4, 0, 0, 0, -20, 1, 1, 1, 15))
		G.filters += filter(type = "alpha", icon = art)
		P.vis_contents += G
		P.hd2d_fog_ground = G
	if(P.perdition_mask && (P.perdition_mask in P.vis_contents))
		if(P.hd2d_fog_cut)
			P.vis_contents -= P.hd2d_fog_cut
			P.hd2d_fog_cut = null
		return
	if(!P.hd2d_fog_cut)
		var/obj/hd2d_fog_mask/K = new
		K.plane = FOG_CUT_PLANE
		K.filters = filter(type = "color", color = list(0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 0))
		P.vis_contents += K
		P.hd2d_fog_cut = K

proc/_Hd2dFogObjectsChunk(obj/hd2d_fog_field/F)
	var/list/kp = splittext(F.fkey, ":")
	var/z = text2num(kp[1])
	var/cx = text2num(kp[2])
	var/cy = text2num(kp[3])
	for(var/ty = cy * HD2D_CHUNK + 1, ty <= min(world.maxy, cy * HD2D_CHUNK + HD2D_CHUNK), ty++)
		for(var/tx = cx * HD2D_CHUNK + 1, tx <= min(world.maxx, cx * HD2D_CHUNK + HD2D_CHUNK), tx++)
			var/turf/T = locate(tx, ty, z)
			if(!T) continue
			_Hd2dFogRockSet(T)
			var/a = -1
			for(var/obj/P in T)
				if(!_Hd2dFogObjectWants(P)) continue
				if(a < 0) a = _Hd2dFogBodyAlpha(T)
				_Hd2dFogObjectSet(P, a)
	F.obj_at = world.time

proc/_Hd2dFogObjectsPass()
	for(var/key in _hd2d_fog_live)
		var/obj/hd2d_fog_field/F = _hd2d_fog_live[key]
		if(!F || !F.loc) continue
		var/sig = "[F.sig]:[_hd2d_atmos_look_serial]"
		if(F.obj_sig == sig && world.time - F.obj_at < 100) continue
		F.obj_sig = sig
		_Hd2dFogObjectsChunk(F)
	var/list/keep = list()
	for(var/obj/P in _hd2d_fog_objects.Copy())
		var/turf/PT = get_turf(P)
		if(!PT || !_hd2d_fog_live["[PT.z]:[floor((PT.x - 1) / HD2D_CHUNK)]:[floor((PT.y - 1) / HD2D_CHUNK)]"])
			_Hd2dFogDropMasks(P)
			continue
		keep[P] = 1
	_hd2d_fog_objects = keep
	_Hd2dFogRockPrune()

proc/_Hd2dFogRockKey(turf/T)
	var/f = "[T.icon]"
	var/i = findtext(f, "Map48/")
	if(!i || !findtext(f, "/A5.dmi")) return null
	var/pr = SurfaceProfileOf(T)
	if(pr != "edge_tile" && pr != "wall") return null
	var/list/p = splittext(copytext(f, i + 6), "/")
	if(p.len < 3) return null
	var/key = "[p[1]]_[p[2]]_[T.icon_state]"
	return _hd2d_fog_rock_states[key] ? key : null

proc/_Hd2dFogRockSet(turf/T)
	if(!_hd2d_fog_rock_states.len || _hd2d_fog_rock_turfs[T]) return
	var/key = _Hd2dFogRockKey(T)
	if(!key) return
	var/obj/hd2d_fog_rock/K = _hd2d_fog_rock_masks[key]
	if(!K)
		K = new
		K.icon_state = key
		_hd2d_fog_rock_masks[key] = K
	T.vis_contents += K
	_hd2d_fog_rock_turfs[T] = K

proc/_Hd2dFogRockPrune()
	for(var/turf/T in _hd2d_fog_rock_turfs.Copy())
		if(_hd2d_fog_live["[T.z]:[floor((T.x - 1) / HD2D_CHUNK)]:[floor((T.y - 1) / HD2D_CHUNK)]"]) continue
		T.vis_contents -= _hd2d_fog_rock_turfs[T]
		_hd2d_fog_rock_turfs -= T

proc/Hd2dFogWade(atom/movable/A, a, moving = 0, col = "#eef3f6")
	if(_Hd2dFogWadeSet(A, a, moving, col))
		_hd2d_fog_wading[A] = 1
		_Hd2dFogPocket(A, moving ? 2 : 1)
	else
		_hd2d_fog_wading -= A
		A.hd2d_fog_wake_last = null

proc/_Hd2dFogPocket(atom/movable/A, state)
	var/obj/hd2d_fog_wake_pocket/P = A.hd2d_fog_pocket
	if(!state)
		if(P)
			A.vis_contents -= P
			A.hd2d_fog_pocket = null
		return
	if(!P)
		P = new
		A.vis_contents += P
		A.hd2d_fog_pocket = P
	var/want = state > 1 ? round(255 * glob.FOG_WAKE_POCKET_ALPHA) : 0
	if(P.shown == want) return
	P.shown = want
	animate(P, alpha = want, time = want ? 3 : 30, easing = SINE_EASING)

proc/_Hd2dFogWakeBoot()
	spawn(130)
		_Hd2dFogWakeLoop()
	return 1

proc/_Hd2dFogWakeLoop()
	set waitfor = 0
	set background = 1
	while(1)
		if(glob)
			if(_hd2d_fog_wake_live.len) _Hd2dFogWakeExpire()
			if(glob.MIST_POOLS && _hd2d_fog_wading.len && world.tick_usage < 85)
				for(var/atom/movable/A in _hd2d_fog_wading)
					_Hd2dFogWakeStep(A)
		sleep(max(1, glob ? glob.FOG_WAKE_TICK : 2))

proc/_Hd2dFogWakeExpire()
	for(var/obj/hd2d_fog_wake_stamp/S in _hd2d_fog_wake_live.Copy())
		if(world.time < S.until) continue
		_hd2d_fog_wake_live -= S
		S.loc = null
		_hd2d_fog_wake_pool += S

proc/_Hd2dFogWakeStep(atom/movable/A)
	if(!A || !A.z) return
	var/x = GfxWorldPixelCenterX(A)
	var/y = GfxWorldPixelCenterY(A) - 12
	var/list/last = A.hd2d_fog_wake_last
	if(!last || last[3] != A.z)
		A.hd2d_fog_wake_last = list(x, y, A.z, 0)
		return
	var/dx = x - last[1]
	var/dy = y - last[2]
	var/d = sqrt(dx * dx + dy * dy)
	if(d < 10)
		if(world.time - A.hd2d_fog_wade_moved > 6) _Hd2dFogPocket(A, 1)
		return
	if(d > world.icon_size * 3)
		A.hd2d_fog_wake_last = list(x, y, A.z, 0)
		return
	A.hd2d_fog_wade_moved = world.time
	_Hd2dFogPocket(A, 2)
	_Hd2dFogWakeTrail(A.z, (x + last[1]) / 2, (y + last[2]) / 2, dx, dy, d)
	last[4] += d
	if(last[4] >= world.icon_size * 0.75)
		last[4] = 0
		_Hd2dFogWakeEddies(A.z, last[1], last[2], dx / d, dy / d)
	last[1] = x
	last[2] = y

proc/_Hd2dFogWakeStamp(z, px, py, ic, w, h, pl)
	if(_hd2d_fog_wake_live.len >= glob.FOG_WAKE_CAP) return null
	var/IS = world.icon_size
	var/tx = floor(px / IS) + 1
	var/ty = floor(py / IS) + 1
	if(tx < 1 || ty < 1 || tx > world.maxx || ty > world.maxy) return null
	var/turf/T = locate(tx, ty, z)
	if(!T) return null
	var/obj/hd2d_fog_wake_stamp/S
	if(_hd2d_fog_wake_pool.len)
		S = _hd2d_fog_wake_pool[_hd2d_fog_wake_pool.len]
		_hd2d_fog_wake_pool.len--
	else
		S = new
	S.plane = pl
	S.icon = ic
	S.pixel_x = round(px - (tx - 1) * IS - w / 2)
	S.pixel_y = round(py - (ty - 1) * IS - h / 2)
	S.loc = T
	_hd2d_fog_wake_live += S
	return S

proc/_Hd2dFogWakeTrail(z, px, py, dx, dy, d)
	var/j = rand(-4, 4)
	var/obj/hd2d_fog_wake_stamp/S = _Hd2dFogWakeStamp(z, px - dy / d * j, py + dx / d * j * 0.6, pick(HD2D_FOG_WAKE_TRAIL1, HD2D_FOG_WAKE_TRAIL2, HD2D_FOG_WAKE_TRAIL3), 64, 48, FOG_WAKE_PLANE)
	if(!S) return
	var/ang = arctan(dx, dy) + rand(-6, 6)
	var/sx = max(0.8, (d + 12) / 42) * (prob(50) ? -1 : 1)
	var/w = rand(85, 120) / 100 * (prob(50) ? -1 : 1)
	var/matrix/M0 = matrix()
	M0.Scale(sx, w)
	M0.Turn(-ang)
	var/matrix/M1 = matrix()
	M1.Scale(sx * (1 + glob.FOG_WAKE_END_L), w * glob.FOG_WAKE_END_W)
	M1.Turn(-ang)
	var/life = max(4, glob.FOG_WAKE_LIFE)
	M1.Translate(glob.FOG_WAKE_DRIFT_X * life / 10, glob.FOG_WAKE_DRIFT_Y * life / 10)
	var/a0 = round(255 * glob.FOG_WAKE_ALPHA)
	S.transform = M0
	S.alpha = a0
	S.until = world.time + life + 1
	animate(S, transform = M1, time = life)
	var/hold = round(life * clamp(glob.FOG_WAKE_HOLD, 0, 0.9))
	animate(S, alpha = a0, time = max(1, hold), flags = ANIMATION_PARALLEL)
	animate(alpha = 0, time = life - hold, easing = SINE_EASING)

proc/_Hd2dFogWakeEddies(z, px, py, ux, uy)
	var/life = max(4, round(glob.FOG_WAKE_LIFE * 0.75))
	for(var/side in list(-1, 1))
		var/ox = px - uy * side * 13
		var/oy = py + ux * side * 8
		var/obj/hd2d_fog_wake_stamp/S = _Hd2dFogWakeStamp(z, ox, oy, side > 0 ? HD2D_FOG_WAKE_EDDY_CW : HD2D_FOG_WAKE_EDDY_CCW, 48, 48, FOG_SWIRL_PLANE)
		if(!S) return
		var/k = glob.FOG_WAKE_EDDY_SCALE
		S.transform = matrix(0.6 * k, 0, 0, 0, 0.42 * k, 0)
		S.alpha = 255
		S.until = world.time + life + 1
		animate(S, transform = matrix(1.35 * k, 0, glob.FOG_WAKE_DRIFT_X * life / 10, 0, 0.95 * k, glob.FOG_WAKE_DRIFT_Y * life / 10), alpha = 0, time = life, easing = SINE_EASING | EASE_OUT)

proc/_Hd2dFogSweep()
	_hd2d_fog_epoch++
	var/on = glob.MIST_POOLS && HD2D_FOG_ART
	var/relook = _hd2d_fog_looked != _hd2d_atmos_look_serial
	_hd2d_fog_looked = _hd2d_atmos_look_serial
	var/list/want = list()
	if(on)
		for(var/mob/Players/P in players)
			var/client/C = P.client
			if(!C) continue
			var/atom/anchor = GfxViewAnchor(C)
			var/turf/center = anchor ? get_turf(anchor) : null
			if(!center) continue
			var/list/dims = GfxCameraViewTiles(C)
			var/hw = round(dims[1] / 2) + 2
			var/hh = round(dims[2] / 2) + 2
			for(var/cy = floor((max(1, center.y - hh) - 1) / HD2D_CHUNK), cy <= floor((min(world.maxy, center.y + hh) - 1) / HD2D_CHUNK), cy++)
				for(var/cx = floor((max(1, center.x - hw) - 1) / HD2D_CHUNK), cx <= floor((min(world.maxx, center.x + hw) - 1) / HD2D_CHUNK), cx++)
					want["[center.z]:[cx]:[cy]"] = list(center.z, cx, cy)
	for(var/k in want)
		var/list/w = want[k]
		var/obj/hd2d_fog_field/F = _Hd2dFogEnsure(w[1], w[2], w[3])
		if(F)
			F.mark = _hd2d_fog_epoch
			if(relook)
				_Hd2dFogApplyLook(F, locate(F.loc.x + HD2D_CHUNK / 2, F.loc.y + HD2D_CHUNK / 2, F.loc.z) || F.loc)
	for(var/k in _hd2d_fog_live.Copy())
		var/obj/hd2d_fog_field/F = _hd2d_fog_live[k]
		if(!F || F.mark != _hd2d_fog_epoch) _Hd2dFogRelease(F)
	if(HD2D_FOG_BASE_ART && (on || _hd2d_fog_objects.len || _hd2d_fog_rock_turfs.len)) _Hd2dFogObjectsPass()
	var/list/seen = list()
	if(on)
		for(var/mob/Players/P in players)
			if(!P.client) continue
			for(var/mob/M in range(12, P))
				if(seen[M] || !M.icon) continue
				seen[M] = 1
				var/turf/T = GfxGroundTurf(M)
				var/pos = "[M.x]:[M.y]:[M.step_x]:[M.step_y]:[M.z]"
				if(M.hd2d_fog_wade_pos != pos)
					M.hd2d_fog_wade_pos = pos
					M.hd2d_fog_wade_moved = world.time
				var/a = M.Flying ? 0 : Hd2dFogAlphaAt(T)
				var/col = "#eef3f6"
				if(a > 0.02)
					var/list/L = Hd2dMistLookAt(T)
					if(L && L[2]) col = L[2]
				Hd2dFogWade(M, a, world.time - M.hd2d_fog_wade_moved <= 6, col)
	for(var/atom/movable/A in _hd2d_fog_wading.Copy())
		if(!seen[A]) Hd2dFogWade(A, 0)
	if(_hd2d_fog_epoch % 120 == 0) _Hd2dFogPrune()
	var/active = on && _hd2d_fog_live.len > 0
	_Hd2dFogStandingWant(active)
	for(var/mob/Players/P in players)
		if(P.client) _Hd2dFogClient(P.client, active)

proc/_Hd2dFogStandingWant(want)
	if(_hd2d_fog_standing_wanted == want) return
	_hd2d_fog_standing_wanted = want
	PerditionStandingWant("fog", want)

proc/_Hd2dFogHasStanding(client/C)
	for(var/atom/movable/M in C.screen)
		if(M.render_target == "*perditionstanding") return 1
	return 0

proc/_Hd2dFogClient(client/C, on)
	if(!on)
		_Hd2dFogWadeHide(C, 0)
		if(C.hd2d_fog_screen)
			C.screen -= C.hd2d_fog_screen
			C.hd2d_fog_screen = null
			C.hd2d_fog_fsig = null
		return
	VisibleTilesClient(C)
	var/show = GfxQualityRank(C) >= GFX_QUALITY_MEDIUM
	_Hd2dFogWadeHide(C, !show)
	if(C.hd2d_fog_screen && C.hd2d_fog_shown != show)
		C.screen -= C.hd2d_fog_screen
		C.hd2d_fog_screen = null
	if(!C.hd2d_fog_screen)
		C.hd2d_fog_screen = list(new /obj/hd2d_fog_master/field, new /obj/hd2d_fog_master/veil, new /obj/hd2d_fog_master/wake, new /obj/hd2d_fog_master/swirl, new /obj/hd2d_fog_master/base, new /obj/hd2d_fog_master/cut)
		if(show) C.hd2d_fog_screen += list(new /obj/hd2d_fog_relay/field, new /obj/hd2d_fog_relay/veil, new /obj/hd2d_fog_relay/base, new /obj/hd2d_fog_relay/veilbase)
		C.screen += C.hd2d_fog_screen
		C.hd2d_fog_shown = show
		C.hd2d_fog_fsig = null
		C.hd2d_fog_parallax = 0
	if(C.hd2d_fog_parallax != glob.FOG_VEIL_PARALLAX)
		C.hd2d_fog_parallax = glob.FOG_VEIL_PARALLAX
		var/obj/hd2d_fog_master/veil/MV = locate() in C.hd2d_fog_screen
		if(MV) MV.transform = matrix(glob.FOG_VEIL_PARALLAX, 0, 0, 0, glob.FOG_VEIL_PARALLAX, 0)
	var/standing = _Hd2dFogHasStanding(C)
	var/fsig = "[standing]:[glob.FOG_WAKE_SWIRL_SIZE]:[glob.FOG_WAKE_VEIL_LIFT]"
	if(C.hd2d_fog_fsig == fsig) return
	C.hd2d_fog_fsig = fsig
	var/obj/hd2d_fog_relay/field/RF = locate() in C.hd2d_fog_screen
	var/obj/hd2d_fog_relay/veil/RV = locate() in C.hd2d_fog_screen
	var/obj/hd2d_fog_relay/base/RB = locate() in C.hd2d_fog_screen
	var/obj/hd2d_fog_relay/veilbase/RVB = locate() in C.hd2d_fog_screen
	if(RF)
		RF.filters = null
		RF.filters += filter(type = "displace", render_source = "*fogswirl", size = glob.FOG_WAKE_SWIRL_SIZE)
		RF.filters += filter(type = "alpha", render_source = "*fogwake", flags = MASK_INVERSE)
		RF.filters += filter(type = "alpha", render_source = "*visibletiles")
		if(standing) RF.filters += filter(type = "alpha", render_source = "*perditionstanding", flags = MASK_INVERSE)
		RF.filters += filter(type = "alpha", render_source = "*fogcut", flags = MASK_INVERSE)
	if(RV)
		RV.filters = null
		RV.filters += filter(type = "displace", render_source = "*fogswirl", y = glob.FOG_WAKE_VEIL_LIFT, size = glob.FOG_WAKE_SWIRL_SIZE)
		RV.filters += filter(type = "alpha", render_source = "*fogwake", y = glob.FOG_WAKE_VEIL_LIFT, flags = MASK_INVERSE)
		RV.filters += filter(type = "alpha", render_source = "*visibletiles")
		if(standing) RV.filters += filter(type = "alpha", render_source = "*perditionstanding", flags = MASK_INVERSE)
		RV.filters += filter(type = "alpha", render_source = "*fogcut", flags = MASK_INVERSE)
	if(RB)
		RB.alpha = standing ? 255 : 0
		RB.filters = null
		RB.filters += filter(type = "displace", render_source = "*fogswirl", size = glob.FOG_WAKE_SWIRL_SIZE)
		RB.filters += filter(type = "alpha", render_source = "*fogwake", flags = MASK_INVERSE)
		RB.filters += filter(type = "alpha", render_source = "*visibletiles")
		RB.filters += filter(type = "alpha", render_source = "*fogbase")
	if(RVB)
		RVB.alpha = standing ? 255 : 0
		RVB.filters = null
		RVB.filters += filter(type = "displace", render_source = "*fogswirl", y = glob.FOG_WAKE_VEIL_LIFT, size = glob.FOG_WAKE_SWIRL_SIZE)
		RVB.filters += filter(type = "alpha", render_source = "*fogwake", y = glob.FOG_WAKE_VEIL_LIFT, flags = MASK_INVERSE)
		RVB.filters += filter(type = "alpha", render_source = "*visibletiles")
		RVB.filters += filter(type = "alpha", render_source = "*fogbase")

proc/_Hd2dFogBoot()
	_hd2d_fog_objects = list()
	_hd2d_fog_rock_states = list()
	_hd2d_fog_rock_masks = list()
	_hd2d_fog_rock_turfs = list()
	if(HD2D_FOG_ROCK_ART)
		for(var/s in icon_states(HD2D_FOG_ROCK_MASKS))
			_hd2d_fog_rock_states[s] = 1
	_hd2d_fog_art = list()
	spawn(120)
		_Hd2dFogLoop()
	return 1

proc/_Hd2dFogLoop()
	set waitfor = 0
	set background = 1
	var/next_look = 0
	while(1)
		if(glob && world.tick_usage < 85)
			if(world.time >= next_look)
				next_look = world.time + 100
				_Hd2dAtmosLookTick()
			if(glob.MIST_POOLS || _hd2d_fog_live.len || _hd2d_fog_wading.len)
				_Hd2dFogSweep()
		sleep(5)

/obj/hd2d_leaf
	icon = HD2D_ATMOS_LEAF_ICON
	icon_state = "petal1"
	plane = 0
	layer = MOB_LAYER + 0.03
	mouse_opacity = 0
	density = 0
	Savable = 0
	gfx_transient_visual = 1

obj/Crossed(atom/movable/AM)
	..()
	if(gfx_wind_response > 0 && glob && glob.FOLIAGE_TOUCH)
		Hd2dFoliageBrush(src, AM)

proc/Hd2dFoliageBrush(obj/O, atom/movable/AM)
	if(!O || !AM || !isturf(O.loc) || _gfx_wind_held) return
	if(SurfaceProfileOf(O) != "foliage") return
	var/power = 0
	if(ismob(AM))
		var/mob/M = AM
		if(M.Flying || M.invisibility || !M.icon) return
		power = 1
	else if(istype(AM, /obj/Skills/Projectile))
		power = glob.FOLIAGE_PROJECTILE_POWER
	if(power <= 0 || world.time < O.hd2d_kick_at) return
	O.hd2d_kick_at = world.time + 3
	var/dirx = 0
	if(AM.dir & EAST) dirx = 1
	else if(AM.dir & WEST) dirx = -1
	var/vert = !dirx
	if(vert) dirx = ((O.x + O.y) % 2) ? 1 : -1
	if(Hd2dFoliageSwaysFromBase(O)) Hd2dFoliageKick(O, dirx, vert, power)
	if(world.time >= O.hd2d_leaf_at)
		O.hd2d_leaf_at = world.time + 8
		Hd2dLeafBurst(O, dirx, power)

proc/Hd2dFoliageSwaysFromBase(obj/O)
	var/list/cell = LeafSwayCell(O)
	return !cell || cell[1] == 2

proc/Hd2dFoliageKick(obj/O, dirx, vert, power)
	var/h = max(16, SurfaceIconHeight(O))
	var/px = glob.FOLIAGE_KICK_PX * power * (vert ? 0.6 : 1)
	var/k = dirx * px / h
	var/sy = vert ? 0.9 : 0.96
	var/matrix/S = O.transform ? new/matrix(O.transform) : matrix()
	var/matrix/K = matrix(1, k, k * h / 2, 0, sy, (sy - 1) * h / 2)
	animate(O, transform = S * K, time = 1.2, easing = QUAD_EASING | EASE_OUT, flags = ANIMATION_LINEAR_TRANSFORM, tag = "hd2dkick")
	animate(transform = S, time = 7, easing = ELASTIC_EASING | EASE_OUT, flags = ANIMATION_LINEAR_TRANSFORM)

proc/Hd2dLeafTint(obj/O)
	var/key = "[O.icon]-[O.icon_state]"
	if(key in _hd2d_leaf_tints) return _hd2d_leaf_tints[key]
	var/tint = null
	var/c = FxIconPaint(O.icon, O.icon_state)
	var/list/p = c ? _FxRGB(c) : null
	if(p && !(p[2] >= p[1] && p[2] >= p[3]))
		var/r = p[1] / 255
		var/g = p[2] / 255
		var/b = p[3] / 255
		tint = list(r * 0.35, g * 0.35, b * 0.35, 0, r * 0.95, g * 0.95, b * 0.95, 0, r * 0.25, g * 0.25, b * 0.25, 0, 0, 0, 0, 1, 0, 0, 0, 0)
	_hd2d_leaf_tints[key] = tint
	return tint

proc/Hd2dLeafBurst(obj/O, dirx, power)
	if(!AmbientAllowed(get_turf(O), "petals")) return
	var/dens = Hd2dSharedDensity()
	var/n = round((glob.FOLIAGE_LEAVES - (O.x + O.y + world.time) % 2) * dens * min(power, 1.2))
	if(n <= 0) return
	var/cap = round(glob.FOLIAGE_LEAF_CAP * GfxBudgetScale())
	var/turf/T = O.loc
	var/h = SurfaceIconHeight(O)
	var/cx = O.pixel_x + round(Hd2dAtmosIconWidth(O) / 2) - HD2D_ATMOS_LEAF_HALF
	var/tint = Hd2dLeafTint(O)
	for(var/i = 1, i <= n, i++)
		if(_hd2d_leaf_live >= cap) return
		var/obj/hd2d_leaf/L
		if(_hd2d_leaf_pool.len)
			L = _hd2d_leaf_pool[_hd2d_leaf_pool.len]
			_hd2d_leaf_pool.len--
		else
			L = new
		_hd2d_leaf_live++
		var/m = prob(50) ? -1 : 1
		L.icon_state = "petal[rand(1, 3)]_rest"
		L.color = tint
		L.alpha = 0
		L.transform = matrix(m, 0, 0, 0, 1, 0)
		var/sx = cx + rand(-6, 6)
		var/sy = O.pixel_y + round(h * (0.3 + rand() * 0.35)) - 8
		L.pixel_x = sx
		L.pixel_y = sy
		L.loc = T
		var/dx = dirx * rand(5, 13) * power + rand(-4, 4)
		var/up = rand(4, 10)
		var/fall = rand(9, 14)
		animate(L, pixel_x = sx + dx, pixel_y = sy + up, alpha = 255, time = 3, easing = QUAD_EASING | EASE_OUT)
		animate(pixel_x = sx + round(dx * 1.7) + rand(-6, 6), pixel_y = rand(-8, 2), time = fall, easing = SINE_EASING | EASE_IN)
		animate(alpha = 0, time = 5)
		animate(L, transform = matrix(m, 0, -m, 0, 1, 1), time = 1, loop = -1, flags = ANIMATION_PARALLEL)
		animate(transform = matrix(m, 0, -m, 0, 1, 2), time = 1)
		animate(transform = matrix(m, 0, -m, 0, 1, 1), time = 1)
		animate(transform = matrix(m, 0, 0, 0, 1, 0), time = 1)
		animate(transform = matrix(m, 0, m, 0, 1, 1), time = 1)
		animate(transform = matrix(m, 0, m, 0, 1, 2), time = 1)
		animate(transform = matrix(m, 0, m, 0, 1, 1), time = 1)
		animate(transform = matrix(m, 0, 0, 0, 1, 0), time = 1)
		spawn(3 + fall + 6)
			if(L)
				animate(L)
				L.loc = null
				if(_hd2d_leaf_pool.len < 64) _hd2d_leaf_pool += L
			_hd2d_leaf_live = max(0, _hd2d_leaf_live - 1)

/mob/Admin2/verb/Mist_Pools_Toggle()
	set category = "Admin"
	set name = "Mist Pools Toggle"
	glob.MIST_POOLS = !glob.MIST_POOLS
	src << "Ground fog: [glob.MIST_POOLS ? "ON" : "OFF"]."
	Log("Admin", "[ExtractInfo(src)] set ground fog to [glob.MIST_POOLS].")

/mob/Admin2/verb/Foliage_Touch_Toggle()
	set category = "Admin"
	set name = "Foliage Touch Toggle"
	glob.FOLIAGE_TOUCH = !glob.FOLIAGE_TOUCH
	src << "Foliage parting: [glob.FOLIAGE_TOUCH ? "ON" : "OFF"]."
	Log("Admin", "[ExtractInfo(src)] set foliage touch to [glob.FOLIAGE_TOUCH].")

/mob/Admin2/verb/Shared_Particle_Density_Cycle()
	set category = "Admin"
	set name = "Shared Particle Density Cycle"
	var/d = glob.ATMOS_DENSITY
	d = d >= 1.5 ? 0 : d >= 1 ? 1.5 : d >= 0.5 ? 1 : 0.5
	glob.ATMOS_DENSITY = d
	for(var/client/C) C.hd2d_firefly_key = null
	src << "Shared ambient density (leaves, fireflies): [round(d * 100)]%."
	Log("Admin", "[ExtractInfo(src)] set shared ambient density to [d].")

/mob/Admin2/verb/Atmosphere_Reseed()
	set category = "Admin"
	set name = "Atmosphere Reseed"
	Hd2dAtmosClearCaches()
	src << "Fog and shafts re-seed on the next pass."
