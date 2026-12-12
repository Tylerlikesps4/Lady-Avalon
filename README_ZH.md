<div align="center">
  <img src="assets/app_icon.svg" alt="Lady Avalon 图标" width="112" />
  <h1>Lady Avalon</h1>
  <p><strong>原型梅林（Prototype Merlin）— 增强版 Android 本地与云端 AI 工作空间</strong></p>
  <p>
    <a href="https://github.com/Tylerlikesps4/Lady-Avalon/actions">
      <img alt="Flutter CI" src="https://img.shields.io/github/actions/workflow/status/Tylerlikesps4/Lady-Avalon/flutter-v2-checks.yml?style=for-the-badge&label=CI" />
    </a>
    <a href="https://github.com/Tylerlikesps4/Lady-Avalon/releases">
      <img alt="Releases" src="https://img.shields.io/badge/Releases-Android_ARM64-8E7CE8?style=for-the-badge&logo=android&logoColor=white" />
    </a>
  </p>

  <p><a href="README.md">English</a> | <strong>简体中文</strong></p>
</div>

## 简介

**Lady Avalon**（以 *Lady Avalon / 原型梅林* 命名）是基于 [ServLlama](https://github.com/ArkaneFans/servllama) 的增强开源分支。它将端侧本地大模型（`llama.cpp` + `MNN`）、云端 AI 服务、OpenAI 兼容本地服务器、离线语音工坊（ASR/TTS）以及 Agent 工具系统整合在同一个注重隐私的 Android 应用中。

Lady Avalon 使用独立包名 `com.tylerlikesps4.ladyavalon`，可与上游 ServLlama 并行安装。

## Lady Avalon 增强特性

- **Lady Avalon 视觉与主题配色：** 专属阿瓦隆徽章图标，并在 **设置 → 主题配色** 中提供 4 套 Material 3 主题：
  - **阿瓦隆之庭（默认）** — 紫藤薰衣草、花瓣粉与暮光紫
  - **星之高塔** — 星海蓝与月光银
  - **花茶蔷薇** — 温润蔷薇花茶色调
  - **经典靛蓝** — 保留原版 ServLlama 配色
- **15 个内置服务商预设：** 内置 **OpenAI、Anthropic、Google Gemini、DeepSeek、OpenRouter、xAI (Grok)、Mistral AI、Groq、Moonshot (Kimi)、阿里云百炼 (Qwen)、硅基流动 (SiliconFlow)、智谱 AI (GLM)、Together AI、Ollama（本地）与 LM Studio（本地）**。
- **3 个全新离线内置 Agent 工具：**
  - **科学计算器（`calculator`）** — 安全精确的纯 Dart 表达式求值器，避免模型心算出错。
  - **单位换算（`unit_converter`）** — 离线换算长度、质量、温度、存储容量（十进制/二进制）、时间、速度、体积与面积。
  - **骰子与随机（`dice_random`）** — 加密级公平掷骰（`2d20+5`、`4d6kh3`、`coin`）与随机抽取。
- **一键助手角色模板：** 新建助手时可一键套用 **Lady Avalon、Code Architect、Deep Researcher、Creative Weaver、Socratic Tutor** 预设提示词与工具组合。
- **提示词法术（Prompt Spells）：** 聊天输入框内置快捷提示词库，含 8 个内置模板并支持保存自定义提示词。
- **对话导出与上下文统计：** 支持将任意会话导出/复制为 **Markdown**（含折叠思考过程）或 **JSON**，并查看实时消息数、词数、中英混合 Token 估算与上下文预算进度条。
- **自动化 GitHub Actions CI：** 推送与 PR 自动运行 `flutter gen-l10n`、`flutter analyze`、`flutter test` 及 Python 工具测试。

## 致谢与开源协议

Lady Avalon 分支自 ArkaneFans 的 **[ServLlama](https://github.com/ArkaneFans/servllama)**，遵循 [GNU Affero General Public License v3.0](LICENSE) 开源协议。
