extends SceneTree
var failures=[]
var checks=0
func check(ok,message):
	checks+=1
	if not ok:failures.append(message);push_error(message)
func _initialize():call_deferred("run")
func key(code):
	var event=InputEventKey.new();event.pressed=true;event.keycode=code;root.push_input(event)
	for frame in 6:await process_frame
func run():
	var out="res://evidence/terrain3d/sicily-native/details-v1/standalone-fullscreen.json"
	if FileAccess.file_exists(out):push_error("Retain completed standalone evidence");quit(1);return
	var view=load("res://sicily_native.tscn").instantiate();root.add_child(view)
	for frame in 8:await process_frame
	check(view.native_ready and view.detail_world.prepared,"Standalone Sicily starts with bound native detail")
	check(view.is_fullscreen() and DisplayServer.window_get_mode(root.get_window_id())==DisplayServer.WINDOW_MODE_FULLSCREEN,"Fullscreen launcher flag opens actual OS fullscreen")
	check(not auto_accept_quit,"Standalone close waits for producer shutdown")
	RenderingServer.force_draw();check(root.get_texture().get_image().save_png(out.replace(".json",".png"))==OK,"Actual fullscreen Sicily capture")
	await key(KEY_F11);check(root.mode==Window.MODE_MAXIMIZED,"F11 restores a maximized desktop window")
	await key(KEY_F11);check(view.is_fullscreen(),"F11 re-enters fullscreen")
	await key(KEY_ESCAPE);check(is_instance_valid(view) and root.mode==Window.MODE_MAXIMIZED,"Escape leaves fullscreen and keeps Sicily open")
	FileAccess.open(out,FileAccess.WRITE).store_string(JSON.stringify({"passed":failures.is_empty(),"checks":checks,"failures":failures,"scope":"Actual standalone --fullscreen root window, F11/Escape, source detail initialization and main-window close-request cleanup"},"  "))
	print("SICILY_STANDALONE_VALIDATION checks=",checks," failures=",failures)
	if failures.is_empty():root.close_requested.emit()
	else:await view.prepare_close();view.free();quit(1)
