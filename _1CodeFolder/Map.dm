var/list/Turfs=list()
var/list/CustomTurfs=list()
obj/var/
	LogPEndurance=5000000000
turf/var/
	EdgeOptOut=0
	Destructable=1
	Water
	Shallow=0
	Plant=0
	Lava=0
	Deluged=0//Drown
	InitialType
	PrimaryTurfType
	SecondaryTurfType
	Destroyer
	LogPEndurance=5000000000

turf
	verb
		Select_Turf()
			set src in view(10, usr)
			set category=null
			if(istype(src, /turf/Special))
				return
			if(!usr.Mapper&&!usr.Admin)
				return
			var/obj/Others/Build/C=new
			C.Creates=src.type
			if(istype(src,/turf/CustomTurf))
				var/turf/CustomTurf/CT=src
				usr.CustomTurfIcon=src.icon
				usr.CustomTurfState=src.icon_state
				usr.CustomTurfRoof=CT.Roof
				usr.CustomTurfDensity=src.density
				usr.CustomTurfOpacity=src.opacity
			C.icon=src.icon
			C.icon_state=src.icon_state
			C.layer=src.layer
			C.pixel_x=src.pixel_x
			C.pixel_y=src.pixel_y
			C.density=src.density
			C.opacity=src.opacity
			C.Temp=1
			usr.Target=C
			usr << "Selected [src]."
obj/Turfs
	verb
		Select_Object()
			set name="Select Turf"
			set src in view(10, usr)
			set category=null
			if(!usr.Mapper&&!usr.Admin)
				return
			var/obj/Others/Build/C=new
			C.Creates=src.type
			if(istype(src,/obj/Turfs/CustomObj1))
				usr.CustomObj1Icon=src.icon
				usr.CustomObj1State=src.icon_state
				usr.CustomObj1Layer=src.layer
				usr.CustomObj1Density=src.density
				usr.CustomObj1Opacity=src.opacity
				usr.CustomObj1X=src.pixel_x
				usr.CustomObj1Y=src.pixel_y
				usr.CustomObjEdge = src:edge
			C.icon=src.icon
			C.icon_state=src.icon_state
			C.layer=src.layer
			C.pixel_x=src.pixel_x
			C.pixel_y=src.pixel_y
			C.density=src.density
			C.opacity=src.opacity
			C.Temp=1
			usr.Target=C
			usr << "Selected [src]."
obj/KatieObj
	verb
		Select_Katie_Object()
			set name="Select Turf"
			set src in view(10, usr)
			set category=null
			if(!usr.Mapper&&!usr.Admin)
				return
			var/obj/Others/Build/C=new
			C.Creates=src.type
			C.icon=src.icon
			C.icon_state=src.icon_state
			C.layer=src.layer
			C.pixel_x=src.pixel_x
			C.pixel_y=src.pixel_y
			C.density=src.density
			C.opacity=src.opacity
			C.Temp=1
			usr.Target=C
			usr << "Selected [src]."


var/image/Glare=image(icon='ArtificalObj.dmi',icon_state="Glare",layer=5)
var/list/nonDestroyable_turfs = list("/turf/Special/Blank",
								"/turf/Special/Sky1",
								"/turf/Special/Sky2",
								"/turf/Special/Stars",
								"/turf/Special/EventStars")

proc/ReleaseProp(obj/O)
	if(!O) return
	global.worldObjectList -= O
	GfxReleaseAtom(O)

proc/VoidDestroy(turf/A)
	if(isturf(A))
		if(A.type!=/turf/Dirt1&&A.Destructable)
			var/turf/nt = new/turf/Special/Static(locate(A.x,A.y,A.z))
			LightingRecomputeNear(nt)
	else if(isobj(A))
		var/turf/nt = new/turf/Special/Static(locate(A.x,A.y,A.z))
		ReleaseProp(A)
		LightingRecomputeNear(nt)
	else if(ismob(A))
		del(A)

proc/Destroy(turf/A,var/DestroyDamageMulti)
	if(isturf(A))
		if(!nonDestroyable_turfs.Find("[A.type]") && A.Destructable)
			var/turf/nt
			if(usr==0)
				nt = new/turf/Dirt1(locate(A.x,A.y,A.z))
				A.Destroyer=null
			else
				if(A.Health<DestroyDamageMulti)
					nt = new/turf/Dirt1(locate(A.x,A.y,A.z))
					A.Destroyer=usr.ckey
			if(nt)
				LightingRecomputeNear(nt) //wall gone: re-light through the new gap
	else if(isobj(A))
		if(A.Destructable)
			if(istype(A, /obj/Items/Sword)&&!A.suffix)
				var/obj/Items/Sword/s=A
				s.suffix="*Broken*"
				s.Broken=1
				Dust(s.loc)
			else
				Dust(A.loc)
				ReleaseProp(A)
	else if(ismob(A))
		del(A)


obj/Turfs
	Health=100
	Savable=0
	Destructable=1
	FlyOverAble=1
	Spawn_Timer=3000
	var/Glass=0

obj/Turfs/Edges/Grabbable=0
obj/Turfs/Edges/Attackable=0

obj/Planets
	Health=1.#INF
	proc/Orbit()
		while(src)
			if(istype(src,/obj/Planets/Sanctuary))
				animate(src,alpha=rand(0,50),time=15)
			step_rand(src)
			/*for(var/obj/Planets/Sanctuary/A)
				for(var/obj/Planets/AlienRuin/B)
					B.x=A.x+5
					B.y=A.y+1
					B.z=A.z*/
			sleep(1500)
	New()
		..()
		var/icon/b=new(src.icon)
		if(b.Width()>32)
			src.pixel_x=(b.Width()-32)/-2
		if(b.Height()>32)
			src.pixel_y=(b.Height()-32)/-2
//		spawn()src.Orbit()
	Del()
		icon_state="boom"
		sleep(10)
		..()


	var/Zz
	Buildable=0
	Savable=1
	Grabbable=0
	density=1
	icon='Planets.dmi'
/*	Ra
		icon='SpaceStations.dmi'
		icon_state="Ra"
		Zz=5
	Slifer
		icon='SpaceStations.dmi'
		icon_state="Slifer"
		Zz=3
	Obelisk
		icon='SpaceStations.dmi'
		icon_state="Obelisk"
		Zz=4*/
	AlienRuin
		Zz=8
	AlienOcean
		Zz=10
	AlienDesolate
		Zz=9
	Sanctuary
		icon_state="Sanctuary"
		Zz=18

	Earth
		icon_state="Earth"
		Zz=2
/*	CaliforniaUnderwater
		icon_state="Earth"
		Zz=4
	Namek
		icon_state="Namek"
		Zz=2*/
/*	Vegeta
		icon_state="Vegeta"
		Zz=3*/
/*	TropicThunder
		icon_state="Vegeta"
		Zz=1*/
	Arconia
		icon_state="Arconia"
		Zz=3
