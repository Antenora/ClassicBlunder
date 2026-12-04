/obj/Turfs/Door/Map48
	Buildable = 0
	standing = TRUE
	layer = MOB_LAYER
	opacity = 0
	var/m48_step_ds = 1

/obj/Turfs/Door/Map48/New()
	..()
	if(m48_side && isturf(loc))
		var/turf/T = loc
		T.m48_edge |= m48_side

/obj/Turfs/Door/Map48/Click()
	if(Map48MechLinked(src))
		if(usr && usr.client && get_dist(usr, src) <= 1)
			usr << "It won't budge. Something else must work it."
		return
	..()

/obj/Turfs/Door/Map48/MouseEntered(location, control, params)
	if(!Map48MechLinked(src))
		return ..()
	if(!usr || !usr.client || get_dist(usr, src) > 1)
		return
	CursorHover(src, "locked")

/obj/Turfs/Door/Map48/Open()
	density = 0
	opacity = 0
	Map48MechRun(src, 1, m48_step_ds)

/obj/Turfs/Door/Map48/Close()
	density = initial(density)
	opacity = 0
	Map48MechRun(src, 0, m48_step_ds)

/obj/Turfs/Sign/Map48
	Buildable = 0
	standing = TRUE
	layer = MOB_LAYER

/obj/Turfs/Sign/Map48/New()
	..()
	if(m48_side && isturf(loc))
		var/turf/T = loc
		T.m48_edge |= m48_side

mob/var/tmp/list/m48_sign_wait

/proc/Map48SignAskText(mob/M, obj/O)
	if(!M || !M.client || !O)
		return
	if(M.m48_sign_wait)
		M.m48_sign_wait += O
		return
	M.m48_sign_wait = list(O)
	spawn(0)
		var/t = M.HUDTextPrompt("What do you want to write on the sign?")
		var/list/L = M ? M.m48_sign_wait : null
		if(M)
			M.m48_sign_wait = null
		if(!isnull(t) && L)
			for(var/obj/S in L)
				S.desc = t

/obj/MapProp/Map48Mech/Hatch
	var/m48_open = 0
	var/tmp/m48_busy = 0

/obj/MapProp/Map48Mech/Hatch/Click()
	if(!usr || !usr.client || get_dist(usr, src) > 1 || m48_busy)
		return
	m48_busy = 1
	spawn(6)
		m48_busy = 0
	m48_open = !m48_open
	density = m48_open ? 1 : initial(density)
	Map48MechRun(src, m48_open, m48_step_ds)
