<div align="center">

![Redline 汽车声浪与排气全面重制](images/1-banner.jpg)

# Redline 汽车声浪与排气全面重制

**让你的改装，听起来终于像你的改装。**<br>
为 GTA VI 故事模式打造的引擎声浪、涡轮增压、机械增压、排气回火、火焰与降档补油模组。基于实车数据调校，并随车辆改装件实时变化。

**149 款引擎声浪配置** · **8 款纯电与混动配置** · **10,058 个音频采样** · **4 种驾驶模式** · **7 项音量控制**

**语言：** [English](README.md) · 简体中文

[**Redline Manager（Windows）**](https://github.com/ywsav/redline-suite/releases/download/v1.1.2/Redline-Manager-1.0.7.exe) · [**下载 Redline 1.1.2 · 完整安装包**](https://github.com/ywsav/redline-suite/releases/download/v1.1.2/Redline-1.1.2-FULL.zip) · [**从完整版 1.1.1 更新**](https://github.com/ywsav/redline-suite/releases/download/v1.1.2/Redline-1.1.2-UPDATE-from-1.1.1.zip) · [**观看演示视频**](https://youtu.be/r12GhWq3ho4) · [**加入 Discord**](https://discord.gg/Pkmt8JjHfd) · [安装](#安装) · [多语言支持](#多语言支持i18n) · [常见问题排查](#常见问题排查) · [各部件作用](#各部件作用) · [如何触发效果](#如何触发效果) · [支持车型列表](#引擎声浪配置)

</div>

**首次使用 Redline？** 请使用管理器或完整安装包 ZIP，无需先安装任何旧版本。

## 1.1.2 新特性：Skyline 涡轮重制、更可靠的大型火焰与手机应用

- **Annis Elegy（Skyline）双涡轮响应重制。** 安装涡轮后，轻柔收油、急松油门与带压换挡现在拥有截然不同的阀门与松油颤音反馈，泄压颤音更强劲、涡轮余韵更绵长；RB26 引擎本体声浪保持不变。**目前仍处于实验阶段且持续打磨中。**
- **大型排气火焰触发更加稳定，** 包含 Penumbra FF 在内均可稳定喷火（仍需安装顶级排气且引擎升级达到 2 级或以上）。
- **尾喉高温红热**现会随热量循序渐进升温亮起，不再突兀跳变。
- **手机端 Redline 音频应用（Redline Audio）。** 在游戏手机主屏或 **应用（Apps）** 列表中即可直接调整与暂停菜单完全一致的全部设置及 7 项音量滑条，并支持简体中文实时显示。
- **Manager 1.0.7** 可在 **Help & logs** 中另存由 Kingy420 制作的可选 Phone Unlock 组件（仅当你的手机装满应用且无法翻页时才需要，管理器不会自动替你安装）。

**在 1.1.0 下没有自定义声浪？** 这是不支持 AVX-512 的处理器在启动时发生的崩溃，已在 1.1.1 中修复并获两位玩家实测确认，本版本已包含该修复。

## 1.1.0 新特性：引擎声浪重制 · 第二阶段

![1.1.0 新特性：全部 149 款燃油声浪配置、驾驶模式、火焰颜色、室内声学反射以及实验性 Annis Elegy 声浪](images/10-new-in-1.1.0.jpg)

**第一阶段从 11 款车型起步；第二阶段将全新的引擎回放系统推广到全部 149 款燃油声浪配置。** 8 款纯电与混动配置继续保持独立。

> **弹射起步回火操作已调整。** 现在的“手刹 + 油门”可自由轰油拉转；需同时按住**刹车**才会触发弹射起步回火。PlayStation 手柄：**X + R2** 自由轰油，**L2 + R2 + X** 触发弹射起步回火。

- **怠速、加速与滑行**过渡更加平顺。原厂及低配版本的 Asterope（asterope2 / Camry）与 Allander（RAV4）听起来更加柔和收敛。
- **降档补油**改为使用各车型自身的加速与滑行声浪。全新的机械增压啸叫在轻油门下也更容易听到。
- **车外聆听体验：** 受支持的引擎在你下车后仍可保持怠速运转；周围同一时间最多也会有一辆交通车辆使用 Redline 声浪。
- **车库与隧道**新增室内声学反射回声效果，可在菜单中关闭。
- **Annis Elegy（Skyline）：** 引入经 Redline 调校的全新 KCMIR0 RB26DETT 声浪套装。**目前仍处于实验阶段且持续完善中**，后续版本可能会继续调整。
- **1997 Penumbra FF：** 全新启动、运转声浪与收油过渡。
- **个性化风格：** 新增街道（Street）、静音（Quiet）、赛道（Race）与展示（Show）4 种**驾驶模式**、3 种**引擎风格**（自动 / 巡航 / 运动）、6 种**火焰颜色**与 4 档**火焰大小**。
- **街头互动：** 路人会围观、拍摄、欢呼或抱怨。**轰油门互动**与**触发停放车辆警报**需要处于**展示**模式并分别打开独立开关，两项均默认关闭。
- **Redline Manager 1.0.5** 支持识别更多运行器目录、保存本地问题报告，并可启用可选的 `Ctrl+F7` 快捷菜单。

**一趟开下来就能听出变化：** 启动 Annis Elegy，拉高几挡加速后收油并踩刹车驶入车库。保持引擎运转，下车绕车走一圈听听看。

## 基于实车数据打造

![149 款引擎声浪配置与 8 款纯电及混动配置，10,058 个音频采样，实测 1,000+ 段录音，7 项音量控制，4 种驾驶模式](images/9-real-numbers.jpg)

- **制作初始配置时实测超过 1,000 段真实车辆录音**。
- **涵盖单缸到 W16。** 严格建模气缸布局与点火顺序——十字曲轴 V8、水平对置六缸与直列四缸的点火特性截然不同，声浪构建方式也各不相同。
- **启动、怠速与换挡同样匹配实车**，而不只调校全油门声浪。
- **随你的驾驶状态实时响应。** 转速、油门深度、排气温度、挡位变化与视角位置都会实时改变听感。
- **随你的改装部件实时变化。** 换上新改件，车辆声浪随之改变。

## 核心功能

| | |
|---|---|
| **引擎声浪** | 每款支持车型均有独立配置，涵盖启动、怠速、加速与收油。车内隔音浑厚，车外通透开放。 |
| **涡轮增压** | 包含涡轮起压、哨音、泄压阀声与松油颤音。 |
| **机械增压** | 随转速攀升的机械增压啸叫。 |
| **排气系统** | 收油、换挡与断油时的回火及连发爆裂声，并伴随尾喉喷火。四缸、六缸与 V8 各有专属回火特性。 |
| **弹射起步回火** | 停车状态下同时按住手刹、刹车与油门时触发连续快射回火。 |
| **降档补油** | 可选的降档补油轰油音效。默认关闭，可在菜单中手动开启。 |
| **交通车辆** | 周围装有对应排气的交通车辆同样会发出回火声。 |

![弹射起步火焰侧面视角](images/2-flames-side.jpg)

## 各部件作用

![各部件作用及不同引擎升级等级下的回火力度与火焰尺寸](images/7-parts.jpg)

Redline 会实时读取当前车辆安装的改装件。更改改装，声浪随之变化。

| 改装部件 | 带来的变化 |
|---|---|
| **顶级排气（列表最后一项）** | 启用排气回火、火焰，以及支持车型的降档补油轰油。**未安装顶级排气时，上述效果均不会触发。** |
| **其他排气** | 改变许多车型的引擎音色。 |
| **引擎升级** | 决定排气回火的冲击力度与火焰大小。 |
| **涡轮增压** | 增加涡轮起压、哨音、泄压阀声与松油颤音。 |
| **机械增压或引擎盖鼓风机** | 增加机械增压啸叫。 |

### 引擎升级等级对照

| 等级 | 回火力度 | 火焰尺寸 | 断油回火 |
|---|---|---|---|
| 原厂（Stock） | 55% | 小 | 单发回火 |
| 1 级 | 65% | 小 | 单发回火 |
| 2 级 | 80% | **开始出现大型排气火焰** | **完整连发** |
| 3 级 | 90% | 更大 | 完整连发 |
| 4 级 | 100% | **最大** | 完整连发 |

> **完整体验搭配：** 顶级排气 + 4 级引擎升级 + 涡轮增压或机械增压。

![打开发动机盖后的引擎舱](images/4-engine-bay.jpg)

## 如何触发效果

![如何触发效果：同时按住刹车、手刹与油门以触发弹射起步回火](images/8-how-to.jpg)

请先安装**顶级排气**。涡轮松油颤音仅需安装涡轮增压。

| 想要的效果 | 操作方式 |
|---|---|
| **收油回火** | 拉高转速后松开油门。 |
| **弹射起步回火** | 停车，同时按住手刹、刹车与油门。 |
| **自由轰油拉转** | 按住手刹与油门（不踩刹车）。 |
| **大型排气火焰** | 引擎 2 级或以上，激烈驾驶数秒后完全松开油门。 |
| **断油连发回火** | 踩住油门维持在断油转速区间。 |
| **降档补油轰油** | 在菜单中开启**降档补油轰油**，然后高速减速让车辆自动降档。 |
| **涡轮松油颤音** | 建立增压压力后松开油门。驾驶 Annis Elegy 时，可分别体验轻柔收油、急松油门与带压换挡的不同声浪。 |

手刹按键在键盘上为 **Space**，在手柄上为 **A** / **Cross**。回火之间特意留有间隔，因此并非每次收油都会触发。

![黑色 G35 车尾怠速](images/6-g35.jpg)

## 安装

[**下载 Redline Manager 1.0.7（Windows x64）**](https://github.com/ywsav/redline-suite/releases/download/v1.1.2/Redline-Manager-1.0.7.exe)（可选，未签名，需要 .NET Framework 4.8）。它会自动从本仓库下载 Redline、校验每个文件、先做备份并保留你的设置。VISE 需单独安装。Manager 1.0.4 及更新版本支持在线自更新，更早版本不兼容当前版本。

> **关于管理器界面语言：** `Redline-Manager-1.0.7.exe` 为官方发布的独立 Windows 程序（仓库内不含源码），其界面按钮为英文。下面标注了常用按钮的中文说明。

**已经在使用 Manager 1.0.4、1.0.5 或 1.0.6？** 关闭游戏，选择你的游戏目录，点击 **Check for updates**（检查更新），再点击 **Update & restart**（更新并重启）。管理器会先完成自身更新，再更新 Redline 文件。请将管理器放在下载或文档等常规目录中，以便正常替换自身。

- **Check for updates**：检查新版本
- **Update & restart**：更新并重启管理器
- **Help & logs**：帮助与日志（可保存本地问题报告、另存可选 Phone Unlock，或开启 `VISE + Ctrl+F7` 快捷菜单）

### 手动下载

[**下载 Redline 1.1.2 · 完整安装包**](https://github.com/ywsav/redline-suite/releases/download/v1.1.2/Redline-1.1.2-FULL.zip)（1.22 GB）：适用于首次安装、旧版本升级、音频缺失或不确定当前环境状态的情况，包含全部历史更新。

[**从完整版 1.1.1 更新**](https://github.com/ywsav/redline-suite/releases/download/v1.1.2/Redline-1.1.2-UPDATE-from-1.1.1.zip)（6.8 MB）：仅适用于已完整安装且未改动的 1.1.1 环境，不会覆盖 `Spool.ini`。

**可选 M4 与 Charger 测试声浪包：** [点击下载](https://github.com/ywsav/redline-suite/releases/download/v1.1.2/Redline-1.1.2-OPTIONAL-M4-Charger.zip)（9.9 MB）。大多数玩家无需安装。该可选包是一套测试声浪配置，面向将 Cypher 替换为 BMW M4 G82 的玩家（安装后会改变所有 Cypher 的声浪）。如需体验，请先安装标准版 1.1.2，再按该压缩包内的 README 操作。

**标准安装请二选一。** 请至少预留约 1.5 GB 可用空间，另加下载包与备份所需空间。需另行准备 GTA VI Build 1.0.2.1（离线故事模式）与 VISE。GitHub 自动生成的源代码压缩包不包含音频库。

### 安装步骤

1. 关闭游戏并备份现有的 Redline 文件。
2. 通过最新 `vise.log` 确认正在使用的运行器目录（LMB 通常为 `bin` 文件夹）。
3. 使用管理器选择该目录，或直接将压缩包中的 `scripts` 与 `plugins` 文件夹复制到该目录，选择合并文件夹并替换旧版 Redline 文件。如果你修改过 `plugins/Spool.ini`，请保留自定义版本。
4. 启动游戏，打开手机主屏 / **应用（Apps）** 中的 **Redline 音频**、**暂停菜单 > VISE Plugins > Redline Suite** 或 **VISE > 扩展与自定义菜单 > Redline 套件**。恢复游戏即可保存设置。
5. 检查最新 `vise.log`，确认出现 **Suite 1.1.2 ready**、**EngineToneMotion** 就绪以及 **Spool** 已加载。

历史版本变更请参阅 [更新日志](CHANGELOG.md) 与 [Releases 页面](https://github.com/ywsav/redline-suite/releases)。

## 兼容性与已知问题

- **已在 VODKA Continued 上测试。** 其他运行器尚未在当前版本上完整测试。
- 手机端应用需要支持手机应用接口的 VISE 版本；若未显示，暂停菜单与 VISE 扩展菜单同样提供完全一致的设置。
- 若游戏未能返回可用的排气管锚点，大型排气火焰仍可能偶发漏喷。
- **149 款配置并不代表 149 段全新录音。** 部分车型共享录音或使用相近供体音源。柴油车、摩托车、ATV 与部分豪华车型的匹配度相对近似。
- **氮气特效**目前处于实验阶段。路人与交通互动反应取决于周围行人与车辆的当前状态。
- 游戏原版引擎声音仍会在底层播放。部分 LMB 玩家反馈引擎声音失真，本次更新不保证已修复该问题。
- `VISE Plugins` 共享列表可能会忽略手柄输入。请在该列表中使用键盘方向键、Enter 与 Esc。
- **Annis Elegy（Skyline）声浪处于实验阶段且仍在打磨中。** 欢迎到 [Discord](https://discord.gg/Pkmt8JjHfd) 反馈听感问题。
- 当 Phoenix 安装侧排气管时，大型排气火焰仍可能从车尾喷出。
- 请勿在同一辆车上同时运行其他引擎或排气模组。
- 本发布版仅面向 Windows，暂不提供原生 Linux 版本。

## 菜单与手机应用说明

打开游戏手机上的 **Redline 音频**、**暂停菜单 > VISE Plugins > Redline Suite** 或 **VISE > 扩展与自定义菜单 > Redline 套件**。三个入口共享同一套已保存设置；手机与暂停菜单入口均无需按 `Insert`。

在部分手柄上，共享的 `VISE Plugins` 列表可能无法响应方向、确认或返回键，请在该列表中使用键盘方向键、Enter 和 Esc。进入 Redline 套件菜单或手机应用后，可使用十字键或左摇杆移动、Cross/A 确认、Circle/B 返回（手机应用内按 L1/R1 或 Q/E 可快速切换分类）。恢复游戏即可保存更改。

**降档补油轰油**与**电车进气声**默认关闭。当检测到 KZIOX 时，自动模式可暂挂重叠效果。所有入口都会保留你的全部自定义设置。

菜单按以下 7 个分组组织：**音量控制（音量混音）**、**引擎与换挡**、**回火与排气**、**火焰与热效**、**涡轮与机增（强制进气）**、**街头互动**、**兼容性与重置（偏好与重置）**。

| 回火与排气 | 引擎与换挡 | 涡轮与机增 |
|---|---|---|
| 弹射起步回火 | 降档补油轰油 | 涡轮哨音与起压 |
| 收油回火与偏时点火 | 引擎运转声浪 | 泄压阀声 |
| 换挡回火 | 引擎启动声浪 | 涡轮松油颤音 |
| 断油回火 | 收油与换挡声浪细节 | 机械增压啸叫 |
| 排气低频咕噜声 | 电机声浪 | |
| 排气火焰 | 电车进气声 | |
| 排气高温红热 | | |
| 高温排气烟雾 | | |
| 大型排气火焰 | | |
| 交通车辆回火 | | |

| 街头互动与风格 | 选项与兼容性 |
|---|---|
| 驾驶模式 | 街道 / 静音 / 赛道 / 展示 |
| 引擎风格 | 自动 / 巡航 / 运动 |
| 火焰颜色与火焰大小 | 随车匹配或 6 种颜色，4 档大小 |
| 路人反应 / 轰油门互动 / 触发停放车辆警报 | 开或关（轰油门互动与触发停放车辆警报需处于**展示**模式） |
| 氮气特效 / 室内声学反射 / 附加车辆自动匹配 | 开或关 |
| 噪音警告 / 警告后一星通缉 / 连续喷火点燃行人 | 开或关 |
| 兼容性与重置 | 总开关、**界面语言**（自动 / English / 简体中文）、**恢复默认设置** |

如果更喜欢快捷键，可在 Redline Manager 的 **Help & logs** 中选择 **VISE + Ctrl+F7** 并重启游戏。

## 音量控制

打开手机上的 **Redline 音频** 或 **暂停菜单 > VISE Plugins > Redline Suite**，使用左右方向键以 10% 为步进调整音量（暂停面板中按确认键可将当前项重置为 100%）。在 **VISE > 扩展与自定义菜单 > Redline 套件** 中，反复选中音量项即可循环切换百分比。恢复游戏即可听到变化。

觉得车太吵？可以先将**引擎与启动**调至 **80%**。**降档补油**需先手动开启后才能听到声音。

![夜间停放的蓝色敞篷跑车](images/5-carrera.jpg)

## 多语言支持（i18n）

Redline 现已内置可扩展的多语言框架（默认包含 **English** 与 **简体中文**）：

- **自动检测：** 在默认的**自动**模式下，会依次检测 VISE 界面语言（`plugins/vise-menu-settings.json`）与游戏语言（`LOCALIZATION::GET_CURRENT_LANGUAGE`），未匹配时自动回退至 **English**。
- **游戏内实时切换：** 进入手机应用 **偏好与重置 > 界面语言** 或菜单 **兼容性与重置 > 界面语言**，可在 **自动 / English / 简体中文** 之间实时切换，无需重启游戏。切换结果会持久化保存，并同步更新手机应用、扩展菜单及 `Overrun.luau` 通知语言。
- **1.1.2 已知边界说明：** 当前随 1.1.2 发布的预编译 `plugins/Spool.asi` 对应的 Pause 面板与 `Ctrl+F7` 快捷菜单界面仍为英文，待上游将 1.1.x 的 C++ 源码合入 `src/` 后即可一并支持原生简体中文渲染；在此期间，手机上的 **Redline 音频** 应用、**VISE > 扩展与自定义菜单 > Redline 套件** 以及所有游戏内通知在 1.1.2 下均已完整中文化。
- **如何贡献新语言：** 在 `scripts/lib/redline_i18n.luau`（或 `scripts/lib/redline_locales/<语言代码>.luau`）以及 `src/redline_i18n.hpp` 中新增语言表，缺失条目会自动回退到英文，不会影响原功能。

## 引擎声浪配置

每款配置均基于真实发动机建模，许多车型现已使用经授权编辑的实车录音（详见[音频素材鸣谢](#音频素材鸣谢)）。部分车型共享录音或使用相近匹配。本模组与任何汽车制造商均无关联。

<details>
<summary><b>查看全部 149 款引擎配置</b></summary>

300C 5.7 · 442 400 · 718 Cayman S · A7 55 TFSI · Accord J35 · AE86 4A-GE · Aristo V300 · Aventador SV · Baja 1600 · Bronco 2.7 · Bronco 302 · Buggy 1600 · C10 350 · C20 454 · C7 Stingray · C8 · California 4.3 · Camry 3.0 1MZ-FE · Caravan 3.6 · Carrera 3.2 · Carrera S · Challenger 440 · Charger 392 · Charger RT 5.7 · Chevelle 350 · Civic Type R · Comet 170 · Continental 430 · Continental GT W12 · Cougar 289 · Crew Chief 3.6 · Crown Victoria 272 · Crown Victoria 4.6 · Crown Victoria 98 · CRX Si 1.5 · CTS-V · Cullinan · Cummins 5.9 CR · Cummins 6.7 · Dawn V12 · Daytona Coupe 289 · Demon · Deuce flathead · Diablo 5.7 · Divo W16 · Durango 5.9 · Durango SRT 392 · E63 AMG W212 · E63 S · Eclipse GS-T · Eclipse GT 6G75 · Econoline 5.4 · El Camino 350 · Eldorado 390 · Eldorado 425 · Escalade ESV · Expedition 3.5 · Explorer Sport 3.5 · Explorer XLT 4.0 · Express 5.7 · Express 6.0 · F100 Y-block 272 · F150 Raptor 3.5 · F250 390 FE · F250 6.7 · F512 M · F650 6.7 · Firebird 400 · Fleetwood HT4100 · FR36 · G63 AMG · GLS 550 · H1 6.2 diesel · Hilux 22R · Huracan · Impala 305 · Impala SS LT1 · IS300 2JZ-GE · Javelin 401 · Jetta 1.4 TSI · K10 350 · Kingswood 400 · M2 · M3 E30 S14 · M6 S85 · Macan Turbo 2.9 · Malibu 305 · Mark VIII 4.6 · Maxi 360 · McLaren Senna · Mercury flathead · Mustang 289 · Mustang Baja 289 · Mustang GT · Mustang GT S197 · Navigator L · Ninja ZX10R · Nova 350 · Panigale V4 · Patrol TB42 · Power Stroke 6.7 · Q45 VK45DE · R nineT boxer · R32 GT-R · Ram 1500 HEMI · Ram 5.9 · Ram 5.9 12V · Ranchero 351C · Range Rover P530 · Range Rover Sport 5.0 · Ranger 2.3 · Raptor 700 · RAV4 2.5 · RC F · Reatta 3800 · Regal 2.0T · Riviera 425 · Road King 107 · RS3 · RS5 · S10 2.8 · Scrambler 258 · Seville STS 4.6 · SF90 Stradale · Silverado 5.3 · Skylark 3300 · Sonic 1.4T · Southwind 454 · Sport Trac 4.6 · Sting Ray 327 · Stratus 2.7 · Suburban 5.3 · Suburban LTZ · SVT Cobra R · Taurus 3.5 · Tradesman 318 · Trans Am 305 · Transit 3.5 EB · Transit 3.7 · Tundra 5.7 · Urus · Viper · WR450F · Wrangler JK · X5 M · XE SV Project 8 · YZ450F · Zerouno V10 · ZL1

</details>

## 常见问题排查

| 问题现象 | 解决办法 |
|---|---|
| 大多数车辆没有自定义声浪 | 如使用的是 1.1.0，请先升级（其音频插件在部分 CPU 上可能启动失败）；否则请将 `Redline-1.1.2-FULL.zip` 直接安装到你当前正在使用的运行器目录中。 |
| 菜单中找不到 Redline | 确认 `Redline.luau` 直接位于 `scripts` 文件夹内（不要多套一层目录），且复制到了你实际启动游戏的运行器目录。 |
| Redline 窗口卡在屏幕上，或按 Insert 导致游戏崩溃 | 替换旧版 Redline 文件，并改用暂停菜单或手机应用入口进入。 |
| 手柄在 `VISE Plugins` 列表中无响应 | 在该列表中使用键盘方向键、Enter 和 Esc；进入 Redline 套件菜单后可使用十字键或左摇杆。 |
| 设置没有保存 | 修改设置后请恢复游戏（退出暂停菜单）。 |
| 没有回火或火焰 | 请安装**顶级排气**（改装列表中的最后一项）。**大型排气火焰**还需要引擎升级达到 2 级或以上。 |
| 弹射起步回火突然不触发了 | 1.1.0 调整了操作方式：停车后需同时按住手刹、**刹车**与油门。 |
| 手机上看不到 Redline 音频应用 | 请在手机的 **应用（Apps）** 列表中查找；若手机已装满应用且无法翻页，可在 Manager > Help & logs 中查看 Phone Unlock。暂停菜单也始终提供完全相同的设置。 |
| 没有降档补油 | 该功能默认关闭。请在菜单中开启**降档补油轰油**。 |
| 声音重复或杂乱 | 检查是否存在重复安装。若同时安装了其他排气模组，请尝试共享兼容模式。LMB 失真问题仍在排查中。 |
| 加载的仍是旧版本 | 查看 `vise.log` 第一行确认当前生效的运行器目录，并替换其中的两个 Redline 文件夹（`scripts` 与 `plugins`）。 |

### 反馈 Bug

如果引擎声浪听起来失真，请对比同一辆车在关闭与开启**引擎运转声浪**时的表现。分享日志前请隐藏个人路径信息。在 [Discord](https://discord.gg/Pkmt8JjHfd) 发帖时，请附上你的运行器名称与版本、VISE 版本、车型与改装件，以及 `vise.log`。**请务必在下次启动游戏前复制保存 `vise.log`**，因为每次启动都会覆盖该文件。如果是音频问题，附带一段简短视频会非常有帮助。

### 注意事项

- 全新的 Annis Elegy 涡轮声浪已在 VODKA Continued 游戏内实测验证，1.1.2 的其余改动主要通过离线验证；其他运行器暂未在该版本下完整测试。
- **请先备份。** 保留一份旧版 Redline 文件的副本以便随时回滚。
- **已知问题：** 当 Phoenix 安装侧排气管时，大型排气火焰仍可能从车尾喷出。

## 常见问答

**为什么完全没有回火？** 请安装该车型在改装店排气列表中的最后一项（顶级排气）。更低等级的排气不会触发回火。

**我的车原厂就带涡轮，为什么听不到涡轮声？** 请安装涡轮改装件，或者打开 `plugins\Spool.ini` 并设置 `FactoryCars = 1`。

**我只想要其中一部分功能。** 在菜单或手机应用中关闭不需要的开关即可。

**会改变车辆速度或操控手感吗？** 不会，本模组仅包含声浪与排气视觉效果。

**会掉帧吗？** 模组已尽量轻量化设计，但并非零开销。当帧率下降时，火焰尺寸会自动缩减以减轻负载。

**如何卸载？** 关闭游戏后，删除以下文件与文件夹：
- `scripts\Redline.luau`、`scripts\EngineTone.luau`、`scripts\Overrun.luau`
- `scripts\lib\redline_i18n.luau`（如已安装多语言文件）
- `scripts\EngineToneAudio` 与 `scripts\OverrunAudio`
- `plugins\EngineToneMotion.asi`、`plugins\Spool.asi`、`plugins\Spool.ini`

## 加入 Discord

**https://discord.gg/Pkmt8JjHfd**

获取帮助、反馈 Bug、提交车型需求，并关注 Redline 及作者其他模组的最新进展。

## 音频素材鸣谢

这些声浪背后的录音版权归各自原作者所有，不属于 Redline。经授权用于本模组，由 Redline 进行剪辑、混音与面向 GTA VI 的适配调校。

- **KCMIR0**，RB26DETT：Annis Elegy
- **RV SOUND**，以及原版 Charger Redeye 与 C63 AMG 声浪包作者
- **RevoluSound Team（RST）**：用于多款车型的声浪包，以及 Annis Elegy 涡轮阀门音效
- **Sash**：用于多款车型的声浪包
- **No Hesi**：用于多款车型的声浪包
- **OFLU**：GK Spec R34 音源库
- **Dark Horse、GM Camaro 及 Challenger Demon 声浪包作者**

如需获取原始音源请直接联系对应原作者。Redline 的许可协议不涵盖上述录音。如果你的作品被收录但未署名，请在 [Discord](https://discord.gg/Pkmt8JjHfd) 联系作者补齐署名。

## 致谢与许可

**作者：ywsav (Aries)。** 版权所有 (c) 2026，保留所有权利。允许免费游玩，也允许在注明出处的前提下用于视频展示。未经许可，请勿重新上传、复用其文件或发布修改版本。详见 [LICENSE](LICENSE)。

可选 Phone Unlock 组件由 [Kingy420](https://www.youtube.com/@officialkingyy) 制作，按其 MIT 许可协议原样收录。

制作过程中借助了 AI 工具。`SHA256SUMS.txt` 列出了官方压缩包内每个文件的哈希指纹；如果未改动的文件校验不一致，请重新下载一份干净副本。

本模组与 Rockstar Games 或 Take-Two Interactive 无任何关联，不包含任何游戏原始文件。
