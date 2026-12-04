# ArmBridge Stream

**ArmBridge Stream** 是一款面向 iOS / iPadOS 的低延迟局域网自建 PC 远程桌面与自定义触控工作台（100% 干净室原生 Swift 6 实现）。

An original, 100% clean-room iOS / iPadOS remote desktop & customizable virtual touch-controller workbench for connecting exclusively to your own LAN/self-hosted PC.

## 核心特性 / Highlights
- **原创暗黑玻璃虚拟触控 HUD (`TouchHUDModel`)**：虚拟摇杆、3×3 + 1×3 悬浮操作键位盘、独立外置指针模式开关、归一化坐标编辑器与 JSON 布局槽位导入/导出。
- **100% 原生苹果框架干净室实现**：仅基于 `SwiftUI`、`Network`、`CryptoKit`、`VideoToolbox` 与 `StoreKit`，零传染性开源代码、零第三方受版权保护资产。
- **本地自有主机直连**：通过 Bonjour 局域网发现与 CryptoKit 证书指纹配对，仅连接用户本人局域网/自建 PC。

## 本地验证 / Build & Test
```bash
swift test
bash scripts/check-stream-compliance.sh
```

## 开源许可 / License
MIT License — see [LICENSE](LICENSE).
