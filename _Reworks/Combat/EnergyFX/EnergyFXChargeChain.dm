/datum/efx_cgx
	var/L
	var/t
	var/cx
	var/cy
	var/R
	var/Rr
	var/la
	var/list/balls

/datum/efx_chain/var/cg_on = 0
/datum/efx_chain/var/cg_off = 0
/datum/efx_chain/var/cg_Lc
/datum/efx_chain/var/list/cg_ps
/datum/efx_chain/var/list/cg_pc = list()
/datum/efx_chain/var/list/cg_end = list()
/datum/efx_chain/var/list/cg_pk = list()
/datum/efx_chain/var/cg_due = -1
/datum/efx_chain/var/cg_sg = 0
/datum/efx_chain/var/cg_sc = 0
/datum/efx_chain/var/cg_zg = 0
/datum/efx_chain/var/cg_zc = 0
/datum/efx_chain/var/list/cg_pp
/datum/efx_chain/var/cg_btw = 0
/datum/efx_chain/var/cg_wend = 0
/datum/efx_chain/var/cg_cad = 4
/datum/efx_chain/var/cg_lstep = -1
/datum/efx_chain/var/list/cg_xl
/datum/efx_chain/var/list/cg_xf
/datum/efx_chain/var/list/cg_bp

/datum/beamfx/proc/ChainCGCan()
	if(ch.cg_off || isnull(rl_gf0) || !rl_cm || !isnull(rl_cm.t_rel)) return 0
	if(rl_g) return (isnull(rl_g.t_rel) && !rl_gclock) ? 1 : 0
	if(!rl_ch || !rl_csrc || !rl_csrc.loc) return 0
	if(rl_cmode == "body") return rl_cbody ? 1 : 0
	return (rl_cmode == "over" && rl_cov) ? 1 : 0

/datum/beamfx/proc/ChainCGEnter()
	ChainRFreeAll()
	ch.cg_on = 1
	ch.cg_Lc = null
	ch.cg_ps = null
	ch.cg_pc = list()
	ch.cg_end = list()
	ch.cg_pk = list()
	ch.cg_due = -1
	ch.cg_sg = 0
	ch.cg_sc = 0
	ch.cg_zg = 0
	ch.cg_zc = 0
	ch.cg_pp = null
	ch.cg_btw = 0
	ch.cg_wend = 0
	ch.cg_cad = 4
	ch.cg_lstep = -1
	if(rl_g)
		ch.cg_pp = ChainCGPeriods()
		for(var/list/cf in RLGBoltCfgs())
			if(cf["mode"] == "twin") ch.cg_btw = 1
	energyfx_chain_static_in++

/datum/beamfx/proc/ChainCGFreeAll()
	for(var/key in ch.cg_pc)
		ChainPieceFree(ch.cg_pc[key])
	ch.cg_pc = list()
	ch.cg_end = list()
	ch.cg_pk = list()
	ch.cg_on = 0

/datum/beamfx/proc/ChainCGLeave(f1)
	ChainCGCommit(f1)
	ChainCGFreeAll()
	ch.cg_off = 1
	energyfx_chain_static_out++

proc/EFXCGGcd(a, b)
	while(b)
		var/r = a % b
		a = b
		b = r
	return a

proc/EFXCGLcm(a, b)
	return a / EFXCGGcd(a, b) * b

proc/EFXCGEq(list/a, list/b)
	if(!a || !b || a.len != b.len) return 0
	for(var/i = 1 to a.len)
		if(a[i] != b[i]) return 0
	return 1

/datum/beamfx/proc/ChainCGPeriods()
	var/list/CH = rl_g.CH
	var/list/G = rl_g.G
	var/list/pp = list()
	var/p = 1
	if(G["star"])
		for(var/list/e in CH["star"])
			var/list/sa = e["art"]
			var/list/fr = sa["frames"]
			p = EFXCGLcm(p, fr.len)
	else
		p = 4
		for(var/list/e2 in CH["balls"])
			var/list/fr2 = e2["frames"]
			p = EFXCGLcm(p, 2 * fr2.len)
	pp["bs"] = 2 * p
	if(G["splash"])
		p = 1
		for(var/list/e3 in CH["splash"])
			var/list/fr3 = e3["frames"]
			p = EFXCGLcm(p, fr3.len)
		pp["sp"] = 2 * p
	if(G["bubble"])
		p = 1
		for(var/list/e4 in CH["bubble"])
			var/list/fr4 = e4["frames"]
			p = EFXCGLcm(p, fr4.len)
		pp["bu"] = 2 * p
	if(G["ring"]) pp["rg"] = 4
	return pp

/datum/beamfx/proc/ChainCGLa(L)
	var/list/SP = EFX92CSpec()["SPEC"]
	var/list/lt = SP["light"]
	return lt[1] + (lt[2] - lt[1]) * min(1, max(0, L))

