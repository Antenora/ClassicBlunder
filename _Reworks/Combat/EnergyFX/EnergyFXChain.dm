var/energyfx_chain_issue = 0
var/energyfx_chain_births = 0
var/energyfx_chain_static_in = 0
var/energyfx_chain_static_out = 0
var/energyfx_chain_static_ticks = 0

/datum/beamfx/var/datum/efx_chain/ch

/obj/energyfx/chainroot
	icon = null

/datum/efx_chpiece
	var/key
	var/light = 0
	var/obj/energyfx/carrier/car
	var/obj/energyfx/O
	var/obj/energyfx/boost
	var/obj/energyfx/jit
	var/bst = 1
	var/bst_ax = 0
	var/bst_ay = 0
	var/B = 0
	var/cbx = 0
	var/cby = 0
	var/list/cuts
	var/list/msk
	var/mcx = 0
	var/mcy = 0
	var/qx
	var/qy
	var/xd = 0
	var/list/xm
	var/bkey
	var/pbx = 0
	var/pby = 0
	var/list/lcq
	var/lfb = 0
	var/dv
	var/list/spec
	var/shown = 0
	var/looping = 0
	var/idle = 0

/datum/efx_chbody
	var/kind = 0
	var/obj/energyfx/scr
	var/list/kids = list()
	var/list/kloop = list()
	var/list/slots = list()
	var/vlo
	var/vhi
	var/soff
	var/shown = 0
	var/looping = 0
	var/lsx
	var/lsy
	var/lang
	var/zo = 0

/datum/efx_chain
	var/obj/energyfx/chainroot/root
	var/rx = 0
	var/ry = 0
	var/list/pieces = list()
	var/list/bodies = list()
	var/list/els = list()
	var/list/el_end = list()
	var/list/el_cmt = list()
	var/static_on = 0
	var/static_f0 = 0
	var/try_after = 0
	var/forced = 0
	var/seen_uid = 0
	var/seen_rl = 0
	var/list/sig
	var/list/st_fr
	var/list/st_raw
	var/list/st_wc
	var/obj/energyfx/spk1
	var/obj/energyfx/spk2
	var/obj/energyfx/glint
	var/spk_len = -1
	var/glint_on = 0
	var/list/glint_art
	var/glint_x
	var/glint_y
	var/obj/energyfx/imp_p
	var/obj/energyfx/imp_l
	var/imp_on = 0
	var/imp_k0 = 0
	var/imp_loopk = -1
	var/imp_x = 0
	var/imp_y = 0
	var/imp_s = 1
	var/imp_a
	var/imp_out = 0
	var/list/imp_tab
	var/end_k = 0
	var/mlo
	var/mhi
	var/list/wins = list()
	var/routed = 0
	var/list/rcars = list()
	var/list/rp = list()
	var/list/rc = list()
	var/list/rl = list()

/datum/beamfx/proc/ChainCan()
	return rl ? 1 : 0

/datum/beamfx/Step()
	if(!ch_on) return ..()
	if(!ChainCan())
		ChainEscape()
		return ..()
	k++
	Tick(k)
	if(!ch) ch = new
	if(rl_g || rl_ch) ChainRouted(2 * k)
	else if(!isnull(t0))
		ChainMloTick()
		if(RLBendMode(2 * k) || RLBendMode(2 * k + 1)) ChainRouted(2 * k)
		else
			if(ch.routed) ChainUnroute()
			ChainOutput()
	CharsTick()

/datum/beamfx/Busy()
	if(ch_on && ch && (ch.rs_on || ch.rs_el.len)) return 1
	if(!ch_on) return ..()
	if(objs.len || rl_lrays.len || rl_shocks.len || rl_rbolts.len || rl_flares.len || rl_bolts.len || rl_sparks2.len) return 1
	if(!ch) return 0
	if(ch.imp_on) return 1
	for(var/key in ch.pieces)
		var/datum/efx_chpiece/PC = ch.pieces[key]
		if(PC.shown || PC.idle < 3) return 1
	for(var/key in ch.els)
		var/datum/efx_chpiece/PE = ch.els[key]
		if(PE.shown) return 1
	for(var/key in ch.bodies)
		var/datum/efx_chbody/BD = ch.bodies[key]
		if(BD.shown) return 1
	for(var/list/L in list(ch.rp, ch.rc, ch.rl))
		for(var/key in L)
			var/datum/efx_chpiece/PR = L[key]
			if(PR.shown || PR.idle < 3) return 1
	return 0

/datum/beamfx/Cleanup()
	if(ch_on && ch) ChainFree()
	..()

/datum/beamfx/proc/ChainEscape()
	if(ch) ChainFree()
	ch = null
	ch_on = 0
	rl_cf = list(list(), list())
	rl_lcf = list(list(), list())
	rl_sf = list(list(null, null), list(null, null))
	rl_sw = list(null, null)

/datum/beamfx/proc/ChainOutput()
	if(!rl) return ChainOutputTick()
	if(ch.static_on && ChainSigEq(ChainSig(2 * k)))
		ChainStaticTick(2 * k)
		return
	if(rl_pierce) return ChainOutputTick()
	ChainDynEls()
	if(!ch.dend.len) return ChainOutputTick()
	var/list/kl = rl_lrays
	var/list/kb = rl_rbolts
	var/list/sl = list()
	for(var/list/r in kl)
		if(!ch.dend["lr[r[9]]"]) sl += list(r)
	var/list/sb = list()
	for(var/list/b in kb)
		if(!ch.dend["rb[b[11]]"]) sb += list(b)
	rl_lrays = sl
	rl_rbolts = sb
	var/list/was = ch.dend.Copy()
	ChainOutputTick()
	rl_lrays = ChainDynMerge(kl, rl_lrays, "lr", 9, was)
	rl_rbolts = ChainDynMerge(kb, rl_rbolts, "rb", 11, was)

/datum/beamfx/proc/ChainOutputTick()
	var/f1 = 2 * k
	if(ch.static_on)
		if(!rl_shocks.len && ChainSigEq(ChainSig(f1)))
			ChainStaticTick(f1)
			return
		ChainLeaveStatic()
	var/list/hl = Holds()
	var/v1 = Q(f1, hl)
	var/v2 = Q(f1 + 1, hl)
	if(ch.forced)
		v1 = f1
		if(v2 < f1 + 1) v2 = v1
	var/j1 = (v1 == f1) ? 1 : 0
	var/j2 = (v2 == f1 + 1) ? 1 : 0
	var/jx = (!j1 && v2 == f1) ? 1 : 0
	var/list/M1 = ChainMutate(f1)
	var/list/el1 = ChainElRaw(f1, (j1 || jx) ? 1 : 0, M1)
	var/list/D1 = (j1 || jx) ? ChainDraw(f1, ChainFlow(f1, el1)) : null
	var/list/M2 = ChainMutate(f1 + 1)
	var/list/el2 = ChainElRaw(f1 + 1, j2, M2)
	var/list/D2 = j2 ? ChainDraw(f1 + 1, ChainFlow(f1 + 1, el2)) : null
	if(jx)
		D2 = D1
		D1 = null
	ch.forced = 0
	var/mode = 0
	if(D1 && D2) mode = 2
	else if(D1) mode = 1
	else if(D2) mode = 3
	if(!ch.root && (D1 || D2)) ChainRoot()
	if(!ch.root) return
	if(mode)
		ChainGroup(D1, D2, mode)
		ChainBody(D1, D2, mode, f1, jx ? f1 : f1 + 1)
		ChainFlash(D1, D2, mode)
		ChainEls(D1, D2, mode)
		ChainSpecks(D1 ? D1 : D2)
	ChainImpact(f1, (v1 < f1) ? 1 : 0)
	ChainSeen()
	if(mode == 1 && j1 && k >= ch.try_after && ChainQuiet(f1, f1)) ChainGoStatic(f1)

/datum/beamfx/proc/ChainSeen()
	var/top = ch.seen_uid
	for(var/datum/bfx_obj/o in objs)
		top = max(top, o.uid)
	ch.seen_uid = top
	ch.seen_rl = max(ch.seen_rl, rl_uid)

/datum/beamfx/proc/ChainRoot()
	var/obj/energyfx/chainroot/R = ChainGet(/obj/energyfx/chainroot, null)
	if(!R) return
	var/tx = floor(Ox / world.icon_size) + 1
	var/ty = floor(Oy / world.icon_size) + 1
	var/turf/T = locate(tx, ty, z)
	if(!T)
		ChainPut(R)
		return
	ChainLoc(R, T)
	ch.root = R
	ch.rx = (tx - 1) * world.icon_size
	ch.ry = (ty - 1) * world.icon_size

/datum/beamfx/proc/ChainGet(path, obj/energyfx/P)
	var/obj/energyfx/O = EnergyFXGet(path, src)
	if(!O) return null
	O.pixel_x = 0
	O.pixel_y = 0
	if(P)
		P.vis_contents += O
		O.fx_car = P
	energyfx_chain_births++
	return O

/datum/beamfx/proc/ChainPut(obj/energyfx/O)
	if(!O) return
	EnergyFXFree(O)

/datum/beamfx/proc/ChainLoc(obj/energyfx/O, turf/T)
	O.loc = T
	O.step_x = 0
	O.step_y = 0

/datum/beamfx/proc/ChainReparent(obj/energyfx/O, obj/energyfx/P)
	if(O.fx_car) O.fx_car.vis_contents -= O
	P.vis_contents += O
	O.fx_car = P

/datum/beamfx/proc/ChainFam(obj/energyfx/O, fam, st, light)
	var/ic = RLFamIcon(fam, light)
	var/list/f = BEAMFX_FAM[fam]
	if(O.icon != ic) O.icon = ic
	O.fx_w = f[2]
	O.fx_h = f[3]
	if(O.icon_state != st) O.icon_state = st

/datum/beamfx/proc/ChainBlank(obj/energyfx/O)
	O.icon = rl_carF
	O.icon_state = "b"
	O.fx_w = rl_carB
	O.fx_h = rl_carB

/datum/beamfx/proc/ChainArt(obj/energyfx/O, ic, st, w, h, nm)
	O.icon = ic
	O.icon_state = st
	O.fx_w = w
	O.fx_h = h

/datum/beamfx/proc/ChainXf(obj/energyfx/O, matrix/M)
	O.transform = M
	energyfx_chain_issue++

/datum/beamfx/proc/ChainAl(obj/energyfx/O, al)
	O.color = EFXCCol(al)
	energyfx_chain_issue++

/datum/beamfx/proc/ChainZ(obj/energyfx/O, z)
	O.layer = z

/datum/beamfx/proc/ChainPix(obj/energyfx/O, x, y)
	O.pixel_x = x
	O.pixel_y = y

/datum/beamfx/proc/ChainLook0(obj/energyfx/O, light, kt)
	O.plane = light ? ENERGYFX_SHARP_PLANE : ENERGYFX_PAINT_PLANE
	O.blend_mode = light ? BLEND_ADD : BLEND_DEFAULT
	O.appearance_flags = kt ? KEEP_TOGETHER : initial(O.appearance_flags)
	O.filters = kt ? null : RLObjFilter(light)
	O.alpha = 255

/datum/beamfx/proc/ChainHalt(obj/energyfx/O)
	animate(O)

/datum/beamfx/proc/ChainSeq(obj/energyfx/O, list/steps, lp)
	var/first = 1
	for(var/list/s in steps)
		var/sh = s[1]
		var/t = s[2]
		var/ic = null
		if(sh & 1) ic = (s[5] < 0) ? s[3] : RLFamIcon(s[3], s[5])
		var/st = s[4]
		var/matrix/M = s[6]
		var/list/col = (sh & 4) ? EFXCCol(s[7]) : null
		if(first)
			switch(sh)
				if(15) animate(O, icon = ic, icon_state = st, transform = M, color = col, layer = s[8], time = t, loop = lp, easing = JUMP_EASING, flags = ANIMATION_END_NOW)
				if(7) animate(O, icon = ic, icon_state = st, transform = M, color = col, time = t, loop = lp, easing = JUMP_EASING, flags = ANIMATION_END_NOW)
				if(3) animate(O, icon = ic, icon_state = st, transform = M, time = t, loop = lp, easing = JUMP_EASING, flags = ANIMATION_END_NOW)
				if(1) animate(O, icon = ic, icon_state = st, time = t, loop = lp, easing = JUMP_EASING, flags = ANIMATION_END_NOW)
				if(2) animate(O, transform = M, time = t, loop = lp, easing = JUMP_EASING, flags = ANIMATION_END_NOW)
				if(4) animate(O, color = col, time = t, loop = lp, easing = JUMP_EASING, flags = ANIMATION_END_NOW)
			first = 0
		else
			switch(sh)
				if(15) animate(icon = ic, icon_state = st, transform = M, color = col, layer = s[8], time = t, easing = JUMP_EASING)
				if(7) animate(icon = ic, icon_state = st, transform = M, color = col, time = t, easing = JUMP_EASING)
				if(3) animate(icon = ic, icon_state = st, transform = M, time = t, easing = JUMP_EASING)
				if(1) animate(icon = ic, icon_state = st, time = t, easing = JUMP_EASING)
				if(2) animate(transform = M, time = t, easing = JUMP_EASING)
				if(4) animate(color = col, time = t, easing = JUMP_EASING)
	energyfx_chain_issue += steps.len

/datum/beamfx/proc/ChainFade(obj/energyfx/O, t)
	animate(O, color = EFX92FoldA(EFX92_IDENTITY, 0), time = t, flags = ANIMATION_PARALLEL)
	energyfx_chain_issue++

/datum/beamfx/proc/ChainMasks(obj/energyfx/C, list/plans, cx0, cy0, list/xm)
	var/list/fl = list()
	for(var/list/p in plans)
		fl += filter(type = "alpha", icon = EFX92M2Icon(p[1]), x = p[2] - cx0, y = p[3] - cy0, flags = MASK_INVERSE)
	if(xm)
		for(var/list/x in xm)
			if(x[1] == "rs" || x[1] == "rsi") fl += filter(type = "alpha", render_source = x[2], x = x[3] - cx0, y = x[4] - cy0, flags = (x[1] == "rsi") ? MASK_INVERSE : 0)
			else fl += filter(type = "alpha", icon = EnergyFXBendIcon(x[1], x[2]), x = x[3] - cx0, y = x[4] - cy0)
	C.filters = fl
	energyfx_chain_issue++

/datum/beamfx/proc/ChainMaskAt(obj/energyfx/C, i, wx, wy, cx0, cy0)
	animate(C.filters[i], x = wx - cx0, y = wy - cy0, time = 0.5, easing = JUMP_EASING, flags = ANIMATION_END_NOW | ANIMATION_PARALLEL)
	energyfx_chain_issue++

/datum/beamfx/proc/ChainMaskTwo(obj/energyfx/C, i, x1, y1, x2, y2)
	animate(C.filters[i], x = x1, y = y1, time = 0.25, easing = JUMP_EASING, flags = ANIMATION_END_NOW | ANIMATION_PARALLEL)
	animate(C.filters[i], x = x2, y = y2, time = 0.25, easing = JUMP_EASING)
	energyfx_chain_issue += 2

/datum/beamfx/proc/ChainMutate(fi)
	var/t = FT(fi)
	if(isnull(t0) || t < t0) return null
	var/Hrv = Hr(t, fi, 0)
	if(isnull(Hrv)) return null
	var/dead = !isnull(dead_f) && fi >= dead_f
	var/firing = isnull(release_f) || fi < release_f
	var/ending = !isnull(end_t) && t >= end_t
	var/st = dead ? dead_struggle : Struggling(fi, 0)
	var/nd = RLDraw(fi)
	var/list/hg = RLHeadGeom(t, fi, Hrv, rl_pierce ? 0 : st, nd)
	var/list/Hd = hg[1]
	var/list/sn = RLSnap(hg[3], t, fi)
	var/xh = sn[1]
	if(rl_pierce)
		if(Hd["ramped"]) xh = mz - Hd["xm"] * rl_st
	else
		if(ending && isnull(rl_end_phase)) rl_end_phase = sn[2]
		if(!ending) rl_end_xh = xh
	var/bk = Back(t, fi)
	if(!rl.B) return list(xh, Hd, firing, bk)
	var/surges_on = isnull(rl.P["surges"]) ? 1 : rl.P["surges"]
	var/list/alive = list()
	for(var/oi = 1 to objs.len)
		var/datum/bfx_obj/o = objs[oi]
		var/age = t - o.t0
		if(o.kind == "surge")
			if(!surges_on) continue
			var/dd = o.d0 + o.v * age
			var/front = xh - Hd["R"] * 0.4 * rl_st
			if(age >= 0 && dd >= front)
				if(!(o.uid in rl_arrived))
					rl_arrived += o.uid
					rl_flares[++rl_flares.len] = list(o.t0 + (front - o.d0) / o.v, o.scale)
				continue
			if(!firing && dd < bk - 30) continue
			alive += o
			continue
		alive += o
	objs = alive
	var/list/keepf = list()
	for(var/list/f in rl_flares)
		if(t - f[1] > 0.25) continue
		keepf[++keepf.len] = f
	rl_flares = keepf
	return list(xh, Hd, firing, bk)

/datum/beamfx/proc/ChainElRaw(fi, draw, list/M)
	var/t = FT(fi)
	var/list/a = list()
	var/list/b = list()
	var/list/c = list()
	var/list/d = list()
	if(isnull(t0) || t < t0) return list(a, b, c, d)
	if(isnull(Hr(t, fi, 0))) return list(a, b, c, d)
	rl_draw = draw
	var/list/A = rl.A
	if(rl_pierce)
		RLBoltSprites(a, t, fi)
		RLSpark2Sprites(b, t, fi)
	else
		if(A["lrays"]) RLLraySprites(a, t, fi)
		if(A["shock"] && M) RLShockSprites(a, t, fi, M[1], M[2], M[3], M[4])
		if(A["rbolts"]) RLRootBoltSprites(b, t, fi)
		if(clash_mode && rl_cart && ChainClashOn(fi, t))
			var/datum/beamfx/lead = clash_lead ? src : partner
			if(lead && lead.rl_clash_ev && !isnull(Contact(t, fi, 0))) RLClashBolts(d, t, fi)
	rl_draw = 1
	if(draw && M && rl.B)
		for(var/datum/bfx_obj/o in objs)
			if(o.kind != "surge") continue
			var/list/r = ChainSurgeRec(o, t, fi, M[1], M[2], M[3])
			if(r) c[++c.len] = r
	return list(a, b, c, d)

/datum/beamfx/proc/ChainClashOn(fi, t)
	var/dead = !isnull(dead_f) && fi >= dead_f
	var/st = dead ? dead_struggle : Struggling(fi, 0)
	return (st && (isnull(end_t) || t < end_t)) ? 1 : 0

/datum/beamfx/proc/ChainClashRecs(list/out, t, fi)
	var/datum/beamfx/lead = clash_lead ? src : partner
	var/list/E = lead ? lead.rl_clash_ev : null
	if(!E) return
	var/c = Contact(t, fi, 0)
	if(isnull(c)) return
	var/list/balls = rl_cart["balls"]
	if(!balls) return
	var/sp = rl_clash_split
	var/sz = 0
	for(var/tp in E["pulses"])
		var/dt = t - tp
		if(dt >= 0 && dt < BEAMFX_TICK * 1.5) sz = 2
		else if(dt >= BEAMFX_TICK * 1.5 && dt < BEAMFX_TICK * 3.5) sz = max(sz, 1)
	var/list/Bl = balls[sz + 1]
	var/list/bfr = Bl["frames"]
	var/jm = BeamFXMod(RLDraw(fi), bfr.len)
	var/list/pair = bfr[jm + 1]
	var/sf = 10 * max(1, rl_cart["R"] / 34)
	var/lay = clash_lead ? 5.05 : 5.06
	var/x = WX(c)
	var/y = WY(c)
	var/pd = c + sp + sf * 0.5 + EFX92_JOIN_OV
	var/qd = c + sp
	RLRec(out, pair[1], x, y, ang, 1, 1, 1, lay, 0, 0, list(list(WX(pd), WY(pd), -ax, -ay, sf)), "cball", "cbp")
	RLRec(out, pair[2], x, y, ang, 1, 1, 1, 0, 0, 1, list(list(WX(qd), WY(qd), -ax, -ay, sf)), "cball", "cbl")
	var/list/RF = rl_cart["ring"]
	for(var/list/rr in E["rings"])
		var/j = RLAge(t, rr[1])
		if(j < 0 || j >= RF.len) continue
		var/list/rp = RF[j + 1]
		var/rpx = rr[2] + ax * (sp + 4 + EFX92_JOIN_OV)
		var/rpy = rr[3] + ay * (sp + 4 + EFX92_JOIN_OV)
		var/rqx = rr[2] + ax * sp
		var/rqy = rr[3] + ay * sp
		RLRec(out, rp[1], rr[2], rr[3], ang, 1, rr[4], 1, clash_lead ? 5.3 : 5.31, 0, 0, list(list(rpx, rpy, -ax, -ay, 8)), "cring", "cr[rr[1]]p")
		RLRec(out, rp[2], rr[2], rr[3], ang, 1, rr[4], 1, 0, 0, 1, list(list(rqx, rqy, -ax, -ay, 8)), "cring", "cr[rr[1]]l")

/datum/beamfx/proc/ChainFlow(fi, list/el)
	var/t = FT(fi)
	if(isnull(t0) || t < t0) return null
	var/Hrv = Hr(t, fi, 0)
	if(isnull(Hrv)) return null
	if(rl_pierce) return ChainFlowPierce(fi, el, t, Hrv)
	var/list/out = list()
	var/list/P = rl.P
	var/list/A = rl.A
	var/stk = rl_st
	var/dead = !isnull(dead_f) && fi >= dead_f
	var/firing = isnull(release_f) || fi < release_f
	var/ending = !isnull(end_t) && t >= end_t
	var/bk = Back(t, fi)
	var/st = dead ? dead_struggle : Struggling(fi, 0)
	var/nd = RLDraw(fi)
	var/list/heads = A["heads"]
	var/list/hg = RLHeadGeom(t, fi, Hrv, st, nd)
	var/list/Hd = hg[1]
	var/kh = hg[2]
	var/list/sn = RLSnap(hg[3], t, fi)
	var/xh = sn[1]
	var/ih = sn[2]
	var/bud_closed = (P["bud_closed"] && kh < 2) ? 1 : 0
	var/endp = rl_end_phase
	if(ending && isnull(endp)) endp = ih
	var/head_cut = xh + Hd["cut"] * stk
	var/hi_cut = head_cut
	var/lo_cut = null
	var/list/St = A["star"]
	rl_draw = 1
	if(firing && St)
		var/xb = mz
		lo_cut = xb + St["cut"] * stk
		var/al = min(1, (t - t0) / 0.04)
		var/list/sfr = St["frames"]
		var/list/pair = sfr[BeamFXMod(nd, sfr.len) + 1]
		RLPair(out, pair, WX(xb), WY(xb), 0, 1, 1, al, 4.6, 0, null, null, "star", "mz")
	else if(firing)
		var/list/Bl = A["bloom"]
		var/list/buds = A["bloom_buds"]
		if(buds && nd < buds.len) Bl = buds[nd + 1]
		var/list/sb = RLSnap(mz, t, fi)
		var/xb2 = sb[1]
		var/ib = sb[2]
		lo_cut = xb2 + Bl["cut"] * stk
		var/al2 = min(1, (t - t0) / 0.04)
		var/hp = xb2 + Bl["ox"] * stk
		var/list/bfr = Bl["frames"]
		var/list/pair2 = bfr[ib + 1]
		var/bcut = bud_closed ? min(xb2 + Bl["cut"] * stk, xh) : (xb2 + Bl["cut"] * stk)
		RLPair(out, pair2, WX(hp), WY(hp), ang, stk, 1, al2, 4.5, 0, list(RLCut(bcut + EFX92_JOIN_OV * stk, -1, stk)), list(RLCut(bcut, -1, stk)), "bloom", "bl", null, bfr, ib)
		if(A["bloom_flare"]) RLFlareSprites(out, t, fi, xb2, nd)
		if(A["rays"]) RLRaySprites(out, t, fi, al2, 1, nd)
	else
		var/q = (t - release_t) / 0.1
		if(q < 1 && St)
			var/sc = 1 - 0.85 * q
			var/al3 = (1 - q) ** 1.2
			var/list/sfr2 = St["frames"]
			var/list/pair3 = sfr2[BeamFXMod(nd, sfr2.len) + 1]
			RLPair(out, pair3, WX(mz), WY(mz), 0, sc, sc, al3, 4.6, 0, null, null, "star", "mz")
		else if(q < 1 && A["bloom_closed"])
			var/list/Bc = A["bloom_closed"]
			var/list/sb2 = RLSnap(mz, t, fi)
			var/xb3 = sb2[1]
			var/ib2 = sb2[2]
			var/sc2 = 1 - 0.85 * q
			var/al4 = (1 - q) ** 1.2
			var/hp2 = xb3 + Bc["ox"] * sc2 * stk
			var/list/bfr2 = Bc["frames"]
			RLPair(out, bfr2[ib2 + 1], WX(hp2), WY(hp2), ang, sc2 * stk, sc2, al4, 4.5, 0, null, null, "bloom", "bc", null, bfr2, ib2)
			if(A["rays"]) RLRaySprites(out, t, fi, al4, sc2, nd)
		if(!ending)
			var/list/T = A["tail"]
			var/list/stl = RLSnap(bk, t, fi)
			var/xt = stl[1]
			var/it = stl[2]
			lo_cut = xt + T["cut"] * stk
			var/closing = (kh == heads.len - 1) && (xt + P["tail_L"] * stk >= head_cut) && !rl_no_drain
			var/hp3 = xt + T["ox"] * stk
			var/list/tfr = T["frames"]
			if(!closing)
				var/tcut = min(xt + T["cut"] * stk, head_cut)
				RLPair(out, tfr[it + 1], WX(hp3), WY(hp3), ang, stk, 1, 1, 4.2, 0, list(RLCut(tcut + EFX92_JOIN_OV * stk, -1, stk)), list(RLCut(tcut, -1, stk)), "tail", "tl")
	var/closing_h = 0
	if(!firing && !ending && kh == heads.len - 1 && !rl_no_drain)
		var/list/sbk = RLSnap(bk, t, fi)
		if(sbk[1] + P["tail_L"] * stk >= head_cut) closing_h = 1
	if(!ending)
		var/list/Hsrc = Hd
		var/list/cuts = bud_closed ? list() : list(RLCut(head_cut, 1, stk))
		if(closing_h)
			var/list/sbk2 = RLSnap(bk, t, fi)
			var/Lrem = head_cut - sbk2[1]
			var/list/Ls = P["drain_L"]
			if(Lrem < Ls[1] * 0.5 * stk)
				Hsrc = A["head_closed"]
			else
				var/bi = 1
				var/bd = 1000000000
				for(var/li = 1 to Ls.len)
					var/dv = abs(Ls[li] * stk - Lrem)
					if(dv < bd)
						bd = dv
						bi = li
				var/list/DR = A["drain"]
				Hsrc = DR[bi]
			cuts = list()
		var/hp4 = xh + Hsrc["ox"] * stk
		var/list/hfr = Hsrc["frames"]
		var/list/pc = cuts.len ? list(RLCut(head_cut - EFX92_JOIN_OV * stk, 1, stk)) : list()
		var/list/hb = list(Hsrc["ox"], Hd["R"], Hd["sq"])
		RLPair(out, hfr[ih + 1], WX(hp4), WY(hp4), ang, stk, 1, 1, 5, 0, pc, cuts, "head", "hd[Hsrc == Hd ? kh : "x"]", hb, hfr, ih)
	else
		var/qe = (t - end_t) / P["erode_dt"]
		var/ei = floor(qe + 0.000001)
		var/list/E = A["erode"]
		var/list/efr = E["frames"]
		var/list/ef1 = efr[1]
		if(ei < ef1.len)
			var/xe = isnull(rl_end_xh) ? xh : rl_end_xh
			var/ph = isnull(endp) ? ih : endp
			var/list/eph = efr[ph + 1]
			var/hp5 = xe + E["ox"] * stk
			var/list/Ph = P["heads"]
			var/list/hl = Ph[Ph.len]
			RLPair(out, eph[ei + 1], WX(hp5), WY(hp5), ang, stk, 1, 1, 5, 0, null, null, "erode", "er", list(E["ox"], hl[1], hl[2]))
	if(el) out += el[1]
	var/list/reps
	if(!isnull(lo_cut) && lo_cut < hi_cut && !ending)
		var/list/cs = list(RLCut(lo_cut, 1, stk), RLCut(hi_cut, -1, stk))
		var/bd0 = dstart + LatBase(t, fi)
		reps = list(list(-1, WX(bd0), WY(bd0), ang, stk, 1, 1, 4, 0, 0, cs, "stamp", null, "sp", null, 0), list(-1, WX(bd0), WY(bd0), ang, stk, 1, 1, 0, 0, 1, cs, "stamp", null, "sl", null, 0))
		ch.wins["[fi]"] = list(lo_cut, hi_cut)
	if(A["halo"]) RLHaloSprites(out, t, fi, xh, st, ending, nd)
	if(el) out += el[2]
	if(el) out += el[3]
	var/boost = ChainFlashFlare(out, t, fi, Hrv, xh, st, ending)
	if(P["xglint"] && St) RLHitGlint(out, t, fi, Hrv, st, ending, nd)
	if(clash_mode && rl_cart && st && !ending)
		ChainClashRecs(out, t, fi)
		if(el && el.len >= 4) out += el[4]
	if(reps) out += reps
	return list(out, xh, Hd, firing, ending, boost, nd, Hrv, bk)