/*	DinosaurGames
		icon_state="Arconia"
		Zz=7
	Ice
		icon_state="Ice"
		Zz=4
	Sanctuary
		icon_state="Sanctuary"
		Zz=6*/
	AlienRuin
		icon_state="Alien"
		Zz=8
	AlienGrassland
		icon_state="Alien"
		Zz=8
	AlienOcean
		icon_state="Alien"
		Zz=10
	AlienArctic
		icon_state="Alien"
		Zz=10
	AlienDesolate
		icon_state="Alien"
		Zz=9
	PirateColony
		icon_state="Asteroid"
		Zz=12
	Alien
		icon_state="Alien"


mob/var/tmp/UpgradeTime=0

turf
	Health=9000000000000000
	IconsX
		Savable=0
		icon='NewTurfs.dmi'
		Icon59
			Enter(mob/M)
				if(istype(M,/mob))
					if(!M.Flying&&M.z==8)
						if(prob(50))M.loc=locate(M.x,M.y,7)
				return ..()
			icon_state="59"

//Dirt turfs
	Dirt1
		icon='Dirt.dmi'
		icon_state="Dirt1"
		PrimaryTurfType="Floor"
		SecondaryTurfType="Dirt"
	Dirt99
		icon='Dirt.dmi'
		icon_state="Dirt99"
		PrimaryTurfType="Floor"
		SecondaryTurfType="Dirt"
		GainLoop(mob/source)
			..()
			if(!source.passive_handler.Get("StaticWalk")&&!source.Dead)
				source.Health -= 0.005
//Sand turfs
//Grass turfs

//Natural turfs
	Ice1
		icon='Natural.dmi'
		icon_state="Ice1"
//Technology turfs
	Tech1
		icon='Technology.dmi'
		icon_state="Tech1"
	Tech2
		icon='Technology.dmi'
		icon_state="Tech2"
	Tech3
		icon='Technology.dmi'
		icon_state="Tech3"
	Tech4
		icon='Technology.dmi'
		icon_state="Tech4"
	Tech5
		icon='Technology.dmi'
		icon_state="Tech5"
	Tech5B
		icon='Technology.dmi'
		icon_state="Tech5B"
	Tech6
		icon='Technology.dmi'
		icon_state="Tech6"
	Tech7
		icon='Technology.dmi'
		icon_state="Tech7"
	Tech8
		icon='Technology.dmi'
		icon_state="Tech8"
	Tech9
		icon='Technology.dmi'
		icon_state="Tech9"
	Tech10
		icon='Technology.dmi'
		icon_state="Tech10"
	Tech11
		icon='Technology.dmi'
		icon_state="Tech11"
	Tech12
		icon='Technology.dmi'
		icon_state="Tech12"
	Tech13
		icon='Technology.dmi'
		icon_state="Tech13"
	Tech14
		icon='Technology.dmi'
		icon_state="Tech14"
	Tech15
		icon='Technology.dmi'
		icon_state="Tech15"
	Tech16
		icon='Technology.dmi'
		icon_state="Tech16"
	Tech17
		icon='Technology.dmi'
		icon_state="Tech17"
//Tiles and Carpets turfs
//Misc turfs
//Wall turfs
	Wall4
		icon='Walls.dmi'
		icon_state="Wall4"
		density=1
	Wall5
		icon='Walls.dmi'
		icon_state="Wall5"
		density=1
	Wall6
		Health=10000000000
		icon='Walls.dmi'
		icon_state="Wall6"
		density=1
	Wall6R
		icon='Walls.dmi'
		icon_state="Wall6R"
		density=1
	Wall6G
		icon='Walls.dmi'
		icon_state="Wall6G"
		density=1
	Wall6B
		icon='Walls.dmi'
		icon_state="Wall6B"
		density=1
	Wall6Y
		icon='Walls.dmi'
		icon_state="Wall6Y"
		density=1
	Wall6W
		icon='Walls.dmi'
		icon_state="Wall6W"
		density=1
	Wall49
		icon='Walls.dmi'
		icon_state="Wall49"
		density=1
	Wall54
		icon='Walls.dmi'
		icon_state="Wall54"
		density=1
	Wall57
		icon='Walls.dmi'
		icon_state="Wall57"
		density=1
