/datum/gameui_state/var/sk_page = 1
/datum/gameui_state/var/sk_zone = "list"
/datum/gameui_state/var/sk_kind = 1
/datum/gameui_state/var/sk_cat = 1
/datum/gameui_state/var/list/sk_rows = list()
/datum/gameui_state/var/sk_pick = 1
/datum/gameui_state/var/sk_top = 0
/datum/gameui_state/var/list/aq_rows = list()
/datum/gameui_state/var/aq_pick = 0
/datum/gameui_state/var/aq_top = 0
/datum/gameui_state/var/sk_cursor = 0
/datum/gameui_state/var/list/sk_place
/datum/gameui_state/var/sk_learned = 0
/datum/gameui_state/var/list/sk_ln
/datum/gameui_state/var/sk_busy = 0
/datum/gameui_state/var/sk_hover_tok = 0
/datum/gameui_state/var/sk_dirty = 0
/datum/gameui_state/var/sk_start_page = 1
/datum/gameui_state/var/sk_mech_wait = 0
/datum/gameui_state/var/sk_rp_shown
/datum/gameui_state/var/sk_hints_over
/datum/gameui_state/var/list/sk_guide

/datum/gameui_screen/skills
	id = "skills"

/datum/gameui_screen/skills/proc/SK(datum/gameui_state/S)
	return S.doc["skills"]

/datum/gameui_screen/skills/proc/Kinds(datum/gameui_state/S)
	return SK(S)["kinds"]

/datum/gameui_screen/skills/proc/Cats(datum/gameui_state/S)
	return SK(S)["cats"]

/datum/gameui_screen/skills/proc/KindName(datum/gameui_state/S)
	var/list/k = Kinds(S)
	return k[clamp(S.sk_kind, 1, k.len)]

/datum/gameui_screen/skills/proc/CatName(datum/gameui_state/S)
	var/list/k = Cats(S)
	return k[clamp(S.sk_cat, 1, k.len)]

/datum/gameui_screen/skills/Prepare(client/C, datum/gameui_state/S)
	S.sk_page = clamp(S.sk_start_page, 1, 2)
	S.sk_start_page = 1
	S.sk_zone = "list"
	S.sk_kind = 1
	S.sk_pick = 1
	S.sk_top = 0
	S.sk_place = null
	S.sk_learned = 0
	S.sk_busy = 0
	S.sk_hints_over = null
	S.sk_rp_shown = null
	S.sk_dirty = 0
	if(C.mob)
		C.mob.GameUISeenInit()
	LoadRows(C, S)
	if(S.sk_page == 2)
		LoadAcquire(C, S)
	MarkSeen(C, S)
	SyncLists(C, S)

/client/proc/GameUISkillsOpen(page = 1)
	var/datum/gameui_state/S = GameUI()
	if(S.open && S.screen && S.screen.id == "skills")
		var/datum/gameui_screen/skills/K = S.screen
		K.GoPage(src, S, page)
		return
	S.sk_start_page = page
	if(S.open)
		S.Go("skills")
		return
	GameUICloseOldMenus()
	S.Open("skills")

/datum/gameui_screen/skills/Opened(client/C, datum/gameui_state/S)
	S.sk_dirty = 0

/datum/gameui_screen/skills/Closed(client/C, datum/gameui_state/S)
	if(S.popup && S.popup.open)
		S.popup.PopDismiss()
	FlushOnLeave(C, S)

/datum/gameui_screen/skills/proc/FlushOnLeave(client/C, datum/gameui_state/S)
	set waitfor = 0
	if(!C)
		return
	var/mech = C.mob && C.mob.mech_loadout
	if(!S.sk_dirty && !mech)
		return
	var/dirty = S.sk_dirty
	S.sk_dirty = 0
	if(mech)
		if(S.sk_mech_wait)
			return
		S.sk_mech_wait = 1
	while(C && S.open)
		sleep(2)
	S.sk_mech_wait = 0
	if(!C)
		return
	if(C.mob && C.mob.mech_loadout)
		C.mob.MechLoadoutClose()
	else if(dirty)
		C.RefreshHotbar()

/datum/gameui_screen/skills/proc/PopId(datum/gameui_state/S, atom/movable/gameui_piece/P, list/pop)
	if(P && P.shown == 1)
		S.Pop(P, pop)

/datum/gameui_screen/skills/KeyMap(client/C, datum/gameui_state/S, list/out)
	if(!C.mob)
		return
	for(var/i = 0 to 12)
		for(var/k in C.mob.GameUISlotRaw(i))
			if(!k)
				continue
			var/lk = lowertext(k)
			if(!out[lk])
				out[lk] = "SLOT[i]"

/datum/gameui_screen/skills/proc/LoadRows(client/C, datum/gameui_state/S)
	if(!C.mob)
		return
	S.sk_rows = C.mob.GameUIOwnedOf(KindName(S))
	S.sk_pick = clamp(S.sk_pick, 1, max(1, S.sk_rows.len))
	var/full = SK(S)["own_full"]
	S.sk_top = clamp(S.sk_top, 0, max(0, S.sk_rows.len - full))
	if(S.sk_pick - 1 < S.sk_top)
		S.sk_top = S.sk_pick - 1
	if(S.sk_pick - 1 > S.sk_top + full - 1)
		S.sk_top = S.sk_pick - full

/datum/gameui_screen/skills/proc/PickedSkill(datum/gameui_state/S)
	if(S.sk_pick >= 1 && S.sk_pick <= S.sk_rows.len)
		return S.sk_rows[S.sk_pick]
	return null

/datum/gameui_screen/skills/proc/ShownSkill(client/C, datum/gameui_state/S)
	if(S.sk_zone == "bar")
		return C.mob.GameUISlotSkill(S.sk_cursor)
	if(S.sk_zone == "place" && S.sk_place)
		return S.sk_place["skill"]
	return PickedSkill(S)

/datum/gameui_screen/skills/proc/MarkSeen(client/C, datum/gameui_state/S)
	var/obj/Skills/K = PickedSkill(S)
	if(K && C.mob && S.sk_page == 1)
		C.mob.GameUIMarkSkillSeen(K)

/datum/gameui_screen/skills/proc/SetSel(datum/gameui_state/S, lid, row)
	if(S.pieces.len && S.open && S.ListDoc(lid))
		S.SelectNow(lid, row)
	else
		S.sel[lid] = row
		S.vis[lid] = row

/datum/gameui_screen/skills/proc/SyncLists(client/C, datum/gameui_state/S)
	SetSel(S, "idx", S.sk_page - 1)
	SetSel(S, "kind", S.sk_kind - 1)
	SetSel(S, "cat", S.sk_cat - 1)
	for(var/lid in list("idx_f", "kind_f", "cat_f", "sk_f", "aq_f", "act_f", "buy_f", "slot_f"))
		S.sel[lid] = -1
		S.vis[lid] = -1
	SetSel(S, "act", -1)
	SetSel(S, "buy", 0)
	var/full = SK(S)["own_full"]
	var/slot = -1
	var/obj/Skills/K = ShownSkill(C, S)
	if(S.sk_zone == "bar")
		var/n = K ? S.sk_rows.Find(K) : 0
		if(n && n - 1 >= S.sk_top && n - 1 < S.sk_top + full)
			slot = n - 1 - S.sk_top
	else
		slot = S.sk_pick - 1 - S.sk_top
		if(slot < 0 || slot >= full || !S.sk_rows.len)
			slot = -1
	SetSel(S, "sk", slot)
	if(S.sk_zone == "list" && slot >= 0)
		S.sel["sk_f"] = slot
		S.vis["sk_f"] = slot
	var/af = SK(S)["acq_full"]
	var/arow = RowOfPick(S)
	if(arow >= af)
		arow = -1
	SetSel(S, "aq", arow)
	S.sel["aq_f"] = arow
	S.vis["aq_f"] = arow
	if(S.sk_zone == "bar")
		S.sel["slot_f"] = S.sk_cursor
		S.vis["slot_f"] = S.sk_cursor
	else if(S.sk_zone == "place" && S.sk_place)
		S.sel["slot_f"] = S.sk_place["to"]
		S.vis["slot_f"] = S.sk_place["to"]

/datum/gameui_screen/skills/LiveData(client/C)
	var/list/D = list()
	var/mob/M = C.mob
	var/datum/gameui_state/S = C.gameui
	if(!M || !S || !S.doc || !S.doc["skills"])
		return D
	D["page"] = (S.sk_page == 1) ? "owned" : "acquire"
	var/rp = 0
	try
		rp = round(M.GetRPPSpendable(), 1)
	catch
		rp = 0
	D["rp"] = Commas(isnull(S.sk_rp_shown) ? rp : S.sk_rp_shown)
	D["new_owned"] = M.GameUIAnyNewSkill() ? 1 : ""
	if(S.sk_page == 1)
		OwnedData(C, S, M, D)
	else
		AcquireData(C, S, M, D, rp)
	if(S.sk_learned && S.sk_ln)
		D["learned"] = 1
		D["ln_ic"] = S.sk_ln["icon"]
		D["ln_name"] = S.sk_ln["name"]
		if(S.sk_ln["before"])
			D["ln_before"] = S.sk_ln["before"]
			D["ln_arrow"] = "→"
			D["ln_after"] = S.sk_ln["after"]
		D["hints"] = "learned"
	if(S.sk_hints_over)
		D["hints"] = S.sk_hints_over
	HintData(C, S, D)
	return D