/datum/beamfx/proc/ChainFlowPierce(fi, list/el, t, Hrv)
	var/list/out = list()
	var/list/A = rl.A
	var/stk = rl_st
	var/firing = isnull(release_f) || fi < release_f
	var/bk = Back(t, fi)
	var/nd = RLDraw(fi)
	var/list/hg = RLHeadGeom(t, fi, Hrv, 0, nd)
	var/list/Hd = hg[1]
	var/ramped = Hd["ramped"] ? 1 : 0
	var/list/sn = RLSnap(hg[3], t, fi)
	var/ih = sn[2]
	var/xh = ramped ? (mz - Hd["xm"] * stk) : sn[1]
	var/head_cut = xh + Hd["cut"] * stk
	var/lo_cut = null
	var/list/St = A["star"]
	var/list/sfr = St["frames"]
	var/jm = BeamFXMod(nd, sfr.len)
	rl_draw = 1
	if(firing)
		var/al = min(1, (t - t0) / 0.04)
		RLPair(out, sfr[jm + 1], WX(mz), WY(mz), 0, 1, 1, al, 4.6, 0, null, null, "star", "mz")
		if(!ramped)
			var/list/Rt = A["root"]
			var/list/sb = RLSnap(mz, t, fi)
			var/xb = sb[1]
			lo_cut = xb + Rt["cut"] * stk
			var/rp_ = xb + Rt["ox"] * stk
			var/list/rfr = Rt["frames"]
			var/list/cuts = list(RLCut(min(lo_cut, head_cut), -1, stk))
			RLPair(out, rfr[sb[2] + 1], WX(rp_), WY(rp_), ang, stk, 1, 1, 4.5, 0, cuts, cuts, "root", "rt")
	else
		var/q = (t - release_t) / 0.1
		if(q < 1)
			var/sc = 1 - 0.85 * q
			var/al2 = (1 - q) ** 1.2
			RLPair(out, sfr[jm + 1], WX(mz), WY(mz), 0, sc, sc, al2, 4.6, 0, null, null, "star", "mz")
		var/list/T = A["tail"]
		var/list/stl = RLSnap(bk, t, fi)
		var/xt = stl[1]
		lo_cut = xt + T["cut"] * stk
		var/tp_ = xt + T["ox"] * stk
		var/list/tfr = T["frames"]
		var/list/cuts2 = list(RLCut(min(lo_cut, head_cut), -1, stk))
		RLPair(out, tfr[stl[2] + 1], WX(tp_), WY(tp_), ang, stk, 1, 1, 4.2, 0, cuts2, cuts2, "tail", "tl")
	var/list/hcuts = ramped ? list() : list(RLCut(head_cut, 1, stk))
	var/hp = xh + Hd["ox"] * stk
	var/list/hfr = Hd["frames"]
	RLPair(out, hfr[ih + 1], WX(hp), WY(hp), ang, stk, 1, 1, 5, 0, hcuts, hcuts, "head", "hd[hg[2]]")
	if(!isnull(lo_cut) && lo_cut < head_cut && !ramped)
		var/list/cs = list(RLCut(lo_cut, 1, stk), RLCut(head_cut, -1, stk))
		var/bd0 = dstart + LatBase(t, fi)
		ch.wins["[fi]"] = list(lo_cut, head_cut)
		out += list(list(-1, WX(bd0), WY(bd0), ang, stk, 1, 1, 4, 0, 0, cs, "stamp", null, "sp", null, 0), list(-1, WX(bd0), WY(bd0), ang, stk, 1, 1, 0, 0, 1, cs, "stamp", null, "sl", null, 0))
	var/list/boost = list(1, 0, 0)
	if(rl.B)
		if(el) out += el[3]
		boost = ChainFlashFlare(out, t, fi, Hrv, xh, 0, 0)
		RLPierceFlash(out, t, fi)
	if(el)
		out += el[1]
		out += el[2]
	return list(out, xh, Hd, firing, 0, boost, nd, Hrv, bk)

/datum/beamfx/proc/ChainWidenCtx(f)
	var/i = BeamFXMod((f - ch.static_f0) / 2, 12) + 1
	var/list/c = ch.st_wc[i]
	if(!c)
		c = list()
		var/list/raw = ch.st_raw[i]
		var/list/hd
		var/list/bl
		var/list/sm
		for(var/list/s in raw)
			if(!hd && s[RL92_BALL] && s[RL92_KIND] == 0) hd = s
			if(!bl && s[RL92_TAG] == "bloom") bl = s
			if(!sm && (s[RL92_TAG] == "stamp" || s[RL92_TAG] == "tail")) sm = s
		if(hd) c += list(hd)
		if(bl) c += list(bl)
		if(sm) c += list(sm)
		ch.st_wc[i] = c
	return c.Copy()

/datum/beamfx/proc/ChainWiden(list/all, fi, t)
	return rl_pierce ? RLWidenPierce(all, fi, t) : RLWiden(all, fi, t)

/datum/beamfx/proc/ChainFlashFlare(list/out, t, fi, Hrv, xh, st, ending)
	var/list/B = rl.B
	if(!B) return list(1, 0, 0)
	var/list/P = rl.P
	var/list/FL = B["flash"]
	var/list/FA = FL["frames"]
	var/fres = FL["res"]
	if(isnull(fres)) fres = 1
	var/jf = BeamFXMod(floor((fi - fi0) / 2), FA.len)
	var/fl = 0
	for(var/list/f in rl_flares)
		var/dt = t - f[1]
		if(dt > 0.25) continue
		if(dt >= 0 && dt < 0.2) fl = max(fl, f[2] * ((1 - dt / 0.2) ** 1.3))
	if(fl > 0.01 && !ending)
		var/ksc = P["flare_k"] * (0.75 + 0.25 * fl) / fres
		RLRec(out, FA[jf + 1], WX(xh), WY(xh), 0, ksc, ksc, min(1, 0.85 * fl), 0, 0, 1, null, "flare", "fr")
	if(st && !isnull(t_hit) && t >= t_hit)
		var/qh = HitQ(t)
		var/jit = 0.88 + 0.28 * BeamFXMod(BeamFXMod(fi, 97) * 62 + BeamFXMod(fi0, 97) * 31, 97) / 97
		var/first = max(0, 1 - (t - t_hit) / 0.18)
		var/al = (0.55 + 0.35 * qh + 0.5 * first) * (ending ? max(0, 1 - (t - end_t) / RLP("flash_end_fade", 0.2)) : 1)
		var/c = Contact(t, fi, 0)
		var/cd = isnull(c) ? (Hrv + EFX92_CONTACT) : c
		var/ksc2 = P["flash_k"] * (0.45 + 0.55 * qh + 0.3 * first) * jit / fres
		if(al > 0.01) RLRec(out, FA[jf + 1], WX(cd - 3), WY(cd - 3), 0, ksc2, ksc2, min(1, al), 0, 0, 1, null, "flash", "fs")
	return list(1 + 0.25 * fl, 0, 0)

/datum/beamfx/proc/ChainDraw(fi, list/W)
	if(!W) return null
	var/list/all = W[1]
	if(abs(rl_k - 1) > 0.000001) all = ChainWiden(all, fi, FT(fi))
	var/list/S = list()
	var/list/E = list()
	var/list/reps = list()
	var/pidx = 0
	var/fx = 0
	var/fy = 0
	for(var/list/r in all)
		var/tg = r[RL92_TAG]
		if(tg == "stamp")
			reps[++reps.len] = r
			continue
		var/si = r[RL92_ST]
		if(isnull(si) || si < 0) continue
		var/zl = 0
		if(r[RL92_KIND] == 0)
			pidx++
			zl = r[RL92_LY] + pidx * 0.000001 + RLZo()
		var/list/sp = ChainSpec(r, zl)
		if(!ChainOnMap(sp[BFX_X], sp[BFX_Y])) continue
		if(tg == "flash")
			fx = r[RL92_X]
			fy = r[RL92_Y]
		if(ChainElTag(tg))
			E[r[RL92_KEY]] = list(sp, r[RL92_CUTS])
		else if(tg == "pflash")
			S["[r[RL92_KEY]]|1"] = list(sp, r[RL92_CUTS])
		else
			S["[tg]|[r[RL92_KIND]]"] = list(sp, r[RL92_CUTS])
	var/list/b = W[6]
	return list(S, reps.len ? reps : null, E, list(b[1], fx, fy), W)

/datum/beamfx/proc/ChainSpec(list/r, zl)
	var/list/stt = rl.S[r[RL92_ST] + 1]
	var/file = stt[1] + 1
	var/a = r[RL92_ANG]
	var/ca = cos(a)
	var/sa = sin(a)
	var/sx = r[RL92_SX]
	var/sy = r[RL92_SY]
	return list(rl.fams[file], stt[2], r[RL92_KIND], r[RL92_X] + ca * sx * stt[3] - sa * sy * stt[4], r[RL92_Y] + sa * sx * stt[3] + ca * sy * stt[4], a, sx, sy, 0, r[RL92_AL], r[RL92_LY], r[RL92_OR], r[RL92_TAG], 1, null, zl, 0)

/datum/beamfx/proc/ChainOnMap(x, y)
	var/tx = floor(x / world.icon_size) + 1
	var/ty = floor(y / world.icon_size) + 1
	return (tx >= 1 && ty >= 1 && tx <= world.maxx && ty <= world.maxy) ? 1 : 0

/datum/beamfx/proc/ChainSame(list/a, list/b)
	if(!a || !b) return a == b
	var/list/sa = a[1]
	var/list/sb = b[1]
	if(!sa || !sb) return sa == sb
	for(var/i = 1 to 12)
		if(sa[i] != sb[i]) return 0
	if(sa[16] != sb[16]) return 0
	return ChainCutsEq(a[2], b[2])

/datum/beamfx/proc/ChainNear(list/a, list/b)
	if(!a || !b) return a == b
	var/list/sa = a[1]
	var/list/sb = b[1]
	if(!sa || !sb) return sa == sb
	if(sa[1] != sb[1] || sa[2] != sb[2] || sa[3] != sb[3] || sa[13] != sb[13]) return 0
	if(abs(sa[4] - sb[4]) > 0.01 || abs(sa[5] - sb[5]) > 0.01) return 0
	for(var/i = 6 to 12)
		if(abs(sa[i] - sb[i]) > 0.0001) return 0
	if(abs(sa[16] - sb[16]) > 0.0000001) return 0
	return ChainCutsEq(a[2], b[2])

/datum/beamfx/proc/ChainCutsEq(list/a, list/b)
	var/na = a ? a.len : 0
	var/nb = b ? b.len : 0
	if(na != nb) return 0
	if(!na) return 1
	for(var/i = 1 to na)
		var/list/x = a[i]
		var/list/y = b[i]
		if(abs(x[1] - y[1]) > 0.01 || abs(x[2] - y[2]) > 0.01) return 0
		if(abs(x[3] - y[3]) > 0.00001 || abs(x[4] - y[4]) > 0.00001 || abs(x[5] - y[5]) > 0.0001) return 0
	return 1

/datum/beamfx/proc/ChainAlphaOf(list/sp)
	return clamp(sp[BFX_ALPHA] * 255, 0, 255)

/datum/beamfx/proc/ChainPieceNew(key, list/sp, list/cuts, list/xm)
	var/datum/efx_chpiece/PC = new
	PC.key = key
	PC.light = sp[BFX_LIGHT]
	PC.xm = xm
	if((cuts && cuts.len) || xm)
		var/obj/energyfx/carrier/C = ChainGet(/obj/energyfx/carrier, ch.root)
		if(!C) return null
		PC.car = C
		PC.B = rl_carB
		ChainBlank(C)
		ChainLook0(C, PC.light, 1)
		ChainZ(C, sp[BFX_ZL])
		var/obj/energyfx/O = ChainGet(PC.light ? /obj/energyfx/rlsharp : /obj/energyfx/rlpaint, C)
		if(!O)
			ChainPieceFree(PC)
			return null
		PC.O = O
		ChainLook0(O, PC.light, 0)
		ChainFam(O, sp[BFX_FAM], sp[BFX_ST], PC.light)
		ChainZ(O, sp[BFX_ZL])
		ChainCarPlace(PC, sp)
		ChainCarMasks(PC, cuts, sp)
	else
		var/obj/energyfx/O2 = ChainGet(PC.light ? /obj/energyfx/rlsharp : /obj/energyfx/rlpaint, ch.root)
		if(!O2) return null
		PC.O = O2
		ChainLook0(O2, PC.light, 0)
		ChainFam(O2, sp[BFX_FAM], sp[BFX_ST], PC.light)
		ChainZ(O2, sp[BFX_ZL])
		O2.fx_bx = ch.rx + O2.fx_w / 2
		O2.fx_by = ch.ry + O2.fx_h / 2
	ChainAl(PC.O, 0)
	PC.shown = 0
	return PC

/datum/beamfx/proc/ChainCarPlace(datum/efx_chpiece/PC, list/sp)
	var/B = PC.B
	PC.cbx = floor(sp[BFX_X]) - B / 2
	PC.cby = floor(sp[BFX_Y]) - B / 2
	ChainPix(PC.car, PC.cbx - ch.rx, PC.cby - ch.ry)
	PC.O.fx_bx = PC.cbx + PC.O.fx_w / 2
	PC.O.fx_by = PC.cby + PC.O.fx_h / 2

/datum/beamfx/proc/ChainPlans(list/cuts, list/sp)
	var/list/out = list()
	for(var/list/c in cuts)
		var/list/pl = EFX92CutPlan(c, sp[BFX_X], sp[BFX_Y])
		out += list(list(pl[1], pl[2], pl[3]), list(pl[4], pl[5], pl[6]))
	return out

/datum/beamfx/proc/ChainCarMasks(datum/efx_chpiece/PC, list/cuts, list/sp)
	var/cx0 = PC.cbx + PC.B / 2
	var/cy0 = PC.cby + PC.B / 2
	var/list/pl = ChainPlans(cuts, sp)
	ChainMasks(PC.car, pl, cx0, cy0, PC.xm)
	PC.msk = pl
	PC.mcx = cx0
	PC.mcy = cy0
	PC.qx = sp[BFX_X]
	PC.qy = sp[BFX_Y]
	PC.cuts = cuts

/datum/beamfx/proc/ChainCarSync(datum/efx_chpiece/PC, list/sp, list/cuts)
	if(!PC.car || !sp) return
	var/moved = abs(sp[BFX_X] - (PC.cbx + PC.B / 2)) > world.icon_size * 3 / 2 || abs(sp[BFX_Y] - (PC.cby + PC.B / 2)) > world.icon_size * 3 / 2
	if(moved)
		ChainCarPlace(PC, sp)
		PC.xd = 1
	if(moved && PC.xm) ChainCarMasks(PC, cuts, sp)
	else if(moved || sp[BFX_X] != PC.qx || sp[BFX_Y] != PC.qy || !ChainCutsEq(cuts, PC.cuts)) ChainCarMoveMasks(PC, cuts, sp)
	if(PC.car.layer != sp[BFX_ZL]) ChainZ(PC.car, sp[BFX_ZL])

/datum/beamfx/proc/ChainCarMoveMasks(datum/efx_chpiece/PC, list/cuts, list/sp)
	var/cx0 = PC.cbx + PC.B / 2
	var/cy0 = PC.cby + PC.B / 2
	var/list/pl = ChainPlans(cuts, sp)
	var/same = (PC.msk && PC.msk.len == pl.len) ? 1 : 0
	if(same)
		for(var/i = 1 to pl.len)
			var/list/a = pl[i]
			var/list/b = PC.msk[i]
			if(a[1] != b[1]) same = 0
	if(!same)
		ChainMasks(PC.car, pl, cx0, cy0, PC.xm)
	else
		for(var/i = 1 to pl.len)
			var/list/a2 = pl[i]
			var/list/b2 = PC.msk[i]
			if(abs((a2[2] - cx0) - (b2[2] - PC.mcx)) > 0.000001 || abs((a2[3] - cy0) - (b2[3] - PC.mcy)) > 0.000001) ChainMaskAt(PC.car, i, a2[2], a2[3], cx0, cy0)
	PC.msk = pl
	PC.mcx = cx0
	PC.mcy = cy0
	PC.qx = sp[BFX_X]
	PC.qy = sp[BFX_Y]
	PC.cuts = cuts

/datum/beamfx/proc/ChainCarTwo(datum/efx_chpiece/PC, list/c1, list/c2, list/sp1, list/sp2)
	var/cx0 = PC.cbx + PC.B / 2
	var/cy0 = PC.cby + PC.B / 2
	var/list/p1 = ChainPlans(c1, sp1)
	var/list/p2 = ChainPlans(c2, sp2)
	var/same = (PC.msk && PC.msk.len == p1.len && p1.len == p2.len) ? 1 : 0
	if(same)
		for(var/i = 1 to p1.len)
			var/list/a = p1[i]
			var/list/b = p2[i]
			var/list/m = PC.msk[i]
			if(a[1] != b[1] || a[1] != m[1]) same = 0
	if(!same)
		ChainMasks(PC.car, p2, cx0, cy0, PC.xm)
		PC.msk = p2
		PC.mcx = cx0
		PC.mcy = cy0
		PC.qx = sp2[BFX_X]
		PC.qy = sp2[BFX_Y]
		PC.cuts = c2
		return
	for(var/i = 1 to p1.len)
		var/list/a2 = p1[i]
		var/list/b2 = p2[i]
		var/list/m2 = PC.msk[i]
		var/ax = a2[2] - cx0
		var/ay = a2[3] - cy0
		var/bx = b2[2] - cx0
		var/by = b2[3] - cy0
		if(abs(ax - bx) > 0.000001 || abs(ay - by) > 0.000001) ChainMaskTwo(PC.car, i, ax, ay, bx, by)
		else if(abs(ax - (m2[2] - PC.mcx)) > 0.000001 || abs(ay - (m2[3] - PC.mcy)) > 0.000001) ChainMaskAt(PC.car, i, a2[2], a2[3], cx0, cy0)
	PC.msk = p2
	PC.mcx = cx0
	PC.mcy = cy0
	PC.qx = sp2[BFX_X]
	PC.qy = sp2[BFX_Y]
	PC.cuts = c2

/datum/beamfx/proc/ChainXOf(datum/efx_chpiece/PC, list/sp)
	var/list/f = BEAMFX_FAM[sp[BFX_FAM]]
	var/bx = PC.car ? PC.cbx : (PC.bkey ? PC.pbx : ch.rx)
	var/by = PC.car ? PC.cby : (PC.bkey ? PC.pby : ch.ry)
	return BeamFXXform(sp, bx + f[2] / 2, by + f[3] / 2)

/datum/beamfx/proc/ChainPieceSet(datum/efx_chpiece/PC, list/sp)
	var/obj/energyfx/O = PC.O
	var/list/o = PC.spec
	if(!o || o[1] != sp[1] || o[2] != sp[2]) ChainFam(O, sp[BFX_FAM], sp[BFX_ST], PC.light)
	if(O.layer != sp[BFX_ZL]) ChainZ(O, sp[BFX_ZL])
	if(PC.xd || !o || !PC.shown || o[1] != sp[1] || abs(o[4] - sp[4]) > 0.000001 || abs(o[5] - sp[5]) > 0.000001 || abs(o[6] - sp[6]) > 0.000001 || abs(o[7] - sp[7]) > 0.000001 || abs(o[8] - sp[8]) > 0.000001)
		ChainXf(O, ChainXOf(PC, sp))
		PC.xd = 0
	if(!o || !PC.shown || abs(o[10] - sp[10]) > 0.000001) ChainAl(O, ChainAlphaOf(sp))
	PC.spec = sp
	PC.shown = 1
	PC.idle = 0

/datum/beamfx/proc/ChainPieceHide(datum/efx_chpiece/PC)
	ChainPieceStop(PC)
	if(PC.shown)
		ChainAl(PC.O, 0)
		PC.shown = 0
	PC.idle++

/datum/beamfx/proc/ChainPieceStop(datum/efx_chpiece/PC)
	if(!PC.looping) return
	ChainHalt(PC.O)
	if(PC.jit)
		ChainHalt(PC.jit)
		ChainXf(PC.jit, matrix())
	PC.looping = 0

/datum/beamfx/proc/ChainStepOf(datum/efx_chpiece/PC, list/sp, t)
	if(!sp) return list(4, t, null, null, 0, null, 0)
	return list(7, t, sp[BFX_FAM], sp[BFX_ST], PC.light, ChainXOf(PC, sp), ChainAlphaOf(sp))

/datum/beamfx/proc/ChainPieceTwo(datum/efx_chpiece/PC, list/sp1, list/sp2)
	if(!sp1 || !sp2 || sp1[BFX_ZL] == sp2[BFX_ZL]) return ChainPieceTwoSameZ(PC, sp1, sp2)
	ChainPieceStop(PC)
	var/list/s1 = ChainStepOf(PC, sp1, 0.25)
	var/list/s2 = ChainStepOf(PC, sp2, 0.25)
	if(PC.car)
		if(PC.O.layer != sp1[BFX_ZL]) ChainZ(PC.O, sp1[BFX_ZL])
		ChainZTwo(PC.car, sp1[BFX_ZL], sp2[BFX_ZL])
		ChainSeq(PC.O, list(s1, s2), 1)
	else
		s1[1] = 15
		s1 += sp1[BFX_ZL]
		s2[1] = 15
		s2 += sp2[BFX_ZL]
		ChainSeq(PC.O, list(s1, s2), 1)
	PC.spec = sp2
	PC.shown = 1
	PC.idle = 0

/datum/beamfx/proc/ChainPieceTwoSameZ(datum/efx_chpiece/PC, list/sp1, list/sp2)
	ChainPieceStop(PC)
	if(sp1)
		if(PC.O.layer != sp1[BFX_ZL]) ChainZ(PC.O, sp1[BFX_ZL])
	else if(sp2)
		if(PC.O.layer != sp2[BFX_ZL]) ChainZ(PC.O, sp2[BFX_ZL])
	ChainSeq(PC.O, list(ChainStepOf(PC, sp1, 0.25), ChainStepOf(PC, sp2, 0.25)), 1)
	if(sp2)
		PC.spec = sp2
		PC.shown = 1
	else
		PC.shown = 0
	PC.idle = 0

/datum/beamfx/proc/ChainLook(datum/efx_chpiece/PC, list/e1, list/e2, mode)
	var/list/a
	var/list/b
	if(mode == 1)
		a = e1
		b = e1
	else if(mode == 2)
		a = e1
		b = e2
	else
		a = PC.shown ? list(PC.spec, PC.cuts) : null
		b = e2
	if(PC.looping)
		ChainPieceStop(PC)
		PC.shown = 1
	if(ChainSame(a, b))
		if(!b)
			ChainPieceHide(PC)
			return
		ChainCarSync(PC, b[1], b[2])
		ChainPieceSet(PC, b[1])
		return
	if(PC.car)
		if(a && b)
			ChainCarSync(PC, a[1], a[2])
			var/list/sa = a[1]
			var/list/sb = b[1]
			if(sa[BFX_X] != sb[BFX_X] || sa[BFX_Y] != sb[BFX_Y] || !ChainCutsEq(a[2], b[2])) ChainCarTwo(PC, a[2], b[2], sa, sb)
		else if(a)
			ChainCarSync(PC, a[1], a[2])
		else if(b)
			ChainCarSync(PC, b[1], b[2])
	ChainPieceTwo(PC, a ? a[1] : null, b ? b[1] : null)

/datum/beamfx/proc/ChainPieceLoop(datum/efx_chpiece/PC, list/frames)
	var/list/steps = list()
	var/list/sp0 = frames[1]
	if(PC.O.layer != sp0[BFX_ZL]) ChainZ(PC.O, sp0[BFX_ZL])
	for(var/list/sp in frames)
		steps += list(ChainStepOf(PC, sp, 0.5))
	ChainSeq(PC.O, steps, -1)
	PC.looping = 1
	PC.shown = 1
	PC.idle = 0
	PC.spec = frames[frames.len]

/datum/beamfx/proc/ChainPieceFree(datum/efx_chpiece/PC)
	if(PC.O)
		PC.O.filters = null
		ChainPut(PC.O)
	if(PC.jit) ChainPut(PC.jit)
	if(PC.boost) ChainPut(PC.boost)
	if(PC.car)
		PC.car.filters = null
		PC.car.icon = null
		PC.car.icon_state = null
		ChainPix(PC.car, 0, 0)
		PC.car.appearance_flags = initial(PC.car.appearance_flags)
		ChainPut(PC.car)
	PC.O = null
	PC.car = null
	PC.boost = null
	PC.jit = null
	PC.shown = 0
	PC.looping = 0

/datum/beamfx/proc/ChainGroupKeys(list/S1, list/S2)
	var/list/keys = list()
	for(var/list/S in list(S1, S2))
		for(var/key in S)
			if(findtext(key, "flash|") == 1 || findtext(key, "flare|") == 1) continue
			keys[key] = 1
	for(var/key in ch.pieces)
		if(findtext(key, "flash|") == 1 || findtext(key, "flare|") == 1) continue
		keys[key] = 1
	return keys

