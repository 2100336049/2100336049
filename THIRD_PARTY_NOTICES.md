# 第三方组件与资产说明

本项目包含以下第三方库、模型与美术资源。各组件的版权归其各自作者所有，
使用时须遵守对应许可证。本文件仅用于归属说明，不构成法律意见。

> 版本以 `gradle/libs.versions.toml`、`app/build.gradle.kts` 与 `app/libs/` 为准。
> 最终发布前建议对下表做一次依赖树复核。

## 1. 运行时依赖

| 组件 | 版本 | 许可证 | 用途 |
| --- | --- | --- | --- |
| AndroidX Core / Lifecycle / Activity / Navigation | 见版本目录 | Apache-2.0 | Android 基础组件 |
| Jetpack Compose（BOM） | 2024.11.00 | Apache-2.0 | UI |
| Material 3 | 随 Compose BOM | Apache-2.0 | UI |
| Hilt / Dagger | 2.52 | Apache-2.0 | 依赖注入 |
| Room | 2.6.1 | Apache-2.0 | 本地数据库 |
| DataStore Preferences | 1.1.1 | Apache-2.0 | 渠道与设置存储 |
| Kotlin / KotlinX Coroutines | 2.0.21 / 1.9.0 | Apache-2.0 | 语言与协程 |
| KotlinX Serialization | 1.7.3 | Apache-2.0 | JSON 序列化 |
| OkHttp / OkHttp SSE | 4.12.0 | Apache-2.0 | HTTP / 流式请求 |
| Okio | 随 OkHttp | Apache-2.0 | IO |
| Apache Commons Compress | 1.26.2 | Apache-2.0 | 本地语音包解压（.tar.bz2 / .tar.gz / .zip） |
| Jsoup | 1.18.1 | MIT | HTML 解析 |
| TensorFlow Lite | 2.14.0 | Apache-2.0 | 本地工具路由 |
| ML Kit 文本识别（中/英） | 16.0.1 / 16.0.0 | Google ML Kit Terms of Service | OCR |
| ONNX Runtime Android | 1.17.0 / 第三方版 1.19.0 | MIT | 离线语音 / 图片推理 |
| Shizuku API / Provider | 13.1.5 | Apache-2.0 | 无线调试特权调用 |
| sherpa-onnx（静态 AAR） | 1.13.5 | Apache-2.0 | 唤醒词 / VAD / ASR / 离线 TTS 运行时 |
| llama.cpp（静态链接进 `libllama_bridge.so`） | v0.9.0 | MIT | 本地 LLM 推理（仅 arm64-v8a；thirdParty 默认本地优先，Play 关闭） |
| JUnit 4 | 4.13.2 | EPL-1.0 | 单元测试 |
| JUnit Jupiter | 5.10.2 | EPL-2.0 | 单元测试 |
| AndroidX Test / Espresso | 1.2.1 / 3.6.1 | Apache-2.0 | 仪器测试（预留） |

## 2. 构建工具（不随 APK 分发）

| 组件 | 版本 | 许可证 |
| --- | --- | --- |
| Gradle Wrapper | 9.5.0（华为云镜像） | Apache-2.0 |
| Android Gradle Plugin | 8.13.0 | Apache-2.0 |
| Kotlin Compose Compiler Plugin | 2.0.21 | Apache-2.0 |
| KSP | 2.0.21-1.0.28 | Apache-2.0 |
| Android NDK（仅重建本地 LLM 原生库时需要） | r27c / 27.2.12479018 | Android NDK License |
| CMake / Ninja（仅重建本地 LLM 原生库时需要） | 3.31.6 / 1.12.1 | BSD-3-Clause / Apache-2.0 |

## 3. 模型与数据

| 资产 | 来源 | 许可证 | 状态 |
| --- | --- | --- | --- |
| sherpa-onnx 中文流式 ASR 模型（14M） | k2-fsa / sherpa-onnx | Apache-2.0 | 已随应用打包 |
| sherpa-onnx KWS 关键词唤醒模型（3.3M int8，wenetspeech） | pkufool / sherpa-onnx（ModelScope 固定 revision） | Apache-2.0 | 已随应用打包（`assets/sherpa_kws/`，约 4.9 MB，仅 thirdParty 变体） |
| Qwen3-0.6B-Instruct Q4_K_M | 阿里通义千问 | Apache-2.0 | 内置于 thirdParty 变体 APK（`assets/localmodels/`，首启自动解包），删除后可重新下载；Apache-2.0 允许本用途再分发 |
| 本地 TTS 语音包（VITS / Matcha） | 用户自行导入 | 由发布者决定，常见为非商业许可 | 不随 APK 内置，仅保存在本机 |
| 离线 Stable Diffusion ONNX | 规划中 | 按具体模型许可 | 未内置 |

本地 LLM 模型（Qwen3-0.6B）内置于 thirdParty 变体 APK（`assets/localmodels/`），
在设置页展示来源与许可；网络重新下载前同样展示来源与许可。
本地 TTS 语音包由用户从本地文件导入，应用不会自动下载或上传；导入界面对
版权与许可给出提示，例如 DataBaker 数据集训练的模型通常仅限非商业使用。

## 4. 服务与接口

应用默认连接 Pollinations、LLM7 等第三方 OpenAI 兼容网关，以及用户自行配置的
渠道。在线生图可选择 Pollinations（`image.pollinations.ai`）或 AI Horde
（`aihorde.net`）；两者均为免 Key 服务，画面描述会发送到对应服务。应用不内置
任何 API Key、代理或模型镜像。第三方服务的可用性、限流与数据处理规则由其各自
运营方决定，使用前请阅读对应服务条款与隐私政策。

## 5. 许可证全文

- Apache-2.0：https://www.apache.org/licenses/LICENSE-2.0
- MIT：https://opensource.org/licenses/MIT
- EPL-1.0：https://www.eclipse.org/legal/epl-v10.html
- EPL-2.0：https://www.eclipse.org/legal/epl-2.0/
- Google ML Kit：https://developers.google.com/ml-kit/terms

如发现遗漏或归属错误，请在本项目仓库提交 issue 或联系维护者更正。
