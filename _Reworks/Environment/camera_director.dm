//camera director

/obj/gfx_camera
	name = "graphics camera"
	density = 0
	invisibility = 101
	mouse_opacity = 0
	Savable = 0
	Destructable = 0
	var/tmp
		mob/Players/owner
		last_target_x = 0
		last_target_y = 0
		last_target_z = 0
		look_x = 0
		look_y = 0
		vel_x = 0 //spring state, px/s
		vel_y = 0
		want_x = 0
		want_y = 0

client
	var/tmp
		obj/gfx_camera/gfx_camera
		gfx_camera_active = FALSE
		gfx_camera_follow = "spring"
		gfx_camera_north_slack = 0
		list/gfx_camera_box
		gfx_camera_box_z = 0
		list/gfx_camera_fit_box

var/global/list/GFX_CAMERA_FOLLOW_MODES = list("locked", "spring", "lookahead")
var/global/list/GFX_CAMERA_FOLLOW_TUNING = list(
	"spring" = list("lead_gain" = 3, "lead_x" = 28 * world.icon_size / 32, "lead_y" = 22 * world.icon_size / 32, "blend" = 0.32, "bleed" = 0.94, "max_x" = 72 * world.icon_size / 32, "max_y" = 54 * world.icon_size / 32, "w" = 5.5, "trail" = 10 * world.icon_size / 32),
	"lookahead" = list("lead_gain" = 6, "lead_x" = 96 * world.icon_size / 32, "lead_y" = 72 * world.icon_size / 32, "blend" = 0.14, "bleed" = 0.97, "max_x" = 128 * world.icon_size / 32, "max_y" = 96 * world.icon_size / 32, "w" = 4.6, "trail" = 10 * world.icon_size / 32))
var/global/list/GFX_CAMERA_SETTLE = list("px" = 2 * world.icon_size / 32, "vel" = 10 * world.icon_size / 32)

proc/GfxCameraFollowMode(client/C)
	if(!C || GfxReducedMotion(C)) return "locked"
	var/m = C.gfx_camera_follow
	return (m in GFX_CAMERA_FOLLOW_MODES) ? m : "spring"

proc/GfxCameraFollowTuning(client/C)
	var/list/T = GFX_CAMERA_FOLLOW_TUNING[GfxCameraFollowMode(C)]
	return T ? T : GFX_CAMERA_FOLLOW_TUNING["spring"]

proc/GfxCameraInUse(client/C)
	return C && C.gfx_camera && C.mob && C.mob == C.gfx_camera.owner && !C.cutscene_active

proc/GfxCameraWorldX(atom/movable/A)
	return A ? (A.x - 1) * world.icon_size + A.step_x + world.icon_size / 2 : 0

proc/GfxCameraWorldY(atom/movable/A)
	return A ? (A.y - 1) * world.icon_size + A.step_y + world.icon_size / 2 : 0

proc/GfxCameraAimX(atom/movable/A)
	return (A.x - 1) * world.icon_size + A.step_x + 16

proc/GfxCameraAimY(atom/movable/A)
	return (A.y - 1) * world.icon_size + A.step_y + 16

proc/GfxEyeFrame(client/C, hold = FALSE)
	if(!C) return
	var/fw = 0
	var/fz = 0
	var/mob/M = C.eye
	if(!hold && ismob(M))
		fw = round(16 - M.bound_x - M.bound_width / 2, 1)
		fz = round(16 - M.bound_y - M.bound_height / 2, 1)
	if(C.pixel_w != fw) C.pixel_w = fw
	if(C.pixel_z != fz) C.pixel_z = fz

proc/GfxEyeCenterX(client/C)
	var/atom/movable/V = C.eye ? C.eye : C.mob
	if(!V) return 0
	if(!ismovable(V)) return (V.x - 1) * world.icon_size + world.icon_size / 2 + C.pixel_w
	return (V.x - 1) * world.icon_size + V.step_x + V.bound_x + V.bound_width / 2 + C.pixel_w

proc/GfxEyeCenterY(client/C)
	var/atom/movable/V = C.eye ? C.eye : C.mob
	if(!V) return 0
	if(!ismovable(V)) return (V.y - 1) * world.icon_size + world.icon_size / 2 + C.pixel_z
	return (V.y - 1) * world.icon_size + V.step_y + V.bound_y + V.bound_height / 2 + C.pixel_z

