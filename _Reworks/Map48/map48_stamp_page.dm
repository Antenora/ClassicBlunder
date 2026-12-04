#define STAMPPAGE_CTL "mapwindow.stampoverlay"
#define STAMPPAGE_CHUNK 60000
#define STAMPPAGE_W 432
#define STAMPPAGE_H 544
#define STAMPPAGE_GAP 8

#if fexists("../../Icons/Private/Map48Stamp/sheets_panel.png") || fexists("Icons/Private/Map48Stamp/sheets_panel.png")
#define MAP48_SHEETS_PANEL 'Icons/Private/Map48Stamp/sheets_panel.png'
#else
#define MAP48_SHEETS_PANEL 'HUD/build_drawer.png'
#endif

client/var/tmp
	stamppage_made = 0
	stamppage_loaded = 0
	stamppage_ready = 0
	stamppage_open = 0
	stamppage_assets = 0
	stamppage_sheet = ""
	stamppage_ed = "default"
	stamppage_dx = 0
	stamppage_dy = 0
	stamppage_zoom = 1
	stamppage_x0 = 0
	stamppage_y0 = 0
	list/stamppage_sent
	list/stamppage_rect

/proc/Map48StampSheetNames(list/S)
	var/list/out = list()
	var/pack = S["pack"]
	for(var/id in S["cells"])
		var/tp = Map48StampPath(id, "default", pack)
		out += tp ? Map48StampTypeName(tp) : ""
	return out

/proc/Map48StampSheetProps(list/S)
	var/list/out = list()
	var/pack = S["pack"]
	for(var/list/pr in S["props"])
		if(pr[4].len <= 1)
			continue
		var/list/box = Map48StampPropBox(pr)
		if(!box)
			continue
		var/tp = Map48StampPath(pr[1], "default", pack)
		var/nm = tp ? Map48StampTypeName(tp) : ""
		var/list/ts = list()
		for(var/t in pr[4])
			var/list/xy = splittext(t, ",")
			ts += text2num(xy[1])
			ts += text2num(xy[2])
		out += list(list("a" = box[1], "b" = box[2], "c" = box[3], "d" = box[4], "n" = nm, "t" = ts))
	return out

/proc/Map48StampArtText(list/S, ed)
	var/list/A = S["art"]
	var/f = A[ed] || A["default"]
	return f ? GameUIWebText(f) : ""

/proc/Map48StampBrush(tp)
	for(var/datum/build_entry/E in buildPalette)
		if(E.Creates == tp && !E.isCustom && !length(E.m48_prefab))
			return E
	var/datum/build_entry/E = Map48StampEntry(tp)
	if(!E.iconF)
		var/atom/A = tp
		E.iconF = initial(A.icon)
		E.icon_state = initial(A.icon_state)
		BuildEntryFit(E)
	return E

/proc/Map48StampPackTag(pack)
	if(findtext(pack, "winter"))
		return "Win: "
	if(findtext(pack, "desert"))
		return "Des: "
	if(findtext(pack, "fantasy"))
		return "Fan: "
	if(map48_packs)
		for(var/datum/map48_pack/P in map48_packs)
			if(P.id == pack)
				var/s = Map48ShortPackName(P.title)
				return "[copytext(s, 1, min(length(s) + 1, 5))]: "
	return ""

client/proc/StampPageMultiPack()
	var/pf = bsession ? bsession.packFilter : "all"
	if(pf != "all" && pf != "legacy")
		return 0
	var/list/all = Map48StampSheetsInit()
	var/first = ""
	for(var/list/S in all)
		if(!length(first))
			first = S["pack"]
		else if(S["pack"] != first)
			return 1
	return 0

client/proc/StampPageSheetTitle(list/S, multi = 0)
	return multi ? "[Map48StampPackTag(S["pack"])][S["title"]]" : "[S["title"]]"

client/proc/StampPageSheetList()
	var/list/all = Map48StampSheetsInit()
	var/list/out = list()
	var/pf = bsession ? bsession.packFilter : "all"
	if(pf != "all" && pf != "legacy")
		for(var/list/S in all)
			if(S["pack"] == pf)
				out += list(list("k" = S["key"], "t" = S["title"], "e" = Map48StampEditions(S)))
	if(!out.len)
		var/multi = StampPageMultiPack()
		for(var/list/S in all)
			out += list(list("k" = S["key"], "t" = StampPageSheetTitle(S, multi), "e" = Map48StampEditions(S)))
	return out

