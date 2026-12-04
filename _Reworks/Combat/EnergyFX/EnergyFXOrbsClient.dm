proc/EFXOClientFX(datum/energyfx_orbs/S)
	return !istype(S, /datum/energyfx_blasts) && !istype(S, /datum/energyfx_orbs/burst)

/obj/energyfx/var/fx_ang = 0

/obj/energyfx/orb_emitter
	icon = null
	mouse_opacity = 0

/obj/energyfx/orb_flipbook
	mouse_opacity = 0

/datum/energyfx_orbs/var/list/client_fx

/datum/energyfx_orbs/proc/Emitter(particles/P, kind, list/col, ang, x, y)
	var/obj/energyfx/orb_emitter/O = new
	if(kind)
		var/obj/energyfx/tp = EFXO_PATHS[kind]
		O.plane = initial(tp.plane)
		O.blend_mode = initial(tp.blend_mode)
	if(col) O.filters = filter(type = "color", color = col)
	O.particles = P
	O.fx_w = 32
	O.fx_h = 32
	O.fx_ang = ang
	if(!client_fx) client_fx = list()
	client_fx += O
	if(!isnull(x) && EnergyFXPlace(O, x, y, zz))
		var/matrix/m = matrix()
		m.Turn(ang)
		m.Translate(x - O.fx_bx, y - O.fx_by)
		O.transform = m
	return O

/datum/energyfx_orbs/proc/Flipbook(ic, st, kind, list/col, x, y, ang, lay, w, h)
	var/obj/energyfx/orb_flipbook/O = new
	var/obj/energyfx/tp = EFXO_PATHS[kind]
	O.plane = initial(tp.plane)
	O.blend_mode = initial(tp.blend_mode)
	O.icon = ic
	O.icon_state = st
	O.color = col
	O.layer = lay
	O.fx_w = w
	O.fx_h = h
	if(!EnergyFXPlace(O, x, y, zz))
		O.loc = null
		return null
	var/ca = cos(ang)
	var/sa = sin(ang)
	O.transform = matrix(ca, -sa, x - O.fx_bx, sa, ca, y - O.fx_by)
	if(!client_fx) client_fx = list()
	client_fx += O
	return O

/datum/energyfx_orbs/proc/DropFX(obj/O)
	if(!O) return
	O.particles = null
	O.loc = null
	if(client_fx) client_fx -= O

/datum/energyfx_orbs/proc/DropClientFX()
	for(var/obj/O in client_fx)
		O.particles = null
		O.loc = null
	client_fx = null

/datum/energyfx_orbs/proc/PlaceEmitters(list/L, x, y)
	for(var/obj/energyfx/orb_emitter/O in L)
		if(!O.loc && !EnergyFXPlace(O, x, y, zz)) continue
		var/matrix/m = matrix()
		m.Turn(O.fx_ang)
		m.Translate(x - O.fx_bx, y - O.fx_by)
		O.transform = m

/particles/efxo_db_spark
	width = 320
	height = 320
	count = 40
	spawning = 0
	lifespan = generator("num", 2.5, 5)
	fadein = 0.5
	fade = 1.5
	position = generator("box", vector(60, -24, 0), vector(82, 24, 0))
	velocity = generator("box", vector(3, -1.6, 0), vector(11, 1.6, 0))
	friction = 0.2775
	scale = generator("box", vector(0.25, 1, 0), vector(0.75, 1, 0))
	grow = list(-0.06, 0)
	rotation = generator("num", -12, 12)

/particles/efxo_db_fork
	width = 360
	height = 360
	count = 20
	spawning = 0
	lifespan = generator("num", 1, 1.5)
	fade = 0.5
	position = generator("circle", 22, 74)
	velocity = vector(0, 0, 0)
	scale = generator("num", 0.95, 1.4)
	rotation = generator("num", 0, 360)

/datum/energyfx_orbs/deathball/var/list/db_fx
/datum/energyfx_orbs/deathball/var/particles/db_sp
/datum/energyfx_orbs/deathball/var/particles/db_sl
/datum/energyfx_orbs/deathball/var/particles/db_fp
/datum/energyfx_orbs/deathball/var/particles/db_fl
/datum/energyfx_orbs/deathball/var/db_z = -1
/datum/energyfx_orbs/deathball/var/db_rs = -1
/datum/energyfx_orbs/deathball/var/db_rf = -1