/datum/gameui_screen/skills/proc/OwnedData(client/C, datum/gameui_state/S, mob/M, list/D)
	var/list/kinds = Kinds(S)
	var/list/counts = M.GameUIKindCounts(kinds)
	for(var/i = 1 to kinds.len)
		var/k = kinds[i]
		var/n = GameUINum(counts[k], 0)
		D["kind[i - 1]_lbl"] = "[k] [Commas(n)]"
		if(i == S.sk_kind)
			D["kind[i - 1]"] = "cur"
		else
			D["kind[i - 1]"] = (n > 0 || k == "All") ? "idle" : "off"
	var/kind = KindName(S)
	D["sk_title"] = (kind == "All") ? "Skills" : kind
	D["sk_note"] = "[Commas(S.sk_rows.len)] owned"
	var/full = SK(S)["own_full"]
	var/list/row = SK(S)["row"]
	for(var/i = 0 to full - 1)
		var/n = S.sk_top + i + 1
		if(n > S.sk_rows.len)
			continue
		var/obj/Skills/K = S.sk_rows[n]
		D["sk[i]"] = 1
		D["sk[i]_ic"] = M.GameUIIconOf(K)
		D["sk[i]_n"] = "[K.name]"
		var/slot = M.GameUISlotOf(K)
		var/taken = 0
		if(slot >= 0)
			D["sk[i]_key"] = M.GameUISlotKey(slot)
			if(D["sk[i]_key"])
				taken = 14 + row["cap_box"]
		if(!taken && !M.GameUISkillSeen(K))
			D["sk[i]_new"] = 1
			taken = 13 + 60
		D["sk[i]_room"] = row["w"] - row["name_x"] - taken - 14
	if(S.sk_rows.len)
		D["sk_bar"] = 1
		D["sk_scroll"] = list(S.sk_top, S.sk_rows.len)
	if(!S.sk_rows.len)
		D["sk_empty"] = (counts["All"] > 0) ? "kind" : "all"
	var/obj/Skills/K = ShownSkill(C, S)
	if(K)
		var/n = S.sk_rows.Find(K)
		DetailData(C, S, M, D, K, n ? "[GameUIPad2(n)] / [GameUIPad2(S.sk_rows.len)]" : "")
	else
		D["d_none"] = 1
	ActData(C, S, M, D, K)
	BarData(C, S, M, D, K)
	if(S.sk_zone == "bar")
		D["hints"] = "bar"
	else if(S.sk_zone == "place")
		D["hints"] = "place"
	else
		D["hints"] = (counts["All"] > 0) ? "list" : "empty"

/proc/GameUIPad2(n)
	return (n < 10) ? "0[n]" : "[n]"

/datum/gameui_screen/skills/proc/ActData(client/C, datum/gameui_state/S, mob/M, list/D, obj/Skills/K)
	var/list/st = list("assign" = 0, "remove" = 0, "turn" = 0, "refund" = 0)
	var/turn = "turn_on"
	if(K)
		st["assign"] = 1
	if(K && M.GameUISlotOf(K) >= 0)
		st["remove"] = 1
	if(K && istype(K, /obj/Skills/Buffs) && IsMenuBuff(K))
		st["turn"] = 1
		if(M.BuffOn(K))
			turn = "turn_off"
	if(K && M.GameUIRefundable(K))
		st["refund"] = 1
	var/list/keys = list("assign", "remove", turn, "refund")
	var/list/on = list(st["assign"], st["remove"], st["turn"], st["refund"])
	for(var/i = 1 to 4)
		if(on[i])
			D["act[i - 1]"] = keys[i]
			D["act[i - 1]_hit"] = 1
		else
			D["act[i - 1]_off"] = keys[i]

/datum/gameui_screen/skills/proc/BarData(client/C, datum/gameui_state/S, mob/M, list/D, obj/Skills/K)
	var/mark = -1
	if(S.sk_zone == "list" && K)
		mark = M.GameUISlotOf(K)
	var/list/pl = S.sk_place
	var/target = (S.sk_zone == "place" && pl) ? pl["to"] : -1
	var/source = (S.sk_zone == "place" && pl) ? pl["from"] : -1
	for(var/i = 0 to 12)
		var/obj/Skills/Q = M.GameUISlotSkill(i)
		var/fade = 0
		if(i == target)
			Q = pl["skill"]
		else if(i == source)
			fade = 1
		var/cooling = (i != target) && M.GameUISlotCooling(Q)
		if(Q)
			D["sl[i]_ic"] = M.GameUIIconOf(Q)
			if(fade || cooling)
				D["sl[i]_fade"] = 0.3
		else
			D["sl[i]_open"] = 1
		if(i == target)
			D["sl[i]_tgt"] = 1
		var/key = M.GameUISlotKey(i)
		if(key)
			D["sl[i]_key"] = key
			var/light = (i == target) || (i == mark) || (S.sk_zone == "bar" && i == S.sk_cursor)
			D["sl[i]_capc"] = light ? "white" : (cooling ? "dim" : "dark")

/datum/gameui_screen/skills/proc/DetailData(client/C, datum/gameui_state/S, mob/M, list/D, obj/Skills/K, counter, tag = null)
	var/list/dt = SK(S)["detail"]
	D["d_on"] = 1
	D["d_count"] = counter
	D["d_ic"] = M.GameUIIconOf(K)
	var/room = dt["tw"]
	if(tag)
		D["d_tag"] = tag
		room -= S.GTextW(tag, "bold", S.PxFinal(16)) / S.geo["ss"] + 20
	D["d_room"] = room
	var/nm = "[K.name]"
	var/lead = 1
	if(S.GTextW(nm, "bold", S.PxFinal(30)) / S.geo["ss"] <= room)
		D["d_one"] = 1
		D["d_name"] = nm
	else
		lead = 2
		D["d_two"] = 1
		var/list/parts = S.WrapRef(nm, room, "bold", 26)
		D["d_name1"] = parts.len ? parts[1] : nm
		if(parts.len > 1)
			var/rest = jointext(parts.Copy(2), " ")
			D["d_name2"] = S.FitRef(rest, room, "bold", 26)
	D["d_lead[lead]"] = 1
	var/kindword
	var/need
	var/list/facts
	if(istype(K, /obj/Skills/Ougi))
		var/obj/Skills/Ougi/O = K
		kindword = "Ougi"
		need = O.OugiCategory
		facts = GameUIOugiFacts(O)
		GridData(S, D, "g", facts, dt["tech_rows"])
	else if(istype(K, /obj/Skills/Buffs))
		kindword = istype(K, /obj/Skills/Buffs/NuStyle) ? "Style" : "Buff"
		var/list/bl = GameUIBuffLines(K)
		var/list/lead_rows = istype(K, /obj/Skills/Buffs/NuStyle) ? list() : bl[1]
		for(var/r = 1 to min(3, lead_rows.len))
			var/list/f = lead_rows[r]
			D["d_b[r - 1]_l"] = f[1]
			D["d_b[r - 1]_v"] = f[2]
		var/list/pas = bl[2]
		if(pas.len)
			D["d_cap"] = istype(K, /obj/Skills/Buffs/NuStyle) ? "stage" : "pas"
			GridData(S, D, "p", pas, dt["buff_rows"])
	else
		kindword = gameui_sk_kind_word[SkillMenuType(K)]
		var/list/fn = GameUISkillFacts(K)
		facts = fn[1]
		need = fn[2]
		var/line = GameUISkillLine(K)
		if(line)
			var/list/ls = S.Balanced(line, dt["tw"], "reg", 24, 3)
			for(var/i = 1 to ls.len)
				D["d_l[i - 1]"] = ls[i]
		GridData(S, D, "g", facts, dt["tech_rows"])
	D["d_kind"] = need ? "[kindword]  /  [need]" : "[kindword]"

/datum/gameui_screen/skills/proc/GridData(datum/gameui_state/S, list/D, prefix, list/facts, rows)
	var/list/dt = SK(S)["detail"]
	var/dw = dt["w"]
	var/col = round((dw - dt["col_gap"]) / 2)
	var/r = 0
	var/c = 0
	for(var/list/f in facts)
		if(r >= rows)
			break
		var/lbl = f[1]
		var/val = f[2]
		if(FactFits(S, lbl, val, col))
			D["d_[prefix][r]_l[c]"] = lbl
			D["d_[prefix][r]_v[c]"] = val
			c++
			if(c == 2)
				c = 0
				r++
		else
			if(c)
				c = 0
				r++
			if(r >= rows)
				break
			D["d_[prefix][r]_l0"] = lbl
			D["d_[prefix][r]_vf"] = S.FitRef(val, dw - (length(lbl) ? S.GTextW(lbl, "reg", S.PxFinal(24)) / S.geo["ss"] + 16 : 0), "bold", 24)
			r++

/datum/gameui_screen/skills/proc/FactFits(datum/gameui_state/S, lbl, val, w)
	var/ss = S.geo["ss"]
	return (S.GTextW(lbl, "reg", S.PxFinal(24)) + S.GTextW(val, "bold", S.PxFinal(24))) / ss + 16 <= w

/datum/gameui_state/proc/PxFinal(px)
	return (geo["ss"] == 1) ? px : max(1, GameUIRoundHalfEven(px * geo["ss"]))

/datum/gameui_state/proc/WidthRef(t, role, px)
	return GTextW(t, role, PxFinal(px)) / geo["ss"]

