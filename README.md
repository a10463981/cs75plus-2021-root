# 长安 CS75 PLUS 2021 车机 root / 刷机工具包

> **作者：a10463981** ｜ **公益免费项目，不收取任何费用，禁止倒卖**
> 仅适配固件：`S311_ICA-NIMX8-CHI-1.5R-CA-T0548-202307010024`（俗称 **20230710** 版）
> 适用于：长安 CS75 PLUS **2021 / 2022 款一代**（梧桐车机 `S311_ICA`，NXP i.MX8，Android 9）

---

## 下载（推荐用一键包）

到 **Releases** 下载：

| 文件 | 大小 | 说明 |
|---|---|---|
| ⭐ `CS75PLUS2021-root-toolkit-v1.0.zip` | ~38 MB | 解压即用：脚本 + adb + boot + Magisk + services.jar + 教程 |

解压后**先读** `安装说明-先读我.md`（就是本仓库的 `安装教程.md`）。

也可以直接 `git clone` 本仓库使用（内容一致）。

---

## ⚠️ 动手前必读

1. **执行前请人工确认车机系统版本**。在车机上打开「设置 → 关于」或执行：

   ```bash
   adb shell getprop ro.wt.version
   # 必须等于：S311_ICA-NIMX8-CHI-1.5R-CA-T0548-202307010024
   ```

   **不是这个版本 → 不要执行本仓库脚本。**
   请先刷入配套系统包（见 [cs75plus-2021-firmware](https://github.com/a10463981/cs75plus-2021-firmware)），
   刷到 `T0548-202307010024` 之后再回来。

2. 刷机有风险：**操作过程中不能断电、不能手动重启**。刷坏只能整包重刷。
3. 本仓库只做 root 与"允许安装第三方应用"，不修改动力/驾驶相关模块。
4. 工具与脚本来自车友分享，本项目只做整理、加注释与安全检查，**不保证适用于其它版本**。

---

## 目录结构

```
.
├── scripts/
│   ├── 01-检查版本.ps1            前置检查（设备 / 版本 / root 状态）
│   ├── 02-刷入Magisk与boot.ps1    第一步：装 Magisk + 刷 boot 镜像
│   ├── 03-替换services.jar.ps1    第二步：替换框架，解除签名校验
│   ├── 04-恢复原厂.ps1            回滚（还原 boot 与 services.jar 备份）
│   ├── 90-一键安装推荐APP.bat      装完 root 后批量安装 resources 里的推荐应用
│   └── 91-侧边栏开关.ps1          显示/隐藏左侧边栏
├── tools/
│   ├── adb/                       platform-tools（adb.exe + 两个 dll）
│   ├── boot_magisk27.0_*.img      改好的 boot（Magisk 27.0）
│   ├── Magisk-v27.0_ChangAn.apk   长安定制 Magisk
│   ├── services_*.jar             改过的 services.jar（解除签名校验）
│   └── su_actions.sh              root 后执行的系统修改脚本（已加注释）
└── docs/
    ├── 原理说明.md                这一步到底改了什么
    ├── 风险与回滚.md              出事怎么救
    └── tutorials/                 原始图文教程（PDF）
```

---

## 快速开始

```powershell
# 0. 车机拨号盘输入 *#201302#*  打开 USB-ADB，插好双公头 USB 线

# 1. 检查（只读，不改任何东西）
powershell -ExecutionPolicy Bypass -File scripts\01-检查版本.ps1

# 2. 刷入 Magisk 与 boot（有交互，按屏幕提示操作）
powershell -ExecutionPolicy Bypass -File scripts\02-刷入Magisk与boot.ps1

# 3. 替换 services.jar（车机会弹 root 授权，点允许）
powershell -ExecutionPolicy Bypass -File scripts\03-替换services.jar.ps1
```

三步跑完，车机重启后即可安装第三方 APK（桌面显示见另一个仓库
[cs75plus-wt-launcher-21](https://github.com/a10463981/cs75plus-wt-launcher-21)）。

---

## 它到底改了什么

| 步骤 | 动作 | 目的 |
|---|---|---|
| 1 | 安装 `Magisk-v27.0_ChangAn.apk` + 刷入 `boot_magisk27.0_*.img` | 拿到 root |
| 2 | 把 `/system/app/deCoreApp/deCoreApp.apk` 改名 `.bak` | 停用"应用安装管控" |
| 3 | 用改过的 `services.jar` 替换 `/system/framework/services.jar` | 解除签名校验，允许装第三方应用 |

细节与风险见 `docs/原理说明.md`、`docs/风险与回滚.md`。

## 回滚

```powershell
powershell -ExecutionPolicy Bypass -File scripts\04-恢复原厂.ps1
```

或按 `docs/风险与回滚.md` 手工恢复（脚本里有完整命令）。

## 免责声明

- 本项目为个人学习与车友互助用途，**永久免费**；
- 刷机导致的一切后果（含变砖、失去质保）由操作者自行承担；
- 工具中原厂文件版权归长安汽车 / 梧桐车联所有，本项目不主张任何权利。