proc/GfxCameraViewTiles(client/C)
	if(!C) return list(world.view * 2 + 1, world.view * 2 + 1)
	var/v = C.view
	if(isnum(v))
		var/n = max(1, round(v) * 2 + 1)
		return list(n, n)
	var/list/parts = splittext("[v]", "x")
	if(parts.len >= 2)
		var/w = max(1, text2num(parts[1]))
		var/h = max(1, text2num(parts[2]))
		if(w && h) return list(w, h)
	return list(world.view * 2 + 1, world.view * 2 + 1)

proc/GfxCameraBox(client/C, turf/T)
	if(!T) return list(1, 1, world.maxx, world.maxy, 1)
	var/list/B = C ? C.gfx_camera_box : null
	if(B && C.gfx_camera_box_z == T.z && T.x >= B[1] && T.x <= B[3] && T.y >= B[2] && T.y <= B[4] && (!B[5] || (B[3] == world.maxx && B[4] == world.maxy)))
		return B
	B = list(1, 1, world.maxx, world.maxy, 1)
	for(var/swapmap/M in swapmaps_loaded)
		if(M.Contains(T))
			B = list(M.x1, M.y1, M.x2, M.y2, 0)
			break
	if(C)
		C.gfx_camera_box = B
		C.gfx_camera_box_z = T.z
	return B

proc/GfxCameraFitMag(client/C)
	if(!C || !C.mob) return 1
	var/list/B = GfxCameraBox(C, get_turf(C.mob))
	if(B[5]) return 1
	var/list/dims = GfxCameraViewTiles(C)
	return (dims[1] > B[3] - B[1] + 1 || dims[2] > B[4] - B[2] + 1) ? DISPLAY_ZOOM_ON : 1

proc/GfxCameraClampAxis(v, lo, hi, half, off, slack = 0)
	if(hi - lo <= half * 2) return (lo + hi) / 2 + off
	return clamp(v - off, lo + half, hi - half + slack) + off

proc/GfxCameraClampPoint(client/C, wx, wy, list/box)
	var/list/dims = GfxCameraViewTiles(C)
	var/mag = (C && C.world_mag > 0) ? C.world_mag : 1
	var/ts = world.icon_size
	if(!box) box = list(1, 1, world.maxx, world.maxy, 1)
	var/slack = (C && box[5]) ? max(0, C.gfx_camera_north_slack) : 0
	wx = GfxCameraClampAxis(wx, (box[1] - 1) * ts, box[3] * ts, dims[1] * ts / (2 * mag), (dims[1] % 2) ? 0 : ts / 2)
	wy = GfxCameraClampAxis(wy, (box[2] - 1) * ts, box[4] * ts, dims[2] * ts / (2 * mag), (dims[2] % 2) ? 0 : ts / 2, slack)
	return list(wx, wy)

proc/GfxCameraPlace(client/C, obj/gfx_camera/G, wx, wy, z, list/box)
	if(!G || !z) return 0
	var/list/clamped = GfxCameraClampPoint(C, wx, wy, box)
	wx = clamped[1]
	wy = clamped[2]
	var/tx = clamp(floor(wx / world.icon_size) + 1, 1, world.maxx)
	var/ty = clamp(floor(wy / world.icon_size) + 1, 1, world.maxy)
	var/turf/T = locate(tx, ty, z)
	if(!T) return 0
	G.loc = T
	//round-to-nearest: one-arg round() FLOORS, which biases negative offsets a pixel low
	G.step_x = round(wx - ((tx - 1) * world.icon_size + world.icon_size / 2), 1)
	G.step_y = round(wy - ((ty - 1) * world.icon_size + world.icon_size / 2), 1)
	return 1

proc/GfxCameraSnap(client/C, mob/Players/P)
	if(!C || !C.gfx_camera || !P) return
	var/obj/gfx_camera/G = C.gfx_camera
	var/px = GfxCameraAimX(P)
	var/py = GfxCameraAimY(P)
	G.owner = P
	G.last_target_x = px
	G.last_target_y = py
	G.last_target_z = P.z
	G.look_x = 0
	G.look_y = 0
	G.vel_x = 0
	G.vel_y = 0
	G.want_x = px
	G.want_y = py
	G.glide_size = world.icon_size * 2 //snap covers big distances: glide briskly instead of the auto-glide crawl
	GfxCameraPlace(C, G, px, py, P.z, GfxCameraBox(C, get_turf(P)))

//center visual passes on whatever the client is actually watching
proc/GfxViewAnchor(client/C)
	if(C && C.eye && get_turf(C.eye)) return C.eye
	return C ? C.mob : null

//a camera-owned eye still counts as the player's own view, not spectating
proc/GfxClientEyeIsMob(client/C, mob/M)
	if(!C || !M) return FALSE
	if(C.eye == M) return TRUE
	return C.gfx_camera && C.eye == C.gfx_camera && C.gfx_camera.owner == M

