<div align="center">
  <img src="assets/app_icon.svg" alt="Lady Avalon Crest" width="128" />
  <h1>Lady Avalon</h1>
  <p><em>"From the Garden of Avalon — one private workspace for local &amp; cloud intelligence."</em></p>
  <p><strong>Prototype Merlin · Enhanced Android AI App, Local LLM Server &amp; Offline Voice Workshop</strong></p>

  <p>
    <a href="https://github.com/Tylerlikesps4/Lady-Avalon/actions/workflows/flutter-v2-checks.yml">
      <img alt="Flutter CI" src="https://img.shields.io/github/actions/workflow/status/Tylerlikesps4/Lady-Avalon/flutter-v2-checks.yml?style=for-the-badge&logo=githubactions&logoColor=white&label=Flutter%20CI" />
    </a>
    <a href="https://github.com/Tylerlikesps4/Lady-Avalon/releases">
      <img alt="Android ARM64" src="https://img.shields.io/badge/Android_9+-ARM64--v8a-7B5EA7?style=for-the-badge&logo=android&logoColor=white" />
    </a>
    <a href="LICENSE">
      <img alt="License AGPLv3" src="https://img.shields.io/badge/License-AGPLv3-F08EB4?style=for-the-badge" />
    </a>
    <a href="https://github.com/ArkaneFans/servllama">
      <img alt="Fork of ServLlama" src="https://img.shields.io/badge/Fork_of-ServLlama_2.0-7BD6E8?style=for-the-badge&logo=github&logoColor=16141F" />
    </a>
  </p>

  <p><strong>English</strong> · <a href="README_ZH.md">简体中文</a></p>
  <p>
    <a href="#why-lady-avalon">Why Lady Avalon</a> ·
    <a href="#theme-palettes">Themes</a> ·
    <a href="#provider-presets">Providers</a> ·
    <a href="#built-in-agent-tools">Agent Tools</a> ·
    <a href="#quick-start">Quick Start</a> ·
    <a href="#local-openai-compatible-server">Local Server</a> ·
    <a href="#building-from-source">Build &amp; Dev</a>
  </p>
</div>

---

## Overview

