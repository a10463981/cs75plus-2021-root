<#
  03-替换services.jar.ps1
  ------------------------------------------------------------------
  第二步：停用应用安装管控 + 替换 services.jar（解除签名校验）

  作者 : a10463981
  性质 : 公益免费项目，不收取任何费用，禁止倒卖
  适配 : S311_ICA-NIMX8-CHI-1.5R-CA-T0548-202307010024（俗称 20230710 版）

  ⚠️ 这一步会写 /system：
     · 把 deCoreApp.apk 改名（可恢复）
     · 用改过的 services.jar 覆盖框架（原文件已备份为 .bak）
     · 执行后车机会弹 root 授权，必须点【允许】
  ------------------------------------------------------------------
#>

param(
    [switch]$SkipVersionCheck,
    [switch]$Yes
)

$ErrorActionPreference = 'Continue'
$expect = 'S311_ICA-NIMX8-CHI-1.5R-CA-T0548-202307010024'
$root   = Split-Path $PSScriptRoot -Parent
$adb    = Join-Path $root 'tools\adb\adb.exe'; if (-not (Test-Path $adb)) { $adb = 'adb' }
$jar    = Get-ChildItem (Join-Path $root 'tools') -Filter 'services_*.jar' | Select-Object -First 1

Write-Host '=== 步骤 2：替换 services.jar ===' -ForegroundColor Cyan

# ---- 版本闸门 ----
if (-not $SkipVersionCheck) {
    $ver = (& $adb shell getprop ro.wt.version).Trim()
    if ($ver -ne $expect) {
        Write-Host "`n✗ 版本不匹配，已中止。当前: $ver" -ForegroundColor Red
        exit 2
    }
    Write-Host "✓ 版本校验通过: $ver" -ForegroundColor Green
}
if (-not $jar) { Write-Host '✗ tools 下找不到 services_*.jar' -ForegroundColor Red; exit 3 }

# ---- 需要 root ----
$id = & $adb shell "su -c id" 2>&1
if ($id -notmatch 'uid=0') {
    Write-Host '✗ 当前没有 root，请先执行 02-刷入Magisk与boot.ps1' -ForegroundColor Red
    exit 4
}
Write-Host "✓ root 正常: $id" -ForegroundColor Green

if (-not $Yes) {
    Write-Host "`n即将执行以下修改：" -ForegroundColor Yellow
    Write-Host '  1) mv /system/app/deCoreApp/deCoreApp.apk  ->  .bak      （停用安装管控）'
    Write-Host '  2) cp /system/framework/services.jar       ->  .bak      （备份）'
    Write-Host '  3) 用新版 services.jar 覆盖 /system/framework/services.jar'
    Write-Host '  4) stop;start（软重启 zygote）'
    Read-Host '按回车继续，Ctrl+C 取消' | Out-Null
}

# ---- 1. 推 jar 到 sdcard ----
Write-Host "`n[1/3] 推送 $($jar.Name) 到 /sdcard/Download/"
& $adb shell "mkdir -p /sdcard/Download"
& $adb push $jar.FullName /sdcard/Download/services.jar

# ---- 2. 执行 su_actions.sh ----
Write-Host "`n[2/3] 执行系统修改（车机会弹 root 授权，请点允许）"
Write-Host '      按任意键后开始...' -ForegroundColor Yellow
if (-not $Yes) { Read-Host | Out-Null }
$su = Join-Path $root 'tools\su_actions.sh'
Get-Content -LiteralPath $su -Encoding Default | & $adb shell

# ---- 3. 校验 ----
Write-Host "`n[3/3] 校验结果"
& $adb shell "su -c 'ls -l /system/app/deCoreApp/ /system/framework/services.jar*'"
Write-Host ''
Write-Host '看到 deCoreApp.apk.bak 和 services.jar 的修改时间变成刚才 → 成功' -ForegroundColor Green
Write-Host '然后让车机软重启一次（脚本最后已经 stop;start），或长按音量减 15 秒重启。' -ForegroundColor Cyan
Write-Host ''
Write-Host '接下来可以安装第三方 APK 了；要让新应用出现在桌面，见：' -ForegroundColor Cyan
Write-Host '  https://github.com/a10463981/cs75plus-wt-launcher-21' -ForegroundColor Cyan
