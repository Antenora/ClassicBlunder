#define TECH_CARD_ACCEPT 6
#define TECH_CAN_STALE 30

/datum/gameui_state/var/tc_page = "tree"
/datum/gameui_state/var/tc_start_page
/datum/gameui_state/var/datum/gameui_board/tc_board
/datum/gameui_state/var/datum/gameui_layer/tc_det
/datum/gameui_state/var/datum/gameui_layer/tc_cardl
/datum/gameui_state/var/datum/gameui_backdrop/tc_bg
/datum/gameui_state/var/tc_sel
/datum/gameui_state/var/list/tc_sec_sel = list()
/datum/gameui_state/var/tc_card
/datum/gameui_state/var/tc_card_rp
/datum/gameui_state/var/tc_busy = 0
/datum/gameui_state/var/tc_hints_over
/datum/gameui_state/var/tc_bb_hover = 0
/datum/gameui_state/var/tc_bb_down = 0
/datum/gameui_state/var/list/tc_states = list()
/datum/gameui_state/var/list/tc_counts = list()
/datum/gameui_state/var/tc_rp_shown
/datum/gameui_state/var/tc_bench = 1
/datum/gameui_state/var/list/tc_rows = list()
/datum/gameui_state/var/tc_top = 0
/datum/gameui_state/var/tc_pick = 1
/datum/gameui_state/var/tc_runs = 1
/datum/gameui_state/var/list/tc_can = list()
/datum/gameui_state/var/tc_can_t = 0
/datum/gameui_state/var/tc_hover_row = -1

/datum/gameui_screen/technology
	id = "technology"

/client/proc/GameUITechOpen(page = "tree")
	var/datum/gameui_state/S = GameUI()
	if(S.open && S.screen && S.screen.id == "technology")
		return
	S.tc_start_page = page
	if(S.open)
		S.Go("technology")
	else
		GameUICloseOldMenus()
		S.Open("technology")

/datum/gameui_screen/technology/proc/BD(datum/gameui_state/S)
	return S.doc["board"]

/datum/gameui_screen/technology/proc/Nodes(datum/gameui_state/S)
	var/list/bd = BD(S)
	return bd["nodes"]

/datum/gameui_screen/technology/proc/Order(datum/gameui_state/S)
	var/list/bd = BD(S)
	return bd["order"]

/datum/gameui_screen/technology/proc/Benches(datum/gameui_state/S)
	var/list/bd = BD(S)
	return bd["benches"]

/datum/gameui_screen/technology/proc/Col(datum/gameui_state/S, k)
	var/list/bd = BD(S)
	return bd["geo"]["colors"][k]

/datum/gameui_screen/technology/Prepare(client/C, datum/gameui_state/S)
	var/list/bd = BD(S)
	if(!S.tc_board)
		S.tc_board = new /datum/gameui_board(S, "technology", /proc/GameUITechBoardEls, /proc/GameUITechBoardKeys, bd)
	if(!S.tc_det)
		S.tc_det = new /datum/gameui_layer(S, "technology", /proc/GameUITechBoardEls, /proc/GameUITechBoardKeys)
	if(!S.tc_cardl)
		S.tc_cardl = new /datum/gameui_layer(S, "technology", /proc/GameUITechBoardEls, /proc/GameUITechBoardKeys)
	if(!S.tc_bg)
		S.tc_bg = new /datum/gameui_backdrop(S, bd["navy"])
	S.tc_board.bd = bd
	S.tc_bg.nd = bd["navy"]
	S.tc_page = S.tc_start_page ? S.tc_start_page : "tree"
	S.tc_start_page = null
	S.tc_card = null
	S.tc_busy = 0
	S.tc_hints_over = null
	S.tc_bb_hover = 0
	S.tc_bb_down = 0
	S.tc_rp_shown = null
	S.tc_hover_row = -1
	var/list/nodes = Nodes(S)
	if(!S.tc_sel || !nodes[S.tc_sel])
		S.tc_sel = DefaultNode(C, S)
	var/list/nd = nodes[S.tc_sel]
	S.tc_board.focus = nd["sec"] + 1
	S.tc_board.panning = 0
	S.tc_board.dragging = 0
	LoadRows(C, S)
	ListsFor(S)

/datum/gameui_screen/technology/proc/DefaultNode(client/C, datum/gameui_state/S)
	var/mob/M = C.mob
	var/list/learned = M.GameUITechLearned()
	var/rp = M.GameUITechRP()
	var/rank = M.LifeRank("Technology")
	var/list/order = Order(S)
	for(var/n in order)
		var/knowledgePaths/tech/t = GameUITechNode(n)
		if(M.GameUITechState(t, rp, rank, learned) == "ready")
			return n
	for(var/n in order)
		var/knowledgePaths/tech/t = GameUITechNode(n)
		var/st = M.GameUITechState(t, rp, rank, learned)
		if(st == "poor" || st == "rank")
			return n
	return order[1]

/datum/gameui_screen/technology/proc/ListsFor(datum/gameui_state/S)
	S.sel["idx"] = 1
	S.vis["idx"] = 1
	S.sel["idx_f"] = -1
	S.vis["idx_f"] = -1
	S.sel["bt"] = S.tc_bench - 1
	S.vis["bt"] = S.tc_bench - 1
	S.sel["cb"] = 0
	S.vis["cb"] = 0
	var/row = S.tc_pick - S.tc_top - 1
	S.sel["rc"] = row
	S.vis["rc"] = row
	S.sel["rc_f"] = row
	S.vis["rc_f"] = row

/datum/gameui_screen/technology/Opened(client/C, datum/gameui_state/S)
	if(S.tc_page == "tree")
		spawn(1)
			if(S.open && S.screen == src)
				Pads(S)

/datum/gameui_screen/technology/Closed(client/C, datum/gameui_state/S)
	Leave(S, 1)

/datum/gameui_screen/technology/proc/Leave(datum/gameui_state/S, full = 0)
	if(S.tc_board)
		S.tc_board.PadsDrop()
	S.tc_card = null
	S.tc_busy = 0
	if(!full)
		return
	if(S.tc_board)
		S.tc_board.Clear()
	if(S.tc_det)
		S.tc_det.Clear()
	if(S.tc_cardl)
		S.tc_cardl.Clear()
	if(S.tc_bg)
		S.tc_bg.Clear()

