# 雷神 MIX NUC II · 8745HS · Tahoe 25G342

[下载两个发布包](https://github.com/lx8863/Thunderobot-MIX-NUC-II-Tahoe/releases/tag/v0.1.0)

- **Thunderobot-8745HS-EFI.zip** 包含 OpenCore 1.0.8、ACPI、引导驱动、Kexts、RTL8852BE 无线配置及 Setup/GPU-only.command。
- **Thor-780M-25G342.zip** 包含系统侧 PhxAccel、Metal 插件、固件与 PhxBoot。仅供 25G342 实验环境使用。保留压缩包原名。

## 使用前

1. 备份现有 EFI、数据和恢复密钥，保留可用的救援盘。先在独立 U 盘测试，不要覆盖 Windows 的 EFI/Microsoft。
2. 解压第一个包。在 EFI/OC/config.plist 的 PlatformInfo → Generic 下为 MacPro7,1 自行生成并填写 SystemSerialNumber、MLB、SystemUUID 和六字节 ROM。前三项已清空，ROM 为全零占位。不要直接使用占位值登录 Apple 服务。
3. 默认自动扫描 APFS 并隐藏菜单。需要从外部恢复镜像安装时先将 Misc → Security → ScanPolicy 调为 0，Boot → ShowPicker 调为 true，HideAuxiliary 调为 false。修改后用匹配版本 ocvalidate 检查。本文不提供 macOS 镜像。
4. 这个实验配置降低了 SIP 和 AMFI 保护。图形脚本需要管理员权限，会修改系统组件、辅助内核集合及 NVRAM，可能造成黑屏或无法启动。请先审阅脚本和备份。仅在已安装且版本匹配的测试机上，将第二个 ZIP 原样放到与 EFI、Setup 同级的目录，运行 bash Setup/GPU-only.command。遇到版本或保护设置警告请停止。
5. 参阅 [复测清单](https://github.com/lx8863/Thunderobot-MIX-NUC-II-Tahoe/blob/main/docs/checks.md)。未包含实验性快速重启补丁。脱敏后仅通过离线校验，未在新机器上重新引导。

## 来源及校验

[上游项目](https://github.com/lx8863/Thunderobot-MIX-NUC-II-Tahoe/blob/main/docs/sources.md)及包内 LICENSES、AuBox-NOTICES.md 供查阅。部分图形组件适用非商业许可。请遵守各组件的授权条款。

SHA-256

```
5ecd611eabb90fecb97f357952c0646a28c340564dc03eb8736f1d68c8de007c  Thunderobot-8745HS-EFI.zip
727a327a8ea60308c91cd709302930d15d186ee53541526ec7c1006a5eacbe1c  Thor-780M-25G342.zip
```