proc/GfxCameraSpawn(client/C)
	if(!C || !istype(C.mob, /mob/Players)) return
	if(!C.gfx_camera)
		C.gfx_camera = new /obj/gfx_camera()
	C.gfx_camera.owner = C.mob
	GfxCameraDetach(C)
	GfxCameraSync(C)

proc/GfxCameraDestroy(client/C)
	if(!C) return
	GfxCameraDetach(C)
	if(C.gfx_camera)
		var/obj/gfx_camera/G = C.gfx_camera
		C.gfx_camera = null
		G.owner = null
		G.loc = null

proc/GfxCameraAttach(client/C)
	if(C.eye != C.mob && C.eye != C.gfx_camera) return
	if(C.eye != C.gfx_camera)
		GfxCameraSnap(C, C.mob)
		C.eye = C.gfx_camera
	C.gfx_camera_active = TRUE
	GfxEyeFrame(C)

proc/GfxCameraDetach(client/C)
	if(!C) return
	if(C.gfx_camera && C.eye == C.gfx_camera && C.mob)
		C.eye = C.mob
	C.gfx_camera_active = FALSE
	if(C.gfx_camera) C.gfx_camera.loc = null
	GfxEyeFrame(C, C.cutscene_active)

proc/GfxCameraSync(client/C)
	if(!C || !C.gfx_camera) return
	if(GfxCameraInUse(C))
		GfxCameraAttach(C)
	else
		GfxCameraDetach(C)

proc/GfxCameraTrack(client/C)
	if(!C || !C.gfx_camera) return
	if(!GfxCameraInUse(C))
		if(C.eye == C.gfx_camera || C.gfx_camera.loc) GfxCameraDetach(C)
		return
	var/mob/Players/P = C.mob
	if(C.eye != P && C.eye != C.gfx_camera)
		C.gfx_camera_active = FALSE
		return // observer/cutscene/camera currently owns the eye
	if(C.eye == P) GfxCameraAttach(C)
	if(C.eye != C.gfx_camera) return
	var/list/box = GfxCameraBox(C, get_turf(P))
	if(box != C.gfx_camera_fit_box)
		C.gfx_camera_fit_box = box
		if(C.WorldMag() != C.world_mag) C.FitViewNow()
	var/obj/gfx_camera/G = C.gfx_camera
	var/px = GfxCameraAimX(P)
	var/py = GfxCameraAimY(P)
	var/vx = px - G.last_target_x
	var/vy = py - G.last_target_y
	//teleports and z changes snap instead of scrolling across the map
	if(G.last_target_z != P.z || max(abs(vx), abs(vy)) > world.icon_size * 6)
		GfxCameraSnap(C, P)
		return
	G.last_target_x = px
	G.last_target_y = py
	G.last_target_z = P.z
	var/list/tune = GfxCameraFollowTuning(C)
	//look-ahead stays modest; target framing adds 2 tiles at most
	var/velocity_look_x = clamp(vx * tune["lead_gain"], -tune["lead_x"], tune["lead_x"])
	var/velocity_look_y = clamp(vy * tune["lead_gain"], -tune["lead_y"], tune["lead_y"])
	if(!vx && !vy)
		//stopped: keep the lead and bleed it off gently, no yank back to center
		G.look_x *= tune["bleed"]
		G.look_y *= tune["bleed"]
	else
		var/blend = tune["blend"]
		G.look_x = G.look_x * (1 - blend) + velocity_look_x * blend
		G.look_y = G.look_y * (1 - blend) + velocity_look_y * blend
	var/look_x = G.look_x
	var/look_y = G.look_y
	var/atom/movable/focus = P.Target
	if(ismob(focus) && focus != P && get_turf(focus) && focus.z == P.z && focus.invisibility <= P.see_invisible)
		var/fdx = GfxCameraAimX(focus) - px
		var/fdy = GfxCameraAimY(focus) - py
		if(max(abs(fdx), abs(fdy)) <= ClientViewRange(C) * world.icon_size)
			look_x += clamp(fdx * 0.18, -world.icon_size * 2, world.icon_size * 2)
			look_y += clamp(fdy * 0.18, -world.icon_size * 3 / 2, world.icon_size * 3 / 2)
	look_x = clamp(look_x, -tune["max_x"], tune["max_x"])
	look_y = clamp(look_y, -tune["max_y"], tune["max_y"])
	var/want_x = px + look_x
	var/want_y = py + look_y
	var/gx = GfxCameraWorldX(G)
	var/gy = GfxCameraWorldY(G)
	//critically damped spring: eases in and out, converges with no deadband
	var/dt = 0.1 //loop cadence: sleep(1) = 1ds
	var/w = tune["w"] //response frequency; higher = tighter follow
	G.vel_x += (w * w * (want_x - gx) - 2 * w * G.vel_x) * dt
	G.vel_y += (w * w * (want_y - gy) - 2 * w * G.vel_y) * dt
	//catch-up cap scales with player velocity so no movement mode outruns it
	var/cap_x = max(18 * world.icon_size / 32, abs(vx) + 10 * world.icon_size / 32)
	var/cap_y = max(18 * world.icon_size / 32, abs(vy) + 10 * world.icon_size / 32)
	var/move_x = clamp(G.vel_x * dt, -cap_x, cap_x)
	var/move_y = clamp(G.vel_y * dt, -cap_y, cap_y)
	var/next_x = gx + move_x
	var/next_y = gy + move_y
	//lead is fine, but never trail more than 10px behind sustained movement
	var/max_trail = tune["trail"]
	if(vx > 0 && next_x < px - max_trail)
		next_x = px - max_trail
		G.vel_x = vx / dt //ride the wall at the player's own speed, no wind-up
	else if(vx < 0 && next_x > px + max_trail)
		next_x = px + max_trail
		G.vel_x = vx / dt
	if(vy > 0 && next_y < py - max_trail)
		next_y = py - max_trail
		G.vel_y = vy / dt
	else if(vy < 0 && next_y > py + max_trail)
		next_y = py + max_trail
		G.vel_y = vy / dt
	if(GfxCameraFollowMode(C) == "locked")
		next_x = px
		next_y = py
		want_x = px
		want_y = py
		G.look_x = 0
		G.look_y = 0
		G.vel_x = 0
		G.vel_y = 0
	//map-edge: clamp BEFORE the glide math or the client arrives early and stalls; dump the into-wall velocity too
	var/list/edge = GfxCameraClampPoint(C, next_x, next_y, box)
	if(edge[1] != next_x)
		next_x = edge[1]
		G.vel_x = 0
	if(edge[2] != next_y)
		next_y = edge[2]
		G.vel_y = 0
	//glide must match this write's real displacement: euclidean length, rounded UP, or the client snaps every write
	var/wdx = next_x - gx
	var/wdy = next_y - gy
	var/write_px = sqrt(wdx * wdx + wdy * wdy)
	G.glide_size = max(1, -round(-(write_px * world.tick_lag)))
	G.want_x = want_x
	G.want_y = want_y
	GfxCameraPlace(C, G, next_x, next_y, P.z, box)

