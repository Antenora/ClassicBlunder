#define AMBIENT_Z_FILE "Saves/ZAmbient.txt"

var/list/_ambient_kinds
var/list/_ambient_z_off
var/_ambient_boot = _AmbientBoot()

proc/_AmbientBoot()
	AmbientKinds()
	_AmbientZLoad()
	return 1

proc/AmbientKinds()
	if(!_ambient_kinds)
		_ambient_kinds = list("fireflies" = "Fireflies at night", "motes" = "Floating motes", "leaves" = "Drifting leaves", "ash" = "Ash and embers", "dust" = "Blowing dust", "bubbles" = "Bubbles", "petals" = "Petals from plants", "water_fog" = "Fog over water", "inland_fog" = "Inland fog")
	return _ambient_kinds

proc/AmbientAllowed(turf/T, kind)
	if(!T) return 1
	var/area/MapperZone/MZ = T.loc
	if(istype(MZ) && MZ.ambient_zone)
		var/v = MZ.ambient_zone[kind]
		if(!isnull(v)) return v
	if(!_ambient_z_off || T.z > _ambient_z_off.len) return 1
	var/list/Z = _ambient_z_off[T.z]
	return !(Z && Z[kind])

proc/AmbientZOn(z, kind)
	if(!_ambient_z_off || z > _ambient_z_off.len) return 1
	var/list/Z = _ambient_z_off[z]
	return !(Z && Z[kind])

proc/AmbientZOffCount(z)
	if(!_ambient_z_off || z > _ambient_z_off.len) return 0
	var/list/Z = _ambient_z_off[z]
	return Z ? Z.len : 0

proc/AmbientZSet(z, kind, on)
	if(!_ambient_z_off) _ambient_z_off = list()
	if(_ambient_z_off.len < z) _ambient_z_off.len = z
	var/list/Z = _ambient_z_off[z]
	if(on)
		if(Z)
			Z -= kind
			if(!Z.len) _ambient_z_off[z] = null
	else
		if(!Z)
			Z = list()
			_ambient_z_off[z] = Z
		Z[kind] = 1
	_AmbientZSave()
	AmbientChanged()

proc/_AmbientZSave()
	var/list/lines = list()
	if(_ambient_z_off)
		for(var/z = 1 to _ambient_z_off.len)
			var/list/Z = _ambient_z_off[z]
			for(var/k in Z)
				lines += "[z]\t[k]\toff"
	if(fexists(AMBIENT_Z_FILE))
		fdel(AMBIENT_Z_FILE)
	if(lines.len)
		text2file(jointext(lines, "\n"), AMBIENT_Z_FILE)

proc/_AmbientZLoad()
	_ambient_z_off = list()
	if(!fexists(AMBIENT_Z_FILE)) return
	var/list/K = AmbientKinds()
	for(var/line in splittext(file2text(AMBIENT_Z_FILE), "\n"))
		var/list/f = splittext(line, "\t")
		if(f.len < 3) continue
		var/z = text2num(f[1])
		var/k = trimtext(f[2])
		if(!isnum(z) || z < 1 || !(k in K) || trimtext(f[3]) != "off") continue
		z = round(z)
		if(_ambient_z_off.len < z) _ambient_z_off.len = z
		var/list/Z = _ambient_z_off[z]
		if(!Z)
			Z = list()
			_ambient_z_off[z] = Z
		Z[k] = 1

proc/AmbientChanged()
	Hd2dFirefliesClear()
	Hd2dFogClearCaches()
	for(var/client/C)
		C.hd2d_ambient_key = null

proc/AmbientZoneText(list/L)
	if(!L || !L.len) return ""
	var/list/out = list()
	for(var/k in L)
		out += "[k]=[L[k] ? 1 : 0]"
	return jointext(out, ",")

proc/AmbientZoneParse(t)
	var/list/K = AmbientKinds()
	var/list/L = list()
	for(var/part in splittext("[t]", ","))
		var/eq = findtext(part, "=")
		if(!eq) continue
		var/k = trimtext(copytext(part, 1, eq))
		if(!(k in K)) continue
		L[k] = text2num(copytext(part, eq + 1)) ? 1 : 0
	return L.len ? L : null

proc/AmbientZoneSummary(list/L)
	return (L && L.len) ? "[L.len] set" : "follows Z"

proc/AmbientZoneMenu(mob/M, datum/build_zone_def/D)
	var/list/K = AmbientKinds()
	while(M && D)
		var/list/menu = list()
		for(var/k in K)
			var/v = D.ambient ? D.ambient[k] : null
			menu["[K[k]]: [isnull(v) ? "FOLLOW Z" : (v ? "ON" : "OFF")]"] = k
		menu["Done"] = "done"
		var/c = Ask(M, "Ambient effects in \"[D.name]\". FOLLOW Z uses the Z plane's setting.", "Zone Ambient", null, "pick", menu, 1)
		if(!c || menu[c] == "done") return
		var/k = menu[c]
		var/list/opts = list("Follow the Z plane" = "z", "On" = "on", "Off" = "off")
		var/s = Ask(M, "[K[k]] in \"[D.name]\"?", "Zone Ambient", null, "pick", opts, 1)
		if(!s) continue
		var/pick = opts[s]
		if(pick == "z")
			if(D.ambient)
				D.ambient -= k
				if(!D.ambient.len) D.ambient = null
		else
			if(!D.ambient) D.ambient = list()
			D.ambient[k] = (pick == "on") ? 1 : 0
		if(D.inst) D.inst.ambient_zone = D.ambient
		AmbientChanged()
		M << "\"[D.name]\": [K[k]] [pick == "z" ? "follows the Z plane" : uppertext(pick)]."

mob/Mapper/verb/Z_Ambient()
	set category = "Mapper"
	var/list/K = AmbientKinds()
	var/turf/here = get_turf(usr)
	var/list/planes = list()
	for(var/zz = 1 to world.maxz)
		var/n = AmbientZOffCount(zz)
		planes["Z [zz][n ? " - [n] off" : ""][(here && here.z == zz) ? " (you are here)" : ""]"] = zz
	var/pick = Ask(usr, "Which Z plane? Custom zones on it can set any effect their own way.", "Z Ambient", null, "pick", planes, 1)
	if(!pick || !planes[pick]) return
	var/z = planes[pick]
	while(usr)
		var/list/menu = list()
		for(var/k in K)
			menu["[K[k]]: [AmbientZOn(z, k) ? "ON" : "OFF"]"] = k
		menu["Done"] = "done"
		var/c = Ask(usr, "Ambient effects on Z [z]. Pick one to switch it.", "Z Ambient", null, "pick", menu, 1)
		if(!c || menu[c] == "done") return
		var/k = menu[c]
		var/on = !AmbientZOn(z, k)
		AmbientZSet(z, k, on)
		usr << "Z [z]: [K[k]] [on ? "ON" : "OFF"]."
		Log("Mapper", "[usr] ([usr.ckey]) set Z [z] ambient [k] [on ? "on" : "off"].", 1)