**Lady Avalon** (named after *Lady Avalon / Prototype Merlin*) is a power-user fork of [ServLlama](https://github.com/ArkaneFans/servllama) for Android. It unifies **on-device LLM inference** (`llama.cpp` + `MNN`), **cloud AI APIs** (OpenAI-compatible, Anthropic, Gemini), an **OpenAI-compatible mobile HTTP server**, **remote MCP & Skill tooling**, and an **offline Voice Workshop** (ASR & TTS) inside a single local-first Flutter application.

Lady Avalon ships with its own Android Application ID (`com.tylerlikesps4.ladyavalon`), allowing it to be installed cleanly **side-by-side** with upstream ServLlama without data conflicts.

---

## Why Lady Avalon?

| Area | Upstream ServLlama 2.0 | Lady Avalon (Prototype Merlin) |
| --- | --- | --- |
| **Android Package** | `com.arkanefans.servllama` | `com.tylerlikesps4.ladyavalon` (side-by-side installable) |
| **Visual Identity & Themes** | Fixed Indigo palette | Custom Avalon crest + **4 selectable Material 3 palettes** (*Garden of Avalon*, *Tower of Stars*, *Proto Tea*, *Classic Indigo*) |
| **Cloud & Local Presets** | 5 presets | **15 ready-to-use presets** (adds xAI/Grok, Mistral, Groq, Moonshot/Kimi, Qwen, SiliconFlow, Zhipu/GLM, Together, Ollama, LM Studio) |
| **Built-In Offline Tools** | Web Search, Clock, Ask User, Read Skill | Adds **Scientific Calculator**, **Unit Converter**, and **Dice & Random** (100% pure-Dart, offline, zero shell) |
| **Assistant Creation** | Blank assistant form | Adds **5 one-tap persona templates** (*Lady Avalon*, *Code Architect*, *Deep Researcher*, *Creative Weaver*, *Socratic Tutor*) |
| **Prompt Productivity** | Manual typing | **Avalon Prompt Spells** in the chat composer (8 built-in + unlimited custom persisted spells) |
| **Export & Telemetry** | None | **Markdown & JSON conversation export** (copy or save to `exports/`) + **CJK-aware token & context-budget stats** |
| **Reliability & CI** | Manual dispatch (`mnn_engine` 0.2.0) | Fixes Dio 5.9 MCP SSE close race, parallelizes theme restore, pins `mnn_engine` `feature/0.2.2`, enables automated CI on push/PR |

---

## Theme Palettes

Switch palettes anytime under **Settings → Theme palette** (paired with System / Light / Dark mode). All palettes preserve CVD-safe engine and runtime status indicators.

| Palette | Aesthetic | Light Accent | Dark Accent |
| --- | --- | --- | --- |
| **Garden of Avalon** *(Default)* | Ethereal wisteria lavender, blossom rose, warm ivory & twilight plum | `#7B5EA7` | `#D4C2FF` |
| **Tower of Stars** | Astral sapphire, starlight aqua & cosmic midnight | `#3C66A8` | `#A9CBFF` |
| **Proto Tea** | Warm floral rose tea & soft parchment | `#8C5D6E` | `#E5BFC9` |
| **Classic Indigo** | Original ServLlama Material 3 palette | `#595D91` | `#C3C5F0` |

---

## Provider Presets

All 15 presets start disabled with no network calls until you enable them and supply your endpoint credentials:

| Provider | Protocol | Default Base URL |
| --- | --- | --- |
| **OpenAI** | OpenAI | `https://api.openai.com/v1` |
| **Anthropic** | Anthropic | `https://api.anthropic.com/v1` |
| **Google Gemini** | Gemini | `https://generativelanguage.googleapis.com/v1beta` |
| **DeepSeek** | OpenAI | `https://api.deepseek.com/v1` |
| **OpenRouter** | OpenAI | `https://openrouter.ai/api/v1` |
| **xAI (Grok)** | OpenAI | `https://api.x.ai/v1` |
| **Mistral AI** | OpenAI | `https://api.mistral.ai/v1` |
| **Groq** | OpenAI | `https://api.groq.com/openai/v1` |
| **Moonshot (Kimi)** | OpenAI | `https://api.moonshot.ai/v1` |
| **Alibaba Cloud (Qwen)** | OpenAI | `https://dashscope.aliyuncs.com/compatible-mode/v1` |
| **SiliconFlow** | OpenAI | `https://api.siliconflow.cn/v1` |
| **Zhipu AI (GLM)** | OpenAI | `https://open.bigmodel.cn/api/paas/v4` |
| **Together AI** | OpenAI | `https://api.together.xyz/v1` |
| **Ollama (Local)** | OpenAI | `http://127.0.0.1:11434/v1` |
| **LM Studio (Local)** | OpenAI | `http://127.0.0.1:1234/v1` |

You can still tap **+** to add any custom OpenAI-compatible, Anthropic, or Gemini endpoint.

---

## Built-In Agent Tools

Enable tools per assistant under **Assistants → Tools**. All tool calls produce persistent, inspectable receipts in the conversation timeline.

| Tool | Execution | What It Does |
| --- | --- | --- |
| `calculator` *(New)* | Offline · Pure Dart | Exact recursive-descent math parser supporting `+ - * / % ^ **`, parentheses, constants (`pi`, `e`, `tau`, `phi`), and functions (`sqrt`, `abs`, trig/inverse trig, `ln`, `log10`, `log2`, `exp`, `pow`, `min`, `max`, `round`, `floor`, `ceil`, `fact`). |
| `unit_converter` *(New)* | Offline · Pure Dart | Converts length (`m`, `km`, `mi`, `ft`, `in`, `nmi`), mass (`kg`, `g`, `lb`, `oz`), temperature (`C`, `F`, `K`), data (`B`..`TB`, `KiB`..`TiB`), time, speed (`m/s`, `km/h`, `mph`, `kn`), volume, and area. |
| `dice_random` *(New)* | Offline · `Random.secure()` | Tabletop RPG dice roller (`2d20+5`, `4d6kh3`, `4d6kl1`), coin flips (`coin`), and random selection from a list of choices. |
| `web_search` | Online | Configurable search services (**Tavily**, **SearXNG**, **Bing**, **DuckDuckGo**) with per-chat search toggle and structured source URLs for citation. |
| `clock` | Offline | Returns current local and UTC ISO-8601 timestamps. |
| `ask_user` | Interactive | Pauses the agent loop and asks you a clarifying question inside the chat. |
| `read_skill` | Offline | Reads Markdown/text resources from explicitly enabled static Skill packages. |
| **Remote MCP** | HTTP / SSE | Connects to external HTTP/SSE MCP servers with per-tool grants and explicit user approval prompts. |

> **Security boundary:** Local shell execution and `stdio` MCP subprocesses are intentionally not supported; Skill packages are static text resources only.

---

## Chat & Productivity Features

- **One-Tap Persona Templates:** Tap **+** on **Assistants** to create a blank assistant or instantiate **Lady Avalon**, **Code Architect**, **Deep Researcher**, **Creative Weaver**, or **Socratic Tutor** with tailored instructions, temperatures, and tool grants.
- **Avalon Prompt Spells:** Tap the sparkle button in the chat input bar (or open the top-right conversation menu) to insert built-in prompt starters (*Summarize Clearly*, *Explain Like I'm New*, *Deep Code Review*, *Root-Cause Debugger*, *Rewrite & Polish*, *Trade-Off Matrix*, *Natural Translation*, *Avalon Brainstorm*) or save your own reusable spells.
- **Conversation Export:** Long-press any session in the sidebar/history or open the chat AppBar menu → **Export conversation** to copy or save `.md` (with collapsible `<details>` reasoning blocks and model attribution) or `.json` files.
- **Conversation Stats & Context Budget:** Open the chat AppBar menu → **Conversation stats** to view message counts, word & character counts, CJK-aware token estimates, and a live progress bar against the assistant's context character budget.
- **Full Chat Controls:** Streaming replies, collapsible reasoning blocks, Markdown/LaTeX/code rendering, vision image attachments, message editing, reply version switching, and read-aloud TTS integration.

---

## Core Engines & Offline Voice Workshop

### On-Device LLM Engines
- **[llama.cpp](https://github.com/ggml-org/llama.cpp):** Runs GGUF models via bundled `llama-server` (CPU subprocess isolation plus JNI backend support) with optional vision projectors (`mmproj`), KV-cache quantization, flash attention, and custom launch arguments.
- **[MNN](https://github.com/alibaba/MNN):** Runs complete MNN model directories via [mnn_engine](https://github.com/ArkaneFans/mnn_engine) with CPU, OpenCL, and Vulkan backends.
- **Model Discovery & Management:** Browse featured models (including Qwen3.5, Gemma 4, and LFM2.5) or search Hugging Face and ModelScope with pause/resume/retry downloads, plus external local model references.

### Offline Voice Workshop
- **Speech-to-Text (ASR):** Record or import audio locally via [sherpa-onnx](https://github.com/k2-fsa/sherpa-onnx) and [CrispASR](https://github.com/CrispStrobe/CrispASR), edit transcripts, insert directly into chat drafts, and export TXT/subtitles.
- **Text-to-Speech (TTS):** Synthesize speech offline, preview playback, read assistant answers aloud, and export WAV audio.
- **Coexistence:** Speech jobs run in a dedicated FIFO queue and can coexist alongside an active local LLM.

---

## Quick Start

### Requirements

| Requirement | Supported |
| --- | --- |
| Platform | Android 9 (API 28) or later |
| ABI | 64-bit ARM (`arm64-v8a`) |
| Storage & RAM | Enough free storage and RAM for the local models you choose |

### 1. Chat with a Cloud Model
1. Open **Settings → Providers**.
2. Select any of the 15 presets (or tap **+**), enable it, and paste your API key.
3. Fetch models, pick one in the chat input bar, and start chatting.

### 2. Chat with a Local Model
1. Open **Models** from the sidebar → **Discover** (or tap **+** to import/link an existing GGUF or MNN model).
2. Choose the installed model in the chat model picker — Lady Avalon starts the local runtime automatically.

### 3. Local OpenAI-Compatible Server

Open **Server**, choose `llama.cpp` or `MNN`, select your model, and tap **Start**:

| Client Setting | Value |
| --- | --- |
| Same-device Base URL | `http://127.0.0.1:8080/v1` |
| LAN Base URL | `http://<phone-ip>:<port>/v1` *(enable listening on all interfaces + set an API key)* |
| API Key | The key configured in **Server → Configuration** |
| Model ID | Returned by `GET /v1/models` |

Both engines expose `GET /v1/models` and streaming `POST /v1/chat/completions`.

---

## Architecture

<p align="center">
  <img src="docs/architecture.svg" alt="Lady Avalon architecture" width="100%" />
</p>

See [AGENTS.md](AGENTS.md) and [docs/engineering](docs/engineering) for detailed architectural boundaries, cold-start design, JNI backend provenance, and database ownership rules.

---

## Building from Source

Lady Avalon targets **Flutter 3.35.2** (Dart `^3.9.0`) and depends on the sibling [mnn_engine](https://github.com/ArkaneFans/mnn_engine) plugin (`feature/0.2.2`).

```bash
# 1. Clone Lady Avalon and the matching mnn_engine branch side-by-side
git clone https://github.com/Tylerlikesps4/Lady-Avalon.git
git clone --branch feature/0.2.2 https://github.com/ArkaneFans/mnn_engine.git

# 2. Point pubspec_overrides.yaml at the local plugin (do not commit this file)
cd Lady-Avalon
cat > pubspec_overrides.yaml <<'EOF'
dependency_overrides:
  mnn_engine:
    path: ../mnn_engine
EOF

# 3. Install packages, verify l10n, analyze, and run all 660+ tests
flutter pub get
flutter gen-l10n
flutter analyze --no-pub
flutter test --no-pub
python3 -m unittest discover -s tool -p test_package_speech_model.py -v
```

For full Android APK packaging with native `llama.cpp` and speech `.so` bundles, see [patches/llama.cpp/README.md](patches/llama.cpp/README.md) and [tool/build_speech_native.ps1](tool/build_speech_native.ps1).

---

## Privacy & Safety Notes

- **Local-first storage:** Conversations, drafts, prompt spells, credentials, and speech results stay on your device.
- **Cloud transparency:** Cloud providers, web search, and remote MCP servers only receive requests when you explicitly configure and invoke them.
- **Protect LAN exposure:** Listening on `0.0.0.0` exposes your local LLM server to your Wi-Fi/hotspot/VPN network — always configure an API key on untrusted networks.
- **Background limits:** Allow notifications and disable aggressive battery optimization if Android terminates long-running local inference or downloads.

---

## Acknowledgements & License

Lady Avalon is an open-source fork of **[ServLlama](https://github.com/ArkaneFans/servllama)** by ArkaneFans. Many thanks to upstream ServLlama and the projects powering it:

- [ServLlama](https://github.com/ArkaneFans/servllama) — original application architecture and codebase.
- [llama.cpp](https://github.com/ggml-org/llama.cpp), [MNN](https://github.com/alibaba/MNN), and [mnn_engine](https://github.com/ArkaneFans/mnn_engine) — local LLM inference.
- [sherpa-onnx](https://github.com/k2-fsa/sherpa-onnx) and [CrispASR](https://github.com/CrispStrobe/CrispASR) — offline speech recognition and synthesis.
- [Kelivo](https://github.com/Chevey339/kelivo) and [RikkaHub](https://github.com/re-ovo/rikkahub) — chat UX inspiration.

Released under the **[GNU Affero General Public License v3.0](LICENSE)** (preserving upstream ServLlama's AGPLv3 license). Third-party components and downloaded model weights retain their own licenses.