client/proc/StampPageEnsureControl()
	if(stamppage_made)
		return 1
	winset(src, "stampoverlay", "parent=mapwindow;type=browser;pos=0,0;size=[STAMPPAGE_W]x[STAMPPAGE_H];anchor1=-1,-1;anchor2=-1,-1;is-visible=false")
	if(!length(winget(src, STAMPPAGE_CTL, "type")))
		return 0
	stamppage_made = 1
	PromptRestackSoon()
	return 1

client/proc/StampPageSendAssets()
	if(stamppage_assets)
		return
	stamppage_assets = 1
	src << browse_rsc('HUD/monogram.ttf', "monogram.ttf")
	src << browse_rsc('HUD/PixelOperator8.ttf', "pixeloperator8.ttf")
	src << browse_rsc('HUD/chatpanel/lc_cur_neutral.png', "lc_cur_neutral.png")
	src << browse_rsc('HUD/chatpanel/lc_cur_neutral2.png', "lc_cur_neutral2.png")
	src << browse_rsc('HUD/chatpanel/lc_cur_drag.png', "lc_cur_drag.png")
	src << browse_rsc('HUD/chatpanel/lc_cur_drag2.png', "lc_cur_drag2.png")
	src << browse_rsc(MAP48_SHEETS_PANEL, "sp_panel.png")
	src << browse_rsc('HUD/build_title.png', "bp_title.png")
	src << browse_rsc('HUD/pbtn.png', "bp_pbtn.png")
	src << browse_rsc('HUD/build_dropdown.png', "bp_dropdown.png")
	src << browse_rsc('HUD/scroll_track.png', "bp_track.png")
	src << browse_rsc('HUD/scroll_thumb.png', "bp_thumb.png")
	src << browse_rsc('HUD/build_droplist.png', "bp_droplist.png")
	src << browse_rsc('HUD/build_row.png', "bp_row.png")
	src << browse_rsc('HUD/toggle_on_5.png', "bp_ton.png")
	src << browse_rsc('HUD/toggle_off_5.png', "bp_toff.png")

client/proc/StampPageOpen()
	if(!bsession?.active)
		return
	if(!StampPageEnsureControl())
		src << "<font color=#ff9a8a>The sheet window could not start: its panel control could not be created.</font>"
		return
	stamppage_open = 1
	if(bsession?.active)
		BuildPageState(bsession)
	if(!stamppage_loaded)
		StampPageSendAssets()
		stamppage_loaded = 1
		stamppage_ready = 0
		stamppage_sent = null
		winset(src, STAMPPAGE_CTL, "inner-background-color=transparent")
		src << browse(StampPageHTML(), "window=[STAMPPAGE_CTL]")
		return
	if(stamppage_ready)
		StampPagePush()

client/proc/StampPageClose()
	stamppage_open = 0
	if(bsession?.active)
		BuildPageState(bsession)
	if(!stamppage_made)
		return
	src << output("", "[STAMPPAGE_CTL]:hide")
	winset(src, STAMPPAGE_CTL, "is-visible=false")
	MapFocus()

client/proc/StampPagePlace()
	if(!stamppage_made)
		return
	var/list/r = PanelViewRect()
	if(!r)
		return
	var/x0 = r[1]
	var/y0 = r[2]
	var/x1 = r[3]
	var/y1 = r[4]
	var/z = r[5]
	stamppage_zoom = z
	stamppage_x0 = x0 - hud_ox * z
	stamppage_y0 = y0 - hud_oy * z
	var/w = STAMPPAGE_W * z
	var/h = STAMPPAGE_H * z
	var/bx = BUILDPAGE_X + (text2num("[getPref("bpanX")]") || 0)
	var/by = BUILDPAGE_Y - (text2num("[getPref("bpanY")]") || 0)
	var/x = stamppage_x0 + round((bx + BUILDPAGE_W + STAMPPAGE_GAP + stamppage_dx) * z)
	var/y = stamppage_y0 + round((by + stamppage_dy) * z)
	if(x + w > x1)
		x = x1 - w
	if(y + h > y1)
		y = y1 - h
	if(x < x0)
		x = x0
	if(y < y0)
		y = y0
	winset(src, STAMPPAGE_CTL, "pos=[x],[y];size=[w]x[h]")
	src << output(list2params(list(x, y, w, h, z, x0, y0, x1, y1)), "[STAMPPAGE_CTL]:setGeom")

