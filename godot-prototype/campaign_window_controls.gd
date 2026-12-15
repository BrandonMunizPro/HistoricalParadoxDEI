extends Node
## One fullscreen owner for the campaign; private regional input stays disabled.
var windowed_mode=Window.MODE_WINDOWED
func toggle_fullscreen():
	var window=get_tree().root
	if window.mode in [Window.MODE_FULLSCREEN,Window.MODE_EXCLUSIVE_FULLSCREEN]:window.mode=windowed_mode
	else:
		windowed_mode=window.mode
		window.mode=Window.MODE_FULLSCREEN
func _input(event):
	if not event is InputEventKey or not event.pressed or event.echo:return
	if event.keycode==KEY_F11:
		toggle_fullscreen();get_viewport().set_input_as_handled()
	elif event.keycode==KEY_ESCAPE and get_tree().root.mode in [Window.MODE_FULLSCREEN,Window.MODE_EXCLUSIVE_FULLSCREEN]:
		toggle_fullscreen();get_viewport().set_input_as_handled()