/datum/beamfx/proc/ChainCGX(fi, f1)
	if(rl_g)
		var/L = (fi <= f1 + 1) ? RLGL(fi) : (rl_g.wide ? rl_L : min(1, rl_L))
		for(var/datum/efx_cgx/X in ch.cg_xl)
			if(X.L == L) return X
		var/datum/efx_cgx/N = new
		N.L = L
		N.t = RLGT(fi)
		rl_g.L_now = L
		rl_g.t_now = N.t
		var/list/cc = RLGCenter()
		N.cx = cc[1]
		N.cy = cc[2]
		N.R = RLGRadius(L)
		N.Rr = N.R
		N.la = ChainCGLa(L)
		if(rl_g.G["twin"] || ch.cg_btw) N.balls = RLGTwin(L, N.t)
		ch.cg_xl += N
		return N
	var/fd = (rl_cmode == "body") ? fi - BeamFXMod(fi, 2) : fi
	var/datum/efx_cgx/Y = ch.cg_xf["[fd]"]
	if(Y) return Y
	var/t = RLGT(fd)
	if(rl_cmode != "body" || !ch.cg_bp)
		RLCHPos(t)
		ch.cg_bp = list(rl_cm.cx, rl_cm.cy, rl_cm.Rr)
	var/list/bp = ch.cg_bp
	var/L2 = RLCHL(t)
	var/la = ChainCGLa(L2)
	for(var/datum/efx_cgx/Z in ch.cg_xl)
		if(Z.cx == bp[1] && Z.cy == bp[2] && Z.Rr == bp[3] && Z.la == la)
			ch.cg_xf["[fd]"] = Z
			return Z
	Y = new
	Y.t = t
	Y.cx = bp[1]
	Y.cy = bp[2]
	Y.Rr = bp[3]
	Y.L = L2
	Y.la = la
	ch.cg_xl += Y
	ch.cg_xf["[fd]"] = Y
	return Y

/datum/beamfx/proc/ChainCGSig()
	var/list/s = list()
	if(rl_g)
		if(rl_crt && rl_csilm && rl_g.G["splash"])
			var/list/ic = BeamFXImageCenter(rl_csilm)
			s += ic[1]
			s += ic[2]
		return s
	if(rl_cmode == "body")
		s += rl_cbkey
		var/list/ic2 = BeamFXImageCenter(rl_csrc)
		s += ic2[1]
		s += ic2[2]
	else
		var/atom/movable/P = rl_csrc
		s += list(P.x, P.y, P.z, P.step_x, P.step_y, P.pixel_x, P.pixel_y, P.pixel_w, P.pixel_z)
	if(rl_cramp > 0 || rl_cT > 0) s += list(rl_clev0, rl_clt, rl_cramp, rl_cT)
	else s += ChainCGLa(rl_clev)
	return s

/datum/beamfx/proc/ChainCGZBase()
	var/zc = rl_cm.uid
	for(var/list/c in rl_cm.items)
		if(!c["done"]) zc = min(zc, c["uid"])
	ch.cg_zc = zc
	if(rl_g)
		var/zg = rl_g.uid
		for(var/list/r in rl_g.rays)
			zg = min(zg, r[7])
		for(var/list/b in rl_g.bolts)
			zg = min(zg, b[14])
		ch.cg_zg = zg

/datum/beamfx/proc/ChainCGTick(f1)
	if(!ch.routed)
		ChainStraightFree()
		if(ch.glint_on)
			ChainGlintSet(0)
			ch.glint_on = 0
		ch.routed = 1
		rl_routed = 1
	if(!ch.root) ChainRoot()
	if(!ch.root) return
	if(!ch.cg_on) ChainCGEnter()
	ch.cg_xl = list()
	ch.cg_xf = list()
	ch.cg_bp = null
	var/datum/efx_cgx/X1 = ChainCGX(f1, f1)
	var/datum/efx_cgx/X2 = ChainCGX(f1 + 1, f1)
	var/list/sig = ChainCGSig()
	var/full = 0
	if(rl_g)
		if(!ch.cg_ps || X1.L != ch.cg_Lc || X2.L != ch.cg_Lc) full = 1
		else if(!EFXCGEq(sig, ch.cg_ps)) full = 1
		ch.cg_Lc = rl_g.wide ? rl_L : min(1, rl_L)
		if(rl_g.uid - ch.cg_zg > 20000) full = 1
	else if(!ch.cg_ps || !EFXCGEq(sig, ch.cg_ps)) full = 1
	if(rl_cm.uid - ch.cg_zc > 20000) full = 1
	ch.cg_ps = sig
	if(full)
		ChainCGZBase()
		energyfx_chain_static_ticks++
		if(ch.cg_lstep >= 0) ch.cg_cad = clamp(k - ch.cg_lstep, 2, 12)
		ch.cg_lstep = k
		ch.cg_wend = k + ch.cg_cad
		ChainCGElements(f1, 1, ch.cg_wend)
		if(rl_g) ChainCGPeriodic(f1, (X1 == X2) ? 1 : 0)
	else
		if(k >= ch.cg_wend)
			ch.cg_wend = k + ((k - ch.cg_lstep >= 3 * ch.cg_cad) ? 200 : ch.cg_cad)
			ChainCGElements(f1, 1, ch.cg_wend)
		else
			ChainCGElements(f1, 0, ch.cg_wend)
		if(rl_g && ch.cg_due >= 0 && k >= ch.cg_due) ChainCGPeriodic(f1, 1)
	ChainCGPrune(f1)
	if(rl_g)
		ch.cg_sg = rl_g.uid
		rl_g.L_now = X2.L
		rl_g.t_now = RLGT(f1 + 1)
	else
		RLCHPos(RLGT(f1 + 1))
	ch.cg_sc = rl_cm.uid
	ch.cg_xl = null
	ch.cg_xf = null
	ch.cg_bp = null
	ChainRCarsTick()
	ChainImpact(f1, 0)

/datum/beamfx/proc/ChainCGSpec(list/r, zl)
	var/si = r[RL92_ST]
	if(isnull(si) || si < 0) return null
	var/list/stt = rl.S[si + 1]
	var/file = stt[1] + 1
	var/a = r[RL92_ANG]
	var/ca = cos(a)
	var/sa = sin(a)
	var/sx = r[RL92_SX]
	var/sy = r[RL92_SY]
	var/fcx = r[RL92_X] + ca * sx * stt[3] - sa * sy * stt[4]
	var/fcy = r[RL92_Y] + sa * sx * stt[3] + ca * sy * stt[4]
	return list(rl.fams[file], stt[2], r[RL92_KIND], fcx, fcy, a, sx, sy, 0, r[RL92_AL], r[RL92_LY], r[RL92_OR], r[RL92_TAG], 1, null, zl, 0)

