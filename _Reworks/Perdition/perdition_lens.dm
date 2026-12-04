globalTracker
	var/tmp
		PERDITION_VIGNETTE_DAY = 0.72
		PERDITION_VIGNETTE_DARK = 0.7
		PERDITION_VIGNETTE_CAVE = 0.7
		PERDITION_VIGNETTE_INNER = 0.35
		PERDITION_VIGNETTE_OUTER = 1.35
		PERDITION_VIGNETTE_SIZE = 128

var/global/list/perdition_vignette_icons = list()

/proc/PerditionVignetteIcon()
	if(!glob) return null
	var/n = max(16, round(glob.PERDITION_VIGNETTE_SIZE))
	var/inner = glob.PERDITION_VIGNETTE_INNER
	var/outer = max(inner + 0.01, glob.PERDITION_VIGNETTE_OUTER)
	var/key = "[n]-[inner]-[outer]"
	var/res = perdition_vignette_icons[key]
	if(res) return res
	if(!IconNativeReady()) return null
	var/list/P = list("N\t0\t[n]\t[n]")
	var/half = n / 2
	for(var/ry = 1, ry <= n, ry++)
		var/ny = (ry - 0.5 - half) / half
		var/run_a = -1
		var/run_x = 1
		for(var/cx = 1, cx <= n + 1, cx++)
			var/a = 0
			if(cx <= n)
				var/nx = (cx - 0.5 - half) / half
				var/u = clamp((sqrt(nx * nx + ny * ny) - inner) / (outer - inner), 0, 1)
				a = round(255 * u * u * (3 - 2 * u))
			if(a == run_a) continue
			if(run_a > 0) P += "D\t0\t[rgb(0, 0, 0, run_a)]\t[run_x]\t[ry]\t[cx - 1]\t[ry]"
			run_a = a
			run_x = cx
	res = IconNativeWriteIcon(P, 0)
	if(res) perdition_vignette_icons[key] = res
	return res

/proc/PerditionVignetteStrength(client/C)
	var/day = glob.PERDITION_VIGNETTE_DAY
	var/dark = glob.PERDITION_VIGNETTE_DARK
	var/atom/anchor = C ? GfxViewAnchor(C) : null
	var/turf/T = anchor ? get_turf(anchor) : null
	var/area/A = T ? T.loc : null
	if(!A) return day + (dark - day) * DnDarknessFrac()
	if(A.dark_cave) return glob.PERDITION_VIGNETTE_CAVE
	if(!A.sees_sky) return dark
	return day + (dark - day) * clamp(DnAreaDark(A), 0, 1)
