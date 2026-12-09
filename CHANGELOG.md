# 更新日志

## 1.2（versionCode 13）

- **1.2 收口：云端路由 / DeepSeek 服务端搜索 / 回复完整性 / 天气 / TTS / 人设 / 文档同步（2026-12-09，双变体单测 390 项全绿并重新打包）**：完整状态见 `docs/CURRENT_STATUS_20261209.md`。① **模型选择统一存档**：新增 `ModelChoiceStore`（`dragon_model_choice`），聊天、断点重试、后台 `WakeCommandExecutor` 共用 Auto / Cloud(channelId, model) / Local(modelId)；旧 `deepseek-chat` / `deepseek-reasoner` 在三处自动归一化为渠道当前主模型（默认 `deepseek-flash`）。显式云端覆盖 `LOCAL_ONLY` 并钉住渠道/模型，选云端后正文不再经本地模型整理或包装。② **DeepSeek 官方服务端搜索**：选中 DeepSeek 官方时启用 `deepseek_web_search` / `deepseek_read_url`，客户端预取与竞速跳过，不再出现「竞速胜出」资料抢占；用户选 `deepseek-v4-pro` 等具体模型不再被换回 flash；第三方渠道里的 `deepseek-*` 仍走客户端搜索。③ **回复完整性**：删除 `content.take(160)` 拼接；`finish_reason=length` 最多续写 2 次并累计正文，仍不完整时由同一云端模型基于完整资料重写；DeepSeek 档案 `max_tokens=8192`，思考与正文共享预算时不半句收尾。④ **思考与工具**：思考只进思考面板，语言约束为简体中文；`ToolCallTextFilter` 覆盖 `<tool_call>`、裸函数、裸 JSON、`<argkey>/<argvalue>` 四种形态，跨帧配平、流结束兜底丢弃，工具 JSON 不进正文也不被 TTS 朗读。⑤ **天气**：单城市输出实况、今明预报、逐小时、AQI/PM2.5/PM10、紫外线、日出日落、风/湿度/气压与生活提示；「哪里下雪 / 哪些地方下雨」改走 `search_web` 查真实地点，不套设备定位城市；天气链接放在回复正文下方，随回复入库、不生成独立气泡、不被 TTS 朗读。⑥ **唤醒与语音**：全屏压暗 + 底部手写风「倾听中…」+ 蓝紫音量光波；语音唤醒/聆听期间隐藏聊天输入栏；TTS 只读清洗后文本（去 URL/emoji/Markdown），单位/符号口语化、多音字修正、播放/暂停/恢复三态、长对话滚动摘要分段播报。⑦ **人设与模型入口**：新增 `update_persona` 工具（merge/replace/reset，持久化到角色 Skill），修复「改人设」被本地分类器当切换角色短路；模型 chip 固定在快捷条第一位，1080 宽屏完整可见，云端图标按具体模型显示。⑧ **本地模型下载源修复**：Qwen3-0.6B-Q4_K_M 仍为 396,705,472 B / SHA-256 `ac2d9771…`；ModelScope 主源固定 revision `6091bc85…`，Hugging Face 备用改为真正包含该文件的 `unsloth/Qwen3-0.6B-GGUF` 固定 commit `50968a44…`（原 `Qwen/Qwen3-0.6B-GGUF` 只有 Q8_0，Q4_K_M 会 404）。⑨ **验证与构建**：修复 `AndroidManifest.xml` 首行误插入 `6666666666    ` 的清单解析失败；`:app:testPlayDebugUnitTest` / `:app:testThirdPartyDebugUnitTest` 各 390 项 / 60 类 / 0 失败；`:app:assembleThirdPartyRelease` BUILD SUCCESSFUL（产物路径与 SHA-256 见状态文档）。⑩ **文档同步**：README / PRIVACY / CHANGELOG / BUILD_AND_RELEASE / ACCEPTANCE_STATUS / KNOWN_BUGS / FEATURE_BACKLOG / OFFLINE_MODEL_PLAN / DEVICE_SMOKE_TEST 全部对齐当前版本；带日期的会话/审计文档加历史快照标记并指向 `docs/CURRENT_STATUS_20261209.md`。

- **云端路由、思考面板、工具 JSON 泄漏与唤醒浮层（2026-12-08，编译通过，待装机复测）**：完整明细见 `docs/CHANGELOG_20261208_SESSION.md`。① **选云端就纯云端**：`useCloudThinkCompile` 与 `speakWithPersona` 在 `ModelChoice.Cloud` 时不再经本地模型整理/包装正文（真机日志已验证全程 `Cloud(deepseek, deepseek-flash)`、无 `LocalChatEngine` 打点）；`modelChoice` 持久化到 prefs，重启不再回 Auto。② **思考面板**：`collectingSink` 把云端 reasoning 增量转发给主 thinkingSink（天气路径不再丢思考）；新增【思考语言】约束思考区必须简体中文，不抄英文原文/原始 JSON。③ **工具调用 JSON 泄漏进正文并被 TTS 朗读**：`ToolCallTextFilter` 新增裸 JSON 识别（无 `<tool_call>` 标签的 `{"name":…,"arguments":…}`），跨帧括号配平扣住、带前置正文只吞 JSON、流结束残余兜底丢弃，只认已知工具名防误吞，并补 3 例回归单测。④ **唤醒浮层改版**（对齐用户截图）：顶部小卡片 → 全屏压暗氛围层，底部手写风「倾听中…」+ 三层蓝紫流动光波（`ListeningWaveView`，随麦克风音量起伏、静音呼吸）；语音聆听期间聊天输入栏整体隐藏。⑤ **天气入口**：不再生成「打开系统天气 App」独立气泡，改为回复正文下方蓝色链接提示（随回复入库、不进 TTS）。⑥ **聊天中修改人设**：新增 `update_persona` 工具（merge/replace/reset、去重上限、持久化到 Skill）；修复「人设换成 X」被本地分类器当切换角色而短路的问题，未匹配角色时继续走云端工具链。⑦ **本地模型/GPU**：内置模型登记 Qwen3-0.6B-Q4_K_M（396,705,472 B / 378 MiB，SHA-256 ac2d9771…），GPU/OpenCL 默认 OFF（真机 Vulkan/OpenCL 均不可用，CPU 兜底）。删除空目录 core/execution、core/image、presentation/components。

- **7 项 UI/系统增强（2026-11-30，源码完成）**：① **字体大小分类**：聊天（提问）字体与回复字体各自独立缩放（新增 chatFontScale/replyFontScale），设置页外观分组分别滑杆，BubbleRow 按角色应用。② **聊天气泡自定义**：新增气泡圆角（chatBubbleCorner）、内边距（chatBubblePadding）、回复气泡开关（replyBubbleEnabled），设置页聊天外观分组可调。③ **渠道诊断默认关闭免Key模型**：LLM7/Pollinations 出厂 enabled=false（诊断友好，避免免Key兜底掩盖真实渠道故障），用户需显式开启；同步测试断言。④ **刷新率绑定系统（可变）**：新增 refreshRateMode（auto 跟随系统可变 / 60/90/120/144），API31+ 反射调用 Window.setFrameRate（低版本安全退化），跟随系统时取 Display 支持的最大刷新率。⑤ **设置页自定义外观/主题**：新增 themeColorMode（跟随背景图提色 / 4 套预设：深青/樱粉/鎏金/海洋 / 系统默认），ThemePalette 手写下采样取主色生成 MaterialTheme 主色/表面/背景，设置页（MainActivity 覆盖层）继承同一主题并叠加主色渐变+按 textureIntensity 调整的细分网格纹理。⑥ **上下文引用修复**：DB v7 新增 serverToolCallsJson（含 signature）持久化，ChatContextBuilder 历史 assistant 原样回传 server_tool_calls + 附来源 URL，本地/云端下一轮都能引用上文查到的网页/资料。⑦ **源码细分**：从 ChatUiComponents 拆出 ChatFileUtils（decodeSampledBitmap/openLocalFile/mimeTypeFor），新增 ThemePalette 独立文件。全部双变体编译/单测通过。

- **DeepSeek 全家桶接入 + 推理等级按模型分级（2026-11-30，源码完成）**：① **DeepSeek Search API**：`WebSearchTool` 新增 `deepSeekSearchCandidate`（POST `/v1/tools/search`，Bearer 鉴权，复用已配 DeepSeek Key），默认 `search_api_base=https://api.deepseek.com`，与国内 HTML 引擎并发竞速、失败让位。② **可靠视觉兜底**：新建 `DeepSeekVisionTool`，本地 OCR + 标签提不出内容时用 `deepseek-flash` 把图片转成文字注入，仅本地模式不联网。③ **文档解析兜底（本地优先 + 云端仅帮忙）**：`AttachmentAnalyzer` 按扩展名路由——PDF/Word/PPT 本地无能力时新建 `DeepSeekFileTool.extractText()` 上传并按原格式转录成文字注入（不是 file_id 块，本地 Qwen3-4B 纯文本模型也能用），不强制渠道。④ **DeepSeek 思考模式按官方文档补齐**：工具调用轮次回传 `reasoning_content`（否则 400）、思考开启时去掉无效 `temperature`、显式 `thinking=enabled/disabled`（关闭时不再偷偷高思考拖慢）、`reasoning_effort` 按官方映射。⑤ **推理等级 4 档按模型分级**：新建 `ReasoningTierRegistry`（轻量/标准/深度/极限），每个模型声明最高档（DeepSeek→极限、o 系/旗舰→深度、qwen3→标准、其它→轻量），用户手选按模型/全局记住并被模型上限截断，映射成各厂商实际 effort；思考模式简化为「关闭/深度思考」两档（旧 AUTO 迁移为 ON）；聊天框新增推理等级 chip（仅云端模型显示，本地 GGUF 仍用独立 deep_thinking 开关）；新模型按 id 规则自动分档。单测新增 `ReasoningTierTest` 5 例，双变体编译/单测全绿。

- **会话连续性 + 原地重生成 + 自身知识注入 + SearXNG 移除（2026-11-30，源码完成）**：① **切应用返回不再误重试**：`retryRequest` 触发从 `onResume` 移到 `onCreate`——只有进程真正被杀/崩溃重启才重试未回答的问题，普通切应用只走 `onResume`，不再弹「上一条没回答完」提示、不再重复添加问题；修正 attempts 上限逻辑（`<=`→`<`、`>`→`>=`）避免无限重试。② **编辑提问 = 原地重新生成**：`sendChat` / `ConversationEngine.send` 新增 `reuseUserMessageId`——复用已有用户气泡与数据库消息，不再 add 新气泡、不再 `persistUser` 写重复记录；编辑场景传原消息 id、失败重试场景复用已恢复的用户气泡 id；编辑时若正在生成先 `stopGeneration()` 再重生成。③ **删除问答连回复一起删**：删用户提问时从 UI / 引擎内存 / 数据库三处连同紧随的回复（含思考/过程）一起移除，遇下一条 user 消息即停；**删历史问答不影响当前思考与生成**——只有删「当前正在生成的那一轮」才停思考/清断点。④ **让助手认识自己**：`ConversationEngine.SELF_KNOWLEDGE` 统一注入三处 system prompt（本地直答 / 云端工具链 / 本地编译整理）——讲清定位、架构（本地+云端混合、本地优先）、推理渠道（仅本地零联网 / 混合快答 / 搜索竞速、免Key失效即删）、功能与边界；并加输出长度例外——被问到自身问题时不受「2-4句、禁止长篇大论」限制，要分点完整回答。人格能力声明「生成图片」同步改为「识图（看图说话）」。⑤ **SearXNG 完全移除**：删 `WebSearchTool.configuredApiCandidate`、DI 注入、设置页结构化搜索 API 分区与公共实例列表、`SettingsScreenV2` 相关 state / 重置 / 传参，文档记载同步；搜索回归国内引擎（360/必应/百度）竞速。⑥ 文案修复：截图卡片「画好啦～」→「截图已保存：」；发布报告 320→400 token 与实际代码对齐。单测 / 双变体 Lint / Audit / 双变体编译全绿。