/datum/energyfx_orbs/deathball/proc/DbEmitter(particles/P, plane, blend, list/col, ang)
	var/obj/energyfx/orb_emitter/O = Emitter(P, null, col, ang)
	O.plane = plane
	O.blend_mode = blend
	db_fx += O

/datum/energyfx_orbs/deathball/proc/DbSetup()
	db_fx = list()
	var/list/ic = ENERGYFX_ORB_ICONS["DeathBallSpark"]
	var/list/icf = ENERGYFX_ORB_ICONS["DeathBallFork"]
	db_sp = new /particles/efxo_db_spark
	db_sp.icon = ic[1]
	db_sp.icon_state = list("0_0" = 1, "1_0" = 1, "2_0" = 1, "3_0" = 1, "4_0" = 1, "5_0" = 1)
	db_sl = new /particles/efxo_db_spark
	db_sl.icon = ic[1]
	db_sl.icon_state = list("0_1" = 1, "1_1" = 1, "2_1" = 1, "3_1" = 1, "4_1" = 1, "5_1" = 1)
	db_fp = new /particles/efxo_db_fork
	db_fp.icon = icf[1]
	db_fp.icon_state = list("0_0" = 1, "1_0" = 1, "2_0" = 1, "3_0" = 1, "4_0" = 1, "5_0" = 1, "6_0" = 1, "7_0" = 1)
	db_fl = new /particles/efxo_db_fork
	db_fl.icon = icf[1]
	db_fl.icon_state = list("0_1" = 1, "1_1" = 1, "2_1" = 1, "3_1" = 1, "4_1" = 1, "5_1" = 1, "6_1" = 1, "7_1" = 1)
	var/list/pk = EFXOPaintK(EFXOCoolK(0.8), EFXO_DB_FX_EDGE)
	var/list/lk = EFXOLightK(EFXOCoolK(0.8), EFXO_DB_FX_LC, EFXO_DB_FX_LCORE)
	for(var/i = 0 to 7)
		DbEmitter(db_sp, EFXO_WP_PLANE, BLEND_DEFAULT, pk, i * 45)
		DbEmitter(db_sl, EFXO_WL_PLANE, BLEND_ADD, lk, i * 45)
	DbEmitter(db_fp, EFXO_WP_PLANE, BLEND_DEFAULT, null, 0)
	DbEmitter(db_fl, EFXO_WL_PLANE, BLEND_ADD, EFXOLightK(1, EFXO_DB_FX_LC, EFXO_DB_FX_LCORE), 0)

/datum/energyfx_orbs/deathball/TickWork(k)
	var/ns = sparks.parts.len
	var/nb = bolts.items.len
	EmitTick(k)
	var/datum/energyfx_orbshot/O = Shot()
	if(!O || isnull(gx)) return
	if(!db_fx) DbSetup()
	var/z = ZPosK(O, k)
	if(z != db_z)
		db_z = z
		PlaceEmitters(db_fx, gx, cy0 + z)
	var/rs = (sparks.parts.len - ns) / 4
	if(rs != db_rs)
		db_rs = rs
		db_sp.spawning = rs
		db_sl.spawning = rs
	var/rf = (bolts.items.len - nb) * 2
	if(rf != db_rf)
		db_rf = rf
		db_fp.spawning = rf
		db_fl.spawning = rf

/particles/efxo_blast_spark
	width = 640
	height = 640
	count = 60
	spawning = 0
	lifespan = generator("num", 2, 4)
	fadein = 0.5
	fade = 1.5
	friction = 0.2431
	grow = list(-0.06, 0)
	rotation = generator("num", -10, 10)

/particles/efxo_blast_ember
	width = 480
	height = 480
	count = 40
	spawning = 0
	lifespan = generator("num", 4.5, 8)
	fadein = 0.5
	fade = 3.5
	velocity = generator("box", vector(-1.8, 2.4, 0), vector(1.8, 6, 0))
	scale = generator("num", 0.5, 0.9)

/datum/energyfx_orbblast3/var/cfx_k = -1
/datum/energyfx_orbblast3/var/cfx_k0 = 0
/datum/energyfx_orbblast3/var/particles/cfx_sp
/datum/energyfx_orbblast3/var/particles/cfx_em
/datum/energyfx_orbblast3/var/list/cfx_pon
/datum/energyfx_orbblast3/var/list/cfx_plive

