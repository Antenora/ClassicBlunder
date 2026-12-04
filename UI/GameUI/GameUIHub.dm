#define GAMEUI_HUB_ROW_SKILLS 1
#define GAMEUI_HUB_ROW_LIFESKILLS 4

/datum/gameui_screen/hub
	id = "hub"

/datum/gameui_screen/hub/LiveData(client/C)
	var/list/D = list()
	var/mob/M = C.mob
	if(!M)
		return D
	var/list/mobs = list(M)
	var/Party/PT = M.party
	if(PT && PT.members)
		for(var/mob/O in PT.members)
			if(O != M && mobs.len < 4)
				mobs += O
	var/n = mobs.len
	for(var/i = 1 to n)
		var/mob/O = mobs[i]
		D["p[i - 1]"] = Member(O, n > 1 && PT && PT.leader == O)
	var/rp = 0
	try
		rp = round(M.GetRPPSpendable(), 1)
	catch
		rp = 0
	D["rp"] = "[Commas(rp)]"
	D["loc"] = PlaceName(M)
	var/list/N = Notice(M)
	if(N)
		D["notice"] = N[1]
		D["notice_neutral"] = 0
		D["notice_icon"] = 1
		D["gem_row"] = N[2]
	else
		var/list/doc = GameUIDoc(id)
		D["notice"] = doc ? doc["neutral"] : ""
		D["notice_neutral"] = 1
		D["notice_icon"] = 0
	return D

/datum/gameui_screen/hub/proc/Member(mob/O, leader)
	var/list/m = list()
	m["mob"] = O
	m["name"] = "[O.name]"
	m["race"] = O.race ? "[O.race.name]" : ""
	m["pot"] = "[round(O.Potential, 1)]"
	m["status"] = "[O.PotentialStatus]"
	var/hp = 0
	try
		hp = O.HealthPct() / 100
	catch
		hp = O.Health / 100
	hp = clamp(hp, 0, 1)
	var/en = O.EnergyMax > 0 ? clamp(O.Energy / O.EnergyMax, 0, 1) : 0
	m["hp"] = hp
	m["en"] = en
	m["hp_pct"] = "[round(hp * 100, 1)]%"
	m["en_pct"] = "[round(en * 100, 1)]%"
	var/bp = ""
	try
		bp = Commas(round(O.Get_Scouter_Reading(O), 1))
	catch
		bp = ""
	m["bp"] = "[bp]"
	m["leader"] = leader ? "Leader" : ""
	return m

/datum/gameui_screen/hub/proc/PlaceName(mob/M)
	var/atom/L = M.loc
	while(L && !isarea(L))
		L = L.loc
	if(!L)
		return ""
	var/area/A = L
	var/nm = "[A.name]"
	if(istype(A, /area/MapperZone))
		var/area/MapperZone/Z = A
		var/datum/build_zone_def/Z2 = null
		if(Z.zoneKey && zoneDefsByUid)
			Z2 = zoneDefsByUid[Z.zoneKey]
		if(!Z2 && Z.zoneKey && zoneDefsByName)
			Z2 = zoneDefsByName[Z.zoneKey]
		if(Z2 && Z2.name)
			nm = "[Z2.name]"
	if(!nm || nm == "mapper zone" || nm == "area")
		return ""
	return uppertext(copytext(nm, 1, 2)) + copytext(nm, 2)

/datum/gameui_screen/hub/proc/Notice(mob/M)
	var/rp = 0
	try
		rp = M.GetRPPSpendable()
	catch
		rp = 0
	if(rp >= 1)
		return list("You have [Commas(round(rp, 1))] Reward Points to spend.", GAMEUI_HUB_ROW_SKILLS)
	if(M.lifeskills && M.lifeskills.skills)
		for(var/sid in LIFE_SKILL_IDS)
			var/datum/lifeskill/S = M.lifeskills.skills[sid]
			if(S && S.rank > 0 && S.CanRankUp(M))
				return list("[sid] is ready to rank up.", GAMEUI_HUB_ROW_LIFESKILLS)
		var/datum/lifeskill/Mi = M.lifeskills.skills["Mining"]
		if(Mi && Mi.rank >= LIFE_MAX_RANK && M.LifeCapstoneGemDay != DaysOfWipe() && !M.LifeGemArmed)
			return list("Prospector's Instinct is ready to arm.", GAMEUI_HUB_ROW_LIFESKILLS)
	if(AuctionHouse && AuctionHouse.boxes)
		var/list/B = AuctionHouse.boxes[M.ckey]
		if(B && B.len)
			return list("Your Auction House box has items to collect.", null)
	return null

/datum/gameui_screen/hub/Confirm(client/C, datum/gameui_state/S, lid, row)
	if(row == 0)
		S.Go("character")
		return 1
	if(row == 6)
		S.Go("options")
		return 1
	if(row == 2)
		S.Go("inventory")
		return 1
	if(row == 1)
		S.Go("skills")
		return 1
	if(row == 3)
		S.Go("technology")
		return 1
	S.Close()
	spawn(0)
		if(C)
			C.GameUIHubEntry(row)
	return 1

/client/proc/GameUIHubEntry(row)
	switch(row)
		if(0)
			GameUI().Open("character")
		if(1)
			GameUI().Open("skills")
		if(2)
			GameUI().Open("inventory")
		if(3)
			GameUITechOpen("tree")
		if(4)
			if(!lsmenu_open)
				ToggleLifeSkillsMenu()
		if(5)
			if(!armenu_open)
				ToggleArcaneMenu()
		if(6)
			GameUIOptionsOpen()

/client/proc/GameUICloseOldMenus()
	var/any = 0
	if(menu_open)
		CloseMenu()
		any = 1
	if(inv_open)
		CloseInventory()
		any = 1
	if(cmenu_open)
		CloseCharacterMenu()
		any = 1
	if(skmenu_open)
		CloseSkillMenu()
		any = 1
	if(tmenu_open)
		CloseTechMenu()
		any = 1
	if(aqmenu_open)
		CloseAcquireMenu()
		any = 1
	if(lsmenu_open)
		CloseLifeSkillsMenu()
		any = 1
	if(armenu_open)
		CloseArcaneMenu()
		any = 1
	return any

/client/proc/GameUIMenuKey()
	if(!mob || !view_fit_enabled || cutscene_active || np_open)
		return
	var/datum/gameui_state/S = GameUI()
	if(S.open)
		S.Key("ESCAPE")
		return
	GameUICloseOldMenus()
	S.Open("hub")

/client/verb/game_menu_key()
	set name = "Game Menu"
	set hidden = 1
	set instant = 1
	GameUIMenuKey()
