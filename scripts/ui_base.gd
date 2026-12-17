extends Control
## All layouts use a 1600 x 900 design surface and a common hit-test transform.
const Story = preload("res://scripts/story.gd")
const P = Story.Step
const SERIF=preload("res://assets/fonts/NotoSerifSC-VF.ttf")
const SANS=preload("res://assets/fonts/NotoSansSC-VF.ttf")
const HAND=preload("res://assets/fonts/LXGWWenKai-Regular.ttf")
const MONO=preload("res://assets/fonts/SourceCodePro-Regular.ttf")
const PAPER=preload("res://art/surfaces/paper.png")
const GRAIN=preload("res://art/surfaces/enamel.png")
const FACE=preload("res://art/prints/mother.png")
const FAMILY=preload("res://art/prints/family.png")
const CLOCK=preload("res://art/prints/clock.png")
const INK=Color("282620")
const DARK=Color("0d1212")
const BLACK=Color("060808")
const CREAM=Color("f1e8d0")
const PALE=Color("b4b7a8")
const PAPER_INK=Color("383025")
const WHITE=Color("fff9ec")
const GOLD=Color("d9b579")
const RED=Color("c33d2d")
const RUST=Color("922d22")
const SIGNAL=Color("f4734d")
const JADE=Color("a0d8c6")
const FRAME=Color("6f7466")
const CENTER=Vector2(800,450)
const FRAME_RECT=Rect2(0,0,1600,900)
const LEFT=HORIZONTAL_ALIGNMENT_LEFT
const MID=HORIZONTAL_ALIGNMENT_CENTER
const RIGHT=HORIZONTAL_ALIGNMENT_RIGHT

var g
var heading:FontVariation
var medium:FontVariation
var style_title:Texture2D
var buttons:Array[Dictionary]=[]
var regions:Dictionary={}
var chosen:=""
var hot:=""
var pointer:=Vector2(-100.,-100.)
var keyboard:=true
var fit:=1.
var margin:=Vector2.ZERO
var visible_area:=FRAME_RECT
var animation_time:=0.
var type_progress:=.0
var original:=Transform2D.IDENTITY
var paper_cache:Dictionary={}
var focused_control:=""
var active_ui:=""
var bar_rects:Dictionary={}
var selected_line:=0
var fade_anim:=0.

func setup(game)->void:
	g=game
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	heading=FontVariation.new()
	heading.base_font=SERIF
	heading.variation_opentype={TextServerManager.get_primary_interface().name_to_tag("wght"):675}
	medium=FontVariation.new()
	medium.base_font=SANS
	medium.variation_opentype={TextServerManager.get_primary_interface().name_to_tag("wght"):534}
	if ResourceLoader.exists("res://art/prints/title.png"):
		style_title=load("res://art/prints/title.png")
	update_size()

func update_size()->void:
	fit=minf(size.x/1600.,size.y/900.)
	if fit<.001:
		fit=1.
	margin=(size-Vector2(1600.,900.)*fit)*.5
	original=Transform2D(Vector2.RIGHT*fit,Vector2.DOWN*fit,margin)
	visible_area=Rect2(-margin/fit,size/fit)

func begin_paint()->void:
	update_size()
	draw_set_transform_matrix(original)
	buttons.clear()
	regions.clear()
	bar_rects.clear()
	animation_time=g.elapsed

func restore()->void:
	draw_set_transform_matrix(original)

func rotate_page(center:Vector2,angle:float,zoom:=1.)->void:
	var xf:=Transform2D(angle,center)
	xf=xf.scaled_local(Vector2.ONE*zoom)
	xf=xf.translated_local(-center)
	draw_set_transform_matrix(original*xf)

func palette(c:Color,opacity:float)->Color:
	return Color(c.r,c.g,c.b,clampf(opacity,0.,1.))

func fill(x:float,y:float,w:float,h:float,c:Color)->void:
	if w>0. and h>0.:
		draw_rect(Rect2(x,y,w,h),c)

func stroke(x:float,y:float,w:float,h:float,c:Color,t:=1.)->void:
	draw_rect(Rect2(x,y,w,h),c,false,t,true)

func rule(x:float,y:float,x1:float,y1:float,c:Color,t:=1.)->void:
	draw_line(Vector2(x,y),Vector2(x1,y1),c,t,true)

