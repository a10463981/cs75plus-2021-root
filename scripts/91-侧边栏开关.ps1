<#
  91-侧边栏开关.ps1
  ------------------------------------------------------------------
  控制桌面左侧边栏是否自动隐藏

  作者 : a10463981  |  公益免费项目

  用法:
    powershell -ExecutionPolicy Bypass -File scripts\91-侧边栏开关.ps1 -Mode hide
    powershell -ExecutionPolicy Bypass -File scripts\91-侧边栏开关.ps1 -Mode show
  ------------------------------------------------------------------
#>

param(
    [ValidateSet('hide', 'show')]
    [string]$Mode = 'show'
)

$root = Split-Path $PSScriptRoot -Parent
$adb  = Join-Path $root 'tools\adb\adb.exe'; if (-not (Test-Path $adb)) { $adb = 'adb' }

if ($Mode -eq 'hide') {
    # immersive.full=* ：全屏沉浸，侧边栏自动隐藏
    & $adb shell "settings put global policy_control immersive.full=*"
    Write-Host '已设置为：侧边栏自动隐藏' -ForegroundColor Green
} else {
    & $adb shell "settings put global policy_control null"
    Write-Host '已设置为：侧边栏常显' -ForegroundColor Green
}

Write-Host '重启桌面进程生效：'
& $adb shell "su -c 'am force-stop com.android.launcherWT'"
& $adb shell "am start -n com.android.launcherWT/.Launcher" | Out-Null