/datum/gameui_screen/technology/LiveData(client/C)
	var/datum/gameui_state/S = C.gameui
	var/list/D = list()
	var/mob/M = C.mob
	if(!M || !S || !S.doc || S.doc["screen"] != id)
		return D
	var/rp = M.GameUITechRP()
	D["page"] = S.tc_page
	D["rp"] = Commas(isnull(S.tc_rp_shown) ? rp : S.tc_rp_shown)
	if(S.tc_page == "tree")
		TreeData(C, S, M, D, rp)
	else
		CraftData(C, S, M, D)
	if(S.tc_hints_over)
		D["hints"] = S.tc_hints_over
	return D

/datum/gameui_screen/technology/proc/TreeData(client/C, datum/gameui_state/S, mob/M, list/D, rp)
	var/list/learned = M.GameUITechLearned()
	var/rank = M.LifeRank("Technology")
	var/list/nodes = Nodes(S)
	var/list/states = list()
	var/list/counts = list()
	for(var/n in nodes)
		var/list/nd = nodes[n]
		var/knowledgePaths/tech/t = GameUITechNode(n)
		var/st = M.GameUITechState(t, rp, rank, learned)
		var/p = t ? M.TechNodeCost(t) : 1
		states[n] = list(st, p)
		var/si = "[nd["sec"] + 1]"
		if(st == "done")
			counts[si] = GameUINum(counts[si], 0) + 1
	S.tc_states = states
	S.tc_counts = counts
	D["strip"] = "[S.tc_board.focus - 1]"
	var/n = S.tc_sel
	var/list/nd = nodes[n]
	var/list/s = states[n]
	var/st = s[1]
	var/price = s[2]
	D["td_tier"] = "[nd["tier"]]"
	if(st == "locked" || st == "rank")
		D["td_lock"] = 1
	var/short = (st != "done" && rp < price)
	if(short)
		D["td_price_short"] = "[price]"
		D[(price >= 10) ? "td_have2" : "td_have1"] = "(you have [Commas(rp)])"
	else
		D["td_price"] = "[price]"
	if(S.tc_card)
		D["card"] = 1
		D["cd_rp"] = S.tc_card_rp
		D["hints"] = "tree_card"
	else
		D["hints"] = (st == "ready") ? "tree_ready" : "tree"

/datum/gameui_screen/technology/proc/LoadRows(client/C, datum/gameui_state/S)
	var/list/benches = Benches(S)
	S.tc_bench = clamp(S.tc_bench, 1, benches.len)
	S.tc_rows = GameUITechBenchRows(benches[S.tc_bench])
	var/n = S.tc_rows.len
	S.tc_pick = clamp(S.tc_pick, 1, max(1, n))
	var/full = BD(S) ? S.doc["tech"]["craft_rows"] : 11
	S.tc_top = clamp(S.tc_top, 0, max(0, n - full))
	if(S.tc_pick - 1 < S.tc_top)
		S.tc_top = S.tc_pick - 1
	if(S.tc_pick - 1 > S.tc_top + full - 1)
		S.tc_top = S.tc_pick - full
	S.tc_can_t = 0

/datum/gameui_screen/technology/proc/Can(datum/gameui_state/S, mob/M, datum/craft_recipe/lifecraft/R)
	if(world.time - S.tc_can_t > TECH_CAN_STALE)
		S.tc_can = list()
		S.tc_can_t = world.time
	if(isnull(S.tc_can[R.id]))
		S.tc_can[R.id] = M.GameUITechMost(R)
	return S.tc_can[R.id]

/datum/gameui_screen/technology/proc/Picked(datum/gameui_state/S)
	if(S.tc_pick < 1 || S.tc_pick > S.tc_rows.len)
		return null
	return S.tc_rows[S.tc_pick]

/datum/gameui_screen/technology/proc/CraftData(client/C, datum/gameui_state/S, mob/M, list/D)
	var/list/benches = Benches(S)
	var/list/rows = S.tc_rows
	var/n = rows.len
	var/full = S.doc["tech"]["craft_rows"]
	D["rl_note"] = "[n] in [benches[S.tc_bench]]"
	for(var/i = 0 to full)
		var/idx = S.tc_top + i + 1
		if(idx > n)
			continue
		var/datum/craft_recipe/lifecraft/R = rows[idx]
		var/lock = R.Locked(M)
		if(i == full)
			D[lock ? "rc11_lock" : "rc11_open"] = 1
			continue
		D["rc[i]_row"] = 1
		if(lock)
			D["rc[i]_lock"] = 1
			D["rc[i]_lname"] = R.label
			continue
		D["rc[i]_open"] = 1
		D["rc[i]_name"] = R.label
		D["rc[i]_ic"] = GameUITechIconOf(R.result_type)
		var/can = Can(S, M, R)
		if(can > 0)
			D["rc[i]_can"] = "Can Make [can]"
		else
			D["rc[i]_cant"] = "Can Make 0"
	D["rc_scroll"] = list(S.tc_top, n)
	StatusData(M, D)
	var/datum/craft_recipe/lifecraft/R = Picked(S)
	if(!R)
		D["hints"] = "craft_none"
		return
	D["cd_count"] = "[GameUITechPad2(S.tc_pick)] / [GameUITechPad2(n)]"
	D["cd_name"] = R.label
	var/kind = GameUITechKind(R)
	var/lock = R.Locked(M)
	if(lock)
		D["cd_lock"] = 1
		D["cd_kind"] = "[kind]  /  Tier [R.tier]"
		var/list/lines = list()
		if(R.knowledge_req && !(R.knowledge_req in M.GameUITechLearned()))
			lines += "Research [R.knowledge_req]"
		if(M.LifeRank("Technology") < R.rank_req)
			lines += "Technology Rank [R.rank_req]"
		if(!lines.len)
			lines += GameUITechTitle(lock)
		UnlockLines(S, D, lines)
		D["cb"] = "tree_on"
		D["hints"] = "craft_locked"
		return
	D["cd_open"] = 1
	D["cd_kind"] = "[kind]  /  [R.knowledge_req ? R.knowledge_req : "No Node Needed"]"
	var/can = Can(S, M, R)
	if(can > 0)
		D["cd_can"] = "Can Make [can]"
	else
		D["cd_miss"] = 1
	D["cd_pic"] = GameUITechIconOf(R.result_type)
	var/runs = R.field_craft ? S.tc_runs : 1
	var/rank = M.LifeRank("Technology")
	var/lo = LIFE_QFLOOR_BY_RANK[clamp(rank, 1, LIFE_MAX_RANK)]
	var/hi = max(lo, LifeQualityCap(rank))
	if(R.field_craft)
		D["cd_field"] = 1
		D["cd_rv0"] = "[R.result_count]"
		D["cd_rv1"] = QualityName(QUAL_NORMAL)
		D["cd_rv2"] = "[TECH_BATCH_MAX] runs"
		D["cd_rv3"] = "None"
	else
		D["cd_bench"] = 1
		D["cd_rv0"] = "[R.result_count]"
		D["cd_rv1"] = (lo == hi) ? QualityName(lo) : "[QualityName(lo)] to [QualityName(hi)]"
		D["cd_rv2"] = "[R.Difficulty()] / 10"
		D["cd_rv3"] = "[R.ls_cost]"
	var/list/mats = M.GameUITechMaterials(R, runs)
	var/rows_n = S.doc["tech"]["mat_rows"]
	for(var/j = 1 to min(mats.len, rows_n))
		var/list/m = mats[j]
		if(j == rows_n && mats.len > rows_n)
			D["cd_m[j - 1]_name"] = "And [mats.len - rows_n + 1] More"
			continue
		D["cd_m[j - 1]_name"] = m["name"]
		D["cd_m[j - 1]_val"] = "[Commas(m["have"])] / [Commas(m["need"])]"
		if(m["icon"])
			D["cd_m[j - 1]_ic"] = m["icon"]
		if(m["have"] < m["need"])
			D["cd_m[j - 1]_short"] = "Short"
	if(R.field_craft)
		D["cd_runs"] = "[runs]"
		if(can >= runs && can > 0)
			D["cb"] = "make_on"
			D["cb_make_on"] = "Make [R.result_count * runs]"
		else
			D["cb"] = "make_off"
			D["cb_make_off"] = "Make [R.result_count * runs]"
		D["cd_help"] = "Enough for [can] [can == 1 ? "run" : "runs"]. Field crafts are made anywhere, no Workbench needed."
		D["hints"] = "craft_field"
		return
	if(C.GameUITechBench())
		D["cb"] = "wb_on"
		D["cd_help"] = "A Workbench is in reach. The build itself is done there."
		D["hints"] = "craft_bench"
	else
		D["cb"] = "wb_off"
		D["cd_help"] = "Built at a Workbench in the world. Stand beside one to open it."
		D["hints"] = "craft_none"