/datum/beamfx/proc/ChainCGAdd(list/F, list/out, idx, nf, rank, list/ex)
	for(var/list/r in out)
		var/zl = r[RL92_KIND] ? 0 : (ex ? r[RL92_LY] : r[RL92_LY] + rank * 0.000001 + RLZo())
		var/list/sp = ChainCGSpec(r, zl)
		if(!sp) continue
		var/key = r[RL92_KEY]
		var/list/e = F[key]
		if(!e)
			e = list(new /list(nf), ex)
			F[key] = e
		var/list/fr = e[1]
		fr[idx] = sp

proc/EFXCGSame(list/a, list/b)
	if(!a || !b) return (!a && !b) ? 1 : 0
	if(a[1] != b[1] || a[2] != b[2] || a[4] != b[4] || a[5] != b[5] || a[6] != b[6] || a[7] != b[7] || a[8] != b[8] || a[10] != b[10]) return 0
	return 1

proc/EFXCGXmEq(list/a, list/b)
	if(!a || !b) return (!a && !b) ? 1 : 0
	if(a.len != b.len) return 0
	for(var/i = 1 to a.len)
		var/list/x = a[i]
		var/list/y = b[i]
		if(x.len != y.len) return 0
		for(var/j = 1 to x.len)
			if(x[j] != y[j]) return 0
	return 1

/datum/beamfx/proc/ChainCGSteps(datum/efx_chpiece/PC, list/fr, hide)
	var/list/steps = list()
	var/list/ps
	var/list/prev
	var/started = 0
	for(var/ii = 1 to fr.len)
		var/list/sp = fr[ii]
		if(started && EFXCGSame(prev, sp))
			ps[2] += 0.25
			continue
		started = 1
		prev = sp
		if(!sp) ps = list(4, 0.25, null, null, 0, null, 0)
		else ps = list(7, 0.25, sp[BFX_FAM], sp[BFX_ST], PC.light, ChainXOf(PC, sp), ChainAlphaOf(sp))
		steps[++steps.len] = ps
	if(hide && prev) steps[++steps.len] = list(4, 0.25, null, null, 0, null, 0)
	return steps

/datum/beamfx/proc/ChainCGPut(list/F, f1, lp, periodic, dies = 0)
	for(var/key in F)
		var/list/e = F[key]
		var/list/fr = e[1]
		var/list/ex = e[2]
		var/list/sp0
		var/last = 0
		for(var/ii = 1 to fr.len)
			if(fr[ii])
				if(!sp0) sp0 = fr[ii]
				last = ii
		var/datum/efx_chpiece/PC = ch.cg_pc[key]
		if(!sp0)
			if(PC)
				ChainPieceFree(PC)
				ch.cg_pc -= key
				ch.cg_end -= key
				ch.cg_pk -= key
			continue
		if(!PC)
			PC = ex ? ChainPieceNew(key, sp0, list(), ex) : ChainRNew(key, sp0, null, null)
			if(!PC) continue
			ch.cg_pc[key] = PC
		else
			var/zl = sp0[BFX_ZL]
			if(PC.O.layer != zl) ChainZ(PC.O, zl)
			if(PC.car)
				if(PC.car.layer != zl) ChainZ(PC.car, zl)
				var/mv = abs(sp0[BFX_X] - (PC.cbx + PC.B / 2)) > world.icon_size * 3 / 2 || abs(sp0[BFX_Y] - (PC.cby + PC.B / 2)) > world.icon_size * 3 / 2
				if(mv) ChainCarPlace(PC, sp0)
				if(mv || !EFXCGXmEq(PC.xm, ex))
					PC.xm = ex
					ChainCarMasks(PC, list(), sp0)
		ChainSeq(PC.O, ChainCGSteps(PC, fr, (lp != -1 && !periodic && dies) ? 1 : 0), lp)
		PC.looping = 1
		PC.shown = 1
		PC.idle = 0
		PC.spec = fr[last]
		if(periodic)
			ch.cg_pk[key] = 1
			ch.cg_end -= key
		else
			ch.cg_end[key] = f1 + last - 1

/datum/beamfx/proc/ChainCGPrune(f1)
	for(var/key in ch.cg_end.Copy())
		var/e = ch.cg_end[key]
		if(e + 1 < f1)
			var/datum/efx_chpiece/PC = ch.cg_pc[key]
			if(PC) ChainPieceFree(PC)
			ch.cg_pc -= key
			ch.cg_end -= key
	var/t = RLGT(f1)
	if(rl_g)
		var/list/Ry = rl_g.G["rays"]
		var/list/plan = Ry ? Ry["plan"] : null
		var/np = plan ? plan.len : 0
		var/list/kr = list()
		for(var/list/r in rl_g.rays)
			if(RLAge(t, r[1]) < np) kr[++kr.len] = r
		rl_g.rays = kr
		var/list/kb = list()
		for(var/list/b in rl_g.bolts)
			if(RLAge(t, b[1]) < b[4]) kb[++kb.len] = b
		rl_g.bolts = kb
		if(rl_g.flecks)
			var/list/kf = list()
			for(var/list/f in rl_g.flecks)
				if(t - f[1] < f[5]) kf[++kf.len] = f
			rl_g.flecks = kf
	var/list/kc = list()
	for(var/list/c in rl_cm.items)
		var/ge = c["g_fend"]
		if(c["done"] || (!isnull(ge) && ge + 1 < f1)) continue
		kc[++kc.len] = c
	rl_cm.items = kc