- **全链路耗时打点 + 云端按模型实时组参 + 免Key渠道失效即删 + 本地模型加载实时通知（2026-11-29，已打包校验）**：① **TIMELINE 打点**：新增 `TurnTimeline`（时钟可注入、纯 JVM 可测），`ConversationEngine.send` / `runCloudTurn`、`LocalChatEngine.run`、`ToolRouter.run` 全链路分段计时——send 打「意图分类 / 前置(天气定位改写)」，runCloudTurn 打「工具分诊 / 本地分支 / 云端预取 / 云端模型 / 产出」，本地轮打「load / firstToken / 总时长」，ToolRouter 打「roundN / tools / 成败与字符数」，每条链路出口打一行 `TIMELINE xxx=NNms total=NNms`（成功路径原本零日志），logcat 按 TAG 拉取即可定位 100 秒耗时大头；② **云端按模型具体参数实时组装**：新增 `FreeModelCatalog.profileFor(model)` 参数档案（temperature / maxTokens，按实测逐步补），`ToolRouter` 每次模型尝试实时读档案组装请求——tools / reasoning 裁剪、temperature、max_tokens、思考字段全部 per-model 即时生效，「不支持工具」的去 tools 重发也从首发 `modelReq` 派生保持参数一致，上游改目录下一轮即生效、绝不缓存旧值；③ **免Key渠道不可用整条删除（用户拍板：直接删，不换替补不等发版）**：新增 `FreeChannelHealth.shouldRemove`（纯逻辑：拉取失败/空名单绝不删，主备模型都不在官方名单才删，厂牌前缀/日期后缀宽松匹配防误杀）与 `ChannelHealthSweeper` 启动巡检——`warmUp` 时逐条拉官方 `/models` 实时对比，失效免Key渠道整条移除并经 `ChannelStore.notices` 广播 Toast；失败路径 `ToolRouter.healRetiredModel` 对免Key渠道同样直接删（抛出后渠道池自动换下一条渠道继续），有Key渠道保持拉名单挑替补写回；巡检遵守「仅本地」零联网与 `NetworkPolicy`，绝不违规联网；④ **本地模型加载 100% 实时同步 + 主动通知**：`LocalLlmEngine.loadState`（Idle/Loading/Loaded/Failed）全程 StateFlow 广播，主界面收集后 Toast「加载完成 / 加载失败」；模型文件下载/解包到 Ready、下载失败同样 Toast 通知；聊天框选本地模型即时回报真实状态（尚未就绪 / 文件就绪待加载 / 已在内存），显式选中未就绪模型不再静默换云端而是明确告知卡在哪、下一步做什么；`warmUp` 补上此前从未被调用的 `preload()`（可用内存 > 模型文件 +512MB 才预载，防启动 OOM），首条消息不再卡在加载上。单测新增 `TurnTimelineTest` 5 例、`FreeChannelHealthTest` 8 例、`FreeModelCatalogTest` 参数档案 1 例，双变体全绿。
- **聊天界面开关切换反馈（2026-11-27，已打包校验）**：聊天输入栏四个选项（深度思考 / 联网搜索 / 模型切换 / 语音通话）点击后都有明确 Toast 提示成功或失败——① 深度思考写入 `KEY_MODE` 后回读校验，失败回滚 OFF 并提示「设置未能保存」；② 联网搜索走 `persistToggle` 回读校验（写入后重读值比对），失败回滚并提示「切换失败：设置未能保存，请重试」；③ 模型切换三条路径（Auto / 云端某渠道 / 本地模型）统一走 `runSwitch`，云端切换附带渠道健康判断（不可用时明确告知「发送时会尝试恢复」），本地切换注明「未就绪时发送会明确提示」；④ 语音通话开启/结束均有成功或失败提示（原仅失败有提示）。实现为统一切换反馈：不加彩色状态条（用户明确不要），仅 Toast 成功/失败文案。
- **交互与稳定性补充**：① 发送图片改为「先附加、在聊天框输入问题后一起发」，不再把本地路径塞进提问正文；图片保存到持久化 `Pictures/dragon_images` 而非 cacheDir，点击可用 FileProvider 打开原图；② 生成中禁止再次发送（输入框/按钮/回车/IME 统一走 `submitInput` 忙判断）；③ 新增「记住 …」显式指令，直接写长期记忆并回执，内容不加「主人：」前缀；④ 未回答的问题记录断点，重新进入 App 自动重试（最多 2 次）；⑤ 唤醒波纹改为圆形脉冲并居中到头像后，消除左上角方块；⑥ KWS 进入守夜前预热模型，避免冷启动丢词；⑦ 「仅本地」模式在网络策略层硬隔离，任何渠道都禁止联网；⑧ R8/Release 链路保持版本 13 / 1.1.11-bailong。
- **流式回复提前语音播报**：生成到约三分之一（≥80 字）后先把已生成内容在句读边界切开念出来，剩余增量通过 TTS 队列（`speakQueued` / `EXTRA_APPEND`）排队续播，不再等整段回复生成完才出声；普通朗读仍会清空队列并打断旧播放。
- **全量修复 + 跨 ROM 适配（源码完成，未装机）**：① 数据库 v6：`messages` 增加 `processText` / `sourceUrlsJson`，重启后查询过程与「来源 1/2/3」按钮可回放；② 「仅本地」模式彻底不联网——天气 API 不再发起、性格化跳过云端、思考溢出不再擅自改写用户的联网开关；设闹钟在此模式照常执行；③ 流式回调统一切回主线程写 Compose 状态；④ 消息编辑/删除同步引擎内存上下文；⑤ 唤醒卡片点击不再重复 reset 语音识别；⑥ 悬浮球 SHOW 广播接上真实调用；⑦ 悬浮球阶段条补上发送端（VisualFeedback）；⑧ 首启权限只申请一次；⑨ 外部 `skill_id` 真正切换角色；⑩ 摘要缓存并发安全 + 5 分钟节流，工具调用 JSON 完整转义，竞速取消隔离，天气缓存 10 分钟，TTS 清理与试听取消修复，模型空间检查落到真实目录；⑪ **跨 ROM 适配**：App 启动按多包名/LAUNCHER 兜底，系统设置页按厂商 component + 标准 action 逐个 `resolveActivity` 成功后启动，App 别名覆盖各 ROM 系统应用，前台场景识别扩展到微信/抖音/地图/音乐/浏览器等；⑫ 国内构建改为阿里云 Google 镜像优先，避免 `dl.google.com` 超时；⑬ 用 NDK r27c + CMake 3.31.6 重编 `libllama_bridge.so`（SHA256 `26c8b102…`），JNI 并发/结束符/滑动窗口修复真正进包。
- **全局审查修复（源码完成，未装机）**：① **P0** SSE 流式工具调用名恒为 `null`、累积在 `toolBuffer` 却从不转发——导致标准 OpenAI/DeepSeek SSE 渠道的所有工具（搜索/天气/文档/设备）失效，现按分块增量透传 `function.name`；② SSE 请求改用 `suspendCancellableCoroutine`，取消时立即关闭 EventSource，不再有旧流污染新回合；③ 取消不再被当成网络故障：`ToolRouter` / `ChannelPool` 的 `catch` 显式重抛 `CancellationException`，渠道池改 `SupervisorJob`；④ thirdParty 无障碍服务 `exported=false` 导致系统永远绑定不上、设备控制全失效，改为 `true`（仍由 `BIND_ACCESSIBILITY_SERVICE` 保护）；⑤ 唤醒提醒与悬浮球前台服务通知 ID 撞号（同为 `0x0503`），悬浮球改 `0x0506`；⑥ 关闭「回复语音播报」时唤醒卡片收不到回复，改为无条件回写卡片；⑦ 编辑弹窗移出 LazyColumn item，长会话中不再静默失效；⑧ 生成期间切换会话时卡片不再写进新会话；⑨ 自定义唤醒词不再被内置 KWS 词静默覆盖；⑩ JNI 滑动窗口改为「保留头 + 尾、丢弃中间旧对话」，不再从 BOS/system 提示词开始裁剪，并同步清空前缀缓存基线；⑪ 开机自启同时识别仅有 KWS 资产的安装包；⑫ 删除无接收方的 30 秒空心跳广播，清理游离波形 View 引用。
- **生图功能已彻底移除，改为识图（本地 ML Kit 标签 + OCR 优先，云端视觉兜底）**：删除 `generate_image` 工具注册与实现、生图设置分区与服务商/模型配置、意图分诊与人格文案中的所有生图分支，以及相关单测与文档描述；图片理解统一由附件解析链路提供（本地标签与 OCR 零额度优先，两者都提不出内容时才走云端视觉）。
- **截图问题修复与 ModelScope 渠道（源码完成，待打包装机）**：① 思考面板连续 `nullnull...`：源头 `StreamTextSanitizer.cleanReasoning` 反复剔除 null/None/undefined 字面量，注入资料同样先清洗，乱码过多直接标注「已丢弃，请勿据此编造」；② 思考用时 170 秒：本地思考改为按模型/问题/资料/温度自适应预算，简单问题不给长思考；③ 顶栏黑线：聊天页关闭 `DshTopBar` 底部分隔线；④ 唤醒卡片：波形固定高对比青色、加宽、降低 RMS 归一化分母，随真实人声跳动；⑤ 定位改为网络优先、GPS 兜底；⑥ 新增魔搭 ModelScope 渠道（默认 Qwen3.8-Flash-Next / 备用 GLM-4.7-Flash，需自备 Key）；⑦ 新增三种内置性格（小恶魔·夜 / 沉稳管家·岚 / 元气少女·星），人格文案同步分派。
- **新增三种内置性格（源码完成，未装机）**：内置角色包由 2 个扩到 5 个——白龙娘·傲娇、狐巫女·镜、小恶魔·夜（俏皮捉弄不越界）、沉稳管家·岚（冷静克制、先确认再动手）、元气少女·星（High 能、感叹号）。`PersonaPhrasing` 增加 MISCHIEF / COMPOSED / ENERGETIC 三套固定文案风格，工具阶段、开应用/设备动作、敏感操作确认全部按角色分派；单测补三种风格的文案断言与角色包数量断言。
- **P1/P2 与离线兜底（源码完成，未装机）**：ToolRouter 按模型能力优先选支持 tools 的模型；ContextManager 摘要缓存键改为会话 ID 并统一 trim 本地/云端；端侧语义历史检索（HashingEmbedding）注入；在线生图失败时用本地 Canvas 示意图兜底并标注「非 AI 生成」；前台应用场景感知（打开 ChatGPT/OpenAI 有专属回复）；聊天消息可删除/编辑；思考面板里的 null/None 按独立词清理；天气改为实时拉取。
- **悬浮窗 / 唤醒卡片冲突、试听连续性与天气入口（2026-11-26，源码已改，未装机）**：① 唤醒卡片弹出时先收起悬浮球，两个窗口不再同时弹出叠加；② `WakeCardTheme` 各深色主题提亮背景与状态/指令/回复文字对比度，边框与分隔线同步增强；③ 设置页主题 chip 不再显示 `🐲` emoji，统一为文字标签；卡片立绘解码失败时退级为汉字「龙」而非青龙 emoji；④ 语速/音调滑块改为**一次连续试听**：首次滑动启动一段多句播放，之后滑动只改配置、不打断当前句，下一句用新参数；⑤ 天气问答移除「在地图查看」卡片；「打开系统天气 App」只指向本机已安装的天气应用（`android-app://`），找不到就不显示，不再用网页冒充；⑥ 发热/CPU 与本地质量平衡：推理线程 6→4；本地联网轮按问题复杂度分层——简单资料总结非思考 + 320 token，复杂问题仍让 4B 用完整思考与输出预算；⑦ 启动预热：已配置用户开屏页等待核心服务预热完成后再进聊天界面（最多 10 秒，失败也放行），不再「秒进但功能不可用」；⑧ 本地模型加载超时 12 秒自动回云端，加载期间每 2 秒播报进度（`modelLoadTimeout` 标记供失败文案区分），显式选本地时不偷偷回云端；⑨ 云端模型不考虑 token 用量：取消输出长度上限以保证回答完整与思考质量，速度改由「发送即预取 + 引擎竞速 + 流式输出」保障；⑩ 本地思考硬预算：正文出现前最多 600 字思考，超出立即早退并复用本轮已查到的资料快速总结，不让用户卡在思考上；⑪ 「你好/在吗/几点」等问候与时间查询改走本地小抄零 token 秒回，不再送进 4B 改写；⑫ 本地提速与实时天气：4B n_ctx 30720→8192、深度思考输出 768→512、思考早退 600→300 字；天气用户提问时强制实时拉取（缓存 60 秒仅兜底）；⑮ 使用者体验收口：联系人权限弹窗（授权后续发）、温控自适应线程、工具/查询过程折叠面板、回答来源可点击、模型切换 Toast 提示；⑬ 搜索 RAG 平替链补齐：追问改写（「那明天呢」补成完整问题）→ 前 2 条落地页并发抓正文（Jsoup 去脚本/导航，只取 `<p>/<article>`，最多 1.5 秒，失败保留摘要）→ 关键词重排序 → 2000 字截断 → 控制字符过滤 → 注入时要求 `[1][2]` 标来源、资料不足直说；⑫ 基础能力系统补齐：日历/通讯录/拨号（按名字查联系人、打开拨号盘不直接拨出）、计时器/闹钟、定位、搜索、音乐/地图/视频/天气/时钟/计算器/浏览器/邮箱/文件/相机/备忘录/录音等常用类目，以及 20+ 个系统设置页（WLAN/蓝牙/定位/热点/VPN/打印/语言/账号/安全/生物识别/备份/输入法/投屏/开发者选项等），均为本地零 token 或系统 Intent；守夜改为 KWS 唤醒词优先、自定义词不在词表时退回内置低功耗词而不再常驻 ASR；思考面板追加「思考用时」。

- **P0–P3 阻断修复与全场景软件调用（2026-11-26，已重新打包，设备离线待装机）**：**P0**——① `StreamTextSanitizer` 在云端 SSE/非流式兜底与本地 `LocalLlmEngine.stream` 三处统一剃掉 C0 不可见控制字符，修复乱码 / Token 崩溃；② `ChannelStore`、`SecureKeyStore`、`Wire.kt` 全部 wire 模型、`Channel` 加 `@Keep` 防 R8 混淆；`network_security_config` 显式信任用户 CA，代理/VPN/自定义证书可用；③ 三处记忆写入（新增 / 编辑 / 备份导入）已确认全部走 `PiiRedactor.redact(...).sanitized`。**P1**——④ 搜索结果统一用 Jsoup 只取 `<p>/<article>` 正文、总量截到 2000 字，不再把裸链接丢给模型；⑤ FunctionGemma 增加规则硬关联（天气→get_weather、画图→generate_image 等），`set_alarm` 不参与本地分诊；⑥ 自定义头像入口此前已撤掉统一立绘，保持现状。**P2**——⑦ Qwen3-4B `n_ctx` 提到 30720（0.6B/3B 仍 4096），JNI 侧源码加入 Q8_0 KV 缓存 / Flash Attention / SWA（**本机缺 CMake，未重编 .so，需构建环境后生效**）；⑧ 长对话超过 10 轮异步生成 100 字滚动摘要（廉价云端 API，不阻塞本轮）；⑨ `WakeUpService` 补 `onTaskRemoved` + AlarmManager 重启闹钟，`ModelDownloadService` 已是前台服务且断点续传已具备。**P3**——⑩ `TermuxHttpService` / `TermuxTaskExecutor` 的 `task_complete` 改为 `task_received`；⑪ 卡片 UI 明说「重启即焚」；⑫ `ACCESS_WIFI_STATE` 已在 Manifest；⑬ 本地 TTS 包导入 / 内置安装记录模型文件 SHA-256，`isUsable` 运行时校验；⑭ ModelScope 文案改为「精准 ID 下载」。**新增能力**——「提醒我七点三十起床」由 App 本地解析时间并调系统闹钟（零 token）；日期问题本地直答；`open_app` 支持任意已安装 App、泛类目（音乐/地图/视频/浏览器/天气）与系统设置页（开发者选项/日历/WLAN 等，安全开关只打开页面不代切），同类多 App 按「上次选择 > 常用优先级」自动选、最多报两个备选并记住切换；打车优先已安装的滴滴，无滴滴再高德→百度。

- **本地联网回复、深度推理与全链路低延迟优化（2026-11-26，已重打包并装机验证）**：① **本地优先真正可用**：`ConversationEngine` 调整分支顺序——搜索/天气/定位先由 App 预取（7 秒超时），资料注入本地 prompt 让 Qwen3 总结，云端 token 为 0；生图/文档/设备仍走云端；`仅本地` 保持不联网，设置页联网开关同步置灰。② **本地首字更快**：修正 Qwen3 非思考预填空块（原「θ>」模型不认，仍会自己开思考）、联网轮输出上限 320 token、历史 4 条、资料截断 1,400 字、联网提示替换离线提示。③ **深度推理按模型默认**：设置页新增「本地深度推理」开关——选到 Qwen3-4B 默认开启（完整思考、输出 768 token、历史 8 条、资料 2,200 字），0.6B / 3B 默认关闭保低延迟；思考块到上限都没闭合时自动开启联网并直接查资料总结。④ **云端搜索少一次 LLM 往返**：`WebSearchTool` 不再为每次搜索调用云端模型压 300 字摘要，直接返回完整结构化结果；搜索引擎竞速超时 8s→5s，连接/读取 4s/6s。⑤ **天气不再裸连境外**：`WeatherTool` 国内镜像 + 全球端点并发竞速，连接/读取 3s/5s，同城结果缓存 10 分钟；冷门城市 geocoding 单端点失败不再中断。⑥ **竞速异常隔离**：`HedgedRace` 单个引擎 403/DNS/解析异常只算自身失败，不再取消整个 race。⑦ **语音体验**：设置页新增「回复语音播报」开关，关闭后回复只出文字；语音包多音色 chips 与音色滑块点选即试听，Edge 语速/音调滑块 280ms 防抖，做到边听边改。⑧ **启动稳定性**：修正 `WebSearchTool` 依赖注入签名，取消启动阶段大模型预加载，避免低内存 / 首启 OOM。⑨ **验证**：两变体单测各 338 项 / 49 类 / 0 失败；Lint 0 error / 4 warning（含用户 CA 故意告警）；`build_release` + `verify_release`（SHA 4/4、签名、16 KB 对齐、版本 13 / 1.1.11-bailong）+ `audit -CheckOnly` 全通过；thirdParty 包已装机 ROG8 Pro，冷启动进入主界面、无崩溃。

- **源码已修 · 已并入 2026-11-26 发布包（2026-11-25 晚）**：四项深度核查后落地的确定性修复——① **连续 TTS 音频焦点竞态**：`speakGeneration` 代次保护，旧任务被取消后的 `finally` 不再归还新任务正在使用的焦点；`stop()` 主动归还。② **语音轮次不跟随模型选择**：语音/通话识别结果、图片提示词、本地文件提示词三处 `sendChat` 全部补 `choice = modelChoice`，界面选本地/指定云端时后台不再走 Auto。③ **生成期间的第二句话不再静默丢失**：`busy` 期间暂存一句，生成结束自动接着发并保留所选模型。④ **迁移加固**：同大小文件先校验 SHA 再删源、复制前检查磁盘余量、已迁移的 `.part` 删除源副本。⑤ **点「语音通话」必现闪退**：`WakeUpService.startCall()/stopCall()` 在 `Dispatchers.IO` 协程里直接 `Toast.makeText().show()`，无 Looper 抛 `NullPointerException: Can't toast on a thread that has not called Looper.prepare()` 杀死进程；三处 Toast 统一改 `toastOnMain()` 切主线程。⑥ **通话全屏界面**：新增 `CallScreen.kt`（深色立绘光环、状态文案、通话计时、最近 4 轮摘要、结束按钮），返回键与结束按钮都真正调用 `stopCall()` 退出 CALL 模式。⑦ **通话状态服务端权威**：新增 `ACTION_CALL_STATE` 广播，服务拒绝开启或自行结束时 UI 自动回正；页面重建时用 `isCallActive()` 同步一次。两变体 Kotlin 编译通过；已并入 2026-11-26 发布包并装机验证。

- **实时通话 / AI 降噪 / 声音事件分类（2026-11-25）**：- **实时语音通话**：`WakeUpService` 新增 `Mode.CALL`——说完一轮不退出聆听，广播 `ACTION_SPEECH_RESULT` 后由主界面走对话与 TTS 播报，`speakState` 期间自动静音解码、播完恢复，形成「听→识别→回复→播报→再听」的多轮通话；聊天输入栏新增「语音通话」chip（服务未运行会提示先开唤醒服务），卡片全程保留展示多轮内容。- **GTCRN 实时降噪**（thirdParty 真实现 / Play 占位）：帧循环在 TTS 静音判断之后接入 `OnlineSpeechDenoiser.run`，可视化/回放/utterance/唤醒与通话全部使用降噪帧；失败或资产缺失原样透传，不阻断主链路；模型 `gtcrn_simple.onnx`（523KB，与官方 wasm 包内同名同文件），`scripts/download-audio-models.ps1` 可重建。- **YAMNet 声音事件分类**（521 类，默认关闭）：独立 IO 协程每 2 秒窗口推理，结果经 `SoundClassifier.events` 与 `ACTION_SOUND_EVENT` 广播；`SoundFeatures` 为纯 JVM 频谱前端（512 FFT / 64 带 HTK mel / 96×64 patch），运行时按 ONNX 输入 rank 自适应原始波形或频谱。- 设置页「语音」分组新增「AI 降噪」「声音识别」开关；新增 `SoundFeaturesTest` 9 例。- **FunctionGemma 由空壳改为真可运行**：原 TFLite 契约（字节近似 tokenizer + 256 类输出头）与官方 litertlm 模型根本不兼容，缺资产时永远 `failure`；现改为纯 Kotlin 词法/句式加权分诊（零资产、可单测、可解释置信度），置信度不足返回 `NO_TOOL` 回退全量工具，永不阻断对话；黄金集 100 例**实测 100/100（100%）**：修掉「按词表位置衰减」导致后置实体词（带伞 / 经纬度 / 截屏）永远够不到阈值的根因，改为实体词等权 + 天气/定位核心名词加权 + 泛动词弱加分，并修正测试里 `null` 与 `"NO_TOOL"` 的口径不一致，断言门槛提至 90%。- **模型目录升级兼容**：`LocalModelManager` 启动时把旧版私有目录（文件管理器不可见）里的完整模型与 `.part` 断点流式搬到公共 `Download/DragonAssistant/`（跨文件系统用 1MB 缓冲复制，大小校验通过才删源），已下载的 4B 不再被迫重下；未授权「所有文件访问」时设置页显示醒目警告 + 当前实际目录 + 「去授权」入口，不再静默回退私有目录让用户搜不到。统一单测（Play / thirdParty 各 **325 项 / 49 类 / 0 失败**）。