/datum/energyfx_orbblast3/proc/ClientSetup(datum/energyfx_orbs/S, lkind)
	var/k = Re / 48
	var/list/isp = ENERGYFX_ORB_ICONS[spark_ik]
	var/list/iem = ENERGYFX_ORB_ICONS[ember_ik]
	var/kv = 0.75 + 0.25 * k
	cfx_sp = new /particles/efxo_blast_spark
	cfx_sp.icon = isp[1]
	cfx_sp.icon_state = "x"
	cfx_sp.position = generator("box", vector(Re * 0.2, -Re * 0.06, 0), vector(Re * 0.55, Re * 0.06, 0))
	cfx_sp.velocity = generator("box", vector(26 * kv, -3, 0), vector(52 * kv, 3, 0))
	cfx_sp.scale = generator("box", vector(0.5 * (0.35 + 260 * kv / 420), 0.45, 0), vector(1.05 * (0.35 + 520 * kv / 420), 0.85, 0))
	cfx_em = new /particles/efxo_blast_ember
	cfx_em.icon = iem[1]
	cfx_em.icon_state = "x"
	cfx_em.position = generator("circle", Re * 0.2, Re * 0.8)
	for(var/i = 0 to 7)
		S.Emitter(cfx_sp, lkind, lm, i * 45, x, y)
	S.Emitter(cfx_em, lkind, lm, 0, x, y)

/datum/energyfx_orbblast3/proc/ClientParticles(datum/energyfx_orbs/S, list/smoke_out, t, lkind, skind)
	var/age0 = t - kh * EFXO_TICK
	if(age0 < 0) return
	var/kt = floor(age0 / EFXO_TICK + 0.0001)
	if(kt == cfx_k) return
	var/first = (cfx_k < 0)
	cfx_k = kt
	if(first)
		cfx_k0 = kt
		ClientSetup(S, lkind)
	var/ns = (kt - cfx_k0 <= 1) ? sparks.len / 8 : 0
	if(cfx_sp.spawning != ns) cfx_sp.spawning = ns
	var/ne = (kt >= 3 && kt <= 7) ? embers.len / 2.5 : 0
	if(cfx_em.spawning != ne) cfx_em.spawning = ne
	if(smoke_out && EFXO_PUFF_ART[smoke_ik]) Puffs(S, age0, skind)

/datum/energyfx_orbblast3/proc/PuffAt(i, age)
	var/list/sm = smokes[i]
	var/q = age / sm[5]
	var/u = 1 - (1 - q) ** 2.2
	var/r = sm[2] + (sm[3] - sm[2]) * u
	var/ad = sm[1] * 57.29577951
	return list(x + cos(ad) * r, y + sin(ad) * r + sm[10] * u, sm[7] + sm[8] * age, sm[6] * (0.7 + 0.5 * u))

proc/EFXOPuffXf(obj/energyfx/O, list/a)
	var/ca = cos(a[3]) * a[4]
	var/sa = sin(a[3]) * a[4]
	return matrix(ca, -sa, a[1] - O.fx_bx, sa, ca, a[2] - O.fx_by)

/datum/energyfx_orbblast3/proc/Puffs(datum/energyfx_orbs/S, age0, skind)
	if(!cfx_pon) cfx_pon = new /list(smokes.len)
	for(var/i = 1 to smokes.len)
		if(cfx_pon[i]) continue
		var/list/sm = smokes[i]
		var/age = age0 - sm[4]
		if(age < 0) continue
		cfx_pon[i] = 1
		if(age >= sm[5]) continue
		var/list/a = PuffAt(i, age)
		var/obj/energyfx/O = S.Flipbook(EFXO_PUFF_ART[smoke_ik], "a[sm[9]]d[clamp(round(sm[5] * 100 / 9, 1), 7, 11)]", skind, null, a[1], a[2], 0, 5.4 + i * 0.0001, 48, 48)
		if(!O) continue
		O.transform = EFXOPuffXf(O, a)
		O.alpha = round(clamp(age / 0.12, 0, 1) * 255, 1)
		animate(O, transform = EFXOPuffXf(O, PuffAt(i, sm[5])), time = (sm[5] - age) * 10, easing = QUAD_EASING | EASE_OUT)
		if(O.alpha < 255) animate(O, alpha = 255, time = (0.12 - age) * 10, flags = ANIMATION_PARALLEL)
		if(!cfx_plive) cfx_plive = list()
		cfx_plive[++cfx_plive.len] = list(sm[4] + sm[5], O)
	if(!cfx_plive) return
	var/list/live = list()
	for(var/list/e in cfx_plive)
		if(age0 >= e[1])
			S.DropFX(e[2])
			continue
		live[++live.len] = e
	cfx_plive = live

