import 'package:servllama/features/assistants/models/assistant.dart';

/// Declaration order is the initial display order. Missing presets append to
/// the saved catalog without replacing user edits or reordering existing rows.
const providerPresets = <AiConnection>[
  AiConnection(
    id: 'preset:openai',
    name: 'OpenAI',
    protocol: AiProtocol.openai,
    baseUrl: 'https://api.openai.com/v1',
    enabled: false,
  ),
  AiConnection(
    id: 'preset:anthropic',
    name: 'Anthropic',
    protocol: AiProtocol.anthropic,
    baseUrl: 'https://api.anthropic.com/v1',
    enabled: false,
  ),
  AiConnection(
    id: 'preset:gemini',
    name: 'Google Gemini',
    protocol: AiProtocol.gemini,
    baseUrl: 'https://generativelanguage.googleapis.com/v1beta',
    enabled: false,
  ),
  AiConnection(
    id: 'preset:deepseek',
    name: 'DeepSeek',
    protocol: AiProtocol.openai,
    baseUrl: 'https://api.deepseek.com/v1',
    enabled: false,
  ),
  AiConnection(
    id: 'preset:openrouter',
    name: 'OpenRouter',
    protocol: AiProtocol.openai,
    baseUrl: 'https://openrouter.ai/api/v1',
    enabled: false,
  ),
  AiConnection(
    id: 'preset:xai',
    name: 'xAI (Grok)',
    protocol: AiProtocol.openai,
    baseUrl: 'https://api.x.ai/v1',
    enabled: false,
  ),
  AiConnection(
    id: 'preset:mistral',
    name: 'Mistral AI',
    protocol: AiProtocol.openai,
    baseUrl: 'https://api.mistral.ai/v1',
    enabled: false,
  ),
  AiConnection(
    id: 'preset:groq',
    name: 'Groq',
    protocol: AiProtocol.openai,
    baseUrl: 'https://api.groq.com/openai/v1',
    enabled: false,
  ),
  AiConnection(
    id: 'preset:moonshot',
    name: 'Moonshot (Kimi)',
    protocol: AiProtocol.openai,
    baseUrl: 'https://api.moonshot.ai/v1',
    enabled: false,
  ),
  AiConnection(
    id: 'preset:aliyun',
    name: 'Alibaba Cloud (Qwen)',
    protocol: AiProtocol.openai,
    baseUrl: 'https://dashscope.aliyuncs.com/compatible-mode/v1',
    enabled: false,
  ),
  AiConnection(
    id: 'preset:siliconflow',
    name: 'SiliconFlow',
    protocol: AiProtocol.openai,
    baseUrl: 'https://api.siliconflow.cn/v1',
    enabled: false,
  ),
  AiConnection(
    id: 'preset:zhipu',
    name: 'Zhipu AI (GLM)',
    protocol: AiProtocol.openai,
    baseUrl: 'https://open.bigmodel.cn/api/paas/v4',
    enabled: false,
  ),
  AiConnection(
    id: 'preset:together',
    name: 'Together AI',
    protocol: AiProtocol.openai,
    baseUrl: 'https://api.together.xyz/v1',
    enabled: false,
  ),
  AiConnection(
    id: 'preset:ollama',
    name: 'Ollama (Local)',
    protocol: AiProtocol.openai,
    baseUrl: 'http://127.0.0.1:11434/v1',
    enabled: false,
  ),
  AiConnection(
    id: 'preset:lmstudio',
    name: 'LM Studio (Local)',
    protocol: AiProtocol.openai,
    baseUrl: 'http://127.0.0.1:1234/v1',
    enabled: false,
  ),
];

bool isPresetProvider(String id) => providerPresets.any((p) => p.id == id);