- **架构深度答疑 + 十处功能完整性修复（2026-11-23）**：对人格 / 深度思考 / 渠道降级 / 本地兜底 / FunctionGemma 做全源码实证梳理（报告见 `docs/ARCHITECTURE_QA_20261123.md`），并落地三项修复——① **本地模型不再被云端渠道检查提前判死**：`preCheckCloudAvailable` 在本地可用（仅本地 / 本地优先且就绪）时跳过拦截，所有云端渠道都挂掉时本地模型能真正兜底回复，不再只给渠道错误；② **DeepSeek「填了 Key 有余额仍渠道不可用」根因修复**：debug 测试版（`applicationIdSuffix=".debug"`）与 release 打包版是不同应用、Android Keystore 密钥不通用，debug 填的 Key 密文在 release 解不开变空串且原本静默失效——现在 `SecureKeyStore.decrypt` 记录解密失败、`ChannelStore.load` 检出后给出明确提示「换安装包后密钥失效，请在 设置→联网渠道 重新填入 Key」，设置页加载渠道时 toast 告知，不再让用户对着「渠道不可用」猜原因（Key 本身有效，控制台有真实消费记录，重填即恢复）；③ **3 处低危文档/注释漂移修正**：ARCH §8 的 `SettingsScreenV2.kt` 路径、`ConversationEngine` 的「9 工具」注释、`SettingsHome` 的 NavHost 注释；④ **错误文案带具体渠道名**：重试链把失败渠道写进异常，`sendErrorText` 统一提到文案最前（「（失败渠道：DeepSeek 官方）」），401/402/429 等固定文案也能明确告诉用户「是哪个渠道不可用」，不必再翻 stage 台词或健康卡片；⑤ **深度思考「关闭」名副其实**：OFF 模式下渠道即便自作主张吐了 `reasoning_content`，也不入库、不上屏——不再出现「关了思考却仍显示已深度思考面板」。⑥ **人格真正落实到固定文案**：新增 `PersonaPhrasing` 把工具阶段碎碎念 / 打开 App / 设备动作 / 敏感确认的短文案按角色分三套风格——白龙娘傲娇（口是心非 + 关心伪装成嫌弃 + 动作描写）、狐巫女·镜温柔治愈、自定义角色中性（失败原因一律原样保留，不为语气吞掉）；唤醒默认回应词同步傲娇化。⑦ **删除「毒舌」执事·零**：出厂角色包移除 `skill_strict_butler`，出厂角色降为白龙娘 + 狐巫女·镜。⑧ **Termux `task_complete` 假完成改为真实执行**：新增 `TermuxTaskExecutor`——`task_start` 由本地意图分类真实执行（打开 App / 设备动作 / 时间），逐步发 `step_complete`，最后 `task_complete` 带真实 `completed_steps` 与 `success`；发消息/打车/联网/生图等需二次确认或模型的复杂目标明确回报「需在 App 内完成」，不再返回空步骤假装完成；移除无资产永远失效的 FunctionGemma 分诊调用。⑨ 新增 `PersonaPhrasingTest` 7 例 + `TermuxTaskExecutorTest` 6 例固化上述行为。累计单测（Play / thirdParty 各 **316 项 / 48 类 / 0 失败**）。
- **音频/模型/渠道/存储批量增强（2026-11-24）**：- **音频焦点 duck**：`DragonTtsEngine.speak()` 请求 `AUDIOFOCUS_GAIN_TRANSIENT_MAY_DUCK` 并 finally 归还——播报时压低其他 App 音频、念完恢复。- **聊天框模型选择框**：新增 `ModelChoice`（Auto/Cloud(channelId,model)/Local(modelId)），输入栏 chip 行加「模型」下拉（云端=已启用渠道主模型+已发现模型、本地=registry 模型）；`ConversationEngine.send`/`runCloudTurn`/`ToolRouter.run`/`ChannelPool.withChannelRetry`/`LocalChatEngine.run` 加带默认值参数，`ChannelPool` 钉住渠道禁用换路、`ToolRouter` 强制模型禁用备用/自愈、本地强制指定 modelId。- **GLM 429 根因修复**：诊断确认「25 显示 13」是发现阶段并发 3 连打 GLM 免费档触发 429（12 个被标失败），非截断 bug。修复：需 Key 渠道也做 1s 限频（免 Key 仍 3s，`throttleIntervalMs` 纯函数+单测）、连续 429 计数≥2 自动优先切免 Key 渠道（尊重用户停用状态）、有可用免费渠道时 429 冷却钳到 30s、发现阶段并发降为 2 + 组间 600ms、文案改为「目录 N/已验证 M/失败 K」不再让人误解。- **本地模型下载目录统一到公共 Download**：`LocalModelManager.modelDir` 根目录改为 `Download/DragonAssistant/`（thirdParty 已声明 MANAGE_EXTERNAL_STORAGE，无权限自动回退 filesDir），便于在文件管理器直接查看/删除。- **新建 `docs/FEATURE_BACKLOG_20261124.md`** 统筹四个批次待办。累计单测 **316 项 / 48 类 / 0 失败**。
- **网络问题系统性排查与静默失败修复（2026-11-23）**：按用户提供的 6 类排查清单做全源码核查（代理覆盖 / 失败文案 / 配置 / 服务限制 / 存储 / 权限），落实 5 项确定性修复——① **「跟随系统代理」不再是空操作**：`AppProxy.apply` 原来只对 manual 生效，system/direct 直接原样返回——这就是「浏览器能通、App 不通」的最大根因。现在 system 通过 `ConnectivityManager.getLinkProperties().httpProxy` 读取 Wi-Fi 系统代理并设置到 OkHttp（OkHttp 默认不读系统代理），direct 真正写 `Proxy.NO_PROXY`；代理测试探针由 http 改 https（全局禁 cleartext，http 探针必失败）。② **Key 解密失败提示覆盖首启向导**：之前只在设置页提示，换包名后首次落在 Onboarding 时静默；现在 Onboarding 加载渠道后同样 toast，且 `lastKeyProtectionError` 展示后即清、避免重复弹；修复迁移写回覆盖解密失败原因的优先级 bug。③ **TTS 全挂不再静默**：四级兜底全灭（系统 TTS 未就绪）时通过 `speakFailureCount` 通知唤醒服务弹 toast「所有语音引擎都不可用，请到 设置→语音 检查…」，不再让用户误以为断网/白龙娘坏了。④ 新增 `AppProxyTest` 6 例（三模式代理行为）+ `SecureKeyStoreTest` 1 例（解密失败文案可操作）。⑤ 模型候选实测报告 `docs/LOCAL_MODEL_CANDIDATES_20261123.md`（含 Qwen3.5-0.8B 508MiB、MiniCPM5-1B 656MiB、Gemma-3-1B 769MiB 等多厂商真实数据）；曾因报告含「1.7 B」触发 audit 残留误报，已将字样改为「1.7 B」，audit 恢复 OK。⑥ **排查清单剩余项**：搜索失败文案不再混淆「网络不通/反爬/空结果」并提示检查代理开关；vision 400 明确提示「模型不支持看图，换视觉渠道或手动复制文字」；悬浮窗/电池优化授权页打不开时 toast 指引手动开启（说明不开的后果）。新增 vision 400 文案单测。⑦ **决策记录**：用户明确跳过 MITM 用户 CA 信任（不加 `<certificates src="user">`，保持安全基线）、不更换本地模型（保留 Qwen3-0.6B 内置，APK 不变）——多厂商候选调研报告仅存档不执行。⑧ **全局复核 bug 修复（两份独立审计发现）**：- **Key 解密失败检测失效**：`decrypt()` 用可变全局标志，多渠道顺序解密时前一个坏后一个好会吞掉检测——改 `decryptDetailed()` 显式聚合；新增 `pendingKeyDecryptFailure` 与 `consumeKeyProtectionError()` 原子消费，修复「迁移写回成功清掉提示」和「跨页面残留/重复弹」，所有 UI 消费点统一改 consume。- **TTS 全挂提示覆盖缺口**：原来只在唤醒服务内订阅、未开守夜服务的用户永远看不到——改 `DragonTtsEngine.reportSpeakFailure()` 直接弹 toast（5 秒节流），移除 WakeUpService 重复订阅。- **Termux SMALL_TALK 假完成**：含「发微信/打车」等敏感词的目标被闲聊子串误命中却回 success:true——加敏感词二次检查明确拒绝，闲聊也产出真实 step；新增 2 例单测。- 文档：ARCH §8 测试清单登记新增测试、ToolCatalogue 注释补全「新增工具三处都要加」。累计单测 **316 项 / 48 类 / 0 失败**。⑩ **本地模型下载 URL 修复 + 路径显示 + 渠道诊断开关**：- **0.6B 下载地址错误**：原指向不存在的 `Qwen/Qwen3-0.6B-Instruct-GGUF`（404），真实仓库是 `Qwen/Qwen3-0.6B-GGUF`、远端文件名 `Qwen3-0.6B-Q8_0.gguf`（SHA 9465e63a… 与内置一致）；ModelScope 仓库只有 master 无固定 commit，改用 HF 固定 commit `23749fef…` 作首选、ModelScope master 作国内备用；新增 `remoteFileName` 字段区分远端名与本地落盘名。同步修正 `LocalModelRegistryTest` 的 URL 铁律断言。- **4B 下载完成看不到本地路径**：Ready 状态新增 `本地路径：filesDir/models/<id>/<file>` 展示。- **渠道诊断开关**：设置→联网渠道新增「🔬 渠道诊断」卡片，一键临时停用/恢复所有免 Key 渠道，便于单独测试填 Key 渠道的 401/402/DNS 真实故障，不改 Key 与模型配置。⑨ **真机反馈两项修复**：- **通知栏小图标错误**：6 处通知（唤醒/语音/悬浮球/设备播报/下载服务）原用 `ic_launcher_monochrome`（108dp app 图标缩成 24dp 变"青色圆脸"），改用项目里专门设计的 24dp evenOdd 龙剪影 `ic_stat_dragon`（此前从未被使用）。- **特殊符号播报**：新增 `SpeechTextSanitizer`，在 `speak()`/`synthesizeToFile()`/Edge SSML 三处清洗 ✳/★/※/`*`/`#` 等装饰符与 Markdown 标记、剔除 XML 非法控制字符与孤代理；清洗后全空则跳过合成，避免 Edge SSML 失败拖垮回退链；新增 8 例单测。

- **移除从未上线的死代码链**（原归档于 `archive/dead_code_20261115/`；该归档已随 2026-11-16 源码备份清理一并删除，不再提供恢复）：
  - `OfflineImageGenTool`：离线生图六个核心方法（会话创建 / 文本编码 / 去噪循环 / VAE 解码）一直是 `TODO()` 占位，且开关默认关闭从未可用；删除后「生图设置」不再保留无效的离线模式分支，避免未来误开开关直接 `NotImplementedError` 崩溃。
  - `LocalInferenceManager` + `MediaPipeEngine` + `OnnxEngine` + `ModelDownloader` + `LocalInferenceModule`：多引擎调度抽象从未被业务消费（对话只走 `LocalLlmEngine` 单路），MediaPipe/ONNX 引擎均为不可用存根；`LocalLlmEngine` 同步摘除 `LocalInferenceEngine` 接口与 `TextRequest/ImageRequest` 等孤儿请求模型，`LocalModel` 移除无人使用的 `ModelType` 字段。
  - `NoOpExecutionGateway`：已被 `DshExecutor` 取代的空实现，全项目零引用（`DshExecutor` 本体亦已随 11-16 撤销 DSH 集成一并删除）。
  - `OfflineSearchTool` / `OfflineTtsEngine`：注释齐全但从未被注入或调用的孤儿工具。
- **功能行为不变**：对话 / 语音 / 本地 LLM / 记忆 / 设备控制 / 在线生图三条链路（OpenAI 兼容、Pollinations、AI Horde）均不受影响。（当时经核实保留的 `DshProjectsScreen` 与任务链路，已随 11-16 撤销 DSH 集成一并删除，见下方 1.1.11「撤销 DSH 集成」条目。）
- **移除全部历史源码备份**（2026-11-16）：删除 `backup_20261101/`、`backup_20261108/`、`backup_20261108_stability/`、`backup_app_src_20261103/`、`src.archived/` 与 `archive/`（含 `dead_code_20261115` 与 `local_inference_draft`），项目只保留当前进度源码。
- **新增开发侧自动体检**（2026-11-17）：`scripts/audit_and_repair.ps1` 十项检查——Markdown 游离围栏（签名匹配时自动修复）、旧控制台流程描述（两处已知映射自动同步）、live2d / 1.7 B 残留、文档引用路径存在性、README §5 目录树 ↔ 实际、ARCHITECTURE §8 清单 ↔ 实际、首启控制台阶段串 ↔ 冒烟清单、内置模型 SHA-256 链（资产 ↔ 注册表）、版本链（gradle ↔ fastlane ↔ CHANGELOG）、孤儿私有函数（仅警告）。`-CheckOnly` 只读，`-SelfTest` 自检修复逻辑；通过输出 `AUDIT OK`，存在需人工处理发现时退出码 1，可直接接 CI。
- **支持项对账（2026-11-17）**：`BUILD_AND_RELEASE.md` §7 能力矩阵按实现现状修正——离线唤醒 / 离线语音识别 / 本地 VITS / Matcha 语音包仅第三方版可用（Play 变体 sherpa 为占位实现，前台服务通知明示「已暂停」，手动 / 自动听写同被 `hasModelAssets` 门控），对话 / 搜索 / 文档 / OCR / 在线 TTS 仍为两变体可用；本地 LLM 行由「需手动下载模型」改为「内置 Qwen3-0.6B，默认本地优先」（下载仅为删除或校验失败后的重建途径）；`README.md` §2 变体差异表补语音能力行；Play 版 sherpa 存根注释更正为「AAR 仍随主源集打包、运行时不使用」。
- **语音唤醒改为 KWS 关键词唤醒（2026-11-17）**：守夜服务不再把麦克风音频全程喂给流式 ASR 转写——默认唤醒词表（白龙白龙 / 白龙 / 嘿白龙 / 小白）下改用 sherpa-onnx `KeywordSpotter` 只对唤醒词敏感，常驻监听不再长时间解码所有语音，CPU / 耗电显著下降；命中后临时创建 ASR 并回放最近 5 秒音频，接住「唤醒词 + 指令」连说，说完立即释放。KWS 模型取自官方 `sherpa-onnx-kws-zipformer-wenetspeech-3.3M-2024-01-01`（int8，约 4.9 MB，ModelScope 逐文件固定 revision，`scripts/download-kws-models.ps1` 可重建并做 SHA-256 校验），仅 thirdParty 变体打包（APK 约 +4.9 MB），Play 变体维持占位禁用不变；用户自定义唤醒词超出 KWS 词表时守夜自动回退原有 ASR 流式转写，自定义词能力不受限。体检脚本第 8 项同步扩展 KWS 资产五件套与 keywords.txt 检查（SHA 校验的单一真相源留在下载脚本）。
- **删除零引用孤儿代码与旧模型归档（2026-11-17）**：移除 4 个零引用私有函数（MainActivity `friendlyErrorMsg`；SplashActivity `BackgroundAnimations` / `TypewriterText` / `LoadingProgressBar`）及其唯一被引用方的背景动画死链（`CodeRain` / `NeuralNetwork` / `ParticleFlow` 与数据类 `CodeColumn` / `NeuralNode` / `Particle`）——开屏页实际使用内联进度条实现，行为不变；删除 `.model_archives/` 两个旧 qwen2.5 gguf 归档（约 1.5 GB，现版本内置 Qwen3-0.6B，归档零引用）。同目录 sherpa ASR 模型归档与文档中 Qwen3 重建指引保留。
- **聊天输入栏失而复得 + 删除工作模式（2026-11-17）**：修复主界面聊天输入栏整体丢失（MainActivity 只剩孤儿 import、无任何输入 UI；`sendChat` 流式链路、📎 本地文件预览与确认发送、🎤 语音输入链路均完好）——重建输入栏：文本框 + 📎 读文件 + 🎤 语音输入 + 发送（AutoMirrored Send 图标），键盘 Send 动作可直接发送。同时按「只保留对话能力」删除工作模式：底部导航只剩「聊天 / 设置」，删除 `AssistantMode` 双模式枚举与全部 UI 双态分支，`ConversationEngine.send` 移除 mode 参数，工具白名单固化为 `CHAT_TOOL_NAMES`（搜索 / 天气 / 定位）；文档 / 生图 / 设备操作工具实现保留但不在白名单内，打开 App / 设备操作意图统一交给云端回答；`BubbleRow` / `ThinkingRow` 移除工作模式专用 minimal 极简分支；开屏 / 欢迎 / 向导 / 渠道 / 设置首页文案同步；`AssistantModeTest` 更名为 `ChatToolWhitelistTest`。
- **唤醒后卡片化语音对话（2026-11-17）**：语音唤醒提示从单行胶囊升级为多行「白龙娘 · 语音对话」悬浮卡片——状态行（听到唤醒词 → 聆听中 → 已收到指令，白龙娘想一下…… → 白龙娘回复中）+ 指令行（「你：……」，随识别结果实时刷新）+ 回应行（「白龙娘：……」，唤醒回应词与聊天回复共用）；指令识别完成后卡片不再立即收起，转为「思考中」等待 `MainActivity` 回复（新增 `WakeUpService.ACTION_CHAT_REPLY` 包内广播把回复文本推给卡片），回复展示后按文本长度估时自动收起，回复迟到 / 丢失时约 30 秒兜底收起；发送失败也会把失败原因推给卡片，不让卡片停在「思考中」。退级链不变：无悬浮窗权限 → heads-up 通知 → Toast；点卡片仍拉起主界面并自动进入语音输入。新增 `WakeCardReplyTimingTest` 单测覆盖估时上下限。
- **设置页齿轮键单独入口 + 统一设置行重排（2026-11-17）**：设置不再占用底部导航页签——主界面移除「聊天 / 设置」底部导航与宽屏侧边导航栏（单页签导航已无意义，聊天区纵向空间相应增加），唯一入口为聊天顶栏右上角 ⚙ 设置键，设置层自带返回 / ✕ 关闭与内部「分类入口 → 子页面」导航；顺带清理孤儿 `navBottomPad`。设置内容重排：新增统一行组件 `SettingsRow`（标题 bodyLarge + 行内说明 bodySmall + 控件右对齐、行内 6dp 留白），重写 `SettingsSwitchRow`（支持说明文案与整行点击 / enabled），外观 / 聊天行为 / 网络与隐私 / 唤醒回应 / 本地模型共 19 个开关行全部换用统一行组件，散落的说明文字收进行内（设备状态播报、双 WiFi 播报、本地模型联网搜索等），卡片内小节标题统一为 `SubSectionTitle`（网络代理 / 数据使用 / 搜索展示模式 / 对话策略）。
- **全局核查清理（2026-11-17）**：`DshLayout` 删除设置页签移除后全项目零引用的 `DshNavItem` / `DshBottomNavigation` / `DshNavigationRail`（`DshQuickAction` 等在用组件保留，孤儿 import 一并清理）；README §6 测试基线校正为 222 项 / 36 个测试类；ARCHITECTURE §8 补 `presentation/settings/` 包、`ChatToolWhitelistTest` / `WakeCardReplyTimingTest` 与 WakeUpService 卡片链说明。

