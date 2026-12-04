#define PERDITION_DAPPLE_BLANK_OFFSET 4096

globalTracker
	var/tmp
		PERDITION_DAPPLE_SYNC_DS = 10

obj/MapProp/var/tmp
	perdition_dapple_icon
	perdition_dapple_icon_state
	perdition_dapple_file

/obj/perdition_sun_shadow/var/tmp
	obj/perdition_dapple_host/perdition_dapple_host
	perdition_dapple_file
	perdition_dapple_state
	perdition_dapple_crown
	perdition_dapple_key
	list/perdition_dapple_low
	perdition_dapple_cut = 0

var/list/perdition_dapple_rows
var/list/perdition_dapple_masks = list()
var/perdition_dapple_pass = 0
var/perdition_dapple_count = 0
var/perdition_dapple_swaying = 0
var/datum/perdition_dapple_listener/perdition_dapple_listener
var/perdition_dapple_boot = PerditionDappleBoot()

/datum/perdition_dapple_listener

/datum/perdition_dapple_listener/proc/PerditionSunStepped(datum/perdition_sun/S, glide_ds)
	spawn(2)
		PerditionDappleSweep(1)

/obj/perdition_dapple_host
	mouse_opacity = 0
	density = 0
	Savable = 0
	gfx_transient_visual = 1
	appearance_flags = PIXEL_SCALE
	vis_flags = VIS_INHERIT_PLANE | VIS_INHERIT_LAYER | VIS_INHERIT_DIR
	var/tmp/obj/crown

/obj/perdition_dapple_host/New()
	..(null)
	loc = null
	filters = filter(type = "alpha", icon = PerditionSunCutMask(), x = PERDITION_DAPPLE_BLANK_OFFSET)

proc/PerditionDappleBoot()
	spawn(140)
		perdition_dapple_listener = new
		PerditionSunListen(perdition_dapple_listener)
		_PerditionDappleLoop()
	return 1

proc/_PerditionDappleLoop()
	set waitfor = 0
	set background = 1
	var/n = 0
	while(1)
		if(glob && !WorldLoading)
			PerditionDappleSweep(++n % 10 == 0)
		sleep(max(1, glob ? glob.PERDITION_DAPPLE_SYNC_DS : 10))

proc/PerditionDappleRows()
	if(!perdition_dapple_rows)
		var/list/R = list()
		var/list/S = PerditionDappleSource()
		for(var/k in S)
			var/list/e = S[k]
			var/f = e["icon"]
			if(!f || !findtext("[f]", "Perdition/Dapple"))
				continue
			for(var/st in splittext(e["states"], " "))
				R["[k]|[st]"] = f
		perdition_dapple_rows = R
	return perdition_dapple_rows

proc/PerditionDappleFileOf(obj/MapProp/O)
	if(O.perdition_dapple_icon != O.icon || O.perdition_dapple_icon_state != O.icon_state)
		O.perdition_dapple_icon = O.icon
		O.perdition_dapple_icon_state = O.icon_state
		O.perdition_dapple_file = O.icon ? PerditionDappleRows()["[O.icon]|[O.icon_state]"] : null
	return O.perdition_dapple_file

proc/PerditionDappleMask(f, st)
	var/k = "[f]|[st]"
	var/m = perdition_dapple_masks[k]
	if(!m)
		m = fcopy_rsc(icon(f, st, SOUTH, 1))
		perdition_dapple_masks[k] = m
	return m

proc/PerditionDappleOwnFilter(F)
	var/n = F:name
	return n == "perditiondapple" || n == "perditiondapplecut"

proc/PerditionDappleFilters(obj/perdition_sun_shadow/D)
	if(!istype(D) || !D.perdition_dapple_file)
		return list()
	D.perdition_dapple_key = D.filter_key
	var/list/fl = list(filter(type = "alpha", name = "perditiondapple", icon = PerditionDappleMask(D.perdition_dapple_file, D.perdition_dapple_state)))
	var/list/low = D.perdition_dapple_low
	if(D.perdition_dapple_cut && low)
		fl += filter(type = "alpha", name = "perditiondapplecut", icon = low[1], x = low[2], y = low[3])
	return fl

