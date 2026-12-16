extends WorldEnvironment

var env: Environment
var quality := 2
var base_ambient := .47
var blackout := 0.
var negative := 0.

func setup() -> void:
	var forward:=RenderingServer.get_current_rendering_method()=="forward_plus"
	env=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("0b1113")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("94b2b9")
	env.ambient_light_energy=base_ambient
	env.reflected_light_source=Environment.REFLECTION_SOURCE_DISABLED
	env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure=1.16
	env.tonemap_white=5.4
	env.ssao_enabled=forward
	env.ssao_radius=1.14
	env.ssao_intensity=3.1
	env.ssao_power=1.82
	env.ssao_detail=1.35
	env.ssao_light_affect=.44
	env.ssao_sharpness=.93
	env.ssil_enabled=false
	env.glow_enabled=true
	env.glow_intensity=.63
	env.glow_strength=.94
	env.glow_blend_mode=Environment.GLOW_BLEND_MODE_ADDITIVE
	env.glow_hdr_threshold=1.08
	env.glow_hdr_scale=1.5
	env.volumetric_fog_enabled=forward
	env.volumetric_fog_density=.023
	env.volumetric_fog_albedo=Color("afb4a9")
	env.volumetric_fog_anisotropy=.55
	env.volumetric_fog_length=21.
	env.volumetric_fog_detail_spread=1.67
	env.volumetric_fog_ambient_inject=.03
	env.volumetric_fog_temporal_reprojection_amount=.9
	env.volumetric_fog_gi_inject=0.
	env.fog_enabled=true
	env.fog_density=.0049
	env.fog_light_color=Color("7a9b9e")
	env.fog_light_energy=.14
	env.adjustment_enabled=true
	env.adjustment_contrast=1.07
	env.adjustment_saturation=.89
	environment=env

func options(level:int,scale_3d:float=1.) -> void:
	quality=level
	var vp:=get_viewport()
	var forward:=RenderingServer.get_current_rendering_method()=="forward_plus"
	vp.scaling_3d_scale=scale_3d
	if RenderingServer.get_current_rendering_method()!="gl_compatibility":
		vp.screen_space_aa=Viewport.SCREEN_SPACE_AA_FXAA if level>0 else Viewport.SCREEN_SPACE_AA_DISABLED
	env.ssao_enabled=level>0 and forward
	env.ssil_enabled=level>2 and forward
	env.volumetric_fog_enabled=level>=2 and forward
	env.fog_density=.005 if env.volumetric_fog_enabled else .013
	env.glow_enabled=level>0
	env.ssr_enabled=level>2 and forward

func adapt(t:float) -> void:
	env.ambient_light_energy=lerpf(base_ambient,base_ambient*.15,blackout)+negative*.21
	env.fog_light_energy=.123+negative*.227-blackout*.076
	env.volumetric_fog_density=.021+negative*.013+blackout*.009+.0012*sin(t*.82)