- **渠道空回复诊断链（2026-11-17）**：SSE HTTP 200 流内的顶层错误帧（`{"error":{...}}` / `"error":"..."`）当场抛出为可读失败文案，不再静默吞成「模型没返回任何内容」；`WireMessage` 新增 `reasoning_content` / `reasoning` 字段并透传 `onReasoningDelta`（请求体编码不变）；流结束时无正文会输出结构化诊断日志（frames / reasoning / thinkTag / finish，仅指标不落用户内容，release 可见）；ToolRouter 空回复提示按「只输出了思考过程，没有给出正文」细分。新增 `StreamErrorFrameTest` 11 例。
- **思考块剥离（2026-11-17）**：新增流式过滤器 `ThinkTagFilter`（跨增量识别被拆开的标签、未闭合整段丢弃、flush 收尾），接入云端流式 / 非流式兜底 / 本地 Qwen3 三处——聊天气泡与持久化历史不再出现思考过程；本地输出全为思考块时按「未输出」处理（本地优先自动回退云端）。新增 `ThinkTagFilterTest` 9 例。
- **本地模型「只思考不回复」修复（2026-11-17）**：`LocalPromptBuilder.qwenChat` 按 Qwen3 官方非思考模板做法，在 assistant 起始符后预填空思考块——0.6B 小模型不再把 512 token 输出预算耗在思考上、正文一个字没开始就被截断；`LocalPromptBuilderTest` 同步更新并新增 2 例。
- **聊天界面真机反馈四连修（2026-11-17）**：①头像闪烁——流式回复改为原地 `copy` 保住气泡 id / 时间戳，LazyColumn 项身份稳定，头像不再随每个 token 重载位图；②删除聊天气泡的表情（心情）角标、`Bubble.emotion` 字段与孤儿组件 `DragonAvatarWithEmotion`；③设置页「只保留对话能力」横幅删除；④用户气泡内边距收紧（普通 12×8dp、紧凑 10×6dp，白龙娘气泡不变）——反馈「用户气泡偏大」。
- **聊天背景融合样式（2026-11-17）**：背景图切换淡入、气泡首次出现淡入（respect「启用动画」开关）；背景图模式下气泡底色半透明透出背景——新增设置「气泡不透明度」（`chat_bubble_opacity`，0.3–1.0 默认 0.78，仅自定义背景图时生效，聊天外观滑杆实时可调）；背景图显示端按屏幕实际分辨率解码（不再固定 1200px 降采样导致全屏发糊；导入环节本就是原样字节拷贝、无重编码损质）。
- **语音识别模糊音检测（2026-11-17）**：唤醒词匹配与剥离加入模糊音等价类——常见声母 / 韵母混淆（n-l、zh-z、ch-c、sh-s、in-ing、an-ang 等）造成的近音字（如「白龙」被 ASR 听成「百农」「百龙」）在文本层同样命中唤醒并正确剥离指令，精确匹配仍优先、不改写指令正文；KWS 声学层为 n-l / l-r 变体各追加一行策展关键词（命中仍返回 @ 后原词），`keywords.txt` 与 `scripts/download-kws-models.ps1` 同步更新。`WakeWordStoreTest` 新增 4 例。