/datum/gameui_state/proc/WrapRef(t, w, role, px)
	var/list/out = list()
	var/cur = ""
	for(var/word in splittext(t, " "))
		var/next = length(cur) ? "[cur] [word]" : word
		if(length(cur) && WidthRef(next, role, px) > w)
			out += cur
			cur = word
		else
			cur = next
	if(length(cur))
		out += cur
	return out

/datum/gameui_state/proc/FitRef(t, w, role, px)
	if(WidthRef(t, role, px) <= w)
		return t
	while(length(t) > 1 && WidthRef("[t]...", role, px) > w)
		t = copytext(t, 1, length(t))
	return "[t]..."

/datum/gameui_state/proc/Balanced(t, w, role, px, lines)
	var/list/parts = WrapRef(t, w, role, px)
	if(parts.len > 1 && parts.len <= lines)
		var/lo = 1
		var/hi = w
		while(lo < hi)
			var/mid = round((lo + hi) / 2)
			if(WrapRef(t, mid, role, px).len <= parts.len)
				hi = mid
			else
				lo = mid + 1
		parts = WrapRef(t, lo, role, px)
	if(parts.len > lines)
		var/list/head = parts.Copy(1, lines)
		head += FitRef(jointext(parts.Copy(lines), " "), w, role, px)
		parts = head
	return parts

/datum/gameui_screen/skills/proc/AcquireData(client/C, datum/gameui_state/S, mob/M, list/D, rp)
	D["pot"] = "[round(M.Potential, 1)]"
	D["pot_status"] = "[M.PotentialStatus]"
	var/cat = CatName(S)
	D["aq_title"] = cat
	var/owned = 0
	for(var/list/r in S.aq_rows)
		if(r["owned"])
			owned++
	D["aq_note"] = "[Commas(owned)] owned"
	var/list/view = AcquireView(S)
	for(var/i = 0 to view.len - 1)
		var/n = view[i + 1]
		var/list/r = S.aq_rows[n]
		if(r["type"] == "head")
			D["aq[i]_head"] = r["label"]
			if(r["right"])
				D["aq[i]_hr"] = r["right"]
			continue
		D["aq[i]"] = r["lock"] ? "lock" : "row"
		D["aq[i]_on"] = 1
		D["aq[i]_ic"] = r["icon"]
		if(r["lock"])
			D["aq[i]_fade"] = 0.45
		if(r["indent"])
			D["aq[i]_ind"] = 1
			D["aq[i]_nx"] = r["name"]
		else
			D["aq[i]_n"] = r["name"]
		var/dim = r["owned"] || r["lock"] || r["poor"]
		D[dim ? "aq[i]_nd" : "aq[i]_nb"] = 1
		var/taken = 0
		if(r["lock"])
			D["aq[i]_lk"] = 1
			taken = S.WidthRef("Locked", "reg", 18) + 36
		else if(r["tag"])
			D["aq[i]_tag"] = r["tag"]
			taken = S.WidthRef(r["tag"], "bold", 16)
		else if(r["price"])
			D["aq[i]_price"] = r["price"]
			D[r["poor"] ? "aq[i]_pd" : "aq[i]_pn"] = 1
			taken = S.WidthRef(r["price"], "bold", 24)
		var/list/row = SK(S)["row"]
		D["aq[i]_room"] = row["w"] - row["name_x"] - 16 - taken - 16 - (r["indent"] ? 24 : 0)
	if(S.aq_rows.len)
		D["aq_bar"] = 1
		D["aq_scroll"] = list(S.aq_top, S.aq_rows.len)
	var/list/sel = (S.aq_pick >= 1 && S.aq_pick <= S.aq_rows.len) ? S.aq_rows[S.aq_pick] : null
	if(!sel || sel["type"] == "head")
		D["d_none"] = 1
		D["hints"] = "browse"
		return
	var/obj/Skills/T = AcquireTemplate(M, sel)
	var/count = 0
	var/nth = 0
	for(var/j = 1 to S.aq_rows.len)
		var/list/rr = S.aq_rows[j]
		if(rr["type"] != "head")
			count++
			if(j == S.aq_pick)
				nth = count
	if(T)
		DetailData(C, S, M, D, T, "[GameUIPad2(nth)] / [GameUIPad2(count)]", sel["tier"] ? "Tier [sel["tier"]]" : null)
		if(sel["style"])
			D["d_kind"] = sel["style_sub"]
	else
		D["d_none"] = 1
	BuyData(C, S, M, D, sel, rp)

/datum/gameui_screen/skills/proc/AcquireView(datum/gameui_state/S)
	var/af = SK(S)["acq_full"]
	var/list/out = list()
	var/first = S.aq_top + 1
	if(first > 1 && first <= S.aq_rows.len)
		var/list/fr = S.aq_rows[first]
		if(fr["type"] != "head")
			for(var/j = first - 1 to 1 step -1)
				var/list/hr = S.aq_rows[j]
				if(hr["type"] == "head")
					out += j
					break
	for(var/j = first to S.aq_rows.len)
		if(out.len >= af)
			break
		out += j
	while(out.len)
		var/list/last = S.aq_rows[out[out.len]]
		if(last["type"] != "head")
			break
		out.len--
	return out

/datum/gameui_screen/skills/proc/RowOfPick(datum/gameui_state/S)
	var/list/view = AcquireView(S)
	var/n = view.Find(S.aq_pick)
	return n ? n - 1 : -1

/datum/gameui_screen/skills/proc/AcquireTemplate(mob/M, list/r)
	var/datum/aqentry/E = r["entry"]
	if(!E || !E.path)
		return null
	var/p = text2path("[E.path]")
	if(!p)
		return null
	var/obj/Skills/own = locate(p) in M
	return own ? own : AqTemplate(E.path)

/datum/gameui_screen/skills/proc/BuyData(client/C, datum/gameui_state/S, mob/M, list/D, list/r, rp)
	var/datum/aqentry/E = r["entry"]
	D["buy_on"] = 1
	D["buy_hit"] = 0
	if(r["style"])
		D["buy_cap"] = "style"
		D["buy_val"] = r["style_name"]
		D["buy_ink"] = "navy"
		BuyParts(D, list(list(r["style_line"], "reg_soft")))
		D["buy_btn"] = "off_Locked"
		D["hints"] = "browse_live"
		S.sk_guide = r["reason"]
		return
	var/cost = E ? E.cost : 0
	var/price = r["pick"] ? "Pick" : (cost ? Commas(cost) : "Free")
	D["buy_cap"] = "rp"
	D["buy_val"] = price
	if(r["owned"])
		D["buy_ink"] = "soft"
		BuyParts(D, list(list("In your Owned list", "reg_soft")))
		D["buy_btn"] = "off_Owned"
		D["hints"] = "browse"
		return
	if(r["lock"] || (E && !E.can_buy && !E.can_pick))
		D["buy_ink"] = "soft"
		D["buy_btn"] = "off_Locked"
		D["hints"] = E && E.lock_reason ? "browse_live" : "browse"
		S.sk_guide = E ? GameUIStripTags(E.lock_reason) : null
		return
	if(r["pick"])
		D["buy_cap"] = null
		D["buy_val"] = "Free"
		D["buy_ink"] = "navy"
		BuyParts(D, list(list("Uses a Tier [r["pick_tier"]] pick", "reg_soft")))
		D["buy_btn"] = "on_Pick"
		D["buy_hit"] = 1
		D["hints"] = "shop_pick"
		return
	var/after = rp - cost
	if(after < 0)
		D["buy_ink"] = "soft"
		BuyParts(D, list(list("You have", "reg_soft"), list(Commas(rp), "bold_navy"), list("·", "reg_soft"), list("Need [Commas(-after)] more", "bold_navy")),
			list(10, 10, 10, 0))
		D["buy_btn"] = "off_Learn"
		D["hints"] = "browse"
		return
	D["buy_ink"] = "navy"
	BuyParts(D, list(list(Commas(rp), "bold_soft"), list("→", "hint_soft"), list(Commas(after), "bold_navy"), list("left", "reg_soft")), list(14, 14, 10, 0))
	D["buy_btn"] = "on_Learn"
	D["buy_hit"] = 1
	D["hints"] = "shop"

/datum/gameui_screen/skills/proc/BuyParts(list/D, list/parts, list/gaps)
	for(var/j = 1 to parts.len)
		var/list/p = parts[j]
		D["buy_p[j - 1]_[p[2]]"] = p[1]
		D["buy_g[j - 1]"] = gaps ? gaps[j] : 0

/datum/gameui_screen/skills/proc/HintData(client/C, datum/gameui_state/S, list/D)
	var/h = D["hints"]
	var/list/info = SK(S)["hint_sets"][h]
	if(!info || !info["live"])
		S.sk_guide = null
		return
	var/g = null
	if(h == "place")
		g = PlaceAsk(C, S)
	else
		g = S.sk_guide
	if(!g && h == "browse_live")
		D["hints"] = "browse"
		return
	if(!g && h == "shop_live")
		D["hints"] = "shop"
		return
	if(g)
		D["guide"] = g
		D["guide_live"] = 1