/datum/beamfx/proc/ChainCGElements(f1, full, kend)
	if(rl_g)
		var/list/Ry = rl_g.G["rays"]
		var/list/RA = rl_g.CH["rays"]
		if(Ry && RA && !rl_g.G["star"])
			var/list/plan = Ry["plan"]
			for(var/list/r in rl_g.rays)
				if(full || r[7] > ch.cg_sg) ChainCGRay(r, f1, kend, plan.len, RA)
		if(rl_g.bolts.len)
			var/list/cfgs = RLGBoltCfgs()
			var/list/A = RLGBoltArt()
			for(var/list/b in rl_g.bolts)
				if(full || b[14] > ch.cg_sg) ChainCGBolt(b, f1, kend, cfgs, A)
		if(rl_g.flecks)
			for(var/list/f in rl_g.flecks)
				if(full || f[8] > ch.cg_sg) ChainCGFleck(f, f1, kend)
	for(var/list/c in rl_cm.items)
		if(c["done"]) continue
		if(full || c["uid"] > ch.cg_sc) ChainCGComet(c, f1, kend)

/datum/beamfx/proc/ChainCGDrop(key)
	var/datum/efx_chpiece/PC = ch.cg_pc[key]
	if(PC) ChainPieceFree(PC)
	ch.cg_pc -= key
	ch.cg_end -= key
	ch.cg_pk -= key

/datum/beamfx/proc/ChainCGPutOne(key, list/sp0, list/steps, endf)
	var/datum/efx_chpiece/PC = ch.cg_pc[key]
	if(!PC)
		PC = ChainRNew(key, sp0, null, null)
		if(!PC) return
		ch.cg_pc[key] = PC
	else if(PC.O.layer != sp0[BFX_ZL]) ChainZ(PC.O, sp0[BFX_ZL])
	ChainSeq(PC.O, steps, 1)
	PC.looping = 1
	PC.shown = 1
	PC.idle = 0
	PC.spec = sp0
	ch.cg_end[key] = endf

/datum/beamfx/proc/ChainCGRay(list/r, f1, kend, np, list/RA)
	var/list/V = RA[r[2] + 1]
	var/list/vf = V["frames"]
	var/a = r[3]
	var/sx = r[4]
	var/sy = r[5] * r[4]
	var/ca = cos(a)
	var/sa = sin(a)
	var/cpp = cos(0)
	var/spp = sin(0)
	var/ma = ca * sx * cpp - sa * sy * spp
	var/mb = -ca * sx * spp - sa * sy * cpp
	var/md = sa * sx * cpp + ca * sy * spp
	var/me = -sa * sx * spp + ca * sy * cpp
	var/zl = 14.4 + (r[7] - ch.cg_zg) * 0.000001 + RLZo()
	var/list/stp = list()
	var/list/stl = list()
	var/list/sp0p
	var/list/sp0l
	var/list/lsp
	var/list/lsl
	var/lfj = -2
	var/datum/efx_cgx/dX
	var/x = 0
	var/y = 0
	var/endf = f1 - 1
	var/dies = 0
	var/nfw = 2 * (kend - k)
	for(var/idx = 1 to nfw)
		var/fi = f1 + idx - 1
		var/fj = RLAge(RLGT(fi), r[1])
		if(fj >= np)
			dies = 1
			break
		var/datum/efx_cgx/X = ChainCGX(fi, f1)
		if(X != dX)
			dX = X
			var/d = X.R * r[6] + V["ox"] * r[4]
			x = X.cx + cos(r[3]) * d
			y = X.cy + sin(r[3]) * d
			lfj = -2
		if(fj == lfj && lsp)
			lsp[2] += 0.25
			lsl[2] += 0.25
			if(fj >= 0) endf = fi
			continue
		lfj = fj
		if(fj < 0)
			lsp = list(4, 0.25, null, null, 0, null, 0)
			lsl = list(4, 0.25, null, null, 0, null, 0)
			stp[++stp.len] = lsp
			stl[++stl.len] = lsl
			continue
		var/list/pair = vf[fj + 1]
		for(var/h = 1 to 2)
			var/si = pair[h]
			if(isnull(si) || si < 0)
				var/list/hs = (h == 1) ? lsp : lsl
				if(hs && hs[1] == 4 && hs != ((h == 1) ? lsl : lsp))
					hs[2] += 0.25
				else
					hs = list(4, 0.25, null, null, 0, null, 0)
					if(h == 1)
						lsp = hs
						stp[++stp.len] = hs
					else
						lsl = hs
						stl[++stl.len] = hs
				continue
			endf = fi
			var/list/stt = rl.S[si + 1]
			var/fam = rl.fams[stt[1] + 1]
			var/list/ff = BEAMFX_FAM[fam]
			var/fcx = x + ca * sx * stt[3] - sa * sy * stt[4]
			var/fcy = y + sa * sx * stt[3] + ca * sy * stt[4]
			var/list/st = list(7, 0.25, fam, stt[2], h - 1, matrix(ma, mb, fcx - (ch.rx + ff[2] / 2), md, me, fcy - (ch.ry + ff[3] / 2)), 255)
			if(h == 1)
				lsp = st
				stp[++stp.len] = st
				if(!sp0p) sp0p = list(fam, stt[2], 0, fcx, fcy, a, sx, sy, 0, 1, 14.4, 0, "gray_", 1, null, zl, 0)
			else
				lsl = st
				stl[++stl.len] = st
				if(!sp0l) sp0l = list(fam, stt[2], 1, fcx, fcy, a, sx, sy, 0, 1, 0, 0, "gray_", 1, null, 0, 0)
	if(dies)
		stp[++stp.len] = list(4, 0.25, null, null, 0, null, 0)
		stl[++stl.len] = list(4, 0.25, null, null, 0, null, 0)
	if(sp0p) ChainCGPutOne("gy[r[7]]p", sp0p, stp, endf)
	else ChainCGDrop("gy[r[7]]p")
	if(sp0l) ChainCGPutOne("gy[r[7]]l", sp0l, stl, endf)
	else ChainCGDrop("gy[r[7]]l")