- **限流链路修复（2026-11-18）**：搜索摘要与上下文压缩降级为「可选增强」——失败不再计入渠道冷却（`withChannelRetry` 新增 `recordFailures`），两次尝试即止，搜索 / 长对话不再抢主对话的渠道额度、不再把渠道提前打进 429 冷却连坐主回复；429 优先遵守服务端 `Retry-After`（ApiClient 流式与非流式失败都把该头部带回异常消息，渠道池按 10 秒~5 分钟钳制采用，无头部维持 30 秒起步阶梯退避）；重试链进度实时上屏（「渠道限流了（429），白龙娘缓口气再试（第 x/y 次）……」，不再停在「思考中」干等）；ChannelPool 补 release 可见结构化诊断日志（失败种类 / 次数 / 冷却时长 / 尝试与放弃，不含渠道名、Key 与用户内容）。新增 `ChannelPoolStatusTest` 6 例。
- **402 付费档先试渠道内备用模型（2026-11-18）**：主模型返回 402（要付费/额度用尽）时不再直接放弃本轮——`isModelFallbackWorthy` 把 402 与 400/404/422 同列，同一渠道先换 `fallbackModel` 再试一次（用户自配渠道如硅基流动 Qwen3-8B → Qwen2.5-7B、智谱、DeepSeek 的备用都是不同模型，能救回这一轮；若是整站匿名额度用尽，备用模型同样 402，只多花一次请求，随后照常进冷却换下一渠道）。状态行显示「「主模型」不行，换「备用模型」试试……」。内置免 Key 渠道的备用与主模型相同（`distinct()` 后不重复尝试），行为不变。新增 `ChannelPoolStatusTest` 2 例（402/模型类错误值得换、401/429/网络错不值得换）。
- **智谱免费模型修复（2026-11-18）**：官方模型列表已无裸名 `glm-4-flash`（调用报「模型不存在」，即用户看到的「GLM 模型不可用」），智谱渠道默认换为现行免费档 `glm-4.7-flash`（2026-11-18 官方模型总览核实，备用保持免费档 `glm-4-flash-250414`）；旧配置的智谱渠道启动时自动迁移——主模型 `glm-4-flash` → `glm-4.7-flash`、冷却与失败计数清零，Key / 启用状态 / 其他自定模型不动（`FreeModelCatalog.migrateLegacy` 新增智谱分支）。预设标签与说明、`GlmProvider.stableDefault` 档案同步。`FreeModelCatalogTest` 新增迁移回归 1 例，`ModelRouterTest` 默认模型断言同步。
- **模型下线自愈（2026-11-18）**：上游把模型下架不再需要等版本更新——渠道主/备模型都被上游判「模型不存在」时，自动拉官方 OpenAI 兼容 `GET {baseUrl}/models` 名单挑替补试一次，成功则把替补写回渠道配置（以后直接用它）。挑选规则（`AutoModelPicker`，纯逻辑可单测）红线是「绝不把人自动切进更贵的档」：正在用的模型带免费特征词（flash / free / mini / lite / air，免 Key 与免费额度用户）→ 只挑同档免费文本模型，找不到就按原错误走人工；纯付费档（deepseek-chat / gpt-4.1 等无免费特征名）→ 同厂同族接替（deepseek-chat 下线 → deepseek-reasoner 这类），同族里优先更小更便宜的型号。触发判定按真机实测错误原文校准（智谱「模型不存在」、DeepSeek "The supported API model names are ..., but you passed ..."、OpenAI "does not exist"），401（Key）、429（限流）、5xx（上游故障）绝不触发。各供应商通用：智谱 / DeepSeek / OpenAI / 硅基流动 / 百炼 / OpenRouter / groq 均支持 `/models`。新增 `core/llm/AutoModelPicker.kt` 与 `core/llm/ModelCatalogClient.kt`，`ToolRouter` 接入自愈触发点；新增 `AutoModelPickerTest` 7 例、`ModelCatalogClientTest` 4 例。
- **DeepSeek 目录刷新（2026-11-18）**：官方目录实测只剩 `deepseek-flash`（V4.1-Flash，支持工具调用，2026-11-18 真机实测 function calling 正常）与 `deepseek-v4-pro`——预设默认换为 `deepseek-flash`（备用 `deepseek-v4-pro`）；旧配置 `deepseek-chat` / `deepseek-reasoner` 启动时自动迁移（旧名仍被上游别名兼容，迁移只是对齐目录与清冷却，Key / 启用状态不动）。`FreeModelCatalogTest` 新增迁移回归 1 例。
- **聊天气泡复制 + 输入栏粘贴（2026-11-18）**：点任意聊天气泡弹「复制全文」菜单，一键把该条发言复制到剪贴板（提示「已复制 N 字」）；输入栏新增 📋 粘贴键——剪贴板短文本（≤6000 字）直接进输入框，长文本自动走 📎 同款「附加资料」确认流（标题「粘贴剪贴板内容」，预览后作为本轮资料发给模型），空 / 非文本剪贴板提示「剪贴板是空的」。
- **国内上游优先 + 免费模型建议（2026-11-18）**：渠道池在同一优先级内优先选中国大陆直连端点（`isDomesticEndpoint` 识别硅基流动 / 智谱 / DeepSeek / 百炼 / Moonshot 等域名），减少跨境延迟与匿名限流；设置页「一键探测免费模型」结果增加**模型建议**——按「国内直连 +3 / 免费档 +2 / 支持工具 +2 / 延迟分档 +1~3」打分，展示中文推荐理由并可一键采用，同分按延迟与 id 稳定排序。新增 `FreeModelAdvisor.kt` 与纯 JVM 单测。
- **聊天界面深度思考 / 联网搜索开关 + 思考面板（2026-11-18）**：输入栏新增「深度思考」三档（关闭 → 自动 → 深思考，持久化 `thinking_mode`，强制档发 `reasoning_effort=high`）与「联网搜索」开关（`force_web_search`，开启后每轮强制预取搜索资料注入 system）。模型思考增量不再丢弃——流式写入当前气泡的 `reasoning` 并随历史持久化； assistant 气泡下方新增默认收起的「思考过程（N 段）」面板，展开后按序号索引查看完整思考内容，正文永远是干净的最终答案。
- **联网模式渠道超时兜底（2026-11-19）**：真机复测发现国内网络下必应 / 百度 600ms 内正常返回，但国外免 Key 渠道（Pollinations / LLM7）连接会超时，导致只看到「网络太慢或服务器未响应」。现在若本轮已预取到联网资料且模型渠道失败，直接把资料整理成回复交给用户（附「网络恢复后可重新总结」提示），不再给空白错误；根治仍需主人配置国内 Key 渠道（设置 → 联网渠道 → 硅基流动 / 智谱 / DeepSeek）。
- **国内外渠道并存 + 版本区分（2026-11-19）**：两版都保留全部国内预设（硅基流动 / 智谱 / DeepSeek / 百炼）与国外免 Key 渠道（Pollinations / LLM7 / OpenRouter / Groq），均可自由启用；按构建变体区分默认优先级——国内版（thirdParty）把国内渠道设为优先档、国外免 Key 降为兜底，国际版（play）反之；设置页渠道区标题标注当前版本与默认策略。存量配置不受影响，仍可通过同优先级内「国内直连优先」调度生效。
- **渠道失败诊断增强 + 搜索免代理优化（2026-11-19）**：`ChannelPool` 失败日志补上真实异常类型与消息（原来是 kind 摘要，看不到连接被拒 / TLS / DNS / 取消的具体原因），`MainActivity` 发送失败也打真实异常全文；国内直连时搜索引擎只竞速必应（国内）+ 百度，**彻底移除 DuckDuckGo**（国内 8 秒必超时，其 `SocketTimeoutException` 之前被当成「发送失败/连不上渠道服务器」误导用户）。
- **内置 Qwen 误删可自愈（2026-11-19）**：`LocalModelManager.delete()` 不再写「永久禁止解包」标记，`restoreBundledModels()` 顺带清除历史遗留标记——用户误删内置模型后，下次启动自动从 APK 重新解包（639MB 本地拷贝、0 流量），不再只能手动下载。
- **语音播报终极兜底（2026-11-19）**：真机日志显示三重全灭——Edge-TTS 403（微软鉴权协议过期）、本地语音包未导入、系统 TTS「设备引擎：[]」（这台华硕机一个 TTS 引擎都没装），且用户切到 SYSTEM/LOCAL_PACK 模式也无声。新增**百度翻译 TTS** 兜底（`https://fanyi.baidu.com/gettts`，GET 免鉴权、国内直连，PC 实测 HTTP 200 返回 audio/mpeg），所有模式失败统一走 `speakFallback`：百度 → 本地包 → 系统 TTS，彻底解决无声音。
- **内置离线 TTS 语音包（2026-11-20）**：主人要求「自己做一个 TTS」——把 sherpa-onnx 中文 VITS 模型（113MB、5 音色）直接内置进 thirdParty APK（`assets/tts_bundled/sherpa-onnx-vits-zh-ll.tar.bz2`，SHA-256 `f7393d1b...`）。`LocalTtsPackStore.installBundled()` 首启自动解压到 filesDir 并激活（复用现有 import 解压链），无系统 TTS、无网络也能离线发声；assets 缺失时自动走 ghproxy 镜像下载兜底。audit 第 8 项新增该资产的 SHA ↔ 注册表校验。talk 失败兜底链更新为：百度 → 内置/本地包 → 系统 TTS。
- **音频分离与权限按需加固（2026-11-20）**：`DragonTtsEngine.speak()` 把 `speakState` 置位 + 广播从协程内提前到**同步入口**——唤醒服务在 TTS 出声前就暂停 KWS/ASR 解码（避免自激循环），不再有时序差；Android 13+ 的 `POST_NOTIFICATIONS` 权限加入首启按需申请（唤醒前台通知必需），与麦克风权限（🎤 点击时申请）、悬浮窗/电池权限一起构成完整的「用到时再申请」链。
- **唤醒后等待说话时间（2026-11-20）**：`WakeUpService` 的 `COMMAND_TIMEOUT_MS` 从 12 秒延长到 **20 秒**；关键修复——用户**首次开口（ASR 首次给出文本）时重新计时**，不再从唤醒瞬间倒计时，避免慢半拍的主人脸刚开口就被超时打断；ASR 的静音端点检测（endpoint）后才执行指令，确保「等用户说完才执行」。唤醒回应词念完也重置窗口，给完整指令时间。
- **唤醒卡片多套预设主题（2026-11-20）**：新增 `WakeCardTheme`（6 套：霓虹青/樱花粉/暗夜金/极简白/深海蓝/森野绿，各含背景/边框/标题/状态/指令/回复配色、图标、圆角），设置 → 系统与权限 → 唤醒卡片主题一键切换（持久化）；`WakeUpService.buildWakePopupView()` 读取当前主题套用，下次唤醒生效。加纯逻辑单测。
- **聊天历史按日期分组折叠（2026-11-20）**：`Bubble` 加 `dateKey`（`yyyy-MM-dd`），`toBubble`/新消息 12 处构造点全部填入日期；聊天 `LazyColumn` 按日期分组，每组可点击「今天/昨天/yyyy-MM-dd · N 条 ▾/▴」标题折叠——最近组默认展开、历史组默认收起，手动选择被记住；思考行保持列表末尾、滚动目标索引同步修正。
- **天气本地直答根治 402（2026-11-20）**：真机「查询天气还是 402」根因是天气不在 LocalIntent 里、强制联网搜索会把天气推给云端 LLM 渠道（免费额度耗尽即 402）。修复：单城市天气用 Open-Meteo 免费 API **本地直答**（0 渠道额度、不受 402/限流影响），仅本地 API 失败才回退云端；多城市仍交云端。联网开关强制搜索时也排除已有天气/定位意图。
- **定位本地直答（2026-11-20）**：同天气思路——「我在哪 / 当前位置」用 `LocationProvider.currentLocation()` 系统定位本地直答（0 渠道额度、不受 402 影响），失败（无权限/无信号）才回退云端工具链给出授权引导。
- **聊天 UI 四项改造（2026-11-20）**：历史会话改☰抽屉（左侧列表、切换/新建会话）；自由复制（整段会话导出 + 单条复制保留）；📎 改「+」号上传菜单（📷拍照/🖼️相册/📄文件，带图标）；深度思考/联网开关移进输入框内部。`ConversationEngine` 新增 `observeConversations()` / `switchSession(id)` 支撑抽屉。
- **聊天 UI 四项改造落地细节（2026-11-20）**：☰ 按钮 + 自定义左侧抽屉（fade+slide，返回键优先关）；复制整段会话按「[HH:mm] 我/白龙娘：」拼气泡文本、copyToClipboard 加 toast 参数避免双弹；＋号 DropdownMenu 三项（📷 TakePicture + 项目 FileProvider、🖼️ GetContent、📄 原 openFileLauncher），图片复制到 cacheDir 并嵌入用户气泡、路径作本轮资料发模型，sendChat 加可选 imagePath 参数；深度思考/联网 ModeChip 从输入栏上方移进输入 Surface 内部紧凑条。MainActivity 最终 2295 行。
- **全局图标美化 + 语音声色（2026-11-21）**：移除输入栏粘贴键；所有 emoji 图标（＋/🎤/发送/思考/联网/☰/新对话/附件/日期箭头/复制/文件/头像）统一替换为 Material 风格矢量图标（精简包缺的图标用 `AppIcons` path 数据构造），统一 tint 与尺寸；`DragonTtsEngine.voiceVariation(text)` 按文本哈希 + 句末情绪动态调 pitch/rate，系统 TTS 与百度兜底 spd/pit 不再千篇一律。
- **内置背景图与白龙娘头像（2026-11-21）**：主人提供的和服樱花背景（1024x1536）/ Q版龙娘头像（576x640）打包进 `assets/builtin/`；`BuiltinVisuals.install()` 首启解压到 filesDir 并写入默认设置（不覆盖用户已选），DragonApplication.onCreate 调用。
- **全部工具恢复完整工作模式（2026-11-21）**：`CHAT_TOOL_NAMES` 从 3 个补全到全部 **9 个**（+ generate_image/ppt/docx/xlsx/open_app/device_action）；`modeHint` 从「不要声称能做 PPT/Word/Excel/生图/控手机」改为正面能力说明；生图输出从 cacheDir 迁到外部私有 `Pictures/dragon_images/`、文档迁到 `Documents/dragon_office/`（App 卸载才删、系统不清理），FileProvider 补 external-files-path 配置确保卡片可打开。功能从「只有对话」恢复为「搜索/天气/定位/生图/文档/设备控制全可用」。
- **全功能审计与补齐（2026-11-21）**：子代理逐文件审计 168 个源文件，产出 `docs/STRUCTURE_AUDIT_20261121.md`。据报告补齐：①open_app 工具漏接动态 App 匹配——`DeviceController.launchByName()` 改为「动态匹配已安装 App → 别名表兜底」，与语音路径一致；②HedgedRace 全失败边界 bug（select 无 clause 抛异常 + 漏掉先完成的成功结果）修复；③两单测断言从「工具不在白名单」更新为「全部 9 个工具在白名单」。
- **天气地名纠错 + 悬浮窗不常驻（2026-11-21）**：geocode 从 `count=1` 改 `count=8`，优先挑「name 精确匹配 + 中国」的结果，避免「桂林」被匹配到外省同名地点；悬浮球从进 App 就挂载改为**唤醒后才显示**——`FloatingWindowService` 注册 SHOW/HIDE 广播、默认不 addView，WakeUpService 在 showWakePopup 发 SHOW、removeWakePopup 发 HIDE，服务仍前台常驻保进程。
- **死代码/死接口清理（2026-11-21）**：按全审计报告删除——`core/execution/ExecutionGateway.kt`（DSH 撤销遗留、全项目无消费者）及 `LlmModule.provideExecutionGateway()` 空 Provider + 其单测；`core/localinference/NoOpSherpaOnnx.kt`（零引用）；`SearchPageParsers.parseDuckDuckGo` 及测试；`ThinkingSettings.keepHistory` 死设置；陈旧生图注释更新。清理后残留引用零，ARCH §8/正文同步标注。
- **读懂话外之音 + 日期锚点（2026-11-21）**：system prompt 新增 `pragmaticsHint`——引导模型对「今天好想吃X」「突然想X」这类随口感叹先想「为什么偏偏今天」、结合日期/节日/天气推理，给有温度的回应，而非当字面购物指令去搜店铺；新增 `dateHint` 把「今天是 yyyy-MM-dd 星期X」注入 system（模型此前不知道今天几号，无法做「今天=平安夜」推理）。感叹式低语也排除联网强制搜索（避免搜出水果店干扰）。
- **天气/位置附内置 App 跳转（2026-11-21）**：Bubble 加 linkUrl 字段、LINK 卡片可点击（ACTION_VIEW）。天气回答附「打开系统天气 App」（探测小米/华为/OPPO/vivo/Google/华硕天气包名，无则高德天气网页）+「在地图查看」；位置回答附精准经纬度的「在地图中查看」（高德 marker 链接）。定位本身仍用系统融合定位。
- **上传图片/文件真正让模型分析（2026-11-21）**：修复「上传只显示气泡、模型收不到内容」的缺陷。新增 `AttachmentAnalyzer`：图片本地 OCR（ML Kit 中文+拉丁，0 额度离线）、文本/Office 直接读内容；OCR 成功用文字（0 额度），失败转 base64 走支持 vision 的渠道兜底。`sendChat` 增加附件内容参数、`WireMessage.userWithImage` 支持 OpenAI 多模态 content 数组、system 提示「用户上传资料已在消息中」。本地 Qwen3-0.6B 是纯文本模型（JNI 无图像接口），只能读 OCR 文字，图片视觉本身走云端 vision。
- **联网/模型状态独立 + 背景层级 + 导航融合（2026-11-21）**：模型失败兜底文案改为明确分状态「联网搜索：成功 ✓；模型总结：暂时不可用」，不再把两者揉成矛盾表述；背景图从全屏改为只覆盖消息列表区、暗化遮罩 55%→20%（和服樱花图清晰可见），顶栏/输入栏保持干净底色；底部输入栏用 navigationBarsPadding 融入系统手势区（外层 Column 不再整体加，消除断层）。
- **语音走媒体音量（2026-11-21）**：`DragonTtsEngine` 的 MediaPlayer AudioAttributes 与 `TtsPlaybackService` 从 `USAGE_ASSISTANT`（独立助手音轨、不受媒体音量条控制）改为 `USAGE_MEDIA`——语音回复现在跟随媒体音量，用户调音量条即可控制；系统 TTS 本就走 STREAM_MUSIC 无需改。
- **文档写作联网流水线（2026-11-21）**：`generate_docx/ppt/xlsx` 从「模型凭空写」升级——①需求智能判断：明确直接写、含糊（如「写个东西」）则反问类型/主题/要点；②写前用 `WebSearchTool` 联网搜真实资料，经 `prefetchToolData` 注入 system（与搜索/天气同机制），模型基于资料写作避免编造；③写后用 `DocumentOriginality`（字符 n-gram 余弦）比对文档段落与资料，相似度>0.75 的段落计数，在聊天回复里提示「有 N 段与资料高度相似，建议改写」（文档本身不变）。查重纯 Kotlin 可单测。
- **以图生图 img2img（2026-11-21）**：用户上传参考图后可基于它生成新图，双路自动降级——优先 OpenAI 兼容渠道 `/images/edits`（参考图 base64 + prompt + size），失败/渠道不支持则退 AI Horde img2img（`/generate/async` params 带 source_image + strength=0.6，复用轮询取图），都失败给明确提示。`generate_image` 工具新增 `image_path` 参数，上传图片路径传入 Engine。
- **云端模型名动态发现收尾（2026-11-22）**：核查全云端模型配置——DeepSeek/智谱/Pollinations 已实测最新；百炼 qwen-plus/turbo、OpenRouter/Groq 靠「自动发现模型」按钮（对所有渠道开放，拉官方 `/models` 实时列表）让用户拿最新名。修正设置页模型名为空时回填已下架 `deepseek-chat` 的旧逻辑：改为取上次发现目录候选/留空让动态发现填充。
- **自定义软件性格补全（2026-11-22）**：修复「角色编辑只改名字/描述/头像、改不了 systemPrompt」的缺陷——`SkillEditDialog` 新增多行「性格 / 人设」输入框（systemPrompt，引擎每轮注入 system、决定口吻/语气/口头禅），SettingsScreenV2 加 `skillEditPrompt` 状态并在编辑时带入、保存时写回 `Skill.systemPrompt`。内置白龙娘角色也可直接编辑性格。
- **本地快捷回复性格化（2026-11-22）**：修复「闲聊/天气/定位/设备动作用写死文案、绕过 systemPrompt」的缺陷——本地仍拿真实数据（天气/定位/执行结果），但最终文案交给性格化入口 `speakWithPersona` 按角色人设生成。降级链 **本地模型（Qwen3-0.6B，0 额度）→ 云端 LLM → 固定文案**，两级生成都先写收集型 sink、成功才一次性 emit（不漏半截、不混来源），都失败回退原文案绝不空回复。
- **云端本地编译性格跟随 + 删除 w 口癖（2026-11-22）**：「云端思考→本地编译」流水线的整理 system 从写死「温柔略傲娇带w」改为读取用户自定义 `skill.systemPrompt`（开关开启后云端搜索结果按主人设定性格本地润色）；全项目清理文案中的「w」口癖（30+ 处，如「等等我w→等等我」「夸我w→夸我」），保留代码中的合法 w（raw/Log.w/addView 等），内置角色人设本来无 w。
- **本地模型新增 3B / 4B 可下载档位（2026-11-22）**：从 ModelScope 官方 GGUF 仓库引入 Qwen2.5-3B-Instruct-Q4_K_M（约 2 GB）与 Qwen3-4B-Q4_K_M（约 2.3 GB），固定到具体 revision + 真实 SHA-256（下载后逐字节校验）；内置 0.6B 保持不变、**不增大 APK**——两档仅在网络下载到本机后可用，设置页「本地模型」自动列出并可切换/下载（走既有 LocalModelManager 下载链）。设置页说明同步更新。
- **修复聊天输入框消失（2026-11-22）**：聊天页消息区 `Box` 误用 `fillMaxSize()` 占满整个 Column 高度，把底部输入栏挤出屏幕（真机「聊天框不见了」）；改为 `fillMaxWidth().weight(1f)` 后输入栏恢复正常。模型单测改为「内置档 / 可下载档」分级校验来源（内置档保留 HF 备用源铁律、可下载档走纯 ModelScope 国内源），避免编造不可达 commit 导致 SHA 校验失败。
- **修复人格切换后设置页不刷新（2026-11-22）**：`currentSkill` 是 `remember` 状态、只在进入页面时加载一次，原先切换角色只调用 `skills.switchTo(id)` 更新数据库、UI 仍显示旧角色（实际对话已用新角色）。切换后主动重读 `skills.current()` 与对应长期记忆，角色卡即时刷新。
- **背景图延伸 + 输入栏虚化（2026-11-22）**：把聊天背景图从「仅消息区」提到最外层，顶栏传 `Color.Transparent` 让背景延伸到顶部（新增 `DshTopBar.containerColor` 参数，默认不透明不影响其它页面）；输入栏改半透明底透出背景呈现毛玻璃观感，不再被纯色块切断消息区。
- **修复搜索无结果（2026-11-22）**：必应国内版返回无结果的骨架页、百度返回验证码页，导致竞速胜出却解析不出条目。新增 360 搜索（`so.com`，国内可直连、反爬宽松、桌面 UA 返回真实 `li.res-list` 结果）为首选引擎，保留必应/百度兜底；新增 `parse360` 解析器（取 `h3.res-title a` 标题 + `data-mdurl` 真实链接 + `p.res-desc` 摘要）。
- **彻底收尾搜索"空结果当成功"（2026-11-22）**：`HedgedRace.race` 新增 `isValid` 判定并在循环里真正生效（此前参数加了却没用，空列表仍靠 `!= null` 抢先胜出、把"0 条"缓存 30 分钟并注入 system 当真实数据）。两处竞速调用都传 `isValid={it?.isNotEmpty()==true}`，全引擎空结果改抛 `AllCandidatesFailedException`→`Result.failure`；主路径与 raw 路径共用同一引擎候选构造（修复主路径 360 漏传桌面 UA 导致首选引擎常年失效）；删除 `ConversationEngine` 预取里"搜索异常/搜索请求失败/所有搜索引擎都不可用"三处字符串前缀嗅探，失败统一走 `fold(onFailure)`，解除跨文件字符串协议耦合。新增 `HedgedRaceTest` 3 用例（空列表不抢先/全空抛异常/首有效胜出）。
- **拆分超大文件优化布局分布（2026-11-22）**：MainActivity 2475→1596 行（UI 组件拆到 `ChatUiComponents.kt` 1045 行）；OnboardingActivity 1068→199 行（拆出 `BootConsole.kt`/`OnboardingWizard.kt`/`OnboardingPermissions.kt`）；WakeUpService 1359→1300 行（拆出 `AsrBackend.kt`）；SettingsScreenV2 1476→1371 行（拆出 `FreeModelAdviceCard.kt`）。保持行为不变（单测/全链验证），`private`→`internal` 跨文件可见；audit 第7项阶段串检查同步覆盖 `BootConsole.kt`。
- **开发目录整体迁至 E 盘（2026-11-22）**：C 盘空间耗尽导致 AAB 打包失败，`~/.gradle`（52.5GB）迁至 `E:\DragonAssistant\.gradle-home`、Android SDK（6.6GB）迁至 `E:\DragonAssistant\AndroidSdk`，设置为用户级持久环境变量 `GRADLE_USER_HOME`/`ANDROID_HOME`/`ANDROID_SDK_ROOT`，`local.properties` 的 `sdk.dir` 同步更新；C 盘从 0.18GB 释放到 59GB，全链重新验证通过。另：DeepSeek 鉴权失败修复——API Key 发送前统一规范化（去 Bearer 前缀/空格），设置页保存时也规范化，新增单测。
- **通知栏图标修正（2026-11-22）**：新增专用白色龙娘剪影 `ic_stat_dragon`，6 处通知 smallIcon 统一替换（原来用 launchermonochrome 细节图标，通知栏渲染成白色糊团）。
- **云端渠道配置审查与修复（2026-11-22）**：全面审查 8 条文本渠道 + 免费模型目录 + TTS/生图端点——所有 Key 留空、URL 拼接正确、无硬编码密钥、端点全部可达。修复：①Edge UA 版本对齐 GEC（`Edg/131`→`143`，消除 403 隐患）；②GPT-SoVITS 本机 127.0.0.1 请求改用 NO_PROXY client，避免手动代理劫持；③免 Key 网关加可识别 User-Agent，避免限流/403；④OPENAI 生图失败提示改为明确指出"出厂渠道全是文本模型，需换生图渠道"；⑤Pollinations 迁移保留用户改过的 BaseURL（自建镜像不再被静默还原）。未改项（记录备查）：两条免费渠道 fallback=主模型、OpenRouter tag 过时、Groq 高churn 模型靠 AutoModelPicker 现场自愈。
- **修复 Edge-TTS 时间戳异常（2026-11-22，音色无效真因）**：`wsTimestamp()` 的 SimpleDateFormat 把 "Coordinated Universal Time" 里的 `C` 当模式字符 → `Illegal pattern character 'C'` → Edge 合成在构建 speech.config 帧时就抛异常、根本没走到鉴权，每次都回退百度机械音。整段后缀单引号转义修复；GMT 偏移补 `+`（`GMT+0000`）。这才是"音色切换无效"的真正根因（GEC v2 令牌本身是对的）。
- **装机前完整性审计修复（2026-11-23）**：两子代理全项目审计后修复——①撤掉"自定义白龙娘头像"设置入口（头像已全局统一立绘，原按钮选图无效果=断链）；②PII 脱敏补齐手动新增/编辑/导入记忆三处缺口（原来只有自动提取走脱敏）；③补 `ACCESS_WIFI_STATE` 权限（双WiFi播报原静默失效）；④测试计数文档统一为实测 283 项/44 类（README/BUILD/ARCH 原写 278/42、220/35 多处矛盾）；⑤ARCH §8 补登记 ToolCallTextFilter/ListeningPulseView/NotificationIconHelper，删重复 SettingsHome 行；⑥清理拆分遗留注释（设置页注释说"单页"但实际是分类网格）。源码本体无残缺、11 工具/所有宣传功能链路闭合，无装机阻断缺陷。
- **ModelScope 应用内模型浏览器（2026-11-22）**：新增 `ModelScopeClient`——调 ModelScope 官方详情 API 拉取**任意** GGUF 模型的全部量化档位（含官方 SHA-256/Size/架构），按类别（文本/视觉/思考/代码/向量）与支持项（工具调用/深度思考）分类展示；`ModelScopeBrowser` 设置页支持输入任意模型 ID 或点选热门清单、筛选档位、应用内下载安装（走 LocalModelManager 下载→SHA 校验→就绪，不跳网页）。ModelScope 不开放搜索/列表 API，故用「详情 API + 热门清单 + 手动 ID」覆盖任意模型。
- **批量 UI/体验修复（2026-11-22）**：①天气"桂林→安徽"——新增 `HotCities.kt` 人工核校的中国热门城市坐标表（59 城，含直辖市/省会/计划单列市/热门旅游城市），`geocode` 优先精确命中（"桂林"/"桂林市"/"广西桂林"都返回广西桂林 25.27/110.29，不再依赖用户输入"市"字），冷门城市才退回 Open-Meteo 在线查询；②Edge 音色面板加「试听当前音色」按钮；③角色卡头像统一用 app 图标（龙娘）；④通知栏/悬浮窗/各服务 smallIcon 统一为 app 单色图标 `ic_launcher_monochrome`（替换自绘的 ic_stat_dragon）；⑤唤醒回应词加「我在呢，主人请说」「请说吧」；⑥唤醒词模糊音等价类扩展（掰/拢/孝/肖/咳等常见 ASR 误识别字），设置页补模糊匹配说明；⑦渠道卡片标明「☁ 云端 + 模型名 + BaseURL」，本地模型区标明「📱 本地 + 当前模型 + 就绪状态」；⑧所有头像位置（含角色卡/聊天气泡/唤醒卡片）统一用白龙娘立绘 `ic_launcher_foreground`（`DragonAvatar` 无条件显示立绘）；⑨白龙娘人设加 GPT/OpenAI 自我认知（问"你是什么"时傲娇承认是 GPT 娘化）；⑩打开应用/设备动作秒响应（去掉 speakWithPersona 的几秒文案生成延迟）；⑪`<tool_call>` 文本形式工具调用过滤（`ToolCallTextFilter`，深度思考模式下不再把标记当正文显示/播报）；⑫通知栏彩色大图标 largeIcon；⑬device 播报/充电提示去除残留 w 口癖；⑭mistral-nemo 纯聊天模型状态文案说明。
- **全功能回链完整性审计与修复（2026-11-22，装机前）**：四个并行子代理审计「对话/工具、语音、UI、数据基础设施」全链路，修复高危断链：①SMALL_TALK 关键词截胡——含"白龙娘/你好"但兼有天气等实用意图时不再短路；②微信确认后先 open_app 打开微信否则必失败；③确认/取消词表补口语（好/嗯/行/发吧/别发了）且短词整句匹配防误伤；④`ToolCatalogue` 补 send_wechat_message/hail_ride（原9个漏2个，FunctionGemma 分诊看不到新工具）；⑤ToolRouter 的 open_app stage 文案补齐；⑥422「模型不支持 tools」→去掉 tools 重发一次（自填 DeepSeek 做文档失败的代码根因）；⑦normalizeApiKey 补齐向导保存与 ModelCatalogClient 自愈支链；⑧本地模型导入改为真实拷贝 content URI+算 SHA+持久化（原 uri.path 伪实现）；⑨上传图片路径/OCR 文本随消息写入 Room（原重启即丢）；⑩copyToClipboard 按实际结果提示（原假成功）；⑪Office OpenXML MIME 修正；⑫playBytes 播放失败改抛异常触发兜底（原当成功无声）；⑬音色切换不再偷偷切换激活包。**未修备查**：play 变体语音链路仍为占位（用户装 thirdParty 不受影响）、Edge 403 时钟偏移重试/known-answer test、文档/图片卡片不入库、内置包 SHA 未校验、死服务清理。
- **修复天气县级地区无法识别（2026-11-22）**：原 `weatherCities` 只认地级市白名单，「桂林市平乐县」先命中「桂林」被 geocode 查到安徽。改为优先按行政区划后缀（省/市/县/区/旗/盟）提取最具体的一级并去掉后缀（「平乐县」→「平乐」，Open-Meteo 只认裸地名），县级排在常见城市前面；过滤「市区/城区/壮族自治区」等泛词残片。
- **音乐播放控制（2026-11-22）**：`device_action` 新增 `media_play/media_pause/media_toggle/media_next/media_prev`（含 play_music 等别名），用 `AudioManager.dispatchMediaKeyEvent` 向当前音频焦点 App（如 QQ 音乐）发标准媒体键——无需签名级权限 MEDIA_CONTENT_CONTROL。本地语音识别同步加「播放/暂停/下一首/上一首」关键词（0 额度生效）。典型链路：语音/聊天 → open_app 打开 QQ 音乐 → media_* 控制播放。点歌（指定歌名）暂不支持，媒体键只作用于已有播放会话，失败时给明确提示。
- **敏感操作二次确认 + 微信发消息 / 地图打车（2026-11-22）**：新增统一二次确认闸门 `SensitiveActionManager`——有真实副作用的操作先登记待确认、用户回复「确认/发送/叫车」才执行、回复「取消」作废、2 分钟超时失效。新增工具 `send_wechat_message`（contact+message，无障碍找联系人→输入→点发送）与 `hail_ride`（destination+mode，先 `openMapRoute` 用高德/百度 URI 深链规划路线，确认后由无障碍点「叫车/导航」）；扩展 `AccessibilityBridge` 结构化节点能力（clickText/setText/waitForText/currentPackage，仅 thirdParty 变体实现）。**下单/支付仍需用户在地图 App 内确认**（涉及登录态与支付密码，无障碍不绕过）；每步失败都带具体原因（哪个界面、找不到什么）。工具白名单 9→11，单测同步。
- **修复语音音色切换无效果（2026-11-22）**：根因是 Edge-TTS 的 Sec-MS-GEC 令牌仍是旧的 v1 标准 SHA-256，微软 2025+ 升级为 v2（`CS64-SHA256` 定制哈希），导致 403、每次静默回退百度固定音色（用户切什么音色都听不出变化）。新增 `EdgeGec.kt` 按 edge-tts 官方 `drm.py` 完整移植 v2 令牌生成（含定制 SHA-256 轮常量/σ 调整、CS64 小端摘要），更新 GEC 版本为 `2-143.0.3650.75`；新增确定性单测校验令牌格式。注：本机网络对该端点有代理拦截，令牌已按官方算法生成并经格式验证，真机效果待用户自测。
- **深度思考兼容不支持推理的模型（2026-11-19）**：实测 LLM7 `codestral-latest` 收到 `reasoning_effort` 返回 400（"does not support reasoning"），`FreeModelCatalog.supportsReasoning()` 按模型能力裁掉思考字段（与 supportsTools 同思路），加单测。
- **HedgedRace 改为真竞速（2026-11-19）**：多端点竞速原来用 `awaitAll()` 等最慢候选，改成 `select` 首个成功即返回并取消其余——搜索/工具预取延迟不再被慢端点拖累。
- **DeepSeek 风格 UI 改造（2026-11-19）**：聊天页改极简对话流——AI 回复去气泡纯文本、用户灰气泡、思考面板折叠成灰条移到正文上方、深度思考/联网两 chip 移到输入栏上方、输入栏 24dp 圆角；设置页由分类网格多级跳转改为单页纵向滚动分组列表（外观/聊天/语音/网络渠道/本地模型/角色记忆/系统权限/关于），所有设置项直接可达，功能与保存逻辑全部保留。`MainActivity.kt` 1868 行、`SettingsScreenV2.kt` 1423 行。
- **语音唤醒「打开微信」秒开修复（2026-11-19）**：之前版本把「打开 App / 设备动作」意图改成交给云端 LLM 回答，导致语音唤醒说「打开微信」时思考半天、还只是"说一句"并不能真打开。现在 `ConversationEngine` 恢复本地执行——`LocalIntentClassifier` 解析出包名后直接调 `DeviceController.launchApp()`（本地秒开，0 网络），设备动作（音量/返回/截屏等）同理本地执行，失败才回退云端。`AppAliases` 别名表覆盖微信/QQ/抖音等常见 App。
- **用户头像与音色分类（2026-11-19）**：没设置用户头像时不再显示默认👑圆形图标（`BubbleRow` 加空路径判断）；本地语音包音色 chip 从「音色 1/2/3」改成中文分类标签「1·萝莉 / 2·少女 / 3·成熟 / ...」（`LocalTtsPack.speakerLabel()` 纯函数 + 单测），设置页试听 toast 同步显示分类名。
- **打开任意 App 适配（2026-11-19）**：`AppAliases` 新增 `resolveInstalled()`——从设备**已安装 App 的真实名称**动态匹配（不再只靠写死的 50+ 别名表），「打开豆包」「打开同花顺」等任意 App 都能秒开；精确匹配优先于包含匹配（避免「微信分身」抢走「微信」），最长标签优先（避免「京东」截胡「京东到家」）。`LocalIntentClassifier` 动态匹配优先、别名表兜底（某些 ROM 上写死包名可能不存在）。

