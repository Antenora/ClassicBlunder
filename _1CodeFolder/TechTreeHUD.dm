#ifndef TT_SHAPE_ROUND
#define TT_SHAPE_ROUND   "round"
#define TT_SHAPE_DIAMOND "diamond"
#define TT_SHAPE_LARGE   "large"
#define TT_FAM_ENGINEER  "engineer"
#define TT_FAM_OPERATIVE "operative"
#define TT_FAM_GUNSMITH  "gunsmith"
#define TT_FAM_MECHANIST "mechanist"
#define TT_FAM_CYBER     "cyber"
#define TT_FAM_MEDIC     "medic"
#endif

#define TT_W 624
#define TT_H 344
#define TT_FONT      "font-family:'monogram'; font-size:12pt"          // headers/labels (native 16px)
#define TT_FONT_BODY "font-family:'Pixel Operator 8'; font-size:6pt"   // dense body (native 8px)
#define TT_LAYER (FLY_LAYER + 3.7)

/var/TT_MONO_RSC = 'HUD/monogram.ttf'
/var/TT_PO8_RSC  = 'HUD/PixelOperator8.ttf'

// node-canvas viewport (pixels from the panel's top-left)
#define TT_VP_L 18
#define TT_VP_T 50
#define TT_VP_R 606
#define TT_VP_B 238
#define TT_MARGIN 40
#define TT_COL_W 92
#define TT_ROW_H 50
#define TT_NODE 22
#define TT_NODE_LG 30
#define TT_SEL 22
#define TT_SEL_LG 34
#define TT_PAN_STEP 4

// info bar (Tree tab) — sits below the viewport on the main grid
#define TT_BAR_T 246          // top of the header band
#define TT_BAND_H 24

var/list/TT_FAM_COLOR = list(
	TT_FAM_ENGINEER = "#ff9a3c", TT_FAM_OPERATIVE = "#37c4ff", TT_FAM_GUNSMITH = "#ff5a5a",
	TT_FAM_MECHANIST = "#ffd86b", TT_FAM_CYBER = "#b46bff", TT_FAM_MEDIC = "#5bd75b")
#define TT_LOCKED_COLOR "#5a6a82"
#define TT_LINE_LIT  "#37e0ff"
#define TT_LINE_DIM  "#3c5478"
#define TT_SEP_COLOR "#37c4ff"

/proc/TTCoverIcon(w, h)        
	var/icon/I = icon('BLANK.dmi')
	I.Scale(w, h)
	I.DrawBox("#28365a", 1, 1, w, h)
	return I

/atom/movable/shud/ttbg            // panel / band / cover
	layer = TT_LAYER
	mouse_opacity = 2
	mouse_drag_pointer = MOUSE_INACTIVE_POINTER

/atom/movable/shud/ttpic           // decorative sprite (icon, money, separator)
	layer = TT_LAYER + 0.45
	mouse_opacity = 0

/atom/movable/shud/tttext          // outlined text (floats on the grid)
	layer = TT_LAYER + 0.5
	mouse_opacity = 0
	New()
		..()
		filters = filter(type="outline", size=1, color="#000000")

/atom/movable/shud/ttlabel
	layer = TT_LAYER + 0.6
	mouse_opacity = 0
	New()
		..()
		filters = filter(type="outline", size=1, color="#000000")

/atom/movable/shud/ttpan
	icon = 'HUD/tt_panhit.png'
	layer = TT_LAYER + 0.48
	mouse_opacity = 2
	mouse_drag_pointer = MOUSE_INACTIVE_POINTER

/atom/movable/shud/ttline
	layer = TT_LAYER + 0.25
	mouse_opacity = 0
	var/ccx = 0
	var/ccy = 0
	var/cw = 0
	var/ch = 0
	var/horiz = 0
	var/base_alpha = 255
	var/tmp/seg_req
	var/tmp/seg_child

/atom/movable/shud/ttnode
	layer = TT_LAYER + 0.5
	mouse_opacity = 2
	var/node_name
	var/node_col = 0
	var/node_row = 0
	var/decorated = 0   // 1 while this node carries the selection reticle overlay