/datum/gameui_screen/technology/proc/UnlockLines(datum/gameui_state/S, list/D, list/lines)
	var/w = S.doc["tech"]["unlock_w"]
	var/list/first = TechWrap(S, lines[1], w)
	D["cd_u0"] = first[1]
	if(first.len > 1)
		D["cd_u1"] = first[2]
	if(lines.len > 1)
		D[(first.len > 1) ? "cd_u3" : "cd_u2"] = lines[2]

/datum/gameui_screen/technology/proc/TechWrap(datum/gameui_state/S, t, w)
	var/ss = S.geo["ss"]
	var/px = (ss == 1) ? 18 : max(1, GameUIRoundHalfEven(18 * ss))
	var/list/out = list()
	var/cur = ""
	for(var/word in splittext(t, " "))
		var/trial = length(cur) ? "[cur] [word]" : word
		if(length(cur) && S.TextW(trial, "reg", px, 0) / ss > w)
			out += cur
			cur = word
		else
			cur = trial
	if(length(cur))
		out += cur
	return out

/datum/gameui_screen/technology/proc/StatusData(mob/M, list/D)
	var/datum/lifeskill/L = M.GetLifeSkill("Technology")
	var/rank = L ? L.rank : 0
	D["cs_rank"] = "[rank]"
	if(L && rank < LIFE_MAX_RANK)
		D["cs_xp"] = "[Commas(L.xp)] / [Commas(L.NextXP())]"
		D["cs_next"] = "To Rank [rank + 1]"
	else
		D["cs_xp"] = L ? Commas(L.xp) : "0"
		D["cs_next"] = "Max Rank"
	M.CheckLifeStaminaRefill()
	D["cs_ls"] = "[M.LifeStamina] / [LIFE_STAMINA_MAX]"
	D["cs_ls_v"] = clamp(M.LifeStamina / LIFE_STAMINA_MAX, 0, 1)

/datum/gameui_screen/technology/PartApply(client/C, datum/gameui_state/S, atom/movable/gameui_piece/P)
	switch(P.it["sp"])
		if("navy")
			return S.tc_bg.Attach(P, S.tc_board.BackdropStop(S.tc_board.focus))
		if("board")
			S.tc_board.Attach(P)
			TreeLooks(C, S)
			return 1
		if("detail")
			S.tc_det.Attach(P)
			DetailLooks(C, S)
			return 1
		if("cardnode")
			if(!S.tc_card)
				return 0
			S.tc_cardl.Attach(P)
			CardLooks(S)
			return 1
		if("veil")
			return S.ScrVeil(P)
		if("rowicon")
			return RowIcon(S, P)
		if("bigicon")
			return BigIcon(S, P)
	return 0

/datum/gameui_screen/technology/AfterLive(client/C, datum/gameui_state/S, changed)
	if(S.tc_page == "tree" && S.tc_board && S.tc_board.holder && !S.tc_board.panning && !S.tc_board.dragging)
		Pads(S)

/datum/gameui_screen/technology/proc/Pads(datum/gameui_state/S)
	var/datum/gameui_board/B = S.tc_board
	if(!B || !B.holder || S.tc_page != "tree")
		return
	B.PadsPlace(Nodes(S), Order(S), B.holder.layer + 0.0002)

/datum/gameui_screen/technology/proc/NodeLook(datum/gameui_state/S, n, list/nd, st, price, sel, far)
	var/list/geo = BD(S)["geo"]
	var/a = far ? geo["far"] : 255
	var/list/E = list()
	var/list/art = nd["art"]
	switch(st)
		if("done")
			E += list(list(sel ? art["a3"] : art["a1"], null, a))
		if("ready", "poor")
			E += list(list(art["a2"], null, a))
		else
			E += list(list(art["ag"], null, a))
	var/fk = far ? "far_[st]" : st
	var/tk = fk
	if(st == "ready" || st == "poor")
		tk += "_[clamp(price, 1, geo["price"]["[nd["tier"]]"])]"
	for(var/b in nd["bands"][fk])
		E += list(list(b, null, 255))
	if(st == "locked" || st == "rank")
		E += list(list(nd["lock"], null, a))
	if(sel)
		var/kind = (st == "ready" || st == "poor") ? "c" : ((st == "rank") ? "r" : "n")
		for(var/c in nd["cursor"][kind])
			E += list(list(c, null, 255))
	if(nd["coins"][tk])
		E += list(list(nd["coins"][tk], null, 255))
	var/tx = (sel && nd["text"]["[tk]_sel"]) ? nd["text"]["[tk]_sel"] : nd["text"][tk]
	E += list(list(tx, null, 255))
	return E

