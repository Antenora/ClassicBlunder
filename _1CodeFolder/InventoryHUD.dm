#define MINV_LAYER (FLY_LAYER+3)
#define MINV_COLS 6
#define MINV_ROWS 5
#define MINV_PER_PAGE (MINV_COLS * MINV_ROWS)
#define MINV_PITCH 34
#define MINV_GRID_TOP 48        // bottom-edge Y of the top slot row, rel center
#define MINV_GRID_LEFT -102     // left-edge X of col 0, rel center
#define MINV_FONT "font-family:'monogram'; font-size:12pt"

#define MINV_LEFT_SHIFT 150
/proc/InvXLoc(off)
	var/vx = off + MINV_LEFT_SHIFT
	return "[1 + (vx - vx % world.icon_size) / world.icon_size]:[vx % world.icon_size]"

mob/proc/MoneyTotal()
	. = 0
	for(var/obj/Money/M in src) . += M.Level
mob/proc/ManaBitsTotal()
	. = 0
	for(var/obj/Items/mineral/m in src) . += m.value

mob/proc/InvClassify(obj/Items/I)
	if(istype(I, /obj/Items/Sword) || istype(I, /obj/Items/Armor) || istype(I, /obj/Items/Enchantment/Staff) || istype(I, /obj/Items/Gun) || istype(I, /obj/Items/Ammo))
		return "Gear"
	if(istype(I, /obj/Items/Edibles) || istype(I, /obj/Items/Flask))
		return "Consumables"
	if(istype(I, /obj/Items/Wearables))
		return "Clothing"
	return "Misc"

mob/proc/InvItemsFor(cat)
	var/list/items = list()
	for(var/obj/Items/I in src)
		if(istype(I, /obj/Items/mineral)) continue   // Mana Bits live only in the bottom-left readout
		if(InvClassify(I) != cat) continue
		items += I
	var/maxslot = 0
	for(var/obj/Items/I in items)
		if(I.invSlot > maxslot) maxslot = I.invSlot
	for(var/obj/Items/I in items)
		if(!I.invSlot)
			maxslot++
			I.invSlot = maxslot
	var/list/sorted = list()
	for(var/obj/Items/I in items)
		var/placed = 0
		for(var/j = 1 to sorted.len)
			var/obj/Items/S = sorted[j]
			if(I.invSlot < S.invSlot)
				sorted.Insert(j, I)
				placed = 1
				break
		if(!placed) sorted += I
	return sorted

client/proc/BeltDropTarget(atom/over, obj/Items/I)
	return 0

client/proc/BeltDescButton(obj/Items/I, list/objs)
	return

client/proc/FieldCraftDescButton(obj/Items/I, list/objs)
	return

client/proc/GunModDescButton(obj/Items/I, list/objs)
	return

client/proc/ExosuitDescButton(obj/Items/I, list/objs)
	return

client/proc/CapsuleDescButton(obj/Items/I, list/objs)
	return

client/proc/MaimDescButton(obj/Items/I, list/objs)
	return

client/proc/DeviceDropTarget(atom/over, obj/Items/I)
	return 0

/atom/movable/shud/invitem
	mouse_opacity = 2 // whole cell clickable even on transparent icon pixels
	mouse_drag_pointer = MOUSE_ACTIVE_POINTER
	layer = MINV_LAYER + 0.3
	var/obj/Items/item

/atom/movable/shud/invdescpanel
	mouse_opacity = 2
	layer = MINV_LAYER + 0.5
	mouse_drag_pointer = MOUSE_INACTIVE_POINTER
	MouseDown(location, control, params)
		if(usr) usr.client.PanelDragStart(src, params)
	MouseDrag(over_object, src_location, over_location, src_control, over_control, params)
		if(usr) usr.client.PanelDragMove(params)
	MouseUp(location, control, params)
		if(usr) usr.client.PanelDragEnd()
	Click(location, control, params)
		if(params && findtext(params, "right=1"))
			usr?.client?.HideItemDesc()

/atom/movable/shud/invtext
	layer = MINV_LAYER + 0.4
	New()
		..()
		filters = filter(type="outline", size=1, color="#000000")

client
	var/tmp
		inv_open = FALSE
		list/inv_desc_objs  // floating description panel
		obj/Items/inv_desc_item // item whose blurb is currently shown
		atom/movable/shud/panelholder/inv_holder
		atom/movable/shud/panelholder/inv_descbox

client/proc/InvHolderSync()
	var/sl = "[InvXLoc(inv_pan_x - 144)],CENTER:[inv_pan_y - 160]"
	if(inv_holder && inv_holder.screen_loc != sl) inv_holder.screen_loc = sl

client/proc/InvDescSync()
	var/sl = "[InvXLoc(desc_pan_x + 152)],CENTER:[desc_pan_y - 200]"
	if(inv_descbox && inv_descbox.screen_loc != sl) inv_descbox.screen_loc = sl

client/proc/ResetInventoryHUD()
	CloseInventory()


client/proc/ToggleInventory()
	if(GameUIInventoryOpen())
		CloseInventory()
	else
		OpenInventory()


client/proc/CloseInventory()
	inv_open = FALSE
	inv_desc_item = null
	GameUIInventoryClose()


client/proc/OpenInventory()
	if(!mob) return
	GameUIInventoryOpenScreen()


client/proc/BuildInvPage(fade = FALSE)
	GameUIInventoryRefresh()


// safe to call from anywhere money/mana changes
client/proc/UpdateInvCurrency()
	GameUIInventoryRefresh()


client/proc/DropCurrency(kind)
	set waitfor = 0
	if(!mob) return
	if(kind == "money")
		var/total = mob.MoneyTotal()
		if(total < 1)
			mob << "You have no [glob.progress.MoneyName] to drop."
			return
		var/amt = Ask(mob, "Drop how much [glob.progress.MoneyName]? (1-[round(total)])", "Drop", null, "num", null, 1)
		if(isnull(amt)) return
		amt = round(amt)
		if(amt < 1) return
		if(amt > total) amt = total
		mob.DropMoney(amt)
	else
		var/obj/Items/mineral/m = locate() in mob
		if(!m || m.value < 1)
			mob << "You have no Mana Bits to drop."
			return
		var/amt = Ask(mob, "Drop how many Mana Bits? (1-[round(m.value)])", "Drop", null, "num", null, 1)
		if(isnull(amt)) return
		amt = round(amt)
		if(amt < 1) return
		if(amt > m.value) amt = m.value
		m.Drop(amt, mob)
	BuildInvPage()

// clothes nearest the first slot render on top. LayerPriority climbs +0.1 per garment down the
// slot order, lower priority draws above (Equip() does placement -= LayerPriority)
mob/proc/RecomputeClothesLayerPriority()
	var/list/misc = InvItemsFor("Clothing")
	var/ci = 0
	for(var/obj/Items/I in misc)
		if(istype(I, /obj/Items/Wearables))
			I.LayerPriority = ci * 0.1
			ci++
	AppearanceOff()
	AppearanceOn()

client/proc/HideItemDesc()
	inv_desc_item = null
	PanelRelease(inv_descbox)
	inv_descbox = null
	inv_desc_objs = null

client/proc/ShowItemDesc(obj/Items/I)
	GameUIInventoryShow(I)