/datum/gameui_screen/skills/proc/PlaceAsk(client/C, datum/gameui_state/S)
	var/list/pl = S.sk_place
	if(!pl)
		return null
	var/obj/Skills/K = pl["skill"]
	var/obj/Skills/there = C.mob.GameUISlotSkill(pl["to"])
	if(there == K)
		return "Keep [K.name] in this slot?"
	if(there && pl["from"] >= 0)
		return "Swap [K.name] with [there.name]?"
	if(there)
		return "Replace [there.name] with [K.name]?"
	return "Put [K.name] in this slot?"

/datum/gameui_screen/skills/proc/LoadAcquire(client/C, datum/gameui_state/S)
	var/mob/M = C.mob
	var/rp = 0
	try
		rp = M.GetRPPSpendable()
	catch
		rp = 0
	var/list/out = list()
	var/cat = CatName(S)
	var/tier = 0
	for(var/datum/aqentry/E in C.GameUIAcquireEntries(cat))
		switch(E.kind)
			if("note", "recipe")
				continue
			if("header")
				var/list/hh = GameUIAqHead(E)
				out += list(list("type" = "head", "label" = hh[2] ? "[hh[1]] Picks" : hh[1], "right" = hh[2]))
				tier = text2num(copytext(hh[1], 6))
				continue
		var/list/r = list("type" = "row", "entry" = E, "name" = GameUIAqName(E))
		var/obj/Skills/T = E.path ? AqTemplate(E.path) : null
		r["icon"] = T ? M.GameUIIconOf(T) : null
		if(tier && cat != "Styles" && cat != "Ougi")
			r["tier"] = tier
		if(E.kind == "sigpart")
			r["indent"] = 1
		var/right = E.right
		if(right == "OWNED")
			r["owned"] = 1
			r["tag"] = "Owned"
		else if(right == "PICKED")
			r["owned"] = 1
			r["tag"] = "Picked"
		else if(right == "LOCKED")
			r["lock"] = 1
		else if(right == "PICK")
			r["pick"] = 1
			r["price"] = "Pick"
			r["pick_tier"] = E.pick_tier
		else if(findtext(right, "POT ") == 1)
			r["price"] = "Potential [copytext(right, 5)]"
			r["poor"] = 1
		else if(findtext(right, "Stage ") == 1)
			r["owned"] = 1
			r["tag"] = right
		else if(E.kind == "sig")
			r["lock"] = 1
		else if(E.kind != "sigpart")
			r["price"] = E.cost ? Commas(E.cost) : "Free"
			if(E.cost > rp)
				r["poor"] = 1
		if(E.kind == "style" && M.GameUIChosenStyle())
			r["style"] = 1
			var/obj/Skills/Buffs/NuStyle/own = text2path(E.path) ? (locate(text2path(E.path)) in M) : null
			var/obj/Skills/Buffs/NuStyle/chosen = M.GameUIChosenStyle()
			if(istype(T, /obj/Skills/Buffs/NuStyle))
				var/obj/Skills/Buffs/NuStyle/TS = T
				r["style_sub"] = "[GameUIStyleFamily(TS)] Style  /  [TS.StageCount()] Stages"
			if(chosen)
				r["style_name"] = "[chosen.name]"
				var/nxt = chosen.StageNextPotential(M)
				r["style_line"] = "Stage [chosen.StyleStage(M)] of [chosen.StageCount()][nxt ? ", next at Potential [nxt]" : ""]"
			r["reason"] = own ? null : GameUIStripTags(E.lock_reason)
		out += list(r)
	S.aq_rows = out
	if(S.aq_pick < 1 || S.aq_pick > out.len || out[S.aq_pick]["type"] == "head")
		S.aq_pick = 0
		for(var/j = 1 to out.len)
			var/list/rr = out[j]
			if(rr["type"] != "head")
				S.aq_pick = j
				break
	S.aq_top = 0
	AqScrollTo(S)

/proc/GameUIStyleFamily(obj/Skills/Buffs/NuStyle/S)
	return AqStyleCategoryName(AqStyleCategory(S))

/datum/gameui_screen/skills/proc/AqScrollTo(datum/gameui_state/S)
	var/af = SK(S)["acq_full"]
	var/n = S.aq_rows.len
	S.aq_top = clamp(S.aq_top, 0, max(0, n - af))
	if(S.aq_pick - 1 < S.aq_top)
		S.aq_top = max(0, S.aq_pick - 2)
	while(RowOfPick(S) < 0 && S.aq_top < n)
		S.aq_top++

/datum/gameui_screen/skills/AfterLive(client/C, datum/gameui_state/S, changed)
	PlaceBuyParts(S)
	PlaceGuide(S)
	PlaceLearned(S)
	DragPointers(C, S)

var/global/list/gameui_drag_icons = list()

/proc/GameUIDragIcon(list/ic)
	if(!islist(ic) || !ic[1])
		return null
	var/key = "[ic[1]]|[ic[2]]"
	if(!gameui_drag_icons[key])
		gameui_drag_icons[key] = icon(ic[1], ic[2])
	return gameui_drag_icons[key]

/datum/gameui_screen/skills/proc/DragPointers(client/C, datum/gameui_state/S)
	for(var/atom/movable/gameui_piece/P in S.pieces)
		if(P.role != "hit")
			continue
		if(P.lid == "sk_f")
			P.mouse_drag_pointer = GameUIDragIcon(S.data["sk[P.row]_ic"])
		else if(P.lid == "slot_f")
			P.mouse_drag_pointer = GameUIDragIcon(S.data["sl[P.row]_ic"])

/datum/gameui_screen/skills/proc/PlaceBuyParts(datum/gameui_state/S)
	if(S.data["page"] != "acquire")
		return
	var/list/B = SK(S)["buy"]
	var/list/parts = list()
	var/total = 0
	for(var/j = 0 to B["parts"] - 1)
		for(var/st in B["styles"])
			var/atom/movable/gameui_piece/T = S.FirstOf("buy:p[j]_[st]")
			var/t = S.data["buy_p[j]_[st]"]
			if(T && t && !T.hidden)
				var/role = (st == "reg_soft") ? "reg" : ((st == "hint_soft") ? "hint" : "bold")
				var/w = S.WidthRef(t, role, 24)
				parts += list(list(T, w, GameUINum(S.data["buy_g[j]"], 0)))
				total += w + GameUINum(S.data["buy_g[j]"], 0)
	var/x = B["cx"] - total / 2
	var/ss = S.geo["ss"]
	for(var/list/p in parts)
		var/atom/movable/gameui_piece/T = p[1]
		T.fx = round((GameUIRoundHalfEven(x) + S.DX(T.it["anchor"])) * ss + 0.5)
		T.icx = T.fx + T.fw / 2
		S.Place(T)
		x += p[2] + p[3]

/datum/gameui_screen/skills/proc/PlaceGuide(datum/gameui_state/S)
	var/atom/movable/gameui_piece/T = S.FirstOf("hint:guide")
	if(!T || T.hidden || !S.data["guide_live"])
		return
	var/list/H = SK(S)["hints"]
	var/list/info = SK(S)["hint_sets"][S.data["hints"]]
	if(!info)
		return
	var/ss = S.geo["ss"]
	var/set_name = S.geo["set"]
	var/first = info["first"][set_name]
	var/list/A = SK(S)["art"][set_name]
	var/dx = S.DX("RB")
	var/dy = S.DY("RB")
	var/w = S.WidthRef(S.data["guide"], "reg", 24)
	var/gx = GameUIRoundHalfEven(first - H["gap"] - w)
	var/list/MK = A["hint_mark"]
	var/kg = GameUIRoundHalfEven(H["kg"] * ss)
	var/list/LS = H["lsb"] ? H["lsb"][set_name] : null
	var/first_ch = copytext(S.data["guide"], 1, 2)
	var/lsb = (LS && !isnull(LS[first_ch])) ? LS[first_ch] : 0
	var/mx = GameUIRoundHalfEven(((gx + dx) * ss + lsb - kg - MK["c1"]) / ss - dx)
	var/mleft = (ss == 1) ? mx + dx : GameUIRoundHalfEven((mx + dx) * ss)
	T.fx = mleft + MK["c1"] + kg - lsb
	T.icx = T.fx + T.fw / 2
	S.Place(T)
	var/atom/movable/gameui_piece/MP = S.FirstOf("hint:mark")
	if(MP)
		S.ScrArtAt(MP, MK["art"], mleft, S.RefFinal(H["cy"] + dy - round(MK["ref_h"] / 2)))
	var/band_x = min(H["band_at"][1], mx - H["pad"])
	var/list/HB = A["hint_band"]
	var/right_ref = H["band_at"][1] + HB["ref_w"]
	var/wf = round((right_ref - band_x) * ss + 0.5)
	var/atom/movable/gameui_piece/BP = S.FirstOf("hint:band")
	if(BP)
		BP.icon = GameUIHintBand(HB, wf)
		BP.icon_state = null
		BP.fx = S.RefFinal(right_ref + dx) - wf
		BP.fy = S.RefFinal(H["band_at"][2] + dy)
		BP.fw = wf
		BP.fh = HB["h"]
		BP.icx = BP.fx + wf / 2
		BP.icy = BP.fy + BP.fh / 2
		S.Place(BP)

