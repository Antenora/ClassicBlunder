var/global/list/gameui_load_tips = list(
	"Press {menu} to open the Menu. Your Character, Skills, Inventory and Options all wait there.",
	"Your hotbar keys, {hotbar1} through {hotbar12}, fire the skills you slot there.",
	"Tap {zanzoken} to Zanzoken out of harm's way. {dragondash} dashes in, and {reversedash} dashes back out.",
	"Hold {guard} to Guard, and hold {charge} to charge your energy.",
	"Press {powerup} to Power Up and {powerdown} to Power Down.",
	"{targetswitch} switches targets. {autoattack} toggles Auto Attack.",
	"{grab} grabs your foe, and {toss} tosses them.",
	"When your Ougi gauge is full, press {ougi} to unleash it.",
	"Press {interact} to interact with people and things nearby.",
	"Belt slots {item1} to {item4} keep items ready for a pinch.",
	"Every key can be rebound in Options.",
	"Chat has All, Combat, IC and OOC tabs, and the RP button opens a roomy box for longer posts.",
	"Prefer a closer view? Turn on the 2x map zoom in Options.",
	"Lamps, braziers and hearths light the streets after dark, and shadows follow the sun across the day.")

/proc/GameUILoadTipText(mob/M, i)
	if(i < 1 || i > gameui_load_tips.len)
		return null
	var/t = gameui_load_tips[i]
	var/at = findtext(t, "{")
	while(at)
		var/close = findtext(t, "}", at)
		if(!close)
			return null
		var/action = copytext(t, at + 1, close)
		var/key = M ? M.KeybindKey(action) : ""
		if(!key)
			return null
		t = copytext(t, 1, at) + KeyDisplay(key) + copytext(t, close + 1)
		at = findtext(t, "{")
	return t

/proc/GameUILoadNextTip(mob/M, from)
	var/n = gameui_load_tips.len
	for(var/k = 1 to n)
		var/i = ((from + k - 1) % n) + 1
		if(GameUILoadTipText(M, i))
			return i
	return 0
