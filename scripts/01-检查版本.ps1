<#
  01-检查版本.ps1
  ------------------------------------------------------------------
  长安 CS75 PLUS 2021/2022 款（一代）车机 root 前置检查

  作者 : a10463981
  性质 : 公益免费项目，不收取任何费用，禁止倒卖
  适配 : S311_ICA-NIMX8-CHI-1.5R-CA-T0548-202307010024（俗称 20230710 版）
        车型 CS75 PLUS 2021/2022 一代 / 梧桐 S311_ICA / NXP i.MX8 / Android 9

  本脚本【只读】，不修改车机任何文件。
  ------------------------------------------------------------------
#>

$ErrorActionPreference = 'Continue'
$expect = 'S311_ICA-NIMX8-CHI-1.5R-CA-T0548-202307010024'

# adb 优先用仓库自带的 platform-tools
$adb = Join-Path $PSScriptRoot '..\tools\adb\adb.exe'
if (-not (Test-Path -LiteralPath $adb)) { $adb = 'adb' }

Write-Host '=== 长安 CS75 PLUS 2021 车机 root 前置检查 ===' -ForegroundColor Cyan
Write-Host "作者: a10463981  |  公益免费  |  仅适配 $expect" -ForegroundColor DarkGray
Write-Host ''

# 1. 设备
$devices = & $adb devices 2>&1
Write-Host '[1/4] 设备连接'
$devices | ForEach-Object { Write-Host "      $_" }
if ($devices -notmatch '\sdevice\s*$') {
    Write-Host '  ✗ 没有检测到设备。' -ForegroundColor Red
    Write-Host '    请确认：① 双公头 USB 线已插车机数据口；② 车机拨号盘输入 *#201302#* 打开 ADB；' -ForegroundColor Yellow
    Write-Host '            ③ 车机屏幕弹出“允许 USB 调试”后点允许。' -ForegroundColor Yellow
    exit 1
}
Write-Host '  ✓ 设备在线' -ForegroundColor Green

# 2. 车型与系统
Write-Host '[2/4] 读取设备信息'
$model   = (& $adb shell getprop ro.product.model).Trim()
$android = (& $adb shell getprop ro.build.version.release).Trim()
$wtVer   = (& $adb shell getprop ro.wt.version).Trim()
Write-Host "      model          = $model"
Write-Host "      android        = $android"
Write-Host "      ro.wt.version  = $wtVer"

if ($wtVer -ne $expect) {
    Write-Host ''
    Write-Host '  ✗ 系统版本不匹配，禁止继续！' -ForegroundColor Red
    Write-Host "    当前 : $wtVer" -ForegroundColor Red
    Write-Host "    需要 : $expect" -ForegroundColor Red
    Write-Host ''
    Write-Host '  → 请先刷入配套系统包（把版本刷到 T0548-202307010024）再回来：' -ForegroundColor Yellow
    Write-Host '    https://github.com/a10463981/cs75plus-2021-firmware' -ForegroundColor Yellow
    Write-Host '  → 刷机方法见该仓库 docs/刷机说明.md（U 盘升级）。' -ForegroundColor Yellow
    exit 2
}
Write-Host '  ✓ 版本匹配' -ForegroundColor Green

# 3. 是否已经 root
Write-Host '[3/4] root 状态'
$id = & $adb shell "su -c id" 2>&1
if ($id -match 'uid=0') {
    Write-Host "  ✓ 已经是 root：$id" -ForegroundColor Green
    Write-Host '    无需重复刷 boot；如需解除签名校验，直接跑 03-替换services.jar.ps1' -ForegroundColor Yellow
} else {
    Write-Host '  · 尚未 root（正常，执行 02 即可）' -ForegroundColor Yellow
}

# 4. 电量/存储（刷机中断电最危险）
Write-Host '[4/4] 建议'
Write-Host '  · 保持发动机/电源开启，刷机过程中不要断电、不要手动重启'
Write-Host '  · 刷 boot 之后车机会弹“检测到越狱，是否立即重启”，务必点【取消】'
Write-Host ''
Write-Host '检查完成。可以执行 scripts\02-刷入Magisk与boot.ps1' -ForegroundColor Cyan
exit 0