/datum/gameui_screen/technology/proc/TreeLooks(client/C, datum/gameui_state/S, fade = 0)
	var/datum/gameui_board/B = S.tc_board
	if(!B || !B.holder)
		return
	var/mob/M = C.mob
	var/list/bd = BD(S)
	var/list/geo = bd["geo"]
	var/list/nodes = bd["nodes"]
	var/list/states = S.tc_states
	if(!states || !states.len)
		return
	var/list/learned = M.GameUITechLearned()
	var/rank = M.LifeRank("Technology")
	var/list/secs = bd["sections"]
	for(var/si = 1 to secs.len)
		var/list/sec = secs[si]
		var/far = (si != B.focus)
		var/a = far ? geo["far"] : 255
		var/cnt = GameUINum(S.tc_counts["[si]"], 0)
		var/list/hd = sec["heads"]["[cnt]"]
		B.SetSecLook("h:[si]", list(list(hd[far ? 2 : 1], null, 255)), (si - 1) * 200, si, fade)
		var/list/links = sec["links"]
		for(var/i = 1 to links.len)
			var/list/L = links[i]
			var/lit = LinkLit(L["rule"], nodes, learned, rank)
			B.SetSecLook("l:[si]:[i]", list(list(lit ? L["on"] : L["off"], null, a)), (si - 1) * 200 + (lit ? 2 : 1), si, fade)
	for(var/n in bd["order"])
		var/list/nd = nodes[n]
		var/list/s = states[n]
		var/si = nd["sec"] + 1
		B.SetSecLook("n:[n]", NodeLook(S, n, nd, s[1], s[2], n == S.tc_sel, si != B.focus), (si - 1) * 200 + 10 + nd["order"], si, fade)

/datum/gameui_screen/technology/proc/LinkLit(list/rule, list/nodes, list/learned, rank)
	switch(rule["r"])
		if("src")
			return (rule["p"] in learned) ? 1 : 0
		if("straight")
			var/list/c = nodes[rule["c"]]
			return ((rule["p"] in learned) && rank >= TechTierRank(c["tier"])) ? 1 : 0
		if("bus")
			return GameUITechGateOpen(rule["req"], rule["any"], learned)
		if("kid")
			var/list/c = nodes[rule["c"]]
			return (GameUITechGateOpen(rule["req"], rule["any"], learned) && rank >= TechTierRank(c["tier"])) ? 1 : 0
	return 0

/datum/gameui_screen/technology/proc/DetailLooks(client/C, datum/gameui_state/S)
	var/datum/gameui_layer/L = S.tc_det
	if(!L || !L.holder)
		return
	var/mob/M = C.mob
	var/list/bd = BD(S)
	var/n = S.tc_sel
	var/list/dd = bd["detail"][n]
	var/list/nd = bd["nodes"][n]
	var/list/s = S.tc_states[n]
	if(!dd || !s)
		return
	var/st = s[1]
	var/price = s[2]
	var/list/learned = M.GameUITechLearned()
	var/rank = M.LifeRank("Technology")
	var/pale = Col(S, "pale")
	var/list/E = list()
	E += list(list((st == "done") ? dd["a3"] : dd["a2"], null, 255))
	E += list(list(dd["name"], null, 255))
	E += list(list(dd["desc"], null, 255))
	var/list/req = nd["req"]
	var/i = 0
	for(var/list/ln in dd["lines"])
		i++
		var/met
		if(i <= req.len)
			met = (req[i] in learned)
		else
			met = GameUITechGateOpen(list(), nd["any"], learned)
		E += list(list(met ? ln["chk"] : ln["lk"], null, 255))
		E += list(list(ln["t"], met ? null : pale, 255))
	var/need = TechTierRank(nd["tier"])
	var/list/rk = dd["rank"]
	if(rank >= need)
		E += list(list(dd["rank_chk"], null, 255))
		E += list(list(rk["met"], null, 255))
	else
		E += list(list(dd["rank_lk"], null, 255))
		E += list(list(rk["m[clamp(rank, 0, need - 1)]"], pale, 255))
		E += list(list(dd["rank_up"], pale, 255))
	L.SetLook("d:node", E, 10)
	var/list/bb = bd["bigbtn"]
	var/list/B2 = list()
	if(st == "ready")
		B2 += list(list(S.tc_bb_hover ? bb["hover"] : bb["on"], null, 255))
		if(S.tc_hints_over != "tree_pop")
			B2 += list(list(bb["focus"], null, 255))
		B2 += list(list(bb["l_on"], null, 255))
		B2 += list(list(bb["cost"]["[clamp(price, 1, 10)]"], null, 255))
	else
		B2 += list(list(bb["off"], null, 255))
		B2 += list(list((st == "done") ? bb["l_done"] : bb["l_off"], null, 255))
	L.SetLook("d:bb", B2, 20)

/datum/gameui_screen/technology/proc/CardLooks(datum/gameui_state/S)
	var/list/cd = BD(S)["card"][S.tc_card]
	if(!cd)
		return
	var/navy = Col(S, "navy")
	S.tc_cardl.SetLook("c:node", list(list(cd["ic"], null, 255), list(cd["name"], navy, 255), list(cd["desc"], navy, 255)), 10)

/datum/gameui_screen/technology/proc/RowIcon(datum/gameui_state/S, atom/movable/gameui_piece/P)
	var/list/ri = P.it["ricon"]
	var/list/v = S.data[ri["bind"]]
	if(!islist(v) || !v[1])
		P.vis_contents.Cut()
		P.icon = null
		return 0
	var/list/ink = GameUITechInk(v[1], v[2])
	if(!ink || !ink[1])
		P.vis_contents.Cut()
		return 0
	var/w = ink[2]
	var/h = ink[3]
	var/list/room = ri["room"]
	var/k = max(1, min(S.doc["tech"]["row_k"], round(room[1] / w), round(room[2] / h)))
	var/mx = ink[4] + ink[6]
	var/my = ink[5] + ink[7]
	var/ss = S.geo["ss"]
	var/lx = ri["cx"] + S.DX("CC") - round(mx * k / 2)
	var/ly = ri["cy"] + S.DY("CC") - round(my * k / 2)
	var/left = lx
	var/top = ly
	if(ss != 1)
		left = GameUIRoundHalfEven((lx + mx * k / 2) * ss - mx * k / 2)
		top = GameUIRoundHalfEven((ly + my * k / 2) * ss - my * k / 2)
	TechIconKid(P, ink[1], w, h, k, left, top)
	S.Place(P)
	return 1