/datum/beamfx/proc/ChainGroup(list/D1, list/D2, mode)
	var/list/S1 = D1 ? D1[1] : null
	var/list/S2 = D2 ? D2[1] : null
	for(var/key in ChainGroupKeys(S1, S2))
		var/list/e1 = S1 ? S1[key] : null
		var/list/e2 = S2 ? S2[key] : null
		var/datum/efx_chpiece/PC = ch.pieces[key]
		var/list/cc = ChainCutsOf((mode == 3) ? null : e1, e2)
		if(PC && !PC.car && cc)
			ChainPieceFree(PC)
			ch.pieces -= key
			PC = null
		if(!PC)
			var/list/first = (mode == 3) ? e2 : (e1 ? e1 : e2)
			if(!first) continue
			PC = ChainPieceNew(key, first[1], cc)
			if(!PC) continue
			ch.pieces[key] = PC
		ChainLook(PC, e1, e2, mode)
		if(!PC.shown && PC.idle >= 3)
			ChainPieceFree(PC)
			ch.pieces -= key

/datum/beamfx/proc/ChainCutsOf(list/e1, list/e2)
	if(e1 && length(e1[2])) return e1[2]
	if(e2 && length(e2[2])) return e2[2]
	return null

/datum/beamfx/proc/ChainOff(fi)
	var/P = S * rl.np
	var/u = LatBase(FT(fi), fi)
	return u - P * floor(u / P)

/datum/beamfx/proc/ChainBodyCuts(list/rep)
	var/list/cs = list()
	for(var/list/c in rep[RL92_CUTS])
		cs += list(list((c[1] - Ox) * ax + (c[2] - Oy) * ay, ((c[3] * ax + c[4] * ay) > 0) ? 1 : -1, c[5] / 2 + 1))
	return cs

/datum/beamfx/proc/ChainStampOut(list/cs, e0, e1)
	for(var/list/c in cs)
		if(c[2] > 0)
			if(e1 < c[1] - c[3]) return 1
		else
			if(e0 > c[1] + c[3]) return 1
	return 0

/datum/beamfx/proc/ChainStampIn(list/cs, e0, e1)
	for(var/list/c in cs)
		if(c[2] > 0)
			if(e0 <= c[1] + c[3]) return 0
		else
			if(e1 >= c[1] - c[3]) return 0
	return 1

/datum/beamfx/proc/ChainBodyPlan(list/rep, fi)
	RLStampExtent()
	var/base = dstart + ChainOff(fi)
	var/sx = rep[RL92_SX]
	var/e0 = base + rl_se0 * sx
	var/e1 = base + rl_se1 * sx
	var/list/cs = ChainBodyCuts(rep)
	var/ga = -1000000
	var/gd = 1000000
	for(var/list/c in cs)
		if(c[2] > 0) ga = max(ga, ceil((c[1] - c[3] - e1) / S))
		else gd = min(gd, floor((c[1] + c[3] - e0) / S))
	if(ga < -100000 || gd > 100000 || gd < ga - 4) return list(base, list(), null, null)
	var/ma = ga - 3
	while(ma <= gd + 3 && ChainStampOut(cs, e0 + S * ma, e1 + S * ma)) ma++
	var/mlo = ChainMloAt(fi)
	if(!isnull(mlo))
		var/mm = mlo + rl.np * floor(LatBase(FT(fi), fi) / (S * rl.np))
		if(ma < mm) ma = mm
	var/md = gd + 3
	while(md >= ma && ChainStampOut(cs, e0 + S * md, e1 + S * md)) md--
	if(!isnull(ch.mhi))
		var/mh = ch.mhi + rl.np * floor(LatBase(FT(fi), fi) / (S * rl.np))
		if(md > mh) md = mh
	if(md < ma) return list(base, list(), null, null)
	var/ilo = null
	var/ihi = null
	var/mi = ma
	while(mi <= md && !ChainStampIn(cs, e0 + S * mi, e1 + S * mi)) mi++
	if(mi <= md)
		ilo = mi
		var/mj = md
		while(mj >= mi && !ChainStampIn(cs, e0 + S * mj, e1 + S * mj)) mj--
		ihi = mj
	var/lo = null
	var/hi = null
	var/list/wn = ch.wins["[fi]"]
	if(wn)
		lo = wn[1]
		hi = wn[2]
	else
		for(var/list/c2 in cs)
			if(c2[2] > 0) lo = isnull(lo) ? c2[1] : max(lo, c2[1])
			else hi = isnull(hi) ? c2[1] : min(hi, c2[1])
	var/list/edges = list()
	var/elo = isnull(ilo) ? md : (ilo - 1)
	for(var/m = ma to elo)
		if(!ChainWinOut(base + S * m, lo, hi)) edges += m
	if(!isnull(ihi))
		for(var/m2 = ihi + 1 to md)
			if(!ChainWinOut(base + S * m2, lo, hi)) edges += m2
	return list(base, edges, ilo, ihi)

/datum/beamfx/proc/ChainMlo(kk)
	var/qn = 2 * kk
	var/now = FT(qn)
	return ceil((Back(now + BEAMFX_TICK, qn + 2) - S - dstart - LatBase(now + BEAMFX_TICK, qn + 2)) / S)

/datum/beamfx/proc/ChainMloTick()
	var/v = ChainMlo(k)
	if(isnull(ch.mlo) || v < ch.mlo) ch.mlo = v
	var/qn = 2 * k
	var/now = FT(qn)
	var/h0 = hlog_h.len ? hlog_h[hlog_h.len] : 0
	var/hr = Hr(now + BEAMFX_TICK, qn + 2, 0)
	if(!hr) hr = h0
	var/h = floor((max(h0, hr) + S + BEAMFX_CONTACT - dstart - LatBase(now, qn)) / S)
	if(isnull(ch.mhi) || h > ch.mhi) ch.mhi = h
	for(var/key in ch.wins.Copy())
		if(text2num(key) < qn - 4) ch.wins -= key

/datum/beamfx/proc/ChainWinOut(dd, lo, hi)
	return ((!isnull(lo) && dd + S < lo) || (!isnull(hi) && dd - S > hi)) ? 1 : 0

/datum/beamfx/proc/ChainMloAt(fi)
	var/top = floor(fi / 2)
	if(top <= k) return ch.mlo
	if(ch.mloc_k != k)
		ch.mloc_k = k
		ch.mloc = list()
	var/n = ch.mloc.len
	while(n < top - k)
		var/v = ChainMlo(k + n + 1)
		var/prev = n ? ch.mloc[n] : ch.mlo
		ch.mloc += isnull(prev) ? v : min(prev, v)
		n++
	return ch.mloc[top - k]

/datum/beamfx/proc/ChainEdgeSpecs(list/rep, list/plan, kind)
	var/list/out = list()
	var/base = plan[1]
	var/list/ed = plan[2]
	var/ilo = plan[3]
	var/nl = 0
	for(var/m in ed)
		if(isnull(ilo) || m < ilo) nl++
	for(var/i = 1 to ed.len)
		var/m = ed[i]
		var/key
		if(i <= nl) key = "L[i - 1]"
		else key = "H[ed.len - i]"
		out[key] = list(RLStampSpec(m, base + S * m, rep, kind), rep[RL92_CUTS])
	return out

/datum/beamfx/proc/ChainScrollXform(off)
	var/d0 = dstart + off
	return matrix(1, 0, WX(d0) - (ch.rx + rl_carB / 2), 0, 1, WY(d0) - (ch.ry + rl_carB / 2))

/datum/beamfx/proc/ChainKidXform(obj/energyfx/K, m, sx, sy, list/stt, a)
	var/ca = cos(a)
	var/sa = sin(a)
	var/ux = S * m + sx * stt[3]
	var/uy = sy * stt[4]
	return matrix(ca * sx, -sa * sy, rl_carB / 2 - K.fx_w / 2 + ca * ux - sa * uy, sa * sx, ca * sy, rl_carB / 2 - K.fx_h / 2 + sa * ux + ca * uy)

/datum/beamfx/proc/ChainKid(datum/efx_chbody/BD, m, sx, sy)
	var/list/stamps = rl.A["stamps"]
	var/list/pr = stamps[BeamFXMod(m, rl.np) + 1]
	var/si = pr[BD.kind + 1]
	if(si < 0) return null
	var/list/stt = rl.S[si + 1]
	var/file = stt[1] + 1
	var/obj/energyfx/K = ChainGet(BD.kind ? /obj/energyfx/rlsharp : /obj/energyfx/rlpaint, BD.scr)
	if(!K) return null
	ChainLook0(K, BD.kind, 0)
	ChainFam(K, rl.fams[file], stt[2], BD.kind)
	ChainZ(K, BD.kind ? 0 : 4 + (m + 500) * 0.00001 + RLZo())
	ChainXf(K, ChainKidXform(K, m, sx, sy, stt, BD.lang))
	ChainAl(K, 0)
	return K

/datum/beamfx/proc/ChainBodyNew(kind)
	var/datum/efx_chbody/BD = new
	BD.kind = kind
	BD.zo = RLZo()
	var/obj/energyfx/M = ChainGet(kind ? /obj/energyfx/rlsharp : /obj/energyfx/rlpaint, ch.root)
	if(!M) return null
	ChainLook0(M, kind, 0)
	M.filters = null
	ChainBlank(M)
	ChainZ(M, kind ? 0 : 4 + RLZo())
	ChainAl(M, 255)
	BD.scr = M
	return BD

/datum/beamfx/proc/ChainBodyKids(datum/efx_chbody/BD, sx, sy, a, mlo, mhi)
	if(isnull(BD.lsx) || abs(BD.lsx - sx) > 0.000001 || abs(BD.lsy - sy) > 0.000001 || isnull(BD.lang) || abs(BD.lang - a) > 0.000001)
		for(var/key in BD.kids)
			ChainPut(BD.kids[key])
		BD.kids = list()
		BD.kloop = list()
		BD.vlo = null
		BD.vhi = null
		BD.lsx = sx
		BD.lsy = sy
		BD.lang = a
	var/zo = RLZo()
	if(!BD.kind && BD.zo != zo)
		for(var/key2 in BD.kids)
			ChainZ(BD.kids[key2], 4 + (text2num(key2) + 500) * 0.00001 + zo)
		ChainZ(BD.scr, 4 + zo)
		BD.zo = zo
	if(isnull(mlo)) return
	for(var/m = mlo to mhi)
		if(BD.kids["[m]"]) continue
		var/obj/energyfx/K = ChainKid(BD, m, sx, sy)
		if(K) BD.kids["[m]"] = K

/datum/beamfx/proc/ChainKidVis(datum/efx_chbody/BD, list/p1, list/p2, mode)
	var/c0 = BD.vlo
	var/c1 = BD.vhi
	var/a0
	var/a1
	var/b0
	var/b1
	if(mode == 3)
		a0 = c0
		a1 = c1
	else if(p1)
		a0 = p1[3]
		a1 = p1[4]
	if(mode == 1)
		b0 = a0
		b1 = a1
	else if(p2)
		b0 = p2[3]
		b1 = p2[4]
	var/lo = null
	var/hi = null
	var/l2 = null
	var/h2 = null
	var/full = (isnull(c0) || isnull(a0) || isnull(b0)) ? 1 : 0
	for(var/v in list(c0, a0, b0))
		if(isnull(v)) continue
		lo = isnull(lo) ? v : min(lo, v)
		l2 = isnull(l2) ? v : max(l2, v)
	for(var/w in list(c1, a1, b1))
		if(isnull(w)) continue
		hi = isnull(hi) ? w : max(hi, w)
		h2 = isnull(h2) ? w : min(h2, w)
	if(isnull(lo))
		BD.vlo = b0
		BD.vhi = b1
		return
	var/list/cand = list()
	if(full)
		for(var/m = lo to hi)
			cand += m
	else
		for(var/m2 = lo to l2)
			cand += m2
		for(var/m3 = h2 to hi)
			if(m3 > l2) cand += m3
	for(var/m in cand)
		var/obj/energyfx/K = BD.kids["[m]"]
		if(!K) continue
		var/cur = (!isnull(c0) && m >= c0 && m <= c1) ? 1 : 0
		var/va = (!isnull(a0) && m >= a0 && m <= a1) ? 1 : 0
		var/vb = (!isnull(b0) && m >= b0 && m <= b1) ? 1 : 0
		if(va == vb)
			if(cur != va) ChainAl(K, va ? 255 : 0)
		else
			ChainSeq(K, list(list(4, 0.25, null, null, 0, null, va ? 255 : 0), list(4, 0.25, null, null, 0, null, vb ? 255 : 0)), 1)
	BD.vlo = b0
	BD.vhi = b1

/datum/beamfx/proc/ChainBody(list/D1, list/D2, mode, f1, f2)
	for(var/kind = 0 to 1)
		var/list/r1 = (D1 && D1[2]) ? D1[2] : null
		var/list/r2 = (D2 && D2[2]) ? D2[2] : null
		var/list/rep1 = (r1 && r1.len > kind) ? r1[kind + 1] : null
		var/list/rep2 = (r2 && r2.len > kind) ? r2[kind + 1] : null
		var/datum/efx_chbody/BD = ch.bodies["[kind]"]
		if(!BD)
			if(!rep1 && !rep2) continue
			BD = ChainBodyNew(kind)
			if(!BD) continue
			ch.bodies["[kind]"] = BD
		ChainBodyApply(BD, rep1, f1, rep2, f2, mode)

/datum/beamfx/proc/ChainBodyApply(datum/efx_chbody/BD, list/rep1, d1, list/rep2, d2, mode)
	var/list/a = (mode == 3) ? null : rep1
	var/list/b = (mode == 1) ? rep1 : rep2
	if(BD.looping)
		ChainHalt(BD.scr)
		BD.looping = 0
		BD.soff = null
	var/list/p1 = a ? ChainBodyPlan(a, d1) : null
	var/list/p2 = null
	if(b) p2 = (mode == 1) ? p1 : ChainBodyPlan(b, d2)
	var/list/ref = a ? a : b
	if(ref)
		var/mlo = null
		var/mhi = null
		for(var/list/p in list(p1, p2))
			if(isnull(p[3])) continue
			mlo = isnull(mlo) ? p[3] : min(mlo, p[3])
			mhi = isnull(mhi) ? p[4] : max(mhi, p[4])
		ChainBodyKids(BD, ref[RL92_SX], ref[RL92_SY], ref[RL92_ANG], mlo, mhi)
		var/o1 = a ? ChainOff(d1) : BD.soff
		var/o2 = o1
		if(mode != 1 && b) o2 = ChainOff(d2)
		if(isnull(o1) || abs(o1 - o2) < 0.000001)
			if(isnull(BD.soff) || abs(BD.soff - o2) > 0.000001 || !BD.shown) ChainXf(BD.scr, ChainScrollXform(o2))
		else
			ChainSeq(BD.scr, list(list(2, 0.25, null, null, 0, ChainScrollXform(o1), null), list(2, 0.25, null, null, 0, ChainScrollXform(o2), null)), 1)
		BD.soff = o2
		BD.shown = 1
	else if(BD.shown && mode != 3)
		ChainXf(BD.scr, matrix(1, 0, 100000, 0, 1, 100000))
		BD.shown = 0
		BD.soff = null
	ChainKidVis(BD, p1, p2, mode)
	var/list/E1 = (a && p1) ? ChainEdgeSpecs(a, p1, BD.kind) : list()
	var/list/E2 = list()
	if(b && p2) E2 = (mode == 1) ? E1 : ChainEdgeSpecs(b, p2, BD.kind)
	var/list/keys = list()
	for(var/key in E1)
		keys[key] = 1
	for(var/key in E2)
		keys[key] = 1
	for(var/key in BD.slots)
		keys[key] = 1
	for(var/key in keys)
		var/list/e1 = E1[key]
		var/list/e2 = E2[key]
		var/datum/efx_chpiece/PS = BD.slots[key]
		if(!PS)
			var/list/first = (mode == 3) ? e2 : (e1 ? e1 : e2)
			if(!first) continue
			PS = ChainPieceNew("b[BD.kind]:[key]", first[1], first[2])
			if(!PS) continue
			BD.slots[key] = PS
		ChainLook(PS, (mode == 3) ? null : e1, e2, mode)
		if(!PS.shown && PS.idle >= 3)
			ChainPieceFree(PS)
			BD.slots -= key

/datum/beamfx/proc/ChainBoostNew(datum/efx_chpiece/PC)
	var/obj/energyfx/G = ChainGet(/obj/energyfx/rlsharp, ch.root)
	if(!G) return
	ChainLook0(G, 1, 0)
	G.filters = null
	ChainBlank(G)
	ChainZ(G, 0)
	ChainAl(G, 255)
	PC.boost = G
	ChainReparent(PC.O, G)
	PC.O.fx_bx = ch.rx + PC.O.fx_w / 2
	PC.O.fx_by = ch.ry + PC.O.fx_h / 2
	PC.bst = 1

/datum/beamfx/proc/ChainBoostM(datum/efx_chpiece/PC, b, x, y)
	var/cx = ch.rx + PC.O.fx_w / 2
	var/cy = ch.ry + PC.O.fx_h / 2
	return matrix(b, 0, (1 - b) * (x - cx), 0, b, (1 - b) * (y - cy))

/datum/beamfx/proc/ChainBoostSet(datum/efx_chpiece/PC, b, x, y)
	var/obj/energyfx/G = PC.boost
	if(!G) return
	if(abs(b - 1) < 0.000001)
		if(PC.bst != 1)
			ChainXf(G, matrix())
			PC.bst = 1
		return
	if(PC.bst == b && PC.bst_ax == x && PC.bst_ay == y) return
	ChainXf(G, ChainBoostM(PC, b, x, y))
	PC.bst = b
	PC.bst_ax = x
	PC.bst_ay = y

/datum/beamfx/proc/ChainBoostEq(list/a, list/b)
	if(abs(a[1] - 1) < 0.000001 && abs(b[1] - 1) < 0.000001) return 1
	return (abs(a[1] - b[1]) < 0.000001 && abs(a[2] - b[2]) < 0.000001 && abs(a[3] - b[3]) < 0.000001) ? 1 : 0

/datum/beamfx/proc/ChainBoostTwo(datum/efx_chpiece/PC, list/b1, list/b2)
	var/obj/energyfx/G = PC.boost
	if(!G) return
	ChainSeq(G, list(list(2, 0.25, null, null, 0, ChainBoostM(PC, b1[1], b1[2], b1[3]), null), list(2, 0.25, null, null, 0, ChainBoostM(PC, b2[1], b2[2], b2[3]), null)), 1)
	PC.bst = b2[1]
	PC.bst_ax = b2[2]
	PC.bst_ay = b2[3]

/datum/beamfx/proc/ChainFlash(list/D1, list/D2, mode)
	var/list/S1 = D1 ? D1[1] : null
	var/list/S2 = D2 ? D2[1] : null
	var/list/b1 = D1 ? D1[4] : null
	var/list/b2 = D2 ? D2[4] : null
	for(var/tg in list("flare", "flash"))
		var/key = "[tg]|1"
		var/list/e1 = S1 ? S1[key] : null
		var/list/e2 = S2 ? S2[key] : null
		var/datum/efx_chpiece/PC = ch.pieces[key]
		if(!PC)
			var/list/first = (mode == 3) ? e2 : (e1 ? e1 : e2)
			if(!first) continue
			PC = ChainPieceNew(key, first[1], first[2])
			if(!PC) continue
			ch.pieces[key] = PC
			if(tg == "flash") ChainBoostNew(PC)
		if(tg == "flash" && PC.boost)
			if(mode == 3)
				if(b2 && !ChainBoostEq(list(PC.bst, PC.bst_ax, PC.bst_ay), b2)) ChainBoostTwo(PC, list(PC.bst, PC.bst_ax, PC.bst_ay), b2)
			else
				var/list/ba = e1 ? b1 : b2
				var/list/bb = (mode == 1) ? b1 : b2
				if(ba && bb && mode == 2 && e1 && e2 && !ChainBoostEq(ba, bb)) ChainBoostTwo(PC, ba, bb)
				else if(bb) ChainBoostSet(PC, bb[1], bb[2], bb[3])
				else if(ba) ChainBoostSet(PC, ba[1], ba[2], ba[3])
		ChainLook(PC, e1, e2, mode)
		if(!PC.shown && PC.idle >= 3)
			ChainPieceFree(PC)
			ch.pieces -= key

/datum/beamfx/proc/ChainEls(list/D1, list/D2, mode)
	var/list/E1 = D1 ? D1[3] : null
	var/list/E2 = D2 ? D2[3] : null
	var/list/keys = list()
	for(var/list/E in list(E1, E2))
		for(var/key in E)
			keys[key] = 1
	for(var/key in ch.els)
		keys[key] = 1
	for(var/key in keys)
		var/list/e1 = E1 ? E1[key] : null
		var/list/e2 = E2 ? E2[key] : null
		var/datum/efx_chpiece/PE = ch.els[key]
		var/list/cc = ChainCutsOf((mode == 3) ? null : e1, e2)
		if(PE && !PE.car && cc)
			ChainPieceFree(PE)
			ch.els -= key
			PE = null
		if(!PE)
			var/list/first = (mode == 3) ? e2 : (e1 ? e1 : e2)
			if(!first) continue
			PE = ChainPieceNew(key, first[1], cc)
			if(!PE) continue
			ch.els[key] = PE
		ChainLook(PE, e1, e2, mode)
		if(!PE.shown && PE.idle >= 3)
			ChainPieceFree(PE)
			ch.els -= key

/datum/beamfx/proc/ChainSurgeRec(datum/bfx_obj/o, t, fi, xh, list/Hd, firing)
	var/surges_on = isnull(rl.P["surges"]) ? 1 : rl.P["surges"]
	if(!surges_on || !rl.B) return null
	var/list/P = rl.P
	var/list/Sg = rl.B["surge"]
	var/list/sa_ = RLP("surge_a", list(8, 40))
	var/age = t - o.t0
	if(age < 0) return null
	var/dd = o.d0 + o.v * age
	var/front = xh - Hd["R"] * 0.4 * rl_st
	if(dd >= front) return null
	if(!firing && dd < Back(t, fi) - 30) return null
	var/a = BeamFXSstep(mz + sa_[1] * rl_st, mz + sa_[2] * rl_st, dd) * (1 - BeamFXSstep(front - 10 * rl_st, front, dd))
	if(a <= 0.002) return null
	var/hp = dd + Sg["ox"] * rl_st
	var/dc
	var/soft
	if(firing)
		dc = mz + 4 * rl_st
		soft = 8 * rl_st
	else
		dc = Back(t, fi) + P["tail_L"] * 0.5 * rl_st
		soft = P["tail_L"] * rl_st
	var/list/sfr = Sg["frames"]
	return list(sfr[BeamFXMod(o.seq, sfr.len) + 1], WX(hp), WY(hp), ang, rl_st, 0.85 + 0.15 * o.scale, a * min(1, o.scale), 0, 0, 1, list(list(WX(dc), WY(dc), ax, ay, soft)), "surge", null, "su[o.uid]", null, 0)

/datum/beamfx/proc/ChainImpact(f1, held = 0)
	EFXCData()
	var/clash = (clash_mode && partner && rl_cart) ? 1 : 0
	var/list/I = clash ? ChainClashTab() : EFXC_IMPACT[rl.key]
	if(ch.imp_on && ch.imp_tab != I)
		ChainImpactHide()
	if(ch.imp_on && ch.imp_loopk == k) ChainImpactLoop(I)
	var/want = (I && (clash || !clash_mode) && isnull(end_t) && !isnull(t_hit) && FT(f1 + 1) >= t_hit && Struggling(f1, 0)) ? 1 : 0
	if(!want)
		if(ch.imp_on && !ch.imp_out) ChainImpactOut()
		if(ch.imp_on && ch.imp_out && k >= ch.imp_out) ChainImpactHide()
		return
	var/list/an = ChainImpactBend(ChainImpactAnchor(f1), f1)
	if(!ch.imp_on) ChainImpactShow(I, an[1], an[2], an[3], an[4], held)
	else if(abs(an[1] - ch.imp_x) > 0.001 || abs(an[2] - ch.imp_y) > 0.001 || abs(an[3] - ch.imp_s) > 0.000001 || abs(an[4] - ch.imp_a) > 0.000001) ChainImpactMove(I, an[1], an[2], an[3], an[4])

/datum/beamfx/proc/ChainClashTab()
	var/list/T = EFXC_CLASH[rl.key]
	if(!T) return null
	var/lv = (gain < 0.85) ? 1 : ((gain < 1.15) ? 2 : 3)
	if(T[lv]) return T[lv]
	if(T[2]) return T[2]
	return T[1] ? T[1] : T[3]

/datum/beamfx/proc/ChainImpactAnchor(fi)
	var/t = FT(fi)
	var/c = Contact(t, fi, 0)
	var/Hrv = Hr(t, fi, 0)
	var/cd = isnull(c) ? (Hrv + EFX92_CONTACT) : c
	if(abs(rl_k - 1) < 0.000001) return list(WX(cd), WY(cd), 1)
	var/st = Struggling(fi, 0)
	var/nd = RLDraw(fi)
	var/list/hg = RLHeadGeom(t, fi, Hrv, st, nd)
	var/list/Hd = hg[1]
	var/list/sn = RLSnap(hg[3], t, fi)
	var/hf = sn[1] + Hd["R"] * Hd["sq"] * rl_st
	var/list/Ph = rl.P["heads"]
	var/list/hl = Ph[Ph.len]
	var/kc = EFX92KbOf(rl_k, rl.P["rp"], hl[1])
	var/dd = hf + kc * (cd - hf)
	return list(WX(dd), WY(dd), kc)

/datum/beamfx/proc/ChainImpactBend(list/an, fi)
	if(RLBendMode(fi) != 1) return list(an[1], an[2], an[3], ang)
	var/dd = (an[1] - Ox) * ax + (an[2] - Oy) * ay
	var/lat = (an[1] - Ox) * nx + (an[2] - Oy) * ny
	var/list/E = bgeo.Eval(bgeo.SofD(dd))
	return list(E[1] - E[4] * lat, E[2] + E[3] * lat, an[3], arctan(E[3], E[4]))

/datum/beamfx/proc/ChainImpactXform(list/I, x, y, s, a)
	var/w = I[4]
	var/h = I[5]
	var/ca = cos(a)
	var/sa = sin(a)
	var/ox = (I[2] + w / 2) * s
	var/oy = (I[3] + h / 2) * s
	return matrix(ca * s, -sa * s, x + ca * ox - sa * oy - (ch.rx + w / 2), sa * s, ca * s, y + sa * ox + ca * oy - (ch.ry + h / 2))

/datum/beamfx/proc/ChainImpactObj(kind)
	var/obj/energyfx/O = kind ? ch.imp_l : ch.imp_p
	if(O) return O
	O = ChainGet(kind ? /obj/energyfx/rlsharp : /obj/energyfx/rlpaint, ch.root)
	if(!O) return null
	ChainLook0(O, kind, 0)
	if(kind) ch.imp_l = O
	else ch.imp_p = O
	return O

/datum/beamfx/proc/ChainImpactShow(list/I, x, y, s, a, held = 0)
	var/N = I[8]
	for(var/kind = 0 to 1)
		var/obj/energyfx/O = ChainImpactObj(kind)
		if(!O) return
		var/list/ons = kind ? I[10] : I[9]
		var/pre = kind ? "r" : "q"
		ChainArt(O, ons[1], "[pre]0", I[4], I[5], "IMP:[rl.key]:[kind]")
		ChainZ(O, kind ? 0 : 5.4 + RLZo())
		ChainXf(O, ChainImpactXform(I, x, y, s, a))
		ChainAl(O, 255)
		var/list/steps = list()
		for(var/i = 0 to N - 1)
			if(held && i == 0) steps += list(list(4, 0.25, null, null, 0, null, 0))
			else if(held && i == 1) steps += list(list(7, 0.25, ons[2], "[pre]1", -1, ChainImpactXform(I, x, y, s, a), 255))
			else steps += list(list(1, 0.25, ons[i + 1], "[pre][i]", -1, null, null))
		ChainSeq(O, steps, 1)
	ch.imp_on = 1
	ch.imp_out = 0
	ch.imp_tab = I
	ch.imp_k0 = k
	ch.imp_loopk = k + N / 2
	ch.imp_x = x
	ch.imp_y = y
	ch.imp_s = s
	ch.imp_a = a