//Roof turfs
//Midgar Tiles
	MidgarTiles
		MidgarRoofEast
			icon='Midgar Tiles.dmi'
			icon_state="IndusRoofEast"
			FlyOverAble=0
			layer=3
			density=1
			opacity=1
			Enter(atom/A)
				if(FlyOverAble||A:IgnoreFlyOver==1) return ..()
				else return
			Destructable=0
		MidgarRoofWest
			icon='Midgar Tiles.dmi'
			icon_state="IndusRoofWest"
			FlyOverAble=0
			layer=3
			density=1
			opacity=1
			Enter(atom/A)
				if(FlyOverAble||A:IgnoreFlyOver==1) return ..()
				else return
			Destructable=0
		MidgarRoofNorth
			icon='Midgar Tiles.dmi'
			icon_state="IndusRoofNorth"
			FlyOverAble=0
			layer=3
			density=1
			opacity=1
			Enter(atom/A)
				if(FlyOverAble||A:IgnoreFlyOver==1) return ..()
				else return
			Destructable=0
		MidgarRoofSouth
			icon='Midgar Tiles.dmi'
			icon_state="IndusRoofSouth"
			FlyOverAble=0
			layer=3
			density=1
			opacity=1
			Enter(atom/A)
				if(FlyOverAble||A:IgnoreFlyOver==1) return ..()
				else return
			Destructable=0
		MidgarRoofNE
			icon='Midgar Tiles.dmi'
			icon_state="IndusRoofNorthToEast"
			FlyOverAble=0
			layer=3
			density=1
			opacity=1
			Enter(atom/A)
				if(FlyOverAble||A:IgnoreFlyOver==1) return ..()
				else return
			Destructable=0
		MidgarRoofSE
			icon='Midgar Tiles.dmi'
			icon_state="IndusRoofSouthToEast"
			FlyOverAble=0
			layer=3
			density=1
			opacity=1
			Enter(atom/A)
				if(FlyOverAble||A:IgnoreFlyOver==1) return ..()
				else return
			Destructable=0
		MidgarRoofSW
			icon='Midgar Tiles.dmi'
			icon_state="IndusRoofSouthToWest"
			FlyOverAble=0
			layer=3
			density=1
			opacity=1
			Enter(atom/A)
				if(FlyOverAble||A:IgnoreFlyOver==1) return ..()
				else return
			Destructable=0
		MidgarRoofNW
			icon='Midgar Tiles.dmi'
			icon_state="IndusRoofNorthToWest"
			FlyOverAble=0
			layer=3
			density=1
			opacity=1
			Enter(atom/A)
				if(FlyOverAble||A:IgnoreFlyOver==1) return ..()
				else return
			Destructable=0
		MidgarTile1
			icon='Midgar Tiles.dmi'
			icon_state="IndusTile1"
			Destructable=0
		MidgarTile2
			icon='Midgar Tiles.dmi'
			icon_state="IndusTileWarning"
			Destructable=0
		MidgarTile3
			icon='Midgar Tiles.dmi'
			icon_state="IndusRoofGrateLeft"
			Destructable=0
		MidgarTile4
			icon='Midgar Tiles.dmi'
			icon_state="IndusRoofGrateRight"
			Destructable=0
		MidgarStairs
			icon='Midgar Tiles.dmi'
			icon_state="IndusStairs"
			Destructable=0
		MidgarLadder
			icon='Midgar Tiles.dmi'
			icon_state="IndusLadder1"
			Destructable=0
		MidgarLadder2
			icon='Midgar Tiles.dmi'
			icon_state="IndusLadder2"
			Destructable=0
		MidgarLadder3
			icon='Midgar Tiles.dmi'
			icon_state="IndusLadder3"
			Destructable=0
		MidgarSlime
			icon='Midgar Tiles.dmi'
			icon_state="IndusSlime1"
			Destructable=0
		MidgarSlime2
			icon='Midgar Tiles.dmi'
			icon_state="IndusSlime2"
			Destructable=0
		MidgarSlime3
			icon='Midgar Tiles.dmi'
			icon_state="IndusSlime3"
			Destructable=0
		MidgarSlime4
			icon='Midgar Tiles.dmi'
			icon_state="IndusSlime4"
			Destructable=0
		MidgarSlime5
			icon='Midgar Tiles.dmi'
			icon_state="IndusSlime5"
			Destructable=0
		MidgarWall1
			icon='Midgar Tiles.dmi'
			icon_state="Induswall1"
			density=1
			Destructable=0
		MidgarWall2
			icon='Midgar Tiles.dmi'
			icon_state="Induswall3"
			density=1
			Destructable=0
		MidgarWall3
			icon='Midgar Tiles.dmi'
			icon_state="Induswall2"
			density=1
			Destructable=0
		MidgarWall4
			icon='Midgar Tiles.dmi'
			icon_state="Induswall4"
			density=1
			Destructable=0
		Midgarwall5
			icon='Midgar Tiles.dmi'
			icon_state="Induswall5"
			density=1
			Destructable=0
		MidgarBelt
			icon='Midgar Tiles.dmi'
			icon_state="IndusConveyer"
			Destructable=0
		MidgarRapeWindow
			icon='Midgar Tiles.dmi'
			icon_state="Indusrapewindow"
			Destructable=0
			density=1
		MidgarGrate
			icon='Midgar Tiles.dmi'
			icon_state="Grate"
			Destructable=0
		MidgarGrate2
			icon='Midgar Tiles.dmi'
			icon_state="Grate2"
			Destructable=0
		MidgarGrate3
			icon='Midgar Tiles.dmi'
			icon_state="Grate3"
			Destructable=0
			layer=4
		MidgarLightWall
			icon='Midgar Tiles.dmi'
			icon_state="IndusSwitchoff"
			Destructable=0
			density=1
		MidgarLightWall2
			icon='Midgar Tiles.dmi'
			icon_state="IndusSwitchoff"
			Destructable=0
			density=1
		MidgarLightWall3
			icon='Midgar Tiles.dmi'
			icon_state="Induswalllights"
			Destructable=0
			density=1

//Stair turfs
//Custom Turf
	CustomTurf
		var/Roof=0
		icon='ArtificalObj.dmi'
		icon_state="QuestionMark"
		Enter(atom/A)
			if(Roof==1)
				if(FlyOverAble||A:IgnoreFlyOver==1)
					return ..()
				else
					return
			else
				return ..()

turf/Waters
	Health=10000000000
	icon='Waters.dmi'
	Water7
		icon_state="7"
		density=0
		Lava=1
		LavaTile
			icon='LavaTile.dmi'
			icon_state=""
	WaterD
		icon_state="14"
		Water=1