func line_width(msg:String,font:Font,sz:int) -> float:
	return font.get_string_size(msg,LEFT,-1,sz).x

# Only action prompts pass through this table. Captions and narrative copy keep
# their original typography, even if the player switches devices mid-sentence.
const PAD_WORDS={
	"鼠标左键":" RT ","鼠标右键":" LT ","按左键":"按 RT ","按右键":"按 LT ",
	"左键":"RT","右键":"LT","滚轮":"方向键上下","Esc":"菜单键","Shift":"按住左摇杆",
	"按 E":"按 A","E　交互":"A　交互","W A S D":"左摇杆","鼠标":"右摇杆","F　手电":"X　手电",
	"Tab　查看地图":"Y　查看地图","Tab　地图":"方向键左　地图","Tab":"Y",
	"M　地图":"方向键左　地图","M　院内地图":"方向键左　院内地图",
	"Q/R 换片":"LB/RB 换片","H 可以看":"X 可以看",
	"H　提示":"方向键右　提示","H　查看目标":"方向键右　查看目标","H　显示目标":"方向键右　显示目标",
	"移动键":"左摇杆"
}
func bindings(msg:String)->String:
	if not g.pad_active:
		return msg
	for word in PAD_WORDS:
		msg=msg.replace(word,PAD_WORDS[word])
	return msg

func txt(msg:String,x:float,y:float,sz:int,c:Color,font:Font=SANS,align=LEFT,w:float=-1.,outline:=0)->void:
	if msg.is_empty() or c.a<.002:
		return
	var p:=Vector2(x,y+font.get_ascent(sz))
	if w<0. and align!=LEFT:
		p.x-=line_width(msg,font,sz)*(.5 if align==MID else 1.)
	if outline>0:
		draw_string_outline(font,p,msg,align,w,sz,outline,palette(BLACK,c.a*.92))
	draw_string(font,p,msg,align,w,sz,c)

func centered(msg:String,x:float,center_y:float,sz:int,c:Color,font:Font=SANS,outline:=0)->void:
	txt(msg,x,center_y-font.get_height(sz)*.5,sz,c,font,MID,-1.,outline)

func letter(msg:String,x:float,y:float,sz:int,tracking:float,c:Color,font:Font=MONO,align=LEFT)->void:
	var width:=line_width(msg,font,sz)+maxi(msg.length()-1,0)*tracking
	var cursor:=x
	if align==MID:
		cursor-=width*.5
	elif align==RIGHT:
		cursor-=width
	for sym in msg:
		txt(sym,cursor,y,sz,c,font)
		cursor+=line_width(sym,font,sz)+tracking

func paragraph(msg:String,x:float,y:float,w:float,sz:int,c:Color,font:Font=SANS,spacing:=1.46,align=LEFT,outline:=0)->float:
	var top:=y
	for section in msg.split("\n"):
		if section=="":
			top+=sz*.86
			continue
		var line:=""
		var span:=0.
		for ch in section:
			var amount:=line_width(ch,font,sz)
			if span+amount>w and not line.is_empty() and not ch in "。，、！：？；〕》」……,.!?)":
				txt(line,x,top,sz,c,font,align,w+sz,outline)
				line=""
				top+=sz*spacing
				span=0.
			line+=ch
			span+=amount
		txt(line,x,top,sz,c,font,align,w+sz,outline)
		top+=sz*spacing
	return top

func cover(c:Color)->void:
	draw_rect(visible_area.grow(3.),c)

func gradient(rect:Rect2,shade:Color,other:Color,horizontal:=false)->void:
	var pts:=PackedVector2Array([rect.position,Vector2(rect.end.x,rect.position.y),rect.end,Vector2(rect.position.x,rect.end.y)])
	var colors:=PackedColorArray([shade,other if horizontal else shade,other,shade if horizontal else other])
	draw_polygon(pts,colors)

func crop(tex:Texture2D,rect:Rect2,tint:=Color.WHITE,fit_image:=false)->void:
	if tex==null or rect.size.x<=0. or rect.size.y<=0.:
		return
	var dim:=tex.get_size()
	var factor:=rect.size/dim
	var ratio:=minf(factor.x,factor.y) if fit_image else maxf(factor.x,factor.y)
	if fit_image:
		var dst:=Rect2(rect.get_center()-dim*ratio*.5,dim*ratio)
		draw_texture_rect(tex,dst,false,tint)
	else:
		var src:=Rect2(dim*.5-rect.size/ratio*.5,rect.size/ratio)
		draw_texture_rect_region(tex,rect,src,tint)