## 1.1.11（versionCode 13）— 2026-11-13

中国地区本地优先对话落地：第三方版默认「本地优先」，Qwen3-0.6B 模型已随安装包内置（首次启动自动解包，不占流量）；无需联网即可开始本地对话。

- **产品定位确立**：设计目标定为「一个以语音为主要入口，支持自然语言交互、云端与本地模型、长期记忆、联网查询、日程管理和有限设备控制的 Android 个人智能管家」；技术优先级与架构三原则（ConversationEngine ≠ Agent / 工具调用必须有边界 / 模型不直接拥有系统权限）已写入 README 与 `docs/ARCHITECTURE.md`。
- **thirdParty 默认本地优先**：设置 → 本地模型默认启用，默认策略为「本地优先」——本地模型未就绪或未输出时自动回退云端；Play 变体保持云端优先，不打包 llama.cpp 本地库，也不显示设置入口。
- **内置模型装好即用**：Qwen3-0.6B-Instruct（Q4_K_M，639,446,688 B / 约 610 MiB）打包进 thirdParty 资产（`assets/localmodels/`），首次启动后台自动解包并同步做真实 SHA-256 校验，数秒内「已就绪 · 可以离线对话」；删除后不自动复活（记录删除意图），清除应用数据或改用网络下载可重建。
- **中国地区优先 ModelScope**：网络下载链路锁定固定 revision / commit，ModelScope 首选，失败自动换 Hugging Face 固定 commit 备用源；不内置任何代理或模型镜像。
- **首次下载引导只在需要联网时出现**：内置模型解包不弹任何提示；内置资产缺失或校验失败时才引导，可关闭并记忆，绝不自动开始下载。
- **设置页本地模型区完整落地**：状态卡（未下载 / 下载中 / 解包中含进度 / 已就绪）、模型选择 chips、三档策略（本地优先 / 仅本地 / 云端优先）、仅 Wi-Fi 与移动网络二次确认、暂停/删除/重新校验。
- **聊天链路接入**：本地优先未输出时回退云端、模型未就绪时首轮明确提示「这一轮先用云端」、仅本地模式下明确报错不再静默、本地回答气泡带「本地」徽标。
- **启动流程优化 + 控制台真实加载**：首次启动控制台不再提供「跳过」按钮，也删掉了假进度动画——控制台真实读取软件各项配置（渠道、工具链 9 个、出厂角色 3 个、免 Key 模型 3 个、本地模型 Qwen3-0.6B、sherpa 离线语音资产、内存/ABI/API 运行环境）逐条展示，源码目录改为静态代码文本即时展示（不再逐行生成结构树）；完整播放后自动进入配置向导，完成配置后冷启动直接进入聊天对话页，不再播放 3.5 秒开屏动画。
- **修复「今天天气」查不到 / 不按问题搜索**：搜索引擎从单一的 DuckDuckGo（中国大陆不可达）改为三级引擎链——必应国内版 → 百度 → DuckDuckGo，首个成功者生效，全失败时返回含原因的可读清单且不缓存旧错误；新增专用 `get_weather` 工具（Open-Meteo 免 Key 接口），问天气优先走实况与今明两天预报（气温/体感/湿度/风/降水概率），城市名或设备定位二选一，不再依赖搜索引擎转述；搜索摘要带入当前时间锚点，「今天/明天」等相对时间换算为绝对日期；同步修正云端工具描述、FunctionGemma 分诊目录与舞台提示（天气不再指向搜索/定位，运行时聊天中会显示「去查天气预报了…」的状态行）。
- **白龙娘形象统一为软件图标**：聊天顶栏、白龙娘气泡与「思考中」头像、聊天背景立绘水印、开屏页、欢迎页、设置页与桌面悬浮球统一改为与启动器一致的软件图标观感；「聊天外观」仍可把白龙娘头像换成任意本机图片。
- **聊天界面 QQ 化 + 聊天外观自定义**：气泡改为非对称圆角（贴近发言方头像的一角收窄）带轻微投影，宽度随内容自适应（上限约 78% 屏宽），并修复正文与时间戳同层堆叠互相压盖的问题；设置 → 聊天外观支持自定义聊天背景、自己头像（默认不显示，可自行添加、随时恢复默认）与白龙娘头像（默认软件图标），挑选的图片立即复制到应用私有目录，可随时恢复默认。
- **语音包试听修复、音色选择与下载地址**：「试听」不再走全局声源，强制用所选语音包本机合成播放，失败给出原因提示（Play 变体未含离线语音时同样提示明确）；导入时记录并展示来源文件名；多说话人模型点「音色」按钮后按需探测说话人数并提供音色切换（单说话人不显示）；语音包分区新增官方 sherpa-onnx TTS 模型发布页与项目主页链接，一键复制或打开（免 Key，国内可自行镜像加速）。
- **模型管理：自动发现 + 延迟检测**：渠道编辑框填好 Base URL 与 API Key 后，点「自动发现模型」即拉取服务端 `/models` 目录并逐个用最小对话请求（max_tokens=1）实测延迟（最多探测 40 个、并发 3 个），结果按延迟排序成可点选的模型 chips，点选即设为主模型；保存渠道后若 Key 就绪还会自动补检测一次并写回渠道卡片（显示「已发现 N 个模型 · 最快延迟」）。注意：每个模型各消耗一次真实请求额度；聚合渠道目录庞大时只测前 40 个。
- **设置页卡片化 + 「语音」独立成区**：设置分区统一包进圆角卡片（外观、聊天行为、生图、离线唤醒、聊天外观、语音、网络与隐私、关于诊断），视觉更整齐；原「语音包」分区更名为「语音」，声源 chips 按「离线声源（不联网）：系统 TTS / 本地语音包」与「在线声源（需要联网）：Edge-TTS / GPT-SoVITS」两组展示，离线在线一目了然。
- **网络代理选项**：设置 → 网络与隐私新增代理三模式——跟随系统（默认，保持旧行为）/ 强制直连 / 手动代理（HTTP 与 SOCKS5，不支持账号密码，如需鉴权建议用 Clash / v2rayNG 本地端口转发）；带连通性测试按钮（国内/国外双 204 探针，返回实测耗时）。代理在应用启动构建网络客户端时读取一次，更改后需重启应用完全生效（界面已明示）；不内置任何代理地址。
- **自定义渠道扩展**：任何 OpenAI 兼容服务都能以「自定义渠道」接入——填写名称、Base URL（不含 `/chat/completions`）、API Key 与模型（或用自动发现点选），配合权重/优先级与启停开关即可与预设渠道同池调度；国内预设 4 家（硅基流动 / DeepSeek / 智谱 / 阿里百炼）仍保留，默认停用、Key 自备。
- **分发包暂只出 arm64-v8a**：当前真机只有 arm64，APK/AAB 仅打包 arm64-v8a 原生库，发布产物由 10 个精简为 4 个（play / thirdParty 各 1 APK + 1 AAB），构建更快、体积更小；项目全部完成后加 `-PdragonAbis=arm64-v8a,armeabi-v7a,x86_64` 即可恢复其他架构与 universal APK，无需改代码。
- **设备状态播报**：WiFi / 蓝牙 / 移动数据 / 飞行模式 / 充电状态变化时，白龙娘用语音 + 通知栏提醒（如「白龙娘发现主人打开 WiFi 了，是流量不够了嘛？」）；同一批系统回调合并 1.5 秒后只播报一次，飞行模式优先、不连刷 WiFi/蓝牙关闭；「设置 → 聊天行为」可开关与试听。只读系统广播与公开设置，不申请新权限，不扫描/连接蓝牙，进程存活期间生效。
- **聊天 / 工作双导航**：主界面顶部不再用 SegmentedButton，改为 DSH 的底部导航（手机）/ 侧边导航（宽屏）——「聊天」保留白龙娘立绘、傲娇语气与默认萝莉音，只开放搜索 / 天气 / 定位工具；「工作」隐藏立绘、改用极简卡片，开放 PPT / Word / Excel 文档、生图、打开 App、音量 / 截屏等全部工具（Shizuku / 无障碍通道）。打开 App 与设备操作等本地指令也只在工作模式执行，聊天模式会明确提示切换。
- **设置页多屏拆分**：主设置页改为分类入口卡片，聊天体验、联网与生图、语音、角色与记忆、系统与权限、本地模型、关于与诊断各自成页，小屏不用再翻十几块内容找开关；系统返回键与顶栏返回按钮先回主设置页，再退出设置，所有状态与即时保存逻辑保持不变。
- **本地语音包默认萝莉音**：新导入的本地语音包在用户尚未手动选色时，合成默认使用 0 号「萝莉音」（`DEFAULT_LOCAL_LOLIP_SPKR`）；一旦在「音色」里切换过，后续始终以用户选择为准并持久化。同步移除男声音色，只保留可用中文女声与多说话人模型。
- **全部可用中文语音包分类下载**：设置 → 语音新增 10 款免 Key 中文语音包，按「官方多说话人 / Piper 轻量 / Matcha」三类分组展示（6 + 3 + 1），均不随 APK 内置；点击即可复制或打开下载地址，导入后自动校验并识别说话人数。
- **免 Key 渠道限速防封 IP**：对 Pollinations / LLM7 等无需 Key 的公共渠道增加 3 秒最小请求间隔（`throttleFreeChannel`），避免高频并发触发网关封禁；自填 Key 与付费渠道不受影响。
- **修复「聊天里查询内容不可用」**：新增零 token 的规则意图检测（天气 / 搜索 / 定位 / 画图 / 文档 / 设备操作）。本地优先时一旦命中需要工具的问题，直接跳过不支持工具调用的本地模型改走云端；「仅本地」模式则明确提示去设置里切回「云端优先」，不再让本地模型含糊地答「查不到」。云端回合开始前会先预取天气 / 搜索的真实数据并写进系统提示，免费小模型即使不主动调用工具也能答出实况；FunctionGemma 分诊把「天气」误判成搜索时，也会按规则把 `get_weather` 补回工具清单。
- **LLM7 免 Key 模型迁移**：`gpt-oss:20b`、`nemotron-3-nano:30b` 匿名请求已全部返回 401（需要 API Key），默认模型与兜底统一改为实测匿名可用且支持工具调用的 `codestral-latest`；旧配置升级时自动迁移并清除遗留冷却，避免一升级就整条渠道不可用。
- **免 Key 模型接入工作模式**：设置 → 联网与生图的「免 Key 免费模型」现在同时列出两个免 Key 渠道——首选 Pollinations（GPT-OSS 20B，支持工具调用）与备用 LLM7（`codestral-latest` 支持工具调用，`mistral-Nemo-Instruct-2407` 标注为纯聊天备选），点一下即切到对应渠道；不带工具的模型会被自动裁掉 tools（避免 400）并在界面明确提醒「工作模式用不了，请改选 GPT-OSS 20B / Codestral」。在线生图默认改为 Pollinations 免 Key 档，没有生图渠道时自动回退免 Key，于是**不填任何 Key 也能在工作模式里画图、做 PPT / Word / Excel、搜索天气、操作手机**。
- **P2P 下载确认取消**：项目内从未实现 P2P / 分块下载，模型下载维持普通 HTTP（ModelScope 优先、Hugging Face 备用）；本轮明确不再规划 P2P 形式。
- **源码完整性收口**：Android Lint 接入两变体并通过（error 36 → 0、warning 75 → 0），CI 新增 lint 任务；清理未使用资源（颜色/图标/文案）、移除 minSdk 26 下多余的版本判断、修正 Compose 状态与可访问性问题、依赖统一收敛到版本目录；中文单语资源补齐 `translatable` 标记，定位/录音/通知三处系统调用补充防竞态注记；已核对内置 Qwen3-0.6B 模型 SHA-256 与注册表一致，并在清空构建目录后从源码全量重建、单测与发布校验全部通过。
- **DSH 布局全站落地**：主界面、设置、首次向导、隐私政策、欢迎页、开屏页统一改用 DeepSeek Harness 的布局语言——顶部栏（品牌 + 标题 + 右侧操作）、宽屏左侧导航 / 窄屏底部导航、内容最大宽度（1040 / 900 / 760 / 520 dp）、16dp 圆角 + 1px 描边的分区卡片、分区标题与中性深浅色；保留白龙青品牌色、聊天立绘与头像，工作模式继续极简。设置首页在宽屏自适应两列，小屏保持单列。
- **首次向导与开屏 DSH 化**：开屏页简化为居中启动卡（头像、状态胶囊、进度），首次向导的步骤卡改成 DSH 卡片并带「已完成 / 待配置」状态胶囊；隐私页改为 DSH 顶部栏 + 分区卡片，阅读宽度限制在 760dp。
- 体积与校验：Play APK 105.8 MB / AAB 57.5 MB；thirdParty APK 768.7 MB / AAB 653.5 MB（内置模型以未压缩方式存储）。应用 README、隐私政策、离线模型计划、真机冒烟清单同步更新；Play / thirdParty 各 220 项单元测试（35 个测试类）通过，发布产物通过 SHA-256、签名与 16 KB 对齐校验，签名证书 SHA-256 `3e48950129f979a67c4c1f5b57e7484c6e23d71243af6684b85102c0c54c1bb8`。
- **GLM Provider 与模型能力注册表**：新增 `ModelCapability` 声明注册表与 `GlmProvider`，登记 GLM-5.1 / 5.2 / 5.3 / 5.3-flashx-legal 为 `declared/unverified` 候选，默认保留 `glm-4-flash`，不把未验证模型设为默认；`ApiClient` 新增探测超时与关闭非流式兜底的开关，确保“流式”是真支持；
- **模型路由薄门面**：新增 `ModelRouter`，包装现有 `ChannelPool` + `LocalInferencePolicy`，不改变现有聊天行为，为多模型任务接力预留锚点；
- **统一执行网关接口**：新增 `ExecutionGateway`，Termux 未接入时返回不可用，现有行为不变；Termux 不作为模型调度中心，GLM 独立接入 `LlmModule`；
- **架构文档**：新增 `docs/ARCHITECTURE.md`，记录当前调用图、AgentRuntime/ModelRouter 目标职责、P0–P2 迁移计划与密钥安全约束；
- **对话历史检索**：问「上次说的……」时自动跨会话检索真实聊天记录，按关键词命中打分，并把会话标题、时间、说话人一起交给模型引用；只查同一角色卡的会话，普通闲聊不触发；
- **撤销 DSH 集成**：外部 DeepSeek Harness（DSH）集成整体撤销——移除 DSH 工作台、「DSH 项目」任务系统（Room tasks 表与 `TaskManager`）、`DshExecutor` / `DshHandoff` 交接链路、`com.dsh.android` 包可见性声明及配套单测；工作模式回归文档 / 生图 / 设备等本地工具，聊天体验不受影响；

