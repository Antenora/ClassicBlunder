#define WX_SNOW_BACK_PLANE 88
#define WX_SNOW_NEAR_PLANE 89
#if (fexists("../../Icons/Private/HD2DWeather/wx_snow_far.dmi") || fexists("Icons/Private/HD2DWeather/wx_snow_far.dmi")) && (fexists("../../Icons/Private/HD2DWeather/wx_snow_mid.dmi") || fexists("Icons/Private/HD2DWeather/wx_snow_mid.dmi")) && (fexists("../../Icons/Private/HD2DWeather/wx_snow_crystal.dmi") || fexists("Icons/Private/HD2DWeather/wx_snow_crystal.dmi")) && (fexists("../../Icons/Private/HD2DWeather/wx_snow_near.dmi") || fexists("Icons/Private/HD2DWeather/wx_snow_near.dmi")) && (fexists("../../Icons/Private/HD2DWeather/wx_snow_cell_bounds_s.dmi") || fexists("Icons/Private/HD2DWeather/wx_snow_cell_bounds_s.dmi"))
#define WX_SNOW_ART 1
#define WX_SNOW_FAR_ICON 'Icons/Private/HD2DWeather/wx_snow_far.dmi'
#define WX_SNOW_MID_ICON 'Icons/Private/HD2DWeather/wx_snow_mid.dmi'
#define WX_SNOW_CRYSTAL_ICON 'Icons/Private/HD2DWeather/wx_snow_crystal.dmi'
#define WX_SNOW_NEAR_ICON 'Icons/Private/HD2DWeather/wx_snow_near.dmi'
#define WX_SNOW_BOUNDS_ICON 'Icons/Private/HD2DWeather/wx_snow_cell_bounds_s.dmi'
#else
#define WX_SNOW_ART 0
#define WX_SNOW_FAR_ICON 'Icons/Effects/Weather Snow Light.dmi'
#define WX_SNOW_MID_ICON 'Icons/Effects/Weather Snow Light.dmi'
#define WX_SNOW_CRYSTAL_ICON 'Icons/Effects/Weather Snow Light.dmi'
#define WX_SNOW_NEAR_ICON 'Icons/Effects/Weather Snow Heavy.dmi'
#define WX_SNOW_BOUNDS_ICON 'Icons/CharacterRig/blank.dmi'
#endif

globalTracker
	var/tmp
		WX_SNOW_CELL = 8
		WX_SNOW_BACK = 10
		WX_SNOW_NEAR = 0.5
		WX_SNOW_BLIZZARD_K = 2.4
		WX_SNOW_LAYER = 6.71
		WX_SNOW_RGB = 1.25
		WX_SNOW_LIFT = 0.07
		WX_SNOW_ALPHA = 1.1
		WX_SNOW_MARGIN = 0
		WX_SNOW_BURST = 5
		WX_SNOW_FILL_DS = 20

var/list/_wx_snow_cells
var/list/_wx_snow_icons
var/list/_wx_snow_states

client
	var/tmp
		list/wx_snow_objs
		wx_snow_sig

/particles/wx_snow
	width = 900
	height = 900
	count = 20
	spawning = 0.2
	lifespan = generator("num", 70, 110)
	fade = 15
	fadein = 10
	friction = 0.08
	scale = generator("num", 0.75, 1.2)
	spin = generator("num", -2.5, 2.5)
	icon_state = list("1", "2", "3", "4", "5", "6", "7", "8", "9", "10", "11", "12")

/obj/wx_snow_cell
	mouse_opacity = 0
	layer = 1
	var/tmp
		key
		last_need = 0
		born = 0
		kind

/obj/screen/wx_snow_relay
	plane = 0
	screen_loc = "SOUTHWEST"
	mouse_opacity = 0

proc/_WxSnowKind(turf/T)
	var/k = T ? WxKindAt(T) : null
	if(k == "snow" || k == "blizzard") return k
	return null

