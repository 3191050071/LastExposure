extends "res://scripts/ui_base.gd"
## A single sheet of watermarked stock, its matching numbered stub and
## the photograph Ning chose. Printed without any game interface elements.
const STOCK=Color("f4e8c9")
const PRINT_INK=Color("203738")
const WASHED=Color("435657")
const OXBLOOD=Color("973426")
const FILM=Color("201e1a")
var portrait:Texture2D
var memory:Texture2D
var title:=""
var label:=""
var words:=""
var number:=""
var location:=""

func prepare(game,proof)->void:
	setup(game)
	portrait=proof.photos[0]
	memory=proof.photos[1]
	title=proof.caption
	label=proof.label
	words=proof.note
	location="永安存底" if proof.own.is_empty() else "周宁 摄"
	number="37 / %02d"%[proof.selected+1]
	original=Transform2D.IDENTITY
	queue_redraw()

func corner(p:Vector2,sx:float,sy:float)->void:
	var xy:=p-Vector2(sx,sy)*6.
	var edge:=PackedVector2Array([xy+Vector2(.0,83.*sy),xy,xy+Vector2(83.*sx,.0)])
	draw_colored_polygon(edge,Color("34332b"))
	draw_line(edge[0],edge[2],Color("101e1c"),5.)
	draw_line(edge[0]-Vector2(.0,6.*sy),edge[2]-Vector2(6.*sx,.0),Color("ae925e"),2.)

func _draw()->void:
	if not portrait or not memory:return
	draw_set_transform_matrix(Transform2D.IDENTITY)
	paper(Rect2(.0,.0,2400.,1600.),STOCK,false)
	# Indigo keylines, perforation and matching numbers on both halves.
	stroke(47.,46.,2306.,1508.,palette(PRINT_INK,.76),3.)
	stroke(57.,56.,2286.,1488.,palette(PRINT_INK,.5),1.8)
	for j in 67:
		var y:=69.+j*22.1
		rule(1552.,y,1552.,y+12.,palette(PRINT_INK,.56),2.25)
		draw_circle(Vector2(1552.,y+17.),2.7,palette(INK,.32))
	for y in [51.,1549.]:draw_circle(Vector2(1552.,y),15.,Color("453d33"))
	aperture(Vector2(180.,183.),63.,PRINT_INK,.134)
	letter("永安照相馆",285.,97.,91,15.,PRINT_INK,heading)
	letter("YONG AN     /     PHOTO STUDIO",294.,227.,22,4.3,WASHED,MONO)
	txt("北桥巷十七号",1441.,119.,36,PRINT_INK,SERIF,RIGHT)
	letter("2006.09.17",1441.,196.,31,4.,OXBLOOD,MONO,RIGHT)
	rule(115.,306.,1478.,306.,PRINT_INK,3.)
	rule(115.,314.,1478.,314.,PRINT_INK,1.4)
	var exposed:=Rect2(140.,398.,1315.,843.)
	draw_rect(exposed.grow(28.),palette(PRINT_INK,.22))
	draw_rect(exposed.grow(24.),Color("fff1d3"))
	draw_rect(exposed,FILM)
	crop(portrait,exposed,Color("fff5ee"),true)
	crop(PAPER,exposed,Color(.83,.78,.61,.025))
	for sx:float in [-1.,1.]:
		for sy:float in [-1.,1.]:
			corner(exposed.get_center()+exposed.grow(24.).size*Vector2(-sx,-sy)*.5,sx,sy)
	rule(118.,1326.,1481.,1326.,palette(PRINT_INK,.46),2.)
	letter(label,120.,1365.,59,8.4,PRINT_INK,heading)
	txt(location,1453.,1365.,42,WASHED,HAND,RIGHT)
	letter("NO.   "+number,1458.,1441.,26,4.,OXBLOOD,MONO,RIGHT)
	letter("留影     /     第三十七张底片",127.,1460.,24,4.,WASHED,SERIF)
	letter("取件联",1639.,111.,64,11.,PRINT_INK,heading)
	letter("NO.  "+number,2287.,146.,24,3.,OXBLOOD,MONO,RIGHT)
	rule(1642.,234.,2282.,234.,PRINT_INK,2.8)
	# The archive print sits over a pair of ruled carbon-copy lines.
	for j in 9:rule(1638.,350.+128.*j,2282.,350.+128.*j,palette(PRINT_INK,.296),1.94)
	var old:=Rect2(1649.,329.,621.,513.)
	rotate_page(old.get_center(),.044)
	photo_print(old,memory,17.,81.,Color("ffefd9"))
	letter(title,1691.,770.,41,5.6,PRINT_INK,HAND)
	restore()
	rotate_page(Vector2(1799.,332.),-.126)
	fill(1682.,303.,231.,62.,palette(Color("d3b179"),.439))
	crop(PAPER,Rect2(1682.,303.,231.,62.),Color(.92,.81,.51,.349))
	restore()
	paragraph(words,1653.,918.,610.,48,PRINT_INK,HAND,2.665)
	letter("周宁",2139.,1177.,51,8.,PRINT_INK,HAND)
	rotate_page(Vector2(1717.,1419.),-.084)
	stamp(Vector2(1663.,1335.),"已取",109.,166.,OXBLOOD)
	restore()
	txt("照片收好，底片留店。",2275.,1399.,39,OXBLOOD,SERIF,RIGHT)