proc/GfxCameraSettled(client/C)
	if(!GfxCameraInUse(C)) return TRUE
	var/obj/gfx_camera/G = C.gfx_camera
	var/mob/P = C.mob
	if(C.eye != G || !G.loc || G.z != P.z || G.last_target_z != P.z) return FALSE
	if(G.last_target_x != GfxCameraAimX(P) || G.last_target_y != GfxCameraAimY(P)) return FALSE
	var/list/box = GfxCameraBox(C, get_turf(P))
	if(box != C.gfx_camera_fit_box || C.world_mag != C.WorldMag()) return FALSE
	var/list/S = GFX_CAMERA_SETTLE
	if(abs(G.vel_x) > S["vel"] || abs(G.vel_y) > S["vel"]) return FALSE
	var/gx = GfxCameraWorldX(G)
	var/gy = GfxCameraWorldY(G)
	var/d = S["px"]
	var/list/want = GfxCameraClampPoint(C, G.want_x, G.want_y, box)
	var/list/rest = GfxCameraClampPoint(C, G.want_x - G.look_x, G.want_y - G.look_y, box)
	return abs(gx - want[1]) <= d && abs(gy - want[2]) <= d && abs(gx - rest[1]) <= d && abs(gy - rest[2]) <= d

client/proc/SetCameraFollow(m)
	if(!(m in GFX_CAMERA_FOLLOW_MODES)) m = "spring"
	gfx_camera_follow = m
	GfxCameraSync(src)
	return GfxCameraFollowMode(src)

var/_gfx_camera_boot = _GfxCameraBoot()

proc/_GfxCameraBoot()
	spawn(100)
		_GfxCameraLoop()
	return 1

proc/_GfxCameraLoop()
	set waitfor = 0
	set background = 1
	while(1)
		for(var/client/C)
			GfxCameraTrack(C)
			GfxEyeFrame(C)
		sleep(1)

client/Del()
	if(istype(mob, /mob/Players))
		_WxDetachPlayer(mob)
	if(gfx_haze_emitter)
		gfx_haze_emitter.particles = null
	GfxCameraDestroy(src)
	. = ..()