/proc/GameUIHintBand(list/HB, w)
	var/key = "hintband:[HB["art"]]:[w]"
	if(gameui_built[key])
		return gameui_built[key]
	var/icon/srcicon = icon(GameUIArt(HB["art"]))
	var/W = HB["w"]
	var/H = HB["h"]
	var/flat = HB["flat"]
	var/more = w - W
	if(more <= 0)
		gameui_built[key] = GameUIArt(HB["art"])
		return gameui_built[key]
	var/icon/out = GameUICanvas(w, H)
	var/icon/L = icon(srcicon)
	L.Crop(1, 1, flat, H)
	out.Blend(L, ICON_OVERLAY, 1, 1)
	var/icon/Mi = icon(srcicon)
	Mi.Crop(flat + 1, 1, flat + 1, H)
	Mi.Scale(more, H)
	out.Blend(Mi, ICON_OVERLAY, flat + 1, 1)
	var/icon/R = icon(srcicon)
	R.Crop(flat + 1, 1, W, H)
	out.Blend(R, ICON_OVERLAY, flat + more + 1, 1)
	gameui_built[key] = fcopy_rsc(out)
	return gameui_built[key]

/datum/gameui_screen/skills/proc/PlaceLearned(datum/gameui_state/S)
	if(!S.data["learned"])
		return
	var/list/L = SK(S)["learned"]
	var/list/A = SK(S)["art"][S.geo["set"]]["learn_cap"]
	var/ss = S.geo["ss"]
	var/dx = S.DX("CC")
	var/dy = S.DY("CC")
	var/list/seq = list()
	var/atom/movable/gameui_piece/CP = S.FirstOf("ln:cap")
	var/has_pts = !isnull(S.data["ln_before"])
	if(CP)
		if(has_pts)
			seq += list(list(CP, A["w_ref"], 24))
		else
			CP.icon = null
	for(var/list/p in list(list("ln:before", "bold", 30, 18), list("ln:arrow", "hint", 24, 18), list("ln:after", "bold", 30, 0)))
		var/atom/movable/gameui_piece/T = S.FirstOf(p[1])
		var/t = S.TextNow(T)
		if(T && t && !T.hidden)
			seq += list(list(T, S.WidthRef(t, p[2], p[3]), p[4]))
	var/total = 0
	for(var/list/q in seq)
		total += q[2] + q[3]
	var/x = 960 - total / 2
	for(var/list/q in seq)
		var/atom/movable/gameui_piece/T = q[1]
		if(T == CP)
			var/X = GameUIRoundHalfEven(x) + dx
			var/Y = L["yb"] + dy
			var/per = A["period"]
			var/kx = GameUIMod(X, per)
			var/ky = GameUIMod(Y, per)
			var/list/e = A["var"][ky * per + kx + 1]
			var/k = (per == 1) ? 1 : 4 / 3
			S.ScrArtAt(CP, e[1], round(e[2] + (X - (A["origin"] + kx)) * k + 0.5), round(e[3] + (Y - (A["origin"] + ky)) * k + 0.5))
		else
			T.fx = round((GameUIRoundHalfEven(x) + dx) * ss + 0.5)
			T.icx = T.fx + T.fw / 2
			S.Place(T)
		x += q[2] + q[3]

/datum/gameui_screen/skills/PartApply(client/C, datum/gameui_state/S, atom/movable/gameui_piece/P)
	var/list/it = P.it
	switch(it["sp"])
		if("icon")
			return S.ScrIcon(P)
		if("cap")
			var/list/cp = it["cap"]
			var/key = S.data[cp["bind"]]
			if(!key)
				return 0
			var/tone = cp["color"]
			var/dim = 0
			if(cp["color_bind"])
				var/c = S.data[cp["color_bind"]]
				tone = (c == "white") ? "white" : "dark"
				dim = (c == "dim")
			var/anchor = it["anchor"]
			var/x = (cp["align"] == "right") ? cp["right"] : cp["cx"]
			return S.KeyCapApply(P, key, tone, dim, x + S.DX(anchor), cp["y"] + S.DY(anchor), cp["align"], RowKeys(C, S))
		if("band")
			return S.ScrRowStrip(P, SK(S)["art"][S.geo["set"]]["band_col"], it["band"]["y"])
		if("learnband")
			return S.ScrRowStrip(P, SK(S)["art"][S.geo["set"]]["learn_col"], it["band"]["y"])
		if("veil")
			return S.ScrVeil(P)
		if("fill")
			var/list/f = it["fill"]
			var/y = S.RefFinal(f["y"] + S.DY(it["anchor"]))
			var/h = S.RefFinal(f["y"] + f["h"] + S.DY(it["anchor"])) - y
			return S.ScrFlat(P, 0, y, S.geo["FW"], h, f["rgb"])
		if("artat")
			return 1
		if("hintband", "hintmark")
			return 1
	return 0

/datum/gameui_screen/skills/proc/RowKeys(client/C, datum/gameui_state/S)
	var/list/out = list()
	for(var/i = 0 to 12)
		var/k = C.mob.GameUISlotKey(i)
		if(k)
			out += k
	return out

/datum/gameui_screen/skills/proc/Refresh(client/C, datum/gameui_state/S, list/refresh, list/kinds)
	SyncLists(C, S)
	if(!kinds)
		kinds = list("det" = list("sout", "sin", "sin"), "rows" = list("tout", "tin", "tin"), "tabs" = list("tout", "tin", "tin"), "acts" = list("tout", "tin", "tin"),
			"buy" = list("tout", "tin", "sin"), "slots" = list("tout", "tin", "tin"), "caps" = list("tout", "tin", "tin"), "list" = list("tout", "tin", "tin"),
			"hints" = list("hout", "hin", "hin"), "learned" = list("lout", "lin", "lin"))
	S.Transit(LiveData(C), kinds, refresh)
	ShowFocus(C, S)

/datum/gameui_screen/skills/proc/ShowFocus(client/C, datum/gameui_state/S)
	if(S.sk_page == 1 && S.sk_zone == "list" && S.sel["sk"] >= 0)
		S.FocusOn("sk_f", S.sel["sk"])
	else
		S.FocusOff("sk_f")
	if(S.sk_page == 2 && S.sel["aq"] >= 0)
		S.FocusOn("aq_f", S.sel["aq"])
	else
		S.FocusOff("aq_f")
	if(S.sk_page == 1 && S.sk_zone == "bar")
		S.FocusOn("slot_f", S.sk_cursor)
	else if(S.sk_page == 1 && S.sk_zone == "place" && S.sk_place)
		S.FocusOn("slot_f", S.sk_place["to"])
	else
		S.FocusOff("slot_f")

/datum/gameui_screen/skills/proc/HoverOff(client/C, datum/gameui_state/S)
	for(var/lid in list("idx_f", "kind_f", "cat_f", "act_f", "buy_f"))
		S.FocusOff(lid)
	ShowFocus(C, S)

/datum/gameui_screen/skills/proc/GoPage(client/C, datum/gameui_state/S, n)
	n = GameUIMod(n - 1, 2) + 1
	if(n == S.sk_page || S.sk_busy)
		return
	S.sk_page = n
	S.sk_zone = "list"
	S.sk_place = null
	if(n == 2)
		LoadAcquire(C, S)
	else
		LoadRows(C, S)
		MarkSeen(C, S)
	S.SelectNow("idx", n - 1)
	for(var/lid in list("idx_f", "kind_f", "cat_f", "act_f", "buy_f"))
		S.FocusOff(lid)
	var/list/kinds = list("spine" = list("pout", "pin", "pin"), "tabs" = list("pout", "pin", "pin"), "list" = list("pout", "pin", "pin"),
		"rows" = list("pout", "pin", "pin"), "detail" = list("pout", "pin", "pin"), "det" = list("pout", "pin", "pin"), "acts" = list("pout", "pin", "pin"),
		"buy" = list("pout", "pin", "pin"), "band" = list("out", "in", "in"), "bandlbl" = list("out", "in", "in"), "slots" = list("out", "in", "in"),
		"caps" = list("out", "in", "in"), "slotfocus" = list("pout", "pin", "pin"), "hints" = list("hout", "hin", "hin"))
	Refresh(C, S, null, kinds)
	S.Log("skills page [n]")

/datum/gameui_screen/skills/proc/SetKind(client/C, datum/gameui_state/S, k)
	var/list/kinds = Kinds(S)
	k = clamp(k, 1, kinds.len)
	if(k == S.sk_kind)
		return
	S.sk_kind = k
	S.sk_pick = 1
	S.sk_top = 0
	LoadRows(C, S)
	MarkSeen(C, S)
	S.SelectNow("kind", k - 1)
	Refresh(C, S, list("det"), list("det" = list("sout", "sin", "sin"), "rows" = list("pout", "pin", "pin"), "tabs" = list("tout", "tin", "tin"),
		"acts" = list("tout", "tin", "tin"), "slots" = list("tout", "tin", "tin"), "caps" = list("tout", "tin", "tin"), "list" = list("tout", "tin", "tin"),
		"hints" = list("hout", "hin", "hin")))

/datum/gameui_screen/skills/proc/StepKind(client/C, datum/gameui_state/S, d)
	var/list/kinds = Kinds(S)
	var/list/counts = C.mob.GameUIKindCounts(kinds)
	var/k = S.sk_kind
	for(var/i = 1 to kinds.len)
		k += d
		if(k < 1 || k > kinds.len)
			return
		if(GameUINum(counts[kinds[k]], 0) > 0 || kinds[k] == "All")
			SetKind(C, S, k)
			return

