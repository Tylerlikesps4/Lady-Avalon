import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:servllama/features/chat/models/chat_message_record.dart';
import 'package:servllama/features/chat/models/chat_session_record.dart';

/// Lightweight token, word, and context-budget telemetry for a conversation.
class ConversationStats {
  const ConversationStats({
    required this.totalMessages,
    required this.userMessages,
    required this.assistantMessages,
    required this.totalCharacters,
    required this.reasoningCharacters,
    required this.totalWords,
    required this.estimatedTokens,
    required this.contextCharBudget,
  });

  final int totalMessages;
  final int userMessages;
  final int assistantMessages;
  final int totalCharacters;
  final int reasoningCharacters;
  final int totalWords;
  final int estimatedTokens;
  final int contextCharBudget;

  double get contextUsageRatio => contextCharBudget <= 0
      ? 0
      : (totalCharacters / contextCharBudget).clamp(0.0, 1.0);
}

/// Pure formatting and file-saving helpers for exporting conversations to
/// Markdown or structured JSON.
abstract final class ConversationExportService {
  /// Estimates token count with CJK-aware heuristics:
  /// ~1.4 tokens per CJK code point, ~0.25 tokens per Latin/ASCII character.
  static int estimateTokens(String text) {
    if (text.isEmpty) return 0;
    var cjkChars = 0;
    var otherChars = 0;
    for (final rune in text.runes) {
      if ((rune >= 0x4E00 && rune <= 0x9FFF) ||
          (rune >= 0x3400 && rune <= 0x4DBF) ||
          (rune >= 0x3040 && rune <= 0x30FF) ||
          (rune >= 0xAC00 && rune <= 0xD7AF)) {
        cjkChars++;
      } else {
        otherChars++;
      }
    }
    return (cjkChars * 1.4 + otherChars / 4.0).ceil();
  }

  static int countWords(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return 0;
    final latinWords = RegExp(r'[A-Za-z0-9_]+').allMatches(trimmed).length;
    var cjkCount = 0;
    for (final rune in trimmed.runes) {
      if ((rune >= 0x4E00 && rune <= 0x9FFF) ||
          (rune >= 0x3400 && rune <= 0x4DBF) ||
          (rune >= 0x3040 && rune <= 0x30FF) ||
          (rune >= 0xAC00 && rune <= 0xD7AF)) {
        cjkCount++;
      }
    }
    return latinWords + cjkCount;
  }

  static ConversationStats computeStats(
    List<ChatMessageRecord> messages, {
    int contextCharBudget = 24000,
  }) {
    var userCount = 0;
    var assistantCount = 0;
    var totalChars = 0;
    var reasoningChars = 0;
    var totalWords = 0;
    var totalTokens = 0;

    for (final msg in messages) {
      if (msg.role == ChatRole.user) {
        userCount++;
      } else {
        assistantCount++;
      }
      final body = msg.content;
      final reasoning = msg.reasoningContent ?? '';
      totalChars += body.length;
      reasoningChars += reasoning.length;
      totalWords += countWords(body);
      totalTokens += estimateTokens(body) + estimateTokens(reasoning);
    }

    return ConversationStats(
      totalMessages: messages.length,
      userMessages: userCount,
      assistantMessages: assistantCount,
      totalCharacters: totalChars,
      reasoningCharacters: reasoningChars,
      totalWords: totalWords,
      estimatedTokens: totalTokens,
      contextCharBudget: contextCharBudget,
    );
  }

  static String toMarkdown({
    required ChatSessionRecord session,
    required List<ChatMessageRecord> messages,
    String? assistantName,
    bool includeReasoning = true,
  }) {
    final buf = StringBuffer();
    final title = session.title.trim().isEmpty
        ? 'Untitled Conversation'
        : session.title.trim();
    buf.writeln('# $title');
    buf.writeln();
    buf.writeln('- **Exported from:** Lady Avalon');
    if (assistantName != null && assistantName.trim().isNotEmpty) {
      buf.writeln('- **Assistant:** ${assistantName.trim()}');
    }
    buf.writeln('- **Updated:** ${session.updatedAt.toUtc().toIso8601String()}');
    buf.writeln('- **Messages:** ${messages.length}');
    buf.writeln();
    buf.writeln('---');
    buf.writeln();

    for (final msg in messages) {
      final isUser = msg.role == ChatRole.user;
      final roleHeading = isUser
          ? 'User'
          : (msg.author?.name.trim().isNotEmpty == true
                ? msg.author!.name.trim()
                : (assistantName?.trim().isNotEmpty == true
                      ? assistantName!.trim()
                      : 'Assistant'));
      final modelSuffix = !isUser && (msg.modelName?.isNotEmpty ?? false)
          ? ' (`${msg.modelName}`)'
          : '';
      buf.writeln('## $roleHeading$modelSuffix');
      buf.writeln('_${msg.createdAt.toUtc().toIso8601String()}_');
      buf.writeln();
      final reasoning = msg.reasoningContent?.trim() ?? '';
      if (includeReasoning && reasoning.isNotEmpty) {
        buf.writeln('<details>');
        buf.writeln('<summary>Reasoning</summary>');
        buf.writeln();
        buf.writeln(reasoning);
        buf.writeln();
        buf.writeln('</details>');
        buf.writeln();
      }
      if (msg.content.trim().isNotEmpty) {
        buf.writeln(msg.content.trim());
        buf.writeln();
      }
      buf.writeln('---');
      buf.writeln();
    }
    return buf.toString();
  }

  static String toJson({
    required ChatSessionRecord session,
    required List<ChatMessageRecord> messages,
    String? assistantName,
  }) {
    final payload = {
      'exportedBy': 'Lady Avalon',
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'session': {
        'id': session.id,
        'title': session.title,
        'assistantId': session.assistantId,
        if (assistantName != null && assistantName.trim().isNotEmpty)
          'assistantName': assistantName.trim(),
        'createdAt': session.createdAt.toUtc().toIso8601String(),
        'updatedAt': session.updatedAt.toUtc().toIso8601String(),
      },
      'messages': [
        for (final msg in messages)
          {
            'id': msg.id,
            'role': msg.role.name,
            'createdAt': msg.createdAt.toUtc().toIso8601String(),
            if (msg.modelName != null) 'modelName': msg.modelName,
            if (msg.reasoningContent?.isNotEmpty == true)
              'reasoning': msg.reasoningContent,
            'content': msg.content,
          },
      ],
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  static String sanitizeFileName(String raw) {
    final cleaned = raw
        .trim()
        .replaceAll(RegExp(r'[^\w\-\u4E00-\u9FFF]+'), '_')
        .replaceAll(RegExp(r'_+'), '_')
        .replaceAll(RegExp(r'^_|_$'), '');
    if (cleaned.isEmpty) return 'lady_avalon_chat';
    return cleaned.length > 48 ? cleaned.substring(0, 48) : cleaned;
  }

  static Future<File> saveToExportsDir({
    required String baseName,
    required String extension,
    required String content,
    Directory? directory,
  }) async {
    final root = directory ?? await getApplicationDocumentsDirectory();
    final exportsDir = Directory(p.join(root.path, 'exports'));
    await exportsDir.create(recursive: true);
    final stamp = DateTime.now()
        .toUtc()
        .toIso8601String()
        .replaceAll(':', '-')
        .split('.')
        .first;
    final fileName = '${sanitizeFileName(baseName)}_$stamp.$extension';
    final file = File(p.join(exportsDir.path, fileName));
    await file.writeAsString(content, encoding: utf8);
    return file;
  }
}