/datum/gameui_screen/technology/proc/BigIcon(datum/gameui_state/S, atom/movable/gameui_piece/P)
	var/list/bi = P.it["bicon"]
	var/list/v = S.data[bi["bind"]]
	if(!islist(v) || !v[1])
		P.vis_contents.Cut()
		P.icon = null
		return 0
	var/list/ink = GameUITechInk(v[1], v[2])
	if(!ink || !ink[1])
		P.vis_contents.Cut()
		return 0
	var/w = ink[2]
	var/h = ink[3]
	var/side = max(w, h)
	if(side < S.doc["tech"]["tiny_ink"])
		side = S.doc["tech"]["full_icon"]
	var/k = max(1, round(bi["room"] / side))
	var/ss = S.geo["ss"]
	var/k2 = (ss == 1) ? k : max(1, GameUIRoundHalfEven(k * ss))
	var/x0 = bi["cx"] - round(w * k / 2) + S.DX("CC")
	var/y0 = bi["cy"] - round(h * k / 2) + S.DY("CC")
	var/left = x0
	var/top = y0
	if(ss != 1)
		left = GameUIRoundHalfEven((x0 + 0.5 * w * k) * ss - 0.5 * w * k2)
		top = GameUIRoundHalfEven((y0 + 0.5 * h * k) * ss - 0.5 * h * k2)
	TechIconKid(P, ink[1], w, h, k2, left, top)
	S.Place(P)
	return 1

/proc/TechIconKid(atom/movable/gameui_piece/P, f, w, h, k, left, top)
	P.icon = null
	P.icon_state = null
	P.maptext = null
	var/obj/D = new
	D.icon = f
	D.plane = FLOAT_PLANE
	D.layer = FLOAT_LAYER
	D.mouse_opacity = 0
	D.appearance_flags = PIXEL_SCALE | KEEP_TOGETHER
	D.transform = matrix(k, 0, (k - 1) * w / 2, 0, k, (k - 1) * h / 2)
	P.vis_contents.Cut()
	P.vis_contents += D
	P.appearance_flags = PIXEL_SCALE | KEEP_TOGETHER
	P.fx = left
	P.fy = top
	P.fw = w * k
	P.fh = h * k
	P.icx = left + w * k / 2
	P.icy = top + h * k / 2
	P.mult = k

/datum/gameui_screen/technology/proc/Kinds(list/extra = null)
	var/list/k = list()
	for(var/g in list("tabs", "strip", "board", "detail", "det", "pages", "pagerows", "spine", "btabs", "list", "rows", "cdet", "card", "navy", "bd", "bd_field"))
		k[g] = list("tout", "tin", "tin")
	k["hints"] = list("hout", "hin", "hin")
	if(extra)
		for(var/g in extra)
			k[g] = extra[g]
	return k

/datum/gameui_screen/technology/proc/Refresh(client/C, datum/gameui_state/S, list/kinds = null)
	if(!S.open || S.screen != src)
		return
	S.Transit(LiveData(C), kinds ? kinds : Kinds(), null)

/datum/gameui_screen/technology/proc/GoPage(client/C, datum/gameui_state/S, page)
	if(S.tc_page == page || S.tc_busy || S.tc_card)
		return
	if(page == "craft" && S.tc_board)
		S.tc_board.PadsDrop()
	S.tc_page = page
	ListsFor(S)
	var/list/k = list()
	k["hints"] = list("hout", "hin", "hin")
	S.Transit(LiveData(C), k, null)
	if(page == "tree")
		spawn(3)
			if(S.open && S.screen == src && S.tc_page == "tree")
				Pads(S)
	else
		S.FocusOn("rc_f", S.tc_pick - S.tc_top - 1)

/datum/gameui_screen/technology/proc/SelectNode(client/C, datum/gameui_state/S, n, why)
	var/list/nodes = Nodes(S)
	var/list/nd = nodes[n]
	if(!nd || n == S.tc_sel)
		return
	S.tc_sel = n
	var/sec = nd["sec"] + 1
	S.tc_sec_sel["[sec]"] = n
	S.tc_bb_hover = 0
	if(sec != S.tc_board.focus)
		PanTo(C, S, sec)
	Refresh(C, S)
	TreeLooks(C, S)
	DetailLooks(C, S)
	PopNode(S, n)

/datum/gameui_screen/technology/proc/PanTo(client/C, datum/gameui_state/S, sec)
	var/datum/gameui_board/B = S.tc_board
	if(!B.Pan(sec))
		return
	S.tc_bg.Slide(B.BackdropStop(sec))
	TreeLooks(C, S, GAMEUI_BOARD_FADE_TIME)
	Refresh(C, S)

/datum/gameui_screen/technology/proc/PopNode(datum/gameui_state/S, n)
	var/list/nd = Nodes(S)[n]
	var/list/s = S.tc_states[n]
	var/kind = (s[1] == "ready" || s[1] == "poor") ? "c" : ((s[1] == "rank") ? "r" : "n")
	var/list/corners = nd["cursor"][kind]
	var/d = S.Scaled(24)
	var/list/kids = S.tc_board.KidsOf("n:[n]")
	if(!kids.len)
		return
	var/obj/gameui_bkid/A = kids[1]
	animate(A, transform = matrix(0.92, 0, 0, 0, 0.92, 0), color = list(1.25, 0, 0, 0, 1.25, 0, 0, 0, 1.25), time = 0)
	animate(transform = matrix(1.06, 0, 0, 0, 1.06, 0), color = list(1.1, 0, 0, 0, 1.1, 0, 0, 0, 1.1), time = 0.55, easing = CUBIC_EASING | EASE_OUT)
	animate(transform = null, color = A.want_color, time = 0.45, easing = CUBIC_EASING | EASE_OUT)
	for(var/obj/gameui_bkid/K in kids)
		var/ci = corners.Find(K.eid)
		if(!ci)
			continue
		var/sx = (ci == 1 || ci == 3) ? -d : d
		var/sy = (ci == 1 || ci == 2) ? d : -d
		animate(K, transform = matrix(1, 0, sx, 0, 1, sy), time = 0)
		animate(transform = null, time = 1.6, easing = BACK_EASING | EASE_OUT)

