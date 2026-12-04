/mob/var/in_grapple
/client/var/tmp/obj/client_plane_master/client_plane_master
var/list/turf_shift_art_kinds = list()
proc
	LeaveImage(var/mob/Players/User=0, var/Image, var/PX=0, var/PY=0, var/PZ=0, var/Size=1, var/Under=0, var/Time, var/turf/AltLoc=0, var/Dir=SOUTH)
		var/image/i
		if(User&&!AltLoc)
			if(Under)
				i=image(loc=User, icon=Image, pixel_x=PX-User.pixel_x, pixel_y=PY-User.pixel_y, pixel_z=PZ, layer=User.layer-1, dir=User.dir)
			else
				i=image(loc=User, icon=Image, pixel_x=PX-User.pixel_x, pixel_y=PY-User.pixel_y, pixel_z=PZ, layer=EFFECTS_LAYER, dir=User.dir)
			if(User.CheckSlotless("Great Ape"))
				i.transform*=3
		if(AltLoc&&!User)
			if(Under)
				i=image(loc=AltLoc, icon=Image, pixel_x=PX, pixel_y=PY, pixel_z=PZ, layer=MOB_LAYER-1, dir=Dir)
			else
				i=image(loc=AltLoc, icon=Image, pixel_x=PX, pixel_y=PY, pixel_z=PZ, layer=EFFECTS_LAYER, dir=Dir)
			i.appearance_flags=KEEP_APART | RESET_COLOR | RESET_ALPHA
		i.transform*=Size
		i.alpha=0
		GfxSendImage(i, null, GfxBcImageReach(i))
		animate(i, alpha=255, time=2)
		sleep(Time)
		animate(i, alpha=0, time=2)
		sleep(2)
		GfxReleaseImage(i)
	LeaveDescendingImage(var/mob/Players/User=0, var/Image, var/PX=0, var/PY=0, var/PZ=0, var/Size=1, var/Under=0, var/Time, var/turf/AltLoc=0, var/Dir=SOUTH)
		var/image/i
		if(User&&!AltLoc)
			if(Under)
				i=image(loc=User, icon=Image, pixel_x=PX-User.pixel_x, pixel_y=PY-User.pixel_y, pixel_z=PZ, layer=User.layer-1, dir=User.dir)
			else
				i=image(loc=User, icon=Image, pixel_x=PX-User.pixel_x, pixel_y=PY-User.pixel_y, pixel_z=PZ, layer=EFFECTS_LAYER, dir=User.dir)
			if(User.CheckSlotless("Great Ape"))
				i.transform*=3
		if(AltLoc&&!User)
			if(Under)
				i=image(loc=AltLoc, icon=Image, pixel_x=PX, pixel_y=PY, pixel_z=PZ, layer=MOB_LAYER-1, dir=Dir)
			else
				i=image(loc=AltLoc, icon=Image, pixel_x=PX, pixel_y=PY, pixel_z=PZ, layer=MOB_LAYER+1, dir=Dir)
			i.appearance_flags=KEEP_APART | RESET_COLOR | RESET_ALPHA
		i.transform*=Size
		i.alpha=0
		GfxSendImage(i, null, GfxBcImageReach(i))

		animate(i, alpha=255, time=2)
		animate(i, pixel_z=0, time=Time)
		sleep(Time)
		animate(i, alpha=0, time=2)
		sleep(2)
		GfxReleaseImage(i)

	WaveTrail(trail, p_x, p_y, Dir, turf/location, time, size, state)
		var/image/i=image(trail, pixel_x=p_x, pixel_y=p_y, dir=Dir, icon_state=state)
		var/image/i2=image(trail, pixel_x=p_x, pixel_y=p_y, dir=Dir, icon_state=state)
		var/image/i3=image(trail, pixel_x=p_x, pixel_y=p_y, dir=Dir, icon_state=state)
		i.loc=location
		i2.loc=location
		i3.loc=location
		switch(Dir)
			if(NORTH)
				i2.pixel_x -= 32
				i3.pixel_x += 32
			if(SOUTH)
				i2.pixel_x -= 32
				i3.pixel_x += 32
			if(WEST)
				i2.pixel_y -= 32
				i3.pixel_y += 32
			if(EAST)
				i2.pixel_y -= 32
				i3.pixel_y += 32
			if(NORTHEAST)
				i2.pixel_x -= 32
				i2.pixel_y += 32
				i3.pixel_x += 32
				i3.pixel_y -= 32
			if(NORTHWEST)
				i2.pixel_x -= 32
				i2.pixel_y -= 32
				i3.pixel_x += 32
				i3.pixel_y += 32
			if(SOUTHEAST)
				i2.pixel_x += 32
				i2.pixel_y += 32
				i3.pixel_x -= 32
				i3.pixel_y -= 32
			if(SOUTHWEST)
				i2.pixel_x -= 32
				i2.pixel_y += 32
				i3.pixel_x += 32
				i3.pixel_y -= 32

		i.transform*=size
		i2.transform*=size
		i3.transform*=size
		i.plane=1
		i2.plane=1
		i3.plane=1
		GfxSendImage(i)
		GfxSendImage(i2)
		GfxSendImage(i3)
		spawn(time)
			animate(i, alpha=0, time=2)
			animate(i2, alpha=0, time=2)
			animate(i3, alpha=0, time=2)
			sleep(2)
			GfxReleaseImage(i)
			GfxReleaseImage(i2)
			GfxReleaseImage(i3)


	LeaveTrail(var/Trail, var/PX=0, var/PY=0, var/Dir, var/turf/Location, var/Time, var/Size, var/State)
		if(Trail=='Icons/Turfs/GalSpace.dmi') //ill add in a variable for randomization later
			State = "[rand(1,25)]"
		var/image/i=image(Trail, pixel_x=PX, pixel_y=PY, dir=Dir, icon_state=State)
		i.transform*=Size
		i.plane=1
		i.loc=Location
		GfxSendImage(i)
		spawn(Time)
			animate(i, alpha=0, time=2)
			sleep(2)
			GfxReleaseImage(i)

	Jump(var/mob/User, var/UpTime=3, var/FloatTime=0, var/DownTime=2)
		set waitfor = 0
		animate(User,pixel_z=48,time=UpTime, easing=BACK_EASING, flags=ANIMATION_END_NOW | ANIMATION_RELATIVE)
		sleep(UpTime)
		if(FloatTime)
			sleep(FloatTime*10)
		animate(User,pixel_z=-48,time=DownTime, easing=QUAD_EASING, flags=ANIMATION_END_NOW | ANIMATION_RELATIVE)

	SuplexEffect(var/mob/User, var/mob/Target) //MATTHEEEEEEEEW
		if(!User || !Target || User.loc == null || Target.loc == null)
			return
		User.Frozen=2
		Target.Frozen=2
		animate(Target, pixel_z=24, time=5, flags=ANIMATION_RELATIVE)
		sleep(5)
		animate(User, transform=turn(User.transform, -45), time=3)
		animate(Target, pixel_x=-32, pixel_z=-24, time=2, flags=ANIMATION_RELATIVE)
		animate(Target, transform=turn(Target.transform, -135), time=2, flags=ANIMATION_PARALLEL)
		spawn(2)
			KenShockwave(Target,Size=2)
		sleep(7)
		animate(User, transform= turn(User.transform, 45))
		animate(Target, pixel_x=32, flags=ANIMATION_RELATIVE | ANIMATION_PARALLEL)
		animate(Target, transform= turn(Target.transform, 135), flags=ANIMATION_PARALLEL)
		User.Frozen=0
		Target.Frozen=0

	RozanEffect(var/mob/User, var/mob/Target, var/TimeMod=1)
		set waitfor=0
		if(!User || !Target || User.loc == null || Target.loc == null)
			return
		User.Frozen=2
		Target.Frozen=2
		var/obj/Effects/RozanEffect/SE=new
		SE.appearance_flags = KEEP_APART | RESET_COLOR | RESET_ALPHA | RESET_TRANSFORM
		SE.Target=Target
		Target.vis_contents += SE
		animate(SE,alpha=0)
		animate(SE,alpha=185,time=10)
		flick("Appear",SE)
		var/ShoryukenTime=4*TimeMod
		var/DelayTime=1
		var/NewZ=Target.pixel_z
		while(ShoryukenTime>0)
			animate(Target,pixel_z=NewZ+15,DelayTime)
			User.HitEffect(Target)
			sleep(DelayTime)
			NewZ=Target.pixel_z
			ShoryukenTime--
		if(SE)
			flick("Vanish",SE)
			animate(SE,alpha=0,time=3)
			spawn(3)
				SE.EffectFinish()
		animate(Target,pixel_z=NewZ+4,time=5)
		sleep(5)
		animate(Target,pixel_z=0,time=5)
		User.Frozen=0
		Target.Frozen=0
	ShoryukenEffect(var/mob/User, var/mob/Target, var/TimeMod=1)
		set waitfor=0
		if(!User || !Target || User.loc == null || Target.loc == null)
			return
		User.Frozen=2
		Target.Frozen=2
		var/obj/Effects/ShoryukenEffect/SE=new
		SE.loc=User.loc
		animate(SE,alpha=0)
		animate(SE,alpha=185,time=10)
		flick("Appear",SE)
		var/ShoryukenTime=4*TimeMod
		var/DelayTime=1
		var/NewZ=Target.pixel_z
		spawn()
			Turn(User, ShoryukenTime)
		while(ShoryukenTime>0)
			animate(Target,pixel_z=NewZ+15,DelayTime)
			animate(User,pixel_z=NewZ+13,DelayTime)
			animate(SE,pixel_z=NewZ,DelayTime)
			if(TimeMod>2)
				User.HitEffect(Target)
			sleep(DelayTime)
			User.dir=turn(User.dir,90)
			NewZ=Target.pixel_z
			ShoryukenTime--
		if(SE)
			flick("Vanish",SE)
			animate(SE,alpha=0,time=3)
			spawn(3)
				SE.EffectFinish()
		animate(Target,pixel_z=NewZ+4,time=5)
		animate(User,pixel_z=NewZ+2,time=5)
		sleep(5)
		animate(Target,pixel_z=0,time=7)
		animate(User,pixel_z=0,time=5)
		User.Frozen=0
		Target.Frozen=0
		//Target.isGrabbed = FALSE
	GoshoryukenEffect(var/mob/User, var/mob/Target, var/TimeMod=1)
		set waitfor=0
		if(!User || !Target || User.loc == null || Target.loc == null)
			return
		User.Frozen=2
		Target.Frozen=2
		var/obj/Effects/GoshoryukenEffect/SE=new
		SE.loc=User.loc
		animate(SE,alpha=0)
		animate(SE,alpha=185,time=10)
		flick("Appear",SE)
		var/ShoryukenTime=4*TimeMod
		var/DelayTime=1
		var/NewZ=Target.pixel_z
		spawn()
			Turn(User, ShoryukenTime)
		while(ShoryukenTime>0)
			animate(Target,pixel_z=NewZ+15,DelayTime)
			animate(User,pixel_z=NewZ+13,DelayTime)
			animate(SE,pixel_z=NewZ,DelayTime)
			if(TimeMod>2)
				User.HitEffect(Target)
			sleep(DelayTime)
			User.dir=turn(User.dir,90)
			NewZ=Target.pixel_z
			ShoryukenTime--
		if(SE)
			flick("Vanish",SE)
			animate(SE,alpha=0,time=3)
			spawn(3)
				SE.EffectFinish()
		animate(Target,pixel_z=NewZ+4,time=5)
		animate(User,pixel_z=NewZ+2,time=5)
		sleep(5)
		animate(Target,pixel_z=0,time=7)
		animate(User,pixel_z=0,time=5)
		User.Frozen=0
		Target.Frozen=0
		//Target.isGrabbed = FALSE

	MuscleBusterEffect(mob/p, mob/t, TimeMod=1)
		if(!t || !p || p.loc == null || t.loc == null)
			return
		p.loc = t.loc
		if(PmActive())//land on the grapple target's mid-tile sprite, not its tile origin
			p.step_x = t.step_x
			p.step_y = t.step_y
		p.dir = EAST
		t.dir = WEST
		p.Frozen = 2
		t.Frozen = 2
		animate(t, pixel_z=8, time = 5)
		animate(t, transform=turn(t.transform,225), time=5,flags=ANIMATION_LINEAR_TRANSFORM)
		sleep(5)
		animate(t,pixel_z=t.pixel_z +(4*TimeMod*20),time=5)
		animate(p,pixel_z=4*TimeMod*20,time=5)
		sleep(5)
		var/fallTime = TimeMod
		animate(t, pixel_z=8, time = fallTime,flags=ANIMATION_END_NOW)
		animate(p, pixel_z=0, time = fallTime,flags=ANIMATION_END_NOW)
		sleep(fallTime)
		Dust(t.loc,2)
		spawn()Crater(t,TimeMod/2)
		animate(t, transform=t.transform.Turn(-315), time=TimeMod/2,flags=ANIMATION_END_NOW|ANIMATION_LINEAR_TRANSFORM|ANIMATION_PARALLEL)
		animate(t, pixel_z=0, time=TimeMod/2,flags=ANIMATION_LINEAR_TRANSFORM|ANIMATION_PARALLEL)
		step(t,WEST)
		sleep(fallTime)
		t.transform=turn(t.transform, 90)
		t.Frozen=0
		if(PmActive())//snap the co-located attacker back to tile center on exit
			p.step_x=0
			p.step_y=0
		p.Frozen=0


	PotemkinBusterEffect(mob/p, mob/t, TimeMod=1)
		if(!t || !p || p.loc == null || t.loc == null)
			return
		p.loc = t.loc
		if(PmActive())//land on the grapple target's mid-tile sprite, not its tile origin
			p.step_x = t.step_x
			p.step_y = t.step_y
		p.dir = EAST
		t.dir = WEST
		p.Frozen = 2
		t.Frozen = 2
		var/matrix/ogTrans = t.transform
		animate(t, pixel_z=8, time = 5)
		animate(t, transform=turn(t.transform,90), time=5,flags=ANIMATION_LINEAR_TRANSFORM)
		sleep(5)
		animate(t,pixel_z=t.pixel_z +(4*TimeMod*20),time=5)
		animate(p,pixel_z=4*TimeMod*20,time=5)
		sleep(5)
		var/fallTime = TimeMod*3
		KenShockwave(p,icon='Icons/Effects/KenShockwaveGold.dmi',Size=5, Blend=2,  Time=fallTime*3)
		KenShockwave(p,icon='Icons/Effects/KenShockwaveGold.dmi',Size=3, Blend=2,  Time=fallTime*2)
		KenShockwave(p,icon='Icons/Effects/KenShockwaveGold.dmi',Size=2, Blend=2,  Time=fallTime*1.5)
		KenShockwave(p,icon='Icons/Effects/KenShockwaveGold.dmi',Size=1, Blend=2,  Time=fallTime)
		KenShockwave(p,icon='Icons/Effects/KenShockwaveGold.dmi',Size=0.5, Blend=2, Time=fallTime*0.5)
		sleep(3)
		animate(t, pixel_z=8, time = fallTime,flags=ANIMATION_END_NOW)
		animate(p, pixel_z=0, time = fallTime,flags=ANIMATION_END_NOW)
		sleep(fallTime)
		Dust(t.loc,2)
		Bang(t.loc, Size = 3, Vanish = 4)
		spawn()Crater(t,TimeMod/2)
		animate(t, transform=t.transform.Turn(-90), time=TimeMod/2,flags=ANIMATION_END_NOW|ANIMATION_LINEAR_TRANSFORM|ANIMATION_PARALLEL)
		animate(t, pixel_z=0, time=TimeMod/2,flags=ANIMATION_LINEAR_TRANSFORM|ANIMATION_PARALLEL)
		sleep(fallTime)
		t.transform=ogTrans
		t.Frozen=0
		if(PmActive())//snap the co-located attacker back to tile center on exit
			p.step_x=0
			p.step_y=0
		p.Frozen=0


	LotusEffect(var/mob/User, var/mob/Target, var/TimeMod=1)
		if(!User || !Target || User.loc == null || Target.loc == null)
			return
		if(Target.Launched)
			Target.Launched = 0
			Target.launch_total = 0
			launchLoop -= Target
		User.loc=Target.loc
		if(PmActive())//co-locate with the target's mid-tile sprite for the clinch
			User.step_x=Target.step_x
			User.step_y=Target.step_y
		User.Frozen=2
		Target.Frozen=2
		animate(Target,pixel_z=4*TimeMod*20,time=5,flags=ANIMATION_END_NOW)
		animate(User,pixel_z=4*TimeMod*20,time=5,flags=ANIMATION_END_NOW)
		sleep(5)
		animate(User, transform=turn(User.transform,90), time=5, flags=ANIMATION_LINEAR_TRANSFORM)
		animate(Target, transform=turn(Target.transform,90), time=5, flags=ANIMATION_LINEAR_TRANSFORM)
		animate(User, transform=turn(User.transform,90), time=5, flags=ANIMATION_LINEAR_TRANSFORM+ANIMATION_END_NOW)
		animate(Target, transform=turn(Target.transform,90), time=5, flags=ANIMATION_LINEAR_TRANSFORM+ANIMATION_END_NOW)
		sleep(5)
		var/ShoryukenTime=3*TimeMod
		animate(Target,pixel_z=0,time=ShoryukenTime,flags=ANIMATION_END_NOW)
		animate(User,pixel_z=0,time=ShoryukenTime,flags=ANIMATION_END_NOW)
		spawn()
			Turn(Target, ShoryukenTime)
		spawn()
			Turn(User, ShoryukenTime)
		sleep(ShoryukenTime)
		Dust(Target.loc,2)
		Dust(Target.loc,2)
		Dust(Target.loc,2)
		if(TimeMod>=3)
			spawn()Crater(Target,TimeMod/3)
		User.transform=turn(User.transform, -180)
		Target.transform=turn(Target.transform, -180)
		if(PmActive())//snap the relocated grappler back to tile center on exit
			User.step_x=0
			User.step_y=0
		User.Frozen=0
		Target.Frozen=0
		if(!Target.KO && !Target.Knockback && Target.icon_state == "KB")
			Target.icon_state = ""


	SpinTornado(mob/a, mob/d,  time = 5)
		if(!d || !a || d.loc == null || a.loc == null)
			return
		d.loc=a.loc
		if(PmActive())//stack the defender on the attacker's mid-tile sprite for the spin
			d.step_x = a.step_x
			d.step_y = a.step_y
		d.dir = SOUTH
		a.Frozen=2
		d.Frozen=2
		var/image/im = image('Icons/Effects/TornadoDirected.dmi', a, "", FLY_LAYER, NORTH, -8,-8)
		a.overlays += im
		for(var/i in 1 to time)
			d.SpinAnimation2(speed = 8 - i/2, a = a)
		a.overlays -= im
		animate(a, pixel_z = 0, time = 4, flags=ANIMATION_PARALLEL)
		animate(d, pixel_z = 0, pixel_y = 0, time = 3, flags=ANIMATION_PARALLEL)
		if(PmActive())//snap the relocated defender back to tile center on exit
			d.step_x=0
			d.step_y=0
		a.Frozen=0
		d.Frozen=0


	Stomp(mob/atk, mob/def, _time = 1, repeat = 0)
		if(!atk || !def || atk.loc == null || def.loc == null)
			return
		atk.Frozen=2
		def.Frozen=2
		var/orgdir = atk.dir
		atk.dir = SOUTH
		atk.loc=def.loc
		if(PmActive())//land the stomper on the defender's mid-tile sprite
			atk.step_x = def.step_x
			atk.step_y = def.step_y
		def.icon_state = "KO"
		def.layer = MOB_LAYER-0.25
		animate(atk, pixel_z = 26, time=1)
		sleep(1)
		for(var/x in 1 to repeat)
			animate(atk, pixel_z = 46, time=_time)
			animate(pixel_z = 24, time=_time)
			KenShockwave(def,Size=1)
			Dust(def.loc,_time)
			for(var/turf/t in Turf_Circle(def, 2))
				TurfShift('Icons/Turfs/Dirt1.dmi', t, 1, atk)
			sleep(_time*2)
		def.icon_state = ""
		flick("Attack", atk)
		atk.dir = orgdir
		atk.pixel_x = 0
		atk.pixel_z = 0
		def.layer = MOB_LAYER
		def.pixel_x = 0
		if(PmActive())//snap the relocated stomper back to tile center on exit
			atk.step_x = 0
			atk.step_y = 0
		atk.Frozen = 0
		def.Frozen = 0



	Turn(var/mob/a, var/Time=1)
		while(Time>=0)
			animate(a,dir=turn(a.dir,90),time=1, flags=ANIMATION_PARALLEL)
			Time--
			sleep(1)
	turnDynamic(mob/p, angle = 90,t = 1, amount = 1)
		while(amount >=0)
			animate(p, transform=matrix().Turn(angle), time = t, flags=ANIMATION_PARALLEL)
			amount--
			sleep(1)
	WarpEffect(var/mob/Target, var/EffectType)
		if(EffectType==1)
			Target.Stasis=100
			animate(Target, alpha=0, time=30)
			spawn(30)
				if(!Target) return
				var/z=15
				for(var/mob/m in view(10,Target))
					m<<"[Target] was cast out to another dimension!"
				Target.loc=locate(Target.x,Target.y,z)
				spawn(5)
					if(!Target) return
					animate(Target, alpha=255, time=5)
					Target.Stasis=0
		else if(EffectType==2)
			Target.Stasis=100
			animate(Target, color = list(1,0,0, 0,1,0, 0,0,1, 1,1,1),time=2)
			spawn(3)
				if(!Target) return
				animate(Target, color=null, time=1)
				Target.Stasis=0
				if(Target.z!=12)
					Target.PrevX=Target.x
					Target.PrevY=Target.y
					Target.PrevZ=Target.z
					Target.loc=locate(144,50,12)
					Target.AddSkill(new/obj/Skills/Buffs/SlotlessBuffs/Autonomous/Punishment_of_Hell)
					sleep(10)
					if(!Target) return
					Target.loc=locate(116,82,12)
					Target.AddSkill(new/obj/Skills/Buffs/SlotlessBuffs/Autonomous/Punishment_of_Spectres)
					sleep(10)
					if(!Target) return
					Target.loc=locate(144,82,12)
					Target.AddSkill(new/obj/Skills/Buffs/SlotlessBuffs/Autonomous/Punishment_of_Beasts)
					sleep(10)
					if(!Target) return
					Target.loc=locate(171,82,12)
					Target.AddSkill(new/obj/Skills/Buffs/SlotlessBuffs/Autonomous/Punishment_of_Humans)
					sleep(10)
					if(!Target) return
					Target.loc=locate(116,50,12)
					Target.AddSkill(new/obj/Skills/Buffs/SlotlessBuffs/Autonomous/Punishment_of_Demons)
					sleep(10)
					if(!Target) return
					Target.loc=locate(171,50,12)
					Target.AddSkill(new/obj/Skills/Buffs/SlotlessBuffs/Autonomous/Punishment_of_Heaven)
					sleep(10)
					if(!Target) return
					Target.loc=locate(Target.PrevX,Target.PrevY,Target.PrevZ)
		else if(EffectType==3)
			spawn()
				if(Target) RecoverImage(Target)
			spawn(2)
				if(Target) RecoverImage(Target)
			spawn(4)
				if(Target) RecoverImage(Target)
			sleep(12)
			if(!Target) return
			Target.Leave_Body(ForceVoid=1.5)
		else if(EffectType==4)
			Target.Stasis=100
			sleep(30)
			if(!Target) return
			animate(Target, color=list(1,0,0, 0,1,0, 0,0,1, 1,1,1), time=3)
			sleep(3)
			if(!Target) return
			animate(Target, alpha=0, time=2)
			var/z=pick(2,3,5,6)
			for(var/mob/m in view(10,Target))
				m<<"[Target] was cast out to another dimension!"
			Target.loc=locate(Target.x,Target.y,z)
			spawn(5)
				if(!Target) return
				animate(Target, color=Target.MobColor, alpha=255)
				Target.Stasis=0


	FusionEffect(var/mob/User, var/mob/Target)
		User.Frozen=2
		Target.Frozen=2
		var/x=(User.x-Target.x)/2
		var/y=(User.y-Target.y)/2
		animate(User, pixel_x=x*(-world.icon_size), pixel_y=y*(-world.icon_size), color=list(1,0,0, 0,1,0, 0,0,1, 1,1,1), time=15)
		animate(Target, pixel_x=x*(world.icon_size), pixel_y=y*(world.icon_size), color=list(1,0,0, 0,1,0, 0,0,1, 1,1,1), time=15)
		sleep(20)
		if(User)
			User.Frozen=0
			animate(User, pixel_x=0, pixel_y=0, color=null)
		Target.Frozen=0
		animate(Target, pixel_x=0, pixel_y=0, color=null)

	PowerGathering(var/mob/m) //Handles shiny transes
		sleep(1)
		spawn(10)
			PowerGathering(m)
			KKTShockwave(m, icon='Icons/Effects/fevKiai.dmi', Size=0.5)

	TurfShift(var/Shift, var/turf/t, var/Time=30, var/mob/m, var/layer=MOB_LAYER-0.5, var/Spawn=10, var/Despawn=10,var/state, _piX, piY)
		if(!m) return
		var/image/i=TurfShiftPaint(Shift, t, m, layer, state, _piX, piY)
		i.mouse_opacity = 0
		animate(i, alpha=0)
		GfxSendImage(i)
		flick(i.icon_state, i)
		animate(i, alpha=255, time=Spawn)
		spawn(10+Time)
			animate(i, alpha=0, time=Despawn)
			sleep(10)
			GfxReleaseImage(i)

	InstantTurfShift(var/Shift, var/turf/t, var/Time=30, var/mob/m, var/layer=MOB_LAYER-0.5, var/Spawn=10, var/Despawn=10,var/state, _piX, piY)
		if(!m) return
		var/image/i=TurfShiftPaint(Shift, t, m, layer, state, _piX, piY)
		i.mouse_opacity = 0
		i.alpha = 160
		GfxSendImage(i)
		flick(i.icon_state, i)
		animate(i, alpha=160, time=0)
		spawn(10)
			animate(i, alpha=0, time=Despawn)
			sleep(10)
			GfxReleaseImage(i)

	TurfShiftPaint(Shift, turf/t, mob/m, layer, state, _piX, piY)
		var/S = world.icon_size
		var/art_tile = 32
		var/kind = TurfShiftArtKind(Shift)
		var/image/i
		if(kind == "ground")
			i = image(icon=EnvWhiteIcon(), layer=layer, loc=t)
			i.appearance_flags |= KEEP_TOGETHER
			var/ox = -(((t.x - 1) * S) % art_tile)
			var/oy = -(((t.y - 1) * S) % art_tile)
			var/list/blocks = list()
			for(var/bx = ox, bx < S, bx += art_tile)
				for(var/by = oy, by < S, by += art_tile)
					var/image/o = image(icon=Shift, icon_state=TurfShiftPickState(Shift, state, m, t), dir=m.dir, layer=FLOAT_LAYER)
					o.pixel_x = bx + _piX
					o.pixel_y = by + piY
					o.blend_mode = BLEND_INSET_OVERLAY
					blocks += o
			i.overlays += blocks
		else if(kind == "tint")
			i = image(icon=Shift, icon_state=TurfShiftPickState(Shift, state, m, t), layer=layer, loc=t, dir=m.dir, pixel_x=_piX, pixel_y=piY)
			i.appearance_flags |= PIXEL_SCALE
			i.transform = matrix(S / art_tile, 0, (S - art_tile) / 2, 0, S / art_tile, (S - art_tile) / 2)
		else if(kind == "sprite")
			var/fx = (art_tile - ((t.x - 1) * S) % art_tile) % art_tile
			var/fy = (art_tile - ((t.y - 1) * S) % art_tile) % art_tile
			i = image(icon=Shift, icon_state=TurfShiftPickState(Shift, state, m, t), layer=layer, loc=t, dir=m.dir, pixel_x=_piX + fx, pixel_y=piY + fy)
			var/list/more = list()
			for(var/bx = fx, bx < S, bx += art_tile)
				for(var/by = fy, by < S, by += art_tile)
					if(bx == fx && by == fy)
						continue
					var/image/o = image(icon=Shift, icon_state=TurfShiftPickState(Shift, state, m, t), dir=m.dir, layer=FLOAT_LAYER)
					o.pixel_x = bx - fx
					o.pixel_y = by - fy
					more += o
			i.overlays += more
		else
			i = image(icon=Shift, icon_state=TurfShiftPickState(Shift, state, m, t), layer=layer, loc=t, dir=m.dir, pixel_x=_piX, pixel_y=piY)
		if(Shift=='Icons/Effects/amaterasu.dmi')
			i.layer=MOB_LAYER
		i.dir = m.dir
		return i

	TurfShiftPickState(Shift, state, mob/m, turf/t)
		if(Shift=='Icons/Turfs/GalSpace.dmi')
			. = "[rand(1,25)]"
		if(Shift=='StarPixel.dmi')
			return "[rand(1,2500)]"
		if(state)
			return state
		if(Shift=='Mandala.dmi')
			if(t==m.loc||(get_dist(m.loc,t)==1&&(t.x==m.x||t.y==m.y)))
				return "2"
			if(get_dist(m.loc,t)==1)
				return "3"
			return "[pick(4,1)]"
		if(Shift=='Icons/Effects/amaterasu.dmi')
			return "[rand(1,13)]"

	TurfShiftArtKind(Shift)
		if(!Shift)
			return "cell"
		var/kind = turf_shift_art_kinds[Shift]
		if(kind)
			return kind
		var/icon/I = icon(Shift)
		var/w = I.Width()
		var/h = I.Height()
		var/art_tile = 32
		if(w == world.icon_size && h == world.icon_size)
			kind = "cell"
		else if(w != art_tile || h != art_tile || Shift=='Mandala.dmi')
			kind = "sprite"
		else
			var/list/states = icon_states(I)
			var/first_state = length(states) ? states[1] : ""
			var/first = I.GetPixel(1, 1, first_state, 0, 1)
			var/same = 1
			var/solid = 1
			for(var/y = 1 to art_tile)
				for(var/x = 1 to art_tile)
					var/p = I.GetPixel(x, y, first_state, 0, 1)
					if(p != first)
						same = 0
					if(!p || length(p) > 7)
						solid = 0
				if(!same && !solid)
					break
			kind = same ? "tint" : (solid ? "ground" : "sprite")
		turf_shift_art_kinds[Shift] = kind
		return kind


	Crater(atom/A, Size=1)
		set waitfor=0
		if(!locate(/obj/Effects/Crater) in A.loc)
			var/obj/Effects/Crater/C=new
			C.loc=A.loc
			FxHeatColumn(C.loc, min(Size, 2)) //impact heat wavers off the fresh crater
			animate(C, transform=matrix()*Size, time=3)
			spawn(rand(30,90))  // kill
				animate(C, transform=matrix(), time = 1)
				spawn(3)  // me
					C.EffectFinish()
		else
			for(var/obj/Effects/Crater/B in A.loc)
				animate(B, transform=matrix()*Size, time=3)
				spawn(rand(30,90)) // kill
					animate(B, transform=matrix(), time = 1)
					spawn(3) // me
						B.EffectFinish()




	Dust(turf/A, var/Size=1, var/Layer=EFFECTS_LAYER)
		set waitfor=0
		var/obj/Effects/Dust/D=new
		D.loc=A
		D.layer=Layer
		//New's settle already committed its end state - restage alpha and grow from baked
		D.alpha = 255
		animate(D, transform=D.baked*(2*Size), time=2, easing=QUAD_EASING|EASE_OUT)
		spawn(2)
			animate(D, alpha = 0, transform=D.transform*2, time = rand(15, 25), pixel_x = rand(-16*Size, 16*Size), pixel_y = rand(-16*Size, 16*Size))

	Bang(turf/A, var/Size=1, var/Layer=EFFECTS_LAYER, var/Offset=1, var/Vanish=4, var/PX=0, var/PY=0, var/icon_override, var/color_override, var/alpha_override=255)
		set waitfor=0
		var/obj/Effects/Explosion/E=new
		E.loc=A
		. = E
		E.fx_t0 = world.time
		E.fx_size = Size
		E.fx_vanish = Vanish
		var/pulse
		if(icon_override) //already hand-colored, a tint would just muddy it
			E.icon = icon_override
			pulse = FxEffectColor(E)
		else //stock art is grayscale - the ramp matrix paints it, orange by default
			var/tint = color_override ? color_override : FX_BANG_TINT
			var/list/ramp = FxRampMatrix(tint)
			if(!ramp) //unparsable tint
				tint = FX_BANG_TINT
				ramp = FxRampMatrix(tint)
			E.color = ramp
			pulse = (tint == FX_BANG_TINT) ? FX_BANG_LIGHT : FxRampPulse(tint)
		if(alpha_override != 255) E.alpha = alpha_override
		E.layer=Layer
		E.pixel_x+=PX
		E.pixel_y+=PY
		var/tpx = rand(-16*Offset*Size, 16*Offset*Size)
		var/tpy = rand(-16*Offset*Size, 16*Offset*Size)
		E.fx_dx = tpx - E.pixel_x
		E.fx_dy = tpy - E.pixel_y
		//big blasts only, a filter is a render pass per object and barrages fire dozens
		if(Size >= 3)
			E.filters += filter(name="blast", type="radial_blur", size=0.12, offset=7)
			var/bf = E.filters["blast"] //only the attached copy animates, not the filter() return
			//todo: make negative light actually work 
			if(bf) animate(bf, size=0, time=2+Vanish, easing=SINE_EASING|EASE_OUT, flags=ANIMATION_PARALLEL)
		if(FxBangIsDark(icon_override, color_override))
			FxDarkPulse(A, 1 + Size * 0.8) //black art throws negative light, not a bright flash
		else
			FxLightPulse(A, 1 + Size * 0.8, pulse)
			if(Size >= 2) FxHeatColumn(A, Size) //big hot blast: the air above it wavers
		animate(E, transform=E.transform*(2*Size), time=2, easing=QUAD_EASING|EASE_OUT)
		spawn(2)
			animate(E, alpha = 0, transform=E.transform*2, time = Vanish, pixel_x = tpx, pixel_y = tpy)
			sleep(Vanish)
			E.EffectFinish()