/datum/gameui_screen/skills/proc/SetCat(client/C, datum/gameui_state/S, k)
	var/list/cats = Cats(S)
	k = clamp(k, 1, cats.len)
	if(k == S.sk_cat)
		return
	S.sk_cat = k
	S.aq_pick = 0
	LoadAcquire(C, S)
	S.SelectNow("cat", k - 1)
	Refresh(C, S, list("det"), list("det" = list("sout", "sin", "sin"), "rows" = list("pout", "pin", "pin"), "tabs" = list("tout", "tin", "tin"),
		"buy" = list("tout", "tin", "sin"), "list" = list("tout", "tin", "tin"), "hints" = list("hout", "hin", "hin")))

/datum/gameui_screen/skills/proc/Pick(client/C, datum/gameui_state/S, n)
	if(!S.sk_rows.len)
		return 0
	n = clamp(n, 1, S.sk_rows.len)
	var/full = SK(S)["own_full"]
	var/top = S.sk_top
	if(n - 1 < top)
		top = n - 1
	if(n - 1 > top + full - 1)
		top = n - full
	var/same = (n == S.sk_pick)
	var/scrolled = (top != S.sk_top)
	S.sk_pick = n
	S.sk_top = top
	MarkSeen(C, S)
	var/slot = n - 1 - top
	if(scrolled)
		Refresh(C, S, same ? null : list("det"))
	else
		S.SelectNow("sk", slot)
		if(!same)
			Refresh(C, S, list("det"))
	return 1

/datum/gameui_screen/skills/proc/AqPickTo(client/C, datum/gameui_state/S, n, d)
	var/count = S.aq_rows.len
	while(n >= 1 && n <= count)
		var/list/r = S.aq_rows[n]
		if(r["type"] != "head")
			break
		n += d ? d : 1
	if(n < 1 || n > count)
		return 0
	var/same = (n == S.aq_pick)
	var/oldtop = S.aq_top
	S.aq_pick = n
	AqScrollTo(S)
	var/af = SK(S)["acq_full"]
	while(RowOfPick(S) > af - 1)
		S.aq_top++
	var/row = RowOfPick(S)
	if(S.aq_top != oldtop)
		Refresh(C, S, same ? null : list("det"))
	else
		S.SelectNow("aq", row)
		if(!same)
			Refresh(C, S, list("det"))
	return 1

/datum/gameui_screen/skills/proc/Scroll(client/C, datum/gameui_state/S, d)
	if(S.sk_page == 1)
		var/full = SK(S)["own_full"]
		var/top = clamp(S.sk_top + d, 0, max(0, S.sk_rows.len - full))
		if(top == S.sk_top)
			return
		S.sk_top = top
	else
		var/af = SK(S)["acq_full"]
		var/top = clamp(S.aq_top + d, 0, max(0, S.aq_rows.len - af))
		if(top == S.aq_top)
			return
		S.aq_top = top
	Refresh(C, S, null)

/datum/gameui_screen/skills/Key(client/C, datum/gameui_state/S, k)
	if(S.sk_busy)
		return 1
	if(S.sk_learned)
		if(k == "RETURN" || k == "ESCAPE")
			LearnedDone(C, S)
		return 1
	if(k == "PAGE_PREV" || k == "PAGE_NEXT")
		if(S.sk_zone == "place")
			return 1
		GoPage(C, S, S.sk_page + ((k == "PAGE_PREV") ? -1 : 1))
		return 1
	if(S.sk_page == 2)
		return AcquireKey(C, S, k)
	var/slotkey = (copytext(k, 1, 5) == "SLOT") ? text2num(copytext(k, 5)) : -1
	switch(S.sk_zone)
		if("list")
			switch(k)
				if("UP", "DOWN")
					if(S.sk_rows.len)
						Pick(C, S, S.sk_pick + ((k == "UP") ? -1 : 1))
				if("LEFT", "RIGHT")
					StepKind(C, S, (k == "LEFT") ? -1 : 1)
				if("RETURN")
					var/obj/Skills/K = PickedSkill(S)
					if(K)
						StartPlace(C, S, K, -1)
					else
						Shake(S, list("sk:hit0"))
				if("TAB")
					EnterBar(C, S)
				if("ESCAPE")
					FlushOnLeave(C, S)
					return 0
				else
					if(slotkey >= 0)
						var/obj/Skills/K = PickedSkill(S)
						if(K)
							DirectAssign(C, S, K, slotkey)
		if("bar")
			switch(k)
				if("LEFT", "RIGHT")
					MoveCursor(C, S, S.sk_cursor + ((k == "LEFT") ? -1 : 1))
				if("RETURN")
					var/obj/Skills/K = C.mob.GameUISlotSkill(S.sk_cursor)
					if(K && !C.mob.GameUISlotCooling(K))
						StartPlace(C, S, K, S.sk_cursor)
					else
						DenySlot(S, S.sk_cursor)
				if("CLEAR")
					ClearSlot(C, S, S.sk_cursor)
				if("TAB", "UP")
					LeaveBar(C, S)
				if("ESCAPE")
					FlushOnLeave(C, S)
					return 0
				else
					if(slotkey >= 0)
						MoveCursor(C, S, slotkey)
		if("place")
			switch(k)
				if("LEFT", "RIGHT")
					MoveTarget(C, S, S.sk_place["to"] + ((k == "LEFT") ? -1 : 1))
				if("RETURN")
					Place(C, S, S.sk_place["to"])
				if("ESCAPE")
					CancelPlace(C, S)
				else
					if(slotkey >= 0)
						Place(C, S, slotkey)
	return 1

/datum/gameui_screen/skills/proc/AcquireKey(client/C, datum/gameui_state/S, k)
	switch(k)
		if("UP")
			AqPickTo(C, S, S.aq_pick - 1, -1)
		if("DOWN")
			AqPickTo(C, S, S.aq_pick + 1, 1)
		if("LEFT", "RIGHT")
			SetCat(C, S, S.sk_cat + ((k == "LEFT") ? -1 : 1))
		if("RETURN")
			TryLearn(C, S)
		if("ESCAPE")
			FlushOnLeave(C, S)
			return 0
	return 1

/datum/gameui_screen/skills/proc/EnterBar(client/C, datum/gameui_state/S)
	var/obj/Skills/K = PickedSkill(S)
	var/slot = K ? C.mob.GameUISlotOf(K) : -1
	S.sk_cursor = (slot >= 0) ? slot : 0
	S.sk_zone = "bar"
	Refresh(C, S, list("det"))

/datum/gameui_screen/skills/proc/LeaveBar(client/C, datum/gameui_state/S)
	var/obj/Skills/K = C.mob.GameUISlotSkill(S.sk_cursor)
	S.sk_zone = "list"
	var/n = K ? S.sk_rows.Find(K) : 0
	if(n)
		S.sk_pick = n
		LoadRows(C, S)
	Refresh(C, S, list("det"))

/datum/gameui_screen/skills/proc/MoveCursor(client/C, datum/gameui_state/S, i)
	i = clamp(i, 0, 12)
	if(i == S.sk_cursor)
		return
	S.sk_cursor = i
	Refresh(C, S, list("det"))
	PopId(S, S.FirstOf("bar:g[i]"), S.ListDoc("slot_f")["timing"]["pop"])

/datum/gameui_screen/skills/proc/ValidTarget(obj/Skills/K, i)
	if(istype(K, /obj/Skills/Ougi))
		return i == 12
	return i >= 0 && i < 12

/datum/gameui_screen/skills/proc/StartPlace(client/C, datum/gameui_state/S, obj/Skills/K, from)
	var/to_slot
	if(istype(K, /obj/Skills/Ougi))
		to_slot = 12
	else
		to_slot = (from >= 0) ? from : C.mob.GameUISlotOf(K)
		if(to_slot < 0 || to_slot > 11)
			to_slot = 0
			for(var/i = 0 to 11)
				if(!C.mob.GameUISlotSkill(i))
					to_slot = i
					break
	if(from < 0)
		from = C.mob.GameUISlotOf(K)
		if(from == 12)
			from = -1
	S.sk_place = list("skill" = K, "from" = from, "to" = to_slot)
	S.sk_zone = "place"
	Refresh(C, S, null)
	PopId(S, S.FirstOf("bar:g[to_slot]"), S.ListDoc("slot_f")["timing"]["pop"])

/datum/gameui_screen/skills/proc/MoveTarget(client/C, datum/gameui_state/S, i)
	var/obj/Skills/K = S.sk_place["skill"]
	if(!ValidTarget(K, i))
		return
	S.sk_place["to"] = i
	Refresh(C, S, null)
	PopId(S, S.FirstOf("bar:g[i]"), S.ListDoc("slot_f")["timing"]["pop"])

/datum/gameui_screen/skills/proc/CancelPlace(client/C, datum/gameui_state/S)
	var/from = S.sk_place ? S.sk_place["from"] : -1
	var/frombar = S.sk_place && S.sk_place["from_bar"]
	S.sk_place = null
	if(frombar && from >= 0)
		S.sk_zone = "bar"
		S.sk_cursor = from
	else
		S.sk_zone = "list"
	Refresh(C, S, null)

/datum/gameui_screen/skills/proc/DenySlot(datum/gameui_state/S, i)
	var/list/pl = list()
	for(var/id in list("bar:ic[i]", "bar:o[i]", "bar:k[i]"))
		pl += S.PiecesOf(id)
	S.Shake(pl, list(8, -5, 2), 0.45)

