param([string]$View = 'campaign', [string]$GodotPath = 'C:\Users\brand\tools\godot\4.7.2-stable\Godot_v4.7.2-stable_win64.exe', [switch]$StaticWater, [switch]$Headless, [switch]$Continuous, [string]$RenderingDriver='', [int]$GpuIndex=-1, [string[]]$RuntimeArguments=@())
$ErrorActionPreference = 'Stop'
if (-not (Test-Path -LiteralPath $GodotPath)) { throw 'Godot executable not found. Pass -GodotPath with your Godot 4 executable.' }
$arguments=@('--path',$PSScriptRoot,'--',"--view=$View")
if($View -eq 'continuous'){$arguments=@('--path',$PSScriptRoot,'res://campaign_continuous_boot.tscn','--','--view=pellaro')}
elseif($Continuous){$arguments=@('--path',$PSScriptRoot,'res://campaign_continuous_boot.tscn','--',"--view=$View")}
if($Continuous -or $View -eq 'continuous'){
	$arguments+='--geographic-only'
}
# The original POC now uses Terrain3D too. Select the tested discrete adapter
# for either boot; preserve explicit driver/GPU overrides and headless mode.
if(-not $Headless){
    if(-not $RenderingDriver){$RenderingDriver='d3d12'}
    if($GpuIndex -lt 0){$GpuIndex=0}
}
if($RenderingDriver){$arguments=@('--rendering-driver',$RenderingDriver)+$arguments}
if($GpuIndex -ge 0){$arguments=@('--gpu-index',"$GpuIndex")+$arguments}
if($Headless){$arguments=@('--headless')+$arguments}
if($StaticWater){$arguments+='--static-water'}
$arguments+=$RuntimeArguments
& $GodotPath @arguments
