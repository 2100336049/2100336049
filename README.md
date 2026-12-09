# DragonAssistant（DragonAssistant）

一个以语音为主要入口，支持自然语言交互、云端与本地模型、长期记忆、联网查询、日程管理和有限设备控制的 Android 个人智能管家。

> 当前版本：`1.2-DragonAssistant`（versionCode 13）
> 包名：Play 版 `com.dragonassistant.play`，第三方版 `com.dragonassistant.thirdparty`

## 0. 设计目标与技术优先级

**设计目标**：一个以语音为主要入口，支持自然语言交互、云端与本地模型、长期记忆、联网查询、日程管理和有限设备控制的 Android 个人智能管家。

**技术优先级**（自上而下，决定实现顺序）：

1. 对话引擎稳定。
2. 语音唤醒、识别和播报可靠。
3. 云端与本地模型切换正常。
4. 联网搜索和工具调用可靠。
5. 记忆与提醒能够长期运行。
6. 外部执行能力按需扩展。

**架构三原则**（现状映射详见 `docs/ARCHITECTURE.md`）：

1. ConversationEngine ≠ Agent：负责维护对话、理解上下文、协调能力，不做无限循环地规划与执行。
2. 工具调用必须有边界：天气=查询信息、提醒=创建提醒、打开应用=设备控制、复杂代码分析=专门的执行环境；不需要所有请求都经过 Agent Runtime。
3. 模型不直接拥有系统权限：模型提出调用意图 → ToolRouter 检查权限 → 工具执行；涉及敏感操作时由主人确认。

## 1. 功能概览

> **1.2 版本重点**：云端回合不再经本地模型整理/包装；DeepSeek 官方渠道走服务端联网搜索；回复被截断会自动续写/重写；天气补齐实况、今明、逐小时、AQI、紫外线、日出日落与生活提示；唤醒改为全屏压暗 + 手写「倾听中…」+ 音量光波；TTS 清洗、口语化、暂停/恢复；聊天内可改人设；声纹仅主人唤醒；模型选择持久化并由聊天/重试/后台唤醒共用。

- **对话**：多轮上下文、流式输出、停止生成、失败原因分类与自动降级；聊天框所选模型持久保存，聊天、重试、后台唤醒三处同权。
- **渠道池**：Pollinations / LLM7 免 Key 渠道默认关闭、可在「设置 → 联网渠道」显式启用；支持国内 OpenAI 兼容服务、测速、冷却与救急探测；选中 DeepSeek 官方时走服务端联网搜索，其他渠道/本地走客户端引擎竞速。
- **识图**：上传图片后优先由本地 ML Kit 图像标签 + OCR 提取内容（零额度），两者都提不出可用内容时才把图片交给云端视觉渠道兜底；不再提供生图服务。
- **语音**：关键词唤醒（守夜只对唤醒词敏感，不再长时间全量转写）、VAD、ASR、系统 TTS / Edge-TTS / GPT-SoVITS；唤醒后全屏压暗并显示底部手写风「倾听中…」与音量光波，听到的指令与白龙娘回应显示在浮层，念完自动收起；唤醒回应词可自定义，支持在线中文音色和本地 VITS / Matcha 离线语音包。
- **设备状态播报**：WiFi / 蓝牙 / 移动数据 / 飞行模式 / 充电状态变化时，白龙娘会用语音和通知栏提醒（如「白龙娘发现主人打开 WiFi 了，是流量不够了嘛？」）；默认开启，可在「设置 → 聊天行为」关闭或试听。
- **记忆**：长期记忆提取、去重、召回、导出 / 导入、清空。
- **设备控制**：无障碍、Shizuku、悬浮球；仅第三方版包含无障碍服务。
- **纯聊天主界面**：无底部导航栏，设置经聊天顶栏右上角 ⚙ 设置键单独进入；白龙娘立绘、傲娇语气与萝莉音保留，工具白名单开放搜索 / 天气 / 定位 / 文档 / 应用与设备控制 / 微信 / 打车 / 闹钟 / 人设修改（生图已移除）。
- **办公文档**：纯 Kotlin 生成 DOCX / XLSX / PPTX，不依赖 Apache POI，聊天工具白名单内可直接调用。
- **本地能力**：sherpa-onnx 离线语音（含 KWS 关键词唤醒小模型，仅约 4.9 MB，随第三方版安装包内置）；llama.cpp 本地 LLM（仅 arm64-v8a，第三方版默认本地优先：Qwen3-0.6B 模型随安装包内置、首启自动解包，删除后的重建途径可从 ModelScope / Hugging Face 下载，均支持离线对话）；识图由本地 ML Kit 标签 + OCR 优先、云端视觉兜底。
- **隐私**：不内置任何 API Key、代理或镜像；渠道 Key 经 Android Keystore 加密后保存，加密失败时拒绝保存而不是回退明文。

## 2. 变体差异