/datum/gameui_screen/technology/proc/StepSection(client/C, datum/gameui_state/S, d)
	var/datum/gameui_board/B = S.tc_board
	var/n = B.SecCount()
	var/sec = GameUIMod(B.focus - 1 + d, n) + 1
	SelectNode(C, S, SectionNode(S, sec), "tab")

/datum/gameui_screen/technology/proc/SectionNode(datum/gameui_state/S, sec)
	var/remembered = S.tc_sec_sel["[sec]"]
	if(remembered)
		return remembered
	var/list/nodes = Nodes(S)
	for(var/n in Order(S))
		var/list/nd = nodes[n]
		if(nd["sec"] + 1 == sec)
			return n
	return S.tc_sel

/datum/gameui_screen/technology/Key(client/C, datum/gameui_state/S, k)
	if(S.tc_board && S.tc_board.dragging)
		DragEnd(C, S)
	if(S.tc_card)
		if(k == "RETURN" || k == "ESCAPE")
			CardDone(C, S)
		return 1
	if(S.tc_busy)
		return 1
	if(k == "ESCAPE")
		Leave(S)
		S.Back()
		return 1
	if(k == "PAGE_PREV" || k == "PAGE_NEXT")
		GoPage(C, S, (S.tc_page == "tree") ? "craft" : "tree")
		return 1
	if(S.tc_page == "tree")
		switch(k)
			if("UP", "DOWN", "LEFT", "RIGHT")
				var/n = S.tc_board.Step(Nodes(S), S.tc_sel, k)
				if(n != S.tc_sel)
					SelectNode(C, S, n, "key")
			if("TAB")
				StepSection(C, S, 1)
			if("RETURN")
				TryResearch(C, S)
		return 1
	switch(k)
		if("UP")
			Pick(C, S, S.tc_pick - 1)
		if("DOWN")
			Pick(C, S, S.tc_pick + 1)
		if("LEFT")
			Runs(C, S, -1)
		if("RIGHT")
			Runs(C, S, 1)
		if("TAB")
			SetBench(C, S, S.tc_bench % 6 + 1)
		if("RETURN")
			CraftAction(C, S)
	return 1

/datum/gameui_screen/technology/Mouse(client/C, datum/gameui_state/S, atom/movable/gameui_piece/P, act)
	if(!P)
		if(act == "settled" && S.tc_page == "tree")
			Pads(S)
		return 1
	if(S.tc_card)
		if(act == "click" && (P.lid == "card_f" || P.lid == "node" || P.lid == "drag"))
			CardDone(C, S)
		return 1
	if(S.tc_busy)
		return 1
	switch(P.lid)
		if("node")
			var/n = P.it["node"]
			var/atom/movable/gameui_piece/gameui_pad/NP = P
			if(act == "down")
				S.tc_board.DragStart(NP.drag_params)
			if(act == "drag")
				DragMove(C, S, NP.drag_params)
			else if(act == "dragend")
				DragEnd(C, S)
			else if(S.tc_board.dragging)
				return 1
			else if(act == "hover" || act == "down" || act == "click")
				if(n != S.tc_sel)
					SelectNode(C, S, n, "mouse")
			else if(act == "wheel_up" || act == "wheel_down")
				Wheel(C, S, act)
			return 1
		if("drag")
			switch(act)
				if("down")
					var/atom/movable/gameui_piece/gameui_pad/D0 = P
					S.tc_board.DragStart(D0.drag_params)
				if("drag")
					var/atom/movable/gameui_piece/gameui_pad/D = P
					DragMove(C, S, D.drag_params)
				if("dragend")
					DragEnd(C, S)
				if("wheel_up", "wheel_down")
					Wheel(C, S, act)
			return 1
		if("pw_f")
			if(act == "click" && P.row == 1)
				GoPage(C, S, "craft")
			return 1
		if("bench_f")
			if(act == "click")
				SelectNode(C, S, SectionNode(S, P.row + 1), "strip")
			return 1
		if("bb_f")
			BigButtonMouse(C, S, act)
			return 1
		if("idx_f")
			if(act == "click" && P.row == 0)
				GoPage(C, S, "tree")
			return 1
		if("bt_f")
			if(act == "click")
				SetBench(C, S, P.row + 1)
			return 1
		if("rc_f")
			if(act == "hover" || act == "down")
				Pick(C, S, S.tc_top + P.row + 1)
			else if(act == "wheel_up" || act == "wheel_down")
				Scroll(C, S, (act == "wheel_up") ? -1 : 1)
			return 1
		if("cb_f")
			if(act == "down")
				S.PressFx("cb", 1)
			else if(act == "click")
				S.PressFx("cb", 0)
				CraftAction(C, S, 1)
			return 1
	if(act == "wheel_up" || act == "wheel_down")
		if(S.tc_page == "tree")
			Wheel(C, S, act)
		else
			Scroll(C, S, (act == "wheel_up") ? -1 : 1)
	return 1

/datum/gameui_screen/technology/proc/Wheel(client/C, datum/gameui_state/S, act)
	if(S.tc_board.panning)
		return
	StepSection(C, S, (act == "wheel_up") ? -1 : 1)

/datum/gameui_screen/technology/proc/DragMove(client/C, datum/gameui_state/S, params)
	var/datum/gameui_board/B = S.tc_board
	B.DragMove(params)
	if(B.dragging)
		var/f = B.DragFraction()
		var/n = B.SecCount()
		var/pos = 1 + f * (n - 1)
		var/a = clamp(round(pos), 1, n)
		var/b = clamp(a + 1, 1, n)
		S.tc_bg.Follow(B.BackdropStop(a), B.BackdropStop(b), pos - a)

/datum/gameui_screen/technology/proc/DragEnd(client/C, datum/gameui_state/S)
	var/datum/gameui_board/B = S.tc_board
	var/from = B.focus
	var/sec = B.DragEnd()
	if(!sec)
		return
	S.tc_bg.Slide(B.BackdropStop(sec))
	if(sec != from)
		var/n = SectionNode(S, sec)
		S.tc_sel = n
		S.tc_sec_sel["[sec]"] = n
	Refresh(C, S)
	TreeLooks(C, S, GAMEUI_BOARD_FADE_TIME)
	DetailLooks(C, S)