proc/_WxSnowParticles(obj/wx_snow_cell/O, kind, near)
	var/cell_px = glob.WX_SNOW_CELL * world.icon_size
	var/particles/wx_snow/P = O.particles
	if(!P)
		P = new
		O.particles = P
	var/k = kind == "blizzard" ? glob.WX_SNOW_BLIZZARD_K : 1
	var/list/W = EnvWindAt(O.loc)
	var/wx = W ? W[1] : 0
	var/dens = Hd2dSharedDensity()
	P.icon_state = _wx_snow_states
	if(near)
		P.icon = WX_SNOW_NEAR_ICON
		var/n = glob.WX_SNOW_NEAR * k * dens
		P.count = max(1, round(n * 1.4 + 1))
		P.spawning = n / 75
		P.gravity = list(clamp(wx * 0.25, -1.5, 1.5) * k, -1.1 * (kind == "blizzard" ? 1.8 : 1))
		P.drift = generator("box", list(-0.5, -0.2, 0), list(0.5, 0.2, 0))
		P.lifespan = generator("num", 60, 90)
	else
		P.icon = _wx_snow_icons
		var/n = glob.WX_SNOW_BACK * k * dens
		P.count = max(1, round(n * 1.3 + 1))
		P.spawning = n / 90
		P.gravity = list(clamp(wx * 0.2, -1.2, 1.2) * k, -0.45 * (kind == "blizzard" ? 2.2 : 1))
		P.drift = generator("box", list(-0.35, -0.12, 0), list(0.35, 0.12, 0))
		P.lifespan = generator("num", 70, 110)
	P.width = cell_px * 3
	P.height = cell_px * 3
	P.position = generator("box", list(-cell_px / 2, -cell_px / 2, 0), list(cell_px / 2, cell_px * 1.2, 0))

proc/_WxSnowBounds(obj/wx_snow_cell/O)
	if(!WX_SNOW_ART || O.icon == WX_SNOW_BOUNDS_ICON) return
	O.icon = WX_SNOW_BOUNDS_ICON
	O.pixel_x = -(480 - world.icon_size) / 2
	O.pixel_y = -(960 - world.icon_size) / 2

proc/_WxSnowCell(z, cx, cy, kind, near)
	var/key = "[z]:[cx]:[cy]:[near]"
	var/obj/wx_snow_cell/O = _wx_snow_cells[key]
	if(O && O.loc)
		O.last_need = world.time
		_WxSnowBounds(O)
		if(O.kind != kind)
			O.kind = kind
			_WxSnowParticles(O, kind, near)
		return O
	var/c = glob.WX_SNOW_CELL
	var/turf/T = locate(clamp(cx * c + round(c / 2) + 1, 1, world.maxx), clamp(cy * c + round(c / 2) + 1, 1, world.maxy), z)
	if(!T) return null
	O = new(T)
	O.key = key
	O.born = world.time
	O.kind = kind
	O.plane = near ? WX_SNOW_NEAR_PLANE : WX_SNOW_BACK_PLANE
	O.last_need = world.time
	_WxSnowBounds(O)
	_WxSnowParticles(O, kind, near)
	if(glob.WX_SNOW_BURST > 1)
		O.particles.spawning *= glob.WX_SNOW_BURST
		spawn(20)
			if(O && O.loc && O.particles) _WxSnowParticles(O, O.kind, near)
	_wx_snow_cells[key] = O
	return O

proc/_WxSnowClient(client/C, kind)
	if(!kind)
		if(C.wx_snow_objs)
			C.screen -= C.wx_snow_objs
			C.wx_snow_objs = null
		return
	if(!C.wx_snow_objs)
		C.wx_snow_objs = list()
		for(var/pl in list(WX_SNOW_BACK_PLANE, WX_SNOW_NEAR_PLANE))
			var/obj/screen/wx_rain_master/M = new
			M.plane = pl
			M.render_target = "*wxsnow[pl]"
			var/obj/screen/wx_snow_relay/R = new
			R.render_source = "*wxsnow[pl]"
			R.layer = glob.WX_SNOW_LAYER + (pl == WX_SNOW_NEAR_PLANE ? 0.002 : 0)
			R.filters = filter(type = "alpha", render_source = "*wxoutdoormask")
			if(pl == WX_SNOW_NEAR_PLANE) R.blend_mode = BLEND_ADD
			C.wx_snow_objs += list(M, R)
		C.screen += C.wx_snow_objs
		C.wx_snow_sig = null
	var/dk = WxNightKeep(kind)
	var/sig = "[round(dk, 0.05)]:[glob.WX_SNOW_RGB]:[glob.WX_SNOW_ALPHA]:[glob.WX_SNOW_LIFT]"
	if(C.wx_snow_sig == sig) return
	C.wx_snow_sig = sig
	var/g = glob.WX_SNOW_RGB * dk
	for(var/obj/screen/wx_snow_relay/R in C.wx_snow_objs)
		if(R.blend_mode == BLEND_ADD)
			animate(R, color = list(0.75 * dk,0,0,0, 0,0.8 * dk,0,0, 0,0,0.9 * dk,0, 0,0,0,0.7, 0,0,0,0), time = 10)
			continue
		var/lf = glob.WX_SNOW_LIFT * dk
		animate(R, color = list(g * 0.95,0,0,0, 0,g,0,0, 0,0,g * 1.08,0, 0,0,0,glob.WX_SNOW_ALPHA, lf * 0.95,lf,lf * 1.08,0), time = 10)

