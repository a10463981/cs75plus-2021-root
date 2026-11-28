#!/system/bin/sh
# ============================================================
# su_actions.sh —— root 后对系统做的修改（原样执行，勿改）
#
# 作者整理: a10463981
# 性质    : 公益免费项目，不收取任何费用，禁止倒卖
# 适配    : S311_ICA-NIMX8-CHI-1.5R-CA-T0548-202307010024
#           长安 CS75 PLUS 2021/2022 款一代（梧桐 S311_ICA / Android 9）
#
# 执行方式（由 03-替换services.jar.ps1 调用）:
#   Get-Content tools/su_actions.sh | adb shell
#   车机会弹 root 授权，必须点【允许】
#
# 做了什么:
#   1. 把 /system 重新挂成可写
#   2. 停用 deCoreApp（应用安装管控，装第三方 APK 会被它拦）
#   3. 备份并用改过的 services.jar 替换框架（解除签名校验）
#   4. stop;start 软重启 zygote，让新框架生效
#
# 回滚:
#   mv /system/app/deCoreApp/deCoreApp.apk.bak .../deCoreApp.apk
#   cp /system/framework/services.jar.bak /system/framework/services.jar
# ============================================================

su

# 1) 系统分区挂可写（这一步如果报错，说明 root 没拿到或分区只读）
mount -o rw,remount /

# 2) 停用"应用安装管控"：改个后缀就等于禁用它（保留可恢复）
mv /system/app/deCoreApp/deCoreApp.apk /system/app/deCoreApp/deCoreApp.apk.bak

# 3) 备份原厂框架，再用改过的替换
cp /system/framework/services.jar /system/framework/services.jar.bak
mv /sdcard/Download/services.jar /system/framework/services.jar

# 4) 属主与权限（必须是 root:root 644，否则开不了机）
chown root:root /system/framework/services.jar
chmod 644 /system/framework/services.jar

# 5) 软重启 zygote：让新框架生效（不是重启整机）
stop;start