/datum/energyfx_orbwake/var/cfx_i = 0
/datum/energyfx_orbwake/var/list/cfx_live

/datum/energyfx_orbwake/proc/Sprites(datum/energyfx_orbs/S, list/out, v, pre, kp, kl, list/lm, lay)
	var/list/art = EFXO_WAKE_ART[ik]
	if(!art || !art[1]) return
	while(cfx_i < segs.len)
		var/list/g = segs[cfx_i + 1]
		if(v - 2 * g[1] < 0) break
		cfx_i++
		var/obj/P = S.Flipbook(art[1], "[g[5]]_a_0", kp, null, g[2], g[3], g[4], lay, art[2], art[3])
		var/obj/L = S.Flipbook(art[1], "[g[5]]_a_1", kl, lm, g[2], g[3], g[4], 0, art[2], art[3])
		if(!cfx_live) cfx_live = list()
		cfx_live[++cfx_live.len] = list(g[1], P, L)
	while(cfx_live && cfx_live.len)
		var/list/e = cfx_live[1]
		if(v - 2 * e[1] < life40 + 1) break
		S.DropFX(e[2])
		S.DropFX(e[3])
		cfx_live.Cut(1, 2)

/particles/efxo_sparkle
	width = 320
	height = 320
	count = 40
	spawning = 0
	lifespan = generator("num", 2.5, 5.5)
	fadein = 0.5
	fade = 2
	position = generator("circle", 0, 6)
	velocity = generator("circle", 5.5, 17.5)
	friction = 0.2256
	spin = generator("num", -42, 42)
	rotation = generator("num", 0, 360)
	grow = -0.04

/datum/energyfx_orbsparkles/var/list/cfx_pend
/datum/energyfx_orbsparkles/var/list/cfx_live

/datum/energyfx_orbsparkles/proc/Sprites(datum/energyfx_orbs/S, list/out, t, pre, kind, list/lm)
	var/list/ic = ENERGYFX_ORB_ICONS[ik]
	while(cfx_pend && cfx_pend.len)
		var/list/b = cfx_pend[1]
		if(t < b[1]) break
		cfx_pend.Cut(1, 2)
		var/particles/efxo_sparkle/P = new
		P.icon = ic[1]
		P.icon_state = list("0" = 1, "1" = 1, "2" = 1, "3" = 1, "4" = 1, "5" = 1, "6" = 1, "7" = 1, "8" = 1, "9" = 1, "10" = 1, "11" = 1, "12" = 1, "13" = 1, "14" = 1, "15" = 1)
		P.scale = generator("num", sc_lo, sc_hi)
		P.spawning = b[4]
		var/obj/O = S.Emitter(P, kind, lm, 0, b[2], b[3])
		if(!cfx_live) cfx_live = list()
		cfx_live[++cfx_live.len] = list(b[1], O, P)
	if(!cfx_live) return
	var/list/keep = list()
	for(var/list/e in cfx_live)
		var/particles/P2 = e[3]
		if(P2.spawning && t >= e[1] + 0.1) P2.spawning = 0
		if(t >= e[1] + 0.7)
			S.DropFX(e[2])
			continue
		keep[++keep.len] = e
	cfx_live = keep

/particles/efxo_sputter
	width = 320
	height = 320
	count = 30
	spawning = 0
	lifespan = generator("num", 1, 2.5)
	fadein = 0.5
	fade = 1
	velocity = generator("box", vector(0.6, -14, 0), vector(17, 14, 0))
	spin = generator("num", -60, 60)
	rotation = generator("num", 0, 360)
	scale = generator("num", 0.45, 0.95)
	grow = -0.16

/datum/energyfx_orbsputter/var/list/cfx_pend
/datum/energyfx_orbsputter/var/list/cfx_live

/datum/energyfx_orbsputter/proc/Sprites(datum/energyfx_orbs/S, list/out, t, pre, kind, list/lm)
	var/list/ic = ENERGYFX_ORB_ICONS[ik]
	while(cfx_pend && cfx_pend.len)
		var/list/b = cfx_pend[1]
		if(t < b[1]) break
		cfx_pend.Cut(1, 2)
		var/particles/efxo_sputter/P = new
		P.icon = ic[1]
		var/list/cells = list()
		for(var/c = 0 to ncell - 1)
			cells["[c]"] = 1
		P.icon_state = cells
		P.position = generator("circle", 0, b[6] * 0.8)
		P.spawning = b[5]
		var/obj/O = S.Emitter(P, kind, lm, b[4] + 180, b[2], b[3])
		if(!cfx_live) cfx_live = list()
		cfx_live[++cfx_live.len] = list(b[1], O, P)
	if(!cfx_live) return
	var/list/keep = list()
	for(var/list/e in cfx_live)
		var/particles/P2 = e[3]
		if(P2.spawning && t >= e[1] + 0.1) P2.spawning = 0
		if(t >= e[1] + 0.4)
			S.DropFX(e[2])
			continue
		keep[++keep.len] = e
	cfx_live = keep