| 能力 | Play 版 | 第三方版 |
| --- | :---: | :---: |
| Google Play 分发 | ✅ | ❌ |
| 无障碍服务 / 设备控制 | ❌ | ✅ |
| `MANAGE_EXTERNAL_STORAGE` | ❌ | ✅ |
| Shizuku | ✅ | ✅ |
| 悬浮球 | ✅ | ✅ |
| 离线唤醒（KWS 关键词唤醒）/ 离线语音识别 / 本地语音包 | ❌（sherpa 占位实现） | ✅（KWS 模型随包内置） |
| 本地 LLM | 关闭（不显示入口） | ✅ 内置 Qwen3-0.6B 模型，默认本地优先 |
| 识图（本地 ML Kit 标签 + OCR） | ✅ | ✅ |
| 包名后缀 | `.play` | `.thirdparty` |

Play 版不声明无障碍服务，也不声明 `MANAGE_EXTERNAL_STORAGE`；特殊权限与定位用途需在 Play Console 单独申报。

## 3. 构建环境

| 项目 | 要求 |
| --- | --- |
| JDK | 17 |
| Android SDK | compileSdk / targetSdk 36 |
| Gradle | 使用仓库自带 wrapper（9.5.0，华为云镜像；9.6+ 与 AGP 8.x 不兼容） |
| Android Gradle Plugin | 8.13.0 |
| Kotlin | 2.0.21 |
| minSdk | 26（Android 8.0） |
| ABI | 当前默认只出 arm64-v8a（真机唯一目标架构）；项目完成后用 `-PdragonAbis=arm64-v8a,armeabi-v7a,x86_64` 恢复多架构 + universal APK |
| 本地 LLM 原生库 | 已提供预编译 `app/src/thirdParty/jniLibs/arm64-v8a/libllama_bridge.so`（仅第三方版打包）；重建时需要 NDK r27c（27.2.12479018）+ CMake 3.31.6 |

首次构建前确认 `local.properties` 中的 `sdk.dir` 指向本机 Android SDK。

```powershell
# Windows PowerShell（本机 JDK 在 E:\.jdks；其他机器按实际路径调整）
$env:JAVA_HOME="E:\.jdks\jdk-17.0.20.1+1"
$env:PATH="$env:JAVA_HOME\bin;C:\Windows\system32;C:\Windows;C:\Windows\System32\Wbem;C:\Windows\System32\WindowsPowerShell\v1.0"

# 单测（两个变体，脚本会规避 PATH 引号问题）
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\test_unit.ps1

# 可选：重建 arm64 本地 LLM 原生库（需要 NDK r27c + CMake 3.31.6）
.\scripts\build_native.ps1

# 可选：M1 真机验证（安装 debug 包、推送模型、跑加载/流式/取消用例）
.\scripts\verify_local_llm.ps1

# Release APK + AAB
.\gradlew.bat assemblePlayRelease assembleThirdPartyRelease bundlePlayRelease bundleThirdPartyRelease

# 校验哈希、签名、16 KB 对齐、版本
.\scripts\verify_release.ps1
```

Release 签名从根目录 `keystore.properties` 或环境变量读取：

```properties
storeFile=dragon.keystore
storePassword=***
keyAlias=dragon
keyPassword=***
```

对应环境变量：`DRAGON_STORE_PASSWORD`、`DRAGON_KEY_ALIAS`、`DRAGON_KEY_PASSWORD`。不要把密钥库和密码提交到版本库。

## 4. 产物

`scripts/build_release.ps1` 会把产物复制到 `dist/`：

```
dist/
├── play/
│   ├── app-play-release.apk          # 仅含 arm64-v8a
│   └── app-play-release.aab
├── thirdParty/
│   └── ...（同上）
└── SHA256SUMS.txt
```

> 当前阶段只发 arm64-v8a（单架构不启用 ABI splits，文件名不带架构后缀）。
> 项目完成后再出其他架构：
> `.\scripts\build_release.ps1 -DragonAbis "arm64-v8a,armeabi-v7a,x86_64"`

## 5. 目录结构

```
app/src/main/java/com/dragonassistant/
├── core/          # 对话、渠道、语音、设备、办公文档、图片、本地推理等
├── data/          # Room 数据库与仓储（含长期记忆 data/memory/）
├── di/            # Hilt 模块
├── presentation/  # Activity、Compose 页面与设置页组件
├── service/       # 前台服务、唤醒、TTS 播放
└── ui/            # 悬浮球、通用组件与主题
app/src/thirdParty/ # 第三方版专属 Manifest、无障碍实现与 KWS 唤醒资产
app/src/main/cpp/   # llama.cpp JNI 桥（仅 arm64-v8a）
app/src/thirdParty/jniLibs/ # 第三方版专属 libllama_bridge.so，由 scripts/build_native.ps1 生成
docs/               # 审计、方案、真机测试与排障文档
scripts/            # 构建、模型下载与发布校验脚本
```

