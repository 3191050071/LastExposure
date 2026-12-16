extends RefCounted
## Resource library shared by the building, the camera and the actors.

const SURFACE = preload("res://shaders/material.gdshader")
const PRINT = preload("res://shaders/print.gdshader")

var cache: Dictionary = {}
var sizes: Dictionary = {}
var textures: Dictionary = {}

func _init() -> void:
	var shade:=ShaderMaterial.new()
	shade.shader=preload("res://shaders/contact.gdshader")
	cache["shade"]=shade
	var optics:=ShaderMaterial.new()
	optics.shader=preload("res://shaders/optics.gdshader")
	cache["optics"]=optics
	var plate:=ShaderMaterial.new()
	plate.shader=preload("res://shaders/plate.gdshader")
	plate.set_shader_parameter("sitting",tex("family"))
	cache["exposed_plate"]=plate
	surface("lime", 2.43, 0., .87, .96)
	surface("enamel", 1.72, .04, .86, .89)
	surface("tile", 1.7, 0., .98, .7)
	surface("floor", 2.34, 0., .86)
	surface("walnut", 1.44, 0., .75)
	surface("planks", 1.34, .02, .75)
	surface("brass", .64, .72, .56)
	surface("iron", 1.23, .68, .76)
	surface("leather", .38, .02, .89)
	surface("silk", .85, .04, .67)
	surface("linen", 1.3, .0, .76)
	surface("paper", .56, .0, .5)
	surface("rug", 1., .0, .94)
	plain("chrome", Color("989797"), .8, .235)
	plain("bakelite", Color("191919"), .07, .26)
	plain("rubber", Color("1a191a"), .0, .89)
	plain("paint", Color.WHITE, .085, .46)
	plain("porcelain", Color("e3dfcb"), .05, .26)
	plain("inside", Color("080605"), .0, .99)
	plain("glass", Color("192832"), .52, .105)
	plain("clay", Color("934028"), .04, .78)
	plain("wine", Color("5b2914"), .21, .22)
	plain("jade", Color("094839"), .19, .28)
	plain("bulb", Color("ffdeb2"), 0., .28, 4.6)
	plain("lamp", Color("ffe3b6"), 0., .28, 1.5)
	plain("red", Color("ff3014"), 0., .28, 3.75)
	plain("dot", Color("ff5116"), 0., .28, 1.75)
	plain("ice", Color("c3f4ff"), 0., .28, 2.0)
	plain("jasmine", Color("fcf6e4"), 0., .68, .38)
	plain("black", Color("070508"), .0, .58)
	plain("cord", Color("181513"), 0., .82)
	plain("wax", Color("c6b89f"), 0., .51)
	plain("mist", Color("abaeaf"), .02, .6)
	# A surface can use its own state while sharing the original photograph.
	for pair in [["portrait_main","mother"],["portrait_echo","mother"],["portrait_title","mother"],["ghost_face","mother"],["crowd","portraits"],["distant","portraits"],["strip","portraits"]]:
		var mat := printed(pair[1])
		cache[pair[0]]=mat
		if pair[1]=="portraits":
			mat.set_shader_parameter("contact_sheet",true)
	cache.strip.set_shader_parameter("negative",1.0)
	cache.strip.set_shader_parameter("self_lit",.073)
	cache.portrait_echo.set_shader_parameter("negative",1.)
	cache.portrait_echo.set_shader_parameter("ruin",1.)
	cache.portrait_echo.set_shader_parameter("self_lit",.135)
	cache.portrait_echo.set_shader_parameter("density",.331)
	cache.portrait_echo.set_shader_parameter("roughness",.814)
	cache.ghost_face.set_shader_parameter("ruin",.95)
	cache.ghost_face.set_shader_parameter("fear",1.)
	cache.ghost_face.set_shader_parameter("fade",1.)
	cache.ghost_face.set_shader_parameter("self_lit",.26)
	cache.ghost_face.set_shader_parameter("echo",.09)

func tex(key: String) -> Texture2D:
	if not textures.has(key):
		var path := "res://art/prints/%s.png" % key
		if not ResourceLoader.exists(path):
			path = "res://art/prints/mother.png"
		textures[key]=load(path)
	return textures[key]

func printed(key: String) -> ShaderMaterial:
	var m:= ShaderMaterial.new()
	m.shader=PRINT
	m.set_shader_parameter("picture",tex(key))
	if key in ["neon","neon2"]:
		m.set_shader_parameter("self_lit",2.6)
	elif key in ["lab","portrait","records","silence","index0","index1","index2","clock","shop"]:
		m.set_shader_parameter("self_lit",.061)
	elif key=="lake":
		m.set_shader_parameter("self_lit",.042)
	m.resource_name = "Print / "+key
	return m

func surface(key: String, meters: float, metal: float, relief: float, grime: float=0.0) -> void:
	var m:=ShaderMaterial.new()
	m.shader=SURFACE
	m.set_shader_parameter("pigment",load("res://art/surfaces/%s.png"%key))
	m.set_shader_parameter("surface_data",load("res://art/surfaces/%s_n.png"%key))
	m.set_shader_parameter("metallic",metal)
	m.set_shader_parameter("relief",relief)
	m.set_shader_parameter("floor_stains",grime)
	m.resource_name=key
	cache[key]=m
	sizes[key]=meters

func plain(key:String, color:Color, metal:float, roughness:float, emission:float=0.) -> StandardMaterial3D:
	var m:=StandardMaterial3D.new()
	m.albedo_color=color
	m.metallic=metal
	m.roughness=roughness
	m.vertex_color_use_as_albedo=true
	m.vertex_color_is_srgb=false
	m.resource_name=key
	if emission > 0.:
		m.emission_enabled=true
		m.emission=color
		m.emission_energy_multiplier=emission
	cache[key]=m
	return m

func get_mat(key:String) -> Material:
	if not cache.has(key):
		if key.begins_with("@"):
			cache[key]=printed(key.substr(1))
		else:
			push_error("Missing material "+key)
			return cache.paint
	return cache[key]