obj/Turfs

	IconsXLBig
		icon='NewOther.dmi'
		Icon46
			icon_state="46"

	IconsX
		icon='NewObjects.dmi'
		Icon139
			icon_state="139"
		Icon140
			icon_state="140"
	Door/LazerDoor
		Buildable=1
		LaserDoor3Wide
			icon='Lazerdoor.dmi'
			icon_state="Closed"
			density=1
			opacity=0
			Glass=1
			bound_width=96
		LazerDoorLeft
			icon='LazerdoorLeft.dmi'
			icon_state="Closed"
			density=1
			opacity=0
			Glass=1
		LazerDoorRight
			icon='LazerdoorRight.dmi'
			icon_state="Closed"
			density=1
			opacity=0
			Glass=1
		LazerDoorMiddle
			icon='LazerdoorMiddle.dmi'
			icon_state="Closed"
			density=1
			opacity=0
			Glass=1
	Door
		Destructable=0
		Buildable=0
		var/DoorID=0 //For LazerDoors.
		var/typee
		var/antispam
		density=1
		Glass=1
		var/GodDoor=0
		var/AutoOpen=0
		Grabbable=0
		icon='Doors.dmi'
		icon_state="Closed1"
		New()
			src.antispam=null
			..()
		Click()
			if(!usr || !usr.client) return
			if(get_dist(usr, src) > 1) return
			if(antispam) return
			var/k = DoorCursorFor(src, usr)
			if(k == "doorclose")
				DoorToggle(usr, 0)
			else if(k == "dooropen" || k == "key")
				DoorToggle(usr, 1)
			else if(!GodDoor)
				var/mob/M = usr
				spawn()
					var/Guess = M.HUDTextPrompt("Door Password")
					if(!src || !M || !M.client) return
					if(get_dist(M, src) > 1 || !density || antispam) return
					if(!isnull(Guess) && Guess == Password)
						DoorToggle(M, 1)
					else if(!isnull(Guess) && Guess != "" && istype(src, /obj/Turfs/Door/LazerDoor))
						M << "<font color=red><small>The lazer door burns your hand!"
						M.AddBurn(1)
		proc/DoorToggle(mob/M, opening)
			var/dur = 6
			if(icon == 'Doors.dmi')
				dur = 15
			antispam = 1
			spawn(dur) antispam = null
			if(opening) Open()
			else Close()
			if(istype(src, /obj/Turfs/Door/LazerDoor) && DoorID)
				for(var/obj/Turfs/Door/LazerDoor/X in world)
					if(X != src && X.DoorID == DoorID)
						X.antispam = 1
						spawn(6) X.antispam = null
						if(opening) X.Open()
						else X.Close()
			if(M && M.client && M.client.cursor_dyn == src)
				M.client.mouse_pointer_icon = CursorFile(M.client, DoorCursorFor(src, M))

		proc/Open()
			density=0
			opacity=0
			typee=1
			if(icon=='Doors.dmi')
				flick("Opening[typee]",src)
				icon_state="Open[typee]"
			else
				flick("Opening",src)
				icon_state="Open"
		proc/Close()
			density=1
			if(!istype(src,/obj/Turfs/Door/LazerDoor))
				opacity=1
			if(icon=='Doors.dmi')
				flick("Closing[typee]",src)
				icon_state="Closed[typee]"
			else
				flick("Closing",src)
				icon_state="Closed"

	MidgarObj
		MidgarBarrel
			icon='Midgar Tiles.dmi'
			icon_state="IndusBarrel"
			density=1
		MidgarCrane
			icon='Midgar Tiles.dmi'
			icon_state="Induscrane"
			layer= 5
		MidgarLaser
			icon='Midgar Tiles.dmi'
			icon_state="Induslaz1"
		MidgarLaser2
			icon='Midgar Tiles.dmi'
			icon_state="Induslaz11"
		MidgarLaser3
			icon='Midgar Tiles.dmi'
			icon_state="Induslaz2"
		MidgarLaser4
			icon='Midgar Tiles.dmi'
			icon_state="Induslaz22"
		MidgarLaser5
			icon='Midgar Tiles.dmi'
			icon_state="Induslaz"
		Midgarchest
			icon='Midgar Tiles.dmi'
			icon_state="IndusChest"
			density=1
		StreetLamp
			icon='Stret Laump.dmi'
			Destructable=0
			density=1
			layer=5
		Lampost
			icon='Lampost and chairs.dmi'
			icon_state="Lampost"
			Destructable=0
			density=1
		Stool
			icon='Lampost and chairs.dmi'
			icon_state="Stool"
			Destructable=0
			layer=4
		TV
			icon='Lampost and chairs.dmi'
			icon_state="Tv"
			Destructable=0
			density=1
		Widescreen
			icon='Lampost and chairs.dmi'
			icon_state="Widescreen"
			Destructable=0
			density=1
		SmallChairE
			icon='Lampost and chairs.dmi'
			icon_state="Small chairE"
			Destructable=0
		SmallChairW
			icon='Lampost and chairs.dmi'
			icon_state="Small chairW"
			Destructable=0
		BenchW
			icon='Lampost and chairs.dmi'
			icon_state="BenchW"
			Destructable=0
		BenchE
			icon='Lampost and chairs.dmi'
			icon_state="BenchE"
			Destructable=0
		Steelstool
			icon='Lampost and chairs.dmi'
			icon_state="Steel Stool"
			Destructable=0
			layer=4
		PlushChair
			icon='Lampost and chairs.dmi'
			icon_state="Chair"
			Destructable=0
	Sign
		icon='Objects.dmi'
		icon_state="Sign"
		density=1
		Buildable=0
		Click()
			if(usr && usr.client)
				usr.client.SignReaderOpen(src)
		Information_Panel
			Buildable=1
			icon='Objects.dmi'
			icon_state="Sign2"
	CustomObj1
		var/edge = FALSE
		icon='ArtificalObj.dmi'
		icon_state="QuestionMark"
	SignTech1
		icon='Lab2.dmi'
		icon_state="WallDisplayA"
		Click()
			if(usr && usr.client)
				usr.client.SignReaderOpen(src)
	SignTech2
		icon='Lab2.dmi'
		icon_state="WallDisplayB"
		Click()
			if(usr && usr.client)
				usr.client.SignReaderOpen(src)
	Console1
		icon='Technology32x64.dmi'
		icon_state="Console1"
		density=1
		bound_height=64
	Console2
		icon='Technology64x64.dmi'
		icon_state="LargeConsole1"
		density=1
		bound_width=64
		layer=3
		pixel_y=-20
	Console3
		icon='Technology64x64.dmi'
		icon_state="LargeConsole2"
		density=1
		bound_width=64
		layer=2
		pixel_y=-20
	Console4
		icon='Lab.dmi'
		icon_state="Lab1"
		density=1
	Console5
		icon='Lab.dmi'
		icon_state="Lab2"
		density=1
	Console6L
		icon='Lab.dmi'
		icon_state="PanelL"
		density=1
	Console6R
		icon='Lab.dmi'
		icon_state="PanelR"
		density=1
	Console6R2
		icon='Lab.dmi'
		icon_state="PanelR2"
		density=1
	Console6Top
		icon='Lab.dmi'
		icon_state="PanelTop"
		layer=4
	PipeNS
		icon='Lab.dmi'
		icon_state="pipes"
		dir=NORTH
		name="Pipe"
	PipeWE
		icon='Lab.dmi'
		icon_state="pipes"
		dir=EAST
		Buildable=0
	TechObject1
		icon='ArtificalObj.dmi'
		icon_state="Fan"
		density=1
	TechObject2
		icon='ArtificalObj.dmi'
		icon_state="Vent"
		density=1
	FishTank1
		icon='Technology32x64.dmi'
		icon_state="FishTank1"
		density=1
		bound_height=64
	FishTank2
		icon='Technology64x64.dmi'
		icon_state="FishTank2"
		density=1
		bound_width=64
		layer=5


	Dryer
		icon='Dryer.png'
		density=1
		layer=MOB_LAYER+1
	Phone
		icon='Phone.png'
		density=1
		pixel_x=4
		layer=OBJ_LAYER+1
	Radio_Stand
		icon='RadioStand.png'
		density=1
		layer=MOB_LAYER+1


turf/Special
	Buildable=0
	Blank
		opacity=1
		Enter(mob/A)
			if(ismob(A))
				//Let people build in blankspace if they have XYZ sight.
				if(A.Admin)
					return ..()
				if(A.Mapper)
					return ..()
				else
					return
			else return //why was this del(A)
	Black
	CaveEntrance
		icon='Special.dmi'
		icon_state="Special4"