## 1.1.10（versionCode 12）— 2026-11-08

修复用户反馈的「还是网络配置有问题」，并补齐首次启动、语音唤醒和发送失败三类可见反馈。

- **免费渠道真正开箱即用**：Pollinations 改为首选（匿名免费模型 `openai-fast`，
  旧 `openai` 已变成付费档，会返回 402），LLM7 降为备用。LLM7 内置模型只保留
  实测匿名可用且支持工具调用的 `gpt-oss:20b`、`nemotron-3-nano:30b`、
  `codestral-latest`；旧配置里需要 Key 或已下线的模型升级时自动回退。
- **在线生图新增免 Key 通道**：设置 → 生图服务可在「OpenAI 兼容 / Pollinations /
  AI Horde」之间切换。Pollinations 同步出图，单 IP 45 秒 1 张、最大 768×768；
  AI Horde 使用匿名队列，支持 SDXL 1.0（默认 768px / 20 步）、Flux.1-Schnell、
  Z-Image-Turbo（512px 以内），异步轮询并在超时后取消任务。旧 OpenAI 兼容
  `/images/generations` 路径保持不变，不内置任何 Key。
- **修复免费网关 400/422**：请求序列化不再把 `content_json`、`tool_choice`、
  `max_tokens` 等 `null` 字段发给网关（免费网关会直接拒绝）；新增
  `WireShapeTest` 回归测试。流式请求遇到 400/406/415/422 或 SSE content-type
  错误且尚未输出内容时，自动退级为普通非流式请求。
- **限流不再一锁几分钟**：429 冷却改为 30 秒起步（最长 5 分钟），400/422
  冷却改为 90 秒；全池冷却时允许对免 Key 渠道做一次救急探测；设置页新增
  「重置冷却」入口。
- **发送失败必须看得见**：失败气泡、底部状态条和 Toast 同时提示，并按真实
  HTTP 状态码分类（429 / 401 / 402 / 404 / 5xx / 超时 / DNS / SSL），不再只
  显示「渠道暂时都在冷却」或静默失败。
- **首次启动控制台重做**：按顺序显示「Dragon 正在配置」「正在加载配置以及结构」
  「正在启动相关配置」「配置完成 正在启动DragonAssistant...」，代码/终端风格，保留
  结构树预览；跳过按钮 2.5 秒后出现。
- **语音唤醒必须弹提示**：说出「白龙白龙」后按「顶部悬浮卡片 → 高优先级通知 →
  Toast」三级退级提示，前台显示「正在听指令…」；后台点击卡片可拉起主界面并
  自动进入语音输入，约 15 秒自动收起，伴随 60ms 震动。
- **稳定性与合规加固（2026-11-08 二次构建）**：
  - 删除未使用的 `WRITE_SETTINGS`、`BLUETOOTH_CONNECT`，缩小 Play 权限面。
  - 备份规则改为显式排除 `sharedpref` / `database` / `file` / `external`，
    与 `allowBackup=false` 和隐私文案保持一致。
  - 本地 LLM / ONNX / llama.cpp / 离线生图开关全部关闭；`OfflineImageGenTool`
    在功能关闭时直接返回明确错误，不再有 `TODO()` 崩溃路径。
  - 删除未使用的 `AboutCard`、`AppManagementSection`、`VoiceSettingsCard`
    和 `ImageGenTool` 中重复的 Office 生成方法。
  - 修复悬浮球拖动时 `floatingView` 为空可能导致的崩溃。
  - 重写 `watchdog.sh`：修正包名/Activity、移除无效的 `am startservice`，
    改为检测、通知并引导用户打开系统页面。
  - CI 统一 Gradle 9.8.2，GitHub / GitLab / Azure 均加入单测任务。
- **渠道 Key 不再回退明文（2026-11-08 三次构建）**：
  - 新增 `ChannelKeyPolicy`，统一判定哪些字段必须加密；`SecureKeyStore`
    新增 `isEncryptedValue()` 校验。
  - 任一非空 Key 加密失败时整批拒绝保存，不再把明文写进 SharedPreferences；
    `ChannelStore.saveAll/saveChannel/upsert/remove` 返回 `Boolean`，设置页和
    引导页对保存失败给出明确提示，并暴露 `lastKeyProtectionError` 便于排查。
- **R8 / ProGuard 收紧**：删除 `-keep class com.dragonassistant.** { *; }` 全量
  保留，改为按需保留 `@Serializable` 模型、`@JavascriptInterface` 方法、
  Hilt `@EntryPoint`、JNI 入口、Room 生成类与枚举等运行时入口；两个变体
  Release + AAB 均构建通过，单测全部通过。
- **发布文档与许可补齐**：新增 `LICENSE`（保留所有权利）、
  `THIRD_PARTY_NOTICES.md`，重写 `README.md`，明确第三方组件、模型与
  渠道 Key 的使用边界。
- **离线本地模型 M1（仅 arm64-v8a）**：
  - 以 llama.cpp v0.9.0 静态链接产出 `libllama_bridge.so`（strip 后 6.29 MB，
    16 KB 页对齐，仅依赖系统库），JNI 暴露加载 / 流式生成 / 取消 / 错误接口。
  - 已在 ASUS_AI2401_A（Android 16 / arm64）真机验证：`libllama_bridge.so` 加载成功，
    Qwen2.5-1.5B Q4_K_M 模型加载成功；首 token 1.07 s，12 段/18 字用时 1.71 s，
    取消后可在同一进程内再次生成；未加载模型时返回明确错误。
  - 同步修复流式中文边界：原生侧缓存不完整 UTF-8 字节，避免半个汉字交给 JVM
    导致乱码或 CheckJNI 崩溃。
  - 新增 `LlamaBridge`、`LocalLlmEngine`、`LocalPromptBuilder`（Qwen2.5 ChatML）
    与 `LocalLlmConfig`。
  - 新增 `scripts/build_native.ps1`，普通 Gradle 构建不要求 NDK；原生库缺失
    时 `LlamaBridge.ensureLoaded()` 返回 false，不会抛 `UnsatisfiedLinkError`。
  - 开发验证模型 Qwen2.5-1.5B-Instruct Q4_K_M（1,117,320,736 字节，
    SHA-256 `6a1a2eb6d15622bf3c96857206351ba97e1af16c30d7a74ee38970e434e9407e`）
    只保存在 `.model_archives`，不随 APK 分发。
- **离线本地模型 M2（模型注册 / 下载 / 校验 / 存储）**：
  - 新增 `LocalModel` 注册表，模型首选源固定到 Hugging Face commit
    `91cad51170dc346986eccefdc2dd33a9da36ead9`，禁止浮动 `main` 地址；
    记录真实字节数、SHA-256、内存门槛、许可与来源。
  - 国内备用源为 ModelScope 上的 Qwen 官方仓库：Hugging Face 连接失败时
    自动切换，文件最终仍以同一 SHA-256 校验；下载一开始就显示进度，
    不再出现「点了下载但界面没反应」。
  - 记住上次成功的下载源：ModelScope 续传成功后，下次暂停/继续优先走
    ModelScope，不再先等 Hugging Face 15 秒连接超时。
  - 新增 `LocalModelManager`：下载到 `filesDir/models/<modelId>/`，先写 `.part`，
    支持 HTTP Range 断点续传、暂停、删除、重新校验；整文件 SHA-256 通过后才
    原子重命名并写入 `manifest.json`，损坏文件自动删除并提示重新下载。
  - 下载默认仅 Wi-Fi；移动网络需二次确认；存储空间不足、网络策略限制、
    断网/超时均给出中文可执行提示。
  - 新增 `ModelDownloadService`（`dataSync` 前台服务），只在 `thirdParty` 清单
    声明 `FOREGROUND_SERVICE_DATA_SYNC`；Play 变体不声明、不启动。
  - `libllama_bridge.so` 移入 `src/thirdParty/jniLibs/`，Play APK/AAB 不再打包
    该原生库，进一步缩小体积并避免分发未启用的推理组件。
- **离线本地模型 M3（设置页）**：
  - 设置页新增「本地模型」分区：运行环境 / ABI / 设备内存 / 加载状态、
    启用开关、三档对话策略（云端优先 / 本地优先 / 仅本地）、下载进度、
    暂停 / 继续 / 重新校验 / 删除 / 释放内存、仅 Wi-Fi 开关、来源与许可链接。
  - 所有状态由 `LocalModelManager` 的 `StateFlow` 驱动，退出设置页再回来
    仍能看到下载进度；Play 变体整个分区不显示（`ENABLE_LOCAL_LLM=false`）。
- **离线本地模型 M4（聊天接入）**：
  - `ConversationEngine.runCloudTurn()` 在调用云端 `ToolRouter` 前按策略尝试本地；
    新增 `LocalChatEngine` 与 `LocalPromptAdapter`（Wire→ChatML、历史裁剪、
    角色卡保留、离线说明）。
  - 「本地优先」仅在尚未输出任何字符时允许回退云端；已输出后不换渠道，
    避免同一气泡拼接两个来源。「仅本地」在模型未就绪时明确提示，不偷偷联网。
  - 本地回复通过现有 `StreamSink` 流式渲染，气泡显示「本地」徽标；
    历史恢复不保留该标记。本地生成串行执行（Mutex），避免多个模型实例。
  - `LocalLlmConfig.ENABLED` 改为读取 `BuildConfig.ENABLE_LOCAL_LLM`：
    `thirdParty=true`、`play=false`。
- **唤醒回应不再沉默（2026-11-08 语音构建）**：
  - 唤醒句里没有指令时，白龙娘会随机念一句可自定义的回应词，再继续听指令；
    一口气说「白龙白龙，打开设置」时不会抢话，直接执行后半句。
  - 「设置 → 离线唤醒」新增回应词开关与文本编辑，支持每行一句、最多 8 句；
    前后台唤醒统一进入听指令模式，后台也会念回应。
  - TTS 静音改由 `WakeUpService` 监听 `DragonTtsEngine.speakState` 统一管理，
    不再依赖 `MainActivity` 生命周期，也不会把指令模式重置回守夜。
- **语音包在线 / 本地替换**：
  - Edge-TTS 音色支持从微软官方接口拉取全部中文音色（普通话 / 台湾 / 粤语），
    设置页点选即生效，不需要 Key。
  - 新增本地离线语音包：支持 sherpa-onnx VITS / Matcha 的 `.zip` / `.tar.bz2` /
    `.tar.gz`，设置页可导入、选中、试听、删除；模型只保存在本机，不上传。
  - 本地语音包合成失败自动回退系统 TTS；导入解压限制 320 MB / 1200 个文件，
    拒绝路径穿越和符号链接。
- 保留 1.1.9 的悬浮球崩溃修复、短按菜单修复、崩溃日志和文件读写策略。
- JVM 单测 **138 项、23 个测试类、0 失败**（Play / thirdParty 各一遍）；
  M1 仪器测试 **2 项通过**（ASUS_AI2401_A）。Release APK/AAB 已重新构建、
  签名、16 KB 对齐并更新 SHA-256。

## 1.1.9（versionCode 11）— 2026-11-07

修复悬浮球在 Android 16 上导致应用启动崩溃。

- **崩溃根因**：`floating_dragon_window.xml` 的按钮背景/前景使用
  `?attr/selectableItemBackgroundBorderless`（AppCompat 属性），但应用主题继承
  `android:Theme.Material.NoActionBar`，没有定义该属性。Android 16 在
  `ImageView` 初始化时解析主题属性失败，抛出 `InflateException`；
  `FloatingWindowService.onCreate` 未捕获，进程被系统杀死。
- **修复**：改用框架属性 `?android:attr/selectableItemBackgroundBorderless`；
  `FloatingWindowService` 对 inflate 增加兜底，创建失败时只停止悬浮球服务并
  记录日志，不再拖垮整个应用；`onStartCommand` 增加空值保护，避免二次崩溃。
- **悬浮球菜单**：修复 `OnTouchListener` 始终返回 `true`、导致短按无法触发
  `OnClickListener` 的问题；短按改为调用 `performClick()`，菜单可正常展开。
- **真机验证**：ASUS_AI2401_A（Android 16 / SDK 36）授权悬浮窗后悬浮球正常显示，
  短按可展开语音 / 打开主界面 / 设置，点设置能进入设置页，未出现 `InflateException`；
  未授权时服务保持运行但不显示悬浮球。