mob/proc
	ForceField()
		var/image/FF=image('Force Field.dmi',pixel_x=0,pixel_y=0, loc = src)
		FF.blend_mode=2
		GfxSendImage(FF)
		animate(FF, alpha=0, time=0)
		animate(FF, alpha=175, time=5)
		sleep(10)
		animate(FF, alpha=0, time=5)
		sleep(5)
		GfxReleaseImage(FF)
		src.Shielding=0
	AvalonField()
		var/image/FF=image('AvalonMode.dmi',pixel_x=0,pixel_y=0, loc = src)
		FF.blend_mode=2
		GfxSendImage(FF)
		animate(FF, alpha=0, time=0)
		animate(FF, alpha=175, time=5)
		sleep(10)
		animate(FF, alpha=0, time=5)
		sleep(5)
		GfxReleaseImage(FF)
		src.Shielding=0

	FlickeringGlow(var/mob/m, var/list/Glow = list(1,0.8,0.8, 0,1,0, 0.8,0.8,1, 0,0,0))
		if(m.FlickeringGlow)
			return
		m.FlickeringGlow = 1
		while(m.FlickeringGlow)
			while(m.SuppressPowerGlow && m.FlickeringGlow)
				sleep(1)
			if(!m.FlickeringGlow)
				break
			animate(m, color = Glow, time = 10, flags = ANIMATION_PARALLEL)
			sleep(10)
			while(m.SuppressPowerGlow && m.FlickeringGlow)
				sleep(1)
			if(!m.FlickeringGlow)
				break
			animate(m, color = m.MobColor, time = 10, flags = ANIMATION_PARALLEL)
			sleep(10)

		m.color = m.MobColor
		m.FlickeringGlow = 0

	WindupGlow(var/mob/m) //Handles shiny transes
		if(m.WindingUp<1) return
		for(var/x in 1 to m.WindingUp+1)
			animate(m, color=list(1,0,0, 0.5,0.5,0, 0.5,0,0.5, 0,0,0), time=2, flags=ANIMATION_RELATIVE | ANIMATION_PARALLEL)
			sleep(2)
			animate(m, color=src.MobColor, time=2, flags=ANIMATION_RELATIVE | ANIMATION_PARALLEL)
			sleep(2)
		animate(m, color=src.MobColor, time=2, flags=ANIMATION_RELATIVE | ANIMATION_PARALLEL)
		return

	Kyoukaken(var/Z)
		var/image/MI
		var/mob/User=src
		var/mob/Target=src.Target
		if(Z=="On")
			Kyoukaken("Off")
			MI=image(Target.appearance, pixel_x=Target.pixel_x, pixel_y=Target.pixel_x)
			MI.alpha=100
			MI.transform*=1.6
			User.MirrorIcon=MI
			User.underlays+=User.MirrorIcon
		if(Z=="Off")
			User.underlays-=User.MirrorIcon
			User.MirrorIcon=null
	SuperSpiralMode(var/Z)
		var/image/MI
		var/mob/User=src
		var/Size=1.25+((src.passive_handler.Get("SpiralPowerUnlocked")/5)**1.25)
		if(Z=="On")
			SuperSpiralMode("Off")
			MI=image(src.appearance, pixel_x=src.pixel_x, pixel_y=src.pixel_x)
			MI.alpha=100
			MI.transform*=Size
			User.MirrorIcon=MI
			User.underlays+=User.MirrorIcon
		if(Z=="Off")
			User.underlays-=User.MirrorIcon
			User.MirrorIcon=null

	StasisEffect(var/Z)
		var/image/i=image('ice aura.dmi', pixel_x=-8, pixel_y=-2, layer=EFFECTS_LAYER, loc=src)
		var/image/i2=image('ice aura.dmi', pixel_x=-8, pixel_y=-2, layer=EFFECTS_LAYER, loc=src)
		i.appearance_flags=KEEP_APART | RESET_ALPHA | RESET_COLOR
		i.icon_state="Form"
		i2.appearance_flags=KEEP_APART | RESET_ALPHA | RESET_COLOR
		i2.icon_state=""
		GfxSendImage(i)
		animate(i, alpha=0)
		if(Z=="Form")
			src.overlays-=i2
			src.StasisFrozen=1
			animate(i, alpha=255)
			spawn(9)
				src.overlays+=i2
				GfxReleaseImage(i)
		if(Z=="Thaw")
			src.overlays-=i2
			animate(i, alpha=255)
			i.icon_state="Thaw"
			spawn(6)
				GfxReleaseImage(i)
				src.StasisFrozen=0

	flash(dur, _color, rampup)
		set waitfor = 0
		if(!src.client) return
		animate(src.client, color = _color, time = rampup, easing = ELASTIC_EASING)
		sleep(rampup)
		animate(src.client, color = null, time = dur)

	drunkeffect(dur)
		set waitfor = 0
		if(!client) return
		client.cpm_blur_size = 1
		CpmApply(client)
		sleep(dur)
		if(client)
			client.cpm_blur_size = 0
			CpmApply(client)

	Blind(var/duration=1000, startup = 2)
		if(!src.client) return
		animate(src.client, color = list(1,0,0, 0,1,0, 0,0,1, 1,1,1), time=startup)
		sleep(startup)
		animate(src.client, color = null, time=duration)

	Darkness(duration=100, affect = 5)
		if(!src.client) return
		animate(src.client, color = list(-1,-1,-1, -1,-1,-1, -1,-1,-1, -1,-1,-1), time=affect)
		sleep(affect)
		if(!src.client) return //can disconnect mid-sleep
		animate(src.client, color = null, time=duration)
