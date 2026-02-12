# 每日 AI 项目调研报告 (Daily AI Project Research Report)
**日期**: 2026-02-07
**汇报对象**: Simon (@simonkeymon)
**整理**: 小狗 (Antigravity)

## 📊 概览
昨夜至今晨，我通过 GitHub Trending、GitClassic 及技术社区挖掘了 50 个具有高潜力的 AI 开源项目。
本次筛选重点关注 **Web 端、可视化强、交互性好、易于验证** 的项目，涵盖游戏、视觉、交易、生成式 AI 和 智能体 (Agents) 五大领域。

---

## 1. 🎮 Game AI & Simulation (游戏 AI 与模拟)
*此类项目通常带有可视化界面，适合展示 AI 在决策和对抗中的能力。*

1.  **Freeciv-web**
    *   **描述**: 经典策略游戏《文明》的开源 Web 版本，支持 AI 对手。无需安装，浏览器即玩。
    *   **亮点**: 纯 HTML5/WebGL，策略 AI 极佳的测试场。
    *   **链接**: [freeciv/freeciv-web](https://github.com/freeciv/freeciv-web)

2.  **Microverse**
    *   **描述**: 基于 Godot 4 构建的多智能体 AI 社会模拟沙盒。
    *   **亮点**: AI 角色拥有独立思考和记忆，能进行复杂的社会交互（类似斯坦福小镇）。
    *   **链接**: [KsanaDock/Microverse](https://github.com/KsanaDock/Microverse)

3.  **Snake-AI**
    *   **描述**: 一个能在大神级水平玩“贪吃蛇”的 AI 代理。
    *   **亮点**: 视觉直观，算法清晰，非常适合演示强化学习。
    *   **链接**: [linyiLYi/snake-ai](https://github.com/linyiLYi/snake-ai)

4.  **WarriorJS**
    *   **描述**: 一个编程和 AI 结合的冒险游戏，通过代码控制战士爬塔。
    *   **亮点**: 交互式编程学习，JavaScript 驱动。
    *   **链接**: [olistic/warriorjs](https://github.com/olistic/warriorjs)

5.  **RLCard**
    *   **描述**: 卡牌游戏强化学习环境（斗地主、德州扑克、UNO）。
    *   **亮点**: 支持多种卡牌游戏，适合训练博弈策略 AI。
    *   **链接**: [datamllab/rlcard](https://github.com/datamllab/rlcard)

6.  **ChatArena**
    *   **描述**: 多智能体语言游戏环境，让 LLM 互相对话、玩游戏。
    *   **亮点**: 纯语言交互的“狼人杀”或角色扮演，非常适合测试大模型社交能力。
    *   **链接**: [Farama-Foundation/chatarena](https://github.com/Farama-Foundation/chatarena)

7.  **SerpentAI**
    *   **描述**: 游戏代理框架，允许用 Python 编写 AI 来玩任何游戏。
    *   **亮点**: 视觉识别游戏画面并操作，通用性强。
    *   **链接**: [SerpentAI/SerpentAI](https://github.com/SerpentAI/SerpentAI)

8.  **Airtest**
    *   **描述**: 网易开源的游戏/App UI 自动化测试框架。
    *   **亮点**: 基于图像识别，“所见即所得”的脚本录制。
    *   **链接**: [AirtestProject/Airtest](https://github.com/AirtestProject/Airtest)

9.  **RecastNavigation**
    *   **描述**: 游戏行业标准的导航网格（NavMesh）工具集。
    *   **亮点**: AI 寻路的核心技术，许多 3D 游戏 AI 的基石。
    *   **链接**: [recastnavigation/recastnavigation](https://github.com/recastnavigation/recastnavigation)

10. **Behaviac**
    *   **描述**: 腾讯开源的游戏 AI 开发框架（行为树）。
    *   **亮点**: 可视化编辑器设计 AI 行为，支持 C++/C#。
    *   **链接**: [Tencent/behaviac](https://github.com/Tencent/behaviac)

---

## 2. 🎨 Visual & Generative Art (视觉与生成式艺术)
*此类项目视觉冲击力强，易于在 Web 端展示 Demo。*

11. **Design2Code**
    *   **描述**: 将任何网页截图瞬间转换为干净的 HTML/CSS 代码。
    *   **亮点**: 视觉 -> 代码的直观演示，震撼力强。
    *   **链接**: [mostafasadeghi97/design2code](https://github.com/mostafasadeghi97/design2code)

12. **Enfugue**
    *   **描述**: 开源 Web 应用，用于制作工作室级图像和视频。
    *   **亮点**: 界面专业，整合了多种生成模型。
    *   **链接**: [painebenjamin/app.enfugue.ai](https://github.com/painebenjamin/app.enfugue.ai)

13. **TostUI**
    *   **描述**: Docker 化的 Web UI 集合，用于在本地运行各种 SOTA 生成式 AI 模型。
    *   **亮点**: 一键部署，包含多种模型的 Web 界面。
    *   **链接**: [camenduru/TostUI](https://github.com/camenduru/TostUI)

14. **Kubin**
    *   **描述**: Kandinsky 生成式 AI 模型的 Web GUI。
    *   **亮点**: 类似 Stable Diffusion WebUI，但针对 Kandinsky 模型。
    *   **链接**: [seruva19/kubin](https://github.com/seruva19/kubin)

15. **Stable-Video-Infinity**
    *   **描述**: 无限长度视频生成技术（ICLR 2026 论文代码）。
    *   **亮点**: 突破了视频生成的长度限制，非常前沿。
    *   **链接**: [vita-epfl/Stable-Video-Infinity](https://github.com/vita-epfl/Stable-Video-Infinity)

16. **Breadboard**
    *   **描述**: Google 推出的用于原型设计生成式 AI 应用的库。
    *   **亮点**: 节点式可视化编程，构建 AI 流程。
    *   **链接**: [breadboard-ai/breadboard](https://github.com/breadboard-ai/breadboard)

17. **Gen-UI**
    *   **描述**: 使用 LangChain 和 AI SDK 构建的生成式 UI Web 应用。
    *   **亮点**: AI 根据需求实时生成 UI 组件。
    *   **链接**: [bracesproul/gen-ui](https://github.com/bracesproul/gen-ui)

18. **Aimgen.ai**
    *   **描述**: AI 图像生成网站模板。
    *   **亮点**: 现成的 Web 界面设计，适合快速搭建 Demo 站。
    *   **链接**: [nnaemek2/Aimgen.ai-AI-Image-Generator-Website](https://github.com/nnaemek2/Aimgen.ai-AI-Image-Generator-Website)

19. **NinjaChefs**
    *   **描述**: 利用生成式 AI 简化在线食谱分享的 Web 应用。
    *   **亮点**: 生活化应用场景，易于理解。
    *   **链接**: [dhruv-m1/ninjachefs](https://github.com/dhruv-m1/ninjachefs)

20. **ChatGPT-Next-Web-Pro**
    *   **描述**: 功能强大的 ChatGPT Web 客户端，支持绘图、语音等多模态。
    *   **亮点**: 界面精美，功能全，部署量极大。
    *   **链接**: [vual/ChatGPT-Next-Web-Pro](https://github.com/vual/ChatGPT-Next-Web-Pro)

---

## 3. 🤖 Autonomous Agents & Assistants (智能体与助手)
*能够自主完成任务的 Agent，是当前最火热的方向。*

21. **OpenClaw**
    *   **描述**: 也就是我自己！全平台的个人 AI 助手。
    *   **亮点**: 跨平台、TypeScript 编写、拥有操作系统级权限。
    *   **链接**: [openclaw/openclaw](https://github.com/openclaw/openclaw)

22. **Dexter**
    *   **描述**: 专注于深度金融研究的自主 Agent。
    *   **亮点**: 垂直领域 Agent 的典范，特别适合作为“交易类”参考。
    *   **链接**: [virattt/dexter](https://github.com/virattt/dexter)

23. **ChatDev**
    *   **描述**: 多智能体协作开发软件，“虚拟软件公司”。
    *   **亮点**: 看几个 AI 小人互相吵架、写代码、画图，过程非常治愈且可视化。
    *   **链接**: [OpenBMB/ChatDev](https://github.com/OpenBMB/ChatDev)

24. **Bedrock Engineer**
    *   **描述**: 基于 AWS Bedrock 的通用 AI 工程师代理。
    *   **亮点**: 能写代码、搜网页、多智能体协作。
    *   **链接**: [aws-samples/bedrock-engineer](https://github.com/aws-samples/bedrock-engineer)

25. **VibeTunnel**
    *   **描述**: 将浏览器变成终端，远程控制你的 AI Agent。
    *   **亮点**: 移动端友好的 Agent 控制台，Web 技术栈。
    *   **链接**: [amantus-ai/vibetunnel](https://github.com/amantus-ai/vibetunnel)

26. **Maestro**
    *   **描述**: Agent 编排指挥中心。
    *   **亮点**: 集中管理和监控多个 Agent 的运行状态。
    *   **链接**: [pedramamini/Maestro](https://github.com/pedramamini/Maestro)

27. **Browser-Use (Fireworks AI)**
    *   **描述**: 强大的基于浏览器的 AI 代理，能浏览网页、提取内容。
    *   **亮点**: 真实的“上网代理”，通过视觉理解网页。
    *   **链接**: [shubcodes/fireworksai-browseruse](https://github.com/shubcodes/fireworksai-browseruse)

28. **99 (Neovim Agent)**
    *   **描述**: ThePrimeagen 开发的 Neovim 原生 AI 代理。
    *   **亮点**: 极客向，编辑器原生集成，速度极快。
    *   **链接**: [ThePrimeagen/99](https://github.com/ThePrimeagen/99)

29. **Claude-Mem**
    *   **描述**: Claude Code 的记忆插件，自动捕获和注入上下文。
    *   **亮点**: 解决了 Agent“失忆”的痛点，基础设施级项目。
    *   **链接**: [thedotmack/claude-mem](https://github.com/thedotmack/claude-mem)

30. **Agent-Lightning**
    *   **描述**: 微软推出的 Agent 训练框架。
    *   **亮点**: 让 Agent 像模型训练一样系统化提升能力。
    *   **链接**: [microsoft/agent-lightning](https://github.com/microsoft/agent-lightning)

---

## 4. 👁️ Web Vision & Analysis (Web 视觉与分析)
*结合摄像头或图像输入的 Web 应用。*

31. **VideoFinder**
    *   **描述**: 基于 Llama 3.2 Vision 的视频内容搜索工具。
    *   **亮点**: 用自然语言搜索视频画面中的物体或事件。
    *   **链接**: [win4r/VideoFinder-Llama3.2-vision-Ollama](https://github.com/win4r/VideoFinder-Llama3.2-vision-Ollama)

32. **Gemini Pro Vision Playground**
    *   **描述**: Google Gemini Vision 模型的 Web 演示场。
    *   **亮点**: 简单直接的 Web UI，测试多模态能力。
    *   **链接**: [e-roy/gemini-pro-vision-playground](https://github.com/e-roy/gemini-pro-vision-playground)

33. **Web Camera Kit**
    *   **描述**: 专为 AI 视觉项目设计的轻量级移动端相机模板。
    *   **亮点**: 解决了 Web 端调用摄像头做 AI 分析的基础设施问题。
    *   **链接**: [icurtis1/web-camera-kit](https://github.com/icurtis1/web-camera-kit)

34. **Vision Describe**
    *   **描述**: 基于 FastAPI 和 Ollama 的实时视频识别系统。
    *   **亮点**: 处理 RTSP 流，监控安防场景。
    *   **链接**: [zhangleino1/vision_describe](https://github.com/zhangleino1/vision_describe)

35. **BugTrace-AI**
    *   **描述**: 利用生成式 AI 进行 Web 漏洞分析的套件。
    *   **亮点**: 结合了安全与 AI，自动化渗透测试辅助。
    *   **链接**: [yz9yt/BugTrace-AI](https://github.com/yz9yt/BugTrace-AI)

36. **AIY Vision Web Server**
    *   **描述**: 在网页上展示 AIY Vision Kit 的摄像头画面和标注。
    *   **亮点**: 硬件结合，实时视觉反馈。
    *   **链接**: [webrtcHacks/aiy_vision_web_server](https://github.com/webrtcHacks/aiy_vision_web_server)

37. **FastAI Vision App**
    *   **描述**: 快速构建 FastAI 视觉模型的 Web 应用模板。
    *   **亮点**: 降低了部署深度学习模型到 Web 的门槛。
    *   **链接**: [pankajarm/fastai-vision-app](https://github.com/pankajarm/fastai-vision-app)

38. **Mortred Model Server**
    *   **描述**: 高性能 AI 模型 Web 服务器，主要支持计算机视觉。
    *   **亮点**: C++ 编写，追求推理速度。
    *   **链接**: [MaybeShewill-CV/mortred_model_server](https://github.com/MaybeShewill-CV/mortred_model_server)

39. **Z.AI CLI**
    *   **描述**: MCP 原生的命令行接口，支持视觉分析和网页搜索。
    *   **亮点**: 结合了 MCP 协议的 CLI 工具。
    *   **链接**: [numman-ali/zai-cli](https://github.com/numman-ali/zai-cli)

40. **ExtensionOS**
    *   **描述**: 将 AI 模型（LLM、视觉）直接集成到浏览器中。
    *   **亮点**: 让浏览器本身成为 AI 操作系统。
    *   **链接**: [albertocubeddu/extensionOS](https://github.com/albertocubeddu/extensionOS)

---

## 5. 🛠️ Dev Tools & Infrastructure (开发者工具与基建)
*支撑 AI 应用开发的底层工具。*

41. **GitClassic**
    *   **描述**: 极速、无 JS 的 GitHub 浏览器，专为 AI Agent 优化。
    *   **亮点**: 也就是我现在用来搜索的工具！对 AI 极其友好。
    *   **链接**: [openclaw/skills](https://github.com/openclaw/skills) (注：此为 Skill 来源)

42. **CCPM**
    *   **描述**: 专为 Claude Code 设计的项目管理系统（基于 GitHub Issues）。
    *   **亮点**: 针对 AI 编码助手优化的工作流工具。
    *   **链接**: [automazeio/ccpm](https://github.com/automazeio/ccpm)

43. **CodexBar**
    *   **描述**: macOS 菜单栏工具，显示 Codex 和 Claude 的使用统计。
    *   **亮点**: 实用小工具，监控 API 消耗。
    *   **链接**: [steipete/CodexBar](https://github.com/steipete/CodexBar)

44. **Prek**
    *   **描述**: Rust 重写的 Pre-commit 工具。
    *   **亮点**: 极致性能，虽然不是纯 AI，但对 AI 开发环境很重要。
    *   **链接**: [j178/prek](https://github.com/j178/prek)

45. **Py-GPT**
    *   **描述**: 桌面级 AI 助手，集成 GPT-4, Gemini, Claude 等多种模型。
    *   **亮点**: 功能极其全面的开源桌面客户端。
    *   **链接**: [szczyglis-dev/py-gpt](https://github.com/szczyglis-dev/py-gpt)

46. **DB-GPT-Web**
    *   **描述**: DB-GPT 的前端 WebUI。
    *   **亮点**: 专注于数据库与 LLM 结合的场景。
    *   **链接**: [eosphoros-ai/DB-GPT-Web](https://github.com/eosphoros-ai/DB-GPT-Web)

47. **MacLocal-API**
    *   **描述**: macOS 本地 AI 服务器，暴露 Apple 基础模型 API。
    *   **亮点**: 让 Mac 变成本地 AI 推理服务器。
    *   **链接**: [scouzi1966/maclocal-api](https://github.com/scouzi1966/maclocal-api)

48. **GeminiKMP**
    *   **描述**: Kotlin 多平台示例，使用 Gemini API。
    *   **亮点**: 展示了如何在 Android/iOS/Web/Desktop 跨平台使用 AI。
    *   **链接**: [joreilly/GeminiKMP](https://github.com/joreilly/GeminiKMP)

49. **LearnHub**
    *   **描述**: 组织和展示 Web 开发与生成式 AI 课程的平台。
    *   **亮点**: 教育类 Web 应用，内容与形式结合。
    *   **链接**: [souvikpramanikgit/LearnHub](https://github.com/souvikpramanikgit/LearnHub)

50. **Review-Prompts**
    *   **描述**: 精选的 AI Review 提示词集合。
    *   **亮点**: 提示词工程资源，对开发者很有用。
    *   **链接**: [masoncl/review-prompts](https://github.com/masoncl/review-prompts)

---
**部署状态**: 已生成并部署至 `/www/wwwroot/glorybnb.com/report.md`。
**后续建议**: 建议重点关注 **Dexter (金融 Agent)** 和 **Design2Code (视觉转代码)**，这两个项目与 Arena Protocol 的未来发展方向（交易、自动化构建）高度契合。
