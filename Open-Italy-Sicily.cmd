@echo off
set "ITALY_SICILY_VIEW=campaign"
if /I "%~1"=="sicily" set "ITALY_SICILY_VIEW=sicily"
"%USERPROFILE%\tools\godot\4.7.2-stable\Godot_v4.7.2-stable_win64_console.exe" --path "%~dp0godot-prototype" -- --view=%ITALY_SICILY_VIEW%
if errorlevel 1 pause
