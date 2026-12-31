<div align="center">

**简体中文** | [English](README.en.md)

# 注销 Respring

Dopamine 越狱插件：控制中心一键注销（Respring），重启桌面，越狱与插件保留。

</div>

## 功能

- 控制中心模块，点击立即注销
- 通过 FrontBoard `exitAndRelaunch` 重启 SpringBoard，失败时自动兜底退出由 launchd 拉起
- 不完整重启手机，Dopamine 越狱状态保留
- 调试日志：`/var/mobile/Library/Respring/debug.log`

## 安装

1. 用 Sileo / Zebra 安装 Release 中的 `.deb`
2. 注销一次
3. 设置 → 控制中心，添加「注销」模块

## 要求

- iOS 16.0+
- Dopamine rootless 越狱、ElleKit、CCSupport

## 免责声明

本项目与 Apple Inc. 无关。注销会关闭当前打开的应用，未保存内容可能丢失，请自行承担使用风险。

## 联系方式

Telegram 机器人：[@Drzo_Talk_Bot](https://t.me/Drzo_Talk_Bot)

## 许可证

MITNC-1.1（MIT + No Capture），见 [LICENSE](LICENSE)。
