# DailiWiki 代理百科 — 开源代理客户端配置手册与防 DNS 泄漏规则仓库

> **跨平台开源网络代理客户端中文技术文档 · 标准配置模板与连接故障排查参考库**  
> **在线技术文档总站**：[**https://dailiwiki.com/**](https://dailiwiki.com/)

[![DailiWiki Docs](https://img.shields.io/badge/DailiWiki-%E5%9C%A8%E7%BA%BF%E6%8A%80%E6%9C%AF%E6%96%87%E6%A1%A3-0d9488?style=flat-square)](https://dailiwiki.com/)
[![Kernel Compatibility](https://img.shields.io/badge/Kernel-Mihomo_%7C_Sing--box_v1.11+-0f766e?style=flat-square)](https://dailiwiki.com/docs/getting-started/)
[![License](https://img.shields.io/badge/License-Apache_2.0-475569?style=flat-square)](./LICENSE)

[![DailiWiki 全平台图文一步一图配置手册](https://dailiwiki.com/images/covers/home-hero-collage.png)](https://dailiwiki.com/)

---

## 目录导航（按操作系统与客户端查阅）

为方便不同终端快速完成初始化配置，建议按设备平台直接进入对应章节阅读完整图文手册：

| 终端平台 | 推荐开源客户端 | 在线文档章节 | 核心覆盖内容 |
| :--- | :--- | :--- | :--- |
| **零基础入门** | 全平台通用选型 | [新手快速上手与客户端选型矩阵](https://dailiwiki.com/docs/getting-started/) | 系统代理与 TUN 模式差异、通用订阅导入流程 |
| **iOS / iPadOS** | **Shadowrocket (小火箭)** | [iOS 小火箭下载、扫码订阅与分流完整手册](https://dailiwiki.com/docs/shadowrocket-tutorial/) | App Store 安全登录下载、HTTPS 订阅拉取与配置按规则分流 |
| **iOS 账号准备** | **美区 Apple ID** | [美区 Apple ID 获取与防 iCloud 锁机安全规范](https://dailiwiki.com/docs/us-apple-id-guide/) | 商店与系统设置隔离原则、[自助获取独享美区成品号入口](https://dailiwiki.com/out/appleid) |
| **iOS 报错修复** | **iTunes 未激活弹窗** | [此 Apple ID 尚未在 iTunes Store 使用过解决手册](https://dailiwiki.com/docs/apple-id-not-used-itunes-fix/) | 检查账单信息免卡修复与已激活独享成品号直通方案 |
| **iOS 封号修复** | **账户在商店被禁用** | [账户已在 App Store 和 iTunes 中被禁用处理方案](https://dailiwiki.com/docs/apple-id-disabled-appstore-fix/) | 风控触发排查、官方申诉与零风控美区独享号替代 |
| **iOS 充值避坑** | **礼品卡/兑换码风险** | [2027 美区礼品卡与小火箭兑换码封号避坑指南](https://dailiwiki.com/docs/shadowrocket-redeem-giftcard-risk/) | 黑卡兑换码连坐封号解析与独享成品号成本对比 |
| **iOS 防锁必读** | **免费共享号风险** | [免费美区 Apple ID 共享号为什么绝对不能登 iCloud？](https://dailiwiki.com/docs/free-shared-appleid-risk/) | 远程锁死勒索原理拆解与独享可改密成品号实操 |
| **Windows / macOS** | **Clash Verge Rev** | [Clash Verge Rev 桌面端安装与 TUN 模式配置](https://dailiwiki.com/docs/clash-verge-rev/) | 服务模式授权、虚拟网卡接管、系统代理冲突清理 |
| **Win / Mac 迁移** | **CFW 停更继任选型** | [Clash for Windows 停更后用什么替代？2027 迁移手册](https://dailiwiki.com/docs/clash-for-windows-alternative/) | Verge Rev 与 Mihomo Party 功能对比及配置无缝迁移 |
| **macOS 苹果电脑** | **Mac 客户端横评** | [2027 Mac 苹果电脑代理客户端横评与图文配置](https://dailiwiki.com/docs/macos-clash-surge-stash/) | Apple Silicon 原生性能、TUN 功耗与规则分流对比 |
| **Windows / macOS** | **Mihomo Party** | [Mihomo Party 轻量化配置与 Sub-Store 覆写](https://dailiwiki.com/docs/mihomo-party/) | 零基础界面向导、覆写脚本管理与内核热更新 |
| **全平台通用** | **Sing-box (SFI / SFA)** | [Sing-box v1.11+ 现代规则集与 AnyTLS 配置手册](https://dailiwiki.com/docs/sing-box-manual/) | 新版 `route.rule_set` 声明式语法、AnyTLS 与 VLESS 出站参数 |
| **Windows 桌面** | **v2rayN** | [v2rayN 桌面客户端订阅分组与核心切换指南](https://dailiwiki.com/docs/v2rayn-setup/) | Xray / Mihomo / Sing-box 多核心协同与快捷键配置 |
| **Android 安卓** | **Clash Meta (CMFA)** | [Android Clash Meta 安装与国产系统防杀后台指南](https://dailiwiki.com/docs/clash-meta-android/) | 电池无限制保活、锁定后台与绕过国内应用分流 |

---

## 进阶网络分流与故障排查专题

在实际使用过程中，80% 以上的连接异常并非客户端本身缺陷，而是由 **系统时间偏差**、**本地 UDP/DNS 抢答污染**、**网卡残留冲突** 或 **共享数据中心 IP 触发目标站风控** 引起：

1. **[节点全部显示 Timeout / 无法上网系统化排查清单](https://dailiwiki.com/docs/fix-timeout-disconnect/)**
   - 涵盖 NTP 时间同步校验、订阅 User-Agent 拦截修复、Windows WinINET 注册表代理残留清理及校园网/移动宽带端口阻断对策。
2. **[订阅链接导入失败、提示 Invalid Config / YAML 解析错误的 6 步修复指南](https://dailiwiki.com/docs/subscription-convert-import-error/)**
   - 排查旧版客户端不兼容 AnyTLS / Hysteria2 协议字段、Base64 订阅格式混用及编码截断报错。
3. **[Shadowrocket 小火箭与 Mihomo 配置 ChatGPT / Claude 防封号及 Netflix 4K 分流规则](https://dailiwiki.com/docs/netflix-chatgpt-unlock-rules/)**
   - 提供可直接导入的 AI 固定纯净节点锁定规则与流媒体独立策略组分流模板。
4. **[Clash YAML / Sing-box 规则集分流与 DoH + Fake-IP 防 DNS 泄漏架构](https://dailiwiki.com/docs/rule-set-dns/)**
   - 详解 `fake-ip` (`198.18.0.0/15`) 如何消除本地 DNS 往返延迟，以及 `proxy-server-nameserver` 与远程加密 DoH 双栈隔离机制。
5. **[开发者专区：Claude / ChatGPT / Cursor / Git / SSH 终端代理与防封配置](https://dailiwiki.com/docs/ai-developer-proxy/)**
   - 详解终端环境变量、SSH `ProxyCommand`、Cursor IDE `HTTP/2` 兼容设置，以及如何固定纯净原生 ISP 出口规避账号风控（另见 [Cursor 连接慢与 Tab 补全超时专项配置](https://dailiwiki.com/docs/cursor-pro-slow-proxy-tun/) 与 [Claude Account Disabled 原生 IP 链式防封手册](https://dailiwiki.com/docs/claude-account-disabled-ip-guide/)）。
6. **[TikTok 0 播放排查、商业 VPN 迁移与 Telegram 连接中修复](https://dailiwiki.com/docs/tiktok-zero-views-network-setup/)**
   - 涵盖 [TikTok 全局 TUN 与防 DNS/WebRTC 泄漏配置](https://dailiwiki.com/docs/tiktok-zero-views-network-setup/)、[从快连 VPN / ExpressVPN 迁移到 Clash Verge Rev 与小火箭](https://dailiwiki.com/docs/letsvpn-expressvpn-to-clash-migration/) 及 [Telegram 一直显示连接中 Connecting 本地 SOCKS5 秒通指南](https://dailiwiki.com/docs/telegram-connecting-proxy-fix/)。
7. **[客户端协议兼容性基准与稳定订阅源参考名录](https://dailiwiki.com/docs/verified-providers/)**
   - 针对 Mihomo、Shadowrocket 与 Sing-box 内核实测无格式报错、原生支持新一代 `AnyTLS` / `VLESS` / `IEPL` 传输的参考接入源（[在线技术索引镜像](https://tltl11.github.io/clash-singbox-wiki/)）。

---

## 经客户端协议兼容性测试的参考订阅源

客户端本身仅负责本地流量转发与规则解析，必须导入有效的远程节点订阅方可正常建立跨境加密通道。以下为在 **Clash Verge Rev / Shadowrocket / Mihomo Party / Sing-box** 四大主流客户端下通过标准订阅拉取与 `AnyTLS` 协议握手验证的三类代表性接入方案（详细协议参数对比见 [订阅源兼容性文档](https://dailiwiki.com/docs/verified-providers/)）：

| 适用场景分类 | 服务名称 | 协议栈与客户端兼容表现 | 核心参数特点 | 接入入口 |
| :--- | :--- | :--- | :--- | :--- |
| **1. 多设备共享与永久不限时流量** | **筋斗云 (JDY)** | 原生输出标准 `AnyTLS` 订阅，Mihomo / 小火箭 / Sing-box 零报错直连；支持免邮箱验证快速开通 | 支持 5～50 台设备并发（不限时流量包支持 100 设备），500M–2000M 大带宽与容灾直连备份线；月付 ¥16 起（活动折合 ¥9/月），提供 100G–500G 永久不限时包 | [访问官方注册端 →](https://dailiwiki.com/out/jdy) |
| **2. 桌面端 TUN 超低延迟 IEPL 专线** | **Fly Airport** | 完整适配 Mihomo `.mrs` / Sing-box `.srs` 与智能私有 DoH 分流，同时提供免配置桌面/移动端客户端 | 深港/沪日企业级 IEPL 内网专线 + BGP 多入口（33+ 地区节点，峰值 1000Mbps）；200G 标准档 ¥9/月起（年付 ¥88，活动折合低至 ¥4.9/月），可选独享静态住宅 IP | [访问官方注册端 →](https://dailiwiki.com/out/fly) |
| **3. 全家桶不限设备与 AI 原生 ISP 解锁** | **寰宇云 (HYY)** | 针对 Cursor / Claude / ChatGPT 开发者 TUN 环境与 Apple TV 4K 流媒体优化，全系采用 `AnyTLS` 协议 | **全系套餐不限在线设备数且晚高峰不限速**，覆盖美/日/英/德/土/港/台 25+ 高纯净原生 ISP 节点；限定年付小包 ¥79/年（折 ¥6.58/月），1TB 永久不限时包仅 ¥158 | [访问官方注册端 →](https://dailiwiki.com/out/hyy) |

> **iOS 苹果设备补充说明**：国区 App Store 无法直接下载 Shadowrocket。切勿在系统「设置 -> Apple 账户 (iCloud)」中登录来源不明的免费共享账号，以免遭遇恶意锁机。若无海外银行卡注册美区账号，可参阅 [美区 Apple ID 安全指南](https://dailiwiki.com/docs/us-apple-id-guide/) 或通过 [独享美区成品下载号自助通道](https://dailiwiki.com/out/appleid) 获取可改密独享账号后再行登录 App Store 商店下载。

[![iOS 小火箭美区 Apple ID 防锁机与扫码订阅实操图解](https://dailiwiki.com/images/steps/ios-icloud-vs-appstore.png)](https://dailiwiki.com/docs/shadowrocket-tutorial/)

---

## 本仓库配置文件与诊断工具说明

本仓库整理了与在线文档配套的标准开源配置模板及 Windows 本地网络自检脚本，所有模板均不包含任何硬编码私有凭据，下载后替换自身的订阅 URL 即可投入使用：

```text
clash-singbox-wiki/
├── profiles/
│   ├── mihomo-doh-tun.yaml          # Clash Verge Rev / Mihomo Party 桌面端 TUN + Fake-IP + 加密 DoH 参考配置
│   ├── singbox-v1.11-rule-set.json  # Sing-box v1.11+ 声明式 SRS 规则集与 AnyTLS/VLESS 出站模板
│   └── shadowrocket-module.conf     # iOS Shadowrocket 防 DNS 泄漏与国内外精准分流 .conf 模板
├── tools/
│   └── Test-ProxyDnsLeak.ps1        # Windows PowerShell 系统代理残留、TUN 接口与 Fake-IP 自检脚本
└── LICENSE                          # Apache-2.0 开源许可协议
```

### 运行 Windows 本地 TUN 与 DNS 泄漏自检脚本

在 Windows PowerShell 终端中执行以下命令，可一键检查当前 WinINET 注册表代理状态、TUN 虚拟网卡激活情况及 `198.18.0.0/15` Fake-IP 接管是否生效：

```powershell
# 自动读取系统代理或 TUN 路由进行 4 步网络自检
.\tools\Test-ProxyDnsLeak.ps1

# 指定本地客户端混合监听端口 (例如 Clash Verge Rev 默认 7890 / 7897，Sing-box 默认 2080)
.\tools\Test-ProxyDnsLeak.ps1 -LocalMixedPort 7890
```

---

## 站点说明与开源合规声明

- [关于 DailiWiki 代理百科编写规范](https://dailiwiki.com/about-wiki/)
- [使用条款、隐私说明与免责声明](https://dailiwiki.com/terms/)

本仓库与 [dailiwiki.com](https://dailiwiki.com/) 仅提供开源网络代理软件的通用配置语法教学与跨境开发排障文档，不托管任何可执行二进制安装包（客户端安装包请一律前往各开源项目官方 Releases 页面获取）。
