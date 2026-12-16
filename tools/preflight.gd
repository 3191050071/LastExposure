extends SceneTree
## Assemble acknowledgements from the same engine binary used for the build.
## Generate the Windows icon from the hand-drawn window icon at native sizes.
func _initialize()->void:
	var out:=FileAccess.open("res://docs/GODOT-LICENSES.txt",FileAccess.WRITE)
	if out==null:
		quit(1)
		return
	out.store_line("LAST EXPOSURE / 留影")
	out.store_line("Built with Godot Engine "+Engine.get_version_info().string)
	out.store_line("https://godotengine.org/license/")
	out.store_line("")
	out.store_line(Engine.get_license_text())
	out.store_line("")
	out.store_line("Included software and notices")
	out.store_line("=============================")
	for component in Engine.get_copyright_info():
		out.store_line("")
		out.store_line(component.name)
		for section in component.parts:
			for file in section.files:
				out.store_line("    "+file)
			for notice in section.copyright:
				out.store_line("    Copyright "+notice)
			out.store_line("    License: "+section.license)
	out.store_line("")
	out.store_line("License texts")
	out.store_line("=============")
	var licenses:=Engine.get_license_info()
	var names=licenses.keys()
	names.sort()
	for id in names:
		out.store_line("")
		out.store_line("---- "+id+" ----")
		out.store_line(licenses[id])
	out.close()
	var svg:=FileAccess.get_file_as_string("res://art/icons/aperture.svg")
	var sizes:=[16,24,32,48,64,128,256]
	var file:=FileAccess.open("res://tools/aperture.ico",FileAccess.WRITE)
	var offset:int=6+16*sizes.size()
	file.store_16(0)
	file.store_16(1)
	file.store_16(sizes.size())
	var packets:Array[PackedByteArray]=[]
	for sz in sizes:
		var img:=Image.new()
		var status:=img.load_svg_from_string(svg,sz/256.)
		if status!=OK or img.get_size()!=Vector2i(sz,sz):
			push_error("Icon rasterization failed")
			quit(1)
			return
		if sz==256:
			img.save_png("res://captures/window_icon.png")
		if sz==128:
			img.save_png("res://art/icons/boot.png")
		var data:=img.save_png_to_buffer()
		packets.append(data)
		file.store_8(sz%256)
		file.store_8(sz%256)
		file.store_8(0)
		file.store_8(0)
		file.store_16(1)
		file.store_16(32)
		file.store_32(data.size())
		file.store_32(offset)
		offset+=data.size()
	for data in packets:
		file.store_buffer(data)
	file.close()
	print("Acknowledgements ",licenses.size()," licenses, ",Engine.get_copyright_info().size()," components. ICO ",sizes)
	quit()
