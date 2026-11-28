<#
  04-恢复原厂.ps1
  ------------------------------------------------------------------
  回滚：撤销 03 步骤对 /system 的修改

  作者 : a10463981  |  公益免费项目

  能恢复：
    · deCoreApp.apk（安装管控）
    · services.jar（框架）
  不能恢复：
    · boot 分区（root 本身）—— 需要在车机 Magisk App 里「完全卸载 Magisk」，
      或用系统包重刷；见 docs/风险与回滚.md
  ------------------------------------------------------------------
#>

param([switch]$Yes)

$ErrorActionPreference = 'Continue'
$root = Split-Path $PSScriptRoot -Parent
$adb  = Join-Path $root 'tools\adb\adb.exe'; if (-not (Test-Path $adb)) { $adb = 'adb' }

Write-Host '=== 回滚：恢复 /system 原厂文件 ===' -ForegroundColor Cyan
if (-not $Yes) { Read-Host '确认恢复？按回车继续，Ctrl+C 取消' | Out-Null }

$cmds = @(
  "mount -o rw,remount /",
  "if [ -f /system/app/deCoreApp/deCoreApp.apk.bak ]; then mv /system/app/deCoreApp/deCoreApp.apk.bak /system/app/deCoreApp/deCoreApp.apk; fi",
  "if [ -f /system/framework/services.jar.bak ]; then cp /system/framework/services.jar.bak /system/framework/services.jar; chmod 644 /system/framework/services.jar; fi",
  "rm -f /data/dalvik-cache/arm/system@framework@services.jar*",
  "sync",
  "ls -l /system/app/deCoreApp/ /system/framework/services.jar*"
)
foreach ($c in $cmds) {
    Write-Host "  $ $c" -ForegroundColor DarkGray
    & $adb shell "su -c '$c'" 2>&1 | ForEach-Object { Write-Host "    $_" }
}

Write-Host ''
Write-Host '已恢复 /system 文件。重启生效：adb reboot' -ForegroundColor Green
Write-Host '若要彻底去掉 root：车机打开 Magisk → 卸载 → 完全卸载（会还原 boot）。' -ForegroundColor Yellow
