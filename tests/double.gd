extends SceneTree
const Game=preload("res://scripts/game.gd")
const S=Game.Story
const P=Game.P
var g
var fails:=0
var checks:=0
var args:=PackedStringArray()

func _initialize()->void:
	begin.call_deferred()

func check(ok:bool,message:String)->void:
	checks+=1
	if not ok:
		fails+=1
		push_error("SECOND PRINT "+message)

func wait(t:float)->void:
	var end:float=g.elapsed+t
	while g.elapsed<end:
		await process_frame
	if not g.headless:await RenderingServer.frame_post_draw

func snap(name:String)->void:
	if not g.headless and ("all" in args or name in args):
		root.get_texture().get_image().save_png("res://captures/d_"+name+".png")

func begin()->void:
	args=OS.get_cmdline_user_args()
	g=Game.new()
	g.testing=true
	g.sandbox="reverse_headless" if DisplayServer.get_name()=="headless" else "reverse"
	root.add_child(g)
	g.title_mode=false
	g.opts.quality=0 if "lite" in args else 2
	g.opts.reduced="lite" in args
	g.apply_settings()
	g.exposures=[]
	g.store.contacts.clear()
	var locs:=[g.FIRST_FLOOR,S.BRASS_X,g.TV_FLOOR]
	for i in 3:
		g.clean_transients()
		g.phase=[P.PORTRAIT,P.STUDIO,P.TV][i]
		g.flowers=3 if i==2 else 0
		if i==2:g.notes.token_flower=true
		g.room.sync(g.phase,g.flowers,g.notes,true)
		g.entity.sync(g.phase)
		g.screen_mode("play")
		g.player.camera_owned=true
		g.player.place(locs[i]+Vector3.UP*.01,S.TARGETS[i])
		g.player.set_aim(true,true)
		g.transition=0.
		await wait(.65)
		check(g.focus_level>.934,"target "+str(i))
		g.shutter()
		await wait(.81)
		check(g.exposures.size()==i+1,"new photograph")
		if fails>0:break
		var file:String=g.exposures[i]
		if g.headless:
			var standin:=Image.create(144,96,false,Image.FORMAT_RGB8)
			standin.fill(Color("a89057"))
			g.store.add_other(file,standin)
		var other_name:String=g.store.other_name(file)
		var extra:Texture2D=g.store.photo(other_name)
		if extra==null:
			check(false,"missing "+file)
			break
		var img:=extra.get_image()
		if not g.headless:
			check(img.get_width()==1080 and img.get_height()==720,"correct dimensions")
			img.save_png("res://captures/d_image"+str(i)+".png")
			var lo:=1.
			var hi:=.0
			for j in 47:
				for k in 29:
					var col:=img.get_pixel(24+j*22,20+k*24)
					lo=minf(lo,col.v)
					hi=maxf(hi,col.v)
			check(hi-lo>.277,"tonal range")
		g.player.place(g.RED_LIGHT,g.TRAY_VIEW)
		await wait(.471)
		g.activate("trays")
		check(g.mode=="develop","tray activation")
		g.dip("test")
		g.develop_value=g.develop_band().x+.063
		g.lift("test")
		await wait(.631)
		check(g.mode=="photo" and g.other.selected!=null and not g.other.showing,"standard exposed")
		snap("front"+str(i))
		g.sheet(1)
		await wait(.681)
		check(g.mode=="photo" and g.other.showing,"reveal")
		snap("extra"+str(i))
		g.execute("second")
		check(not g.other.showing,"restore print")
		g.back()
		await wait(.613)
		check(g.mode=="play","leave photo")
		snap("tray"+str(i))
		var copy=g.Store.new()
		copy.setup(g.sandbox)
		check(copy.has_save() and copy.photo(other_name)!=null,"read back")
		g.store.cache.clear()
		g.restore_session()
		await wait(.633)
		g.open_album(0)
		g.execute("plate_"+str(i))
		g.sheet(-1)
		check(g.other.showing and g.from_album,"archived")
		g.back()
		g.back()
		if not g.headless:
			check(g.other.latest==i and g.other.wet.visible,"print visible in water")
			await wait(.26)
			g.activate("trays")
			check(g.mode=="photo" and g.other.showing,"retrieve from water")
			g.back()
		check(g.mode=="play","exit")
	if not g.headless and "angles" in args and g.exposures.size()==3:
		var pose:=[Vector3(4.144,.011,2.919),Vector3(1.077,.011,-2.118),Vector3(22.466,.011,-2.742)]
		for i in 3:
			g.player.place(pose[i],S.TARGETS[i])
			await wait(.378)
			var id:String=g.capture(true)
			await g.other.expose(i,id)
			var result:Texture2D=g.store.photo(g.store.other_name(id))
			check(result!=null,"oblique")
			if result!=null:result.get_image().save_png("res://captures/d_side"+str(i)+".png")
	g.title()
	check(not g.other.showing and g.other.latest==-1,"title reset")
	print("SECOND_PRINTS ",checks," checks / ",fails," failures")
	g.leave(1 if fails>0 else 0)
