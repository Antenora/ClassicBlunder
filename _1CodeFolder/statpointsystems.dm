/mob/var/datum/statHolder/statArchive = new()
/mob/proc/setAllStats()
	for(var/x in list("Strength","Endurance","Force","Offense","Defense","Speed","Vitality"))
		var/org = x
		if(x == "Speed")
			x = "Spd"
		vars["[copytext(x,1,4)]Mod"] = statArchive.calc_stat(statArchive.vars[org])
		vars["[org]Invest"] = statArchive.calc_invested(statArchive.vars[org])

obj/Redo_Stats
	var/LoginUse
	proc/RedoStats(mob/m)
		m.Redo_Stats()
		del src
	verb/Redo_Stats()
		set category="Other"
		set hidden = 1
		RedoStats(usr)


proc/Define_Average(var/i=1)
	return i
/*	if(i<1)
		return "Low"
	else if(i>=1&&i<1.5)
		return "Average"
	else if(i>=1.5&&i<2)
		return "High"
	else if(i>=2&&i<2.5)
		return "Genius"
	else if(i>=2.5)
		return "Absurd"*/

mob/proc/Redo_Stats()
	set category="Other"
	set hidden = 1
	Redoing_Stats=1
	GameUIStatRedo()

mob/proc/SetStatPoints(Amount=0)
	src.Points=Amount
	src.Max_Points=Amount


mob/proc/GetIncrements()



mob/var/tmp/Redoing_Stats
mob/var/tmp/Points=0
mob/var/tmp/Max_Points=10
mob/proc/SetStat(Stat,Amount=1)
	if(Stat=="Power")
		PotentialRate=Amount
	if(Stat=="Speed")
		SpdMod=Amount
	if(Stat=="Strength")
		StrMod=Amount
	if(Stat=="Endurance")
		EndMod=Amount
	if(Stat=="Vitality")
		VitMod=Amount
	if(Stat=="Force")
		ForMod=Amount
	if(Stat=="Offense")
		OffMod=Amount
	if(Stat=="Defense")
		DefMod=Amount
	if(Stat=="Recovery")
		RecovMod=Amount
	if(Stat=="Anger")
		AngerMax=Amount
	if(Stat=="Learning")
		RPPMult=Amount
	if(Stat=="Intellect")
		Intelligence=Amount
	if(Stat=="Imagination")
		Imagination=Amount
	if(Stat=="Growth")
		GrowthRate=Amount