/datum/beamfx/proc/ChainCGBolt(list/b, f1, kend, list/cfgs, list/A)
	var/list/Bt = cfgs[b[12]]
	var/list/AK = A[b[2]]
	var/list/V = AK[b[3] + 1]
	var/list/vf = V["frames"]
	var/a = b[8]
	var/sx = b[5]
	var/sy = b[13] * b[5]
	var/ca = cos(a)
	var/sa = sin(a)
	var/cpp = cos(0)
	var/spp = sin(0)
	var/ma = ca * sx * cpp - sa * sy * spp
	var/mb = -ca * sx * spp - sa * sy * cpp
	var/md = sa * sx * cpp + ca * sy * spp
	var/me = -sa * sx * spp + ca * sy * cpp
	var/zl = 15.6 + (b[14] - ch.cg_zg) * 0.000001 + RLZo()
	var/tg = Bt["front"] ? "cbolt_f" : "cbolt"
	var/twin = (ch.cg_btw && b[9] >= 0 && Bt["mode"] == "twin") ? 1 : 0
	var/x = b[6]
	var/y = b[7]
	var/list/stp = list()
	var/list/stl = list()
	var/list/sp0p
	var/list/sp0l
	var/list/lsp
	var/list/lsl
	var/lfb = -2
	var/datum/efx_cgx/dX
	var/endf = f1 - 1
	var/dies = 0
	var/nfw = 2 * (kend - k)
	for(var/idx = 1 to nfw)
		var/fi = f1 + idx - 1
		var/fb = RLAge(RLGT(fi), b[1])
		if(fb >= b[4])
			dies = 1
			break
		if(twin)
			var/datum/efx_cgx/X = ChainCGX(fi, f1)
			if(X != dX)
				dX = X
				var/list/balls = X.balls
				if(balls)
					var/list/bc = balls[min(b[9], balls.len - 1) + 1]
					x = bc[1] + b[10]
					y = bc[2] + b[11]
				lfb = -2
		if(fb == lfb && lsp)
			lsp[2] += 0.25
			lsl[2] += 0.25
			if(fb >= 0) endf = fi
			continue
		lfb = fb
		if(fb < 0)
			lsp = list(4, 0.25, null, null, 0, null, 0)
			lsl = list(4, 0.25, null, null, 0, null, 0)
			stp[++stp.len] = lsp
			stl[++stl.len] = lsl
			continue
		var/list/pair = vf[fb + 1]
		for(var/h = 1 to 2)
			var/si = pair[h]
			if(isnull(si) || si < 0)
				var/list/hz = list(4, 0.25, null, null, 0, null, 0)
				if(h == 1)
					lsp = hz
					stp[++stp.len] = hz
				else
					lsl = hz
					stl[++stl.len] = hz
				continue
			endf = fi
			var/list/stt = rl.S[si + 1]
			var/fam = rl.fams[stt[1] + 1]
			var/list/ff = BEAMFX_FAM[fam]
			var/fcx = x + ca * sx * stt[3] - sa * sy * stt[4]
			var/fcy = y + sa * sx * stt[3] + ca * sy * stt[4]
			var/list/st = list(7, 0.25, fam, stt[2], h - 1, matrix(ma, mb, fcx - (ch.rx + ff[2] / 2), md, me, fcy - (ch.ry + ff[3] / 2)), 255)
			if(h == 1)
				lsp = st
				stp[++stp.len] = st
				if(!sp0p) sp0p = list(fam, stt[2], 0, fcx, fcy, a, sx, sy, 0, 1, 15.6, 0, tg, 1, null, zl, 0)
			else
				lsl = st
				stl[++stl.len] = st
				if(!sp0l) sp0l = list(fam, stt[2], 1, fcx, fcy, a, sx, sy, 0, 1, 0, 0, tg, 1, null, 0, 0)
	if(dies)
		stp[++stp.len] = list(4, 0.25, null, null, 0, null, 0)
		stl[++stl.len] = list(4, 0.25, null, null, 0, null, 0)
	if(sp0p) ChainCGPutOne("gk[b[14]]p", sp0p, stp, endf)
	else ChainCGDrop("gk[b[14]]p")
	if(sp0l) ChainCGPutOne("gk[b[14]]l", sp0l, stl, endf)
	else ChainCGDrop("gk[b[14]]l")

/datum/beamfx/proc/ChainCGFleck(list/f, f1, kend)
	var/nw = 2 * (kend - k)
	var/nf = 0
	var/dies = 0
	for(var/fi = f1 to f1 + nw - 1)
		if(RLGT(fi) - f[1] >= f[5])
			dies = 1
			break
		nf++
	if(!nf)
		ChainCGDrop("gf[f[8]]")
		return
	var/list/F = list()
	var/list/GA = rl.A["sparks"]
	for(var/idx = 1 to nf)
		var/fi2 = f1 + idx - 1
		var/age = RLGT(fi2) - f[1]
		if(age < 0) continue
		var/datum/efx_cgx/X = ChainCGX(fi2, f1)
		var/q = age / f[5]
		var/rr = f[3] + f[4] * age
		var/kk = f[7] * (0.7 + 0.3 * sin(180 * q))
		var/list/out = list()
		RLRec(out, GA[f[6] + 1], X.cx + cos(f[2]) * rr, X.cy + sin(f[2]) * rr, 0, kk, kk, sin(180 * q) ** 1.5, 0, 0, 1, null, "fleck", "gf[f[8]]")
		ChainCGAdd(F, out, idx, nf, 0, null)
	ChainCGPut(F, f1, 1, 0, dies)

