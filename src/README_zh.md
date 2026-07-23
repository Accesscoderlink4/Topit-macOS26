# Topit（macOS 15 / Apple Silicon 适配版）

<p align="center">
<img src="./Topit/Assets.xcassets/AppIcon.appiconset/icon_128x128@2x.png" width="160" height="160" />
</p>

**将任意应用窗口强制置顶显示** — 针对 **macOS 15（Sequoia）** 与 **Apple Silicon（M1–M4）** 适配。

[English](./README.md)

## 关于本仓库

本仓库基于原作者的优秀项目：

- **上游主线：** [lihaoyun6/Topit](https://github.com/lihaoyun6/Topit)（AGPL-3.0）

上游支持 macOS 13+，并通过 Homebrew / 开发者签名发布。本 fork 的重点是：

| 项目 | 说明 |
|---|---|
| 系统版本 | **macOS 15.0+**（在 15.3.1 上验证） |
| 架构 | **arm64**（Apple Silicon） |
| 无完整 Xcode 构建 | 使用 Command Line Tools + `swiftc` 的 `build.sh` |
| 权限体验 | 拒绝授权后**不会**无限弹系统权限框 |
| 自动更新 | 为简化离线 CLI 构建，已 **禁用** Sparkle 自动更新 |

若你使用 macOS 13/14，或需要官方签名版，请优先使用 [上游 Releases](https://github.com/lihaoyun6/Topit/releases)。

## 功能

- 将任意应用窗口置顶  
- 支持同时置顶多个窗口，可移动、缩放、交互  
- 菜单栏与快捷键  
- 窗口选择器（缩略图）  

## 系统要求

- **macOS 15.0 或更高**
- **Apple Silicon**（arm64）
- 必须授予：
  - **录屏与系统录音**
  - **辅助功能**

## 下载预编译版本

请到 **[Releases](../../releases/latest)** 下载最新 `.app` 压缩包。

1. 解压后将 `Topit.app` 拖入「应用程序」  
2. 若 Gatekeeper 拦截（本构建为 ad-hoc 签名），可右键 → 打开  
3. 在「系统设置 → 隐私与安全性」中为 Topit 打开 **录屏** 与 **辅助功能**  
4. 回到应用点 **重新检查**，或退出后重开  

> **说明：** 社区构建使用 **ad-hoc 签名**（无 Apple 开发者证书），属正常情况。每次换新二进制后，系统可能要求你重新勾选一次权限。

## 从源码编译

### 方式 A — 仅 Command Line Tools（`build.sh`）

```bash
git clone https://github.com/Accesscoderlink4/Topit-macOS15.git
cd Topit-macOS15
./build.sh
open build/Topit.app
```

需要：

- 已安装 Command Line Tools（含 macOS 15 SDK）
- 不需要完整 Xcode

### 方式 B — 完整 Xcode

用 Xcode 16+ 打开 `Topit.xcodeproj`，目标选 **My Mac** 后编译。  
（CLI 路径已内嵌 KeyboardShortcuts，并将 Sparkle 做成 stub；Xcode 工程可能仍需按需调整 SPM。）

## macOS 15 权限行为

在未授予录屏权限时，部分旧逻辑会**每秒重试**捕获接口，导致系统权限弹窗刷屏。本 fork 改为：

- 启动 / 打开主窗口时只**读取**权限状态  
- 未授权时显示应用内静态说明  
- **仅在用户点击按钮时**发起一次授权请求  
- 拒绝后不再递归调用捕获 API  

## 开源协议

本项目继续使用上游要求的 **[GNU Affero General Public License v3.0](./LICENSE)**。

- 原作版权：[lihaoyun6](https://github.com/lihaoyun6/Topit)  
- macOS 15 / CLI 打包适配：本仓库贡献者  

第三方：

- [KeyboardShortcuts](https://github.com/sindresorhus/KeyboardShortcuts) — MIT  
- [Sparkle](https://github.com/sparkle-project/Sparkle) — 上游使用；此处为 stub  

## 免责声明

本仓库为社区适配的开源版本，**不是**原作者的官方发行版。请自行承担使用风险。
