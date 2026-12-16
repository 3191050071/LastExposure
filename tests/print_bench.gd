extends SceneTree
## Compare shutter-time processing for the cropped 3:2 sensor in an RGB viewport.
## The chart is a procedurally generated material. JPEGs stay in RAM.
func _initialize()->void:
	var source:=Image.new()
	var loaded:=source.load_png_from_buffer(FileAccess.get_file_as_bytes("res://art/surfaces/iron.png"))
	assert(loaded==OK)
	source.convert(Image.FORMAT_RGBA8)
	for w in [1360,1814,2721]:
		var chart:=source.duplicate() as Image
		chart.resize(w,roundi(w/1.5),Image.INTERPOLATE_BILINEAR)
		for method in [Image.INTERPOLATE_LANCZOS,Image.INTERPOLATE_CUBIC,Image.INTERPOLATE_BILINEAR,Image.INTERPOLATE_TRILINEAR,-1]:
			if method<0 and w>1440:continue
			var prep:Array[float]=[]
			var writes:Array[float]=[]
			var size:=0
			for j in 5:
				var pic:=chart.duplicate() as Image
				var start:=Time.get_ticks_usec()
				if method>=0:pic.resize(1280,853,method)
				pic.convert(Image.FORMAT_RGB8)
				var mid:=Time.get_ticks_usec()
				size=pic.save_jpg_to_buffer(.937).size()
				var end:=Time.get_ticks_usec()
				assert(size>0)
				prep.append((mid-start)*.001)
				writes.append((end-mid)*.001)
			prep.sort()
			writes.sort()
			var label:String={-1:"original",3:"trilinear",2:"cubic",1:"bilinear",4:"lanczos"}[method]
			print("%4d %-10s | resample+RGB %6.2f ms | JPEG %6.2f ms | %6d bytes"%[w,label,prep[2],writes[2],size])
	print("PRINT_BENCH_OK")
	quit()