//	PDTurf
//		icon='PDTurf.dmi'
//		icon_state="1"
	Static
		Buildable = 1
		icon='Special.dmi'
		icon_state="Special5"
		GainLoop(mob/source)
			..()
			if(!source.passive_handler.Get("StaticWalk")&&!source.Dead)
				source.Health -= 0.005

	Stars
		icon = 'StarPixel.dmi'
		icon_state="2"
		Health=1345345400000000000000000
		Buildable = 1
		GainLoop(mob/source)
			..()
			source.loseOxygen(1)
	EventStars
		icon='StarPixel.dmi'
		icon_state="3"
		Health=100000000000
		Buildable = 1
		GainLoop(mob/source)
			..()
			source.loseOxygen(1)
	DemonWorldPortal
		icon='Demon World Test.dmi'
		Health=1000000000

	Tech5T
		icon='Special.dmi'
		icon_state="Tech5T"
	Tech5TB
		icon='Special.dmi'
		icon_state="Tech5TB"
	Orb
		icon='Special.dmi'
		icon_state="Special8"
		density=0
	Ladder
		icon='Special.dmi'
		icon_state="Special3"
		density=0
	Sky1
		density=1
		icon='Special.dmi'
		icon_state="Special2"
	Sky2
		density=1
		icon='Special.dmi'
		icon_state="Special1"
	Teleporter
		var/X
		var/Y
		var/Z
		Enter(mob/A)
			if(istype(A,/mob))
				LoadBeforeMove(A)
				A.loc=locate(X,Y,Z)
			else
				del(A)
	Ichor_Water
		icon='Ichor Turf.dmi'
		icon_state="water"
		density=0
		Destructable=0
	Midgar_Ichor
		icon='Ichor Turf.dmi'
		icon_state="ground"
		Destructable=0
	Midgar_IchorWall
		icon='Ichor Turf.dmi'
		icon_state="wall"
		density=1
		Destructable=0
	MidgarIchorW
		icon='Ichor Turf.dmi'
		icon_state="edgeW"
		density=0
	MidgarIchorS
		icon='Ichor Turf.dmi'
		icon_state="edgeS"
		density=0
	MidgarIchorE
		icon='Ichor Turf.dmi'
		icon_state="edgeE"
		density=0
	MidgarIchorN
		icon='Ichor Turf.dmi'
		icon_state="edgeN"
		density=0
		Destructable=0
	BigTrainEngineR
		icon='Train Large.dmi'
		icon_state="EngineR"
		density=1
		layer=4
		Destructable=0
	BigTrainEngineL
		icon='Train Large.dmi'
		icon_state="EngineL"
		density=1
		layer=4
		Destructable=0
	BigTrainCarrageR
		icon='Train Large.dmi'
		icon_state="CarrageR"
		density=1
		layer=4
		Destructable=0
	BigTrainCarrageL
		icon='Train Large.dmi'
		icon_state="CarrageL"
		density=1
		layer=4
		Destructable=0
	midgarTrainFloor
		icon='TrainInterior.dmi'
		icon_state="trainFloorAnim"
		density=0
		layer=1
		Destructable=0
	midgarTrainGrate
		icon='TrainInterior.dmi'
		icon_state="trainFloorGrateAnim"
		density=0
		Destructable=0
	midgarTrainPole
		icon='TrainInterior.dmi'
		icon_state="tPoleBotAnim"
		density=1
		Destructable=0
	midgarTrainPoleTop
		icon='TrainInterior.dmi'
		icon_state="tPoleTopAnim"
		density=0
		layer=5
		Destructable=0
	midgarTrainBenchTop
		icon='TrainInterior.dmi'
		icon_state="tBenchAnim"
		density=0
		layer=1
		Destructable=0
	midgarTrainBenchBottom
		icon='TrainInterior.dmi'
		icon_state="rTBenchAnim"
		density=0
		layer=5
		Destructable=0
	midgarBench
		icon='TrainInterior.dmi'
		icon_state="bench"
		density=0
		layer=4
		Destructable=0
	MidgarTrackAnim
		icon='trackanim.dmi'
		icon_state="Animation"
		density=0
		Destructable=0
	MidgarTrackAnim2
		icon='trackanim.dmi'
		icon_state="Animation2"
		density=0
		Destructable=0


// JENOVA STUFF//
	jenovaReactorBLeft
		icon='Jenova stuff.dmi'
		icon_state="bLeft"
		density=0
		Destructable=0

	jenovaReactorBRight
		icon='Jenova stuff.dmi'
		icon_state="bRight"
		density=0
		Destructable=0

	jenovaReactorCLeft
		icon='Jenova stuff.dmi'
		icon_state="mLeft"
		density=0
		Destructable=0

	jenovaReactorCRight
		icon='Jenova stuff.dmi'
		icon_state="mRight"
		density=0
		Destructable=0

	jenovaReactorTLeft
		icon='Jenova stuff.dmi'
		icon_state="tLeft"
		density=0
		Destructable=0

	jenovaReactorTRight
		icon='Jenova stuff.dmi'
		icon_state="tRight"
		density=0
		Destructable=0

	jenovaReactorBRight
		icon='Jenova stuff.dmi'
		icon_state="bRight"
		density=0
		Destructable=0

	jenovaReactorBLeft
		icon='Jenova stuff.dmi'
		icon_state="bLeft"
		density=0
		Destructable=0

	jenovaTankB
		icon='Jenova stuff.dmi'
		icon_state="tankBottom"
		density=0
		layer=4
		Destructable=0

	jenovaTankC
		icon='Jenova stuff.dmi'
		icon_state="tankMiddle"
		density=0
		layer=4
		Destructable=0

	jenovaTankT
		icon='Jenova stuff.dmi'
		icon_state="tankTop"
		density=0
		layer=4
		Destructable=0

	jenovaBG
		icon='KelvinReactor.dmi'
		icon_state="Jenova BG"
		density=0
		Destructable=0


