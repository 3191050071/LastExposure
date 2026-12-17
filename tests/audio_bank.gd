extends "res://tests/reel_run.gd"

func finish_bank()->void:
	var audio=g.sound
	var maximum:=0
	var deadline:=Time.get_ticks_msec()+10000
	while Time.get_ticks_msec()<deadline and (not audio.loading.is_empty() or not audio.waiting.is_empty()):
		await process_frame
		maximum=maxi(maximum,audio.loading.size())
	verify(maximum<=audio.MAX_ACTIVE,"Limit concurrent requests")
	verify(audio.waiting.is_empty() and audio.loading.is_empty(),"Drain sound bank")

func go()->void:
	await setup_game()
	var audio=g.sound
	audio.plan_for("rain")
	var count:int=audio.waiting.size()
	audio.pump()
	verify(audio.waiting.size()==count-1 and audio.loading.size()==1,"One new request per frame")
	var key_:String=audio.loading.keys()[0]
	var first=audio.get_clip(key_)
	verify(first is AudioStream and not audio.loading.has(key_),"Use a pending stream on immediate access")
	verify(first==audio.get_clip(key_),"Reuse the same decoded stream")
	audio.plan_for("bell37")
	audio.pump()
	audio.plan_for("rain")
	await finish_bank()
	verify(audio.streams.has("r37_call6") and audio.streams.has("r37_release1") and not audio.streams.has("r37_dawnfade"),"Only early chapters requested")
	for stage in ["clip","ward","index37","passage37","film37"]:
		audio.plan_for(stage)
		await finish_bank()
	for id in r.Dialog.LINES:verify(audio.streams.get("r37_"+id) is AudioStream,"Voice "+id)
	verify(audio.streams.has("clockbell") and audio.streams.has("r37_reel121"),"Vault bell and alternate tape speeds")
	verify(audio.completed>132,"Resources completed on the background path")
	audio.schedule("v_call1")
	audio.schedule("v_call2")
	audio.pump()
	audio.finish_requests()
	verify(audio.loading.is_empty() and audio.waiting.is_empty(),"Close with a request in flight")
	print("AUDIO_BANK ",checks," checks, ",errors," failures")
	g.leave(1 if errors else 0)
