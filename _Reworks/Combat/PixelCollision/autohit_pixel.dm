obj/AutoHitter
	var/tmp
		UsesPixelCollision = FALSE
		list/LastHitAt
		HitInterval = 1
		pc_lastdir = 0

	proc/AH_SetupPixel(obj/Skills/AutoHit/Z)
		UsesPixelCollision = TRUE
		density = 0 //contact via sweep
		LastHitAt = list()
		HitInterval = max(Slow*world.tick_lag, world.tick_lag)
		if(PmActive() && Owner && (loc == Owner.loc || loc == get_step(Owner, Owner.dir)))
			step_x = Owner.step_x //mid-tile casters: strike from the sprite, not the tile
			step_y = Owner.step_y
		var/s = 1
		var/fitIcon = null
		if(ObjIcon && Z)
			fitIcon = Z.Icon
			s = Z.Size || 1
		ApplySkillHitbox(fitIcon, dir, s, Z ? Z.HitboxW : 0, Z ? Z.HitboxH : 0, Z ? Z.HitboxX : -1, Z ? Z.HitboxY : -1, Z ? Z.FireOffsetX : 0, Z ? Z.FireOffsetY : 0)
		pc_lastdir = dir
		if(!ObjIcon && (ink_kind == 2 || ink_melee))
			InkNoBox()
		else if(ObjIcon)
			AH_ContactSweep()

	proc/AH_InheritPixel(obj/AutoHitter/AH)
		InkInheritKind(AH)
		UsesPixelCollision = TRUE
		density = 0
		LastHitAt = list()
		HitInterval = AH.HitInterval
		if(PmActive())
			step_x = AH.step_x //offshoots fan out from the parent's true position
			step_y = AH.step_y
		ApplySkillHitbox(AH.hb_icon, dir, AH.hb_scale, AH.hb_ovW, AH.hb_ovH, AH.hb_ovX, AH.hb_ovY, AH.hb_offX, AH.hb_offY)
		pc_lastdir = dir
		if(!ObjIcon && ink_kind == 2)
			InkNoBox()

	//zone damage as a true circle
	proc/AH_ZoneDamage(atom/epicenter, R, annulus=FALSE, los=TRUE, square=FALSE)
		if(!epicenter || R < 0) return
		//tile-locked to match the VFX ring, not the caster's mid-tile sprite
		var/turf/e = get_turf(epicenter)
		if(!e) return
		var/cx = (e.x-1)*world.icon_size + 16
		var/cy = (e.y-1)*world.icon_size + 16
		for(var/mob/m in (los ? view(R+1, epicenter) : range(R+1, epicenter)) | BigBodiesNear(e, R+1, los))
			if(!hitSelf && m == Owner) continue
			if(!ZoneHitsMob(cx, cy, world.icon_size*R, m, square)) continue
			if(annulus && R > 1 && ZoneHitsMob(cx, cy, world.icon_size*(R-1), m, square)) continue
			src.Damage(m)
		if(autohit_obj_listeners.len)
			AH_ObjZone(e, cx, cy, R, annulus, square)

	proc/AH_ObjZone(turf/e, cx, cy, R, annulus, square)
		for(var/obj/O in autohit_obj_listeners.Copy())
			if(!O.loc || O.z != e.z) continue
			if(!ZoneHitsMob(cx, cy, world.icon_size*R, O, square)) continue
			if(annulus && R > 1 && ZoneHitsMob(cx, cy, world.icon_size*(R-1), O, square)) continue
			O.StruckByAutoHit(Owner)

	proc/AH_ObjContact()
		for(var/obj/O in autohit_obj_listeners.Copy())
			if(O.loc && O.z == z && HitboxesOverlap(src, O))
				O.StruckByAutoHit(Owner)

	proc/AH_TryContact(mob/m)
		if(!istype(m) || !m.density) return
		if(!hitSelf && m == Owner) return
		if(!RehitEligible(LastHitAt, m, HitInterval)) return
		spawn()
			src.Damage(m)
			if(src.NoPierce)
				endLife()

	proc/AH_ContactSweep()
		if(vhb_w <= 0) return
		for(var/mob/m in range(HitboxSweepRange(), src) | BigBodiesNear(src, HitboxSweepRange()))
			if(!HitboxesOverlap(src, m)) continue
			AH_TryContact(m)
		if(autohit_obj_listeners.len)
			AH_ObjContact()

	proc/AH_PixelStep()
		var/shown = DisplayedCardinal(dir, pc_lastdir)
		if(shown != pc_lastdir)
			ReapplyHitboxForDir(shown)
			pc_lastdir = shown
		var/turf/n = get_step(src, dir)
		var/blocked = !n || n.density //walls still stop strikes, like density used to
		if(!blocked)
			for(var/obj/o in n)
				if(o.density && !istype(o, /obj/AutoHitter) && !istype(o, /obj/Skills/Projectile/_Projectile))
					blocked = TRUE
					break
		if(!blocked)
			step(src, src.dir)
		AH_ContactSweep()

var/list/autohit_obj_listeners = list()

/obj/proc/StruckByAutoHit(mob/A)
	return 0
