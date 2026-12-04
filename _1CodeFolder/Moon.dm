var
	MoonMessage="The moon shines brightly!"
	MakyoMessage="A cursed star shines in the sky..."
	MoonSetMessage="The moon sets!"
	MakyoSetMessage="A cursed star disappears from the sky..."

proc/SaveMoonClock()
	if(!glob)
		return
	var/savefile/F = new("Saves/MoonClock")
	F["ticks"] << glob.celestialObjectTicks

proc/LoadMoonClock()
	if(!glob || !fexists("Saves/MoonClock"))
		return
	var/savefile/F = new("Saves/MoonClock")
	var/t
	F["ticks"] >> t
	if(isnum(t) && t > 0)
		glob.celestialObjectTicks = t

proc/CelestialBodiesLoop()
	set waitfor = 0
	var/save_beat = 0
	while(1)
		glob.celestialObjectTicks--
		if(glob.celestialObjectTicks<=0)
			spawn() MoonRise() //waits for nightfall, then runs the moon. The admin force stays immediate
			// CallStar()
			glob.celestialObjectTicks = Hour(12)/10
			SaveMoonClock()
		if(++save_beat >= 60)
			save_beat = 0
			SaveMoonClock()
		sleep(10)

//natural moon only
proc/MoonRise()
	set waitfor = 0
	set background = 1
	MoonWaitForNight()
	CallMoon()

mob
	proc
		MoonWarning()
			if(src.Tail&&(src.isRace(SAIYAN)||src.isRace(HALFSAIYAN)||(src.isRace(HUMAN)&&src.SaiyanNum>=1)))
				src << "You feel the moon begin to rise... "
			if(src.AdvancedTransmissionTechnologyUnlocked>0)
				src << "Your observation devices are warning you about full moon... "
		MoonTrigger()
			triggerOozaru()
			src<<"<font color=yellow>[global.MoonMessage]</font color>"
		MoonSetTrigger()
			for(var/obj/Oozaru/O in src)
				if(O.icon)
					src.Oozaru(0)
			src<<"<font color=yellow>[global.MoonSetMessage]</font color>"
/*		MakyoWarning()
			if(src.isRace(MAKYO))
				src << "You feel your blood boiling in anticipation... "
			if(src.AdvancedTransmissionTechnologyUnlocked>0)
				src << "Your observation devices are warning you about an unusual celestial object... "
		MakyoTrigger()
			if(src.isRace(MAKYO) && race?:accepting_boons)
				if(src.PotentialRate<2)
					src.PotentialRate+=0.25
					if(src.PotentialRate>2)
						src.PotentialRate=2
				src.StarPowered=1
				for(var/obj/Skills/Buffs/ActiveBuffs/Ki_Control/KC in src)
					if(!src.BuffOn(KC))
						src.PowerControl=150
						src.PoweringUp=0
						src.Auraz("Remove")
						src.UseBuff(KC)
			src<<"<font color=red>[global.MakyoMessage]</font color>" */

/*		MakyoFade()
			if(isRace(MAKYO))
				src.StarPowered=0
				for(var/obj/Skills/Buffs/ActiveBuffs/Ki_Control/KC in src)
					if(src.BuffOn(KC))
						src.UseBuff(KC, TRUE)
			src<<"<font color=red>The hanging star slowly drifts out of view...</font color>"

		MakyoSetTrigger()
			if(src.isRace(MAKYO))
				for(var/obj/Skills/Buffs/ActiveBuffs/Ki_Control/KC in src)
					if(src.BuffOn(KC))
						src.UseBuff(KC)
			src<<"<font color=red>[global.MakyoSetMessage]</font color>" */

proc/CallMoon(var/OnlyZ=null)
	set waitfor=0
	set background=1
	MoonEventBegin()
	for(var/mob/Players/P in players)
		if(OnlyZ)
			if(P.z==OnlyZ)
				spawn() P.MoonWarning()
		else
			spawn() P.MoonWarning()
	sleep(Minute(2))
	for(var/mob/Players/P in players)
		if(OnlyZ)
			if(P.z==OnlyZ)
				spawn() P.MoonTrigger()
		else
			spawn() P.MoonTrigger()


/* var/starActive = FALSE
proc/CallStar(var/OnlyZ=null)
	set waitfor=0
	set background=1
	for(var/mob/Players/P in players)
		if(OnlyZ)
			if(P.z==OnlyZ)
				P.MakyoWarning()
		else
			P.MakyoWarning()
	sleep(Minute(2))
	starActive = TRUE
	for(var/mob/Players/P in players)
		if(OnlyZ)
			if(P.z==OnlyZ)
				P.MakyoTrigger()
		else
			P.MakyoTrigger()
	sleep(glob.racials.MAKYO_TOTAL_TIME)
	starActive = FALSE
	for(var/mob/Players/P in players)
		if(OnlyZ)
			if(P.z==OnlyZ)
				P.MakyoFade()
		else
			P.MakyoFade() */