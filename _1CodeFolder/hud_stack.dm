/obj/hud
	plane = HUD_PLANE
	var/tmp/client/client
	proc/Place()

/obj/bar
	plane = HUD_PLANE
	var/tmp/client/client
	proc/Place()

client/var/list/hud_ids = list()

client/proc/add_hud(id, atom/movable/a)
	screen += hud_ids[id] = a
	return a

client/proc/remove_hud(id)
	if(hud_ids[id])
		hud_ids[id].alpha = 0
		screen -= hud_ids[id]
		mob.contents -= hud_ids[id]
		hud_ids -= id

/mob/proc/hudIsLive(option, path, toss_obj, var_callback)
	if(client.hud_ids[option])
		return TRUE
	client.add_hud(option, new path(client, option))
	return FALSE