obj/Special
	Savable=0
	TeleporterLocked
		density=1
		Grabbable=0
		icon='Lab.dmi'
		icon_state="WarpLocked"
		pixel_x=(TILE_PX-32)/2
		pixel_y=(TILE_PX-32)/2
		Health=1.#INF
	Teleporter2
		var/SetSpawn = null
		New()
			..()
			//src.transform*=1.5
		Del()
			if(src.AssociatedWarper)
				del src.AssociatedWarper
			..()
		density=1
		Grabbable=0
		icon='SparkleYellow.dmi'
		pixel_x=(TILE_PX-32)/2
		pixel_y=(TILE_PX-32)/2
		var/gotoX
		var/gotoY
		var/gotoZ
		var/tmp/obj/Special/Teleporter2/AssociatedWarper
		var/SeaTransport //Across water
		var/UndergroundTransport //underground / under sea
		var/SkyTransport //into sky
		var/LandTransport //fast, across land
		var/warperTimeLock = 0
		var/HellTeleport
		var/AfterlifePortal
		Underground_Teleport
			icon='SparkleIndigo.dmi'
			UndergroundTransport=1
		Sea_Teleport
			icon='SparklePurple.dmi'
			SeaTransport=1
		Undersea_Teleport
			icon='SparklePurple.dmi'
			SeaTransport=1
			UndergroundTransport=1
		Sky_Teleport
			icon='SparkleBlue.dmi'
			SkyTransport=1
		Land_Teleport
			icon='SparkleRed.dmi'
			LandTransport=1
		Health=1.#INF

		SpecialTele
			GoAbove
			GoBelow
			GoDeep
			GoHigh
		TavernTeleporter
			gotoX=404
			gotoY=338
			gotoZ=12
			Savable=0
		Depths
			icon='DeathBallStrong.dmi'
			pixel_x=0
			pixel_y=0
			HellTeleport=1
			gotoX=320
			gotoY=342
			gotoZ=8
			Savable=0

	PermaBarrier
		Grabbable=0
		Savable=0
		density=1
		var/Glass=1
		icon='enchantmenticons.dmi'
		icon_state="Barrier"
		Health=1.#INF

	SpawnPoint
		Grabbable=0
		invisibility=98
		var/list/RacesAllowed=list()
		var/ActiveSpawn=1
		var/DefaultSpawn=1
		Savable=0
		Health=1.#INF


	StaticSurf
		icon='Special.dmi'
		icon_state="Special5S"

	PlanetLooperNS //The North/South Planet Looper Object. These should be placed ideally at 1X/1Y and 1X/500Y respectively.
		density=1
		Health=1.#INF
		bound_width=TILE_PX*500

	PlanetLooperEW //The East/West Planet Looper Object. These should be placed ideally at 1X/1Y and 500X/1Y respectively.
		density=1
		Health=1.#INF
		bound_height=TILE_PX*500

	midgarTrainWallBottom
		icon='TrainInterior.dmi'
		icon_state="tWallBotAnim"
		density=1
		layer=3
		Grabbable=0
		Health=1.#INF
		Destructable=0

	shinraLogo
		icon='Shinra.png'
		density=0
		layer=3
		Grabbable=0
		Health=1.#INF
		Destructable=0
		Savable=0

	JENOVA
		icon='Jenova stuff.dmi'
		icon_state="JENOVA"
		density=0
		layer=3
		Destructable=0

	Taxi1
		icon='tcab.dmi'
		icon_state="taxiR"
		density=1
		layer=3
		Destructable=0

	Taxi2
		icon='tcab.dmi'
		icon_state="taxiL"
		density=1
		layer=3
		Destructable=0

	soldierLogo
		icon='soldierlogo.png'
		density=0
		layer=3
		Grabbable=0
		Health=6957830600000000000000000
		Destructable=0
		Savable=0

	midgarTrainWallTop
		icon='TrainInterior.dmi'
		icon_state="tWallTopAnim"
		density=1
		opacity=0
		Grabbable=0
		FlyOverAble=0
		layer=3
		Savable=0
		Health=6957830600000000000000000
		Destructable=0

obj/Turfs/Edges
	RockEdgeS
		icon='Edges.dmi'
		icon_state="1"
		dir=SOUTH
		Buildable=0
	RockEdgeW
		icon='Edges.dmi'
		icon_state="1"
		dir=WEST
		Buildable=0
	RockEdgeE
		icon='Edges.dmi'
		icon_state="1"
		dir=EAST
		Buildable=0
	RockEdge2S
		icon='Edges.dmi'
		icon_state="2"
		dir=SOUTH
		Buildable=0
	RockEdge2W
		icon='Edges.dmi'
		icon_state="2"
		dir=WEST
		Buildable=0
	RockEdge2E
		icon='Edges.dmi'
		icon_state="2"
		dir=EAST
		Buildable=0
	RockGray2S
		icon='grayrockedges.dmi'
		dir=SOUTH
		Buildable=0
	RockGray2W
		icon='grayrockedges.dmi'
		dir=WEST
		Buildable=0
	RockGray2E
		icon='grayrockedges.dmi'
		dir=EAST
		Buildable=0
	Edge3S
		icon='Edges.dmi'
		icon_state="3"
		dir=SOUTH
		Buildable=0
	Edge3W
		icon='Edges.dmi'
		icon_state="3"
		dir=WEST
		Buildable=0
	Edge3E
		icon='Edges.dmi'
		icon_state="3"
		dir=EAST
		Buildable=0
	Edge4S
		icon='Edges.dmi'
		icon_state="4"
		dir=SOUTH
		Buildable=0
	Edge4W
		icon='Edges.dmi'
		icon_state="4"
		dir=WEST
		Buildable=0
	Edge4E
		icon='Edges.dmi'
		icon_state="4"
		dir=EAST
		Buildable=0
	Edge5S
		icon='Edges.dmi'
		icon_state="5"
		dir=SOUTH
		Buildable=0
	Edge5W
		icon='Edges.dmi'
		icon_state="5"
		dir=WEST
		Buildable=0
	Edge5E
		icon='Edges.dmi'
		icon_state="5"
		dir=EAST
		Buildable=0
	Edge6S
		icon='Edges.dmi'
		icon_state="6"
		dir=SOUTH
		Buildable=0
	Edge6W
		icon='Edges.dmi'
		icon_state="6"
		dir=WEST
		Buildable=0
	Edge6E
		icon='Edges.dmi'
		icon_state="6"
		dir=EAST
		Buildable=0
	MetalEdgeS
		icon='Icons/Objects/EdgesDir.dmi'
		icon_state="metal"
		dir=SOUTH
		Buildable=0
	MetalEdgeE
		icon='Icons/Objects/EdgesDir.dmi'
		icon_state="metal"
		dir=EAST
		Buildable=0
	MetalEdgeW
		icon='Icons/Objects/EdgesDir.dmi'
		icon_state="metal"
		dir=WEST
		Buildable=0
	DarkEdgeS
		icon='Icons/Objects/EdgesDir.dmi'
		icon_state="dark"
		dir=SOUTH
		Buildable=0
	DarkEdgeE
		icon='Icons/Objects/EdgesDir.dmi'
		icon_state="dark"
		dir=EAST
		Buildable=0
	DarkEdgeW
		icon='Icons/Objects/EdgesDir.dmi'
		icon_state="dark"
		dir=WEST
		Buildable=0
	GrayEdgeS
		icon='Edges.dmi'
		icon_state="7"
		dir=SOUTH
		Buildable=0
	GrayEdgeE
		icon='Edges.dmi'
		icon_state="7"
		dir=EAST
		Buildable=0
	GrayEdgeWest
		icon='Edges.dmi'
		icon_state="7"
		dir=WEST
		Buildable=0