/datum/beamfx/proc/ChainImpactLoop(list/I)
	var/L = I[1]
	var/j0 = I[11]
	for(var/kind = 0 to 1)
		var/obj/energyfx/O = kind ? ch.imp_l : ch.imp_p
		if(!O) continue
		var/list/ics = kind ? I[7] : I[6]
		var/pre = kind ? "l" : "p"
		var/list/steps = list()
		for(var/i = 0 to L - 1)
			var/j = BeamFXMod(j0 + i, L)
			steps += list(list(1, 0.5, ics[j + 1], "[pre][j]", -1, null, null))
		ChainSeq(O, steps, -1)
	ch.imp_loopk = -1

/datum/beamfx/proc/ChainImpactMove(list/I, x, y, s, a)
	for(var/obj/energyfx/O in list(ch.imp_p, ch.imp_l))
		ChainXf(O, ChainImpactXform(I, x, y, s, a))
	ch.imp_x = x
	ch.imp_y = y
	ch.imp_s = s
	ch.imp_a = a

/datum/beamfx/proc/ChainImpactOut()
	for(var/obj/energyfx/O in list(ch.imp_p, ch.imp_l))
		ChainFade(O, 2.5)
	ch.imp_out = k + 6

/datum/beamfx/proc/ChainImpactHide()
	for(var/obj/energyfx/O in list(ch.imp_p, ch.imp_l))
		ChainHalt(O)
		ChainAl(O, 0)
	ch.imp_on = 0
	ch.imp_out = 0
	ch.imp_loopk = -1

/datum/beamfx/proc/ChainSpecks(list/D)
	if(!D || rl_pierce) return
	var/list/W = D[5]
	var/list/reps = D[2]
	var/Hrv = W[8]
	var/lo = isnull(release_t) ? (mz + 24) : (W[9] + 12)
	var/L = (reps && !W[5] && !s_dead) ? max(0, Hrv - lo) : 0
	if(abs(L - ch.spk_len) > 8 || (L <= 0 && ch.spk_len > 0))
		ChainSpeckSet(lo, L)
		ch.spk_len = L
	var/want = (!isnull(t_hit) && Struggling(2 * k, 0) && isnull(end_t)) ? 1 : 0
	if(want != ch.glint_on || (want && (ch.glint_art != rl_gspark || clash_mode)))
		ChainGlintSet(want)
		ch.glint_on = want

/datum/beamfx/proc/ChainSpeckSet(lo, L)
	var/list/gs = rl_gspark
	if(!gs || !gs.len) return
	for(var/side in list(1, -1))
		var/obj/energyfx/E = (side > 0) ? ch.spk1 : ch.spk2
		if(L < 40)
			if(E && E.particles)
				var/particles/beamfx_speck/PP0 = E.particles
				PP0.spawning = 0
			continue
		if(!E)
			E = ChainGet(/obj/energyfx/rlsharp, ch.root)
			if(!E) return
			var/list/stt = rl.S[gs[1] + 1]
			var/list/fam = BEAMFX_FAM[rl.fams[stt[1] + 1]]
			E.icon = null
			E.blend_mode = BLEND_ADD
			E.color = null
			E.alpha = 255
			var/particles/beamfx_speck/PP = new
			PP.icon = fam[1]
			var/list/sts = list()
			for(var/idx in gs)
				var/list/s2 = rl.S[idx + 1]
				sts += s2[2]
			PP.icon_state = sts
			PP.lifespan = generator("num", 2.2, 4.2)
			PP.fadein = 1
			PP.fade = 1.5
			PP.friction = 0
			PP.grow = list(0, 0)
			PP.scale = list(0.85, 0.85)
			PP.bound1 = vector(-4000, -4000, -10)
			PP.bound2 = vector(4000, 4000, 10)
			E.particles = PP
			if(side > 0) ch.spk1 = E
			else ch.spk2 = E
		var/particles/beamfx_speck/P2 = E.particles
		var/list/sl = RLP("spark_lat", list(1, 7))
		var/rp = rl.P["rp"]
		P2.width = ceil(L + 2 * 64)
		P2.height = 96
		P2.count = ceil(RLP("spark_rate", 0.25) * L / world.icon_size * 10) + 20
		P2.spawning = RLP("spark_rate", 0.25) * L / world.icon_size
		P2.position = generator("box", vector(-L / 2, side * (rp + sl[1]), 0), vector(L / 2 - 12, side * (rp + sl[2]), 0))
		P2.velocity = generator("box", vector(Vs * 0.025, side * 0.4, 0), vector(Vs * 0.07, side * 1.2, 0))
		E.transform = matrix(cos(ang), -sin(ang), WX(lo + L / 2) - ch.rx - 16, sin(ang), cos(ang), WY(lo + L / 2) - ch.ry - 16)
		energyfx_chain_issue++

/datum/beamfx/proc/ChainGlintSet(on)
	var/list/gs = rl_gspark
	if(!gs || !gs.len) return
	if(!on)
		if(ch.glint && ch.glint.particles)
			var/particles/beamfx_speck/PP0 = ch.glint.particles
			PP0.spawning = 0
		return
	var/c = Contact(FT(2 * k), 2 * k, 0)
	if(isnull(c)) return
	var/obj/energyfx/E = ch.glint
	if(E && ch.glint_art != gs)
		var/list/stt0 = rl.S[gs[1] + 1]
		var/list/fam0 = BEAMFX_FAM[rl.fams[stt0[1] + 1]]
		var/particles/beamfx_speck/PA = E.particles
		PA.icon = fam0[1]
		var/list/sts0 = list()
		for(var/idx0 in gs)
			var/list/s3 = rl.S[idx0 + 1]
			sts0 += s3[2]
		PA.icon_state = sts0
		ch.glint_art = gs
		energyfx_chain_issue++
	if(!E)
		E = ChainGet(/obj/energyfx/rlsharp, ch.root)
		if(!E) return
		E.icon = null
		E.blend_mode = BLEND_ADD
		E.color = null
		E.alpha = 255
		var/list/stt = rl.S[gs[1] + 1]
		var/list/fam = BEAMFX_FAM[rl.fams[stt[1] + 1]]
		var/particles/beamfx_speck/PP = new
		PP.icon = fam[1]
		var/list/sts = list()
		for(var/idx in gs)
			var/list/s2 = rl.S[idx + 1]
			sts += s2[2]
		PP.icon_state = sts
		ch.glint_art = gs
		PP.width = 400
		PP.height = 400
		PP.count = 120
		PP.lifespan = generator("num", 2.5, 5)
		PP.fadein = 0.3
		PP.fade = 2
		PP.friction = 0.15
		PP.grow = list(-0.05, -0.05)
		PP.scale = list(0.95, 0.95)
		PP.position = generator("circle", 6, 14)
		PP.velocity = generator("circle", 9, 26)
		E.particles = PP
		ch.glint = E
	var/list/G = rl.P["glint"]
	var/particles/beamfx_speck/P2 = E.particles
	var/sp = G["per_tick"] * 2 * ((clash_mode && rl_cart) ? 2 : 1)
	if(P2.spawning != sp) P2.spawning = sp
	var/gx = WX(c - 4) - ch.rx - 16
	var/gy = WY(c - 4) - ch.ry - 16
	if(isnull(ch.glint_x) || abs(gx - ch.glint_x) > 0.000001 || abs(gy - ch.glint_y) > 0.000001)
		E.transform = matrix(1, 0, gx, 0, 1, gy)
		ch.glint_x = gx
		ch.glint_y = gy
		energyfx_chain_issue++

/datum/beamfx/proc/ChainQuiet(v1, v2)
	if(v2 != v1 || BeamFXMod(v1, 2)) return 0
	if(!isnull(release_t) || !isnull(dead_t) || !isnull(end_t) || clash_mode) return 0
	if(hlog_h.len < 3) return 0
	if(abs(hlog_h[hlog_h.len] - hlog_h[hlog_h.len - 2]) > 0.001) return 0
	var/t = FT(v1)
	if(t - t0 < 0.3) return 0
	if(!isnull(t_hit) && t < t_hit + 0.3) return 0
	var/list/hl = Holds()
	for(var/f = v1, f <= v1 + 26, f++)
		if(Q(f, hl) != f - BeamFXMod(f, 2)) return 0
	return 1

/datum/beamfx/proc/ChainSig(f1)
	return list(hlog_h.len ? hlog_h[hlog_h.len] : null, Struggling(f1, 0), t_hit, release_t, release_f, fly_t, swallow_t, end_t, end_H, dead_t, s_dead, s_blocked, s_clash, clash_mode, partner ? 1 : 0, s_off, target_d, st_f, rm_ih, rm_ir, Ox, Oy, d, ang, mz, rl_k, rl_st)

/datum/beamfx/proc/ChainSigEq(list/a)
	var/list/b = ch.sig
	if(!a || !b || a.len != b.len) return 0
	for(var/i = 1 to a.len)
		var/x = a[i]
		var/y = b[i]
		if(isnum(x) && isnum(y))
			if(abs(x - y) > 0.000001) return 0
		else if(x != y) return 0
	return 1

/datum/beamfx/proc/ChainAhead(list/frames, v1, n)
	while(frames.len < n)
		var/f = v1 + 2 * frames.len
		var/list/W = ChainFlow(f, null)
		if(!W) return 0
		var/list/D = ChainDraw(f, W)
		frames += list(D)
	return 1

/datum/beamfx/proc/ChainPeriod(list/frames, key, v1)
	var/list/F0 = frames[1]
	var/list/S0 = F0[1]
	var/list/e = S0[key]
	for(var/p in list(12, 24, 36, 48))
		if(!ChainAhead(frames, v1, p + 2)) return 0
		var/list/Fa = frames[p + 1]
		var/list/Fb = frames[2]
		var/list/Fc = frames[p + 2]
		var/list/Sa = Fa[1]
		var/list/Sb = Fb[1]
		var/list/Sc = Fc[1]
		if(!ChainNear(e, Sa[key]) || !ChainNear(Sb[key], Sc[key])) continue
		for(var/j = 1 to p - 1)
			var/list/Fj = frames[j + 1]
			var/list/Sj = Fj[1]
			var/list/ej = Sj[key]
			if(!e && !ej) continue
			if(!e || !ej || !ChainCutsEq(e[2], ej[2])) return 0
		return p
	return 0

/datum/beamfx/proc/ChainRepEq(list/a, list/b)
	if(!a || !b) return a == b
	if(a.len != b.len) return 0
	for(var/i = 1 to a.len)
		var/list/x = a[i]
		var/list/y = b[i]
		if(!ChainCutsEq(x[RL92_CUTS], y[RL92_CUTS])) return 0
		if(abs(x[RL92_ANG] - y[RL92_ANG]) > 0.0001 || abs(x[RL92_SX] - y[RL92_SX]) > 0.000001 || abs(x[RL92_SY] - y[RL92_SY]) > 0.000001 || abs(x[RL92_AL] - y[RL92_AL]) > 0.000001) return 0
	return 1

/datum/beamfx/proc/ChainFrontOf(list/D)
	var/list/W = D[5]
	var/list/Hd = W[3]
	return W[2] - Hd["R"] * 0.4 * rl_st

/datum/beamfx/proc/ChainGoStatic(v1)
	if(ch.dend.len)
		for(var/id in ch.dend)
			var/list/d = ch.dend[id]
			for(var/key in d[2])
				var/datum/efx_chpiece/PE = ch.dels[key]
				if(!PE) continue
				ch.dels -= key
				ch.els[key] = PE
			ch.el_end[id] = d[1]
		ch.dend = list()
		ch.dels = list()
	var/list/frames = list()
	if(!ChainAhead(frames, v1, 14))
		ch.try_after = k + 4
		return
	var/list/F0 = frames[1]
	var/list/F12 = frames[13]
	var/list/S0 = F0[1]
	for(var/j = 2 to 13)
		var/list/Fj = frames[j]
		if(!ChainRepEq(F0[2], Fj[2]))
			ch.try_after = k + 4
			return
	var/list/W0 = F0[5]
	var/list/W12 = F12[5]
	if(W0[4] != W12[4] || abs(ChainFrontOf(F0) - ChainFrontOf(F12)) > 0.01)
		ch.try_after = k + 4
		return
	var/list/keys = ChainGroupKeys(S0, null)
	var/list/per = list()
	for(var/key in keys)
		var/p = ChainPeriod(frames, key, v1)
		if(!p)
			ch.try_after = k + 4
			return
		per[key] = p
	var/list/bplan = ChainBodyStaticPlan(frames, v1)
	if(!bplan)
		ch.try_after = k + 4
		return
	var/datum/efx_chpiece/PF = ch.pieces["flash|1"]
	var/flash = (PF && S0["flash|1"]) ? 1 : 0
	if(flash && !PF.jit) ChainJitNew(PF)
	if(flash && !PF.jit)
		ch.try_after = k + 4
		return
	var/list/st = list()
	var/list/raw = list()
	for(var/j = 1 to 12)
		var/list/Fj2 = frames[j]
		var/list/Wj = Fj2[5]
		st += list(list(Wj[2], Wj[3], Wj[4], Wj[9]))
		raw += list(Wj[1])
	ch.st_fr = st
	ch.st_raw = raw
	ch.st_wc = new /list(12)
	ch.static_f0 = v1
	for(var/key in keys)
		var/datum/efx_chpiece/PC = ch.pieces[key]
		if(!PC) continue
		if(!S0[key])
			ChainPieceFree(PC)
			ch.pieces -= key
			continue
		var/list/loopf = list()
		for(var/j = 1 to per[key])
			var/list/Fj3 = frames[j]
			var/list/Sj = Fj3[1]
			var/list/ej = Sj[key]
			loopf += list(ej[1])
		ChainPieceLoop(PC, loopf)
	ChainBodyStatic(bplan, v1)
	if(flash) ChainFlashStatic(PF, v1)
	ChainElStaticAll(v1)
	ch.sig = ChainSig(2 * k)
	ch.static_on = 1
	energyfx_chain_static_in++

/datum/beamfx/proc/ChainBodyStaticPlan(list/frames, v1)
	var/list/out = list()
	var/list/F0 = frames[1]
	var/list/r0 = F0[2]
	for(var/kind = 0 to 1)
		var/list/rep0 = (r0 && r0.len > kind) ? r0[kind + 1] : null
		var/datum/efx_chbody/BD = ch.bodies["[kind]"]
		if(!rep0)
			out += list(null)
			continue
		if(!BD) return null
		var/list/plans = list()
		for(var/j = 0 to 11)
			plans += list(ChainBodyPlan(rep0, v1 + 2 * j))
		var/list/p0 = plans[1]
		var/list/ed0 = p0[2]
		var/b0 = p0[1]
		for(var/j = 2 to 12)
			var/list/pj = plans[j]
			var/list/edj = pj[2]
			if(edj.len != ed0.len) return null
			for(var/i = 1 to ed0.len)
				if(abs((pj[1] + S * edj[i]) - (b0 + S * ed0[i])) > 0.01) return null
		out += list(list(rep0, plans))
	return out

/datum/beamfx/proc/ChainBodyStatic(list/bplan, v1)
	for(var/kind = 0 to 1)
		var/datum/efx_chbody/BD = ch.bodies["[kind]"]
		if(!BD) continue
		var/list/bp = bplan[kind + 1]
		if(!bp)
			if(BD.shown)
				ChainXf(BD.scr, matrix(1, 0, 100000, 0, 1, 100000))
				BD.shown = 0
			for(var/ks in BD.slots)
				ChainPieceFree(BD.slots[ks])
			BD.slots = list()
			continue
		var/list/rep = bp[1]
		var/list/plans = bp[2]
		var/mlo = null
		var/mhi = null
		var/lmax = null
		var/hmin = null
		var/allv = 1
		for(var/list/p in plans)
			if(isnull(p[3]))
				allv = 0
				continue
			mlo = isnull(mlo) ? p[3] : min(mlo, p[3])
			mhi = isnull(mhi) ? p[4] : max(mhi, p[4])
			lmax = isnull(lmax) ? p[3] : max(lmax, p[3])
			hmin = isnull(hmin) ? p[4] : min(hmin, p[4])
		var/ov0 = BD.vlo
		var/ov1 = BD.vhi
		var/list/had = BD.kids.Copy()
		ChainBodyKids(BD, rep[RL92_SX], rep[RL92_SY], rep[RL92_ANG], mlo, mhi)
		var/list/ss = list()
		for(var/j = 0 to 11)
			ss += list(list(2, 0.5, null, null, 0, ChainScrollXform(ChainOff(v1 + 2 * j)), null))
		ChainSeq(BD.scr, ss, -1)
		BD.looping = 1
		BD.shown = 1
		BD.soff = ChainOff(v1 + 22)
		for(var/key in BD.kids)
			var/m = text2num(key)
			var/obj/energyfx/K = BD.kids[key]
			var/full = (allv && !isnull(lmax) && m >= lmax && m <= hmin) ? 1 : 0
			var/none = (isnull(mlo) || m < mlo || m > mhi) ? 1 : 0
			if(full || none)
				var/same = (had[key] == K) ? 1 : 0
				var/cur = (same && !isnull(ov0) && !isnull(ov1) && m >= ov0 && m <= ov1) ? 1 : 0
				if(BD.kloop[key])
					ChainHalt(K)
					BD.kloop -= key
					ChainAl(K, full ? 255 : 0)
				else if(cur != full || !same || isnull(ov0))
					ChainAl(K, full ? 255 : 0)
				continue
			var/list/vis = list()
			var/n = 0
			for(var/list/p2 in plans)
				var/v = (!isnull(p2[3]) && m >= p2[3] && m <= p2[4]) ? 1 : 0
				vis += v
				n += v
			if(BD.kloop[key]) ChainHalt(K)
			if(n == 12 || n == 0)
				ChainAl(K, n ? 255 : 0)
				BD.kloop -= key
			else
				var/list/ks2 = list()
				for(var/v2 in vis)
					ks2 += list(list(4, 0.5, null, null, 0, null, v2 ? 255 : 0))
				ChainSeq(K, ks2, -1)
				BD.kloop[key] = 1
		var/list/pl = plans[12]
		BD.vlo = pl[3]
		BD.vhi = pl[4]
		var/list/eps = list()
		for(var/list/pj in plans)
			eps += list(ChainEdgeSpecs(rep, pj, kind))
		var/list/want = eps[1]
		for(var/key2 in BD.slots.Copy())
			if(want[key2]) continue
			ChainPieceFree(BD.slots[key2])
			BD.slots -= key2
		for(var/key3 in want)
			var/list/e = want[key3]
			var/datum/efx_chpiece/PS = BD.slots[key3]
			if(!PS)
				PS = ChainPieceNew("b[kind]:[key3]", e[1], e[2])
				if(!PS) continue
				BD.slots[key3] = PS
			ChainPieceStop(PS)
			ChainCarSync(PS, e[1], e[2])
			var/zl = 0
			if(!kind)
				var/rank = text2num(copytext(key3, 2))
				if(copytext(key3, 1, 2) == "L") zl = 4 + ((isnull(mlo) ? 0 : mlo) - 40 + rank + 500) * 0.00001 + RLZo()
				else zl = 4 + ((isnull(mhi) ? 0 : mhi) + 40 - rank + 500) * 0.00001 + RLZo()
			if(PS.car.layer != zl) ChainZ(PS.car, zl)
			if(PS.O.layer != zl) ChainZ(PS.O, zl)
			var/list/sl = list()
			var/list/lastsp
			for(var/list/epj in eps)
				var/list/ek = epj[key3]
				var/list/sp = ek ? ek[1] : null
				sl += list(ChainStepOf(PS, sp, 0.5))
				lastsp = sp
			ChainSeq(PS.O, sl, -1)
			PS.looping = 1
			PS.shown = 1
			PS.idle = 0
			PS.spec = lastsp

/datum/beamfx/proc/ChainJitNew(datum/efx_chpiece/PC)
	var/obj/energyfx/G = PC.boost
	if(!G) return
	var/obj/energyfx/J = ChainGet(/obj/energyfx/rlsharp, G)
	if(!J) return
	ChainLook0(J, 1, 0)
	J.filters = null
	ChainBlank(J)
	ChainZ(J, 0)
	ChainAl(J, 255)
	PC.jit = J
	ChainReparent(PC.O, J)

/datum/beamfx/proc/ChainFlashStatic(datum/efx_chpiece/PC, v1)
	if(abs(rl_k - 1) < 0.000001) return ChainFlashStaticNarrow(PC, v1)
	var/list/FL = rl.B["flash"]
	var/list/FA = FL["frames"]
	var/fres = FL["res"]
	if(isnull(fres)) fres = 1
	var/obj/energyfx/J = PC.jit
	var/t = FT(v1)
	var/c = Contact(t, v1, 0)
	var/cd = isnull(c) ? (Hr(t, v1, 0) + EFX92_CONTACT) : c
	var/k0 = rl.P["flash_k"] / fres
	var/n = FA.len
	var/list/raw0 = list()
	RLRec(raw0, FA[1], WX(cd - 3), WY(cd - 3), 0, k0, k0, 0.9, 0, 0, 1, null, "flash", "fs")
	var/list/raw = list()
	for(var/list/r1 in ChainWidenOnly(raw0, v1))
		if(r1[RL92_TAG] == "flash") raw += list(r1)
	if(!raw.len) return
	var/list/r = raw[1]
	var/fx = r[RL92_X]
	var/fy = r[RL92_Y]
	ChainPieceStop(PC)
	var/list/steps = list()
	var/list/last
	for(var/j = 0 to n - 1)
		r[RL92_ST] = FA[BeamFXMod(floor((v1 + 2 * j - fi0) / 2), n) + 1]
		var/list/sp = ChainSpec(r, 0)
		steps += list(ChainStepOf(PC, sp, 0.5))
		last = sp
	ChainSeq(PC.O, steps, -1)
	var/list/js = list()
	var/f0m = BeamFXMod(fi0, 97) * 31
	for(var/j = 0 to 96)
		var/s = 0.88 + 0.28 * BeamFXMod(BeamFXMod(v1 + 2 * j, 97) * 62 + f0m, 97) / 97
		js += list(list(2, 0.5, null, null, 0, ChainBoostM(PC, s, fx, fy), null))
	ChainSeq(J, js, -1)
	PC.looping = 1
	PC.shown = 1
	PC.idle = 0
	PC.spec = last
	PC.bst_ax = fx
	PC.bst_ay = fy

/datum/beamfx/proc/ChainFlashStaticNarrow(datum/efx_chpiece/PC, v1)
	var/list/FL = rl.B["flash"]
	var/list/FA = FL["frames"]
	var/fres = FL["res"]
	if(isnull(fres)) fres = 1
	var/obj/energyfx/J = PC.jit
	var/t = FT(v1)
	var/c = Contact(t, v1, 0)
	var/cd = isnull(c) ? (Hr(t, v1, 0) + EFX92_CONTACT) : c
	var/k0 = rl.P["flash_k"] / fres
	var/n = FA.len
	var/list/raw = list()
	RLRec(raw, FA[1], WX(cd - 3), WY(cd - 3), 0, k0, k0, 0.9, 0, 0, 1, null, "flash", "fs")
	if(abs(rl_k - 1) > 0.000001)
		var/list/rr0 = ch.st_raw[1]
		var/list/rr = list()
		for(var/list/x0 in rr0)
			if(x0[RL92_TAG] != "flash" && x0[RL92_TAG] != "flare") rr += list(x0)
		rr += raw
		rr = ChainWiden(rr, v1, t)
		raw = list()
		for(var/list/r0 in rr)
			if(r0[RL92_TAG] == "flash") raw += list(r0)
	if(!raw.len) return
	var/list/r = raw[1]
	var/fx = r[RL92_X]
	var/fy = r[RL92_Y]
	ChainPieceStop(PC)
	var/list/steps = list()
	var/list/last
	for(var/j = 0 to n - 1)
		r[RL92_ST] = FA[BeamFXMod(floor((v1 + 2 * j - fi0) / 2), n) + 1]
		var/list/sp = ChainSpec(r, 0)
		steps += list(ChainStepOf(PC, sp, 0.5))
		last = sp
	ChainSeq(PC.O, steps, -1)
	var/list/js = list()
	var/f0m = BeamFXMod(fi0, 97) * 31
	for(var/j = 0 to 96)
		var/s = 0.88 + 0.28 * BeamFXMod(BeamFXMod(v1 + 2 * j, 97) * 62 + f0m, 97) / 97
		js += list(list(2, 0.5, null, null, 0, ChainBoostM(PC, s, fx, fy), null))
	ChainSeq(J, js, -1)
	PC.looping = 1
	PC.shown = 1
	PC.idle = 0
	PC.spec = last
	PC.bst_ax = fx
	PC.bst_ay = fy

/datum/beamfx/proc/ChainPhase(f)
	return ch.st_fr[BeamFXMod((f - ch.static_f0) / 2, 12) + 1]

/datum/beamfx/proc/ChainPhaseRaw(f)
	return ch.st_raw[BeamFXMod((f - ch.static_f0) / 2, 12) + 1]

/datum/beamfx/proc/ChainElAll()
	var/list/out = list()
	for(var/datum/bfx_obj/o in objs)
		if(o.kind == "surge") out += list(list("su", o, o.uid))
	for(var/list/r in rl_lrays)
		out += list(list("lr", r, r[9]))
	for(var/list/b in rl_rbolts)
		out += list(list("rb", b, b[11]))
	for(var/list/s in rl_shocks)
		out += list(list("sh", s, s[7]))
	for(var/list/bo in rl_bolts)
		out += list(list("bo", bo, bo["uid"]))
	for(var/list/s2 in rl_sparks2)
		out += list(list("s2", s2, s2[9]))
	return out

/datum/beamfx/proc/ChainElRecsAt(list/el, f, list/fr)
	var/t = FT(f)
	var/list/out = list()
	var/tp = el[1]
	if(tp == "su")
		var/list/r = ChainSurgeRec(el[2], t, f, fr[1], fr[2], fr[3])
		if(r) out += list(r)
		return out
	if(tp == "lr")
		var/list/keep = rl_lrays
		rl_lrays = list(el[2])
		RLLraySprites(out, t, f)
		rl_lrays = keep
		return out
	if(tp == "rb")
		var/list/keep2 = rl_rbolts
		rl_rbolts = list(el[2])
		RLRootBoltSprites(out, t, f)
		rl_rbolts = keep2
		return out
	if(tp == "sh")
		var/list/keep3 = rl_shocks
		rl_shocks = list(el[2])
		RLShockSprites(out, t, f, fr[1], fr[2], fr[3], fr[4])
		rl_shocks = keep3
		return out
	if(tp == "bo")
		var/list/keep4 = rl_bolts
		rl_bolts = list(el[2])
		RLBoltSprites(out, t, f)
		rl_bolts = keep4
		return out
	if(tp == "s2")
		var/list/keep5 = rl_sparks2
		rl_sparks2 = list(el[2])
		RLSpark2Sprites(out, t, f)
		rl_sparks2 = keep5
	return out

/datum/beamfx/proc/ChainElTag(tg)
	return (tg == "surge" || tg == "lray" || tg == "rbolt" || tg == "rbolt_e" || tg == "shock" || tg == "bolt" || tg == "spark" || tg == "cbolt" || tg == "cring") ? 1 : 0