/datum/gameui_screen/skills/proc/Shake(datum/gameui_state/S, list/ids)
	var/list/pl = list()
	for(var/id in ids)
		pl += S.PiecesOf(id)
	S.Shake(pl, list(8, -5, 2), 0.45)

/datum/gameui_screen/skills/proc/Place(client/C, datum/gameui_state/S, i)
	var/list/pl = S.sk_place
	if(!pl)
		return
	var/obj/Skills/K = pl["skill"]
	if(!ValidTarget(K, i))
		DenySlot(S, i)
		return
	if(!SetSlot(C, S, K, i, pl["from"]))
		DenySlot(S, i)
		return
	var/frombar = pl["from_bar"]
	S.sk_place = null
	if(frombar)
		S.sk_zone = "bar"
		S.sk_cursor = i
	else
		S.sk_zone = "list"
	Refresh(C, S, null)
	PopId(S, S.FirstOf("bar:ic[i]"), list("t" = 1.6, "from" = 1, "over" = 1, "flash" = 1.4))

/datum/gameui_screen/skills/proc/DirectAssign(client/C, datum/gameui_state/S, obj/Skills/K, i)
	if(!ValidTarget(K, i))
		DenySlot(S, i)
		return
	if(!SetSlot(C, S, K, i, C.mob.GameUISlotOf(K)))
		DenySlot(S, i)
		return
	Refresh(C, S, null)
	PopId(S, S.FirstOf("bar:g[i]"), S.ListDoc("slot_f")["timing"]["pop"])

/datum/gameui_screen/skills/proc/SetSlot(client/C, datum/gameui_state/S, obj/Skills/K, i, from)
	var/mob/M = C.mob
	if(!M || !K || !(K in M))
		return 0
	if(i == 12)
		if(!istype(K, /obj/Skills/Ougi))
			return 0
		if(M.OugiEquip(K))
			S.sk_dirty = 1
			C.GameUIHudSlots()
			return 1
		return 0
	var/obj/Skills/B = M.GameUISlotSkill(i)
	if(B == K)
		return 1
	if(M.GameUISlotCooling(B))
		return 0
	if(from >= 0 && from < 12)
		var/obj/Skills/F = M.GameUISlotSkill(from)
		if(F == K)
			if(M.GameUISlotCooling(K))
				return 0
			M.GameUISetSlot(from, B)
	else
		for(var/j = 0 to 11)
			if(M.GameUISlotSkill(j) == K)
				M.GameUISetSlot(j, null)
	M.GameUISetSlot(i, K)
	S.sk_dirty = 1
	C.GameUIHudSlots()
	return 1

/datum/gameui_screen/skills/proc/ClearSlot(client/C, datum/gameui_state/S, i)
	var/mob/M = C.mob
	var/obj/Skills/B = M.GameUISlotSkill(i)
	if(!B)
		DenySlot(S, i)
		return
	if(M.GameUISlotCooling(B) && i != 12)
		DenySlot(S, i)
		return
	if(i == 12)
		if(M.OugiLock)
			M << "You cannot change your Ougi during an Ougi."
			DenySlot(S, i)
			return
		M.EquippedOugi = null
		C.GameUIHudOugi()
	else
		M.GameUISetSlot(i, null)
	S.sk_dirty = 1
	C.GameUIHudSlots()
	Refresh(C, S, null)

/datum/gameui_screen/skills/proc/Action(client/C, datum/gameui_state/S, slot)
	var/mob/M = C.mob
	var/obj/Skills/K = ShownSkill(C, S)
	if(!K)
		return
	switch(slot)
		if(0)
			var/from = (S.sk_zone == "bar") ? S.sk_cursor : -1
			StartPlace(C, S, K, from)
			if(from >= 0 && S.sk_place)
				S.sk_place["from_bar"] = 1
		if(1)
			var/i = M.GameUISlotOf(K)
			if(i >= 0)
				ClearSlot(C, S, i)
		if(2)
			if(istype(K, /obj/Skills/Buffs) && IsMenuBuff(K))
				M.fireShortcut(K)
				spawn(2)
					if(S.open && S.screen == src)
						Refresh(C, S, null)
		if(3)
			if(M.GameUIRefundable(K))
				AskRefund(C, S, K)

/datum/gameui_screen/skills/proc/Press(client/C, datum/gameui_state/S, lid, slot, act_proc)
	S.SelectNow(lid, slot)
	S.PressFx(lid, 1)
	spawn(3)
		if(S.open)
			S.PressFx(lid, 0)
			if(lid == "act")
				S.SelectNow("act", -1)

/datum/gameui_screen/skills/proc/AskRefund(client/C, datum/gameui_state/S, obj/Skills/K)
	var/mob/M = C.mob
	var/v = M.RefundValue(K)
	var/rp = round(M.GetRPPSpendable(), 1)
	S.sk_hints_over = "popup_refund"
	Refresh(C, S, null)
	S.Popup(list("name" = "[K.name]", "icon" = M.GameUIIconOf(K), "lines" = list("Refund this technique?", "You can refund once", "every [glob.pot_between_refunds] Potential."),
		"caption" = "Reward Points", "before" = Commas(rp), "after" = Commas(rp + v), "no" = "Cancel", "yes" = "Refund", "focus" = "no",
		"target" = src, "proc" = "RefundAnswer", "skill" = K))

/datum/gameui_screen/skills/proc/RefundAnswer(datum/gameui_state/S, yes, list/r)
	var/client/C = S.C
	S.sk_hints_over = null
	if(!C || !S.open || S.screen != src)
		return
	var/obj/Skills/K = r["skill"]
	var/before = round(C.mob.GetRPPSpendable(), 1)
	if(yes && K && C.mob.GameUIRefundNamed(K))
		S.sk_dirty = 1
		C.GameUIHudSlots()
		LoadRows(C, S)
		var/after = round(C.mob.GetRPPSpendable(), 1)
		CountPlate(C, S, before, after)
	Refresh(C, S, null)

/datum/gameui_screen/skills/proc/TryLearn(client/C, datum/gameui_state/S)
	if(S.aq_pick < 1 || S.aq_pick > S.aq_rows.len)
		return
	var/list/r = S.aq_rows[S.aq_pick]
	var/datum/aqentry/E = r["entry"]
	if(!E || !(E.can_buy || E.can_pick) || r["owned"])
		Shake(S, list("buy:b_off_Learn", "buy:b_off_Locked", "buy:b_off_Owned", "buy:b_off_Pick"))
		if(r["lock"])
			LockPulse(S, RowOfPick(S))
		return
	var/mob/M = C.mob
	var/rp = round(M.GetRPPSpendable(), 1)
	if(E.can_buy && E.cost > rp)
		Shake(S, list("buy:b_off_Learn"))
		return
	S.SelectNow("buy", 0)
	S.PressFx("buy", 1)
	spawn(2)
		if(S.open)
			S.PressFx("buy", 0)
	var/obj/Skills/T = AcquireTemplate(M, r)
	var/list/req = list("name" = r["name"], "icon" = T ? M.GameUIIconOf(T) : null, "target" = src, "proc" = "LearnAnswer", "row" = r, "focus" = "yes")
	if(E.can_pick)
		req["lines"] = list("Use a Tier [E.pick_tier] pick?")
		req["yes"] = "Pick"
		S.sk_hints_over = "popup_pick"
	else
		req["lines"] = list("Learn this technique", E.cost ? "for [Commas(E.cost)] Reward Points?" : "for free?")
		req["caption"] = "Reward Points"
		req["before"] = Commas(rp)
		req["after"] = Commas(rp - E.cost)
		req["yes"] = "Learn"
		S.sk_hints_over = "popup_learn"
	Refresh(C, S, null)
	S.Popup(req)

/datum/gameui_screen/skills/proc/LearnAnswer(datum/gameui_state/S, yes, list/req)
	var/client/C = S.C
	S.sk_hints_over = null
	if(!C || !S.open || S.screen != src)
		return
	if(!yes)
		Refresh(C, S, null)
		return
	var/list/r = req["row"]
	var/datum/aqentry/E = r["entry"]
	var/mob/M = C.mob
	var/before = round(M.GetRPPSpendable(), 1)
	var/had = E.path ? (locate(text2path(E.path)) in M) : null
	if(E.can_pick)
		C.AqFinalizePick(E)
	else
		C.AqFinalizeBuy(E)
	var/obj/Skills/got = E.path ? (locate(text2path(E.path)) in M) : null
	if(!got || got == had)
		LoadAcquire(C, S)
		Refresh(C, S, null)
		return
	var/after = round(M.GetRPPSpendable(), 1)
	S.sk_ln = list("icon" = M.GameUIIconOf(got), "name" = "[got.name]")
	if(before != after)
		S.sk_ln["before"] = Commas(before)
		S.sk_ln["after"] = Commas(after)
	S.sk_rp_shown = before
	LoadAcquire(C, S)
	S.sk_learned = 1
	Refresh(C, S, null, list("learned" = list("lout", "lin", "lin"), "hints" = list("hout", "hin", "hin"), "det" = list("tout", "tin", "tin"),
		"rows" = list("tout", "tin", "tin"), "buy" = list("tout", "tin", "tin"), "list" = list("tout", "tin", "tin")))
	LearnedIn(C, S, before, after)