/atom/movable/shud/ttsel           // animated diamond reticle, parked over a node
	layer = TT_LAYER + 0.55
	mouse_opacity = 0

/atom/movable/shud/ttbtn           // clickable plate
	layer = TT_LAYER + 0.45
	mouse_opacity = 2
	var/action
	var/arg
	var/atom/movable/shud/ttlabel/lbl
	MouseEntered(location, control, params)
		filters = filter(type="drop_shadow", x=0, y=0, size=2, color="#8be9ff")
	MouseExited(location, control, params)
		filters = null

/atom/movable/shud/ttwidget
	parent_type = /atom/movable/shud/pressbtn
	layer = TT_LAYER + 0.6
	mouse_opacity = 2
	var/ttarg = 0

client
	var/tmp
		tmenu_open = 0
		tmenu_tab = "tree"
		tt_atx = 1
		tt_aty = 1
		list/tmenu_chrome
		list/tmenu_tabobjs
		list/tmenu_nodes
		list/craft_desc_objs
		obj/Items/craft_desc_item
		atom/movable/shud/ttsel/tmenu_selobj
		atom/movable/shud/tttext/tmenu_rpp_label
		atom/movable/shud/tttext/tmenu_money_label
		atom/movable/shud/tttext/tmenu_infoname
		atom/movable/shud/tttext/tmenu_info
		atom/movable/shud/ttbtn/tmenu_learn
		atom/movable/shud/ttlabel/tmenu_learn_lbl
		atom/movable/shud/ttbtn/tmenu_tab_tree
		atom/movable/shud/ttbtn/tmenu_tab_craft
		atom/movable/shud/ttlabel/tmenu_tab_tree_lbl
		atom/movable/shud/ttlabel/tmenu_tab_craft_lbl
		tmenu_panx = 0
		tmenu_pany = 0
		tmenu_pan_init = 0
		tmenu_lastpanx = 0
		tmenu_lastpany = 0
		tmenu_drag_mx = 0
		tmenu_drag_my = 0
		tmenu_drag_px = 0
		tmenu_drag_py = 0
		tt_pan_x = 0    // whole-panel drag offset (px); separate from the canvas pan above
		tt_pan_y = 0
		tt_pan_mx = 0
		tt_pan_my = 0
		tt_pan_ox = 0
		tt_pan_oy = 0
		tt_pan_dragged = FALSE
		tmenu_sel
		tmenu_selanim = 0
		atom/movable/shud/menubtn/btn_tech
		atom/movable/shud/menulabel/btn_tech_label
		atom/movable/shud/panelholder/tt_holder
		atom/movable/shud/panelholder/tt_tree_page
		atom/movable/shud/panelholder/tt_craft_page
		list/tmenu_treeobjs
		list/tmenu_craftobjs
		atom/movable/shud/ttbtn/tmenu_bench
		atom/movable/shud/tttext/tmenu_craft_body

client/proc/ResetTechHUD()
	CloseTechMenu()
	btn_tech = null
	btn_tech_label = null

client/proc/ToggleTechMenu()
	if(gameui && gameui.open && gameui.screen && gameui.screen.id == "technology")
		gameui.Close()
	else
		GameUITechOpen("tree")

client/proc/OpenTechMenu(start_tab = "tree")
	if(!mob)
		return
	GameUITechOpen((start_tab == "craft") ? "craft" : "tree")

client/proc/CloseTechMenu()
	HideCraftDesc()
	tmenu_open = 0
	if(gameui && gameui.open && gameui.screen && gameui.screen.id == "technology")
		gameui.Close()

client/proc/ClearList(list/L)
	if(!L) return
	while(L.len)
		var/atom/movable/o = L[L.len]
		L.len--
		screen -= o
		del o

client/proc/TechFieldCraftOpen(recipe_id)
	if(mob) mob << "Field crafting is not ready yet."

client/proc/HideCraftDesc()
	craft_desc_item = null
	if(craft_desc_objs)
		while(craft_desc_objs.len)
			var/atom/movable/o = craft_desc_objs[craft_desc_objs.len]
			craft_desc_objs.len--
			screen -= o
			del o
		craft_desc_objs = null
