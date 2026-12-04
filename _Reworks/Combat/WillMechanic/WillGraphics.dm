obj/Effects/SpiritCommandFX
	Lifetime = -1
	Grabbable = 0
	Destructable = 0
	Savable = 0
	gfx_transient_visual = 1
	mouse_opacity = 0
	layer = EFFECTS_LAYER
	appearance_flags = RESET_COLOR | RESET_ALPHA | RESET_TRANSFORM

	proc/Play(mob/User, FXIcon, FXState, FXColor, Duration, FXScale, OffsetX, OffsetY)
		if(!User || !FXIcon)
			del src
			return
		Target = User
		icon = FXIcon
		icon_state = FXState
		color = FXColor
		var/icon/art = icon(FXIcon, FXState)
		pixel_x = (32 - art.Width()) / 2 + OffsetX
		pixel_y = (32 - art.Height()) / 2 + OffsetY
		transform = matrix() * FXScale
		User.vis_contents += src
		animate(src, alpha = 0, time = max(1, Duration), transform = matrix() * (FXScale * 1.4))
		spawn(max(1, Duration) + 1)
			if(src)
				EffectFinish()
				del src

obj/Skills/Buffs/SpiritCommands
	var/SpiritFXIcon = 'Icons/Effects/KenShockwave.dmi'
	var/SpiritFXState = ""
	var/SpiritFXColor = "#FFD966"
	var/SpiritFXDuration = 10 //deciseconds timer, so 10 = 1 second
	var/SpiritFXScale = 0.25
	var/SpiritFXOffsetX = 0
	var/SpiritFXOffsetY = 0

	proc/PlaySpiritGraphics(mob/User)
		if(!User || !SpiritFXIcon) return
		var/obj/Effects/SpiritCommandFX/F = new
		F.Play(User, SpiritFXIcon, SpiritFXState, SpiritFXColor, SpiritFXDuration, SpiritFXScale, SpiritFXOffsetX, SpiritFXOffsetY)



mob/proc/GetActiveSpiritCommands() // for CharacterCard
	var/list/out = list()
	RefreshSpiritCommandStates()

	if(SpiritNextDamageMult > 1)
		if(SpiritNextDamageMult >= 2.2)
			for(var/obj/Skills/Buffs/SpiritCommands/Instant/Soul/S in src)
				out += S
				break
		else
			for(var/obj/Skills/Buffs/SpiritCommands/Instant/Valor/V in src)
				out += V
				break

	if(SpiritFlashReady || SpiritFlashUntil)
		for(var/obj/Skills/Buffs/SpiritCommands/Instant/Flash/F in src)
			out += F
			break

	if(SpiritBullseyeReady || SpiritBullseyeUntil)
		for(var/obj/Skills/Buffs/SpiritCommands/Instant/Bullseye/B in src)
			out += B
			break

	if(SpiritPersistReady || SpiritPersistUntil)
		for(var/obj/Skills/Buffs/SpiritCommands/Instant/Persist/P in src)
			out += P
			break

	return out

// WILL METER
//SPIRAL TYPE


client/var/tmp
	willMeterShownFrame = -1
	willMeterTargetFrame = 0
	willMeterAnimating = FALSE

	willMeterVisible = FALSE


obj/WillMeter
	mouse_opacity = 0
	plane = HUD_PLANE
	var/tmp/last_fill_state = -1
obj/WillMeter/Back
	icon = 'willgauge_spiral_back.png'
	layer = 1
obj/WillMeter/Fill
	icon = 'willgauge_spiral_fill.dmi'
	icon_state = "0"
	layer = 2
obj/WillMeter/Rainbow
	icon = 'willgauge_spiral_fill_rainbow.dmi'
	icon_state = "1"
	layer = 3
	alpha = 0


client/var/tmp
	obj/WillMeter/willMeterBack
	obj/WillMeter/willMeterFill
	obj/WillMeter/willMeterRainbow


client/var/tmp/willMeterResourcesLoaded = FALSE

client/proc/LoadWillMeterResources()
	if(willMeterResourcesLoaded)
		return

	willMeterResourcesLoaded = TRUE

	src << load_resource(
		'willgauge_spiral_back.png',
		'willgauge_spiral_fill.dmi',
		'willgauge_spiral_fill_rainbow.dmi',
		-1
	)


client/proc/AnimateWillMeter()
	set waitfor = 0
	if(willMeterAnimating) return
	willMeterAnimating = TRUE

	while(willMeterShownFrame != willMeterTargetFrame)
		if(!mob || !mob.WillPowered() || !willMeterFill || !willMeterRainbow)
			break
		if(willMeterShownFrame < willMeterTargetFrame)
			willMeterShownFrame++
		else
			willMeterShownFrame--
		SetWillMeterFrame(willMeterShownFrame)
		sleep(1)
	willMeterAnimating = FALSE


client/proc/InitializeWillMeter()
	LoadWillMeterResources()
	if(willMeterBack && willMeterFill && willMeterRainbow)
		return
	willMeterBack = new /obj/WillMeter/Back()
	willMeterFill = new /obj/WillMeter/Fill()
	willMeterRainbow = new /obj/WillMeter/Rainbow()


client/proc/SetWillMeterFrame(frame)
	if(!willMeterFill || !willMeterRainbow)
		return

	frame = clamp(round(frame), 0, 40)

	var/first_state = clamp(frame, 0, 20)
	var/second_state = 1 + clamp(frame - 20, 0, 20)

	if(willMeterFill.last_fill_state != first_state)
		willMeterFill.last_fill_state = first_state
		willMeterFill.icon_state = "[first_state]"
	if(willMeterRainbow.last_fill_state != second_state)
		willMeterRainbow.last_fill_state = second_state
		willMeterRainbow.icon_state = "[second_state]"

	var/rainbow_alpha = frame > 20 ? 255 : 0
	if(willMeterRainbow.alpha != rainbow_alpha)
		willMeterRainbow.alpha = rainbow_alpha


client/proc/updateWillMeter()
	if(!mob || !mob.WillPowered())
		HideWillMeter()
		return

	InitializeWillMeter()
	ShowWillMeter()

	var/will = clamp(mob.Will, 100, 220)

	willMeterTargetFrame = clamp(round((will - 100) / 3), 0, 40)

	if(willMeterShownFrame < 0)
		willMeterShownFrame = willMeterTargetFrame

	SetWillMeterFrame(willMeterShownFrame)
	AnimateWillMeter()
	GameUIHudMeters()



client/proc/ShowWillMeter()
	if(willMeterVisible)
		return
	willMeterVisible = TRUE
	GameUIHudMeters()


client/proc/HideWillMeter()
	if(!willMeterVisible)
		return
	willMeterVisible = FALSE
	GameUIHudMeters()
