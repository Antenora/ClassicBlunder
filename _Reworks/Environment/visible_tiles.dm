#define VISIBLE_TILES_PLANE 76

/obj/visible_tiles_tile
	plane = VISIBLE_TILES_PLANE
	layer = 1
	mouse_opacity = 0
	density = 0
	Savable = 0
	gfx_transient_visual = 1
	appearance_flags = RESET_COLOR | RESET_ALPHA | RESET_TRANSFORM | KEEP_APART
	vis_flags = 0

/obj/visible_tiles_master
	appearance_flags = PLANE_MASTER | PIXEL_SCALE
	plane = VISIBLE_TILES_PLANE
	render_target = "*visibletiles"
	screen_loc = "LEFT,BOTTOM"
	mouse_opacity = 0
	layer = BACKGROUND_LAYER

client/var/tmp/obj/visible_tiles_master/visible_tiles_master

var/obj/visible_tiles_tile/_visible_tiles_tile
var/list/_visible_tiles_users = list()

proc/VisibleTilesTile()
	if(!_visible_tiles_tile)
		_visible_tiles_tile = new
		_visible_tiles_tile.icon = EnvWhiteIcon()
	return _visible_tiles_tile

proc/VisibleTilesClient(client/C)
	if(!C || C.visible_tiles_master) return
	C.visible_tiles_master = new
	C.screen += C.visible_tiles_master

proc/VisibleTilesChunkKey(z, cx, cy)
	return "[z]:[cx]:[cy]"

proc/VisibleTilesRequest(z, cx, cy, key)
	var/ck = VisibleTilesChunkKey(z, cx, cy)
	var/list/U = _visible_tiles_users[ck]
	if(!U)
		U = list()
		_visible_tiles_users[ck] = U
		_VisibleTilesPaint(z, cx, cy, 1)
	U[key] = 1

proc/VisibleTilesRelease(z, cx, cy, key)
	var/ck = VisibleTilesChunkKey(z, cx, cy)
	var/list/U = _visible_tiles_users[ck]
	if(!U) return
	U -= key
	if(!U.len)
		_visible_tiles_users -= ck
		_VisibleTilesPaint(z, cx, cy, 0)

proc/VisibleTilesTurfChanged(turf/T)
	if(!T) return
	if(_visible_tiles_users[VisibleTilesChunkKey(T.z, floor((T.x - 1) / HD2D_CHUNK), floor((T.y - 1) / HD2D_CHUNK))])
		T.vis_contents |= VisibleTilesTile()

proc/_VisibleTilesPaint(z, cx, cy, on)
	var/obj/visible_tiles_tile/V = VisibleTilesTile()
	for(var/ty = cy * HD2D_CHUNK + 1, ty <= min(world.maxy, cy * HD2D_CHUNK + HD2D_CHUNK), ty++)
		for(var/tx = cx * HD2D_CHUNK + 1, tx <= min(world.maxx, cx * HD2D_CHUNK + HD2D_CHUNK), tx++)
			var/turf/T = locate(tx, ty, z)
			if(!T) continue
			if(on) T.vis_contents |= V
			else T.vis_contents -= V