/datum/beamfx/proc/ChainCGComet(list/c, f1, kend)
	var/list/SP = EFX92CSpec()["SPEC"]
	var/lin = SP["lin"]
	var/olin = 1 - SP["lin"]
	var/pw = SP["pw"]
	var/rim = SP["rim"]
	var/tmin = SP["tail_min"]
	var/tkk = SP["tail_k"]
	var/tgr = SP["tail_grow"]
	var/list/lens = SP["lengths"]
	var/list/ret = SP["retract"]
	var/list/cret = SP["core_retract"]
	var/lay = SP["layer"] + 10
	var/list/mplan
	if(rl_cm.meld)
		var/list/MEL = EFX92CSpec()["MELD"]
		mplan = MEL["plan"]
	var/twin = (rl_g && rl_g.G["twin"]) ? 1 : 0
	var/t0 = c["t0"]
	var/dur = c["dur"]
	var/r0 = c["r0"]
	var/a0 = c["a0"]
	var/dr = c["drift"]
	var/k2 = c["k"]
	var/ph = c["ph"]
	var/fa = c["fa"]
	var/ts = c["ts"]
	var/uid = c["uid"]
	var/list/row = rl.CO[c["hi"] + 1]
	var/dq = BEAMFX_TICK / dur
	var/cpp = cos(0)
	var/spp = sin(0)
	var/zl = lay + (uid - ch.cg_zc) * 0.000001 + RLZo()
	var/tarr = c["t_arr"]
	var/ti = c["ti"]
	var/ang2 = c["ang"]
	if(!isnull(c["g_farr"]) && c["g_farr"] <= f1)
		ti = c["g_ti"]
		ang2 = c["g_ang"]
		tarr = (c["g_farr"] < f1) ? c["g_tarr"] : null
	else if(c["g_tif"] == f1 - 1)
		ti = c["g_ti"]
		ang2 = c["g_ang"]
		tarr = null
	var/list/m
	var/fm = null
	if(!isnull(c["g_fmeld"]) && c["g_fmeld"] < f1)
		m = c["g_m"]
		fm = c["g_fmeld"]
	var/nfw = 2 * (kend - k)
	var/list/stp = list()
	var/list/stl = list()
	var/list/sp0p
	var/list/sp0l
	var/list/lsp
	var/list/lsl
	var/alp = -1
	var/all = -1
	var/vis = 0
	var/fdone = null
	var/fend = f1 - 1
	var/list/mfr
	var/datum/efx_cgx/pX
	var/datum/efx_cgx/dX
	var/cx = 0
	var/cy = 0
	var/Rc = 0
	var/rend = 0
	var/p0x = 0
	var/p0y = 0
	var/rcore
	for(var/idx = 1 to nfw)
		var/fi = f1 + idx - 1
		var/datum/efx_cgx/X = ChainCGX(fi, f1)
		if(!(idx % 2) && X == pX)
			if(lsp) lsp[2] += 0.25
			if(lsl) lsl[2] += 0.25
			if(vis) fend = fi
			if(mfr && mfr[idx - 1])
				mfr[idx] = mfr[idx - 1]
				fend = fi
			if(!isnull(fdone) && !(mfr && mfr[idx])) break
			continue
		pX = X
		var/t = RLGT(fi)
		var/tqi = floor(EFX92PyRound(t / BEAMFX_FR) / 2) * 2
		var/tq = FT(tqi)
		vis = 0
		var/drawn = 0
		var/dx_ = 0
		var/dy_ = 0
		var/da = 0
		var/dti = 0
		var/step = (tq - t0) / BEAMFX_TICK
		if(isnull(fdone) && !(tqi < fa || (tqi == fa && ts > 0)))
			if(!dX || (twin ? (X != dX) : (X.cx != dX.cx || X.cy != dX.cy || X.Rr != dX.Rr)))
				dX = X
				cx = X.cx
				cy = X.cy
				Rc = X.Rr
				if(twin)
					var/list/balls = X.balls
					if(balls.len > 1)
						if(isnull(c["side"])) c["side"] = (sin(a0 - ang) > 0) ? 0 : 1
						var/list/bb = balls[c["side"] + 1]
						cx = bb[1]
						cy = bb[2]
						Rc = bb[3]
					else
						var/list/b1 = balls[1]
						cx = b1[1]
						cy = b1[2]
						Rc = b1[3]
				rend = rl_cm.core ? RLCCore(a0 + dr) : Rc * rim
				var/qz = min(max(0, 0), 1)
				var/ez = lin * qz + olin * (qz ** pw)
				var/rz = r0 + (rend - r0) * ez
				var/az = a0 + dr * ez
				p0x = cx + cos(az) * rz
				p0y = cy + sin(az) * rz
			var/q = max(0, (tq - t0) / dur)
			if(q < 1 - 0.000000001)
				var/qc = min(max(q, 0), 1)
				var/e = lin * qc + olin * (qc ** pw)
				var/rr1 = r0 + (rend - r0) * e
				var/a1 = a0 + dr * e
				var/px = cx + cos(a1) * rr1
				var/py = cy + sin(a1) * rr1
				qc = min(max(q - dq, 0), 1)
				e = lin * qc + olin * (qc ** pw)
				rr1 = r0 + (rend - r0) * e
				a1 = a0 + dr * e
				var/ppx = cx + cos(a1) * rr1
				var/ppy = cy + sin(a1) * rr1
				qc = min(max(min(1, q + dq), 0), 1)
				e = lin * qc + olin * (qc ** pw)
				rr1 = r0 + (rend - r0) * e
				a1 = a0 + dr * e
				var/pnx = cx + cos(a1) * rr1
				var/pny = cy + sin(a1) * rr1
				var/aa = arctan(pnx - px, pny - py)
				var/dd = min(max(tmin, tkk * sqrt((px - ppx) ** 2 + (py - ppy) ** 2)), sqrt((px - p0x) ** 2 + (py - p0y) ** 2) + tgr)
				var/dk = dd / k2
				var/tt = 0
				for(var/li = 1 to lens.len)
					if(lens[li] <= dk) tt = li - 1
				ti = tt
				ang2 = aa
				drawn = 1
				dx_ = px
				dy_ = py
				da = aa
				dti = tt
			else
				if(isnull(tarr))
					tarr = tq
					c["g_farr"] = fi
					c["g_tarr"] = tq
					c["g_ti"] = ti
					c["g_ang"] = ang2
				var/j = EFX92PyRound((tq - tarr) / BEAMFX_TICK)
				if(j >= ret.len)
					fdone = fi
				else
					var/a2 = a0 + dr
					var/rr
					if(rl_cm.core && isnull(rcore)) rcore = RLCCore(a2)
					if(!rl_cm.core) rr = Rc * ret[j + 1]
					else if(rl_cm.meld) rr = rcore
					else rr = rcore * cret[j + 1]
					var/mx = cx + cos(a2) * rr
					var/my = cy + sin(a2) * rr
					if(rl_cm.meld && isnull(fm))
						fm = fi
						m = list(tq, mx, my, ang2, c["hi"], uid)
						c["g_fmeld"] = fi
						c["g_m"] = m
					drawn = 1
					dx_ = mx
					dy_ = my
					da = ang2
					dti = (j == 0) ? floor(ti / 2) : 0
			if(drawn)
				var/list/V = row[dti + 1]
				var/list/tex = V["tex"]
				var/list/pair = tex[BeamFXMod(ph + EFX92PyRound(step), 2) + 1]
				var/ca = cos(da)
				var/sa = sin(da)
				var/x2 = dx_ + ca * V["ox"] * k2
				var/y2 = dy_ + sa * V["ox"] * k2
				var/ma = ca * k2 * cpp - sa * k2 * spp
				var/mb = -ca * k2 * spp - sa * k2 * cpp
				var/md = sa * k2 * cpp + ca * k2 * spp
				var/me = -sa * k2 * spp + ca * k2 * cpp
				for(var/h = 1 to 2)
					var/si = pair[h]
					if(isnull(si) || si < 0)
						var/list/hz = list(4, 0.25, null, null, 0, null, 0)
						if(h == 1)
							lsp = hz
							stp[++stp.len] = hz
							alp = -1
						else
							lsl = hz
							stl[++stl.len] = hz
							all = -1
						continue
					var/list/stt = rl.S[si + 1]
					var/fam = rl.fams[stt[1] + 1]
					var/list/ff = BEAMFX_FAM[fam]
					var/fcx = x2 + ca * k2 * stt[3] - sa * k2 * stt[4]
					var/fcy = y2 + sa * k2 * stt[3] + ca * k2 * stt[4]
					var/al = clamp(((h == 1) ? 1 : X.la) * 255, 0, 255)
					var/M = matrix(ma, mb, fcx - (ch.rx + ff[2] / 2), md, me, fcy - (ch.ry + ff[3] / 2))
					if(h == 1)
						lsp = list((al == alp) ? 3 : 7, 0.25, fam, stt[2], 0, M, al)
						alp = al
						stp[++stp.len] = lsp
						if(!sp0p) sp0p = list(fam, stt[2], 0, fcx, fcy, da, k2, k2, 0, 1, lay, 0, "comet", 1, null, zl, 0)
					else
						lsl = list((al == all) ? 3 : 7, 0.25, fam, stt[2], 1, M, al)
						all = al
						stl[++stl.len] = lsl
						if(!sp0l) sp0l = list(fam, stt[2], 1, fcx, fcy, da, k2, k2, 0, X.la, 0, 0, "comet", 1, null, 0, 0)
				vis = 1
				fend = fi
		if(!vis)
			if(!isnull(fdone))
				if(lsp && lsp[1] != 4)
					lsp = list(4, 0.25, null, null, 0, null, 0)
					lsl = list(4, 0.25, null, null, 0, null, 0)
					stp[++stp.len] = lsp
					stl[++stl.len] = lsl
			else
				if(lsp && lsp[1] == 4)
					lsp[2] += 0.25
					lsl[2] += 0.25
				else
					lsp = list(4, 0.25, null, null, 0, null, 0)
					lsl = list(4, 0.25, null, null, 0, null, 0)
					stp[++stp.len] = lsp
					stl[++stl.len] = lsl
				alp = -1
				all = -1
		if(m)
			var/j2 = EFX92PyRound((tq - m[1]) / BEAMFX_TICK)
			if(j2 < mplan.len)
				var/list/om = list()
				var/list/pl = mplan[j2 + 1]
				var/list/mrow = rl.ME[m[5] + 1]
				RLRec(om, mrow[j2 + 1], m[2] + cos(m[4]) * pl[1], m[3] + sin(m[4]) * pl[1], m[4], 1, 1, pl[3], 0, 0, 1, null, "meld", "md[m[6]]")
				if(!mfr) mfr = new /list(nfw)
				mfr[idx] = om
				fend = fi
		if(!isnull(fdone) && !(mfr && mfr[idx])) break
	c["g_fdone"] = fdone
	c["g_fend"] = isnull(fdone) ? (f1 + nfw - 1) : fend
	if(isnull(tarr))
		c["g_ti"] = ti
		c["g_ang"] = ang2
		c["g_tif"] = f1 + nfw - 1
	if(sp0p)
		var/endc = isnull(fdone) ? (f1 + nfw - 1) : fend
		ChainCGPutOne("cm[uid]p", sp0p, stp, endc)
		ChainCGPutOne("cm[uid]l", sp0l, stl, endc)
	else
		ChainCGDrop("cm[uid]p")
		ChainCGDrop("cm[uid]l")
	if(!mfr)
		if(mplan) ChainCGDrop("md[uid]")
		return
	var/list/MF = list()
	for(var/idx2 = 1 to nfw)
		var/list/mo = mfr[idx2]
		if(!mo) continue
		var/list/r = mo[1]
		var/list/sp = ChainCGSpec(r, 0)
		if(!sp) continue
		var/key = r[RL92_KEY]
		var/list/e2 = MF[key]
		if(!e2)
			e2 = list(new /list(nfw), ChainCGMeldEx(r))
			MF[key] = e2
		var/list/fr = e2[1]
		fr[idx2] = sp
	if(MF.len) ChainCGPut(MF, f1, 1, 0, (isnull(fdone) || mfr[nfw]) ? 0 : 1)

