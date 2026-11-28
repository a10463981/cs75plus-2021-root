@echo off
chcp 65001 >nul
REM ============================================================
REM  91-侧边栏开关.ps1 供参考；本 bat 为「一键安装推荐 APP」
REM  作者: a10463981  |  公益免费项目，不收取任何费用
REM  用途: root 完成后，把 tools\apps 目录里的 APK 批量装进车机
REM  用法: 双击运行；或 powershell -File 90-一键安装推荐APP.ps1
REM ============================================================
setlocal
cd /d "%~dp0"
set ADB=..\tools\adb\adb.exe
if not exist "%ADB%" set ADB=adb

echo === 批量安装 tools\apps 下的 APK ===
echo 作者 a10463981 | 公益免费 | 仅适配 T0548-202307010024
echo.
echo 请确认车机已连接（拨号 *#201302#* 打开 ADB）
pause

for %%i in (..\tools\apps\*.apk) do (
  echo.
  echo ---- 安装 %%~nxi ----
  "%ADB%" install -r "%%i"
)

echo.
echo 安装结束。新装的 App 要在桌面显示，需要加入桌面白名单：
echo   https://github.com/a10463981/cs75plus-wt-launcher-21
pause
