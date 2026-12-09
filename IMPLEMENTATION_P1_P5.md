> **历史快照**：本文记录当时的状态与结论，不再代表当前版本。
> 当前版本唯一状态总览见 [docs/CURRENT_STATUS_20261209.md](docs/CURRENT_STATUS_20261209.md)；最新修改明细见 `docs/CHANGELOG_20261208_SESSION.md` 与根目录 `CHANGELOG.md`。

# P1–P5 实施说明（分发隔离 / 路由 / 桥接 / 端侧优化 / 记忆召回）

本文件记录本轮按优先级落地的改动、验证方式与已知边界。

---

## 0. 先修工程结构问题（重要）

排查时项目曾有**两套源码树**：

- `app/src/main/java/…` —— `:app` 模块真正参与编译的目录；
- `src/main/java/…` —— 旧布局残留，**Gradle 并不编译它**（已整体迁移进
  `app/src/main/java`；`src/`、`src.archived/` 与迁移前备份
  `backup_app_src_20261103/` 均已于 2026-11-16 随历史源码备份清理删除）。

> 结论：只有 `app/src/` 是有效的，项目现在仅保留这一套源码树。

---

## P1. 用 Gradle flavor 物理隔离无障碍自动化

**目标**：play 变体合并清单中无障碍引用数量 = 0。

实现方式（不是 `android:enabled=false`，而是彻底不声明）：

| 内容 | 位置 |
| --- | --- |
| 无障碍服务实现 | `app/src/thirdParty/java/com/dragonassistant/core/control/DragonAccessibilityService.kt` |
| `<service>` 声明 | `app/src/thirdParty/AndroidManifest.xml` |
| `accessibility_service_config.xml` | `app/src/thirdParty/res/xml/` |
| 字符串 `accessibility_label` | `app/src/thirdParty/res/values/strings.xml` |
| 与 main 的唯一接口 | `app/src/main/java/com/dragonassistant/core/control/AccessibilityBridge.kt` |

`main` 侧只保留 `AccessibilityBridge`（不含任何 `android.accessibilityservice.*` 符号），
`DeviceController` 通过它调用按键 / 手势 / 截屏；play 变体下 controller 为 null，
直接返回「需要 thirdParty 变体」的明确提示，而不是静默失败。

构建任务（新增 flavor 后不再有 `assembleDebug`）：

```bash
./gradlew assemblePlayDebug          # 无无障碍通道
./gradlew assembleThirdPartyDebug    # 含无障碍通道
./gradlew assemblePlayRelease
./gradlew assembleThirdPartyRelease
```

验证 play 变体清单确实干净：

```bash
# 合并后的清单
find app/build/intermediates/merged_manifests -path "*play*" -name AndroidManifest.xml

# 应输出 0 行
grep -ci "accessibilityservice" \
  $(find app/build/intermediates/merged_manifests -path "*play*" -name AndroidManifest.xml)
```

---

## P2. FunctionGemma 270M 作为常驻工具分诊层

- `core/llm/FunctionGemmaToolRouter.kt`
  - 模型从 `assets/models/functiongemma_270m_int8.tflite` 解到 `filesDir` 后 mmap；
  - 线程数固定 2；输出元素超过 8M 直接放弃本地推理（防 OOM）；
  - **模型缺失时 `initialize()` 返回 false、`route()` 返回 failure**，
    调用方 `ConversationEngine` 用 `getOrElse { ToolRouteResult.NO_TOOL }` 回退到
    原有云端工具循环 —— 即「不装模型 = 旧行为」，不会崩溃也不会失去能力。
- `core/assistant/ToolCatalogue.kt`：只含名称/描述的轻量工具目录，
  供分诊使用（`ToolSpec` 带执行器，不便脱离引擎构造）。
- `ConversationEngine.runCloudTurn()`：先分诊，命中且 confidence>0.6 才缩小工具集，
  且始终保留 `search_web` 兜底，避免模型误判导致无法联网。

放模型后可用性自检：日志 `FunctionGemma 已加载 input=… output=…`。
未放模型时日志：`未找到可用的 FunctionGemma 模型，将走云端工具循环`。

> 边界：本层只做「分类 + 参数槽抽取」，不做复杂推理，符合端侧能力边界。

---

## P3. Termux 桥接升级为常驻回环 HTTP/WebSocket 服务

`core/termux/TermuxHttpService.kt`（`@AndroidEntryPoint` Service）：

- 仅绑定 `127.0.0.1:8765`；
- Bearer Token：首次启动生成 32 字节随机串，`SharedPreferences("dragon_termux_http")`
  持久化，比较用 `MessageDigest.isEqual`（常量时间）；