client/proc/StampPageStoreGeom(gx, gy)
	var/x = text2num(gx)
	var/y = text2num(gy)
	if(isnull(x) || isnull(y))
		return
	var/z = stamppage_zoom ? stamppage_zoom : 1
	var/bx = BUILDPAGE_X + (text2num("[getPref("bpanX")]") || 0)
	var/by = BUILDPAGE_Y - (text2num("[getPref("bpanY")]") || 0)
	stamppage_dx = round((x - stamppage_x0) / z - bx - BUILDPAGE_W - STAMPPAGE_GAP)
	stamppage_dy = round((y - stamppage_y0) / z - by)

client/proc/StampPageSendSheet()
	var/list/S = Map48StampSheet(stamppage_sheet)
	if(!S)
		return
	var/list/eds = Map48StampEditions(S)
	if(!(stamppage_ed in eds))
		stamppage_ed = "default"
	var/k = "[S["key"]]|[stamppage_ed]"
	if(!stamppage_sent)
		stamppage_sent = list()
	if(!stamppage_sent[k])
		var/t = Map48StampArtText(S, stamppage_ed)
		var/n = length(t)
		src << output(list2params(list(k)), "[STAMPPAGE_CTL]:sheetBegin")
		for(var/j = 1, j <= n, j += STAMPPAGE_CHUNK)
			src << output(list2params(list(k, copytext(t, j, j + STAMPPAGE_CHUNK))), "[STAMPPAGE_CTL]:sheetAdd")
		stamppage_sent[k] = 1
	var/list/st = list("k" = S["key"], "art" = k, "ed" = stamppage_ed, "eds" = eds, "cols" = S["cols"], "rows" = S["rows"], "t" = StampPageSheetTitle(S, StampPageMultiPack()), "names" = Map48StampSheetNames(S), "props" = Map48StampSheetProps(S), "sel" = stamppage_rect)
	src << output(list2params(list(url_encode(json_encode(st)))), "[STAMPPAGE_CTL]:sheetShow")

client/proc/StampPagePush()
	if(!stamppage_open || !stamppage_ready || !bsession?.active)
		return
	var/list/sl = StampPageSheetList()
	var/ok = 0
	if(length(stamppage_sheet))
		for(var/list/item in sl)
			if(item["k"] == stamppage_sheet)
				ok = 1
				break
	if(!ok && sl.len)
		var/list/F = sl[1]
		stamppage_sheet = F["k"]
		stamppage_rect = null
	StampPagePlace()
	src << output(list2params(list(url_encode(json_encode(sl)))), "[STAMPPAGE_CTL]:sheetList")
	StampPageSendSheet()
	src << output("", "[STAMPPAGE_CTL]:show")
	WebOverlayShow(STAMPPAGE_CTL)

client/proc/StampPageTopic(list/h)
	var/datum/build_session/S = bsession
	switch(h["stamppage"])
		if("ready")
			stamppage_ready = 1
			StampPagePush()
			return
		if("geom")
			StampPageStoreGeom(h["x"], h["y"])
			return
	if(!S?.active || !stamppage_open)
		return
	switch(h["stamppage"])
		if("sheet")
			if(!Map48StampSheet(h["k"]))
				return
			if(stamppage_sheet != h["k"])
				stamppage_rect = null
			stamppage_sheet = h["k"]
			StampPageSendSheet()
		if("ed")
			if(!(h["e"] in Map48Editions()))
				return
			stamppage_ed = h["e"]
			StampPageSendSheet()
		if("sel")
			var/list/SH = Map48StampSheet(stamppage_sheet)
			if(!SH)
				return
			var/x1 = text2num(h["a"])
			var/y1 = text2num(h["b"])
			var/x2 = text2num(h["c"])
			var/y2 = text2num(h["d"])
			if(!isnum(x1) || !isnum(y1) || !isnum(x2) || !isnum(y2))
				return
			stamppage_rect = list(x1, y1, x2, y2)
			if(x1 == x2 && y1 == y2)
				var/list/hit = Map48StampPropAt(SH, x1, y1)
				if(hit && hit[4].len > 1)
					var/list/box = Map48StampPropBox(hit)
					if(box)
						stamppage_rect = box
			var/datum/map48_stamp/P = Map48StampFromSheet(SH, stamppage_ed, x1, y1, x2, y2)
			if(P.cells.len == 1 && (P.props == 1 || (P.w == 1 && P.h == 1)))
				S.SetBrush(Map48StampBrush(P.cells[1][3]))
				return
			S.StartStamp(P)
		if("close")
			StampPageClose()

