#define ICON_NATIVE_DLL "_Native/cbicons.dll"
#define ICON_NATIVE_DIR "data/cbicons/"
#define ICON_NATIVE_ERROR_LOG_CAP 20

var/global/iconNativeState = 0
var/global/iconNativeScope = 0
var/global/iconNativeSrcSerial = 0
var/global/iconNativeOutSerial = 0
var/global/iconNativeBatchSerial = 0
var/global/iconNativeFaceSerial = 0
var/global/iconNativeErrors = 0
var/global/list/iconNativeSrc = list()
var/global/list/iconNativePending = list()
var/global/list/iconNativeDims = list()

/datum/icon_native_out
	var/name
	var/res
	var/done = 0
	var/list/waiting

/proc/IconNativeReady()
	if(iconNativeState)
		return iconNativeState > 0
	if(!fexists(ICON_NATIVE_DLL))
		IconNativeFail("[ICON_NATIVE_DLL] is missing")
		return 0
	var/r
	try
		r = call_ext(ICON_NATIVE_DLL, "byond:IconStats")()
	catch(var/exception/E)
		IconNativeFail("[ICON_NATIVE_DLL] did not load ([E])")
		return 0
	if(!findtext("[r]", "sources="))
		IconNativeFail("[ICON_NATIVE_DLL] answered '[r]'")
		return 0
	fdel(ICON_NATIVE_DIR)
	iconNativeState = 1
	return 1

/proc/IconNativeFail(why)
	iconNativeState = -1
	var/msg = "ICON NATIVE FAILURE: [why]. Composited cliff faces and the HD2D far blur are skipped until cbicons.dll is fixed."
	world.log << msg
	Log("Admin", msg)

/proc/IconNativeError(why)
	iconNativeErrors++
	if(iconNativeErrors > ICON_NATIVE_ERROR_LOG_CAP)
		return
	var/msg = "ICON NATIVE ERROR [iconNativeErrors]: [why]"
	world.log << msg
	if(iconNativeErrors == 1 || iconNativeErrors == ICON_NATIVE_ERROR_LOG_CAP)
		Log("Admin", msg)

/proc/IconNativeNum(v)
	if(v == round(v))
		return "[v]"
	return num2text(v, 9)

/proc/IconNativeSrc(res)
	if(!res || !IconNativeReady())
		return null
	var/rk = "\ref[res]"
	var/p = iconNativeSrc[rk]
	if(p)
		return p
	p = ICON_NATIVE_DIR + "src/[++iconNativeSrcSerial].dmi"
	if(!fcopy(res, p))
		IconNativeError("could not export [res] for compositing")
		return null
	iconNativeSrc[rk] = p
	return p

/proc/IconNativeDims(res)
	var/rk = "\ref[res]"
	var/list/d = iconNativeDims[rk]
	if(d)
		return d
	var/p = IconNativeSrc(res)
	if(!p)
		return null
	var/r = call_ext(ICON_NATIVE_DLL, "byond:IconDims")(p)
	if(!istext(r) || copytext(r, 1, 5) == "ERR ")
		IconNativeError("IconDims: [r]")
		return null
	var/list/wh = splittext(r, " ")
	d = list(text2num(wh[1]), text2num(wh[2]))
	iconNativeDims[rk] = d
	return d

/proc/IconNativeRun(prog)
	if(!IconNativeReady())
		return null
	var/r = call_ext(ICON_NATIVE_DLL, "byond:IconRun")(prog)
	if(!istext(r))
		IconNativeError("no answer from IconRun")
		return null
	if(copytext(r, 1, 5) == "ERR ")
		IconNativeError(copytext(r, 5))
		return null
	return r

/proc/IconNativeOut()
	var/datum/icon_native_out/O = new
	O.name = "o[++iconNativeOutSerial]"
	return O

/proc/IconNativeQueue(list/outs)
	for(var/datum/icon_native_out/O in outs)
		iconNativePending += O
	if(!iconNativeScope)
		IconNativeFlush()

/proc/IconNativeFailed(datum/icon_native_out/O)
	return istype(O) && O.done && !O.res

/proc/IconNativeImage(datum/icon_native_out/O, lay)
	if(!O || (O.done && !O.res))
		return null
	var/image/I = image(O.res)
	I.layer = lay
	if(!O.done)
		if(!O.waiting)
			O.waiting = list()
		O.waiting += I
	return I

/proc/IconNativeWrite(p)
	return call_ext(ICON_NATIVE_DLL, "byond:IconFlush")(p)

/proc/IconNativeImport(p)
	. = fcopy_rsc(file(p))
	fdel(p)

/proc/IconNativeWriteIcon(list/P, r)
	if(!IconNativeReady())
		return null
	var/p = ICON_NATIVE_DIR + "out/w[++iconNativeBatchSerial].dmi"
	P += "W\t[r]\t[p]"
	if(isnull(IconNativeRun(jointext(P, "\n"))))
		return null
	. = IconNativeImport(p)
	if(!.)
		IconNativeError("could not import [p]")

/proc/IconNativeFlush()
	if(!iconNativePending.len)
		return
	var/list/outs = iconNativePending
	iconNativePending = list()
	var/p = ICON_NATIVE_DIR + "out/[++iconNativeBatchSerial].dmi"
	var/r = IconNativeWrite(p)
	var/S = null
	if(!istext(r) || r == "0" || copytext(r, 1, 5) == "ERR ")
		IconNativeError("IconFlush: [r]")
	else
		S = IconNativeImport(p)
		if(!S)
			IconNativeError("could not import [p]")
	for(var/datum/icon_native_out/O in outs)
		O.done = 1
		if(S)
			O.res = fcopy_rsc(icon(S, O.name))
		for(var/image/I in O.waiting)
			I.icon = O.res
		O.waiting = null


