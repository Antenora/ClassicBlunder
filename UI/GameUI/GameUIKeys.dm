#define GAMEUI_REPEAT_FIRST 3
#define GAMEUI_REPEAT_STEP 1

/datum/gameui_state/var/game_macro = "macro"
/datum/gameui_state/var/keys_on = 0
/datum/gameui_state/var/list/actions = list()
/datum/gameui_state/var/list/held = list()
/datum/gameui_state/var/press_token = 0
/datum/gameui_state/proc/MenuKeys(list/base)
	var/list/out = list()
	for(var/k in base)
		out[lowertext(k)] = base[k]
	if(C.mob)
		for(var/id in list("north", "south", "east", "west"))
			for(var/slot = 1 to 2)
				var/key = C.mob.KeybindKey(id, slot)
				if(!key || out[lowertext(key)])
					continue
				out[lowertext(key)] = (id == "north") ? "UP" : ((id == "south") ? "DOWN" : ((id == "east") ? "RIGHT" : "LEFT"))
	if(screen)
		screen.KeyMap(C, src, out)
	return out

/datum/gameui_state/proc/KeysToMenu()
	actions = MenuKeys(doc["keys"])
	held = list()
	if(keys_on)
		return
	keys_on = 1
	winset(C, "mainwindow", "macro=[GAMEUI_MACRO_SET]")

/datum/gameui_state/proc/KeysToGame()
	held = list()
	if(C && C.mob && C.mob.load_hold)
		keys_on = 0
		return
	if(!keys_on)
		return
	keys_on = 0
	winset(C, "mainwindow", "macro=[game_macro]")

/datum/gameui_state/proc/Press(k)
	if(!open)
		return
	if(C && C.GameUICardKey(k))
		return
	if(screen && screen.RawKey(C, src, k, 1))
		return
	var/act = actions[lowertext(k)]
	if(!act || act == "NONE")
		return
	var/tok = ++press_token
	held[lowertext(k)] = tok
	Key(act)
	if(act != "UP" && act != "DOWN")
		return
	spawn(GAMEUI_REPEAT_FIRST)
		while(open && held[lowertext(k)] == tok)
			Key(act)
			sleep(GAMEUI_REPEAT_STEP)

/datum/gameui_state/proc/Unpress(k)
	if(open && screen)
		screen.RawKey(C, src, k, 0)
	held -= lowertext(k)

/client/verb/gameui_press(k as text)
	set hidden = 1
	set instant = 1
	if(gameui)
		gameui.Press(k)

/client/verb/gameui_release(k as text)
	set hidden = 1
	set instant = 1
	if(gameui)
		gameui.Unpress(k)