/datum/gameui_screen/technology/proc/BigButtonMouse(client/C, datum/gameui_state/S, act)
	var/list/s = S.tc_states[S.tc_sel]
	var/ready = s && s[1] == "ready"
	switch(act)
		if("hover")
			if(ready && !S.tc_bb_hover)
				S.tc_bb_hover = 1
				DetailLooks(C, S)
		if("down")
			if(ready)
				PressBig(S, 1)
		if("click")
			PressBig(S, 0)
			TryResearch(C, S, 1)

/datum/gameui_screen/technology/proc/PressBig(datum/gameui_state/S, down)
	var/d = S.Scaled(3)
	for(var/obj/gameui_bkid/K in S.tc_det.KidsOf("d:bb"))
		if(down)
			animate(K, transform = matrix(1, 0, 0, 0, 1, -d), time = 0)
			if(K == S.tc_det.KidsOf("d:bb")[1])
				K.color = list(0.86, 0, 0, 0, 0.86, 0, 0, 0, 0.86)
		else
			animate(K, transform = null, color = K.want_color, time = 1.2, easing = BACK_EASING | EASE_OUT)

/datum/gameui_screen/technology/proc/DenyBig(datum/gameui_state/S)
	var/list/sw = list(8, -5, 2)
	for(var/obj/gameui_bkid/K in S.tc_det.KidsOf("d:bb"))
		animate(K, transform = matrix(1, 0, S.Scaled(sw[1]), 0, 1, 0), color = list(0.7, 0, 0, 0, 0.7, 0, 0, 0, 0.7), time = 0.45, easing = QUAD_EASING | EASE_OUT)
		for(var/i = 2 to sw.len)
			animate(transform = matrix(1, 0, S.Scaled(sw[i]), 0, 1, 0), time = 0.45, easing = SINE_EASING)
		animate(transform = null, color = K.want_color, time = 0.45, easing = QUAD_EASING | EASE_OUT)

/datum/gameui_screen/technology/proc/LockPulse(datum/gameui_state/S, n)
	var/list/nd = Nodes(S)[n]
	for(var/obj/gameui_bkid/K in S.tc_board.KidsOf("n:[n]"))
		if(K.eid == nd["lock"])
			animate(K, transform = matrix(1.15, 0, 0, 0, 1.15, 0), time = 0.8, easing = BACK_EASING | EASE_OUT)
			animate(transform = null, time = 0.8, easing = CUBIC_EASING | EASE_OUT)

/datum/gameui_screen/technology/proc/TryResearch(client/C, datum/gameui_state/S, from_mouse = 0)
	if(S.tc_busy || S.tc_card || S.PopupOpen())
		return
	var/mob/M = C.mob
	var/n = S.tc_sel
	var/knowledgePaths/tech/t = GameUITechNode(n)
	var/rp = M.GameUITechRP()
	var/st = M.GameUITechState(t, rp, M.LifeRank("Technology"), M.GameUITechLearned())
	if(st != "ready")
		DenyBig(S)
		if(st == "locked" || st == "rank")
			LockPulse(S, n)
		return
	var/cost = M.TechNodeCost(t)
	if(!from_mouse)
		PressBig(S, 1)
	S.tc_busy = 1
	spawn(2)
		PressBig(S, 0)
	spawn(3)
		S.tc_busy = 0
		if(!S.open || S.screen != src)
			return
		S.tc_hints_over = "tree_pop"
		Refresh(C, S)
		var/list/el = BD(S)["nodes"][n]
		var/datum/gameui_layer/L = S.tc_board
		var/list/at = L.ElAt(el["popicon"])
		S.Popup(list("name" = n, "icon" = at ? list(GameUIArt(at[1]), null) : null, "lines" = list("Research this technology?", "It cannot be refunded."),
			"caption" = "Reward Points", "before" = Commas(rp), "after" = Commas(rp - cost), "no" = "Cancel", "yes" = "Research", "focus" = "yes",
			"target" = src, "proc" = "ResearchAnswer", "node" = n, "icon_k" = 1))
		DetailLooks(C, S)

/datum/gameui_screen/technology/proc/ResearchAnswer(datum/gameui_state/S, yes, list/req)
	var/client/C = S.C
	S.tc_hints_over = null
	if(!C || !S.open || S.screen != src)
		return
	if(!yes)
		Refresh(C, S)
		DetailLooks(C, S)
		return
	var/mob/M = C.mob
	var/n = req["node"]
	var/knowledgePaths/tech/t = GameUITechNode(n)
	var/before = M.GameUITechRP()
	if(!t || !M.BuyTechNode(t))
		Refresh(C, S)
		DetailLooks(C, S)
		return
	var/after = M.GameUITechRP()
	S.tc_card = n
	S.tc_card_rp = Commas(after)
	S.tc_busy = 1
	S.tc_rp_shown = before
	Refresh(C, S, Kinds(list("card" = list("cout", "cin", "cin"))))
	CardBeats(C, S, before, after)

/datum/gameui_screen/technology/proc/CardBeats(client/C, datum/gameui_state/S, before, after)
	for(var/id in list("cd:title", "cd:cap", "cd:rp", "cd:btn", "cd:focus"))
		var/atom/movable/gameui_piece/P = S.FirstOf(id)
		if(P)
			animate(P)
			P.alpha = 0
	var/list/delays = list("cd:title" = 0, "cd:cap" = 3.2, "cd:rp" = 3.2, "cd:btn" = 4.6, "cd:focus" = 4.6)
	for(var/id in delays)
		var/atom/movable/gameui_piece/P = S.FirstOf(id)
		if(P)
			animate(P, alpha = P.rest_alpha, time = 1.6, delay = delays[id], easing = CUBIC_EASING | EASE_OUT)
	var/list/kids = S.tc_cardl.KidsOf("c:node")
	for(var/i = 1 to kids.len)
		var/obj/gameui_bkid/K = kids[i]
		animate(K)
		K.alpha = 0
		if(i == 1)
			K.transform = matrix(1.12, 0, 0, 0, 1.12, 0)
			animate(K, alpha = 255, color = list(1.6, 0, 0, 0, 1.6, 0, 0, 0, 1.6), time = 0, delay = 1)
			animate(transform = null, color = K.want_color, time = 2.6, easing = BACK_EASING | EASE_OUT)
		else
			animate(K, alpha = 255, time = 1.6, delay = 2, easing = CUBIC_EASING | EASE_OUT)
	spawn(3.2)
		CountPlate(C, S, before, after)
	spawn(TECH_CARD_ACCEPT)
		S.tc_busy = 0