- `GET /health` → 200 + token 指纹（便于本机自测）；
- `GET /ws`（Upgrade）→ 需 `Authorization: Bearer <token>`，否则 401；
- 帧层自己实现：处理客户端 mask、分片长度 126/127、ping/pong、close；
- 出站负载上限 8KB 截断；30s 心跳；
- 窄状态机协议：`task_start{task_id,goal}` → `task_complete{task_id,completed_steps,screen_summary,suggested_tool}`，
  不再传截图或长上下文。

本机自测（Termux 内）：

```bash
curl -s http://127.0.0.1:8765/health
# {"ok":true,"token":"xxxxxx…xxxx"}
```

> 说明：`task_start` 目前只做一次工具分诊并回报建议工具；真实多步执行器
> 接进来时替换 `handleTaskStart` 即可（DTO 已定义在文件末尾）。

---

## P4. 端侧体验参数

`service/WakeUpService.kt`：

- `MAX_UTTERANCE_TOKENS = 1024`：超过即丢弃并重置解码状态；
- `COOLDOWN_MS = 2000`：唤醒后冷却窗口，防抖动重复唤醒；
- `THREADS_LOW_END = 1 / THREADS_DEFAULT = 2`：按 `ActivityManager.MemoryInfo`
  判定低端机（可用内存 < 1.5GB）；
- `USE_INT8_MODEL = true`：供真实 ASR 后端选择量化模型。

ASR 后端已抽象为 `AsrBackend`，默认 `NoopAsrBackend`（不产生文本 → 不误唤醒）。
接入 sherpa-onnx 的步骤写在文件头部注释里：取消 gradle 依赖注释 → 实现
`AsrBackend` → 在 `AsrBackends.create` 返回它。

> 这是刻意的取舍：把「未安装模型」从崩溃变成安全降级，避免低端机
> `UnsatisfiedLinkError`。INT8 模型文件与 runtime 都由用户按需提供。

---

## P5. 长期记忆向量召回

- `LongTermMemory` 新增 `embedding: ByteArray?`（384 维 float32 小端），
  DB 版本 2 → 3，`MIGRATION_2_3` 执行 `ALTER TABLE … ADD COLUMN embedding BLOB`。
- `data/memory/MemoryVectorSearch.kt`
  - `HashingEmbedding`：纯 Kotlin 特征哈希（字符 1/2/3-gram + 有符号桶 + L2 归一化），
    零依赖、零包体增长，对中文短句相似度明显优于关键词匹配；
  - `VectorMemorySearch.search()`：候选集线性扫描 + 余弦排序 + TopK + 相似度阈值；
  - `searchWithFallback()`：无向量数据时回退按权重取，保证「召回永远有东西」；
  - `backfillEmbeddings()`：`warmUp()` 时给历史记忆补算向量。
- 记忆写入点（设置页新增/编辑、引擎自动抽取）都会**即时生成向量**，
  避免「存进去但召回不到」。

> 升级路径：把 `EmbeddingProvider` 换成 ONNX / llama.cpp embedding 实现即可，
> DAO 与召回逻辑不用改。之所以没有直接上 `sqlite-vec`：它的 Android 原生包
> 体积与 ABI 兼容性风险偏高，且本项目记忆量级（数十~数百条）用线性扫描足够；
> 这是明确的工程取舍，不是能力缺失。

---

## 构建与验证状态（必须说明）

- **本机没有 JDK**（`JAVA_HOME` 为空，`java` 不在 PATH，也未找到 Android Studio JBR），
  因此本轮**无法执行 Gradle 编译**，改动均经过静态走查但未跑过编译器。
- 首次构建请先在装有 JDK 17 的机器上运行上面的 `assemble*Debug`，
  编译期若有报错，优先看 `app/src/main/java` 下本轮新增/改写的这 8 个文件：
  `FunctionGemmaToolRouter.kt`、`ToolCatalogue.kt`、`TermuxHttpService.kt`、
  `AccessibilityBridge.kt`、`MemoryVectorSearch.kt`、`LongTermMemoryDao.kt`、
  `DragonDatabase.kt`、`WakeUpService.kt`。

### 已知风险（下一轮处理）

1. **Apache POI 在 Android 上的运行时兼容性**：XSSF/XWPF 依赖 StAX
   （`javax.xml.stream`），Android 未内置，可能需要额外 `stax-api` + `aalto-xml`，
   或改用轻量 OOXML 生成方案。当前只保证依赖可解析，未做真机验证。
2. **llama.cpp HTP 路径对比测试**：属于需要真机（骁龙 8 系）+ 蓝牙功耗计的
   实验性任务，无法在无设备环境下完成，本轮不实施，避免给出未经验证的数字。
3. Termux 服务的生命周期：目前是普通 started service，App 退到后台可能被回收；
   若要常驻需改为前台服务并补 `FOREGROUND_SERVICE_DATA_SYNC` 权限与通知。