/datum/gameui_screen/skills/proc/LearnedIn(client/C, datum/gameui_state/S, before, after)
	S.sk_busy = 1
	var/list/fx = list()
	for(var/id in list("ln:veil", "ln:fill", "ln:band", "ln:burst", "ln:ic", "ln:word", "ln:name", "ln:cap", "ln:before", "ln:arrow", "ln:after"))
		fx[id] = S.FirstOf(id)
	var/atom/movable/gameui_piece/V = fx["ln:veil"]
	if(V)
		animate(V)
		V.alpha = 0
		animate(V, alpha = V.rest_alpha, time = 1.2, easing = QUAD_EASING | EASE_OUT)
	for(var/id in list("ln:fill", "ln:band"))
		var/atom/movable/gameui_piece/B = fx[id]
		if(B)
			animate(B)
			B.transform = matrix(0.001, 0, 0, 0, 1, 0)
			B.alpha = B.rest_alpha
			animate(B, transform = matrix(), time = 1.6, easing = CUBIC_EASING | EASE_OUT)
	var/atom/movable/gameui_piece/U = fx["ln:burst"]
	if(U)
		animate(U)
		U.alpha = 0
		U.transform = matrix(1.6, 0, 0, 0, 1.6, 0)
		animate(U, alpha = 255, transform = matrix(0.6, 0, 0, 0, 0.6, 0), color = list(1.6, 0, 0, 0, 1.6, 0, 0, 0, 1.6), time = 1, delay = 1.2, easing = CUBIC_EASING | EASE_OUT)
		animate(transform = matrix(0.6, 0, 0, 0, 0.6, 0), time = 2.7)
		animate(transform = matrix(), color = null, time = 2, easing = CUBIC_EASING | EASE_OUT)
	var/atom/movable/gameui_piece/I = fx["ln:ic"]
	if(I)
		animate(I)
		I.transform = matrix()
		I.alpha = 0
		animate(I, alpha = 255, color = list(2.4, 0, 0, 0, 2.4, 0, 0, 0, 2.4), time = 0, delay = 4.9)
		animate(color = null, time = 6, easing = CUBIC_EASING | EASE_OUT)
	var/atom/movable/gameui_piece/W = fx["ln:word"]
	if(W)
		animate(W)
		W.alpha = 0
		W.transform = matrix(1.3, 0, 0, 0, 1.3, 0)
		animate(W, alpha = 255, color = list(1.6, 0, 0, 0, 1.6, 0, 0, 0, 1.6), time = 0, delay = 6.5)
		animate(transform = matrix(), color = null, time = 2.7, easing = CUBIC_EASING | EASE_OUT)
	var/d = 10.5
	for(var/id in list("ln:name", "ln:cap", "ln:before", "ln:arrow", "ln:after"))
		var/atom/movable/gameui_piece/T = fx[id]
		if(T && T.shown == 1)
			animate(T)
			T.alpha = 0
			T.transform = matrix().Translate(0, -S.Scaled(8))
			animate(T, alpha = T.rest_alpha, transform = matrix(), time = 1.6, delay = d, easing = CUBIC_EASING | EASE_OUT)
		if(id == "ln:name")
			d = 10.9
	spawn(11)
		if(S.open && S.screen == src)
			CountPlate(C, S, before, after)
	spawn(13)
		S.sk_busy = 0

/datum/gameui_screen/skills/proc/CountPlate(client/C, datum/gameui_state/S, before, after)
	if(before == after)
		S.sk_rp_shown = null
		return
	var/steps = 4
	for(var/i = 1 to steps)
		if(!S.open || S.screen != src)
			break
		var/f = 1 - (1 - i / steps) ** 3
		S.sk_rp_shown = round(before + (after - before) * f, 1)
		var/atom/movable/gameui_piece/T = S.FirstOf("sh:rp")
		if(T)
			S.data["rp"] = Commas(S.sk_rp_shown)
			S.SetText(T, S.data["rp"])
		sleep(0.4)
	S.sk_rp_shown = null

/datum/gameui_screen/skills/proc/LearnedDone(client/C, datum/gameui_state/S)
	if(S.sk_busy)
		return
	S.sk_learned = 0
	S.sk_ln = null
	S.sk_rp_shown = null
	Refresh(C, S, null, list("learned" = list("lout", "lin", "lin"), "hints" = list("hout", "hin", "hin"), "rows" = list("tout", "tin", "tin"),
		"det" = list("tout", "tin", "tin"), "buy" = list("tout", "tin", "tin"), "list" = list("tout", "tin", "tin"), "pagerows" = list("tout", "tin", "tin")))
	var/atom/movable/gameui_piece/N = S.FirstOf("idx:new")
	if(N && N.shown == 1)
		S.Pop(N, list("t" = 1, "from" = 0.92, "over" = 1.06, "flash" = 1.25))

/datum/gameui_screen/skills/proc/LockPulse(datum/gameui_state/S, row)
	if(row < 0)
		return
	for(var/st in list("i", "s"))
		var/atom/movable/gameui_piece/P = S.FirstOf("aq:lk[row]_[st]")
		if(P && P.shown == 1)
			S.Pop(P, list("t" = 1.6, "from" = 1, "over" = 1.15, "flash" = 1))

/datum/gameui_screen/skills/Mouse(client/C, datum/gameui_state/S, atom/movable/gameui_piece/P, act)
	if(S.sk_busy)
		return 1
	if(S.sk_learned)
		if(act == "click")
			LearnedDone(C, S)
		return 1
	if(act == "wheel_up" || act == "wheel_down")
		Scroll(C, S, (act == "wheel_up") ? -1 : 1)
		return 1
	if(act == "drop")
		Dropped(C, S, P, S.drop_over)
		return 1
	if(act == "hover")
		S.sk_hover_tok++
	if(P.role != "hit" || P.shown != 1)
		if(act == "hover")
			var/tok = S.sk_hover_tok
			spawn(1)
				if(S.open && S.screen == src && S.sk_hover_tok == tok && !S.PopupOpen())
					HoverOff(C, S)
		return 1
	var/row = P.row
	switch(P.lid)
		if("idx_f")
			if(act == "hover")
				S.FocusOn("idx_f", row)
			else if(act == "click" && S.sk_zone != "place")
				GoPage(C, S, row + 1)
		if("kind_f")
			if(act == "hover")
				S.FocusOn("kind_f", row)
			else if(act == "click" && S.sk_zone != "place")
				SetKind(C, S, row + 1)
		if("cat_f")
			if(act == "hover")
				S.FocusOn("cat_f", row)
			else if(act == "click")
				SetCat(C, S, row + 1)
		if("sk_f")
			if(S.sk_zone == "place")
				return 1
			if(act == "hover")
				if(S.sk_zone == "list")
					S.FocusOn("sk_f", row)
			else if(act == "down")
				var/n = S.sk_top + row + 1
				if(S.sk_zone != "list")
					S.sk_zone = "list"
					S.sk_pick = n
					Refresh(C, S, list("det"))
				else
					Pick(C, S, n)
				S.pressed = "sk:[row]"
				S.PressFx("sk", 1)
		if("aq_f")
			if(act == "hover")
				S.FocusOn("aq_f", row)
			else if(act == "down")
				var/list/view = AcquireView(S)
				if(row < view.len)
					AqPickTo(C, S, view[row + 1], 1)
					S.pressed = "aq:[row]"
					S.PressFx("aq", 1)
		if("act_f")
			if(act == "hover")
				S.FocusOn("act_f", row)
			else if(act == "down")
				S.SelectNow("act", row)
				S.pressed = "act:[row]"
				S.PressFx("act", 1)
			else if(act == "click")
				spawn(1)
					if(S.open && S.screen == src)
						S.SelectNow("act", -1)
						Action(C, S, row)
		if("buy_f")
			if(act == "hover")
				S.FocusOn("buy_f", 0)
			else if(act == "click")
				TryLearn(C, S)
		if("slot_f")
			if(act == "hover")
				if(S.sk_zone == "place")
					if(ValidTarget(S.sk_place["skill"], row) && S.sk_place["to"] != row)
						MoveTarget(C, S, row)
				else if(S.sk_zone != "bar")
					S.FocusOn("slot_f", row)
			else if(act == "click")
				if(S.sk_zone == "place")
					Place(C, S, row)
				else
					if(S.sk_zone != "bar")
						S.sk_zone = "bar"
					S.sk_cursor = row
					Refresh(C, S, list("det"))
	return 1

/datum/gameui_screen/skills/proc/Dropped(client/C, datum/gameui_state/S, atom/movable/gameui_piece/P, atom/over)
	var/atom/movable/gameui_piece/T = over
	if(!istype(T) || T.st != S || T.lid != "slot_f" || T.role != "hit")
		return
	if(P.lid == "sk_f")
		var/n = S.sk_top + P.row + 1
		if(n > S.sk_rows.len)
			return
		var/obj/Skills/K = S.sk_rows[n]
		DirectAssign(C, S, K, T.row)
	else if(P.lid == "slot_f")
		var/obj/Skills/K = C.mob.GameUISlotSkill(P.row)
		if(!K || P.row == T.row)
			return
		if(!ValidTarget(K, T.row) || P.row == 12)
			DenySlot(S, T.row)
			return
		if(C.mob.GameUISlotCooling(K))
			DenySlot(S, P.row)
			return
		if(!SetSlot(C, S, K, T.row, P.row))
			DenySlot(S, T.row)
			return
		Refresh(C, S, null)

/datum/gameui_screen/skills/Confirm(client/C, datum/gameui_state/S, lid, row)
	return 1
