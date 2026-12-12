import 'dart:convert';

import 'package:servllama/core/storage/app_prefs_keys.dart';
import 'package:servllama/core/storage/kv_storage.dart';

/// A reusable prompt snippet ("Prompt Spell") that can be inserted into the
/// chat composer with one tap.
class PromptSpell {
  const PromptSpell({
    required this.id,
    required this.title,
    required this.body,
    this.isBuiltin = false,
  });

  final String id;
  final String title;
  final String body;
  final bool isBuiltin;

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'body': body,
  };

  factory PromptSpell.fromJson(Map<String, dynamic> json) => PromptSpell(
    id: (json['id'] ?? '').toString(),
    title: (json['title'] ?? '').toString(),
    body: (json['body'] ?? '').toString(),
    isBuiltin: false,
  );
}

class PromptSpellsService {
  PromptSpellsService({KvStorage? kvStorage})
    : _kvStorage = kvStorage ?? KvStorage.instance;

  final KvStorage _kvStorage;

  static const List<PromptSpell> builtinSpells = [
    PromptSpell(
      id: 'builtin:summarize',
      title: 'Summarize Clearly',
      body: 'Summarize the following into concise bullet points highlighting key takeaways and open questions:\n\n',
      isBuiltin: true,
    ),
    PromptSpell(
      id: 'builtin:explain_simply',
      title: 'Explain Like I\'m New',
      body: 'Explain this concept from first principles using a clear real-world analogy and a short example:\n\n',
      isBuiltin: true,
    ),
    PromptSpell(
      id: 'builtin:code_review',
      title: 'Deep Code Review',
      body: 'Review this code for bugs, security risks, race conditions, and readability improvements. Suggest concrete fixes:\n\n',
      isBuiltin: true,
    ),
    PromptSpell(
      id: 'builtin:debug_error',
      title: 'Root-Cause Debugger',
      body: 'Diagnose the root cause of this error, explain why it happens, and provide the minimal clean fix:\n\n',
      isBuiltin: true,
    ),
    PromptSpell(
      id: 'builtin:polish_writing',
      title: 'Rewrite & Polish',
      body: 'Polish the text below for clarity, natural flow, and conciseness while preserving the original meaning:\n\n',
      isBuiltin: true,
    ),
    PromptSpell(
      id: 'builtin:pros_cons',
      title: 'Trade-Off Matrix',
      body: 'Compare the options below in a concise pros/cons table and recommend the best choice for my constraints:\n\n',
      isBuiltin: true,
    ),
    PromptSpell(
      id: 'builtin:translate',
      title: 'Natural Translation',
      body: 'Translate the following naturally (preserving tone and technical terms) into ',
      isBuiltin: true,
    ),
    PromptSpell(
      id: 'builtin:brainstorm',
      title: 'Avalon Brainstorm',
      body: 'Generate 6 creative, distinct ideas (from practical to ambitious) for:\n\n',
      isBuiltin: true,
    ),
  ];

  Future<List<PromptSpell>> loadCustom() async {
    final raw = await _kvStorage.getString(AppPrefsKeys.customPromptTemplates);
    if (raw == null || raw.trim().isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map>()
          .map((e) => PromptSpell.fromJson(Map<String, dynamic>.from(e)))
          .where((s) => s.title.trim().isNotEmpty && s.body.trim().isNotEmpty)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<List<PromptSpell>> saveCustom(PromptSpell spell) async {
    final title = spell.title.trim();
    final body = spell.body.trim();
    if (title.isEmpty || body.isEmpty) {
      throw const FormatException('Spell title and body cannot be empty');
    }
    final existing = await loadCustom();
    final next = [
      PromptSpell(
        id: spell.id.isEmpty
            ? 'custom:${DateTime.now().microsecondsSinceEpoch}'
            : spell.id,
        title: title,
        body: body,
      ),
      ...existing.where((s) => s.id != spell.id),
    ];
    await _persist(next);
    return next;
  }

  Future<List<PromptSpell>> deleteCustom(String id) async {
    final existing = await loadCustom();
    final next = existing.where((s) => s.id != id).toList();
    await _persist(next);
    return next;
  }

  Future<void> _persist(List<PromptSpell> spells) => _kvStorage.setString(
    AppPrefsKeys.customPromptTemplates,
    jsonEncode([for (final s in spells) s.toJson()]),
  );
}
