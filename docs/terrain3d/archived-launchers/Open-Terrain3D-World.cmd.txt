@echo off
"%USERPROFILE%\tools\godot\4.7.2-stable\Godot_v4.7.2-stable_win64_console.exe" --path "%~dp0godot-prototype" res://terrain3d_world.tscn -- --building-test-no-save --terrain-area=world
if errorlevel 1 pause
