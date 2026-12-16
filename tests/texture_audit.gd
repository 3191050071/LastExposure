extends SceneTree
## Check the actual imported levels used for filtering, not only the .import files.
## Use a rendering device, as the dummy driver's textures can be placeholders.
func _initialize()->void:
	check.call_deferred()

func check()->void:
	var n:=0
	var failures:=0
	for folder in ["res://art/prints","res://art/surfaces"]:
		for name in DirAccess.get_files_at(folder):
			if not name.ends_with(".png"):continue
			var file:String=folder.path_join(name)
			var tex:=load(file) as Texture2D
			if tex==null:
				failures+=1
				print("IMPORT_MISSING ",file)
				continue
			n+=1
			var image:=tex.get_image()
			if image==null or image.is_empty() or image.get_size()!=Vector2i(tex.get_size()) or not image.has_mipmaps():
				failures+=1
				print("IMPORT_INCOMPLETE ",file," ",tex.get_size())
	if n<87:failures+=1
	print("IMPORTED_TEXTURES ",n," files / ",failures," failures")
	quit(1 if failures>0 else 0)