/datum/beamfx/proc/ChainElStatic(list/el, f1)
	if(rl_pierce) return ChainElStaticPierce(el, f1)
	var/list/cp = el.Copy()
	if(el[1] != "su")
		var/list/s0 = el[2]
		cp[2] = s0.Copy()
	if(cp[1] == "lr" || cp[1] == "rb")
		ChainElFixed(cp, f1)
		return
	var/list/per = list()
	var/started = 0
	var/lead = 0
	var/n = 0
	var/wide = (abs(rl_k - 1) > 0.000001) ? 1 : 0
	rl_draw = 1
	for(var/j = 0 to 400)
		var/f = f1 + 2 * j
		var/list/fr = ChainPhase(f)
		var/list/recs = ChainElRecsAt(cp, f, fr)
		if(cp[1] == "sh") ChainShockOdd(cp, f + 1)
		if(wide && recs.len)
			var/list/w = list()
			for(var/list/rw in ChainWidenOnly(recs, f))
				if(ChainElTag(rw[RL92_TAG])) w += list(rw)
			recs = w
		if(!recs.len)
			if(!started)
				lead++
				if(cp[1] != "su" && j > 4) break
				if(cp[1] == "su")
					var/datum/bfx_obj/o = cp[2]
					var/list/Hd = fr[2]
					var/age = FT(f) - o.t0
					if(age >= 0 && o.d0 + o.v * age >= fr[1] - Hd["R"] * 0.4 * rl_st) break
				continue
			break
		started = 1
		n = j + 1
		for(var/list/r in recs)
			var/rsi = r[RL92_ST]
			if(isnull(rsi) || rsi < 0) continue
			var/key = r[RL92_KEY]
			if(!per[key]) per[key] = list()
			var/list/L = per[key]
			while(L.len < j - lead) L += list(null)
			var/list/sp = ChainSpec(r, r[RL92_KIND] ? 0 : r[RL92_LY] + cp[3] * 0.000001 + RLZo())
			if(!ChainOnMap(sp[BFX_X], sp[BFX_Y])) sp = null
			L += list(list(sp, r[RL92_CUTS]))
	if(cp[1] == "sh") ch.el_cmt["sh[cp[3]]"] = cp[2]
	for(var/key in per)
		var/list/L2 = per[key]
		var/list/first
		for(var/list/e in L2)
			if(e[1])
				first = e
				break
		var/datum/efx_chpiece/PE = ch.els[key]
		if(!first)
			if(PE)
				ChainPieceFree(PE)
				ch.els -= key
			continue
		if(!PE)
			PE = ChainPieceNew(key, first[1], first[2])
			if(!PE) continue
			ch.els[key] = PE
		ChainPieceStop(PE)
		ChainCarSync(PE, first[1], first[2])
		var/list/steps = list()
		if(lead) steps += list(list(4, lead * 0.5, null, null, 0, null, 0))
		for(var/i = 1 to L2.len)
			var/list/e2 = L2[i]
			steps += list(ChainStepOf(PE, e2 ? e2[1] : null, 0.5))
		steps += list(list(4, 0.5, null, null, 0, null, 0))
		var/list/fs = first[1]
		if(PE.O.layer != fs[BFX_ZL]) ChainZ(PE.O, fs[BFX_ZL])
		ChainSeq(PE.O, steps, 1)
		PE.looping = 1
		PE.shown = 1
		PE.idle = 0
		PE.spec = null
	ch.el_end["[cp[1]][cp[3]]"] = k + n + 1

/datum/beamfx/proc/ChainElStaticPierce(list/el, f1)
	var/list/cp = el.Copy()
	if(el[1] != "su")
		var/list/s0 = el[2]
		cp[2] = s0.Copy()
	var/list/per = list()
	var/started = 0
	var/lead = 0
	var/n = 0
	rl_draw = 1
	for(var/j = 0 to 400)
		var/f = f1 + 2 * j
		var/list/fr = ChainPhase(f)
		var/list/recs = ChainElRecsAt(cp, f, fr)
		if(recs.len && abs(rl_k - 1) > 0.000001)
			var/list/all
			if(rl_pierce)
				var/list/raw0 = ChainPhaseRaw(f)
				all = raw0.Copy()
			else
				all = ChainWidenCtx(f)
			all += recs
			all = ChainWiden(all, f, FT(f))
			recs = list()
			for(var/list/rw in all)
				if(ChainElTag(rw[RL92_TAG])) recs += list(rw)
		if(!recs.len)
			if(!started)
				lead++
				if(cp[1] != "su" && j > 4) break
				if(cp[1] == "su")
					var/datum/bfx_obj/o = cp[2]
					var/list/Hd = fr[2]
					var/age = FT(f) - o.t0
					if(age >= 0 && o.d0 + o.v * age >= fr[1] - Hd["R"] * 0.4 * rl_st) break
				continue
			break
		started = 1
		n = j + 1
		for(var/list/r in recs)
			var/rsi = r[RL92_ST]
			if(isnull(rsi) || rsi < 0) continue
			var/key = r[RL92_KEY]
			if(!per[key]) per[key] = list()
			var/list/L = per[key]
			while(L.len < j - lead) L += list(null)
			var/list/sp = ChainSpec(r, r[RL92_KIND] ? 0 : r[RL92_LY] + cp[3] * 0.00000001 + RLZo())
			if(!ChainOnMap(sp[BFX_X], sp[BFX_Y])) sp = null
			L += list(list(sp, r[RL92_CUTS]))
	if(cp[1] == "sh") ch.el_cmt["sh[cp[3]]"] = cp[2]
	for(var/key in per)
		var/list/L2 = per[key]
		var/list/first
		for(var/list/e in L2)
			if(e[1])
				first = e
				break
		var/datum/efx_chpiece/PE = ch.els[key]
		if(!first)
			if(PE)
				ChainPieceFree(PE)
				ch.els -= key
			continue
		if(!PE)
			PE = ChainPieceNew(key, first[1], first[2])
			if(!PE) continue
			ch.els[key] = PE
		ChainPieceStop(PE)
		ChainCarSync(PE, first[1], first[2])
		var/list/steps = list()
		if(lead) steps += list(list(4, lead * 0.5, null, null, 0, null, 0))
		for(var/i = 1 to L2.len)
			var/list/e2 = L2[i]
			steps += list(ChainStepOf(PE, e2 ? e2[1] : null, 0.5))
		steps += list(list(4, 0.5, null, null, 0, null, 0))
		var/list/fs = first[1]
		if(PE.O.layer != fs[BFX_ZL]) ChainZ(PE.O, fs[BFX_ZL])
		ChainSeq(PE.O, steps, 1)
		PE.looping = 1
		PE.shown = 1
		PE.idle = 0
		PE.spec = null
	ch.el_end["[cp[1]][cp[3]]"] = k + n + 1

/datum/beamfx/proc/ChainElStaticAll(v1)
	for(var/list/el in ChainElAll())
		ChainElStatic(el, v1)

/datum/beamfx/proc/ChainElKeysOf(tp, uid)
	if(tp == "su") return list("su[uid]")
	return list("[tp][uid]p", "[tp][uid]l")

/datum/beamfx/proc/ChainElDrop(tp, uid)
	for(var/key in ChainElKeysOf(tp, uid))
		var/datum/efx_chpiece/PE = ch.els[key]
		if(PE)
			ch.els -= key
			ChainElPoolPut(PE)
	ch.el_end -= "[tp][uid]"

/datum/beamfx/proc/ChainStaticTick(f1)
	energyfx_chain_static_ticks++
	var/t = FT(f1)
	var/list/fr = ChainPhase(f1)
	var/xh = fr[1]
	var/list/Hd = fr[2]
	var/front = xh - Hd["R"] * 0.4 * rl_st
	var/surges_on = isnull(rl.P["surges"]) ? 1 : rl.P["surges"]
	var/top = ch.seen_uid
	var/list/alive = list()
	for(var/datum/bfx_obj/o in objs)
		if(o.kind != "surge")
			alive += o
			continue
		if(!surges_on || !rl.B) continue
		var/age = t - o.t0
		if(age >= 0 && o.d0 + o.v * age >= front)
			if(!(o.uid in rl_arrived))
				rl_arrived += o.uid
				rl_flares[++rl_flares.len] = list(o.t0 + (front - o.d0) / o.v, o.scale)
			ChainElDrop("su", o.uid)
			continue
		alive += o
		if(o.uid > ch.seen_uid) ChainElStatic(list("su", o, o.uid), f1)
		top = max(top, o.uid)
	objs = alive
	ch.seen_uid = top
	var/rtop = ch.seen_rl
	var/list/kl = list()
	for(var/list/r in rl_lrays)
		var/ek = ch.el_end["lr[r[9]]"]
		if(ek && ek <= k)
			ChainElDrop("lr", r[9])
			continue
		kl[++kl.len] = r
		if(r[9] > ch.seen_rl) ChainElStatic(list("lr", r, r[9]), f1)
		rtop = max(rtop, r[9])
	rl_lrays = kl
	var/list/kb = list()
	for(var/list/b in rl_rbolts)
		var/ek2 = ch.el_end["rb[b[11]]"]
		if(ek2 && ek2 <= k)
			ChainElDrop("rb", b[11])
			continue
		kb[++kb.len] = b
		if(b[11] > ch.seen_rl) ChainElStatic(list("rb", b, b[11]), f1)
		rtop = max(rtop, b[11])
	rl_rbolts = kb
	var/list/ksh = list()
	for(var/list/s in rl_shocks)
		var/ek3 = ch.el_end["sh[s[7]]"]
		if(ek3 && ek3 <= k)
			ChainElDrop("sh", s[7])
			ch.el_cmt -= "sh[s[7]]"
			continue
		ksh[++ksh.len] = s
		if(s[7] > ch.seen_rl) ChainElStatic(list("sh", s, s[7]), f1)
		rtop = max(rtop, s[7])
	rl_shocks = ksh
	if(rl_pierce)
		rl_draw = 0
		var/t2 = FT(f1 + 1)
		RLBoltSprites(list(), t, f1)
		RLBoltSprites(list(), t2, f1 + 1)
		RLSpark2Sprites(list(), t, f1)
		RLSpark2Sprites(list(), t2, f1 + 1)
		rl_draw = 1
		for(var/list/bo in rl_bolts)
			if(bo["uid"] > ch.seen_rl) ChainElStatic(list("bo", bo, bo["uid"]), f1)
			rtop = max(rtop, bo["uid"])
		for(var/list/s2 in rl_sparks2)
			if(s2[9] > ch.seen_rl) ChainElStatic(list("s2", s2, s2[9]), f1)
			rtop = max(rtop, s2[9])
		for(var/ek in ch.el_end.Copy())
			var/tp2 = copytext(ek, 1, 3)
			if((tp2 == "bo" || tp2 == "s2") && ch.el_end[ek] <= k) ChainElDrop(tp2, copytext(ek, 3))
	ch.seen_rl = max(rtop, rl_uid)
	rl_end_xh = xh
	ChainStaticFlare(f1, t, xh)
	ChainImpact(f1)

/datum/beamfx/proc/ChainStaticFlare(f1, t, xh)
	if(abs(rl_k - 1) < 0.000001) return ChainStaticFlareNarrow(f1, t, xh)
	var/fl = 0
	var/list/kf = list()
	for(var/list/f in rl_flares)
		var/dt = t - f[1]
		if(dt > 0.25) continue
		kf[++kf.len] = f
		if(dt >= 0 && dt < 0.2) fl = max(fl, f[2] * ((1 - dt / 0.2) ** 1.3))
	rl_flares = kf
	var/datum/efx_chpiece/PF = ch.pieces["flash|1"]
	if(PF && PF.boost) ChainBoostSet(PF, 1 + 0.25 * fl, PF.bst_ax, PF.bst_ay)
	var/datum/efx_chpiece/PR = ch.pieces["flare|1"]
	var/list/sp
	if(fl > 0.01 && rl.B)
		var/list/FL = rl.B["flash"]
		var/list/FA = FL["frames"]
		var/fres = FL["res"]
		if(isnull(fres)) fres = 1
		var/ksc = rl.P["flare_k"] * (0.75 + 0.25 * fl) / fres
		var/list/raw = list()
		RLRec(raw, FA[BeamFXMod(floor((f1 - fi0) / 2), FA.len) + 1], WX(xh), WY(xh), 0, ksc, ksc, min(1, 0.85 * fl), 0, 0, 1, null, "flare", "fr")
		var/list/w = list()
		for(var/list/r0 in ChainWidenOnly(raw, f1))
			if(r0[RL92_TAG] == "flare") w += list(r0)
		if(w.len)
			sp = ChainSpec(w[1], 0)
			if(!ChainOnMap(sp[BFX_X], sp[BFX_Y])) sp = null
	if(sp)
		if(!PR)
			PR = ChainPieceNew("flare|1", sp, null)
			if(!PR) return
			ch.pieces["flare|1"] = PR
		ChainPieceSet(PR, sp)
	else if(PR)
		ChainPieceHide(PR)

/datum/beamfx/proc/ChainStaticFlareNarrow(f1, t, xh)
	var/fl = 0
	var/list/kf = list()
	for(var/list/f in rl_flares)
		var/dt = t - f[1]
		if(dt > 0.25) continue
		kf[++kf.len] = f
		if(dt >= 0 && dt < 0.2) fl = max(fl, f[2] * ((1 - dt / 0.2) ** 1.3))
	rl_flares = kf
	var/datum/efx_chpiece/PF = ch.pieces["flash|1"]
	if(PF && PF.boost) ChainBoostSet(PF, 1 + 0.25 * fl, PF.bst_ax, PF.bst_ay)
	var/datum/efx_chpiece/PR = ch.pieces["flare|1"]
	var/list/sp
	if(fl > 0.01 && rl.B)
		var/list/FL = rl.B["flash"]
		var/list/FA = FL["frames"]
		var/fres = FL["res"]
		if(isnull(fres)) fres = 1
		var/ksc = rl.P["flare_k"] * (0.75 + 0.25 * fl) / fres
		var/list/raw = list()
		RLRec(raw, FA[BeamFXMod(floor((f1 - fi0) / 2), FA.len) + 1], WX(xh), WY(xh), 0, ksc, ksc, min(1, 0.85 * fl), 0, 0, 1, null, "flare", "fr")
		if(abs(rl_k - 1) > 0.000001)
			var/list/rr0 = ChainPhaseRaw(f1)
			var/list/rr = list()
			for(var/list/x0 in rr0)
				if(x0[RL92_TAG] != "flash" && x0[RL92_TAG] != "flare") rr += list(x0)
			rr += raw
			rr = ChainWiden(rr, f1, t)
			raw = list()
			for(var/list/r0 in rr)
				if(r0[RL92_TAG] == "flare") raw += list(r0)
		if(raw.len)
			sp = ChainSpec(raw[1], 0)
			if(!ChainOnMap(sp[BFX_X], sp[BFX_Y])) sp = null
	if(sp)
		if(!PR)
			PR = ChainPieceNew("flare|1", sp, null)
			if(!PR) return
			ch.pieces["flare|1"] = PR
		ChainPieceSet(PR, sp)
	else if(PR)
		ChainPieceHide(PR)

/datum/beamfx/proc/ChainLeaveStatic()
	for(var/key in ch.pieces)
		ChainPieceStop(ch.pieces[key])
	for(var/key in ch.els)
		var/datum/efx_chpiece/PE = ch.els[key]
		if(PE.looping)
			ChainPieceStop(PE)
			PE.shown = 0
			PE.spec = null
	for(var/key in ch.bodies)
		var/datum/efx_chbody/BD = ch.bodies[key]
		if(BD.looping)
			ChainHalt(BD.scr)
			BD.looping = 0
		for(var/kk in BD.kloop)
			ChainHalt(BD.kids[kk])
		BD.kloop = list()
		for(var/key2 in BD.slots)
			ChainPieceStop(BD.slots[key2])
	for(var/list/s in rl_shocks)
		var/list/c = ch.el_cmt["sh[s[7]]"]
		if(!c) continue
		if(!isnull(c[5]) && c[5] <= FT(2 * k))
			s[5] = c[5]
			s[6] = c[6]
	ch.el_cmt = list()
	ch.el_end = list()
	ch.static_on = 0
	ch.sig = null
	ch.forced = 1
	ch.try_after = k + 2
	energyfx_chain_static_out++

/datum/beamfx/proc/ChainFree()
	if(ch && ch.cg_on) ChainCGFreeAll()
	if(ch)
		if(ch.rs_on) ChainRLeaveStatic()
		for(var/obj/energyfx/E in ch.rs_spk)
			ChainPut(E)
		ch.rs_spk = list()
		ChainDynFree()
		ChainElPoolFree()
	for(var/key in ch.pieces)
		ChainPieceFree(ch.pieces[key])
	ch.pieces = list()
	for(var/key in ch.els)
		ChainPieceFree(ch.els[key])
	ch.els = list()
	for(var/key in ch.bodies)
		var/datum/efx_chbody/BD = ch.bodies[key]
		for(var/kk in BD.kids)
			ChainPut(BD.kids[kk])
		BD.kids = list()
		for(var/ks in BD.slots)
			ChainPieceFree(BD.slots[ks])
		BD.slots = list()
		if(BD.scr)
			BD.scr.icon = null
			BD.scr.icon_state = null
			ChainPut(BD.scr)
			BD.scr = null
	ch.bodies = list()
	ChainRFreeAll()
	for(var/obj/energyfx/P in list(ch.imp_p, ch.imp_l))
		P.filters = null
		P.icon = null
		P.icon_state = null
	for(var/obj/energyfx/E in list(ch.spk1, ch.spk2, ch.glint, ch.imp_p, ch.imp_l))
		ChainPut(E)
	ch.spk1 = null
	ch.spk2 = null
	ch.glint = null
	ch.imp_p = null
	ch.imp_l = null
	ch.imp_on = 0
	ch.static_on = 0
	if(ch.root)
		ChainPut(ch.root)
		ch.root = null

/datum/beamfx/feint/Step()
	if(!ch_on) return ..()
	k++
	Tick(k)
	rl_cf = null
	if(!ch) ch = new
	if(rl && !isnull(t0) && !ch.end_k) ChainFeint()
	CharsTick()

/datum/beamfx/feint/Busy()
	if(!ch_on) return ..()
	return (ch && k < ch.end_k) ? 1 : 0

/datum/beamfx/feint/proc/ChainFeintRecs(f)
	var/list/out = list()
	var/t = FT(f)
	if(isnull(t0) || t < t0) return out
	var/T = t - t0
	var/list/FE = rl.FE
	var/jf = EFX92FeintJ(T)
	var/x = WX(mz + ENERGYFX_FEINT_AT * rl_st)
	var/y = WY(mz + ENERGYFX_FEINT_AT * rl_st)
	rl_draw = 1
	if(!isnull(jf) && T >= 0)
		var/list/fr = FE["frames"]
		RLPair(out, fr[jf + 1], x, y, 0, 1, 1, 1, 5.5, 0, null, null, "feint", "fe")
		var/kl = EFX92FeintK(T)
		if(rl.B && kl > 0.01)
			var/list/FL = rl.B["flash"]
			var/list/FA = FL["frames"]
			var/fres = FL["res"]
			if(isnull(fres)) fres = 1
			var/sc = (0.7 + 0.3 * kl) / fres
			RLRec(out, FA[BeamFXMod(jf, FA.len) + 1], x, y, 0, sc, sc, min(1, kl), 0, 0, 1, null, "bloom", "fb")
	var/list/sp = FE["sparks"]
	for(var/i = 1 to rl_fl.len)
		var/list/o = rl_fl[i]
		var/age = T - o[1]
		if(age < 0 || age >= o[4]) continue
		var/q = age / o[4]
		var/dist = o[3] * (age - 0.45 * age * age / o[4])
		var/kk2 = o[6] * (1 - 0.5 * q)
		var/a = min(1, age / 0.02) * (1 - BeamFXSstep(0.7, 1, q))
		RLRec(out, sp[o[5] + 1], o[7] + cos(o[2]) * dist, o[8] + sin(o[2]) * dist, 0, kk2, kk2, a, 0, 0, 1, null, "fleck", "fk[i]")
	return out

/datum/beamfx/feint/proc/ChainFeint()
	ChainRoot()
	if(!ch.root)
		ch.end_k = k + 1
		return
	var/tend = ENERGYFX_FEINT_PEAK + ENERGYFX_FEINT_N * ENERGYFX_FEINT_DT
	for(var/list/o in rl_fl)
		tend = max(tend, o[1] + o[4])
	var/list/per = list()
	var/n = 0
	for(var/f = 2 * k, FT(f) - t0 <= tend + 0.000001, f++)
		var/pidx = 0
		for(var/list/r in ChainFeintRecs(f))
			var/si = r[RL92_ST]
			if(isnull(si) || si < 0) continue
			var/zl = 0
			if(r[RL92_KIND] == 0)
				pidx++
				zl = r[RL92_LY] + pidx * 0.000001
			var/list/spc = ChainSpec(r, zl)
			if(!ChainOnMap(spc[BFX_X], spc[BFX_Y])) continue
			var/key = r[RL92_KEY]
			if(!per[key]) per[key] = list()
			var/list/L = per[key]
			while(L.len < n) L += list(null)
			L += list(spc)
		n++
	for(var/key in per)
		var/list/L2 = per[key]
		var/list/first
		var/lead = 0
		for(var/list/e in L2)
			if(e)
				first = e
				break
			lead++
		if(!first) continue
		var/datum/efx_chpiece/PC = ChainPieceNew(key, first, null)
		if(!PC) continue
		ch.pieces[key] = PC
		var/list/steps = list()
		if(lead) steps += list(list(4, lead * 0.25, null, null, 0, null, 0))
		for(var/i = lead + 1 to L2.len)
			steps += list(ChainStepOf(PC, L2[i], 0.25))
		steps += list(list(4, 0.25, null, null, 0, null, 0))
		ChainSeq(PC.O, steps, 1)
		PC.looping = 1
		PC.shown = 1
	ch.end_k = k + ceil(n / 2) + 2

/datum/efx_chbcar
	var/key
	var/obj/energyfx/carrier/O
	var/bx = 0
	var/by = 0
	var/paint = 0

/datum/beamfx/proc/ChainRouted(f1)
	if(rl_g || rl_ch) return ChainRoutedCharge(f1)
	if(ch.rs_on)
		if(EFXCRSigEq(ChainRSig(f1), ch.rs_sig))
			ChainRStaticTick(f1)
			return
		ChainRLeaveStatic()
	if(!ch.routed)
		ChainStraightFree()
		if(ch.glint_on)
			ChainGlintSet(0)
			ch.glint_on = 0
		ch.routed = 1
		rl_routed = 1
	rl_cf = list(list(), list())
	rl_lcf = list(list(), list())
	rl_sf = list(list(null, null), list(null, null))
	rl_sw = list(null, null)
	frame_specs = list(list(), list())
	Frame(f1, 1)
	Frame(f1 + 1, 2)
	var/list/hl = Holds()
	var/v1 = Q(f1, hl)
	var/v2 = Q(f1 + 1, hl)
	if(!ch.root) ChainRoot()
	var/list/prep
	if(ch.root)
		if(ChainRQuiet(f1, v1, v2))
			ChainRRecord(f1)
			if(k >= ch.rs_try)
				if(ChainRTry(f1))
					prep = ChainRGoPrep(f1)
					if(!prep) ch.rs_try = k + 6
				else if(ch.rh.len >= 13) ch.rs_try = k + 3
		else
			ch.rh = list()
		if(!prep)
			ChainRPlain(v1, v2, f1)
			ChainRCut(v1, v2, f1)
			ChainRLc(v1, v2, f1)
		ChainRCarsTick()
		ChainImpact(f1, (v1 < f1) ? 1 : 0)
	frame_specs = null
	rl_cf = null
	rl_lcf = null
	rl_sf = null
	rl_sw = null
	if(prep) ChainRGoStatic(f1, prep)

/datum/beamfx/proc/ChainRoutedCharge(f1)
	if(ChainCGCan())
		ChainCGTick(f1)
		return
	if(ch.cg_on) ChainCGLeave(f1)
	if(!ch.routed)
		ChainStraightFree()
		if(ch.glint_on)
			ChainGlintSet(0)
			ch.glint_on = 0
		ch.routed = 1
		rl_routed = 1
	rl_cf = list(list(), list())
	rl_lcf = list(list(), list())
	rl_sf = list(list(null, null), list(null, null))
	rl_sw = list(null, null)
	frame_specs = list(list(), list())
	Frame(f1, 1)
	Frame(f1 + 1, 2)
	var/list/hl = Holds()
	var/v1 = Q(f1, hl)
	var/v2 = Q(f1 + 1, hl)
	if(!ch.root) ChainRoot()
	if(ch.root)
		ChainRPlain(v1, v2, f1)
		ChainRCut(v1, v2, f1)
		ChainRLc(v1, v2, f1)
		ChainRCarsTick()
		ChainImpact(f1, (v1 < f1) ? 1 : 0)
	frame_specs = null
	rl_cf = null
	rl_lcf = null
	rl_sf = null
	rl_sw = null

/datum/beamfx/proc/ChainStraightFree()
	ChainDynFree()
	ChainElPoolFree()
	if(ch.static_on) ChainLeaveStatic()
	for(var/key in ch.pieces)
		ChainPieceFree(ch.pieces[key])
	ch.pieces = list()
	for(var/key in ch.els)
		ChainPieceFree(ch.els[key])
	ch.els = list()
	ch.el_end = list()
	ch.el_cmt = list()
	for(var/key in ch.bodies)
		var/datum/efx_chbody/BD = ch.bodies[key]
		for(var/kk in BD.kids)
			ChainPut(BD.kids[kk])
		for(var/ks in BD.slots)
			ChainPieceFree(BD.slots[ks])
		if(BD.scr)
			BD.scr.icon = null
			BD.scr.icon_state = null
			ChainPut(BD.scr)
	ch.bodies = list()
	if(ch.spk_len > 0)
		ChainSpeckSet(0, 0)
		ch.spk_len = 0

/datum/beamfx/proc/ChainUnroute()
	if(ch && ch.rs_on) ChainRLeaveStatic()
	ChainRFreeAll()
	rl_sparks = list()
	rl_glints = list()
	ch.routed = 0
	rl_routed = 0
	ch.forced = 1

/datum/beamfx/proc/ChainRFreeAll()
	for(var/list/L in list(ch.rp, ch.rc, ch.rl))
		for(var/key in L)
			ChainPieceFree(L[key])
	ch.rp = list()
	ch.rc = list()
	ch.rl = list()
	for(var/key in ch.rcars)
		ChainRCarFree(ch.rcars[key])
	ch.rcars = list()

/datum/beamfx/proc/ChainRWant(v1, v2, f1, list/s1, list/s2, datum/efx_chpiece/PC)
	var/list/cur = (PC && PC.shown) ? list(PC.spec, PC.cuts) : null
	var/w1
	if(v1 < f1) w1 = (PC && PC.dv == v1) ? "keep" : "hide"
	else w1 = s1 ? s1 : "hide"
	var/w2
	if(v2 == v1) w2 = "same"
	else if(v2 < f1) w2 = (PC && PC.dv == v2) ? "keep" : "hide"
	else
		var/list/e = (v2 == f1) ? s1 : s2
		w2 = e ? e : "hide"
	var/list/e1 = (w1 == "keep") ? cur : ((w1 == "hide") ? null : w1)
	var/list/e2
	var/dv
	if(w2 == "same")
		e2 = e1
		dv = (w1 == "keep") ? PC.dv : ((w1 == "hide") ? null : v1)
	else
		e2 = (w2 == "keep") ? cur : ((w2 == "hide") ? null : w2)
		dv = (w2 == "keep") ? PC.dv : ((w2 == "hide") ? null : v2)
	return list(e1, e2, dv, (w1 == "keep") ? 1 : 0, (w2 == "keep" || (w2 == "same" && w1 == "keep")) ? 1 : 0)