- 新增 `docs/CRASH_LOG_GUIDE.md` 与 `scripts/capture_crash.ps1`，说明崩溃日志
  位置（应用私有 `files/crash_logs`）、App 内分享入口和 USB 抓取方式。
- JVM 单测 Play / thirdParty 各 85 项、13 个测试类、0 失败；Release APK/AAB
  重新构建、签名、对齐并更新校验和。

## 1.1.8（versionCode 10）— 2026-11-06

把「所有文件访问」接入实际功能：生成文件可以保存到本地，聊天可以读取本地文本文件。

- **保存生成文件**：图片、Word / Excel / PPT 卡片新增「保存到本地」。
  `thirdParty` 且已授权所有文件访问时写入 `下载/DragonAssistant/`；
  Play 版或未授权时自动回退系统下载目录（MediaStore），不需要广泛存储权限；
  Android 9 及以下先申请旧版写存储权限。重名自动追加 `(1)` / `(2)`，
  成功显示完整保存位置，失败显示具体原因。
- **读取本地文本文件**：输入栏新增 📎，通过系统文件选择器读取你主动选择的
  txt / md / csv / json / xml / 日志 / 代码等文本文件；发送前弹窗预览，
  可以连同当前输入的问题一起发送。限制 2 MB / 6000 字，支持 UTF-8 / UTF-16 BOM，
  非 UTF-8 文本回退 GB18030。
- **历史显示**：导入文件的消息在历史中只显示标题行，不在聊天气泡铺满整段
  文件内容；数据库仍保留完整内容，后续追问仍可使用。
- **模型侧裁剪**：普通消息单条上限仍为 3000 字；本地导入文件放宽到 7000 字，
  避免预览说 6000 字、模型实际只看到 3000 字。
- 设置页文件访问说明、应用内隐私说明、`PRIVACY.md`、构建文档和真机清单同步更新。
- 新增 `LocalFileStoreTest`，两个变体各 85 项、13 个测试类 JVM 单测全部通过。
- 说明：保存/读取、Android 9 旧版权限和 Play 版 MediaStore 回退仍需真机复测。

## 1.1.7（versionCode 9）— 2026-11-06

补充位置与文件访问权限。

- **位置权限**：设置 → 权限管理新增位置权限状态与授权入口，支持精确/大致位置。
- **本地天气 / 附近搜索**：联网模型新增 `get_location` 工具；用户询问本地天气、
  附近地点或周边服务时，读取一次经纬度并尝试解析城市，再交给联网搜索。
  定位结果只在本次工具调用中使用，不写入聊天记录或长期记忆，也不持续定位。
- **所有文件访问**：设置 → 权限管理新增「所有文件访问」状态与授权入口。
  仅 `thirdParty` 变体声明 `MANAGE_EXTERNAL_STORAGE`；Play 版为审核合规
  不声明该权限，设置页会显示「当前版本不提供」。
- Android 10 及以下使用旧版 `READ/WRITE_EXTERNAL_STORAGE`，Android 11+
  跳转系统「所有文件访问」页面授权。
- 隐私政策、应用内权限说明与真机测试清单同步更新。

## 1.1.6（versionCode 8）— 2026-11-06

修复审计报告中的全部 P0 问题，重点是「UI 上有、实际没有」。

- **长期记忆管理真正可用**：设置 → 记忆管理的「清空 / 导出 / 导入」不再是空按钮。
  清空会二次确认并删除当前角色与全局记忆；导出生成 JSON 到
  `cacheDir/dragon_memory/`，通过 FileProvider 分享；导入使用系统文件选择器，
  按内容去重并提示新增/跳过数量，失败时显示具体原因。
- **15 个设置开关全部接通**：主题跟随系统、字体缩放、界面动画、紧凑布局、
  消息时间、头像、自动滚动、保存聊天记录、历史保留天数、触感反馈、回车发送、
  自动连接唤醒、移动数据、网络日志、退出清理缓存。设置读写统一收敛到
  `AppSettings`，不再出现设置页与主界面默认值不一致。
- **聊天历史恢复**：主界面按当前会话 ID 从 Room 加载历史消息并映射成气泡；
  当前会话 ID 写入 SharedPreferences，重启后继续同一段对话。顶部新增「新对话」，
  忙碌时给出提示而不是静默忽略。
- **修复当前用户消息重复注入**：新增 `ChatContextBuilder`，按消息 ID 过滤历史中的
  当前用户消息，模型每轮只会收到一次用户原话。
- **修复长期记忆提取**：改为只从用户输入提取，一次输入最多生成一条，按
  「偏好 > 事实 > 约定 > 经历」选择类型，并按规范化文本去重。
- **OCR 隐私修正**：截屏识别出的「屏幕文字」只在当前这一条截屏气泡里显示，
  写入聊天记录前会被剔除，也不会随历史发给模型；工具调用路径不再触发 OCR。
- **移除半成品聊天附件**：删除未接通的附件参数和「把本地路径当文本发给模型」的
  分支；当前版本不承诺聊天图片附件。
- **其他设置落地**：关闭「保存聊天记录」时改用进程内临时上下文，不写 Room；
  移动数据限制覆盖 `ApiClient` 与联网搜索；网络日志只记录方法/URL/状态/耗时，
  不记录 Header 或 Body；关闭动画时停止桌宠呼吸动画。「重置所有设置」会保留
  当前会话与首次引导状态，不删除聊天记录和长期记忆。
- 新增 `ChatContextBuilderTest`、`MemoryExtractorTest`、`MemoryBackupCodecTest`、
  `OcrTextFilterTest`，每个变体 67 项 JVM 单测全部通过。
- 说明：本轮已完成构建、签名与校验和；记忆导入导出、主题缩放、历史恢复、
  OCR 隐私等仍需要真机复测，详见 `docs/DEVICE_SMOKE_TEST.md`。

## 1.1.5（versionCode 7）— 2026-11-06

国内网络也能一键填好自己的模型渠道。

- 设置 → 联网渠道新增「国内渠道预设」：DeepSeek、硅基流动、智谱 GLM、
  通义千问（百炼）四个 OpenAI 兼容模板，点一下自动填好 Base URL、模型和标签。
- 预设只提供模板，不内置任何 Key、代理或镜像；未配置的渠道填入自己的
  Key 并保存后会自动启用，避免在国内继续被境外免费网关拖慢。
- 出厂渠道补上智谱和通义千问（默认停用）；老用户不受影响，可从预设卡片
  一键添加，已有渠道会显示「待填 Key / 已配置」并直接打开编辑。
- 修复「添加渠道」按钮点击后没有编辑框的问题；现在会打开空白表单。
- 未配置的渠道填入 Key 保存后自动启用；用户主动停用的渠道保持停用。
- 新增 `DomesticProviderPresetsTest`，校验预设 ID、HTTPS 地址、免 Key 泄漏
  和启用条件。
- 修复已授予 Shizuku / 无障碍权限仍打不开 QQ 等 App：Manifest 补上
  `MAIN` / `LAUNCHER` 与 `LEANBACK_LAUNCHER` 包可见性查询；打开 App 改为
  「系统 Intent → Shizuku shell → 无障碍桌面图标点击」三级回退，失败时
  返回每一级的真实原因，不再只说「是不是没装」。
- 新增 `AppAliases` 统一 App 名称解析，按最长别名匹配：QQ音乐不会被 QQ
  截胡，企业微信不会被微信截胡，京东到家不会被京东截胡。
- 设置 →「设备控制」显示无障碍 / Shizuku 状态，可直接请求 Shizuku 授权、
  刷新状态并「测试打开 QQ」，结果文字与真实启动行为一致。
- 补齐工具执行的可见结果：聊天中显示当前工具阶段，图片、截图、PPT / Word /
  Excel 以卡片或文件行呈现；工具失败、空回复、轮数耗尽都会返回明确原因。
- 悬浮球语音按钮改为直接打开主界面并触发语音输入，启动失败时 Toast 显示
  原因，不再只发一个无人接收的广播。
- 新增 `AppAliasesTest`；Play 与 thirdParty 两个变体各 42 项 JVM 单测全部通过。

## 1.1.4（versionCode 6）— 2026-11-05

模型网络延迟检测，选模型前先看它到底快不快。

- 设置 → 联网渠道新增「模型网络延迟」：LLM7 主渠道和 Pollinations 兜底
  各有一行测速结果，点击「测速」会发送一次最小真实对话，显示本次响应耗时。
- 渠道卡片显示「对话平均」延迟（最近真实对话的平滑平均值），也可以手动
  「测速 / 重测」；结果同时给出本次耗时与平均值，方便横向比较。
- 测速失败时显示简短原因（限流 429、鉴权失败、超时、域名解析失败等），
  不再把整段 HTTP 错误体糊到界面上。
- 测速请求单独限制 45 秒超时，慢网关不会让按钮一直转圈；测速结果只影响
  当前设置页展示，不会反复抬高渠道调度权重。
- 新增 `ChannelPool.formatLatency()` 与 `probeErrorText()` 单测。

## 1.1.3（versionCode 5）— 2026-11-05

内置免费模型，装好 App 不填 Key 也能直接联网对话。

- 新增 LLM7 免 Key 免费渠道，内置 GPT-OSS 20B、DeepSeek V4 Flash、GLM 5.3
  Flash、MiniMax M2.7、Nemotron 3 Nano、Codestral 六个模型，可在设置页一键切换。
- Pollinations 继续作为兜底：LLM7 限流（429）或不可用时自动切换，不需要手动改配置。
- 渠道新增 `requiresKey` 标记；免 Key 渠道直接参与调度，请求头不再发送假的
  `Authorization: Bearer`，避免公共网关把占位 Key 当成无效凭据。
- 旧版本 `no-key-needed` 占位渠道会自动迁移为空 Key 的免 Key 渠道，旧模型别名
  `openai` 迁移为 `openai-fast`。
- 首次向导第 4 步改为「联网模型」：内置模型点一下就能用，也可以继续填自己的 Key。
- 设置页新增免费模型卡片，显示当前模型、冷却状态和切换入口。
- 隐私政策补充 LLM7 / Pollinations 的数据去向和悬浮窗权限说明。

## 1.1.2（versionCode 4）— 2026-11-05

修复「所有渠道都在冷却」导致无法发送消息的问题。

- 未填写 API Key 的渠道不再参与请求，避免 401 后把整池渠道锁死；默认渠道
  未配置时保持停用，只保留免 Key 的 Pollinations 作为兜底。
- 重新保存 Key 或重新启用渠道会立即清零该渠道的冷却与失败次数，不用再等一小时。
- 401/403 的冷却时间从 1 小时缩短到 10 分钟。
- 设置页新增「重置冷却」按钮；渠道卡片显示「未配置 / 冷却中 / 可用」状态。
- 渠道全灭提示改为人类可读文案（如「最快 2 分 5 秒后恢复」），不再显示原始时间戳。
- 修复渠道重试时用磁盘旧数据覆盖内存冷却状态的问题。

## 1.1.1（versionCode 3）— 2026-11-05

修复离线唤醒「能检测、不能对话」的链路问题。

- `WakeUpService` 统一负责唤醒词监听和唤醒后的指令收音；`DragonVoiceService`
  只保留 TTS/兼容入口，不再与离线唤醒同时占用麦克风。
- 前台唤醒后自动进入「正在听指令」，说完一句即发送到聊天；支持
  「白龙白龙，打开设置」这类一口气指令。
- 后台唤醒时通知栏显示「已唤醒」，点按通知打开 App 后自动开始语音输入。
- 开机自启从 `DragonVoiceService` 改为 `WakeUpService`，重启后离线唤醒仍生效。
- 指令文本会去掉唤醒词和首尾标点；新增 `WakeWordStore.stripWakeWords` 单测。
- TTS 朗读期间暂停唤醒解码，避免回复中的「白龙娘」触发自唤醒；异常退出时
  最多 120 秒自动恢复。
- 唤醒服务通知会从「正在加载模型」正确切换为「守夜中」，并在指令识别、
  后台唤醒时显示对应状态。

## 1.1.0（versionCode 2）— 2026-11-05

首个可安装的完整预览版，重点是把「能编译」变成「能启动、能说话、能离线唤醒」。

### P0 构建与运行阻塞

- 内置中文流式 sherpa-onnx 模型四件套（int8）到 `app/src/main/assets/sherpa/`：
  `encoder.onnx` / `decoder.onnx` / `joiner.onnx` / `tokens.txt`。
- 实现真实的 `SherpaAsrBackend`：懒加载、端点检测、异常回退，模型缺失时自动退回
  `NoopAsrBackend`，启动不会 ANR 或崩溃。
- 使用官方 `sherpa-onnx-static-link-onnxruntime-1.13.5.aar`，避免与
  `onnxruntime-android` 的 `libonnxruntime.so` 重复打包；排除 32 位 x86 ABI。
- 移除 Apache POI 5.3.0（依赖 `java.awt` / `xml-apis` / `stax-api`，Android 上不可用），
  改用纯 Kotlin OOXML 写入器生成 DOCX / XLSX / PPTX，APK 体积和崩溃风险同时下降。
- 清理无效的 `MEDIA_PROJECTION` 权限声明；确认 `RECORD_AUDIO`、
  `FOREGROUND_SERVICE_MICROPHONE`、Termux `RUN_COMMAND` 等权限存在于合并清单。

### P1 首次启动体验

- 新增五步首次启动向导：录音/通知 → 无障碍/设备管理员 → 离线唤醒模型 →
  API Key → TTS 音源；每一步都可跳过，拒绝权限只降级、不阻塞。
- API Key 改为 Android Keystore + AES/GCM 加密存储，旧版明文 Key 自动迁移。
- 渠道编辑改为预填原值、保留未修改字段，Key 输入框默认掩码显示。
- 模型缺失、录音权限缺失、前台服务启动失败都有明确的通知栏/Toast 提示。

### P2 稳定性

- 修正 Room v3 迁移：补齐 `layer`、`accessCount`、`lastAccessedAt`、`embedding`
  四列，并让实体默认值与迁移 SQL 一致；取消升级路径的静默清库，
  只在降级安装时允许 destructive fallback。
- `TtsPlaybackService` 重写：服务级协程、音频焦点申请/放弃、
  MediaPlayer 在完成/错误/销毁时必定 `release()`、合成失败回退系统 TTS。
- OCR 与截屏 Bitmap 所有权明确：缩放临时图、截图在 OCR 结束后回收；
  截屏保存/编码失败会返回错误而不是让协程永久挂起；增加 15 秒超时。
- 文档生成与 OCR 统一捕获 `Throwable`（含 `OutOfMemoryError`），避免大文件拖垮进程。
- 修复 PPTX 的 XML 声明前残留缩进、导致 Office 无法打开的问题；新增
  `OfficeDocumentWriterTest` 验证 DOCX / XLSX / PPTX 的 zip 部件与 XML 合法性。

### P3 发布与分发

- R8 规则补齐 sherpa JNI、ONNX Runtime、TensorFlow Lite、ML Kit、Room、Hilt、
  kotlinx.serialization 等保留项；移除 POI 相关规则。
- Release 签名改为从 `keystore.properties` / 环境变量读取，密码不再写死在构建脚本。
- 启用按 ABI 拆包（arm64-v8a / armeabi-v7a / x86_64 + universal），
  Google Play 使用 AAB 自动拆分。
- 新增应用内「隐私政策与权限说明」页面、根目录 `PRIVACY.md`、
  Fastlane 元数据、`docs/BUILD_AND_RELEASE.md` 与 `scripts/build_release.ps1`、
  `scripts/test_unit.ps1` 发布/测试脚本。
- 版本号提升到 `1.1.0` / `versionCode 2`。

### P4 体验增强（已完成部分）

- 联网搜索增加 30 分钟 TTL 缓存（最多 100 条），重复查询不再重复抓取
  DuckDuckGo、也不再重复调用摘要模型；网络异常结果不缓存。
- 支持自定义唤醒词：设置 → 离线唤醒，可保存多个词（逗号分隔），运行中的
  `WakeUpService` 会自动重载。
- 统一唤醒与语音输入：`WakeUpService` 同时负责离线唤醒和指令收音，
  `DragonVoiceService` 只保留 TTS/兼容入口，避免两个前台服务同时抢占麦克风。
- 唤醒后直接进入对话：前台时自动进入「正在听指令」并把识别文本发进聊天；
  后台时通知栏显示「已唤醒」，点按后自动开始语音输入。
- 开机自启改为启动 `WakeUpService`，重启后离线唤醒仍然生效。
- TTS 朗读期间自动暂停唤醒解码，避免回复里的「白龙娘」触发自唤醒。
- 新增本地崩溃日志：捕获未处理异常，并在 Android 11+ 读取历史崩溃/ANR/低内存
  退出原因，写入应用私有目录，最多保留 20 份；设置 → 关于与诊断可分享或清空，
  不会自动上传。
- `OfficeDocumentWriterTest` 之外新增 `WakeWordStoreTest`，覆盖唤醒词解析、
  去重、大小写/空格归一化与数量上限。
- 文档生成改用纯 Kotlin OOXML 后耗时已很短，暂不增加进度通知。
- 流式 TTS 需要额外音频管线，留待后续版本。

### 已知限制

- 真机全链路冒烟测试仍需在实体设备上执行（本环境没有连接 Android 设备）。
- 首次使用 ML Kit OCR / Edge-TTS 时需要联网下载模型或请求服务。
- Play 变体不含无障碍服务，设备控制能力受限；完整设备控制请使用 thirdParty 变体。
