var/balance_log/BalanceLog = new

/balance_log
	var/on = 1
	var/everyone = 0
	var/flush_ds = 50
	var/flush_cap = 2000
	var/folder = "Saves/Analytics/"
	var/boot
	var/next_fid = 0
	var/flushing = 0
	var/flush_queued = 0
	var/base_time = 0
	var/written = 0
	var/errors = 0
	var/list/lines = list()
	var/list/named = list()

/balance_log/New()
	boot = "[time2text(world.realtime, "YYYYMMDD-hhmmss")]-[rand(100000, 999999)]"

/balance_log/proc/Clean(t)
	return replacetext(replacetext("[t]", "\t", " "), "\n", " ")

/balance_log/proc/Stamp()
	if(!flushing)
		flushing = 1
		base_time = world.time
		spawn() FlushLoop()
	else if(lines.len >= flush_cap && !flush_queued)
		flush_queued = 1
		spawn() Flush()
	return world.time - base_time

/balance_log/proc/FlushLoop()
	while(1)
		sleep(flush_ds)
		Flush()

/balance_log/proc/Flush()
	flush_queued = 0
	var/base = base_time
	base_time = world.time
	if(!lines.len)
		return 0
	var/list/out = lines
	lines = list()
	written += out.len
	var/stamp = time2text(world.realtime, "YYYY-MM-DD hh:mm:ss")
	text2file("T\t[boot]\t[num2text(base, 12)]\t[num2text(world.time, 12)]\t[stamp]\t[num2text(world.timeofday, 12)]\n[jointext(out, "\n")]", "[folder]analytics-[copytext(stamp, 1, 11)].log")
	return out.len

/balance_log/proc/Failed(exception/e)
	errors++
	if(errors <= 3)
		world.log << "BALANCE LOG runtime: [e ? e.name : "unknown"] [e ? "[e.file]:[e.line]" : ""]"

/balance_log/proc/Fighter(mob/m)
	var/f = m.balance_fid
	if(!f)
		f = ++next_fid
		m.balance_fid = f
		Describe(m, f)
	else if(m.race != m.balance_race || m.StyleBuff != m.balance_style || m.ActiveBuff != m.balance_abuff || m.SpecialBuff != m.balance_sbuff || m.transActive != m.balance_trans || round(m.Potential) != m.balance_pot)
		Describe(m, f)
	return f

/balance_log/proc/Describe(mob/m, f)
	m.balance_race = m.race
	m.balance_style = m.StyleBuff
	m.balance_abuff = m.ActiveBuff
	m.balance_sbuff = m.SpecialBuff
	m.balance_trans = m.transActive
	m.balance_pot = round(m.Potential)
	var/race/r = m.race
	var/style = m.StyleBuff ? Clean(m.StyleBuff.name) : ""
	var/abuff = m.ActiveBuff ? Clean(m.ActiveBuff.name) : ""
	var/sbuff = m.SpecialBuff ? Clean(m.SpecialBuff.name) : ""
	lines += "F\t[Stamp()]\t[f]\t[istype(m, /mob/Players) ? 1 : 0]\t[m.ckey]\t[Clean(m.name)]\t[m.type]\t[r ? Clean(r.name) : ""]\t[style]\t[abuff]\t[sbuff]\t[m.transActive ? m.transActive : 0]\t[m.balance_pot]\t[m.AscensionsAcquired ? m.AscensionsAcquired : 0]"

/balance_log/proc/Name(obj/Skills/K)
	var/t = "[K.type]"
	named[K.type] = t
	lines += "N\t[t]\t[Clean(K.name)]"
	return t

/balance_log/proc/Hit(strike/S, mob/a, mob/d)
	var/obj/Skills/K = S.skill
	var/source = "other"
	if(istype(K))
		source = named[K.type]
		if(!source)
			source = Name(K)
	else if(S.melee || S.unarmed || S.sword)
		source = "normal"
	lines += "H\t[Stamp()]\t[Fighter(a)]\t[Fighter(d)]\t[source]\t[S.dealt]\t[d.HPToPct(S.dealt)]\t[(S.didCrit ? 1 : 0) + (S.didBlock ? 2 : 0) + (S.melee ? 4 : 0) + (a.Lethal ? 8 : 0) + (S.autohit ? 16 : 0) + (S.spirit ? 32 : 0)]"

/balance_log/proc/Cast(mob/m, obj/Skills/K)
	var/source = named[K.type]
	if(!source)
		source = Name(K)
	var/mob/t = m.Target
	lines += "C\t[Stamp()]\t[Fighter(m)]\t[source]\t[(ismob(t) && t != m) ? Fighter(t) : 0]"

/balance_log/proc/Ended(kind, mob/victim, mob/by)
	if(!ismob(by))
		by = null
	if(!everyone && !istype(victim, /mob/Players) && !istype(by, /mob/Players))
		return
	lines += "[kind]\t[Stamp()]\t[Fighter(victim)]\t[by ? Fighter(by) : 0]"

/proc/BalanceCast(mob/m, obj/Skills/K)
	if(!BalanceLog.on || !ismob(m) || !istype(K) || istype(K, /obj/Skills/Buffs))
		return
	if(K.balance_cast_at == world.time)
		return
	if(!BalanceLog.everyone && !istype(m, /mob/Players) && !istype(m.Target, /mob/Players))
		return
	K.balance_cast_at = world.time
	try
		BalanceLog.Cast(m, K)
	catch(var/exception/e)
		BalanceLog.Failed(e)

/strikeHook/balance_hit
	stage = "post"

/strikeHook/balance_hit/fire(strike/S)
	if(!BalanceLog.on)
		return
	var/mob/a = S.attacker
	var/mob/d = S.defender
	if(a == d || !ismob(a) || !ismob(d))
		return
	if(!BalanceLog.everyone && !istype(a, /mob/Players) && !istype(d, /mob/Players))
		return
	try
		BalanceLog.Hit(S, a, d)
	catch(var/exception/e)
		BalanceLog.Failed(e)

/strikeHook/balance_ko
	stage = "ko"

/strikeHook/balance_ko/fire(strike/S)
	if(!BalanceLog.on || !ismob(S.defender))
		return
	try
		BalanceLog.Ended("K", S.defender, S.attacker)
	catch(var/exception/e)
		BalanceLog.Failed(e)

/strikeHook/balance_kill
	stage = "kill"

/strikeHook/balance_kill/fire(strike/S)
	if(!BalanceLog.on || !ismob(S.defender))
		return
	try
		BalanceLog.Ended("D", S.defender, S.attacker)
	catch(var/exception/e)
		BalanceLog.Failed(e)

/mob/var/tmp
	balance_fid = 0
	race/balance_race
	obj/Skills/Buffs/NuStyle/balance_style
	obj/Skills/Buffs/balance_abuff
	obj/Skills/Buffs/balance_sbuff
	balance_trans = 0
	balance_pot = 0

/obj/Skills/var/tmp/balance_cast_at = -1

/mob/Admin3/verb/Balance_Logging()
	set category = "Admin"
	set name = "Balance Logging"
	BalanceLog.on = !BalanceLog.on
	if(!BalanceLog.on)
		BalanceLog.Flush()
	usr << "<font color=yellow>Balance logging is [BalanceLog.on ? "on" : "off"]. [BalanceLog.written] events written this boot to [BalanceLog.folder].</font>"
	Log("Admin", "[ExtractInfo(usr)] turned balance logging [BalanceLog.on ? "on" : "off"].")
