/mob/proc/getEnemies(forcehit = null)
    var/list/mob/people = list()
    if(forcehit)
        people+=forcehit
    var/obj/Skills/Queue/q = AttackQueue

    // normally get the block in front and return anybody on it
    if(passive_handler["Hit Scan"])
        var/hs = 1 + passive_handler["Hit Scan"]
        if(get_dist(get_turf(src), get_turf(Target)) <= hs || InBodyReach(Target, world.icon_size*(hs-1))) //-1: the base tile is the body edge itself
            people += Target
            if(!(Target in get_step(src,dir)) && !InBodyReach(Target))
                NextAttack+=glob.HIT_SCAN_DELAY
    if(q && q.PrecisionStrike)
        if(get_dist(get_turf(src), get_turf(Target)) <= q.PrecisionStrike || InBodyReach(Target, world.icon_size*(q.PrecisionStrike-1)))
            people += Target
            if(!(Target in get_step(src,dir)) && !InBodyReach(Target))
                NextAttack+=10
    else if(HasSweepingStrike() && !q)
        var/range = passive_handler.Get("SweepingStrike")
        range = max(range, 1);
        for(var/mob/M in oview(range, src))
            if(M != src && M.density)
                if(istype(M, /mob/irlNPC))
                    continue
                people += M
        for(var/mob/M in BodyReachMobs(world.icon_size*(range-1)))
            if(M in people) continue
            if(istype(M, /mob/irlNPC)) continue
            people += M
    else if(passive_handler.Get("PowerPole"))
        var/distance = passive_handler.Get("PowerPole")
        var/totalDist
        switch(dir)
            if(NORTH)
                if(y+distance>world.maxy)
                    totalDist = world.maxy
                else
                    totalDist = y+distance
                for(var/turf/T in block(locate(x,y,z), locate(x, totalDist, z)))
                    for(var/mob/M in T.contents)
                        if(M != src && M.density)
                            if(istype(M, /mob/irlNPC))
                                continue
                            people += M
            if(SOUTH)
                if(y-distance<0)
                    totalDist = 0
                else
                    totalDist = y-distance
                for(var/turf/T in block(locate(x,y,z), locate(x, totalDist, z)))
                    for(var/mob/M in T.contents)
                        if(M != src && M.density)
                            if(istype(M, /mob/irlNPC))
                                continue
                            people += M
            if(EAST)
                if(x+distance>world.maxx)
                    totalDist = world.maxx
                else
                    totalDist = x+distance
                for(var/turf/T in block(locate(x,y,z), locate(totalDist, y, z)))
                    for(var/mob/M in T.contents)
                        if(M != src && M.density)
                            if(istype(M, /mob/irlNPC))
                                continue
                            people += M
            if(WEST)
                if(x-distance<0)
                    totalDist = 0
                else
                    totalDist = x-distance
                for(var/turf/T in block(locate(x,y,z), locate(totalDist, y, z)))
                    for(var/mob/M in T.contents)
                        if(M != src && M.density)
                            if(istype(M, /mob/irlNPC))
                                continue
                            people += M
        if(dir in list(NORTHWEST,NORTHEAST, SOUTHWEST, SOUTHEAST))
            for(var/mob/M in get_step(src, dir))
                if(M != src && M.density)
                    if(istype(M, /mob/irlNPC))
                        continue
                    people += M
            for(var/mob/M in BodyReachMobs())
                if(M in people) continue
                if(istype(M, /mob/irlNPC)) continue
                people += M
    else
        for(var/mob/M in get_step(src, dir))
            if(M != src && M.density)
                if(istype(M, /mob/irlNPC))
                    continue
                people += M
        //a giant's loc tile is one corner of its art: also take anything whose BODY we can reach
        for(var/mob/M in BodyReachMobs())
            if(M in people) continue
            if(istype(M, /mob/irlNPC)) continue
            people += M
    if(q && q.CleaveArc)
        for(var/cd in list(turn(dir, 45), turn(dir, -45)))
            for(var/mob/M in get_step(src, cd))
                if(M != src && M.density && !istype(M, /mob/irlNPC))
                    people += M
    if(Grab)
        people += Grab
    var/list/mob/struck_once = list()
    for(var/mob/M in people)
        struck_once |= M
    people = struck_once
    if(party)
        people.Remove(party.members)
    if(glob.MELEE_DEBUG && client)
        var/td = Target ? get_dist(get_turf(src), get_turf(Target)) : -1
        src << "melee-dbg: dir=[dir] tdist=[td] bodyreach=[Target ? InBodyReach(Target) : "no target"] hitscan=[passive_handler["Hit Scan"]] sweep=[HasSweepingStrike()] prec=[q ? q.PrecisionStrike : 0] warp=[getWarpingStrike()] hits=[people.len]"
    return people

//reactive reach for the parry riposte
/mob/proc/CanMeleeReach(mob/M)
    if(!ismob(M) || M == src || M.z != z) return FALSE
    if(Grab == M) return TRUE
    var/reach = 1
    if(passive_handler["Hit Scan"])
        reach = max(reach, 1 + passive_handler["Hit Scan"])
    var/obj/Skills/Queue/q = AttackQueue
    if(q)
        if(q.PrecisionStrike)
            reach = max(reach, q.PrecisionStrike)
    else if(HasSweepingStrike())
        reach = max(reach, max(passive_handler.Get("SweepingStrike"), 1))
    if(passive_handler.Get("PowerPole"))
        reach = max(reach, passive_handler.Get("PowerPole"))
    if(get_dist(get_turf(src), get_turf(M)) <= reach) return TRUE
    //bodies can touch while loc tiles sit apart (giants, pixel offsets)
    var/held = dir
    dir = get_dir(src, M)
    . = InBodyReach(M, world.icon_size*(reach-1))
    dir = held

/mob/Admin2/verb/Melee_Debug_Toggle()
    set category = "Admin"
    set name = "Melee Debug Toggle"
    glob.MELEE_DEBUG = !glob.MELEE_DEBUG
    src << "Melee debug: [glob.MELEE_DEBUG ? "ON - every swing prints which branch acquired the target and at what distance" : "OFF"]."

/mob/Admin2/verb/Clash_Debug_Toggle()
    set category = "Admin"
    set name = "Clash Debug Toggle"
    glob.DRAGON_CLASH_DEBUG = !glob.DRAGON_CLASH_DEBUG
    src << "Dragon Clash debug: [glob.DRAGON_CLASH_DEBUG ? "ON" : "OFF"]."