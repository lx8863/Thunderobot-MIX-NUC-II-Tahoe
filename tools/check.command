#!/bin/bash
export LC_ALL=C
if [ "$(uname -s)" != Darwin ]; then
  echo "请在目标 macOS 上运行。"
  exit 1
fi
printf '系统构建号  '
sw_vers -buildVersion
case " $(sysctl -n kern.bootargs 2>/dev/null) " in
  *" -v "*) echo "详细启动模式开启" ;;
  *) echo "未发现独立的 -v 参数" ;;
esac
echo "已加载的相关扩展"
kmutil showloaded 2>/dev/null | awk '/PhxAccel|PhxBringup|PhxXhciKick|WujieXhciIntx|rtw89|IOSkywalkFamily|IO80211FamilyLegacy/{print $6,$7;found=1} END{if(!found)print "无匹配项或读取失败"}'
echo "最近一轮 PhxBoot"
log=/var/log/phxboot.log
if [ -r "$log" ]; then
  awk '/^== .*phxboot/{s=""} /on the panel:|previous attempt|kill switch|armed and released|frames on the panel|armed for the next boot|^done |M2 failed|NMXAccel did not start/{s=s $0 ORS} END{printf "%s",s}' "$log"
else
  echo "日志不存在或不可读"
fi
dev=$(networksetup -listallhardwareports | awk '/Hardware Port: (Wi-Fi|AirPort)/{getline; print $2; exit}')
if [[ "$dev" =~ ^en[0-9]+$ ]]; then
  networksetup -getairportpower "$dev"
else
  echo "未识别到 Wi-Fi 接口，请在系统设置复核"
fi