func asset(key:String)->Texture2D:
	return g.room.lib.tex(key)

func photo_texture(file:String,fallback:Texture2D=FACE)->Texture2D:
	var tex:Texture2D=g.store.photo(file)
	return tex if tex!=null else fallback

func paper(rect:Rect2,tint:=Color("faefd7"),shadow:=true)->void:
	if shadow:
		draw_rect(Rect2(rect.position+Vector2(4.,9.),rect.size).grow(5.),palette(BLACK,.34))
		draw_rect(Rect2(rect.position+Vector2(2.,5.),rect.size).grow(1.),palette(BLACK,.36))
	crop(PAPER,rect,tint)
	draw_rect(rect,palette(INK,.38),false,1.)
	var edge:=maxf(1.,rect.size.y*.009)
	gradient(Rect2(rect.position,Vector2(rect.size.x,edge)),palette(RUST,.147),palette(RUST,0.))
	gradient(Rect2(rect.position+Vector2(0.,rect.size.y-edge),Vector2(rect.size.x,edge)),palette(RUST,0.),palette(RUST,.204))

func photo_print(rect:Rect2,texture:Texture2D,border:=13.,base:=13.,tone:=Color("fff2da")) -> void:
	paper(rect,Color("fff5e7"))
	var inner:=rect.grow(-border)
	inner.size.y-=base
	crop(texture,inner,tone)
	draw_rect(inner,palette(INK,.6),false,1.)
	crop(PAPER,inner,Color(1.,.75,.56,.066))

func stamp(pos:Vector2,words:String,w:=51.,h:=88.,shade:=RUST) -> void:
	var ratio:=w/51.
	fill(pos.x,pos.y,w,h,shade)
	stroke(pos.x+3.,pos.y+3.,w-6.,h-6.,palette(CREAM,.72),1.88)
	for j in words.length():
		centered(words[j],pos.x+w*.5,pos.y+h*(j+.5)/words.length(),roundi(minf(ratio*33.,h/words.length()*.84)),Color("ffdbac"),HAND)
	for i in 46:
		var pt:=pos+Vector2(fposmod(sin(i*41.11)*113.7,1.)*w,fposmod(cos(i*13.15)*64.,1.)*h)
		draw_circle(pt,.4+fposmod(float(i)*.612,1.143),palette(INK,.46))
	for i in 11:
		var xx:=pos.x+fposmod((i*14.31+1.321),w)
		rule(xx,pos.y-.61,xx+.96,pos.y+2.66,palette(BLACK,.52),1.3)

func aperture(p:Vector2,r:float,c:Color,spin:=0.) -> void:
	draw_arc(p,r,0.,TAU,36,c,1.35,true)
	for j in 6:
		var a:=j*TAU/6.+spin
		draw_line(p+Vector2.RIGHT.rotated(a)*r,p+Vector2.RIGHT.rotated(a+1.469)*r*.428,c,1.19,true)

func corners(rect:Rect2,len:float,c:Color,thickness:=1.4) -> void:
	for i in 4:
		var x:=rect.position.x if i%2==0 else rect.end.x
		var y:=rect.position.y if i<2 else rect.end.y
		rule(x,y,x+(len if i%2==0 else -len),y,c,thickness)
		rule(x,y,x,y+(len if i<2 else -len),c,thickness)

func keycap(key:String,x:float,y:float,sz:=17,c:=CREAM)->float:
	var w:=maxf(31.,line_width(key,MONO,sz)+17.)
	var h:=sz+13.
	if g.pad_active and key in ["A","B","X","Y"]:
		var ink:Color={"A":Color("a7e3ac"),"B":Color("ff9b8d"),"X":Color("9acfee"),"Y":Color("ffdf86")}[key]
		ink.a=c.a
		var center:=Vector2(x+h*.5,y+h*.5)
		draw_circle(center,h*.51,palette(BLACK,.85*c.a))
		draw_arc(center,h*.47,0.,TAU,32,ink,1.52,true)
		centered(key,center.x,center.y-1.,sz,ink,MONO)
		return h
	fill(x,y,w,h,palette(BLACK,.711*c.a))
	stroke(x,y,w,h,palette(c,c.a*.67),1.17)
	centered(key,x+w*.5,y+h*.49,sz,c,MONO)
	return w

