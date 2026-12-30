# 移植路径

## 1. 从启动停滞到恢复环境

早期 Ventura Recovery 在屏幕最后一行 EXITBS:START 附近停止更新，另一次出现禁止标志。尝试过 RapidEFI、调整 SetupVirtualMap 和 ForceExitBootServices。没有单变量测试证明具体根因。改用驰为 AuBox 同处理器配置作为参考并切换 Tahoe 后，雷神进入恢复环境。

[01 恢复环境](../profiles/01-recovery.json) 保留参考方案的 Booter 设置，组合雷神自己的平台信息、引导驱动和 ACPI。最终记录中 SetupVirtualMap 为 true，ForceExitBootServices 为 false。启用 25 条内核补丁条目，实际匹配数量取决于系统版本。两台 BIOS 版本记录均为 CAPM7B0HA10，高级菜单可见项有差异。4 GB 只代表第二台的测试设置。

## 2. USB 与输入延迟

恢复环境出现键鼠、键盘指示灯、动画一起延迟。对比 [02 USB 修复](../profiles/02-usb.json)，启用 PhxXhciKick 和 WujieXhciIntx，并追加 `wujiexhci=1 phxkick=5000`。进入桌面后用户反馈鼠标流畅。没有独立测量各项改动的效果。

在线恢复还遇到 DNS 和连接超时，后续准备了本地安装材料。不要把恢复镜像当成完整安装器。两台磁盘布局不同，第一台预留约 200 GiB，第二台 APFS 容器约 295.3 GB。磁盘编号可能随启动顺序改变。

## 3. 图形加速

[03 显卡阶段](../profiles/03-graphics.json) 记录引导侧 PhxBringup、AMFIPass 和启动参数。系统侧另有 PhxAccel、NVMTLDriver 和 PhxBoot。EFI 摘要无法代替这些组件。测试记录使用 nullarc 0.4.0-alpha 通用运行时，未验证 USB-C/DP 专用补丁。

第一次初始化可能出现 panel 0、armed for the next boot 和 done。之后正常重启，检查新一段日志的 panel 1、WindowServer 帧数与 done。仅有 PhxAccel 加载记录不能证明桌面正在使用 Metal。

## 4. 自动启动与无线

[04 静默阶段](../profiles/04-auto.json) 去掉独立的 -v，将 ShowPicker 关闭、HideAuxiliary 开启、Target 设为 0。ScanPolicy 257 仅扫描 APFS 文件系统，可能从 OpenCore 菜单隐藏 Windows 和外部救援项，不能保证多套 macOS 中的默认选择。保留固件 Windows Boot Manager 及独立救援路径。此阶段也包含音频和蓝牙配置变化，未逐项验收。

[05 无线阶段](../profiles/05-wifi.json) 记录 IOSkywalkFamily、IO80211FamilyLegacy、AirPort_RTW89 0.7.1 和 AirPortRTW89Front 的注入顺序及原生 Skywalk 排除项。第二台 PCI ID 为 10EC:B852。曾因脚本只接受安装前的配置校验值，重复执行时误报文件损坏。回读确认 U 盘配置与预期无线版一致。硬盘启动时仍缺驱动，更新内置 OC 后，两项 RTW89 与 PhxAccel 可同时加载。

所有 JSON 均从实际阶段文件按字段导出，省略完整补丁、设备属性和身份信息。原始五份 plist 通过对应版本 ocvalidate，未覆盖 macOS 用户空间组件或实机兼容性。
