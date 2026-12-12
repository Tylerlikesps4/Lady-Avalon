<div align="center">
  <img src="assets/app_icon.svg" alt="Lady Avalon icon" width="112" />
  <h1>Lady Avalon</h1>
  <p><strong>Prototype Merlin — An enhanced Android AI workspace for local &amp; cloud LLMs</strong></p>
  <p>
    <a href="https://github.com/Tylerlikesps4/Lady-Avalon/actions">
      <img alt="Flutter CI" src="https://img.shields.io/github/actions/workflow/status/Tylerlikesps4/Lady-Avalon/flutter-v2-checks.yml?style=for-the-badge&label=CI" />
    </a>
    <a href="https://github.com/Tylerlikesps4/Lady-Avalon/releases">
      <img alt="Releases" src="https://img.shields.io/badge/Releases-Android_ARM64-8E7CE8?style=for-the-badge&logo=android&logoColor=white" />
    </a>
  </p>

  <p><strong>English</strong> | <a href="README_ZH.md">简体中文</a></p>
  <p>
    <a href="#whats-new-in-lady-avalon">What's New</a> &middot;
    <a href="#quick-start">Quick Start</a> &middot;
    <a href="#features">Features</a> &middot;
    <a href="https://github.com/Tylerlikesps4/Lady-Avalon/issues">Issues</a>
  </p>
</div>

## Overview

**Lady Avalon** (named after *Lady Avalon / Prototype Merlin*) is an enhanced open-source fork of [ServLlama](https://github.com/ArkaneFans/servllama). It brings local on-device LLMs (`llama.cpp` + `MNN`), cloud AI providers, an OpenAI-compatible mobile LLM server, offline speech (ASR/TTS), and agent tooling together into one refined, private Android workspace.

Because Lady Avalon uses its own Android Application ID (`com.tylerlikesps4.ladyavalon`), it can be installed side-by-side with upstream ServLlama.

## What's New in Lady Avalon

- **Lady Avalon Identity & Theme Palettes:** Custom Avalon crest icon plus 4 selectable Material 3 themes in **Settings → Theme palette**:
  - **Garden of Avalon** *(default)* — ethereal wisteria lavender, blossom rose, and twilight plum
  - **Tower of Stars** — astral sapphire, starlight aqua, and deep midnight
  - **Proto Tea** — warm floral rose tea and soft parchment
  - **Classic Indigo** — original ServLlama palette
- **15 Ready-to-Use Provider Presets:** Pre-wired endpoints with bundled brand icons for **OpenAI, Anthropic, Google Gemini, DeepSeek, OpenRouter, xAI (Grok), Mistral AI, Groq, Moonshot (Kimi), Alibaba Cloud (Qwen), SiliconFlow, Zhipu AI (GLM), Together AI, Ollama (Local), and LM Studio (Local)**.
- **3 New Offline Built-In Agent Tools:**
  - **Scientific Calculator (`calculator`)** — safe, exact pure-Dart expression evaluator (`+ - * / % ^`, parentheses, `pi`/`e`/`tau`/`phi`, `sqrt`, trig, logs, `fact`, `min`/`max`, etc.) so local and cloud models never fumble arithmetic.
  - **Unit Converter (`unit_converter`)** — offline conversion across length, mass, temperature, data (decimal & binary), time, speed, volume, and area.
  - **Dice & Random (`dice_random`)** — cryptographically fair tabletop dice roller (`2d20+5`, `4d6kh3`, `coin`) and random choice selector.
- **One-Tap Assistant Persona Templates:** Quickly create pre-configured assistants (**Lady Avalon**, **Code Architect**, **Deep Researcher**, **Creative Weaver**, **Socratic Tutor**) with curated system prompts, temperatures, and tool grants.
- **Avalon Prompt Spells:** Reusable prompt snippet library accessible directly from the chat composer (8 built-in spells + custom user-saved spells).
- **Conversation Export & Context Telemetry:** Export any conversation to **Markdown** (with collapsible `<details>` reasoning blocks) or structured **JSON** (copy to clipboard or save to file), and inspect live **Conversation Stats** (messages, words, characters, CJK-aware token estimate, and context budget bar).
- **Automated GitHub Actions CI:** Automatic `flutter gen-l10n`, `flutter analyze`, `flutter test`, and Python tool contract checks on pushes and pull requests.

## Requirements

| Requirement | Supported |
| --- | --- |
| Platform | Android 9 (API 28) or later |
| Device architecture | 64-bit ARM (`arm64-v8a`) |
| Local models | Enough storage and memory for the models you choose |

## Quick Start

### Chat with a cloud model
1. Open **Settings → Providers** and enable one of the 15 presets (or tap **+** to add a custom endpoint).
2. Enter your API key, fetch models, and pick a model in chat.

### Chat with a local model
1. Open **Models** from the sidebar to download a GGUF or MNN model via **Discover**, or import your own files.
2. Select the local model in the chat model picker to load it and start chatting offline.

### Publish an OpenAI-compatible local server
Open **Server**, choose `llama.cpp` or `MNN`, pick a model, and start the service:

| Client setting | Value |
| --- | --- |
| Same device | `http://127.0.0.1:8080/v1` |
| LAN device | `http://<phone-ip>:<port>/v1` (enable listening on all interfaces + set an API key) |
| Model ID | Returned by `GET /v1/models` |

## Features

- **Chat & Assistants:** Streaming replies, collapsible reasoning, Markdown/LaTeX/code blocks, image input, conversation search, message editing, reply revisions, prompt spells, export, and token/context stats.
- **Local Engines:** [llama.cpp](https://github.com/ggml-org/llama.cpp) (GGUF + vision `mmproj`) and [MNN](https://github.com/alibaba/MNN) via [mnn_engine](https://github.com/ArkaneFans/mnn_engine).
- **Tools, Skills & MCP:** Built-in web search, clock, calculator, unit converter, dice/random, clarification prompts, static Skill packages, and remote HTTP/SSE MCP servers with explicit approval cards.
- **Offline Voice Workshop:** On-device ASR & TTS powered by [sherpa-onnx](https://github.com/k2-fsa/sherpa-onnx) and [CrispASR](https://github.com/CrispStrobe/CrispASR).
- **Diagnostics:** Unified application and runtime log viewer with filtering and export.

## Acknowledgements & Upstream Attribution

Lady Avalon is a fork of **[ServLlama](https://github.com/ArkaneFans/servllama)** by ArkaneFans. Huge thanks to the upstream ServLlama project and the open-source ecosystem:

- [ServLlama](https://github.com/ArkaneFans/servllama) — upstream foundation and architecture.
- [llama.cpp](https://github.com/ggml-org/llama.cpp), [MNN](https://github.com/alibaba/MNN), and [mnn_engine](https://github.com/ArkaneFans/mnn_engine) — local LLM inference.
- [sherpa-onnx](https://github.com/k2-fsa/sherpa-onnx) and [CrispASR](https://github.com/CrispStrobe/CrispASR) — offline speech.

## License

Lady Avalon is released under the [GNU Affero General Public License v3.0](LICENSE), preserving upstream ServLlama's license. Third-party components and models retain their respective licenses.