client/Topic(href, href_list[], hsrc)
	if(href_list && href_list["stamppage"])
		StampPageTopic(href_list)
		return
	return ..()

client/BuildPageTopic(list/h)
	if(h["buildpage"] == "sheets" || (h["buildpage"] == "cat" && h["c"] == MAP48_CAT_SHEETS))
		if(bsession?.active && buildpage_open)
			BuildHUDCloseDrop(bsession)
			if(stamppage_open)
				StampPageClose()
			else
				StampPageOpen()
		return
	return ..()

/datum/build_session/Deactivate(disconnect = 0)
	C?.StampPageClose()
	return ..()

client/proc/StampPageHTML()
	return {"<!DOCTYPE html><html><head><meta charset='utf-8'><style>
 @font-face{font-family:'monogram';src:url('monogram.ttf')}
 @font-face{font-family:'po8';src:url('pixeloperator8.ttf')}
 html,body{margin:0;padding:0;background:transparent;overflow:hidden;width:100%;height:100%}
 body{user-select:none;-webkit-user-select:none}
 #shell{position:absolute;left:0;top:0;width:432px;height:544px;image-rendering:pixelated;opacity:0}
 #shell.on{opacity:1;transition:opacity .3s linear}
 .a{position:absolute;background-repeat:no-repeat}
 .x{pointer-events:none}
 .tx{position:absolute;pointer-events:none}
 .tx canvas{position:absolute;left:-2px;top:-2px;image-rendering:pixelated}
 .hs{box-sizing:border-box;border-style:solid;border-color:transparent;border-width:0 10px}
 .tog{width:23px;height:9px;background-image:url('bp_toff.png')}
 .tog.on{background-image:url('bp_ton.png')}
 .tog.off{opacity:.35}
 #view{position:absolute;left:16px;top:72px;width:384px;height:432px;overflow:hidden}
 #sheet{position:absolute;left:0;top:0;image-rendering:pixelated}
 #selr{position:absolute;display:none;box-sizing:border-box;border:2px solid #f98e36;box-shadow:0 0 0 1px #000,inset 0 0 0 1px #000;pointer-events:none}
 #drop{display:none}
 #drop.on{display:block}
 #dropscroll{position:absolute;left:19px;top:65px;width:200px;overflow-y:auto;overflow-x:hidden;scrollbar-width:none}
 #dropscroll::-webkit-scrollbar{display:none}
 :root{--cur:url('lc_cur_neutral.png') 3 1, auto;--cur-drag:url('lc_cur_drag.png') 6 7, move}
 *{cursor:var(--cur) !important}
 .pan{cursor:var(--cur-drag) !important}
 </style></head><body>
 <div id='shell'>
  <div class='a pan' id='frame' style='left:0;top:0;width:432px;height:544px;background-image:url(sp_panel.png)'></div>
  <div class='a x' style='left:16px;top:10px;width:140px;height:32px;background-image:url(bp_title.png)'></div>
  <div class='tx c md o' data-t='Sheets' style='left:16px;top:0;width:140px;height:32px'></div>
  <div class='a' id='close' style='left:332px;top:14px;width:80px;height:24px;background-image:url(bp_pbtn.png)'></div>
  <div class='tx c sm o' data-t='Close' style='left:332px;top:9px;width:80px;height:24px'></div>
  <div class='a hs' id='dropb' style='left:16px;top:46px;width:200px;height:18px;border-image:url(bp_dropdown.png) 0 10 fill repeat'></div>
  <div class='tx c sm o' id='dropt' data-col='#f98e36' style='left:16px;top:40px;width:200px;height:18px'></div>
  <div id='view'><canvas id='sheet' width='384' height='48'></canvas><div id='selr'></div></div>
  <div class='a' id='track' style='left:404px;top:72px;width:14px;height:432px;box-sizing:border-box;border-style:solid;border-color:transparent;border-width:7px 0;border-image:url(bp_track.png) 7 0 fill repeat'></div>
  <div class='a x' id='thumb' style='left:405px;top:73px;width:12px;height:36px;background-image:url(bp_thumb.png)'></div>
  <div class='tx md o' id='foot' data-col='#f98e36' style='left:16px;top:510px;width:400px;height:16px'></div>
  <div id='drop'></div>
 </div>
 <script>
 var shell=document.getElementById('shell');
 var CTL='mapwindow.stampoverlay', Z=1, G={x:0,y:0,w:432,h:544}, B=null;
 var SH=null, LIST=\[], DATA={}, IMG={}, row=0, VR=9, sel=null, drag=null, down=null, pan=null, dropOn=false, hov=-1, PMAP={};
 var EDS=\[\['default','Default',232],\['green','Green',302],\['red','Red',366]], togs={};
 function el(tag,cls,css){ var e=document.createElement(tag); if(cls) e.className=cls; if(css) e.style.cssText=css; return e; }
 function byId(i){ return document.getElementById(i); }
 function clampNum(v,lo,hi){ if(hi<lo) hi=lo; if(v<lo) return lo; if(v>hi) return hi; return v; }
 function dec(v){ try{ return decodeURIComponent(String(v).split('+').join(' ')); }catch(e){ return String(v); } }
 function ws(p){ if(window.BYOND) BYOND.winset(CTL,p); }
 function topic(p){ if(window.BYOND) BYOND.topic(p); }
 function focusMap(){ if(window.BYOND) BYOND.winset('mapwindow.map',{focus:true}); }
 var FONTS=false, TUNE={smy:0,mdy:-1,smx:0,mdx:0,cut:200,diag:125};
 function hex(v){ v=String(v||'#e6f0ff').replace('#',''); return \[parseInt(v.substr(0,2),16)||0,parseInt(v.substr(2,2),16)||0,parseInt(v.substr(4,2),16)||0]; }
 function paint(d,txt,col){
  if(txt!==undefined&&txt!==null) d.setAttribute('data-t',String(txt));
  if(col) d.setAttribute('data-col',col);
  if(!FONTS) return;
  txt=d.getAttribute('data-t')||''; col=d.getAttribute('data-col')||'#e6f0ff';
  var W=parseInt(d.style.width)||0, H=parseInt(d.style.height)||0, w=W+4, h=H+4;
  var cv=d.firstChild; if(!cv){ cv=document.createElement('canvas'); d.appendChild(cv); }
  if(cv.width!==w) cv.width=w; if(cv.height!==h) cv.height=h;
  var g=cv.getContext('2d'); g.clearRect(0,0,w,h); if(!txt.length) return;
  var md=d.classList.contains('md'), LH=md?12:8;
  g.font=md?"16px monogram":"8px po8"; g.textBaseline='alphabetic'; g.fillStyle='#ffffff';
  var m=g.measureText(txt), asc=m.fontBoundingBoxAscent||0, des=m.fontBoundingBoxDescent||0;
  var base=Math.round(H-LH/2+(asc-des)/2)+(md?TUNE.mdy:TUNE.smy);
  var adv=\[], tw=0; for(var q=0;q<txt.length;q++){ var a=Math.round(g.measureText(txt.charAt(q)).width); adv.push(a); tw+=a; }
  var x=d.classList.contains('c')?Math.floor((W-tw)/2+(md?TUNE.mdx:TUNE.smx)):0;
  for(var q2=0;q2<txt.length;q2++){ g.fillText(txt.charAt(q2),2+x,2+base); x+=adv\[q2]; }
  var im=g.getImageData(0,0,w,h), p=im.data, n=w*h, on=new Uint8Array(n), c=hex(col), o=d.classList.contains('o');
  for(var i=0;i<n;i++) on\[i]=p\[i*4+3]>=TUNE.cut?1:0;
  for(var j=0;j<n;j++){ var k=j*4, x0=j%w, dc=0;
   if(on\[j]){ p\[k]=c\[0]; p\[k+1]=c\[1]; p\[k+2]=c\[2]; p\[k+3]=255; }
   else if(o&&((x0>0&&on\[j-1])||(x0<w-1&&on\[j+1])||(j>=w&&on\[j-w])||(j<n-w&&on\[j+w]))){ p\[k]=0; p\[k+1]=0; p\[k+2]=0; p\[k+3]=255; }
   else if(o&&(dc=(x0>0&&j>=w&&on\[j-w-1]?1:0)+(x0<w-1&&j>=w&&on\[j-w+1]?1:0)+(x0>0&&j<n-w&&on\[j+w-1]?1:0)+(x0<w-1&&j<n-w&&on\[j+w+1]?1:0))>0){ p\[k]=0; p\[k+1]=0; p\[k+2]=0; p\[k+3]=dc>1?255:TUNE.diag; }
   else p\[k+3]=0; }
  g.putImageData(im,0,0);
 }
 function repaint(){ var a=shell.querySelectorAll('.tx'); for(var i=0;i<a.length;i++) paint(a\[i]); }
 function fontsReady(){ FONTS=true; repaint(); }
 for(var ei=0;ei<EDS.length;ei++){ (function(d){ var t=el('div','a tog','left:'+d\[2]+'px;top:50px'); var lab=el('div','tx sm o','left:'+(d\[2]+28)+'px;top:47px;width:40px;height:12px'); lab.setAttribute('data-t',d\[1]); lab.setAttribute('data-col','#b9c3cd'); shell.insertBefore(t,byId('drop')); shell.insertBefore(lab,byId('drop')); togs\[d\[0]]=t;
  t.addEventListener('click',function(){ if(!SH||SH.eds.indexOf(d\[0])<0) return; topic({stamppage:'ed',e:d\[0]}); focusMap(); });
  t.addEventListener('mouseenter',function(){ footText((SH&&SH.eds.indexOf(d\[0])<0)?(d\[1]+' Has No Art On This Sheet'):(d\[1]+' Edition')); });
  t.addEventListener('mouseleave',footSel); })(EDS\[ei]); }
 function drawToggles(){ for(var k in togs){ var have=SH&&SH.eds.indexOf(k)>=0; togs\[k].classList.toggle('on',!!SH&&SH.ed===k); togs\[k].classList.toggle('off',!have); } }
 function maxRow(){ return SH?Math.max(0,SH.rows-VR):0; }
 function drawSheet(){
  var cv=byId('sheet'); if(!SH){ cv.style.display='none'; return; }
  var im=IMG\[SH.art]; cv.style.display='block';
  if(im){ if(cv.width!==im.naturalWidth) cv.width=im.naturalWidth; if(cv.height!==im.naturalHeight) cv.height=im.naturalHeight; var g=cv.getContext('2d'); g.imageSmoothingEnabled=false; g.clearRect(0,0,cv.width,cv.height); g.drawImage(im,0,0); }
  row=clampNum(row,0,maxRow()); cv.style.top=(-row*48)+'px';
  var mx=maxRow(), f=mx?row/mx:0; byId('thumb').style.top=(73+Math.round(f*(432-38)))+'px';
  drawSel();
 }
 function drawSel(){
  var r=byId('selr'); if(!sel){ r.style.display='none'; return; }
  var x1=Math.min(sel.a,sel.c), x2=Math.max(sel.a,sel.c), y1=Math.min(sel.b,sel.d), y2=Math.max(sel.b,sel.d);
  r.style.display='block'; r.style.left=(x1*48)+'px'; r.style.top=((y1-row)*48)+'px'; r.style.width=((x2-x1+1)*48)+'px'; r.style.height=((y2-y1+1)*48)+'px';
 }
 function propAt(c,r){ return PMAP\[r+','+c]||null; }
 function nameAt(c,r){ if(!SH) return ''; var p=propAt(c,r); if(p&&p.n) return p.n; var i=r*SH.cols+c; return (SH.names&&SH.names\[i])||''; }
 function selText(){ if(!sel) return ''; if(sel.n) return sel.n; var w=Math.abs(sel.c-sel.a)+1, h=Math.abs(sel.d-sel.b)+1; if(w===1&&h===1) return nameAt(sel.a,sel.b); return w+' x '+h+' Stamp'; }
 function footText(t){ paint(byId('foot'),t); }
 function footSel(){ footText(hov>=0?nameAt(hov%SH.cols,Math.floor(hov/SH.cols)):selText()); }
 function cellAt(e){ var v=byId('view').getBoundingClientRect(); if(!SH||!(v.width>0)||!(v.height>0)) return null; var x=Math.floor((e.clientX-v.left)/(v.width/8)), y=Math.floor((e.clientY-v.top)/(v.height/VR))+row; return {x:clampNum(x,0,SH.cols-1),y:clampNum(y,0,SH.rows-1)}; }
 var view=byId('view');
 view.addEventListener('pointerdown',function(e){ if(e.button!==0||!SH) return; if(dropOn) setDrop(false); var c=cellAt(e); if(!c) return; var p=propAt(c.x,c.y); down={x:c.x,y:c.y,moved:false,prop:p}; if(p) sel={a:p.a,b:p.b,c:p.c,d:p.d,n:p.n}; else sel={a:c.x,b:c.y,c:c.x,d:c.y,n:''}; drag=true; try{ view.setPointerCapture(e.pointerId); }catch(err){} drawSel(); footText(selText()); e.preventDefault(); });
 view.addEventListener('pointermove',function(e){ if(!SH) return; var c=cellAt(e); if(!c) return; if(drag){ if(!down.moved&&(c.x!==down.x||c.y!==down.y)){ down.moved=true; sel={a:down.x,b:down.y,c:c.x,d:c.y,n:''}; drawSel(); footText(selText()); } else if(down.moved&&(c.x!==sel.c||c.y!==sel.d)){ sel.c=c.x; sel.d=c.y; drawSel(); footText(selText()); } return; } var i=c.y*SH.cols+c.x; if(i!==hov){ hov=i; footSel(); } });
 view.addEventListener('pointerup',function(e){ if(!drag) return; drag=false; if(down&&!down.moved&&down.prop){ topic({stamppage:'sel',a:down.x,b:down.y,c:down.x,d:down.y}); } else { topic({stamppage:'sel',a:sel.a,b:sel.b,c:sel.c,d:sel.d}); } down=null; focusMap(); });
 view.addEventListener('mouseleave',function(){ hov=-1; if(SH) footSel(); });
 view.addEventListener('wheel',function(e){ e.preventDefault(); if(dropOn) return; row=clampNum(row+(e.deltaY>0?1:-1),0,maxRow()); drawSheet(); },{passive:false});
 byId('track').addEventListener('click',function(e){ var r=this.getBoundingClientRect(); row=clampNum(Math.round(((e.clientY-r.top)/r.height)*maxRow()),0,maxRow()); drawSheet(); focusMap(); });
 byId('close').addEventListener('click',function(){ topic({stamppage:'close'}); });
 byId('dropb').addEventListener('click',function(){ setDrop(!dropOn); });
 document.addEventListener('contextmenu',function(e){ e.preventDefault(); });
 function drawDrop(){
  var d=byId('drop'); d.innerHTML=''; d.classList.toggle('on',dropOn); if(!dropOn) return;
  var n=LIST.length, vh=Math.min(n*20,440);
  d.appendChild(el('div','a','left:12px;top:64px;width:214px;height:'+(12+vh)+'px;box-sizing:border-box;border:10px solid transparent;border-image:url(bp_droplist.png) 10 fill repeat'));
  var sc=el('div','','height:'+(vh+6)+'px'); sc.id='dropscroll'; d.appendChild(sc);
  for(var i=0;i<n;i++){ (function(s,i){ var cur=SH&&s.k===SH.k; var r=el('div','a hs'+(cur?' cur':''),'left:0px;top:'+(5+i*20)+'px;width:200px;height:20px;border-image:url(bp_row.png) 0 10 fill repeat'); var t=el('div','tx sm o','left:8px;top:'+(i*20)+'px;width:188px;height:18px'); sc.appendChild(r); sc.appendChild(t); paint(t,s.t,cur?'#f98e36':'#e6f0ff');
   r.addEventListener('click',function(){ setDrop(false); row=0; sel=null; topic({stamppage:'sheet',k:s.k}); focusMap(); }); })(LIST\[i],i); }
 }
 function setDrop(on){ dropOn=!!on; drawDrop(); }
 function sheetList(j){ var o=null; try{ o=JSON.parse(dec(j)); }catch(e){ o=null; } if(o) LIST=o; if(dropOn) drawDrop(); }
 function sheetBegin(k){ DATA\[k]=''; }
 function sheetAdd(k,part){ DATA\[k]=(DATA\[k]||'')+String(part||''); }
 function loadArt(k){ if(IMG\[k]||!DATA\[k]) return; var bin=atob(DATA\[k]), u=new Uint8Array(bin.length); for(var i=0;i<bin.length;i++) u\[i]=bin.charCodeAt(i); var im=new Image(); im.onload=function(){ IMG\[k]=im; delete DATA\[k]; if(SH&&SH.art===k) drawSheet(); }; im.src=URL.createObjectURL(new Blob(\[u],{type:'image/png'})); }
 function sheetShow(j){ var o=null; try{ o=JSON.parse(dec(j)); }catch(e){ o=null; } if(!o) return; var same=SH&&SH.k===o.k; SH=o; PMAP={}; if(o.props){ for(var pi=0;pi<o.props.length;pi++){ var pr=o.props\[pi], ts=pr.t||\[]; for(var ti=0;ti+1<ts.length;ti+=2) PMAP\[ts\[ti+1]+','+ts\[ti]]=pr; } } if(!same) row=0; if(o.sel&&o.sel.length===4){ sel={a:+o.sel\[0],b:+o.sel\[1],c:+o.sel\[2],d:+o.sel\[3],n:''}; if(!same) row=clampNum(Math.min(sel.b,sel.d)-1,0,maxRow()); } else if(!same) sel=null; hov=-1; paint(byId('dropt'),SH.t); drawToggles(); loadArt(SH.art); drawSheet(); footSel(); }
 function clampG(){ if(!B) return; G.x=clampNum(G.x,B.x0,B.x1-G.w); G.y=clampNum(G.y,B.y0,B.y1-G.h); }
 function applyCursor(){ var two=(Z>=2); var r=document.documentElement.style; r.setProperty('--cur',two?"url('lc_cur_neutral2.png') 7 2, auto":"url('lc_cur_neutral.png') 3 1, auto"); r.setProperty('--cur-drag',two?"url('lc_cur_drag2.png') 12 14, move":"url('lc_cur_drag.png') 6 7, move"); }
 function setGeom(x,y,w,h,z,bx0,by0,bx1,by1){ G={x:+x,y:+y,w:+w,h:+h}; Z=+z; B={x0:+bx0,y0:+by0,x1:+bx1,y1:+by1}; document.body.style.zoom=Z; applyCursor(); }
 var pending=false;
 function flush(){ pending=false; clampG(); ws({pos:G.x+','+G.y}); }
 function sched(){ if(!pending){ pending=true; requestAnimationFrame(flush); } }
 shell.addEventListener('pointerdown',function(e){ if(e.button!==0||!e.target.classList.contains('pan')) return; if(dropOn) setDrop(false); pan={sx:e.screenX,sy:e.screenY,x:G.x,y:G.y}; try{ shell.setPointerCapture(e.pointerId); }catch(err){} e.preventDefault(); });
 shell.addEventListener('pointermove',function(e){ if(!pan) return; G.x=pan.x+(e.screenX-pan.sx); G.y=pan.y+(e.screenY-pan.sy); clampG(); sched(); });
 shell.addEventListener('pointerup',function(e){ if(!pan) return; pan=null; flush(); topic({stamppage:'geom',x:G.x,y:G.y}); focusMap(); });
 function show(){ shell.classList.remove('on'); void shell.offsetWidth; shell.classList.add('on'); }
 function hide(){ shell.classList.remove('on'); setDrop(false); }
 function boot(){ topic({stamppage:'ready'}); }
 Promise.all(\[document.fonts.load("8px po8"),document.fonts.load("16px monogram")]).then(fontsReady,fontsReady);
 if(window.BYOND){ boot(); } else { window.addEventListener('byond-ready',boot); }
 </script></body></html>
"}
