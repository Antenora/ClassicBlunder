/obj/MapProp/Map48Mech/Chest
	var/m48_slots = 20
	var/tmp/m48_lid = 0
	var/tmp/m48_users = 0

/obj/MapProp/Map48Mech/Chest/proc/Lid(open)
	open = open ? 1 : 0
	if(open == m48_lid)
		return
	m48_lid = open
	Map48MechRun(src, open, m48_step_ds)

/proc/Map48ChestCount(obj/MapProp/Map48Mech/Chest/C)
	var/n = 0
	for(var/obj/Items/I in C)
		n++
	return n

/proc/Map48ChestLabel(obj/Items/I)
	return I.Stackable ? "[I.name] x[Commas(max(0, I.TotalStack))]" : "[I.name]"

/proc/Map48ChestMenu(list/items)
	var/list/menu = list()
	for(var/obj/Items/I in items)
		var/k = Map48ChestLabel(I)
		var/n = 2
		while(menu[k])
			k = "[Map48ChestLabel(I)] ([n++])"
		menu[k] = I
	return menu

/obj/MapProp/Map48Mech/Chest/Click()
	if(!usr || !usr.client || get_dist(usr, src) > 1)
		return
	var/mob/M = usr
	spawn(0)
		Browse(M)

/obj/MapProp/Map48Mech/Chest/proc/CanOpen(mob/M)
	if(!Password || DoorKeyMatch(M, src))
		return 1
	var/g = M.HUDTextPrompt("Chest Password")
	return (!isnull(g) && g == Password) ? 1 : 0

/obj/MapProp/Map48Mech/Chest/proc/Near(mob/M)
	return M && M.client && isturf(loc) && get_dist(M, src) <= 1

/obj/MapProp/Map48Mech/Chest/proc/Browse(mob/M)
	if(!CanOpen(M))
		if(M)
			M << "The [name] is locked."
		return
	if(!Near(M))
		return
	m48_users++
	if(!m48_lid)
		Lid(1)
		sleep(max(0, length(Map48MechRowStates(src)) - 1) * m48_step_ds)
	while(Near(M))
		var/pick = Ask(M, "[Map48ChestCount(src)] of [m48_slots] slots used.", "[name]", null, "confirm", null, 1, "Take", "Store", "Close")
		if(!Near(M))
			break
		if(pick == "Take")
			Take(M)
		else if(pick == "Store")
			Store(M)
		else
			break
	m48_users = max(0, m48_users - 1)
	if(!m48_users)
		Lid(0)

/obj/MapProp/Map48Mech/Chest/proc/Take(mob/M)
	var/list/held = list()
	for(var/obj/Items/I in src)
		held += I
	if(!held.len)
		M << "The [name] is empty."
		return
	var/list/menu = Map48ChestMenu(held)
	var/k = Ask(M, "Take which item?", "[name]", null, "pick", menu, 1)
	var/obj/Items/I = k ? menu[k] : null
	if(!I || I.loc != src || !Near(M))
		return
	if(!M.CanPickupItem(I))
		M.CheckInventoryFull(I)
		return
	var/what = Map48ChestLabel(I)
	var/info = ExtractInfo(I)
	M.GiveOrDrop(I)
	M.OMessage(10, "[M] takes [what] from the [name].", "[M]([M.key]) takes [info] from the [name] at ([x],[y],[z]).")

/obj/MapProp/Map48Mech/Chest/proc/Storable(mob/M)
	var/list/out = list()
	for(var/p in gameui_inv_pages)
		for(var/obj/Items/I in M.GameUIInvItems(p))
			if(I.loc == M && GameUIInvDroppable(I) && !(I in out))
				out += I
	return out

/obj/MapProp/Map48Mech/Chest/proc/StackOf(obj/Items/I)
	if(!I.Stackable)
		return null
	for(var/obj/Items/E in src)
		if(E.type == I.type && E.Stackable && E.CraftQuality == I.CraftQuality && E.metal_id == I.metal_id && E.TotalStack + I.TotalStack <= INV_STACK_MAX)
			return E
	return null

/obj/MapProp/Map48Mech/Chest/proc/Store(mob/M)
	var/list/can = Storable(M)
	if(!can.len)
		M << "You carry nothing that can go in the [name]."
		return
	var/list/menu = Map48ChestMenu(can)
	var/k = Ask(M, "Store which item?", "[name]", null, "pick", menu, 1)
	var/obj/Items/I = k ? menu[k] : null
	if(!I || I.loc != M || !GameUIInvDroppable(I) || !Near(M))
		return
	var/what = Map48ChestLabel(I)
	var/info = ExtractInfo(I)
	var/obj/Items/E = StackOf(I)
	if(E)
		E.TotalStack += I.TotalStack
		E.suffix = "[E.TotalStack]"
		del I
	else
		if(Map48ChestCount(src) >= m48_slots)
			M << "The [name] is full."
			return
		I.loc = src
	if(M.client)
		M.client.BuildInvPage()
	M.OMessage(10, "[M] stores [what] in the [name].", "[M]([M.key]) stores [info] in the [name] at ([x],[y],[z]).")
