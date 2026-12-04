#define GAMEUI_WARM_BATCH 4
#define GAMEUI_WARM_STEP 1
#define GAMEUI_WARM_DELAY 20

var/global/gameui_server_warm = 0
var/global/list/gameui_warm_screens = list("hub", "character", "skills", "inventory", "options", "technology", "popup")

/world/New()
	. = ..()
	spawn(GAMEUI_WARM_DELAY)
		GameUIWarmServer()

/proc/GameUIWarmServer()
	if(gameui_server_warm)
		return
	gameui_server_warm = 1
	GameUIArtLoad()
	sleep(world.tick_lag)
	GameUIScreen("hub")
	for(var/id in gameui_screens)
		GameUIDoc(id)
		sleep(world.tick_lag)
	GameUIElTables("technology", /proc/GameUITechBoardEls, /proc/GameUITechBoardKeys)
	sleep(world.tick_lag)
	GameUIKeyCapTable("1080")
	sleep(world.tick_lag)
	GameUITechBenchRows("Engineer")
	gameui_server_warm = 2

/atom/movable/gameui_warm
	plane = GAMEUI_PLANE
	layer = 0
	alpha = 0
	mouse_opacity = 0
	screen_loc = "1:0,1:0"
	appearance_flags = PIXEL_SCALE

/client/var/tmp/list/gameui_warmed = list()
/client/var/tmp/list/gameui_warm_pool = list()
/client/var/tmp/gameui_warm_key
/client/var/tmp/gameui_warm_token = 0

/client/GameUIViewChanged()
	..()
	GameUIWarmSoon()

/client/proc/GameUIWarmSoon()
	var/datum/gameui_state/S = gameui
	if(!S || !S.geo)
		return
	var/key = "[S.geo_key]"
	if(key == gameui_warm_key)
		return
	gameui_warm_key = key
	var/tok = ++gameui_warm_token
	spawn(GAMEUI_WARM_DELAY)
		if(tok == gameui_warm_token)
			GameUIWarmClient(tok)

/client/proc/GameUIWarmClient(tok)
	while(gameui_server_warm != 2)
		sleep(GAMEUI_WARM_DELAY)
		if(tok != gameui_warm_token)
			return
	var/list/todo = GameUIWarmList()
	if(!todo)
		return
	var/i = 1
	while(i <= todo.len)
		if(tok != gameui_warm_token)
			GameUIWarmEnd()
			return
		if(gameui && gameui.open && gameui.screen && gameui.screen.id != "title")
			GameUIWarmEnd()
			sleep(GAMEUI_WARM_DELAY)
			continue
		var/n = 0
		while(n < GAMEUI_WARM_BATCH && i <= todo.len)
			var/res = todo[i]
			i++
			if(gameui_warmed[res])
				continue
			gameui_warmed[res] = 1
			n++
			var/atom/movable/gameui_warm/O
			if(gameui_warm_pool.len >= n)
				O = gameui_warm_pool[n]
			else
				O = new
				gameui_warm_pool += O
			O.icon = res
			if(!(O in screen))
				screen += O
		if(n)
			sleep(GAMEUI_WARM_STEP)
	GameUIWarmEnd()

/client/proc/GameUIWarmEnd()
	for(var/atom/movable/gameui_warm/O in gameui_warm_pool)
		screen -= O
		O.icon = null

/client/proc/GameUIWarmList()
	var/datum/gameui_state/S = gameui
	if(!S || !S.geo)
		return null
	var/datum/gameui_state/W = new(src)
	var/list/out = list()
	for(var/id in gameui_warm_screens)
		var/list/d = GameUIDoc(id)
		if(!d)
			continue
		W.doc = d
		W.screen = GameUIScreen(id)
		W.geo = S.geo.Copy()
		if(!W.Factor())
			continue
		W.WarmItems(out)
		W.screen.WarmExtra(W, out)
	W.C = null
	return out

/datum/gameui_screen/proc/WarmExtra(datum/gameui_state/W, list/out)

/datum/gameui_screen/technology/WarmExtra(datum/gameui_state/W, list/out)
	var/list/bd = W.doc["board"]
	if(!bd)
		return
	var/datum/gameui_board/B = new(W, "technology", /proc/GameUITechBoardEls, /proc/GameUITechBoardKeys, bd)
	var/list/r = B.ClipRect()
	W.WarmRes(out, GameUIBlankIcon(r[3], r[4]), list(r[3], r[4]))
	W.WarmRes(out, B.MaskIcon(r[3], r[4]), list(r[3], r[4]))
	W.WarmRes(out, GameUIBlankIcon(W.geo["FW"], W.geo["FH"]), list(W.geo["FW"], W.geo["FH"]))
	var/datum/gameui_backdrop/K = new(W, bd["navy"])
	for(var/list/p in K.Plan())
		W.WarmRes(out, GameUIArt(p[1]), GameUIArtSize(p[1]))

/datum/gameui_state/proc/WarmRes(list/out, res, list/sz)
	if(!res || !sz)
		return
	for(var/list/c in GameUIChunks(res, sz[1], sz[2], geo["vw"], geo["vh"]))
		out[c[1]] = 1

/datum/gameui_state/proc/WarmItems(list/out)
	var/set_name = geo["set"]
	for(var/list/it in doc["items"])
		if(it["part"])
			switch(it["part"])
				if("hit")
					var/list/r = PartVariant(it["hitv"][set_name], it["anchor"])
					WarmRes(out, GameUIBlankIcon(r[3], r[4]), list(r[3], r[4]))
				if("follow")
					var/fk = it["follow_art"][set_name]["key"]
					WarmRes(out, GameUIArt(fk), GameUIArtSize(fk))
			continue
		var/stretch = it["stretch"]
		if(stretch == "field")
			for(var/list/f in GameUIFieldPieces(doc, geo))
				WarmRes(out, GameUIArt(f[1]), GameUIArtSize(f[1]))
			continue
		if(stretch == "column" || stretch == "ribbon")
			var/list/b = (stretch == "column") ? GameUIColumnArt(doc, geo) : GameUIRibbonArt(doc, geo)
			WarmRes(out, b[1], list(b[2], b[3]))
			continue
		if(it["hit"])
			var/list/h = it["hit"][set_name]
			WarmRes(out, GameUIBlankIcon(h[3], h[4]), list(h[3], h[4]))
			continue
		if(it["art"])
			var/list/vv = Variant(it["art"][set_name], it["anchor"])
			WarmRes(out, GameUIArt(vv[1]), GameUIArtSize(vv[1]))
			if(it["live_gauge"])
				var/list/masks = it["live_gauge"]["mask"][set_name]
				var/mk = masks[(masks.len == 1) ? 1 : VariantIndex(it["anchor"])]
				WarmRes(out, GameUIArt(mk), GameUIArtSize(mk))

#undef GAMEUI_WARM_BATCH
#undef GAMEUI_WARM_STEP
#undef GAMEUI_WARM_DELAY
