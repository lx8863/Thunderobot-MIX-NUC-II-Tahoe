# 雷神 MIX NUC II 安装 macOS Tahoe

**Ryzen 7 8745HS · Radeon 780M · OpenCore 1.0.8 · 实测系统 26.7.3（25G342）**

[下载 EFI](https://github.com/lx8863/Thunderobot-MIX-NUC-II-Tahoe/releases/download/v0.1.0/Thunderobot-8745HS-EFI.zip) · [下载 780M 系统驱动](https://github.com/lx8863/Thunderobot-MIX-NUC-II-Tahoe/releases/download/v0.1.0/Thor-780M-25G342.zip) · [校验值和版本说明](docs/release.md)

第一次安装按 1～9 节操作。已经装好系统、只缺图形加速的读者先看第 7 节。只有 U 盘启动时 Wi-Fi 能用，直接看第 8～9 节。

> **先读这三点**
>
> - v0.1.0 是实验版。发布配置清空了设备身份，默认隐藏菜单、只扫描 APFS。先完成第 3、4 节，否则可能直接跳过安装器。
> - 图形驱动只针对 **25G342**。在线恢复可能安装其他构建。版本不同就停在驱动安装前，不要强行确认。完整安装器也可能需要联网。
> - 这套 EFI 降低了 SIP 和 AMFI 保护。显卡脚本会修改系统组件、辅助内核集合及 NVRAM，可能导致黑屏或无法启动。先备份数据和原 EFI，准备独立救援盘。请勿在唯一的工作系统上直接试装。

## 1. 准备文件和硬件

| 需要什么 | 用途 |
|---|---|
| 可清空的 32 GB 或更大 U 盘 | 制作安装介质。Windows 路线可用 16～32 GB 的 FAT32 分区 |
| 有线网络、USB 键鼠、HDMI 显示器 | 首次安装优先直连路由器和主机，减少对无线驱动、扩展坞的依赖 |
| [OpenCorePkg 1.0.8](https://github.com/acidanthera/OpenCorePkg/releases/tag/1.0.8) | 下载 RELEASE 压缩包，使用 Utilities 下的 macrecovery、ocvalidate |
| [Python 3](https://www.python.org/downloads/)、[GenSMBIOS](https://github.com/corpnewt/GenSMBIOS)、[ProperTree](https://github.com/corpnewt/ProperTree) | 下载恢复镜像、生成身份、编辑 plist |
| 本页顶部两个 ZIP | 第一个解压到工作目录。第二个保留原文件名和压缩状态 |

可在 Windows PowerShell 运行 `Get-FileHash .\*.zip`，或在 macOS 终端运行 `shasum -a 256 *.zip`，与[发布说明](docs/release.md)逐个比对。GitHub 自动生成的 Source code 压缩包只含文档和诊断工具。

**保留 Windows 双系统**建议先在 Windows 备份重要文件，保存 BitLocker 恢复密钥。打开磁盘管理，确认目标物理盘为 GPT。想分出 200 GiB，可在空间充足的 NTFS 卷上选择“压缩卷”，输入 `204800` MB。只在新出现的未分配空间新建简单卷，快速格式化为 exFAT，卷标设为 `TAHOE`，留空不用。拍下分区顺序与大小。macOS 约显示 214.7 GB，Windows 系统卷可能大小相近，必须同时核对卷标。使用独立空盘可跳过压缩卷。

## 2. 制作 U 盘，两条路线选一条

### A. 在 Windows 制作在线恢复盘

1. 拔掉其他移动硬盘。在磁盘管理按容量识别 U 盘。已有可用的 FAT32 卷可直接使用。空白 U 盘新建 16～32 GB 简单卷，格式选 FAT32，卷标 `THORUSB`。格式化会清空所选卷。已有多分区的 U 盘请先备份，保留其他数据分区。
2. 解压 OpenCorePkg，进入 `Utilities\macrecovery`。在资源管理器地址栏输入 `powershell` 并回车，在该目录运行下面这条命令。

```powershell
py -3 macrecovery.py -b Mac-CFF7D910A743CAAF -m 00000000000000000 -os latest download
```

3. 若系统没有 `py`，确认 Python 3 已安装后用 `python` 替换 `py -3`。等待下载及校验完成。将生成的 `com.apple.recovery.boot` 整个目录复制到 U 盘根目录。核对里面有成对的 `BaseSystem.dmg` 和 `BaseSystem.chunklist`，某些版本名称为 `RecoveryImage`。不要解压 DMG。
4. 将第一个 ZIP 解出的 `EFI` 和 `Setup` 目录、未解压的第二个 ZIP 放到同一层。下面以盘符 E 为例，实际以自己的 U 盘为准。

```text
E:/
├── EFI/
│   ├── BOOT/BOOTx64.efi
│   └── OC/
│       ├── config.plist
│       ├── OpenCore.efi
│       ├── ACPI/
│       ├── Drivers/
│       └── Kexts/
├── com.apple.recovery.boot/
│   ├── BaseSystem.dmg
│   └── BaseSystem.chunklist
├── Setup/GPU-only.command
└── Thor-780M-25G342.zip
```

命令取自 [OpenCore 的恢复镜像列表](https://github.com/acidanthera/OpenCorePkg/blob/1.0.8/Utilities/macrecovery/recovery_urls.txt)。这里的零串只用于下载，与下面填写的 MLB 无关。`latest` 由苹果服务器决定，无法锁定 25G342。若恢复界面显示其他系统，先退出。该盘只有恢复环境，安装时还要下载系统。可对照 [Dortania Windows 制盘指南](https://dortania.github.io/OpenCore-Install-Guide/installer-guide/windows-install.html)。

### B. 在能运行 Tahoe 安装器的 Mac 上制作完整安装盘

1. 按 [Apple 安装器下载说明](https://support.apple.com/zh-cn/102662)取得完整安装器。也可先运行 `softwareupdate --list-full-installers`，检查列表是否有目标版本和构建号。仅在可用时运行 `softwareupdate --fetch-full-installer --full-installer-version 26.7.3`。确认应用程序目录中出现 `Install macOS Tahoe.app`。
2. 磁盘工具中选择“显示所有设备”。**只选择准备清空的外置 U 盘**，抹掉为 GUID 分区图、Mac OS 扩展（日志式），名称 `MyVolume`。按 [Apple 制盘说明](https://support.apple.com/zh-cn/101578)运行下方命令。核对卷名后按提示确认。

```bash
sudo /Applications/Install\ macOS\ Tahoe.app/Contents/Resources/createinstallmedia --volume /Volumes/MyVolume
```

3. 完成后运行 `diskutil list external physical`，按容量找到这个 U 盘的 EFI 分区。假设它是 `disk4s1`，可执行 `sudo diskutil mount disk4s1`。这里的编号只作示例。用 `diskutil info disk4s1` 查看实际挂载点。
4. 把解压得到的 `EFI` 文件夹放在该 EFI 分区根目录，核对路径为 `EFI/OC/config.plist`。不要把它放进安装器应用，也不要多套一层 EFI。将整个解压工作目录和显卡 ZIP 放在另一个可读写卷，保持 `EFI`、`Setup` 和 ZIP 同级。后续只编辑实际引导分区的配置，并将完成的版本同步到工作目录。完整安装盘无需再放恢复 DMG。

## 3. 生成三码并填写 ROM

1. 解压 GenSMBIOS。Windows 打开 `GenSMBIOS.bat`，macOS 打开 `GenSMBIOS.command`。先选 **Install/Update MacSerial**，再选 **Generate SMBIOS**，输入 `MacPro7,1 1`，生成一组。每台电脑单独生成并私下保存，后续更新 EFI 时继续使用本机这组。
2. 打开 ProperTree 的 `ProperTree.bat` 或 `ProperTree.command`，打开刚才 **U 盘引导分区** 的 `EFI/OC/config.plist`。展开 `PlatformInfo → Generic`。

| 配置项 | 类型 | 填写内容 |
|---|---|---|
| SystemProductName | String | 保持 MacPro7,1 |
| SystemSerialNumber | String | Serial 或 Serial Number |
| MLB | String | Board Serial 或 Board Serial Number |
| SystemUUID | String | SmUUID，保留连字符 |
| ROM | Data | 若工具输出 Apple ROM，可使用该值。也可用本机有线网卡的固定 MAC，去掉冒号和短横线，填 12 位十六进制，共 6 字节 |

Windows 可用 `getmac /v` 查有线网卡。不要用随机 Wi-Fi 地址、其他人的三码或全零 ROM。确认 ROM 保持 Data 类型。不要公开填写后的文件或截图。保存后重新打开核实。无需重新执行 OC Snapshot，以免改变已配置的插件顺序和禁用项。

## 4. 把发布配置切换为安装模式

仍在 ProperTree 内修改以下项目，保留原数据类型。

| 路径 | 安装时 | 日常使用 |
|---|---|---|
| Misc → Boot → ShowPicker | True | False |
| Misc → Boot → HideAuxiliary | False | True |
| Misc → Boot → Timeout | 0，等待手动选择 | 3 |
| Misc → Security → ScanPolicy | 0，允许扫描外置盘 | 257，仅扫描 APFS |
| Misc → Security → AllowSetDefault | True | True |

保存后用 OpenCore 1.0.8 的 ocvalidate 检查。Windows 进入 `Utilities\ocvalidate`，按实际盘符执行：

```powershell
.\ocvalidate.exe E:\EFI\OC\config.plist
```

macOS 在相应目录运行 `./ocvalidate "/Volumes/EFI/EFI/OC/config.plist"`，替换实际挂载点。看到 `No issues found` 再继续。校验只检查配置，不能保证驱动兼容。保留这个带菜单的 U 盘作救援盘。

## 5. BIOS 与第一次启动

- 接好电源、网线、有线键鼠和显示器。开机按屏幕提示进入 BIOS，雷神这类主机可先试 Delete。拍照保存原设置，确认 Windows 恢复密钥可用。
- 使用 UEFI 引导，关闭固件 Secure Boot。若有 Fast Boot，可在安装期间关闭。不要清除安全启动密钥或 TPM。无需刷其他型号 BIOS。
- 若菜单可见，查看 Advanced → AMD CBS → NBIO Common Options → GFX Configuration。UMA Mode 可选 UMA_SPECIFIED，UMA Frame Buffer Size 可先按第二台 16 GB 内存的测试值设为 4 GB。不同固件菜单可能不同，找不到时先保留默认值。
- 本机 AMI 页面显示 F4 为保存退出，以当前屏幕为准。重启按启动菜单热键（可先试 F7），选择带 **UEFI** 前缀的 U 盘。看到 OpenCore 后，在线盘选择外置 Recovery 或 Base System，完整盘选择 Install macOS Tahoe。条目被隐藏时按空格。

若出现 Secure Boot Violation，先核对固件设置。直接进 Windows 时检查引导顺序、目录层级和默认启动项。只有内置盘可选时，复核第 4 节修改的是实际 U 盘 EFI。

## 6. 安装系统与保留 Windows

1. 进入恢复环境后，从“实用工具 → 终端”运行 `diskutil list internal`。把内置盘容量、分区顺序与第 1 节照片逐项核对。磁盘编号可能改变。**没有明确目标卷就停止，不要猜编号。**
2. 进入“磁盘工具 → 显示 → 显示所有设备”。双系统只选预留的 **TAHOE 子卷**，点“抹掉”，名称 `MacintoshHD`、格式 APFS。若弹窗让你选择整盘分区方案，取消并检查选择层级。若只看到 free space，回 Windows 创建占位卷。不要抹掉内置整盘、Windows、EFI、Recovery、数据卷或 macOS Base System。
3. 仅当目标是已备份、允许全部清空的独立空盘，才选择那块物理盘并使用 GUID 分区图、APFS。完成后退出磁盘工具。
4. 在线恢复先打开网页浏览器测试联网，或在终端运行 `curl -I --max-time 15 https://www.apple.com`。无法解析域名先检查 DHCP 和 DNS，超时先查网线、路由与网络。主页能打开也不能保证安装服务器可达。网络不稳定时优先考虑第 2 节路线 B。
5. 选“重新安装 macOS Tahoe”或“安装 macOS Tahoe”，同意条款，选择刚建的 **MacintoshHD**。保持供电和 U 盘连接。

| 启动阶段 | 选择 |
|---|---|
| 首次进入安装器 | UEFI U 盘 → 外置 Recovery 或 Install macOS Tahoe |
| 安装开始后的自动重启 | 仍从 U 盘进 OpenCore，有内置 macOS Installer 时优先选它，可能重复数次 |
| 内置安装项消失后 | 选 MacintoshHD，完成语言、地区、用户创建 |
| 回到最初的恢复菜单 | 先检查是否误选了外置 Recovery，不要再次抹盘 |

进入桌面后在终端运行 `sw_vers -buildVersion`。记录输出，确认是否为 **25G342**。建议先保留当前已验证的系统和安装盘，升级前检查驱动兼容性。

## 7. 安装 780M 图形加速

EFI 内有 PhxBringup 和 USB 修复驱动。桌面图形加速还依赖系统侧 PhxAccel、NVMTLDriver 和 PhxBoot。能进桌面或鼠标流畅都不足以确认 Metal 正常。

1. 用第 4 节配置的 U 盘引导 **已安装的 MacintoshHD**。在桌面终端确认构建号为 25G342，运行 `kmutil showloaded | grep -i PhxBringup` 确认有输出。若版本不同、未加载或没备份，先停下。
2. 在访达确认工作目录有 `EFI/OC`、`Setup/GPU-only.command` 和 `Thor-780M-25G342.zip`。核对两个下载包校验值。脚本对同级目录有依赖，不要单独拖走。若卷名是 THORUSB，可执行下面的命令。其他卷名可先输入 `bash` 加空格，再从访达把脚本拖进终端并回车。

```bash
bash "/Volumes/THORUSB/Setup/GPU-only.command"
```

3. 审阅脚本，确认愿意安装实验驱动后输入大写 `YES` 和管理员密码。密码输入时不回显。若出现版本不匹配、csr-active-config 不符合、签名错误、只读文件系统或 AuxKC 发布失败，停止并保留完整错误信息。不要反复确认，也不要继续关闭系统保护。
4. 出现“加速组件安装完成”后手动正常重启，仍从 U 盘进入 MacintoshHD。等桌面稳定后运行下方命令。只看最近一次带时间戳的 phxboot 段落。

```bash
tail -20 /var/log/phxboot.log
```

5. 第一次可能显示 `PhxAMDFB on the panel: 0`。确认本轮出现 `armed for the next boot` 和 `done` 后，再正常重启一次。第二次进入桌面后留出至少 3 分钟。显示接管后的观察期约 90 秒，等待本轮 `done` 后再关机或重启。
6. 打开“系统信息 → 图形卡/显示器”，检查 Metal 支持。结合 `PhxAMDFB on the panel: 1`、WindowServer 帧数、壁纸、窗口缩放和最小化动画判断。只有内核扩展名时仍不能判定验收通过。

出现 `previous attempt did not finish` 表示上次检测未完成。若发生过黑屏、自动重启或崩溃，先保留日志，勿循环清除保护。只有明确是手动提前重启且已有回退方案时，才考虑将 `sudo mv /Users/Shared/gpu/phxboot-off /Users/Shared/gpu/phxboot-off.saved` 执行一次，先确认目标备份名不存在。再按上面的两轮流程复核。若保护再次触发，停止尝试，参阅[排查记录](docs/checks.md)。

## 8. Wi-Fi、蓝牙、音频与 USB

**发布包已包含无线配置**，无需再找旧测试盘里的 wifi-usb.command 或 install-wifi.command。第二台的 RTL8852BE 对应 PCI ID `10EC:B852`。其他批次请在 Windows 设备管理器的网卡属性中检查硬件 ID。

```bash
kmutil showloaded | grep -Ei 'rtw89|skywalk|80211|phx'
networksetup -listallhardwareports
```

- **Wi-Fi** 应看到 `com.rtw89.driver` 和 `com.rtw89.front`，以及 Wi-Fi 接口。打开系统设置连接热点，拔掉网线测试网页和重连。若只在 U 盘启动时有效，核对两边的 OC 配置、驱动文件和引导来源。
- **蓝牙** 包含 RealtekBluetoothFirmware 和 BlueToolFixup。测试搜索、配对和重启重连。Wi-Fi 可用不能代替蓝牙验收。
- **音频** 当前配置启用 SimpleHDA，AppleALC 未启用。在声音设置分别测试扬声器、耳机和 HDMI，先记录输出设备，不要同时启用两个音频方案。
- **USB** 检查键盘灯、鼠标、前后接口和热插拔。当前使用通用端口配置，未完成所有批次的专用端口映射。

如果另外下载了本仓库源码，可在仓库根目录执行 `bash tools/check.command` 汇总检查。脚本只读，未包含在 EFI ZIP 内。

## 9. 迁移到硬盘并自动启动 macOS

先确认从 U 盘启动时系统和驱动稳定，保留可启动 U 盘。内置盘的 EFI 分区与 macOS 的 APFS 容器是两个不同位置。

```bash
diskutil list internal
diskutil info /
```

1. 在第二条输出找到 APFS Physical Store。假设为 `disk0s5`，回到第一条输出核对同一块物理盘上的 EFI 分区。**仅当确认其编号为 disk0s1 时**，使用下方示例。多盘或多个 EFI 无法分辨时先停止。

```bash
sudo diskutil mount disk0s1
diskutil info disk0s1
```

2. 查看 Mount Point。可能为 `/Volumes/NO NAME` 或 `/Volumes/EFI`。在访达按 Command + Shift + G，输入实际挂载路径。将内置分区原有的 **整个 EFI 文件夹** 复制到其他物理盘备份，核对备份可读。确认目标有足够空间。
3. 使用已验证、已填入本机三码的版本。若内置盘已有同版 OpenCore，先只替换 `EFI/OC`，保留 `EFI/Microsoft` 和原有 `EFI/BOOT`。若首次安装且没有 BOOT 目录，可复制本项目 `EFI/BOOT`。若已有未知来源的 BOOTx64.efi，不要覆盖，优先用固件的“添加启动项”指向内置 `\EFI\OC\OpenCore.efi`。固件不支持、旧引导无法识别时继续用 U 盘。
4. 先保留菜单，关机拔掉 U 盘。在固件中选择内置 OpenCore，进入菜单后选中 MacintoshHD，按 **Ctrl + Enter** 设置默认项。检查 Wi-Fi、显卡与 Windows Boot Manager，确认脱离 U 盘可用。
5. 重新核对并挂载内置 EFI，只编辑硬盘上的 config.plist。按第 4 节“日常使用”列修改。另将 `Misc → Debug → Target` 设为 0，AppleDebug 设为 False。找到 NVRAM → Add 下包含 boot-args 的项，只删除独立的 `-v`，保留其他参数。保存后重新打开检查，再跑 ocvalidate。
6. 确认 PhxBoot 已完成后关机，再冷启动。若仍出现选择页，先区分固件启动菜单与 OpenCore 菜单，并检查 BIOS 第一启动项及实际使用的 EFI。要恢复选择菜单，用保留的 U 盘启动，挂载内置 EFI，恢复第 4 节的安装模式设置。

**回退**：内置引导失败时，从救援 U 盘引导后还原备份中的 OC 和改动过的启动文件，保留 Microsoft 目录。EFI 备份只覆盖引导文件。若故障来自系统侧显卡安装，需要另用安装前的系统备份恢复。


## 实机进度

| 项目 | 第一台 | 第二台 |
| --- | --- | --- |
| macOS 桌面 | 已进入 | 已进入，16 GB DDR5，UMA 设为 4 GB |
| 内置盘启动 | 已验证，仍曾显示菜单和日志 | 已验证，更新 OC 后可加载无线驱动 |
| 780M | 用户反馈首台移植成功，缺独立 Metal 测试 | PhxAccel 与 RTW89 同时加载过，短间隔重启后曾失去加速 |
| Wi-Fi | 未单独记录联网结果 | RTL8852BE，U 盘引导时用户确认可用，内置盘联网待复测 |
| 静默与自动启动 | QuietMac V2 待实测 | 已生成静默配置，默认启动项待复核 |
| 短间隔重启 | 未验证 | 修复逻辑通过模拟，仍需真机测试 |

**先看启动来源。** 同一套 macOS 可以由 U 盘或硬盘上的不同 OpenCore 配置引导。判断 Wi-Fi 和显卡状态时同时记录启动来源、系统构建号和本次启动日志。

- [移植路径与关键差异](docs/port.md)
- [排查步骤与复测清单](docs/checks.md)
- [五个阶段的配置摘要](profiles/)
- [上游项目和发布范围](docs/sources.md)