## 6. 测试与校验

- JVM 单测：两个变体各 **390 项、60 个测试类、0 失败**（2026-12-09 实跑）。
- 发布校验：`scripts/verify_release.ps1` 检查 SHA-256、APK/AAB 签名、16 KB 对齐、版本号。
- 结构 / 链路体检：`scripts/audit_and_repair.ps1` 自动检查 Markdown 围栏、旧控制台流程描述、live2d/1.7B 残留、文档引用路径、README §5 目录树、ARCHITECTURE §8 清单、控制台阶段串、内置模型 SHA 链、版本链与孤儿函数；可安全项自动修复（`-CheckOnly` 只读体检，`-SelfTest` 自检修复逻辑）。
- 真机回归清单：`docs/DEVICE_SMOKE_TEST.md`。
- 崩溃日志说明：`docs/CRASH_LOG_GUIDE.md`。

## 7. 已知限制

- DeepSeek 服务端联网工具（`deepseek_web_search` / `deepseek_read_url`）只在 DeepSeek 官方 API 渠道启用；硅基流动、魔搭等第三方渠道里的 `deepseek-*` 模型不认这些工具，仍走客户端 `search_web`（或 DeepSeek Search API）。
- 本地 LLM 已完成 M1–M4：`thirdParty` 默认「本地优先」，内置档 Qwen3-0.6B-Q4_K_M（396,705,472 B，约 378 MiB，SHA-256 由注册表与资产链校验）已打包进安装包、首启自动解包，删除或校验失败后的重建途径可在「设置 → 本地模型」从 ModelScope（固定 revision 首选）或 Hugging Face（固定 commit 备用）下载，同样做 SHA-256 校验；设置页另提供 Qwen2.5-3B / Qwen3-4B 两个可下载增强档。支持云端优先 / 本地优先 / 仅本地三档策略与断点续传。模型未就绪时对话自动走云端并提示；首次进入聊天页仅在需要联网下载时提示一次引导；`play` 变体不显示入口、不打包本地 LLM 原生库与模型资产。组件下降级（低内存卸载、电量策略）与 8/12 GB 真机矩阵仍属 M5。
- 离线唤醒默认用 KWS 关键词引擎（内置约 4.9 MB 小模型，只对唤醒词敏感、不做全量转写，常驻监听更省电）；在设置里新增 KWS 词表之外的唤醒词时，守夜自动回退全量 ASR 转写（支持任意自定义词，但常驻监听更耗电）。KWS 模型仅支持中文词，词表当前策展为默认四个唤醒词（白龙白龙 / 白龙 / 嘿白龙 / 小白）。
- 本地语音包不随 APK 分发：需要在「设置 → 语音包 → 本地语音包」导入 sherpa-onnx VITS / Matcha 模型；语音包版权与许可由发布者决定，DataBaker 等数据集模型可能仅限非商业使用。
- 识图优先本地 ML Kit 标签 + OCR，两者都无结果时才走云端视觉渠道；生图功能已移除，不再规划离线生图。
- Play Console 的悬浮窗、电池优化、定位权限申报需人工完成。
- 已补 `LocalLlmM1Test` 仪器测试（需要 arm64 设备与本地模型，缺失时 skip）；Compose UI 测试仍待补。
- 免费渠道受上游限流影响，失败时请查看应用内错误提示或切换渠道。

## 8. 隐私与安全

- 渠道 Key 使用 Android Keystore + AES/GCM 加密；加密失败时拒绝保存，不回退明文。
- 应用声明 `allowBackup=false`，备份规则显式排除偏好、数据库、文件和外部存储。
- 聊天记录、长期记忆仅保存在应用私有目录，可在设置页清空或导出。
- 详细说明见 `PRIVACY.md`。

## 9. 许可

本项目采用「保留所有权利」许可，详见 `LICENSE`。第三方组件与资产许可见 `THIRD_PARTY_NOTICES.md`。

## 10. 相关文档

- `CHANGELOG.md`：版本变更
- `docs/CURRENT_STATUS_20261209.md`：**当前版本唯一状态总览**（构建、测试、已验证项与已知限制）
- `docs/CHANGELOG_20261208_SESSION.md`：2026-12-07~09 会话的完整修改明细（云端路由 / 思考 / 工具 JSON 泄漏 / 唤醒浮层 / 人设修改）
- `PRIVACY.md`：隐私政策
- `docs/BUILD_AND_RELEASE.md`：构建、测试与发布流程
- `docs/ARCHITECTURE.md`：当前架构与组件职责
- `docs/DEVICE_SMOKE_TEST.md`：真机冒烟测试（§11.23 为当前回归项）
- `docs/OFFLINE_MODEL_PLAN.md`：离线本地模型方案
- `docs/CRASH_LOG_GUIDE.md`：崩溃日志与排障
- 其余 `docs/*_20261*.md` 与 `docs/PROJECT_AUDIT_*`：历史快照，仅作追溯
