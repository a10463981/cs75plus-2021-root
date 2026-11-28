<#
  02-刷入Magisk与boot.ps1
  ------------------------------------------------------------------
  第一步：安装 Magisk + 刷入改好的 boot 镜像，拿到 root

  作者 : a10463981
  性质 : 公益免费项目，不收取任何费用，禁止倒卖
  适配 : S311_ICA-NIMX8-CHI-1.5R-CA-T0548-202307010024（俗称 20230710 版）

  ⚠️ 会写 boot 分区，属于高风险操作：
     · 过程中不能断电、不能手动重启
     · 刷完会弹“检测到越狱”，必须点【取消】
     · 版本不对会变砖，脚本开头会强制校验版本
  ------------------------------------------------------------------
#>

param(
    [switch]$SkipVersionCheck,     # 仅调试用：跳过版本校验（不建议）
    [switch]$Yes                  # 跳过交互确认
)

$ErrorActionPreference = 'Continue'
$expect = 'S311_ICA-NIMX8-CHI-1.5R-CA-T0548-202307010024'
$root   = Split-Path $PSScriptRoot -Parent
$adb    = Join-Path $root 'tools\adb\adb.exe';      if (-not (Test-Path $adb))    { $adb = 'adb' }
$fast   = Join-Path $root 'tools\adb\fastboot.exe'; if (-not (Test-Path $fast)) { $fast = 'fastboot' }

function Pause-Step($msg) { Write-Host "`n$msg" -ForegroundColor Yellow; if (-not $Yes) { Read-Host '按回车继续' | Out-Null } }

Write-Host '=== 步骤 1：安装 Magisk + 刷入 boot ===' -ForegroundColor Cyan

# ---- 0. 版本闸门 ----
if (-not $SkipVersionCheck) {
    $ver = (& $adb shell getprop ro.wt.version).Trim()
    if ($ver -ne $expect) {
        Write-Host "`n✗ 版本不匹配，已中止。" -ForegroundColor Red
        Write-Host "  当前: $ver" -ForegroundColor Red
        Write-Host "  需要: $expect" -ForegroundColor Red
        Write-Host "  请先刷系统包: https://github.com/a10463981/cs75plus-2021-firmware" -ForegroundColor Yellow
        exit 2
    }
    Write-Host "✓ 版本校验通过: $ver" -ForegroundColor Green
}

# ---- 1. 装 Magisk ----
$magisk = Join-Path $root 'tools\Magisk-v27.0_ChangAn.apk'
Write-Host "`n[1/4] 安装 Magisk: $magisk"
& $adb install -r $magisk

# ---- 2. 记录当前 slot（A/B 分区设备）----
Write-Host "`n[2/4] 读取 boot slot"
$slot = (& $adb shell getprop ro.boot.slot_suffix).Trim()
if (-not $slot) { $slot = '' }
Write-Host "      当前 slot = '$slot'（空 = 非 A/B 分区）"

# ---- 3. 刷 boot ----
Pause-Step '即将进入 bootloader 并刷入 boot。确认车机不会断电后继续（按回车）'
& $adb reboot bootloader
Write-Host '      等待进入 bootloader（约 10 秒）...'
Start-Sleep -Seconds 10
& $fast devices

$img = Get-ChildItem (Join-Path $root 'tools') -Filter 'boot_magisk27.0_*.img' | Select-Object -First 1
if (-not $img) { Write-Host '✗ 找不到 boot 镜像' -ForegroundColor Red; exit 3 }
Write-Host "`n[3/4] 刷入: $($img.Name)"
& $fast flash:raw "boot$slot" $img.FullName

# ---- 4. 重启 + 提示 ----
Write-Host "`n[4/4] 等待车机自动重启..."
Write-Host '⚠️  车机重启后会出现「检测到越狱，是否立即重启？」—— 请立刻点【取消】！' -ForegroundColor Red
Write-Host '    点不到/点了重启也没关系，重新拨 *#201302#* 打开 ADB 继续。' -ForegroundColor Yellow

& $adb kill-server
Start-Sleep -Seconds 60

Write-Host "`n下一步：在车机拨号盘输入 *#201302#* 重新打开 USB-ADB，然后执行" -ForegroundColor Cyan
Write-Host '        scripts\03-替换services.jar.ps1' -ForegroundColor Cyan