/datum/gameui_screen/technology/proc/CountPlate(client/C, datum/gameui_state/S, before, after)
	if(before == after)
		S.tc_rp_shown = null
		return
	for(var/i = 1 to 4)
		if(!S.open || S.screen != src)
			break
		var/f = 1 - (1 - i / 4) ** 3
		S.tc_rp_shown = round(before + (after - before) * f, 1)
		var/atom/movable/gameui_piece/T = S.FirstOf("sh:rp")
		if(T)
			S.data["rp"] = Commas(S.tc_rp_shown)
			S.SetText(T, S.data["rp"])
		sleep(0.4)
	S.tc_rp_shown = null

/datum/gameui_screen/technology/proc/CardDone(client/C, datum/gameui_state/S)
	if(!S.tc_card || S.tc_busy)
		return
	var/n = S.tc_card
	S.tc_card = null
	S.tc_rp_shown = null
	S.tc_cardl.Clear()
	Refresh(C, S, Kinds(list("card" = list("cout", "cin", "cin"))))
	TreeLooks(C, S, 1.8)
	DetailLooks(C, S)
	var/list/kids = S.tc_board.KidsOf("n:[n]")
	if(kids.len)
		var/obj/gameui_bkid/A = kids[1]
		animate(A, transform = matrix(1.12, 0, 0, 0, 1.12, 0), color = list(1.6, 0, 0, 0, 1.6, 0, 0, 0, 1.6), time = 0)
		animate(transform = null, color = A.want_color, time = 2.6, easing = BACK_EASING | EASE_OUT)

/datum/gameui_screen/technology/proc/ShowInTree(client/C, datum/gameui_state/S, node)
	var/list/nodes = Nodes(S)
	if(!node || !nodes[node])
		return
	GoPage(C, S, "tree")
	spawn(2)
		if(S.open && S.screen == src)
			SelectNode(C, S, node, "craft")

/datum/gameui_screen/technology/proc/Pick(client/C, datum/gameui_state/S, n)
	var/total = S.tc_rows.len
	if(!total)
		return
	n = clamp(n, 1, total)
	if(n == S.tc_pick)
		return
	var/full = S.doc["tech"]["craft_rows"]
	S.tc_pick = n
	S.tc_runs = 1
	var/scrolled = 0
	if(n - 1 < S.tc_top)
		S.tc_top = n - 1
		scrolled = 1
	else if(n - 1 > S.tc_top + full - 1)
		S.tc_top = n - full
		scrolled = 1
	var/row = n - S.tc_top - 1
	S.FocusOn("rc_f", row)
	if(scrolled)
		S.sel["rc"] = row
		S.vis["rc"] = row
		Refresh(C, S)
	else
		S.SelectNow("rc", row)
		Refresh(C, S)

/datum/gameui_screen/technology/proc/Scroll(client/C, datum/gameui_state/S, d)
	var/full = S.doc["tech"]["craft_rows"]
	var/n = S.tc_rows.len
	var/top = clamp(S.tc_top + d, 0, max(0, n - full))
	if(top == S.tc_top)
		return
	S.tc_top = top
	S.tc_pick = clamp(S.tc_pick, top + 1, top + full)
	var/row = S.tc_pick - top - 1
	S.sel["rc"] = row
	S.vis["rc"] = row
	S.FocusOn("rc_f", row)
	Refresh(C, S)

/datum/gameui_screen/technology/proc/Runs(client/C, datum/gameui_state/S, d)
	var/datum/craft_recipe/lifecraft/R = Picked(S)
	if(!R || !R.field_craft || R.Locked(C.mob))
		return
	var/most = max(1, Can(S, C.mob, R))
	var/r = clamp(S.tc_runs + d, 1, min(most, TECH_BATCH_MAX))
	if(r == S.tc_runs)
		return
	S.tc_runs = r
	Refresh(C, S)

/datum/gameui_screen/technology/proc/SetBench(client/C, datum/gameui_state/S, b)
	if(b == S.tc_bench)
		return
	S.tc_bench = b
	S.tc_pick = 1
	S.tc_top = 0
	S.tc_runs = 1
	LoadRows(C, S)
	S.SelectNow("bt", b - 1)
	S.sel["rc"] = 0
	S.vis["rc"] = 0
	S.FocusOn("rc_f", 0)
	Refresh(C, S)

/datum/gameui_screen/technology/proc/CraftAction(client/C, datum/gameui_state/S, from_mouse = 0)
	var/mob/M = C.mob
	var/datum/craft_recipe/lifecraft/R = Picked(S)
	if(!R || S.tc_busy)
		return
	if(R.Locked(M))
		if(R.knowledge_req && !(R.knowledge_req in M.GameUITechLearned()))
			ShowInTree(C, S, R.knowledge_req)
		else
			S.Deny("cb")
		return
	if(R.field_craft)
		var/can = Can(S, M, R)
		if(can < S.tc_runs || can < 1)
			S.Deny("cb")
			return
		if(!from_mouse)
			S.PressFx("cb", 1)
		S.tc_busy = 1
		spawn(2)
			S.PressFx("cb", 0)
		spawn(3)
			var/made = M.DoLifeFieldCraft(R, S.tc_runs)
			S.tc_busy = 0
			S.tc_can = list()
			S.tc_can_t = world.time
			S.tc_runs = 1
			if(!S.open || S.screen != src)
				return
			Refresh(C, S)
			if(made)
				FlashFrame(S)
		return
	var/obj/LifeSkills/Station/Workbench/W = C.GameUITechBench()
	if(!W)
		S.Deny("cb")
		return
	if(!from_mouse)
		S.PressFx("cb", 1)
	S.tc_busy = 1
	spawn(3)
		S.tc_busy = 0
		if(!S.open || S.screen != src)
			return
		Leave(S, 1)
		S.Close()
		if(C && C.mob && W && get_dist(C.mob, W) <= 1)
			C.LifeCraftCard(W, R)

/datum/gameui_screen/technology/proc/FlashFrame(datum/gameui_state/S)
	var/atom/movable/gameui_piece/P = S.FirstOf("cd2:frame2")
	if(P && P.shown == 1)
		animate(P, color = list(1.6, 0, 0, 0, 1.6, 0, 0, 0, 1.6), time = 0)
		animate(color = null, time = 1.6, easing = CUBIC_EASING | EASE_OUT)

/proc/GameUITechPad2(n)
	return (n < 10) ? "0[n]" : "[n]"