/datum/beamfx/proc/ChainRCar(key)
	var/datum/efx_chbcar/BC = ch.rcars[key]
	if(BC) return BC
	var/datum/efx_car/CD = bcars ? bcars[key] : null
	if(!CD) return null
	var/obj/energyfx/carrier/O = ChainGet(/obj/energyfx/carrier, ch.root)
	if(!O) return null
	ChainBCar(O, CD.icn, CD.icn_state, CD.plane, CD.blend, CD.paint ? CD.minzl - 0.000003 : 1, CD.flt, CD.bx - ch.rx, CD.by - ch.ry, key, CD.logline)
	BC = new
	BC.key = key
	BC.O = O
	BC.bx = CD.bx
	BC.by = CD.by
	BC.paint = CD.paint
	ch.rcars[key] = BC
	return BC

/datum/beamfx/proc/ChainBCar(obj/energyfx/carrier/O, icn, st, pl, bl, z, list/flt, px, py, key, logline)
	O.icon = icn
	O.icon_state = st
	O.plane = pl
	O.blend_mode = bl
	O.appearance_flags = KEEP_TOGETHER
	O.layer = z
	O.filters = flt
	O.pixel_x = px
	O.pixel_y = py
	energyfx_chain_issue++

/datum/beamfx/proc/ChainRCarFree(datum/efx_chbcar/BC)
	var/obj/energyfx/carrier/O = BC.O
	BC.O = null
	if(!O) return
	O.filters = null
	O.icon = null
	O.icon_state = null
	ChainPix(O, 0, 0)
	O.appearance_flags = initial(O.appearance_flags)
	ChainPut(O)

/datum/beamfx/proc/ChainRCarsTick()
	var/list/used = list()
	for(var/list/L in list(ch.rp, ch.rl))
		for(var/key in L)
			var/datum/efx_chpiece/PC = L[key]
			if(PC.bkey) used[PC.bkey] = 1
	for(var/key in ch.rcars.Copy())
		var/datum/efx_chbcar/BC = ch.rcars[key]
		var/datum/efx_car/CD = bcars ? bcars[key] : null
		if(!used[key] && (!CD || k - CD.used_k > 4))
			ChainRCarFree(BC)
			ch.rcars -= key
			continue
		if(CD && CD.used_k == k && BC.paint && BC.O.layer != CD.minzl - 0.000003) ChainZ(BC.O, CD.minzl - 0.000003)

/datum/beamfx/proc/ChainRNew(key, list/sp, bkey, list/lc)
	var/datum/efx_chpiece/PC = new
	PC.key = key
	PC.light = sp[BFX_LIGHT]
	var/obj/energyfx/P = ch.root
	if(bkey)
		var/datum/efx_chbcar/BC = ChainRCar(bkey)
		if(!BC) return null
		P = BC.O
		PC.bkey = bkey
		PC.pbx = BC.bx
		PC.pby = BC.by
	var/obj/energyfx/O = ChainGet(PC.light ? /obj/energyfx/rlsharp : /obj/energyfx/rlpaint, P)
	if(!O) return null
	PC.O = O
	ChainLook0(O, PC.light, 0)
	ChainFam(O, sp[BFX_FAM], sp[BFX_ST], PC.light)
	ChainZ(O, sp[BFX_ZL])
	if(lc) ChainLcInit(PC, lc)
	ChainAl(O, 0)
	PC.shown = 0
	return PC

/datum/beamfx/proc/ChainRPlain(v1, v2, f1)
	var/list/F1 = frame_specs[1]
	var/list/F2 = frame_specs[2]
	var/list/keys = list()
	for(var/key in F1)
		keys[key] = 1
	for(var/key in F2)
		keys[key] = 1
	for(var/key in ch.rp)
		keys[key] = 1
	for(var/key in keys)
		var/list/a1 = F1[key]
		var/list/a2 = F2[key]
		var/list/fa = a1 ? a1 : a2
		if(fa && fa[BFX_PR] < 0) continue
		var/datum/efx_chpiece/PC = ch.rp[key]
		var/list/w = ChainRWant(v1, v2, f1, a1 ? list(a1, null) : null, a2 ? list(a2, null) : null, PC)
		var/list/e1 = w[1]
		var/list/e2 = w[2]
		if(!PC)
			var/list/fe = e1 ? e1 : e2
			if(!fe) continue
			var/list/fs = fe[1]
			PC = ChainRNew(key, fs, (fs.len >= BFX_CAR) ? fs[BFX_CAR] : null, null)
			if(!PC) continue
			ch.rp[key] = PC
		ChainLook(PC, e1, e2, 2)
		PC.dv = w[3]
		if(!PC.shown && PC.idle >= 3)
			ChainPieceFree(PC)
			ch.rp -= key

/datum/beamfx/proc/ChainRCut(v1, v2, f1)
	var/list/F1 = rl_cf[1]
	var/list/F2 = rl_cf[2]
	var/list/keys = list()
	for(var/key in F1)
		keys[key] = 1
	for(var/key in F2)
		keys[key] = 1
	for(var/key in ch.rc)
		keys[key] = 1
	for(var/key in keys)
		var/list/c1 = F1[key]
		var/list/c2 = F2[key]
		var/datum/efx_chpiece/PC = ch.rc[key]
		var/list/w = ChainRWant(v1, v2, f1, c1 ? list(c1[1], c1[2]) : null, c2 ? list(c2[1], c2[2]) : null, PC)
		var/list/e1 = w[1]
		var/list/e2 = w[2]
		if(!PC)
			var/list/fe = e1 ? e1 : e2
			if(!fe) continue
			var/list/cx = c1 ? c1 : c2
			PC = ChainPieceNew(key, fe[1], fe[2], (cx.len >= 3) ? cx[3] : null)
			if(!PC) continue
			ch.rc[key] = PC
		ChainLook(PC, e1, e2, 2)
		PC.dv = w[3]
		if(!PC.shown && PC.idle >= 3)
			ChainPieceFree(PC)
			ch.rc -= key

/datum/beamfx/proc/ChainRLc(v1, v2, f1)
	var/list/F1 = rl_lcf[1]
	var/list/F2 = rl_lcf[2]
	var/list/keys = list()
	for(var/key in F1)
		keys[key] = 1
	for(var/key in F2)
		keys[key] = 1
	for(var/key in ch.rl)
		keys[key] = 1
	for(var/key in keys)
		var/list/l1 = F1[key]
		var/list/l2 = F2[key]
		var/datum/efx_chpiece/PC = ch.rl[key]
		var/list/w = ChainRWant(v1, v2, f1, l1 ? list(l1[1], null, l1[2]) : null, l2 ? list(l2[1], null, l2[2]) : null, PC)
		var/list/e1 = w[1]
		var/list/e2 = w[2]
		if(!PC)
			var/list/fe = e1 ? e1 : e2
			if(!fe) continue
			var/list/lx = l1 ? l1 : l2
			PC = ChainRNew(key, fe[1], lx[3], lx[2])
			if(!PC) continue
			ch.rl[key] = PC
		ChainLook(PC, e1, e2, 2)
		ChainLcApply(PC, (e1 && !w[4] && e1.len >= 3) ? e1[3] : null, (e2 && !w[5] && e2.len >= 3) ? e2[3] : null, w[4])
		PC.dv = w[3]
		if(!PC.shown && PC.idle >= 3)
			ChainPieceFree(PC)
			ch.rl -= key

/datum/beamfx/proc/ChainLcInit(datum/efx_chpiece/PC, list/lc)
	var/list/fl0 = RLObjFilter(PC.light)
	PC.lfb = fl0 ? length(fl0) : 0
	var/list/q = RLLcPos(lc)
	var/list/sts = list()
	for(var/list/c in lc)
		sts += EFX92CutState(c)
	ChainLcFilters(PC.O, PC.light, sts, q)
	PC.lcq = q

/datum/beamfx/proc/ChainLcFilters(obj/energyfx/O, light, list/sts, list/q)
	var/list/fl0 = RLObjFilter(light)
	var/list/fl = fl0 ? fl0.Copy() : list()
	for(var/ci = 1 to sts.len)
		fl += filter(type = "alpha", icon = EFX92M2Icon(sts[ci]), x = q[ci * 4 - 3], y = q[ci * 4 - 2], flags = MASK_INVERSE)
		fl += filter(type = "alpha", icon = EFX92M2Icon("kxp"), x = q[ci * 4 - 1], y = q[ci * 4], flags = MASK_INVERSE)
	O.filters = fl
	energyfx_chain_issue++

/datum/beamfx/proc/ChainLcApply(datum/efx_chpiece/PC, list/la, list/lb, keep1)
	if(!PC.O) return
	var/list/qa = la ? RLLcPos(la) : null
	var/list/qb = lb ? RLLcPos(lb) : null
	if(!qa && keep1 && qb && PC.lcq && PC.lcq.len == qb.len) qa = PC.lcq
	if(qa && qb && !ChainQEq(qa, qb))
		for(var/i = 1 to qa.len / 2)
			if(abs(qa[i * 2 - 1] - PC.lcq[i * 2 - 1]) > 0.000001 || abs(qa[i * 2] - PC.lcq[i * 2]) > 0.000001 || abs(qb[i * 2 - 1] - qa[i * 2 - 1]) > 0.000001 || abs(qb[i * 2] - qa[i * 2]) > 0.000001)
				ChainFiltTwo(PC.O, PC.lfb + i, qa[i * 2 - 1], qa[i * 2], qb[i * 2 - 1], qb[i * 2])
		PC.lcq = qb
		return
	var/list/q = qb ? qb : qa
	if(!q || !PC.lcq || ChainQEq(q, PC.lcq)) return
	for(var/i2 = 1 to q.len / 2)
		if(abs(q[i2 * 2 - 1] - PC.lcq[i2 * 2 - 1]) > 0.000001 || abs(q[i2 * 2] - PC.lcq[i2 * 2]) > 0.000001) ChainFiltAt(PC.O, PC.lfb + i2, q[i2 * 2 - 1], q[i2 * 2])
	PC.lcq = q

/datum/beamfx/proc/ChainQEq(list/a, list/b)
	if(a.len != b.len) return 0
	for(var/i = 1 to a.len)
		if(abs(a[i] - b[i]) > 0.000001) return 0
	return 1

/datum/beamfx/proc/ChainFiltAt(obj/energyfx/O, i, x, y)
	animate(O.filters[i], x = x, y = y, time = 0.5, easing = JUMP_EASING, flags = ANIMATION_END_NOW | ANIMATION_PARALLEL)
	energyfx_chain_issue++

/datum/beamfx/proc/ChainFiltTwo(obj/energyfx/O, i, x1, y1, x2, y2)
	animate(O.filters[i], x = x1, y = y1, time = 0.25, easing = JUMP_EASING, flags = ANIMATION_END_NOW | ANIMATION_PARALLEL)
	animate(O.filters[i], x = x2, y = y2, time = 0.25, easing = JUMP_EASING)
	energyfx_chain_issue += 2

/datum/efx_wctx
	var/hj = 0
	var/hj_xh
	var/hj_R
	var/hj_sq
	var/hj_front
	var/hj_kb
	var/hj_Xw
	var/hj_m
	var/hj_hc
	var/hj_last = 0
	var/pj = 0
	var/pj_kb
	var/pj_Pw
	var/pj_m
	var/pj_pc
	var/closed_now = 0
	var/firing = 1
	var/head_ok = 0
	var/palm_ok = 0
	var/bud_c
	var/kc
	var/kp_all
	var/surge_ox = 0
	var/cone = 0
	var/ball_palm = 0
	var/list/head

/datum/efx_chain/var/list/st_wx

/datum/efx_chain/var/list/st_wx_for

/datum/beamfx/proc/RLWidenCtx(list/sprs, fi, t)
	var/datum/efx_wctx/X = new
	var/list/P = rl.P
	var/list/A = rl.A
	var/k = rl_k
	var/rp = P["rp"]
	var/stk = rl_st
	X.cone = (P["muzzle"] == "cone")
	X.ball_palm = ((isnull(P["muzzle"]) || P["muzzle"] == "ball") && A["bloom"]) ? 1 : 0
	var/list/head
	for(var/list/s in sprs)
		if(s[RL92_BALL] && s[RL92_KIND] == 0)
			head = s
			break
	X.head = head
	if(head)
		var/list/fc = RLFC(head[RL92_X], head[RL92_Y])
		var/list/bl = head[RL92_BALL]
		X.hj_R = bl[2]
		X.hj_sq = bl[3]
		X.hj_xh = fc[1] - bl[1] * stk
		X.hj_front = X.hj_xh + X.hj_R * X.hj_sq * stk
		X.hj_kb = EFX92KbOf(k, rp, X.hj_R)
		var/hw = k * rp / X.hj_kb
		var/X_w = -sqrt(max(X.hj_R * X.hj_R - hw * hw, 0)) * stk
		X.hj_Xw = X.hj_front + X.hj_kb * (X.hj_xh + X_w - X.hj_front)
		X.hj_m = EFX92PyRound(((X.hj_Xw - X.hj_xh) - X_w) / qstep)
		X.hj_hc = X.hj_xh - (X.hj_R + 2) * stk
		var/list/Ph = P["heads"]
		var/list/hl = Ph[Ph.len]
		X.hj_last = (abs(X.hj_R - hl[1]) < 0.000001) ? 1 : 0
		X.hj = 1
	var/list/Bl = A["bloom"]
	if(X.ball_palm)
		for(var/list/s in sprs)
			if(s[RL92_TAG] == "bloom")
				var/list/fc2 = RLFC(s[RL92_X], s[RL92_Y])
				var/xb = fc2[1] - Bl["ox"] * stk
				var/Rp = P["bloom_R"]
				var/xc = xb + P["bloom_x"] * stk
				X.pj_kb = EFX92KbOf(k, rp, Rp)
				var/hw2 = k * rp / X.pj_kb
				var/P_w = sqrt(max(Rp * Rp - hw2 * hw2, 0)) * stk
				X.pj_Pw = mz + X.pj_kb * (xc + P_w - mz)
				X.pj_m = EFX92PyRound(((X.pj_Pw - xc) - P_w) / qstep)
				X.pj_pc = xb + Bl["cut"] * stk
				X.pj = 1
				break
	if(X.hj && X.hj_last && !isnull(release_t) && t >= release_t)
		if(Back(t, fi) + P["tail_L"] * 0.9 * stk > X.hj_Xw - EFX92_SOFT * stk) X.closed_now = 1
	X.firing = (isnull(release_f) || fi < release_f) ? 1 : 0
	var/has_stream = 0
	for(var/list/s in sprs)
		if(s[RL92_TAG] == "stamp" || s[RL92_TAG] == "tail")
			has_stream = 1
			break
	var/s_back = X.firing ? (X.pj ? X.pj_Pw : mz) : Back(t, fi)
	X.head_ok = (X.hj && has_stream && X.hj_Xw - s_back > 2 * EFX92_SOFT * stk) ? 1 : 0
	X.palm_ok = (X.firing && X.pj && has_stream && X.hj && X.hj_Xw - X.pj_Pw > 2 * EFX92_SOFT * stk) ? 1 : 0
	if(X.hj && !X.head_ok && P["bud_closed"] && head)
		var/list/hcuts = head[RL92_CUTS]
		if(!hcuts.len) X.bud_c = X.hj_front - X.hj_kb * X.hj_R * X.hj_sq * stk
	var/list/Ph2 = P["heads"]
	var/list/hl2 = Ph2[Ph2.len]
	X.kc = EFX92KbOf(k, rp, hl2[1])
	X.kp_all = EFX92KbOf(k, rp, P["bloom_R"])
	if(rl.B)
		var/list/Sg = rl.B["surge"]
		X.surge_ox = Sg["ox"] * stk
	return X

/datum/beamfx/proc/RLWidenRec(list/s, datum/efx_wctx/X)
	var/list/P = rl.P
	var/list/A = rl.A
	var/k = rl_k
	var/rp = P["rp"]
	var/stk = rl_st
	var/tg = s[RL92_TAG]
	var/list/fc3 = RLFC(s[RL92_X], s[RL92_Y])
	var/dd = fc3[1]
	var/lat = fc3[2]
	var/rel = BeamFXMod(s[RL92_ANG] - ang, 180)
	var/aligned = (rel < 1 || rel > 179) ? 1 : 0
	var/list/r = s.Copy()
	if((tg == "stamp" || tg == "tail") && X.ball_palm && X.firing && !X.palm_ok && !X.head_ok) return null
	if(tg == "stamp" || tg == "tail" || tg == "surge" || (X.cone && tg == "bloom"))
		var/list/w = RLTW(dd, lat0 + k * (lat - lat0))
		if(aligned)
			r[RL92_SY] = s[RL92_SY] * k
		else
			r[RL92_SX] = s[RL92_SX] * k
			r[RL92_SY] = s[RL92_SY] * k
		if(tg == "surge" && rl.B)
			var/peak = dd - X.surge_ox
			w = RLTW(peak + k * (dd - peak), lat0 + k * (lat - lat0))
			r[RL92_SX] = s[RL92_SX] * k
		r[RL92_X] = w[1]
		r[RL92_Y] = w[2]
		var/list/cuts = list()
		for(var/list/c in s[RL92_CUTS])
			var/list/fcc = RLFC(c[1], c[2])
			var/cd = fcc[1]
			var/fwd = (c[3] * ax + c[4] * ay) > 0
			if(X.hj && !fwd && abs(cd - X.hj_hc) < 1.6)
				if(s[RL92_KIND] == 1) cuts[++cuts.len] = RLSoft(X.hj_Xw + EFX92_GLOW_TAPER * 0.3 * stk, 0, EFX92_GLOW_TAPER * stk)
				else cuts[++cuts.len] = RLSoft(X.hj_Xw, 0, EFX92_SOFT * stk)
			else if(X.pj && fwd && abs(cd - X.pj_pc) < 1.6)
				cuts[++cuts.len] = RLSoft(X.pj_Pw, 1, EFX92_SOFT * stk)
			else
				cuts[++cuts.len] = c
		if(tg == "surge" && X.hj) cuts[++cuts.len] = RLSoft(X.hj_Xw + EFX92_SURGE_SOFT * stk, 0, 2 * EFX92_SURGE_SOFT * stk)
		r[RL92_CUTS] = cuts
		return r
	if((tg == "head" || tg == "erode") && X.hj)
		var/si = RLShift(s, X.hj_m)
		if(X.closed_now && tg == "head" && s[RL92_SH])
			var/list/sh = s[RL92_SH]
			var/list/hcf = A["head_closed"]
			var/list/hcfr = hcf["frames"]
			var/list/hp = hcfr[BeamFXMod(sh[2] + X.hj_m, hcfr.len) + 1]
			si = hp[sh[3]]
		var/list/w2 = RLTW(X.hj_front + X.hj_kb * (dd - X.hj_front), lat0 + X.hj_kb * (lat - lat0))
		var/list/cuts2 = list()
		if(!(tg == "erode" || X.closed_now || !X.head_ok))
			if(s[RL92_KIND] == 0)
				var/list/hd = X.head
				var/list/hcuts2 = hd[RL92_CUTS]
				if(hcuts2.len) cuts2[++cuts2.len] = RLSoft(X.hj_Xw - (EFX92_HEAD_FADE * 0.5 + EFX92_SOFT * 0.5) * stk, 1, EFX92_HEAD_FADE * stk)
			else
				cuts2[++cuts2.len] = RLSoft(X.hj_Xw, 1, EFX92_SOFT * stk)
		r[RL92_ST] = si
		r[RL92_X] = w2[1]
		r[RL92_Y] = w2[2]
		r[RL92_SX] = s[RL92_SX] * X.hj_kb
		r[RL92_SY] = s[RL92_SY] * X.hj_kb
		r[RL92_CUTS] = cuts2
		if(s[RL92_KIND] == 0) r[RL92_LY] = 3.9
		return r
	if(tg == "bloom" && X.pj)
		var/si2 = RLShift(s, X.pj_m)
		var/list/w3 = RLTW(mz + X.pj_kb * (dd - mz), lat0 + X.pj_kb * (lat - lat0))
		var/list/cuts3 = list()
		var/list/oc = s[RL92_CUTS]
		if(oc.len)
			if(X.palm_ok)
				if(s[RL92_KIND] == 0) cuts3[++cuts3.len] = RLSoft(X.pj_Pw + EFX92_SOFT * stk, 0, EFX92_SOFT * stk)
				else cuts3[++cuts3.len] = RLSoft(X.pj_Pw, 0, EFX92_SOFT * stk)
			else if(!isnull(X.bud_c))
				cuts3[++cuts3.len] = RLSoft(X.bud_c + ((s[RL92_KIND] == 0) ? EFX92_JOIN_OV * stk : 0), 0, stk)
		r[RL92_ST] = si2
		r[RL92_X] = w3[1]
		r[RL92_Y] = w3[2]
		r[RL92_SX] = s[RL92_SX] * X.pj_kb
		r[RL92_SY] = s[RL92_SY] * X.pj_kb
		r[RL92_CUTS] = cuts3
		if(s[RL92_KIND] == 0) r[RL92_LY] = 3.85
		return r
	if(tg == "lray" && X.pj)
		var/list/w4 = RLTW(mz + X.pj_kb * (dd - mz), lat0 + X.pj_kb * (lat - lat0))
		r[RL92_X] = w4[1]
		r[RL92_Y] = w4[2]
		r[RL92_SX] = s[RL92_SX] * X.pj_kb
		r[RL92_SY] = s[RL92_SY] * X.pj_kb
		if(s[RL92_KIND] == 0) r[RL92_LY] = 3.8
		return r
	if((tg == "halo" || tg == "flash" || tg == "flare" || tg == "splash" || tg == "ray" || tg == "glint") && X.hj)
		var/kc = X.kc
		var/list/w5 = RLTW(X.hj_front + kc * (dd - X.hj_front), lat0 + kc * (lat - lat0))
		r[RL92_X] = w5[1]
		r[RL92_Y] = w5[2]
		r[RL92_SX] = s[RL92_SX] * kc
		r[RL92_SY] = s[RL92_SY] * kc
		var/list/mc = list()
		for(var/list/c2 in s[RL92_CUTS])
			var/list/fcm = RLFC(c2[1], c2[2])
			var/list/wm = RLTW(X.hj_front + kc * (fcm[1] - X.hj_front), fcm[2])
			mc[++mc.len] = list(wm[1], wm[2], c2[3], c2[4], c2[5] * kc)
		r[RL92_CUTS] = mc
		return r
	if(tg == "spark")
		var/list/w6 = RLTW(dd, lat0 + k * (lat - lat0))
		var/q = sqrt(k)
		r[RL92_X] = w6[1]
		r[RL92_Y] = w6[2]
		r[RL92_SX] = s[RL92_SX] * q
		r[RL92_SY] = s[RL92_SY] * q
		return r
	if(tg == "rbolt")
		var/kp = X.kp_all
		var/list/w7 = RLTW(mz + kp * (dd - mz), lat0 + kp * (lat - lat0))
		r[RL92_X] = w7[1]
		r[RL92_Y] = w7[2]
		r[RL92_SX] = s[RL92_SX] * kp
		r[RL92_SY] = s[RL92_SY] * kp
		return r
	if(tg == "rbolt_e")
		var/q2 = sqrt(k)
		var/list/w8 = RLTW(mz + X.kp_all * (dd - mz), lat0 + k * (lat - lat0))
		r[RL92_X] = w8[1]
		r[RL92_Y] = w8[2]
		r[RL92_SX] = s[RL92_SX] * q2
		r[RL92_SY] = s[RL92_SY] * q2
		return r
	if(tg == "shock")
		if(s[RL92_END] && X.hj)
			var/list/w9 = RLTW(X.hj_front + X.hj_kb * (dd - X.hj_front), lat0 + X.hj_kb * (lat - lat0))
			r[RL92_X] = w9[1]
			r[RL92_Y] = w9[2]
			r[RL92_SX] = s[RL92_SX] * X.hj_kb
			r[RL92_SY] = s[RL92_SY] * X.hj_kb
		else
			var/list/w10 = RLTW(dd, lat0 + k * (lat - lat0))
			r[RL92_X] = w10[1]
			r[RL92_Y] = w10[2]
			r[RL92_SX] = s[RL92_SX] * k
			r[RL92_SY] = s[RL92_SY] * k
		return r
	if(tg == "bflare")
		var/kp2 = X.kp_all
		var/list/w11 = RLTW(mz + kp2 * (dd - mz), lat0 + kp2 * (lat - lat0))
		r[RL92_X] = w11[1]
		r[RL92_Y] = w11[2]
		r[RL92_SX] = s[RL92_SX] * kp2
		r[RL92_SY] = s[RL92_SY] * kp2
		return r
	if(tg == "star")
		var/list/SP = P["star"]
		var/ks = EFX92KbOf(k, rp, SP["Rc"])
		var/list/w12 = RLTW(mz + ks * (dd - mz), lat0 + ks * (lat - lat0))
		r[RL92_X] = w12[1]
		r[RL92_Y] = w12[2]
		r[RL92_SX] = s[RL92_SX] * ks
		r[RL92_SY] = s[RL92_SY] * ks
		return r
	if(tg == "xglint")
		var/list/XG = P["xglint"]
		if(abs(dd - mz) < 30 || !X.hj)
			var/kx = EFX92KbOf(k, rp, XG["core"])
			var/list/w13 = RLTW(mz + kx * (dd - mz), lat0 + kx * (lat - lat0))
			r[RL92_X] = w13[1]
			r[RL92_Y] = w13[2]
			r[RL92_SX] = s[RL92_SX] * kx
			r[RL92_SY] = s[RL92_SY] * kx
		else
			var/list/w14 = RLTW(X.hj_front + X.kc * (dd - X.hj_front), lat0 + X.kc * (lat - lat0))
			r[RL92_X] = w14[1]
			r[RL92_Y] = w14[2]
			r[RL92_SX] = s[RL92_SX] * X.kc
			r[RL92_SY] = s[RL92_SY] * X.kc
		return r
	return r

/datum/beamfx/proc/ChainWidenX(f)
	if(ch.st_wx_for != ch.st_wc)
		ch.st_wx = new /list(12)
		ch.st_wx_for = ch.st_wc
	var/i = BeamFXMod((f - ch.static_f0) / 2, 12) + 1
	var/datum/efx_wctx/X = ch.st_wx[i]
	if(!X)
		X = RLWidenCtx(ChainWidenCtx(f), f, FT(f))
		ch.st_wx[i] = X
	return X

/datum/beamfx/proc/ChainWidenOnly(list/recs, f)
	var/datum/efx_wctx/X = ChainWidenX(f)
	var/list/out = list()
	for(var/list/s in recs)
		var/list/r = RLWidenRec(s, X)
		if(r) out[++out.len] = r
	return out

