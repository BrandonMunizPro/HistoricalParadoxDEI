@echo off
"%USERPROFILE%\tools\godot\4.7.2-stable\Godot_v4.7.2-stable_win64_console.exe" --rendering-driver d3d12 --gpu-index 0 --path "%~dp0godot-prototype" res://campaign_continuous_boot.tscn -- --view=pellaro --geographic-only %*
if errorlevel 1 pause