proc/PerditionDappleApply(obj/MapProp/O, obj/perdition_sun_shadow/D, f, st, deep)
	var/obj/K = O.gfx_sway_crown_obj
	var/stale = D.perdition_dapple_file != f || D.perdition_dapple_state != st || D.perdition_dapple_crown != K || D.perdition_dapple_key != D.filter_key
	if(!stale && deep)
		stale = !D.filters["perditiondapple"] || (D.perdition_dapple_cut && !D.filters["perditiondapplecut"])
	if(stale)
		var/low = (K && O.filters) ? O.filters["leafsway_low"] : null
		D.perdition_dapple_file = f
		D.perdition_dapple_state = st
		D.perdition_dapple_crown = K
		D.perdition_dapple_cut = low ? 1 : 0
		D.perdition_dapple_low = low ? list(low:icon, low:x, low:y) : null
		var/list/fl = PerditionDappleFilters(D)
		for(var/F in D.filters)
			if(!PerditionDappleOwnFilter(F))
				fl += F
		D.filters = fl
	if(!D.perdition_dapple_cut)
		K = null
	var/obj/perdition_dapple_host/X = D.perdition_dapple_host
	if(K)
		if(!X)
			X = new
			D.perdition_dapple_host = X
		if(X.icon != f || X.icon_state != st)
			X.icon = f
			X.icon_state = st
		if(!(X in D.vis_contents))
			D.vis_contents += X
		if(X.crown != K)
			X.vis_contents.Cut()
			X.vis_contents += K
			X.crown = K
		return 2
	if(X && X.crown)
		X.vis_contents.Cut()
		X.crown = null
		D.vis_contents -= X
	return 1

proc/PerditionDappleClear(obj/perdition_sun_shadow/D)
	if(!D)
		return
	if(D.perdition_dapple_file || D.filters["perditiondapple"] || D.filters["perditiondapplecut"])
		var/list/fl = list()
		for(var/F in D.filters)
			if(!PerditionDappleOwnFilter(F))
				fl += F
		D.filters = fl
	D.perdition_dapple_file = null
	D.perdition_dapple_state = null
	D.perdition_dapple_crown = null
	D.perdition_dapple_key = null
	D.perdition_dapple_low = null
	D.perdition_dapple_cut = 0
	var/obj/perdition_dapple_host/X = D.perdition_dapple_host
	if(X)
		X.vis_contents.Cut()
		X.crown = null
		D.vis_contents -= X

proc/PerditionDappleHolds(obj/perdition_sun_shadow/D)
	return D && (D.perdition_dapple_file || (D.perdition_dapple_host && D.perdition_dapple_host.crown))

proc/PerditionDappleSyncShadow(obj/MapProp/O, obj/perdition_sun_shadow/D, f, deep)
	if(!D)
		return 0
	if(f && D.alpha)
		return PerditionDappleApply(O, D, f, O.icon_state, deep)
	if(PerditionDappleHolds(D))
		PerditionDappleClear(D)
	return 0

proc/PerditionDappleSync(obj/MapProp/O, deep)
	var/f = isturf(O.loc) ? PerditionDappleFileOf(O) : null
	var/got = PerditionDappleSyncShadow(O, O.perdition_shadow, f, deep)
	if(O.perdition_shadow_far)
		got = max(got, PerditionDappleSyncShadow(O, O.perdition_shadow_far, f, deep))
	return got

proc/PerditionDappleSweep(deep = 0)
	var/pass = ++perdition_dapple_pass
	var/n = 0
	var/sway = 0
	for(var/obj/MapProp/O in perdition_sun_casters)
		if(pass != perdition_dapple_pass)
			return
		if(!O.perdition_shadow)
			continue
		var/g = PerditionDappleSync(O, deep)
		if(g)
			n++
		if(g == 2)
			sway++
		if(world.tick_usage > 60)
			sleep(world.tick_lag)
	perdition_dapple_count = n
	perdition_dapple_swaying = sway