/datum/beamfx/proc/ChainElArt(list/cp, f)
	var/tp = cp[1]
	var/list/e = cp[2]
	var/t = FT(f)
	if(tp == "lr")
		var/list/fr = e[4]
		var/i = RLAge(t, e[1])
		if(i < 0) return 0
		if(i >= fr.len) return -1
		var/list/A = rl.A["lrays"]
		var/list/V = A[e[2] + 1]
		if(e[8])
			var/list/tiers = V["tiers"]
			V = tiers[e[8] + 1]
		var/list/vfr = V["frames"]
		return vfr[fr[i + 1] + 1]
	var/bf = RLAge(t, e[1])
	if(bf < 0) return 0
	if(bf >= e[4]) return -1
	var/list/AK = rl.A["rbolts"]
	var/list/AV = AK[e[2]]
	var/list/V2 = AV[e[3] + 1]
	var/list/vf = V2["frames"]
	return vf[bf + 1]

/datum/efx_chain/var/list/rh = list()

/datum/efx_chain/var/rs_on = 0

/datum/efx_chain/var/rs_try = 0

/datum/efx_chain/var/list/rs_sig

/datum/efx_chain/var/list/rs_p = list()

/datum/efx_chain/var/list/rs_hx

/datum/efx_chain/var/list/rs_el = list()

/datum/efx_chain/var/list/rs_end = list()

/datum/efx_chain/var/datum/efx_chpiece/rs_fs

/datum/efx_chain/var/datum/efx_chpiece/rs_fr

/datum/efx_chain/var/list/rs_spk = list()

/datum/efx_chain/var/rs_gx

/datum/efx_chain/var/rs_gy

/datum/efx_chain/var/rs_ub = 0

var/list/efxcr_kp = list()

var/list/efxcr_elp = list("su" = 1, "lr" = 1, "rb" = 1, "sh" = 1, "sk" = 1, "gl" = 1, "bo" = 1, "s2" = 1, "cb" = 1, "cr" = 1, "fs" = 1, "fr" = 1)

proc/EFXCRKeyParse(key)
	var/list/P = efxcr_kp[key]
	if(P) return P
	var/el = 0
	if(efxcr_elp[copytext(key, 1, 3)])
		var/a = text2ascii(key, 3)
		el = (a == 124 || a == 64 || (a >= 48 && a <= 57)) ? 1 : 0
	P = list(el)
	if(text2ascii(key, 1) == 98 && text2ascii(key, 2) == 115)
		var/c = findtext(key, ":")
		if(c)
			var/e = c + 1
			var/n = length(key)
			if(e <= n && text2ascii(key, e) == 45) e++
			while(e <= n)
				var/a2 = text2ascii(key, e)
				if(a2 < 48 || a2 > 57) break
				e++
			var/m = text2num(copytext(key, c + 1, e))
			if(!isnull(m))
				var/pre = "[copytext(key, 1, c + 1)]#"
				var/suf = copytext(key, e)
				P = list(el, pre, m, suf, "[pre][suf]")
	if(efxcr_kp.len >= 20000) efxcr_kp = list()
	efxcr_kp[key] = P
	return P

proc/EFXCRSlot(key, kk)
	var/list/P = EFXCRKeyParse(key)
	if(P.len < 4) return key
	return "[P[2]][P[3] + kk][P[4]]"

proc/EFXCRElKey(key)
	var/list/P = EFXCRKeyParse(key)
	return P[1]

/datum/beamfx/proc/ChainRSig(f1)
	var/list/s = ChainSig(f1)
	s.len += 6
	var/n = s.len
	s[n - 5] = b_sig
	s[n - 4] = bgeo ? "\ref[bgeo]" : "-"
	s[n - 3] = fgeo ? "\ref[fgeo]" : "-"
	s[n - 2] = fork_t
	s[n - 1] = RLBendMode(f1)
	s[n] = RLBendMode(f1 + 1)
	return s

proc/EFXCRSigEq(list/a, list/b)
	if(!a || !b || a.len != b.len) return 0
	for(var/i = 1 to a.len)
		var/x = a[i]
		var/y = b[i]
		if(isnum(x) && isnum(y))
			if(abs(x - y) > 0.000001) return 0
		else if(x != y) return 0
	return 1

/datum/beamfx/proc/ChainRQuiet(f1, v1, v2)
	if(v1 != f1 || v2 != f1) return 0
	return ChainQuiet(f1, f1)

/datum/beamfx/proc/ChainRRecord(f1)
	var/list/cl = list()
	for(var/key in ch.rcars)
		var/datum/efx_chbcar/BC = ch.rcars[key]
		if(BC.O) cl[key] = BC.O.layer
	ch.rh += list(list(k, ChainRSig(f1), frame_specs[1], rl_cf[1], rl_lcf[1], cl))
	if(ch.rh.len > 26) ch.rh.Cut(1, 2)

/datum/beamfx/proc/ChainRSlotted(list/E)
	if(E.len >= 7 && E[7]) return E[7]
	var/list/out = list()
	for(var/i = 3 to 5)
		var/list/D = E[i]
		var/list/O = list()
		var/list/G = list()
		for(var/key in D)
			var/list/P = EFXCRKeyParse(key)
			if(P[1]) continue
			if(P.len < 5)
				O[key] = D[key]
				continue
			var/list/g = G[P[5]]
			if(!g)
				g = list(P)
				G[P[5]] = g
			g += P[3]
			g += list(D[key])
		var/list/F = list()
		for(var/fam in G)
			var/list/g2 = G[fam]
			var/lo = g2[2]
			var/hi = g2[2]
			for(var/x = 4 to g2.len step 2)
				if(g2[x] < lo) lo = g2[x]
				if(g2[x] > hi) hi = g2[x]
			var/list/arr = new /list(hi - lo + 1)
			for(var/x2 = 2 to g2.len step 2)
				arr[g2[x2] - lo + 1] = g2[x2 + 1]
			F[fam] = list(lo, arr, (g2.len - 1) / 2, g2[1])
		out += list(list(O, F))
	if(E.len < 7) E.len = 7
	E[7] = out
	return out

/datum/beamfx/proc/ChainRSameVal(i, list/x, list/y)
	if(!y) return 0
	if(i == 1) return EFXCRSpEq(x, y)
	if(!EFXCRSpEq(x[1], y[1])) return 0
	if(!ChainCutsEq(x[2], y[2])) return 0
	if(i == 2)
		var/xe = (x.len >= 3) ? x[3] : null
		var/ye = (y.len >= 3) ? y[3] : null
		return (!xe == !ye) ? 1 : 0
	return (x[3] == y[3]) ? 1 : 0

proc/EFXCRSpEq(list/a, list/b)
	if(a[1] != b[1] || a[2] != b[2] || a[3] != b[3]) return 0
	if(abs(a[4] - b[4]) > 0.01 || abs(a[5] - b[5]) > 0.01) return 0
	if(abs(a[6] - b[6]) > 0.0001) return 0
	if(abs(a[7] - b[7]) > 0.00001 || abs(a[8] - b[8]) > 0.00001) return 0
	if(abs(a[10] - b[10]) > 0.00001) return 0
	var/ca = (a.len >= BFX_CAR) ? a[BFX_CAR] : null
	var/cb = (b.len >= BFX_CAR) ? b[BFX_CAR] : null
	return (ca == cb) ? 1 : 0

/datum/beamfx/proc/ChainRSameEnt(list/A, list/B, d)
	for(var/i = 1 to 3)
		var/list/TA = A[i]
		var/list/TB = B[i]
		var/list/a = TA[1]
		var/list/b = TB[1]
		if(a.len != b.len) return 0
		for(var/key in a)
			if(!ChainRSameVal(i, a[key], b[key])) return 0
		var/list/fa = TA[2]
		var/list/fb = TB[2]
		if(fa.len != fb.len) return 0
		for(var/fam in fa)
			var/list/x = fa[fam]
			var/list/y = fb[fam]
			if(!y || x[3] != y[3]) return 0
			var/list/xa = x[2]
			var/list/ya = y[2]
			var/off = x[1] + d - y[1]
			for(var/ix = 1 to xa.len)
				var/list/v = xa[ix]
				if(!v) continue
				var/iy = ix + off
				if(iy < 1 || iy > ya.len) return 0
				if(!ChainRSameVal(i, v, ya[iy])) return 0
	return 1

/datum/beamfx/proc/ChainRTry(f1)
	var/n = ch.rh.len
	if(n < 13) return 0
	var/list/E0 = ch.rh[n]
	for(var/i = n - 12 to n - 1)
		var/list/Ei = ch.rh[i]
		if(Ei[1] != E0[1] - (n - i)) return 0
		if(!EFXCRSigEq(Ei[2], E0[2])) return 0
	if(!ChainRSameEnt(ChainRSlotted(E0), ChainRSlotted(ch.rh[n - 12]), 12)) return 0
	return 1

/datum/beamfx/proc/ChainRSlotZ(list/ents, i, zh)
	var/list/e0 = ents[1]
	if(e0)
		var/list/sp0 = (i == 1) ? e0 : e0[1]
		return sp0[BFX_ZL]
	if(!isnull(zh)) return zh
	for(var/ei = 1 to ents.len)
		var/list/e1 = ents[ei]
		if(!e1) continue
		var/list/sp1 = (i == 1) ? e1 : e1[1]
		return sp1[BFX_ZL]
	return 0

/datum/beamfx/proc/ChainFiltLoop(obj/energyfx/O, i, list/xy, lp)
	var/first = 1
	for(var/list/p in xy)
		if(first)
			animate(O.filters[i], x = p[1], y = p[2], time = 0.5, loop = lp, easing = JUMP_EASING, flags = ANIMATION_END_NOW | ANIMATION_PARALLEL)
			first = 0
		else
			animate(O.filters[i], x = p[1], y = p[2], time = 0.5, easing = JUMP_EASING, flags = ANIMATION_CONTINUE)
	energyfx_chain_issue += xy.len

/datum/beamfx/proc/ChainRXYLoops(obj/energyfx/O, base, list/rows, lp)
	var/nf = 0
	for(var/list/r in rows)
		if(r)
			nf = r.len / 2
			break
	if(!nf) return
	var/list/last
	for(var/list/r0 in rows)
		last = r0
	for(var/f = 1 to nf)
		var/list/xy = list()
		var/list/prev = last
		var/same = 1
		var/fx
		var/fy
		for(var/ri = 1 to rows.len)
			var/list/r = rows[ri]
			var/list/use = r ? r : prev
			if(r) prev = r
			var/x = use[f * 2 - 1]
			var/y = use[f * 2]
			if(isnull(fx))
				fx = x
				fy = y
			else if(abs(x - fx) > 0.000001 || abs(y - fy) > 0.000001) same = 0
			xy += list(list(x, y))
		if(!same) ChainFiltLoop(O, base + f, xy, lp)

/datum/beamfx/proc/ChainRMaskRows(datum/efx_chpiece/PC, list/ents)
	var/cx0 = PC.cbx + PC.B / 2
	var/cy0 = PC.cby + PC.B / 2
	var/list/rows = list()
	for(var/ei = 1 to ents.len)
		var/list/e = ents[ei]
		if(!e)
			rows += list(null)
			continue
		var/list/sp = e[1]
		var/cx = sp[BFX_X]
		var/cy = sp[BFX_Y]
		var/list/r = list()
		for(var/list/c in e[2])
			var/nx = c[3]
			var/ny = c[4]
			var/g = (abs(nx) > 0.99 || abs(ny) > 0.99) ? 0 : 1
			var/dist = (cx - c[1]) * nx + (cy - c[2]) * ny
			var/qx = cx - dist * nx
			var/qy = cy - dist * ny
			var/off = c[5] / 2 + 0.5 + (g ? 0 : EFX92_BLOCK_AXIS / 2)
			r += qx - cx0
			r += qy - cy0
			r += qx - nx * off - cx0
			r += qy - ny * off - cy0
		rows += list(r)
	return rows

/datum/beamfx/proc/ChainRLcRows(list/ents)
	var/list/rows = list()
	for(var/ei = 1 to ents.len)
		var/list/e = ents[ei]
		rows += list(e ? RLLcPos(e[2]) : null)
	return rows

/datum/beamfx/proc/ChainRLoopPiece(i, key, list/ents, list/first, datum/efx_chpiece/PC, list/carz, lp, zh)
	var/list/sp0 = (i == 1) ? first : first[1]
	if(!PC)
		if(i == 1) PC = ChainRNew(key, sp0, (sp0.len >= BFX_CAR) ? sp0[BFX_CAR] : null, null)
		else if(i == 2) PC = ChainPieceNew(key, sp0, first[2], (first.len >= 3) ? first[3] : null)
		else PC = ChainRNew(key, sp0, first[3], first[2])
		if(!PC) return null
	ChainPieceStop(PC)
	var/zl = ChainRSlotZ(ents, i, zh)
	if(PC.O.layer != zl) ChainZ(PC.O, zl)
	if(i == 2)
		if(abs(sp0[BFX_X] - (PC.cbx + PC.B / 2)) > world.icon_size * 3 / 2 || abs(sp0[BFX_Y] - (PC.cby + PC.B / 2)) > world.icon_size * 3 / 2) ChainCarPlace(PC, sp0)
		if(PC.car.layer != zl) ChainZ(PC.car, zl)
		var/list/rows = ChainRMaskRows(PC, ents)
		var/list/pf
		for(var/list/e in ents)
			if(e)
				pf = e
				break
		var/list/pl0 = ChainPlans(pf[2], pf[1])
		ChainMasks(PC.car, pl0, PC.cbx + PC.B / 2, PC.cby + PC.B / 2, PC.xm)
		PC.msk = pl0
		PC.mcx = PC.cbx + PC.B / 2
		PC.mcy = PC.cby + PC.B / 2
		PC.qx = sp0[BFX_X]
		PC.qy = sp0[BFX_Y]
		PC.cuts = pf[2]
		ChainRXYLoops(PC.car, 0, rows, lp)
	else if(i == 3)
		var/list/rows2 = ChainRLcRows(ents)
		var/list/q0
		for(var/list/r0 in rows2)
			if(r0)
				q0 = r0
				break
		var/list/sts = list()
		for(var/list/c in first[2])
			sts += EFX92CutState(c)
		ChainLcFilters(PC.O, PC.light, sts, q0)
		PC.lcq = q0
		ChainRXYLoops(PC.O, PC.lfb, rows2, lp)
	var/list/steps = list()
	var/list/last
	var/bx0 = PC.car ? PC.cbx : (PC.bkey ? PC.pbx : ch.rx)
	var/by0 = PC.car ? PC.cby : (PC.bkey ? PC.pby : ch.ry)
	var/lfam
	var/hx
	var/hy
	var/la
	var/lpr
	var/lsx
	var/lsy
	var/ma
	var/mb
	var/md
	var/me
	for(var/ei = 1 to ents.len)
		var/list/e2 = ents[ei]
		var/list/sp = e2 ? ((i == 1) ? e2 : e2[1]) : null
		if(!sp)
			steps += list(list(4, 0.5, null, null, 0, null, 0))
			continue
		last = sp
		var/fam = sp[BFX_FAM]
		if(fam != lfam)
			var/list/f = BEAMFX_FAM[fam]
			hx = f[2] / 2
			hy = f[3] / 2
			lfam = fam
		var/a = sp[BFX_ANG]
		var/p = sp[BFX_PRE]
		var/sx = sp[BFX_SX]
		var/sy = sp[BFX_SY]
		if(isnull(ma) || a != la || p != lpr || sx != lsx || sy != lsy)
			var/ca = cos(a)
			var/sa = sin(a)
			var/cp = cos(p)
			var/spp = sin(p)
			ma = ca * sx * cp - sa * sy * spp
			mb = -ca * sx * spp - sa * sy * cp
			md = sa * sx * cp + ca * sy * spp
			me = -sa * sx * spp + ca * sy * cp
			la = a
			lpr = p
			lsx = sx
			lsy = sy
		steps += list(list(7, 0.5, fam, sp[BFX_ST], PC.light, matrix(ma, mb, sp[BFX_X] - (bx0 + hx), md, me, sp[BFX_Y] - (by0 + hy)), clamp(sp[BFX_ALPHA] * 255, 0, 255)))
	ChainSeq(PC.O, steps, lp)
	PC.looping = 1
	PC.shown = 1
	PC.idle = 0
	PC.spec = last
	var/bk = (i == 1) ? ((sp0.len >= BFX_CAR) ? sp0[BFX_CAR] : null) : ((i == 3) ? first[3] : null)
	if(bk && !PC.light)
		var/cz = carz[bk]
		carz[bk] = isnull(cz) ? zl : min(cz, zl)
	return PC

/datum/beamfx/proc/ChainRGoPrep(f1)
	var/list/st = list()
	var/list/raw = list()
	for(var/j = 0 to 11)
		var/list/W = ChainFlow(f1 + 2 * j, null)
		if(!W) return null
		st += list(list(W[2], W[3], W[4], W[9]))
		raw += list(W[1])
	return list(st, raw)

/datum/beamfx/proc/ChainRGoStatic(f1, list/prep)
	var/n = ch.rh.len
	var/list/srcs = list(ch.rh[n])
	for(var/j = 1 to 11)
		srcs += list(ch.rh[n - 12 + j])
	var/list/SL = list()
	var/list/kks = list()
	for(var/list/E in srcs)
		SL += list(ChainRSlotted(E))
		kks += E[1]
	var/list/st = prep[1]
	var/list/raw = prep[2]
	ch.st_fr = st
	ch.st_raw = raw
	ch.st_wc = new /list(12)
	ch.static_f0 = f1
	ch.rs_hx = new /list(12)
	var/list/reuse = list(list(), list(), list())
	var/list/LD = list(ch.rp, ch.rc, ch.rl)
	for(var/i = 1 to 3)
		var/list/D = LD[i]
		var/list/R = reuse[i]
		for(var/key in D)
			var/datum/efx_chpiece/PC = D[key]
			if(EFXCRElKey(key))
				ChainPieceFree(PC)
				continue
			R[EFXCRSlot(key, k)] = PC
	ch.rp = list()
	ch.rc = list()
	ch.rl = list()
	ch.rs_p = list()
	var/list/carz = list()
	for(var/i = 1 to 3)
		var/list/R2 = reuse[i]
		var/list/okeys = list()
		var/list/fr = list()
		for(var/s = 1 to 12)
			var/list/SLs = SL[s]
			var/list/T = SLs[i]
			for(var/key in T[1])
				okeys[key] = 1
			var/list/TF = T[2]
			for(var/fam in TF)
				var/list/x = TF[fam]
				var/list/xa = x[2]
				var/lo = x[1] + kks[s]
				var/hi = lo + xa.len - 1
				var/list/r = fr[fam]
				if(!r) fr[fam] = list(lo, hi, x[4])
				else
					if(lo < r[1]) r[1] = lo
					if(hi > r[2]) r[2] = hi
		for(var/key in okeys)
			var/list/ents = list()
			var/list/first
			for(var/s2 = 1 to 12)
				var/list/SLs2 = SL[s2]
				var/list/T2 = SLs2[i]
				var/list/O2 = T2[1]
				var/list/e = O2[key]
				ents += list(e)
				if(!first && e) first = e
			var/datum/efx_chpiece/PC = R2[key]
			if(PC) R2 -= key
			PC = ChainRLoopPiece(i, key, ents, first, PC, carz, -1)
			if(PC) ch.rs_p += PC
		for(var/fam in fr)
			var/list/r2 = fr[fam]
			var/list/P = r2[3]
			var/list/arrs = list()
			var/list/los = list()
			for(var/s3 = 1 to 12)
				var/list/SLs3 = SL[s3]
				var/list/T3 = SLs3[i]
				var/list/TF3 = T3[2]
				var/list/x3 = TF3[fam]
				arrs += list(x3 ? x3[2] : null)
				los += x3 ? (x3[1] + kks[s3]) : 0
			var/zb = (P[2] == "bs0:#") ? 1 : 0
			for(var/M = r2[1] to r2[2])
				var/list/ents2 = list()
				var/list/first2
				for(var/s4 = 1 to 12)
					var/list/a4 = arrs[s4]
					var/list/e4
					if(a4)
						var/ix = M - los[s4] + 1
						if(ix >= 1 && ix <= a4.len) e4 = a4[ix]
					ents2 += list(e4)
					if(!first2 && e4) first2 = e4
				if(!first2) continue
				var/key2 = "[P[2]][M][P[4]]"
				var/datum/efx_chpiece/PC2 = R2[key2]
				if(PC2) R2 -= key2
				PC2 = ChainRLoopPiece(i, key2, ents2, first2, PC2, carz, -1, zb ? (4 + (M - k + 500) * 0.00001) : null)
				if(PC2) ch.rs_p += PC2
	for(var/list/R3 in reuse)
		for(var/key in R3)
			ChainPieceFree(R3[key])
	for(var/bk in carz)
		var/datum/efx_chbcar/BC = ch.rcars[bk]
		if(BC && BC.paint && BC.O)
			var/z = carz[bk] - 0.000003
			if(BC.O.layer != z) ChainZ(BC.O, z)
	ch.rs_el = list()
	ch.rs_end = list()
	ch.rs_ub = max(0, rl_uid - 2000)
	var/top = 0
	for(var/datum/bfx_obj/o in objs)
		top = max(top, o.uid)
	ch.seen_uid = top
	ch.seen_rl = rl_uid
	ChainRElAll(f1)
	ChainRFlashStatic(f1)
	var/list/fr0 = ChainPhase(f1)
	ChainRFlare(f1, FT(f1), fr0[1])
	ChainRParticles(f1, 1)
	ch.rs_sig = ChainRSig(f1)
	ch.rs_on = 1
	energyfx_chain_static_in++

/datum/beamfx/proc/ChainRHeadCtx(f)
	var/i = BeamFXMod((f - ch.static_f0) / 2, 12) + 1
	var/list/h = ch.rs_hx[i]
	if(h) return h
	var/list/recs = ChainPhaseRaw(f)
	if(abs(rl_k - 1) > 0.000001) recs = RLWiden(recs, f, FT(f))
	var/bm0 = rl_bm
	rl_bm = RLBendMode(f)
	var/list/hrec
	for(var/list/r in recs)
		if(r[RL92_TAG] == "head" && r[RL92_KIND] == 0 && r[RL92_BALL])
			hrec = r
			break
	var/hdc
	var/hoff
	var/list/fe
	var/list/fes
	if(hrec)
		hdc = (hrec[RL92_X] - Ox) * ax + (hrec[RL92_Y] - Oy) * ay
		hoff = hdc - RLGeoS(hdc)
		if(rl_bm == 1)
			var/list/hb = hrec[RL92_BALL]
			var/Sb = bgeo.SofD(hdc) - hb[1] * rl_st
			var/list/hcu = hrec[RL92_CUTS]
			var/de = bgeo.DofS((hcu && hcu.len) ? Sb - hb[2] * rl_st - EFX92_FLOW_GAP : Sb)
			fe = list(WX(de), WY(de), -ax, -ay, 1)
			fes = list(WX(de - EFX92_FLOW_FADE / 2), WY(de - EFX92_FLOW_FADE / 2), -ax, -ay, EFX92_FLOW_FADE)
	h = list(hdc, hoff, fe, fes, rl_bm)
	rl_bm = bm0
	ch.rs_hx[i] = h
	return h

/datum/beamfx/proc/ChainRRouteEls(list/recs, f, list/hx, uid)
	var/list/fs0 = frame_specs
	var/list/cf0 = rl_cf
	var/list/lf0 = rl_lcf
	var/bm0 = rl_bm
	var/er0 = emit_raw
	frame_specs = list(list(), list())
	rl_cf = list(list(), list())
	rl_lcf = list(list(), list())
	rl_bm = hx[5]
	emit_raw = 1
	for(var/list/r in recs)
		var/si = r[RL92_ST]
		if(isnull(si) || si < 0) continue
		var/kind = r[RL92_KIND]
		var/tg = r[RL92_TAG]
		var/zl = kind ? 0 : (r[RL92_LY] + max(0, uid - ch.rs_ub) * 0.000001)
		var/cls = EFX92BendCls(tg)
		var/list/cuts = r[RL92_CUTS]
		if(cls == EFXB_FLOW) cuts = RLFlowCuts(cuts, hx[1], hx[2], (tg == "surge") ? hx[4] : hx[3])
		if(rl_bm == 1 && cls == EFXB_HEAD && r[RL92_BALL]) RLBendSplit(1, r, zl, cuts)
		else RLRoute(1, r, "[r[RL92_KEY]]", cls, zl, cuts)
	emit_raw = er0
	var/list/res = list(frame_specs[1], rl_cf[1], rl_lcf[1])
	frame_specs = fs0
	rl_cf = cf0
	rl_lcf = lf0
	rl_bm = bm0
	return res

/datum/beamfx/proc/ChainRElRecs(list/cp, f, list/fr, list/base_holder)
	if(cp[1] == "lr" || cp[1] == "rb")
		var/list/pair = ChainElArt(cp, f)
		if(!islist(pair)) return pair
		var/list/base = base_holder[1]
		if(!base)
			base = ChainElRecsAt(cp, f, fr)
			if(abs(rl_k - 1) > 0.000001 && base.len)
				var/list/wb = list()
				for(var/list/rw0 in ChainWidenOnly(base, f))
					if(ChainElTag(rw0[RL92_TAG])) wb += list(rw0)
				base = wb
			base_holder[1] = base
		for(var/list/rb in base)
			rb[RL92_ST] = pair[rb[RL92_KIND] + 1]
		return base
	var/list/recs = ChainElRecsAt(cp, f, fr)
	if(abs(rl_k - 1) > 0.000001 && recs.len)
		var/list/w = list()
		for(var/list/rw in ChainWidenOnly(recs, f))
			if(ChainElTag(rw[RL92_TAG])) w += list(rw)
		recs = w
	return recs

/datum/beamfx/proc/ChainRElStatic(list/el, f1)
	var/list/cp = el.Copy()
	if(el[1] != "su")
		var/list/s0 = el[2]
		cp[2] = s0.Copy()
	var/list/per = list(list(), list(), list())
	var/list/holder = list(null)
	var/started = 0
	var/lead = 0
	var/n = 0
	rl_draw = 1
	for(var/j = 0 to 400)
		var/f = f1 + 2 * j
		var/list/fr = ChainPhase(f)
		var/list/recs = ChainRElRecs(cp, f, fr, holder)
		if(!islist(recs))
			if(recs < 0)
				if(!started) break
			recs = list()
		if(!recs.len)
			if(!started)
				lead++
				if(cp[1] != "su" && j > 4) break
				if(cp[1] == "su")
					var/datum/bfx_obj/o = cp[2]
					var/list/Hd = fr[2]
					var/age = FT(f) - o.t0
					if(age >= 0 && o.d0 + o.v * age >= fr[1] - Hd["R"] * 0.4 * rl_st) break
				continue
			break
		started = 1
		n = j + 1
		var/list/outs = ChainRRouteEls(recs, f, ChainRHeadCtx(f), cp[3])
		for(var/i = 1 to 3)
			var/list/D = outs[i]
			var/list/P = per[i]
			for(var/key in D)
				var/list/e = D[key]
				var/list/sp = (i == 1) ? e : e[1]
				if(!ChainOnMap(sp[BFX_X], sp[BFX_Y])) continue
				if(!P[key]) P[key] = list()
				var/list/L = P[key]
				while(L.len < j - lead) L += list(null)
				L += list(e)
	var/id = "[cp[1]][cp[3]]"
	var/list/made = list()
	for(var/i = 1 to 3)
		var/list/P2 = per[i]
		for(var/key in P2)
			var/list/L2 = P2[key]
			var/list/first
			for(var/list/e2 in L2)
				if(e2)
					first = e2
					break
			if(!first) continue
			var/list/ents = list()
			for(var/z = 1 to lead)
				ents += list(null)
			ents += L2
			ents += list(null)
			var/datum/efx_chpiece/PE = ChainRLoopPiece(i, key, ents, first, null, list(), 1)
			if(!PE) continue
			var/list/sp0 = (i == 1) ? first : first[1]
			if(PE.O.layer != sp0[BFX_ZL]) ChainZ(PE.O, sp0[BFX_ZL])
			PE.spec = null
			ch.rs_el["[i]|[key]"] = PE
			made += "[i]|[key]"
	ch.rs_end[id] = list(k + n + 1, made)