/particles/efxo_converge
	width = 400
	height = 400
	count = 40
	spawning = 0
	lifespan = generator("num", 1.5, 3)
	fadein = 0.5
	fade = 0.5
	rotation = 180
	scale = generator("box", vector(0.35, 0.45, 0), vector(0.7, 0.8, 0))
	grow = list(0.12, 0)

/datum/energyfx_orbconverge/var/cfx_n = 0
/datum/energyfx_orbconverge/var/cfx_cx
/datum/energyfx_orbconverge/var/cfx_cy
/datum/energyfx_orbconverge/var/particles/cfx_p
/datum/energyfx_orbconverge/var/list/cfx_em
/datum/energyfx_orbconverge/var/cfx_rs = -1
/datum/energyfx_orbconverge/var/cfx_kt = -1

/datum/energyfx_orbconverge/proc/Sprites(datum/energyfx_orbs/S, list/out, t, cx, cy, r_surf, pre, kind, list/lm)
	var/kt = floor(t / EFXO_TICK + 0.0001)
	if(kt == cfx_kt) return
	cfx_kt = kt
	if(!cfx_p)
		var/list/ic = ENERGYFX_ORB_ICONS[ik]
		var/rr = r_surf
		if(parts.len)
			var/list/p1 = parts[1]
			rr = p1[3] / 1.85
		cfx_p = new /particles/efxo_converge
		cfx_p.icon = ic[1]
		cfx_p.icon_state = "x"
		cfx_p.position = generator("box", vector(rr * 1.4, -rr * 0.2, 0), vector(rr * 2.3, rr * 0.2, 0))
		cfx_p.velocity = generator("box", vector(-rr * 0.1, -0.6, 0), vector(-rr * 0.04, 0.6, 0))
		cfx_p.gravity = vector(-rr * 0.36, 0, 0)
		cfx_em = list()
		for(var/i = 0 to 7)
			cfx_em += S.Emitter(cfx_p, kind, lm, i * 45, null, null)
	if(cx != cfx_cx || cy != cfx_cy)
		cfx_cx = cx
		cfx_cy = cy
		S.PlaceEmitters(cfx_em, cx, cy)
	var/rs = (parts.len - cfx_n) / 4
	cfx_n = parts.len
	if(rs != cfx_rs)
		cfx_rs = rs
		cfx_p.spawning = rs

/particles/efxo_rise
	width = 320
	height = 480
	count = 40
	spawning = 0
	lifespan = generator("num", 3, 6)
	fadein = 0.5
	fade = 2.5
	position = generator("box", vector(-14, 0, 0), vector(14, 20, 0))
	velocity = generator("box", vector(-2, 12, 0), vector(2, 32, 0))
	friction = 0.1164
	scale = generator("num", 0.35, 0.75)

/datum/energyfx_orbembers/var/cfx_n = 0
/datum/energyfx_orbembers/var/particles/cfx_p
/datum/energyfx_orbembers/var/cfx_rs = -1
/datum/energyfx_orbembers/var/cfx_kt = -1
/datum/energyfx_orbembers/var/list/cfx_xy

/datum/energyfx_orbembers/proc/Sprites(datum/energyfx_orbs/S, list/out, t, pre, kind, list/lm)
	if(!cfx_xy) return
	var/kt = floor(t / EFXO_TICK + 0.0001)
	if(kt == cfx_kt) return
	cfx_kt = kt
	if(!cfx_p)
		var/list/ic = ENERGYFX_ORB_ICONS[ik]
		cfx_p = new /particles/efxo_rise
		cfx_p.icon = ic[1]
		cfx_p.icon_state = "x"
		S.Emitter(cfx_p, kind, lm, 0, cfx_xy[1], cfx_xy[2])
	var/rs = (parts.len - cfx_n) * 2
	cfx_n = parts.len
	if(rs != cfx_rs)
		cfx_rs = rs
		cfx_p.spawning = rs
