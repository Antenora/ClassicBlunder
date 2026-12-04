#define BELT_ROW_LEFT 64
#define BELT_ROW_Y 66
#define BELT_PITCH 32
#define BELT_ICON_SZ 22
#define BELT_ICON_OFF 5
#define BELT_COUNT_INSET 6
#define BELT_DESC_BTN_Y 162

/atom/movable/shud/invbeltbtn
	layer = MINV_LAYER + 0.7
	mouse_opacity = 2
	maptext_height = 18
	var/obj/Items/item
	New()
		..()
		filters = filter(type="outline", size=1, color="#000000")
	Click(location, control, params)
		if(!usr || !item) return
		if(params && findtext(params, "right=1"))
			usr.client?.HideItemDesc()
			return
		var/n = usr.BeltSlotOf(item)
		if(n)
			usr << "<font color='#ff6b6b'>[item.name] is already on belt slot [n].</font>"
			return
		n = usr.BeltFirstFree()
		if(!n)
			usr << "<font color='#ff6b6b'>Your belt is full.</font>"
			return
		usr.BeltSet(n, item)

client/InitBeltHUD()
	ResetBeltHUD()
	if(!mob) return
	mob.BeltLoginSanitize()
	RefreshBeltHUD()

client/PositionBeltHUD()
	return

client/ResetBeltHUD()
	return

client/RefreshBeltHUD()
	if(!mob) return
	mob.InitBelt()
	GameUIHudBelt()

client/proc/RefreshBeltCooldowns()
	GameUIHudBelt()

client/proc/BeltHoldPaint(n, p)
	GameUIHudBelt()

client/BeltDropTarget(atom/over, obj/Items/I)
	return GameUIHudBeltDrop(over, I)

client/BeltDescButton(obj/Items/I, list/objs)
	if(!I || !I.BeltUsable || !islist(objs)) return
	var/atom/movable/shud/invbeltbtn/bb = new
	bb.item = I
	bb.maptext_width = 100
	bb.maptext = "<span style=\"[MINV_FONT]; color:#8be9ff\">&#9670; Slot</span>"
	bb.screen_loc = "[InvXLoc(252)],CENTER:[BELT_DESC_BTN_Y]"
	objs += bb