/datum/beamfx/proc/ChainRElDrop(id)
	var/list/e = ch.rs_end[id]
	if(!e) return
	for(var/key in e[2])
		var/datum/efx_chpiece/PE = ch.rs_el[key]
		if(PE) ChainPieceFree(PE)
		ch.rs_el -= key
	ch.rs_end -= id

/datum/beamfx/proc/ChainRElAll(f1)
	for(var/list/el in ChainElAll())
		if(el[1] == "su" || el[1] == "lr" || el[1] == "rb") ChainRElStatic(el, f1)

/datum/beamfx/proc/ChainRStaticTick(f1)
	energyfx_chain_static_ticks++
	var/t = FT(f1)
	var/list/fr = ChainPhase(f1)
	var/xh = fr[1]
	var/list/Hd = fr[2]
	var/front = xh - Hd["R"] * 0.4 * rl_st
	var/surges_on = isnull(rl.P["surges"]) ? 1 : rl.P["surges"]
	var/top = ch.seen_uid
	var/list/alive = list()
	for(var/datum/bfx_obj/o in objs)
		if(o.kind != "surge")
			alive += o
			continue
		if(!surges_on || !rl.B) continue
		var/age = t - o.t0
		if(age >= 0 && o.d0 + o.v * age >= front)
			if(!(o.uid in rl_arrived))
				rl_arrived += o.uid
				rl_flares[++rl_flares.len] = list(o.t0 + (front - o.d0) / o.v, o.scale)
			ChainRElDrop("su[o.uid]")
			continue
		alive += o
		if(o.uid > ch.seen_uid) ChainRElStatic(list("su", o, o.uid), f1)
		top = max(top, o.uid)
	objs = alive
	ch.seen_uid = top
	var/rtop = ch.seen_rl
	var/list/kl = list()
	for(var/list/r in rl_lrays)
		var/list/ek = ch.rs_end["lr[r[9]]"]
		if(ek && ek[1] <= k)
			ChainRElDrop("lr[r[9]]")
			continue
		kl[++kl.len] = r
		if(r[9] > ch.seen_rl) ChainRElStatic(list("lr", r, r[9]), f1)
		rtop = max(rtop, r[9])
	rl_lrays = kl
	var/list/kb = list()
	for(var/list/b in rl_rbolts)
		var/list/ek2 = ch.rs_end["rb[b[11]]"]
		if(ek2 && ek2[1] <= k)
			ChainRElDrop("rb[b[11]]")
			continue
		kb[++kb.len] = b
		if(b[11] > ch.seen_rl) ChainRElStatic(list("rb", b, b[11]), f1)
		rtop = max(rtop, b[11])
	rl_rbolts = kb
	ch.seen_rl = max(rtop, rl_uid)
	var/list/ks = list()
	for(var/list/sp in rl_sparks)
		if(t - sp[1] < sp[6]) ks[++ks.len] = sp
	rl_sparks = ks
	var/list/kg = list()
	for(var/list/gl in rl_glints)
		if(t - gl[1] < gl[6]) kg[++kg.len] = gl
	rl_glints = kg
	rl_end_xh = xh
	ChainRFlare(f1, t, xh)
	ChainImpact(f1)

/datum/beamfx/proc/ChainRAnchor(x, y, bm)
	if(bm != 1 || !bgeo) return list(x, y)
	var/rx = x - Ox
	var/ry = y - Oy
	var/dc = rx * ax + ry * ay
	var/lat = rx * nx + ry * ny
	var/list/E = bgeo.Eval(bgeo.SofD(dc))
	return list(E[1] - E[4] * lat, E[2] + E[3] * lat)

/datum/beamfx/proc/ChainRFlare(f1, t, xh)
	var/fl = 0
	var/list/kf = list()
	for(var/list/f in rl_flares)
		var/dt = t - f[1]
		if(dt > 0.25) continue
		kf[++kf.len] = f
		if(dt >= 0 && dt < 0.2) fl = max(fl, f[2] * ((1 - dt / 0.2) ** 1.3))
	rl_flares = kf
	var/datum/efx_chpiece/PF = ch.rs_fs
	if(PF && PF.boost) ChainBoostSet(PF, 1 + 0.25 * fl, PF.bst_ax, PF.bst_ay)
	var/datum/efx_chpiece/PR = ch.rs_fr
	var/list/sp
	if(fl > 0.01 && rl.B)
		var/list/FL = rl.B["flash"]
		var/list/FA = FL["frames"]
		var/fres = FL["res"]
		if(isnull(fres)) fres = 1
		var/ksc = rl.P["flare_k"] * (0.75 + 0.25 * fl) / fres
		var/list/raw = list()
		RLRec(raw, FA[BeamFXMod(floor((f1 - fi0) / 2), FA.len) + 1], WX(xh), WY(xh), 0, ksc, ksc, min(1, 0.85 * fl), 0, 0, 1, null, "flare", "fr")
		if(abs(rl_k - 1) > 0.000001) raw = ChainWidenOnly(raw, f1)
		var/list/outs = ChainRRouteEls(raw, f1, ChainRHeadCtx(f1), 0)
		var/list/P1 = outs[1]
		for(var/key in P1)
			sp = P1[key]
			break
		if(sp && !ChainOnMap(sp[BFX_X], sp[BFX_Y])) sp = null
	if(sp)
		if(!PR)
			PR = ChainRNew("fr|static", sp, null, null)
			if(!PR) return
			ch.rs_fr = PR
		ChainPieceSet(PR, sp)
	else if(PR)
		ChainPieceHide(PR)

/datum/beamfx/proc/ChainRFlashStatic(f1)
	if(!rl.B) return
	var/t = FT(f1)
	if(!Struggling(f1, 0) || isnull(t_hit) || t < t_hit) return
	var/list/FL = rl.B["flash"]
	var/list/FA = FL["frames"]
	var/fres = FL["res"]
	if(isnull(fres)) fres = 1
	var/c = Contact(t, f1, 0)
	var/cd = isnull(c) ? (Hr(t, f1, 0) + EFX92_CONTACT) : c
	var/k0 = rl.P["flash_k"] / fres
	var/n = FA.len
	var/list/raw0 = list()
	RLRec(raw0, FA[1], WX(cd - 3), WY(cd - 3), 0, k0, k0, 0.9, 0, 0, 1, null, "flash", "fs")
	if(abs(rl_k - 1) > 0.000001) raw0 = ChainWidenOnly(raw0, f1)
	if(!raw0.len) return
	var/list/r = raw0[1]
	var/list/an = ChainRAnchor(r[RL92_X], r[RL92_Y], RLBendMode(f1))
	var/list/hx = ChainRHeadCtx(f1)
	var/list/sps = list()
	for(var/j = 0 to n - 1)
		r[RL92_ST] = FA[BeamFXMod(floor((f1 + 2 * j - fi0) / 2), n) + 1]
		var/list/outs = ChainRRouteEls(list(r), f1, hx, 0)
		var/list/P1 = outs[1]
		var/list/sp
		for(var/key in P1)
			sp = P1[key]
			break
		sps += list(sp)
	var/list/sp0 = sps[1]
	if(!sp0) return
	var/datum/efx_chpiece/PC = ch.rs_fs
	if(!PC)
		PC = ChainRNew("fs|static", sp0, null, null)
		if(!PC) return
		ChainBoostNew(PC)
		ChainJitNew(PC)
		ch.rs_fs = PC
	if(!PC.jit) return
	ChainPieceStop(PC)
	var/list/steps = list()
	for(var/si = 1 to sps.len)
		steps += list(ChainStepOf(PC, sps[si], 0.5))
	ChainSeq(PC.O, steps, -1)
	var/list/js = list()
	var/f0m = BeamFXMod(fi0, 97) * 31
	for(var/j = 0 to 96)
		var/s = 0.88 + 0.28 * BeamFXMod(BeamFXMod(f1 + 2 * j, 97) * 62 + f0m, 97) / 97
		js += list(list(2, 0.5, null, null, 0, ChainBoostM(PC, s, an[1], an[2]), null))
	ChainSeq(PC.jit, js, -1)
	PC.looping = 1
	PC.shown = 1
	PC.idle = 0
	PC.spec = sps[sps.len]
	PC.bst_ax = an[1]
	PC.bst_ay = an[2]
	PC.bst = 1

/datum/beamfx/proc/ChainRGlint(on)
	var/list/gs = rl_gspark
	if(!gs || !gs.len) return
	if(!on)
		if(ch.glint && ch.glint.particles)
			var/particles/beamfx_speck/PP0 = ch.glint.particles
			PP0.spawning = 0
		ch.glint_on = 0
		return
	var/c = Contact(FT(2 * k), 2 * k, 0)
	if(isnull(c)) return
	var/obj/energyfx/E = ch.glint
	if(!E)
		E = ChainGet(/obj/energyfx/rlsharp, ch.root)
		if(!E) return
		E.icon = null
		E.blend_mode = BLEND_ADD
		E.color = null
		E.alpha = 255
		var/list/stt = rl.S[gs[1] + 1]
		var/list/fam = BEAMFX_FAM[rl.fams[stt[1] + 1]]
		var/particles/beamfx_speck/PP = new
		PP.icon = fam[1]
		var/list/sts = list()
		for(var/idx in gs)
			var/list/s2 = rl.S[idx + 1]
			sts += s2[2]
		PP.icon_state = sts
		ch.glint_art = gs
		PP.width = 400
		PP.height = 400
		PP.count = 120
		PP.lifespan = generator("num", 2.5, 5)
		PP.fadein = 0.3
		PP.fade = 2
		PP.friction = 0.15
		PP.grow = list(-0.05, -0.05)
		PP.scale = list(0.95, 0.95)
		PP.position = generator("circle", 6, 14)
		PP.velocity = generator("circle", 9, 26)
		E.particles = PP
		ch.glint = E
	var/list/G = rl.P["glint"]
	var/particles/beamfx_speck/P2 = E.particles
	var/sp = G["per_tick"] * 2
	if(P2.spawning != sp) P2.spawning = sp
	var/list/an = ChainRAnchor(WX(c - 4), WY(c - 4), RLBendMode(2 * k))
	var/gx = an[1] - ch.rx - 16
	var/gy = an[2] - ch.ry - 16
	if(isnull(ch.glint_x) || abs(gx - ch.glint_x) > 0.000001 || abs(gy - ch.glint_y) > 0.000001)
		E.transform = matrix(1, 0, gx, 0, 1, gy)
		ch.glint_x = gx
		ch.glint_y = gy
		energyfx_chain_issue++
	ch.glint_on = 1

/datum/beamfx/proc/ChainRSparkSet(f1, on)
	var/list/gs = rl_gspark
	if(!gs || !gs.len) return
	var/list/runs = list()
	if(on && bgeo && RLBendMode(f1) == 1 && !s_dead)
		var/now = FT(f1)
		var/H = Hr(now, f1, 0)
		var/lo = isnull(release_t) ? (mz + 24) : (Back(now, f1) + 12)
		if(H && H - lo >= 40)
			for(var/datum/efx_piece/P in bgeo.pieces)
				if(P.arc) continue
				var/a0 = max(lo, P.u0 * bgeo.D)
				var/a1 = min(H - 12, P.u1 * bgeo.D)
				if(a1 - a0 < 4) continue
				runs += list(list(P, a0, a1))
	var/need = runs.len * 2
	if(!need)
		for(var/obj/energyfx/X in ch.rs_spk)
			if(X.particles)
				var/particles/beamfx_speck/PX = X.particles
				PX.spawning = 0
		return
	while(ch.rs_spk.len > need)
		var/obj/energyfx/X2 = ch.rs_spk[ch.rs_spk.len]
		ch.rs_spk.len--
		ChainPut(X2)
	var/list/sl = RLP("spark_lat", list(1, 7))
	var/rp = rl.P["rp"]
	var/rate0 = RLP("spark_rate", 0.25)
	for(var/ri = 1 to runs.len)
		var/list/R = runs[ri]
		var/datum/efx_piece/P2 = R[1]
		var/rho = P2.l / bgeo.D
		var/Ls = R[3] - R[2]
		var/Lw = Ls * rho
		var/dcm = (R[2] + R[3]) / 2
		var/al = (dcm - P2.u0 * bgeo.D) * rho
		var/cx = P2.x0 + P2.ex * al - P2.ey * lat0
		var/cy = P2.y0 + P2.ey * al + P2.ex * lat0
		var/ra = arctan(P2.ex, P2.ey)
		for(var/side in list(1, -1))
			var/idx = (ri - 1) * 2 + ((side > 0) ? 1 : 2)
			var/obj/energyfx/E = (idx <= ch.rs_spk.len) ? ch.rs_spk[idx] : null
			if(!E)
				E = ChainGet(/obj/energyfx/rlsharp, ch.root)
				if(!E) return
				var/list/stt = rl.S[gs[1] + 1]
				var/list/fam = BEAMFX_FAM[rl.fams[stt[1] + 1]]
				E.icon = null
				E.blend_mode = BLEND_ADD
				E.color = null
				E.alpha = 255
				var/particles/beamfx_speck/PP = new
				PP.icon = fam[1]
				var/list/sts = list()
				for(var/i2 in gs)
					var/list/s2 = rl.S[i2 + 1]
					sts += s2[2]
				PP.icon_state = sts
				PP.lifespan = generator("num", 2.2, 4.2)
				PP.fadein = 1
				PP.fade = 1.5
				PP.friction = 0
				PP.grow = list(0, 0)
				PP.scale = list(0.85, 0.85)
				PP.bound1 = vector(-4000, -4000, -10)
				PP.bound2 = vector(4000, 4000, 10)
				E.particles = PP
				if(idx <= ch.rs_spk.len) ch.rs_spk[idx] = E
				else ch.rs_spk += E
			var/particles/beamfx_speck/P3 = E.particles
			var/rate = rate0 * Ls / world.icon_size
			P3.width = ceil(Lw + 2 * 64)
			P3.height = 96
			P3.count = ceil(rate * 10) + 20
			P3.spawning = rate
			P3.position = generator("box", vector(-Lw / 2, side * (rp + sl[1]), 0), vector(Lw / 2 - 12, side * (rp + sl[2]), 0))
			P3.velocity = generator("box", vector(Vs * 0.025 * rho, side * 0.4, 0), vector(Vs * 0.07 * rho, side * 1.2, 0))
			E.transform = matrix(cos(ra), -sin(ra), cx - ch.rx - 16, sin(ra), cos(ra), cy - ch.ry - 16)
			energyfx_chain_issue++

/datum/beamfx/proc/ChainRParticles(f1, on)
	var/hit = (on && !isnull(t_hit) && Struggling(f1, 0) && isnull(end_t)) ? 1 : 0
	ChainRGlint(hit)
	ChainRSparkSet(f1, on)

/datum/beamfx/proc/ChainRLeaveStatic()
	for(var/datum/efx_chpiece/PC in ch.rs_p)
		ChainPieceFree(PC)
	ch.rs_p = list()
	for(var/key in ch.rs_el)
		ChainPieceFree(ch.rs_el[key])
	ch.rs_el = list()
	ch.rs_end = list()
	if(ch.rs_fs)
		ChainPieceFree(ch.rs_fs)
		ch.rs_fs = null
	if(ch.rs_fr)
		ChainPieceFree(ch.rs_fr)
		ch.rs_fr = null
	ChainRParticles(2 * k, 0)
	ch.rh = list()
	ch.rs_on = 0
	ch.rs_sig = null
	ch.rs_try = k + 2
	energyfx_chain_static_out++

var/list/efxc_col255

var/list/efxc_col0

proc/EFXCCol(al)
	if(al == 255)
		if(!efxc_col255) efxc_col255 = EFX92FoldA(EFX92_IDENTITY, 255)
		return efxc_col255
	if(al == 0)
		if(!efxc_col0) efxc_col0 = EFX92FoldA(EFX92_IDENTITY, 0)
		return efxc_col0
	return EFX92FoldA(EFX92_IDENTITY, al)

/datum/efx_chain/var/list/el_pool

/datum/efx_chain/var/mloc_k = -1

/datum/efx_chain/var/list/mloc

/datum/beamfx/proc/ChainElPiece(key, kind, list/fsp)
	if(!ch.el_pool) ch.el_pool = list(list(), list())
	var/list/pool = ch.el_pool[kind + 1]
	var/datum/efx_chpiece/PC
	while(pool.len)
		PC = pool[pool.len]
		pool.len--
		if(PC.O) break
		PC = null
	if(!PC) return ChainPieceNew(key, fsp, null)
	PC.key = key
	ChainFam(PC.O, fsp[BFX_FAM], fsp[BFX_ST], kind)
	PC.O.fx_bx = ch.rx + PC.O.fx_w / 2
	PC.O.fx_by = ch.ry + PC.O.fx_h / 2
	PC.spec = null
	PC.idle = 0
	return PC

/datum/beamfx/proc/ChainElPoolPut(datum/efx_chpiece/PC)
	if(!PC.O || PC.car || PC.jit || PC.boost || PC.bkey || PC.lcq)
		ChainPieceFree(PC)
		return
	ChainPieceStop(PC)
	PC.shown = 0
	PC.looping = 0
	if(!ch.el_pool) ch.el_pool = list(list(), list())
	var/list/pool = ch.el_pool[PC.light + 1]
	pool += PC

/datum/beamfx/proc/ChainElPoolFree()
	if(!ch || !ch.el_pool) return
	for(var/list/pool in ch.el_pool)
		for(var/datum/efx_chpiece/PC in pool)
			ChainPieceFree(PC)
	ch.el_pool = null

/datum/beamfx/proc/ChainElFixed(list/cp, f1, dyn = 0)
	var/wide = (abs(rl_k - 1) > 0.000001) ? 1 : 0
	var/list/base
	var/list/arts = list()
	var/lead = 0
	var/n = 0
	for(var/j = 0 to 400)
		var/f = f1 + 2 * j
		var/pair = ChainElArt(cp, f)
		if(!islist(pair))
			if(pair < 0 || arts.len) break
			lead++
			if(j > 4) break
			continue
		if(!base)
			base = ChainElRecsAt(cp, f, dyn ? null : ChainPhase(f))
			if(wide && base.len)
				var/datum/efx_wctx/X = dyn ? ChainWidenXDyn() : ChainWidenX(f)
				var/list/wb = list()
				for(var/list/rw0 in base)
					var/list/rw1 = RLWidenRec(rw0, X)
					if(rw1 && ChainElTag(rw1[RL92_TAG])) wb += list(rw1)
				base = wb
			if(!base.len) break
		arts += list(pair)
		n = j + 1
	var/list/made = list()
	if(arts.len && base)
		for(var/list/r in base)
			var/kind = r[RL92_KIND]
			var/key = r[RL92_KEY]
			var/zl = kind ? 0 : r[RL92_LY] + cp[3] * 0.000001 + RLZo()
			var/a = r[RL92_ANG]
			var/ca = cos(a)
			var/sa = sin(a)
			var/sx = r[RL92_SX]
			var/sy = r[RL92_SY]
			var/X0 = r[RL92_X]
			var/Y0 = r[RL92_Y]
			var/al = clamp(r[RL92_AL] * 255, 0, 255)
			var/list/steps = list()
			if(lead) steps += list(list(4, lead * 0.5, null, null, 0, null, 0))
			var/list/fsp
			for(var/list/pair2 in arts)
				var/asi = pair2[kind + 1]
				if(isnull(asi) || asi < 0)
					steps += list(list(4, 0.5, null, null, 0, null, 0))
					continue
				var/list/stt = rl.S[asi + 1]
				var/fam = rl.fams[stt[1] + 1]
				var/cx = X0 + ca * sx * stt[3] - sa * sy * stt[4]
				var/cy = Y0 + sa * sx * stt[3] + ca * sy * stt[4]
				if(!ChainOnMap(cx, cy))
					steps += list(list(4, 0.5, null, null, 0, null, 0))
					continue
				var/list/fw = BEAMFX_FAM[fam]
				steps += list(list(7, 0.5, fam, stt[2], kind, matrix(ca * sx, -sa * sy, cx - (ch.rx + fw[2] / 2), sa * sx, ca * sy, cy - (ch.ry + fw[3] / 2)), al))
				if(!fsp) fsp = list(fam, stt[2], kind, cx, cy, a, sx, sy, 0, r[RL92_AL], r[RL92_LY], r[RL92_OR], r[RL92_TAG], 1, null, zl, 0)
			if(!fsp) continue
			steps += list(list(4, 0.5, null, null, 0, null, 0))
			var/list/dict = dyn ? ch.dels : ch.els
			var/datum/efx_chpiece/PE = dict[key]
			if(PE && (PE.car || !PE.O))
				ChainPieceFree(PE)
				dict -= key
				PE = null
			if(!PE)
				PE = ChainElPiece(key, kind, fsp)
				if(!PE) continue
				dict[key] = PE
			if(dyn) made += key
			ChainPieceStop(PE)
			if(PE.O.layer != zl) ChainZ(PE.O, zl)
			ChainSeq(PE.O, steps, 1)
			PE.looping = 1
			PE.shown = 1
			PE.idle = 0
			PE.spec = null
	if(dyn) ch.dend["[cp[1]][cp[3]]"] = list(k + n + 1, made)
	else ch.el_end["[cp[1]][cp[3]]"] = k + n + 1

/datum/efx_chain/var/list/dels = list()

/datum/efx_chain/var/list/dend = list()

/datum/efx_chain/var/dseen = 0

/datum/beamfx/proc/ChainWidenXDyn()
	var/datum/efx_wctx/X = new
	var/list/P = rl.P
	var/list/A = rl.A
	X.cone = (P["muzzle"] == "cone")
	X.ball_palm = ((isnull(P["muzzle"]) || P["muzzle"] == "ball") && A["bloom"]) ? 1 : 0
	X.firing = 1
	X.kp_all = EFX92KbOf(rl_k, P["rp"], P["bloom_R"])
	if(X.ball_palm && !A["star"])
		X.pj = 1
		X.pj_kb = EFX92KbOf(rl_k, P["rp"], P["bloom_R"])
	return X

/datum/beamfx/proc/ChainDynLife(tp, list/e)
	if(tp == "lr")
		var/list/fr = e[4]
		return fr.len
	return e[4]

/datum/beamfx/proc/ChainDynHoldHit(f0, f1)
	for(var/list/h in Holds())
		if(h[1] < f1 && h[1] + h[2] > f0) return 1
	return 0

/datum/beamfx/proc/ChainDynBack()
	for(var/id in ch.dend)
		var/list/d = ch.dend[id]
		for(var/key in d[2])
			var/datum/efx_chpiece/PE = ch.dels[key]
			if(!PE) continue
			ch.dels -= key
			var/datum/efx_chpiece/OLD = ch.els[key]
			if(OLD && OLD != PE) ChainPieceFree(OLD)
			ch.els[key] = PE
	ch.dend = list()
	ch.dels = list()

/datum/beamfx/proc/ChainDynEls()
	var/f1 = 2 * k
	for(var/id in ch.dend.Copy())
		var/list/d = ch.dend[id]
		if(d[1] > k) continue
		for(var/key in d[2])
			var/datum/efx_chpiece/PE = ch.dels[key]
			if(PE)
				ch.dels -= key
				ChainElPoolPut(PE)
		ch.dend -= id
	var/ok = (isnull(release_t) && !clash_mode && !rl_pierce && !ch.static_on) ? 1 : 0
	if(ok && ch.dend.len)
		var/fmax = f1
		for(var/id2 in ch.dend)
			var/list/d2 = ch.dend[id2]
			fmax = max(fmax, 2 * d2[1] + 2)
		if(ChainDynHoldHit(f1, fmax)) ok = 0
	if(!ok)
		if(ch.dend.len) ChainDynBack()
		ch.dseen = max(ch.dseen, rl_uid)
		return
	var/list/groups = list(list("lr", rl_lrays, 9), list("rb", rl_rbolts, 11))
	for(var/list/g in groups)
		var/tp = g[1]
		var/list/L = g[2]
		var/ui = g[3]
		var/plain = 0
		for(var/list/e in L)
			if(e[ui] <= ch.dseen && !ch.dend["[tp][e[ui]]"])
				if(ChainDynLive(tp, e)) plain = 1
		if(plain) continue
		for(var/list/e2 in L)
			if(e2[ui] <= ch.dseen) continue
			var/life = ChainDynLife(tp, e2)
			if(ChainDynHoldHit(f1, f1 + 2 * (life + 3))) continue
			ChainElFixed(list(tp, e2.Copy(), e2[ui]), f1, 1)
	ch.dseen = max(ch.dseen, rl_uid)

/datum/beamfx/proc/ChainDynLive(tp, list/e)
	var/t = FT(2 * k)
	if(tp == "lr")
		var/list/fr = e[4]
		return (RLAge(t, e[1]) < fr.len) ? 1 : 0
	return (RLAge(t, e[1]) < e[4]) ? 1 : 0

/datum/beamfx/proc/ChainDynMerge(list/all, list/kept, tp, ui, list/was)
	var/list/out = list()
	for(var/list/e in all)
		if(was["[tp][e[ui]]"] || (e in kept)) out += list(e)
	return out

/datum/beamfx/proc/ChainDynFree()
	if(!ch) return
	for(var/key in ch.dels)
		ChainPieceFree(ch.dels[key])
	ch.dels = list()
	ch.dend = list()

/datum/efx_chain/var/list/st_odd

/datum/efx_chain/var/list/st_odd_for

/datum/beamfx/proc/ChainOddCtx(fo)
	if(ch.st_odd_for != ch.st_wc)
		ch.st_odd = new /list(12)
		ch.st_odd_for = ch.st_wc
	var/i = BeamFXMod((fo - 1 - ch.static_f0) / 2, 12) + 1
	var/list/c = ch.st_odd[i]
	if(c) return c
	var/t = FT(fo)
	var/Hrv = Hr(t, fo, 0)
	if(isnull(Hrv)) return null
	var/dead = !isnull(dead_f) && fo >= dead_f
	var/st = dead ? dead_struggle : Struggling(fo, 0)
	var/list/hg = RLHeadGeom(t, fo, Hrv, rl_pierce ? 0 : st, RLDraw(fo))
	var/list/sn = RLSnap(hg[3], t, fo)
	c = list(sn[1], hg[1], (isnull(release_f) || fo < release_f) ? 1 : 0, Back(t, fo))
	ch.st_odd[i] = c
	return c

/datum/beamfx/proc/ChainShockOdd(list/cp, fo)
	var/list/c = ChainOddCtx(fo)
	if(!c) return
	var/list/keep = rl_shocks
	rl_shocks = list(cp[2])
	var/d0 = rl_draw
	rl_draw = 0
	RLShockSprites(list(), FT(fo), fo, c[1], c[2], c[3], c[4])
	rl_draw = d0
	rl_shocks = keep

/datum/beamfx/proc/ChainZTwo(obj/energyfx/O, z1, z2)
	animate(O, layer = z1, time = 0.25, easing = JUMP_EASING, flags = ANIMATION_PARALLEL)
	animate(O, layer = z2, time = 0.25, easing = JUMP_EASING, flags = ANIMATION_CONTINUE)
	energyfx_chain_issue += 2