/datum/beamfx/proc/ChainCGMeldEx(list/r)
	var/kq = BeamFXMod(EFX92PyRound(BeamFXMod(r[RL92_ANG] + 180, 360) / 22.5), 16)
	var/a = kq * 22.5
	var/dx = EFX92PyRound(cos(a) * 2)
	var/dy = EFX92PyRound(sin(a) * 2)
	var/list/ic = BeamFXImageCenter(rl_csrc)
	return list(list("rs", rl_crt, ic[1], ic[2], "s", 0), list("rsi", rl_crt, ic[1] - dx, ic[2] - dy, "i[kq]", MASK_INVERSE))

/datum/beamfx/proc/ChainCGPart(part, f1, n)
	var/list/F = list()
	var/list/sv = rl_g.rays
	for(var/idx = 1 to n)
		var/fi = f1 + idx - 1
		var/datum/efx_cgx/X = ChainCGX(fi, f1)
		var/t2 = RLGT(fi)
		rl_g.L_now = X.L
		rl_g.t_now = t2
		var/list/out = list()
		if(part == "bs")
			rl_g.rays = list()
			RLGSprites(out, t2, X.L)
			rl_g.rays = sv
		else if(part == "sp") RLGSplash(out, t2, X.L)
		else if(part == "bu") RLGBubble(out, t2, X.L)
		else RLGRing(out, t2, X.L)
		if(part == "sp" && rl_crt)
			if(out.len && rl_csilm)
				var/list/ic = BeamFXImageCenter(rl_csilm)
				ChainCGAdd(F, out, idx, n, 0, list(list("rsi", rl_crt, ic[1], ic[2], "u", MASK_INVERSE)))
		else
			ChainCGAddRanked(F, out, idx, n)
	return F