func keyhint(key:String,msg:String,x:float,y:float,hue:=PALE)->float:
	var w:=keycap(key,x,y,17,hue)
	txt(msg,x+w+10.,y+.7,19,hue,SANS,LEFT,-1.,2)
	return w+line_width(msg,SANS,19)+32.

func hit(id:String,rect:Rect2,available:=true,keyboard_ok:=true)->bool:
	if not available:
		return false
	regions[id]=rect
	if keyboard_ok:
		buttons.append({"id":id,"rect":rect})
		if chosen.is_empty():
			chosen=id
	return chosen==id if keyboard else hot==id

func action_at(p:Vector2)->String:
	var list:=regions.keys()
	list.reverse()
	for id in list:
		if regions[id].has_point(p):
			return id
	return ""

func point(local:Vector2)->Vector2:
	return (local-margin)/fit

func move_cursor(event_pos:Vector2,play_sound:=true)->void:
	pointer=point(event_pos)
	var who:=action_at(pointer)
	if who!=hot and who!="" and play_sound and g.sound!=null and not who.begins_with("drag_"):
		g.sound.fx("ui",-23.94,1.16)
	hot=who
	keyboard=false

func focus_change(amount:int)->void:
	if buttons.is_empty():
		return
	var idx:=-1
	for i in buttons.size():
		if buttons[i].id==(chosen if keyboard else hot):
			idx=i
			break
	if idx<0:
		idx=-1 if amount>0 else 0
	idx=posmod(idx+amount,buttons.size())
	keyboard=true
	chosen=buttons[idx].id
	g.sound.fx("ui",-21.35,1.053)

func reset_focus(first:="")->void:
	chosen=first
	hot=""
	pointer=Vector2(-900.,-900.)
	keyboard=true
	buttons.clear()
	regions.clear()
	fade_anim=.0

func action_id()->String:
	if keyboard:
		return chosen
	if hot!="":
		return hot
	return chosen

func soft_button(id:String,label:String,rect:Rect2,emph:=false,enabled:=true,sz:=23)->bool:
	var over:=hit(id,rect,enabled)
	var base:=RUST if emph else Color("242b29")
	var hue:=CREAM if enabled else Color("777971")
	if over:
		base=CREAM
		hue=DARK
	draw_rect(rect,palette(base,.948 if enabled else .551))
	draw_rect(rect,palette(GOLD if over else PALE,.868 if enabled else .219),false,1.)
	centered(label,rect.get_center().x,rect.get_center().y-1.,sz,hue,medium)
	return over

func badge_button(id:String,rect:Rect2,label:String,c:=CREAM,sz:=20)->void:
	var over:=hit(id,rect)
	if over:
		draw_rect(rect,palette(c,.147))
		corners(rect,8.,c)
	centered(label,rect.get_center().x,rect.get_center().y,sz,c if over else palette(c,.77),medium)

func back_line(caption:="返回") ->void:
	var over:=hit("back",Rect2(85,784,178,62))
	keyhint("B" if g.pad_active else "Esc",caption,106.,802.,CREAM if over else PALE)

func section_heading(small:String,title:String,tag:="") ->void:
	cover(palette(BLACK,.911))
	letter(small,106.,65.,18,3.,GOLD)
	txt(title,101.,93.,47,CREAM,heading)
	rule(106,178,1494,178,palette(CREAM,.25),1.)
	if not tag.is_empty():
		txt(tag,1493,121,21,PALE,MONO,RIGHT)

func dark_panel(r:Rect2)->void:
	draw_rect(r.grow(6.),palette(BLACK,.527))
	draw_rect(r,Color("131817"))
	crop(GRAIN,r,Color(.43,.36,.26,.077))
	draw_rect(r,palette(GOLD,.514),false,1.)
	corners(r.grow(-8.),12.,palette(PALE,.36))

func time_stamp(seconds:float)->String:
	return "%02d:%02d"%[int(seconds)/60,int(seconds)%60]