proc/_WxSnowWant(client/C)
	if(!C || !C.mob || !glob) return null
	var/atom/A = GfxViewAnchor(C)
	var/turf/center = A ? get_turf(A) : null
	if(!center) return null
	var/kind = _WxSnowKind(center)
	if(!kind && istype(C.mob, /mob/Players)) kind = _WxSnowKind(_WxNearbyWeatherTurf(C.mob))
	if(!kind) return null
	var/c = glob.WX_SNOW_CELL
	var/list/dims = GfxCameraViewTiles(C)
	var/hw = round(max(dims[1], C.gfx_screen_cover_w) / 2) + c * glob.WX_SNOW_MARGIN
	var/hh = round(max(dims[2], C.gfx_screen_cover_h) / 2) + c * glob.WX_SNOW_MARGIN
	return list(kind, center, floor((center.x - 1 - hw) / c), floor((center.x - 1 + hw) / c), floor((center.y - 1 - hh) / c), floor((center.y - 1 + hh) / c) + 1)

proc/WxSnowTick(client/C)
	var/list/W = _WxSnowWant(C)
	_WxSnowClient(C, W ? W[1] : null)
	if(!W) return
	var/c = glob.WX_SNOW_CELL
	var/turf/center = W[2]
	for(var/cy = W[5], cy <= W[6], cy++)
		for(var/cx = W[3], cx <= W[4], cx++)
			var/turf/T = locate(clamp(cx * c + round(c / 2) + 1, 1, world.maxx), clamp(cy * c + round(c / 2) + 1, 1, world.maxy), center.z)
			var/ck = T ? _WxSnowKind(T) : null
			if(!ck) ck = W[1]
			_WxSnowCell(center.z, cx, cy, ck, 0)
			if((cx + cy * 3) % 2 == 0) _WxSnowCell(center.z, cx, cy, ck, 1)

proc/WxSnowSettled(client/C)
	var/list/W = _WxSnowWant(C)
	if(!W) return 1
	if(!C.wx_snow_objs) return 0
	var/turf/center = W[2]
	for(var/cy = W[5], cy <= W[6], cy++)
		for(var/cx = W[3], cx <= W[4], cx++)
			var/obj/wx_snow_cell/O = _wx_snow_cells["[center.z]:[cx]:[cy]:0"]
			if(!O || !O.loc || world.time - O.born < glob.WX_SNOW_FILL_DS) return 0
	return 1

proc/_WxSnowPass()
	for(var/client/C)
		if(C.mob) WxSnowTick(C)
	for(var/key in _wx_snow_cells.Copy())
		var/obj/wx_snow_cell/O = _wx_snow_cells[key]
		if(!O || !O.loc || world.time - O.last_need > 50)
			if(O)
				O.particles = null
				O.loc = null
			_wx_snow_cells -= key

var/_wx_snow_boot = _WxSnowBoot()

proc/_WxSnowBoot()
	_wx_snow_cells = list()
	_wx_snow_icons = list(WX_SNOW_FAR_ICON, WX_SNOW_FAR_ICON, WX_SNOW_MID_ICON, WX_SNOW_MID_ICON, WX_SNOW_MID_ICON, WX_SNOW_CRYSTAL_ICON)
	_wx_snow_states = WX_SNOW_ART ? list("1", "2", "3", "4", "5", "6", "7", "8", "9", "10", "11", "12") : list("flow")
	spawn(90) _WxSnowLoop()
	return 1

proc/_WxSnowLoop()
	set waitfor = 0
	set background = 1
	while(1)
		if(glob) _WxSnowPass()
		sleep(10)