/datum/beamfx/proc/ChainCGPeriodic(f1, can_loop)
	var/rdue = -1
	var/list/Rg = rl_g.G["ring"]
	if(Rg && rl_g.ring_on)
		for(var/ton in rl_g.ring_on)
			if(isnull(ton)) continue
			var/kk = k
			while(kk < k + 40 && RLAge(RLGT(2 * kk), ton) < Rg["flash"]) kk++
			if(kk > k) rdue = max(rdue, kk)
	var/mdue = can_loop ? -1 : k + 1
	var/list/keys = list()
	for(var/part in ch.cg_pp)
		var/lp = can_loop
		var/n = can_loop ? ch.cg_pp[part] : 2
		if(part == "rg" && can_loop && rdue > k)
			n = 2 * (rdue - k)
			lp = 0
			mdue = rdue
		var/list/F = ChainCGPart(part, f1, n)
		for(var/key in F)
			keys[key] = 1
		ChainCGPut(F, f1, lp ? -1 : 1, 1)
	for(var/key2 in ch.cg_pk.Copy())
		if(!keys[key2]) ChainCGDrop(key2)
	ch.cg_due = mdue

/datum/beamfx/proc/ChainCGAddRanked(list/F, list/out, idx, nf)
	var/list/rk = list()
	for(var/list/r in out)
		if(r[RL92_KIND])
			ChainCGAdd(F, list(r), idx, nf, 0, null)
			continue
		var/ly = "[r[RL92_LY]]"
		rk[ly] = (rk[ly] || 0) + 1
		ChainCGAdd(F, list(r), idx, nf, rk[ly] - 1, null)

/datum/beamfx/proc/ChainCGCommit(f1)
	if(!rl_cm) return
	var/list/ml = list()
	var/list/mf = list()
	var/list/mplan
	if(rl_cm.meld)
		var/list/MEL = EFX92CSpec()["MELD"]
		mplan = MEL["plan"]
	var/tqp = FT(floor(EFX92PyRound(RLGT(f1 - 2) / BEAMFX_FR) / 2) * 2)
	for(var/list/c in rl_cm.items)
		var/fa = c["g_farr"]
		if(!isnull(fa) && fa <= f1)
			c["ti"] = c["g_ti"]
			c["ang"] = c["g_ang"]
		else if(c["g_tif"] == f1 - 1)
			c["ti"] = c["g_ti"]
			c["ang"] = c["g_ang"]
		if(!isnull(fa)) c["t_arr"] = (fa < f1) ? c["g_tarr"] : null
		var/fd = c["g_fdone"]
		if(!isnull(fd) && fd < f1) c["done"] = 1
		var/fmm = c["g_fmeld"]
		if(mplan && !isnull(fmm) && fmm < f1)
			c["melded"] = 1
			var/list/m = c["g_m"]
			if(EFX92PyRound((tqp - m[1]) / BEAMFX_TICK) < mplan.len)
				var/pos = mf.len + 1
				for(var/i = 1 to mf.len)
					if(mf[i] > fmm)
						pos = i
						break
				mf.Insert(pos, fmm)
				ml.Insert(pos, null)
				ml[pos] = m
		c["g_farr"] = null
		c["g_fdone"] = null
		c["g_fmeld"] = null
		c["g_fend"] = null
		c["g_tif"] = null
	if(mplan) rl_cm.melds = ml
