# ArmBridge Stream

**ArmBridge Stream** 是一款面向 iOS / iPadOS 的低延迟局域网自建 PC 远程桌面与自定义触控工作台（100% 干净室原生 Swift 6 实现）。

An original, 100% clean-room iOS / iPadOS remote desktop & customizable virtual touch-controller workbench for connecting exclusively to your own LAN/self-hosted PC.

## 创作者官方主页 / Official Creator Page
- **爱发电（Afdian）创作者主页**：[https://afdian.com/a/ArmBridge](https://afdian.com/a/ArmBridge)
- 本仓库为 **ArmBridge** 独立开发团队的公开开源项目，持续维护 iOS / iPadOS 移动端低延迟局域网远程桌面协议封装、虚拟触控 HUD 布局引擎及跨平台开发工具链。

## 核心特性 / Highlights
- **原创暗黑玻璃虚拟触控 HUD（`TouchHUDModel`）**：内置虚拟摇杆、3×3 + 1×3 悬浮操作键位盘、独立外置指针模式开关、归一化坐标与透明度编辑器，支持 JSON 布局槽位导入/导出与云端配置备份契约。
- **100% 原生苹果框架干净室实现**：仅基于 Apple 原生 `SwiftUI`、`Network`、`CryptoKit`、`VideoToolbox` 与 `StoreKit`，零传染性开源代码、零第三方受版权保护资产。
- **局域网自有主机直连与配对（`CleanRoomTransport`）**：支持 Bonjour 局域网发现、CryptoKit SHA-256 PIN 挑战与服务端证书指纹校验、确定性二进制键鼠事件编码，仅连接用户自有局域网/自建主机。
- **模块化权限与单元测试**：核心模块以 SwiftPM（`StreamCore`）独立封装，附带完整自动化单测与合规 CI 检查脚本。

## 项目结构 / Repository Structure
```text
├── Package.swift                             # Swift 6 Package manifest (StreamCore)
├── Sources/StreamCore/
│   ├── TouchHUDModel.swift                   # 原创触控 HUD 模型、归一化约束与 256 KiB 槽位序列化
│   ├── CleanRoomTransport.swift              # Bonjour 发现描述符、CryptoKit 配对状态机与输入线协议编码
│   └── StoreKitEntitlements.swift            # 权益门禁与视频配置策略模型
├── Tests/StreamCoreTests/
│   └── StreamCoreTests.swift                 # Swift Testing 自动化单元测试套件
├── App/
│   ├── project.yml                           # iOS / iPadOS XcodeGen 工程描述
│   └── Sources/ArmBridgeStreamApp.swift      # SwiftUI 移动端主入口
└── scripts/
    └── check-stream-compliance.sh            # 零传染许可与零第三方商标自动化门禁
```

## 本地构建与验证 / Build & Test
```bash
swift test
bash scripts/check-stream-compliance.sh
```

## 开源许可 / License
MIT License — see [LICENSE](LICENSE).