/turf/KatieTurf/Floor/Floor_17/Buildable = 0
/turf/KatieTurf/Floor/Floor_18/Buildable = 0
/turf/KatieTurf/Floor/Floor_19/Buildable = 0
/turf/KatieTurf/Floor/Floor_22/Buildable = 0
/turf/KatieTurf/Floor/Floor_24/Buildable = 0
/turf/KatieTurf/Floor/Floor_25/Buildable = 0
/turf/KatieTurf/Floor/Floor_7/Buildable = 0
/turf/KatieTurf/Floor/Floor_9/Buildable = 0
/turf/KatieTurf/Roof/Roof_22/Buildable = 0
/turf/KatieTurf/Roof/Roof_23/Buildable = 0
/turf/KatieTurf/Roof/Roof_24/Buildable = 0
/turf/KatieTurf/Roof/Roof_25/Buildable = 0
/turf/KatieTurf/Roof_Obj/Roof_13/Buildable = 0
/turf/KatieTurf/Roof_Obj/Roof_14/Buildable = 0
/turf/KatieTurf/Roof_Obj/Roof_15/Buildable = 0
/turf/KatieTurf/Roof_Obj/Roof_16/Buildable = 0
/turf/KatieTurf/Roof_Obj/Roof_3/Buildable = 0
/turf/KatieTurf/Roof_Obj/Roof_4/Buildable = 0
/turf/KatieTurf/Roof_Obj/Roof_5/Buildable = 0
/turf/KatieTurf/Roof_Obj/Roof_6/Buildable = 0
/turf/KatieTurf/Roof_Obj/Roof_7/Buildable = 0
/turf/KatieTurf/Space/Buildable = 0
/turf/KatieTurf/Space/Floors/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_0/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_1/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_10/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_100/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_101/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_102/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_103/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_104/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_105/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_106/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_107/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_108/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_109/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_110/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_111/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_112/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_113/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_114/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_115/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_116/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_117/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_118/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_119/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_120/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_121/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_122/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_123/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_124/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_125/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_126/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_127/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_128/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_129/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_130/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_131/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_132/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_133/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_134/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_135/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_136/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_137/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_138/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_139/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_140/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_141/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_142/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_143/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_144/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_145/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_146/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_147/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_148/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_149/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_150/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_151/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_152/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_153/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_154/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_155/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_156/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_157/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_158/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_159/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_16/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_160/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_161/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_162/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_163/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_164/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_165/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_166/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_167/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_168/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_169/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_17/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_170/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_171/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_172/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_173/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_174/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_175/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_176/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_177/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_178/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_179/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_18/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_180/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_181/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_182/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_183/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_184/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_185/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_186/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_187/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_188/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_189/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_19/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_190/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_191/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_192/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_193/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_194/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_195/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_196/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_197/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_198/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_199/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_2/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_20/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_200/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_201/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_202/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_203/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_204/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_205/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_206/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_207/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_208/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_209/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_21/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_210/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_211/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_212/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_213/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_214/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_215/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_216/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_217/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_218/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_219/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_22/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_220/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_221/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_222/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_223/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_224/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_225/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_226/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_227/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_228/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_229/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_23/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_230/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_231/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_232/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_233/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_234/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_235/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_236/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_237/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_238/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_239/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_24/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_240/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_241/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_242/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_243/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_244/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_245/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_246/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_247/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_248/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_249/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_25/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_250/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_251/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_252/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_253/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_254/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_255/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_256/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_257/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_258/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_259/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_26/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_260/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_261/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_262/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_263/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_264/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_265/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_266/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_267/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_268/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_269/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_27/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_270/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_271/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_272/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_273/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_274/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_275/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_276/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_277/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_278/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_279/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_28/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_280/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_281/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_282/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_283/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_284/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_285/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_286/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_287/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_288/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_289/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_29/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_290/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_291/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_292/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_293/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_294/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_295/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_296/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_297/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_298/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_299/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_3/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_30/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_300/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_301/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_302/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_303/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_304/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_305/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_306/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_307/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_308/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_309/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_31/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_310/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_311/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_312/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_313/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_314/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_315/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_316/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_317/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_318/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_319/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_32/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_320/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_321/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_322/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_323/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_324/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_325/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_326/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_327/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_328/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_329/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_33/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_330/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_331/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_332/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_333/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_334/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_335/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_336/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_337/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_338/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_34/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_35/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_36/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_37/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_38/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_39/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_4/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_40/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_41/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_42/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_43/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_44/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_45/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_46/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_47/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_48/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_49/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_5/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_50/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_51/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_52/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_53/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_54/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_55/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_56/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_57/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_58/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_59/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_6/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_60/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_61/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_62/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_63/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_64/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_65/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_66/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_67/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_68/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_69/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_7/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_70/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_71/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_72/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_73/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_74/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_75/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_76/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_77/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_78/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_79/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_8/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_80/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_81/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_82/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_83/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_84/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_85/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_86/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_87/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_88/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_89/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_9/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_90/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_91/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_92/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_93/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_94/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_95/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_96/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_97/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_98/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_99/Buildable = 0
/turf/KatieTurf/Space/Roof/Buildable = 0
/turf/KatieTurf/Space/Roof/Roof_0/Buildable = 0
/turf/KatieTurf/Space/Roof/Roof_1/Buildable = 0
/turf/KatieTurf/Space/Roof/Roof_10/Buildable = 0
/turf/KatieTurf/Space/Roof/Roof_11/Buildable = 0
/turf/KatieTurf/Space/Roof/Roof_12/Buildable = 0
/turf/KatieTurf/Space/Roof/Roof_13/Buildable = 0
/turf/KatieTurf/Space/Roof/Roof_14/Buildable = 0
/turf/KatieTurf/Space/Roof/Roof_15/Buildable = 0
/turf/KatieTurf/Space/Roof/Roof_16/Buildable = 0
/turf/KatieTurf/Space/Roof/Roof_17/Buildable = 0
/turf/KatieTurf/Space/Roof/Roof_18/Buildable = 0
/turf/KatieTurf/Space/Roof/Roof_19/Buildable = 0
/turf/KatieTurf/Space/Roof/Roof_2/Buildable = 0
/turf/KatieTurf/Space/Roof/Roof_20/Buildable = 0
/turf/KatieTurf/Space/Roof/Roof_21/Buildable = 0
/turf/KatieTurf/Space/Roof/Roof_22/Buildable = 0
/turf/KatieTurf/Space/Roof/Roof_23/Buildable = 0
/turf/KatieTurf/Space/Roof/Roof_24/Buildable = 0
/turf/KatieTurf/Space/Roof/Roof_25/Buildable = 0
/turf/KatieTurf/Space/Roof/Roof_26/Buildable = 0
/turf/KatieTurf/Space/Roof/Roof_27/Buildable = 0
/turf/KatieTurf/Space/Roof/Roof_28/Buildable = 0
/turf/KatieTurf/Space/Roof/Roof_29/Buildable = 0
/turf/KatieTurf/Space/Roof/Roof_3/Buildable = 0
/turf/KatieTurf/Space/Roof/Roof_30/Buildable = 0
/turf/KatieTurf/Space/Roof/Roof_31/Buildable = 0
/turf/KatieTurf/Space/Roof/Roof_32/Buildable = 0
/turf/KatieTurf/Space/Roof/Roof_33/Buildable = 0
/turf/KatieTurf/Space/Roof/Roof_34/Buildable = 0
/turf/KatieTurf/Space/Roof/Roof_35/Buildable = 0
/turf/KatieTurf/Space/Roof/Roof_36/Buildable = 0
/turf/KatieTurf/Space/Roof/Roof_37/Buildable = 0
/turf/KatieTurf/Space/Roof/Roof_38/Buildable = 0
/turf/KatieTurf/Space/Roof/Roof_39/Buildable = 0
/turf/KatieTurf/Space/Roof/Roof_4/Buildable = 0
/turf/KatieTurf/Space/Roof/Roof_40/Buildable = 0
/turf/KatieTurf/Space/Roof/Roof_41/Buildable = 0
/turf/KatieTurf/Space/Roof/Roof_42/Buildable = 0
/turf/KatieTurf/Space/Roof/Roof_43/Buildable = 0
/turf/KatieTurf/Space/Roof/Roof_44/Buildable = 0
/turf/KatieTurf/Space/Roof/Roof_45/Buildable = 0
/turf/KatieTurf/Space/Roof/Roof_46/Buildable = 0
/turf/KatieTurf/Space/Roof/Roof_47/Buildable = 0
/turf/KatieTurf/Space/Roof/Roof_48/Buildable = 0
/turf/KatieTurf/Space/Roof/Roof_49/Buildable = 0
/turf/KatieTurf/Space/Roof/Roof_5/Buildable = 0
/turf/KatieTurf/Space/Roof/Roof_50/Buildable = 0
/turf/KatieTurf/Space/Roof/Roof_51/Buildable = 0
/turf/KatieTurf/Space/Roof/Roof_52/Buildable = 0
/turf/KatieTurf/Space/Roof/Roof_53/Buildable = 0
/turf/KatieTurf/Space/Roof/Roof_54/Buildable = 0
/turf/KatieTurf/Space/Roof/Roof_55/Buildable = 0
/turf/KatieTurf/Space/Roof/Roof_56/Buildable = 0
/turf/KatieTurf/Space/Roof/Roof_57/Buildable = 0
/turf/KatieTurf/Space/Roof/Roof_58/Buildable = 0
/turf/KatieTurf/Space/Roof/Roof_59/Buildable = 0
/turf/KatieTurf/Space/Roof/Roof_6/Buildable = 0
/turf/KatieTurf/Space/Roof/Roof_60/Buildable = 0
/turf/KatieTurf/Space/Roof/Roof_61/Buildable = 0
/turf/KatieTurf/Space/Roof/Roof_62/Buildable = 0
/turf/KatieTurf/Space/Roof/Roof_63/Buildable = 0
/turf/KatieTurf/Space/Roof/Roof_7/Buildable = 0
/turf/KatieTurf/Space/Roof/Roof_8/Buildable = 0
/turf/KatieTurf/Space/Roof/Roof_9/Buildable = 0
/turf/KatieTurf/Wall/Wall_29/Buildable = 0
/turf/KatieTurf/Wall/Wall_35/Buildable = 0
/turf/KatieTurf/Wall/Wall_36/Buildable = 0
/turf/KatieTurf/Wall/Wall_37/Buildable = 0
/turf/KatieTurf/Wall/Wall_38/Buildable = 0
/turf/KatieTurf/Wall/Wall_8/Buildable = 0
/turf/MidgarTiles/Buildable = 0
/turf/MidgarTiles/MidgarBelt/Buildable = 0
/turf/MidgarTiles/MidgarGrate/Buildable = 0
/turf/MidgarTiles/MidgarGrate2/Buildable = 0
/turf/MidgarTiles/MidgarGrate3/Buildable = 0
/turf/MidgarTiles/MidgarLadder/Buildable = 0
/turf/MidgarTiles/MidgarLadder2/Buildable = 0
/turf/MidgarTiles/MidgarLadder3/Buildable = 0
/turf/MidgarTiles/MidgarLightWall/Buildable = 0
/turf/MidgarTiles/MidgarLightWall1/Buildable = 0
/turf/MidgarTiles/MidgarLightWall2/Buildable = 0
/turf/MidgarTiles/MidgarLightWall3/Buildable = 0
/turf/MidgarTiles/MidgarRapeWindow/Buildable = 0
/turf/MidgarTiles/MidgarRoofEast/Buildable = 0
/turf/MidgarTiles/MidgarRoofNE/Buildable = 0
/turf/MidgarTiles/MidgarRoofNW/Buildable = 0
/turf/MidgarTiles/MidgarRoofNorth/Buildable = 0
/turf/MidgarTiles/MidgarRoofSE/Buildable = 0
/turf/MidgarTiles/MidgarRoofSW/Buildable = 0
/turf/MidgarTiles/MidgarRoofSouth/Buildable = 0
/turf/MidgarTiles/MidgarRoofWest/Buildable = 0
/turf/MidgarTiles/MidgarSlime/Buildable = 0
/turf/MidgarTiles/MidgarSlime2/Buildable = 0
/turf/MidgarTiles/MidgarSlime3/Buildable = 0
/turf/MidgarTiles/MidgarSlime4/Buildable = 0
/turf/MidgarTiles/MidgarSlime5/Buildable = 0
/turf/MidgarTiles/MidgarTile1/Buildable = 0
/turf/MidgarTiles/MidgarTile2/Buildable = 0
/turf/MidgarTiles/MidgarTile3/Buildable = 0
/turf/MidgarTiles/MidgarTile4/Buildable = 0
/turf/MidgarTiles/MidgarWall1/Buildable = 0
/turf/MidgarTiles/MidgarWall2/Buildable = 0
/turf/MidgarTiles/MidgarWall3/Buildable = 0
/turf/MidgarTiles/MidgarWall4/Buildable = 0
/turf/MidgarTiles/Midgarwall5/Buildable = 0
/turf/Tech1/Buildable = 0
/turf/Tech10/Buildable = 0
/turf/Tech11/Buildable = 0
/turf/Tech12/Buildable = 0
/turf/Tech13/Buildable = 0
/turf/Tech14/Buildable = 0
/turf/Tech15/Buildable = 0
/turf/Tech16/Buildable = 0
/turf/Tech17/Buildable = 0
/turf/Tech2/Buildable = 0
/turf/Tech3/Buildable = 0
/turf/Tech4/Buildable = 0
/turf/Tech5/Buildable = 0
/turf/Tech5B/Buildable = 0
/turf/Tech6/Buildable = 0
/turf/Tech7/Buildable = 0
/turf/Tech8/Buildable = 0
/turf/Tech9/Buildable = 0
/turf/Wall4/Buildable = 0
/turf/Wall49/Buildable = 0
/turf/Wall5/Buildable = 0
/turf/Wall54/Buildable = 0
/turf/Wall57/Buildable = 0
/turf/Wall6/Buildable = 0
/turf/Wall6B/Buildable = 0
/turf/Wall6G/Buildable = 0
/turf/Wall6R/Buildable = 0
/turf/Wall6W/Buildable = 0
/turf/Wall6Y/Buildable = 0
/turf/KatieTurf/Space/Floors/Floor_11/Buildable = 1
/turf/KatieTurf/Space/Floors/Floor_12/Buildable = 1
/turf/KatieTurf/Space/Floors/Floor_13/Buildable = 1
/turf/KatieTurf/Space/Floors/Floor_14/Buildable = 1
/turf/KatieTurf/Space/Floors/Floor_15/Buildable = 1
/turf/MidgarTiles/MidgarStairs/Buildable = 1
