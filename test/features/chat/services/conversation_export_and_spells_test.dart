import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:servllama/core/storage/kv_storage.dart';
import 'package:servllama/features/assistants/models/assistant_templates.dart';
import 'package:servllama/features/chat/models/chat_message_record.dart';
import 'package:servllama/features/chat/models/chat_session_record.dart';
import 'package:servllama/features/chat/services/conversation_export_service.dart';
import 'package:servllama/features/chat/services/prompt_spells_service.dart';

void main() {
  group('ConversationExportService', () {
    final session = ChatSessionRecord(
      id: 's1',
      title: 'Garden of Avalon Notes',
      createdAt: DateTime.utc(2026, 8, 1, 10, 0),
      updatedAt: DateTime.utc(2026, 8, 1, 10, 5),
    );
    final messages = [
      ChatMessageRecord(
        id: 'm1',
        role: ChatRole.user,
        content: 'Explain quantum tunneling simply.',
        createdAt: DateTime.utc(2026, 8, 1, 10, 1),
      ),
      ChatMessageRecord(
        id: 'm2',
        role: ChatRole.assistant,
        content: 'Particles behave like probability waves.',
        reasoningContent: 'Keep analogy concise and accurate.',
        modelName: 'Qwen3.5-4B',
        createdAt: DateTime.utc(2026, 8, 1, 10, 2),
      ),
    ];

    test('exports markdown with reasoning details and Lady Avalon header', () {
      final md = ConversationExportService.toMarkdown(
        session: session,
        messages: messages,
        assistantName: 'Lady Avalon',
      );
      expect(md, contains('# Garden of Avalon Notes'));
      expect(md, contains('Lady Avalon'));
      expect(md, contains('Qwen3.5-4B'));
      expect(md, contains('<details>'));
      expect(md, contains('Keep analogy concise and accurate.'));
      expect(md, contains('Particles behave like probability waves.'));
    });

    test('exports structured JSON payload', () {
      final raw = ConversationExportService.toJson(
        session: session,
        messages: messages,
        assistantName: 'Lady Avalon',
      );
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      expect(decoded['exportedBy'], 'Lady Avalon');
      expect((decoded['session'] as Map)['title'], 'Garden of Avalon Notes');
      final exportedMessages = decoded['messages'] as List;
      expect(exportedMessages, hasLength(2));
      expect((exportedMessages[1] as Map)['reasoning'], isNotEmpty);
    });

    test('computes message, word, CJK-aware token, and context stats', () {
      final stats = ConversationExportService.computeStats(
        messages,
        contextCharBudget: 1000,
      );
      expect(stats.totalMessages, 2);
      expect(stats.userMessages, 1);
      expect(stats.assistantMessages, 1);
      expect(stats.totalWords, greaterThanOrEqualTo(9));
      expect(stats.estimatedTokens, greaterThan(0));
      expect(stats.contextUsageRatio, greaterThan(0));
      expect(stats.contextUsageRatio, lessThan(1));
      expect(ConversationExportService.estimateTokens('你好世界'), greaterThan(4));
    });

    test('writes export file cleanly into exports directory', () async {
      final tempDir = await Directory.systemTemp.createTemp('avalon-export');
      addTearDown(() => tempDir.delete(recursive: true));
      final file = await ConversationExportService.saveToExportsDir(
        baseName: 'Test: Chat / Export!',
        extension: 'md',
        content: '# Hello Avalon',
        directory: tempDir,
      );
      expect(await file.exists(), isTrue);
      expect(await file.readAsString(), '# Hello Avalon');
    });
  });

  group('PromptSpellsService', () {
    test('saves, loads, and deletes custom prompt spells', () async {
      final service = PromptSpellsService(kvStorage: KvStorage());
      expect(PromptSpellsService.builtinSpells, isNotEmpty);
      expect(await service.loadCustom(), isEmpty);

      final saved = await service.saveCustom(
        const PromptSpell(
          id: 'custom:1',
          title: 'Merlin Summary',
          body: 'Distill into 3 bullets:',
        ),
      );
      expect(saved, hasLength(1));
      expect((await service.loadCustom()).single.title, 'Merlin Summary');

      final afterDelete = await service.deleteCustom('custom:1');
      expect(afterDelete, isEmpty);
      expect(await service.loadCustom(), isEmpty);
    });
  });

  group('assistantTemplates', () {
    test('instantiates preconfigured Lady Avalon personas cleanly', () {
      expect(assistantTemplates, hasLength(greaterThanOrEqualTo(5)));
      final ladyAvalon = assistantTemplates.first.instantiate('a-1');
      expect(ladyAvalon.id, 'a-1');
      expect(ladyAvalon.name, 'Lady Avalon');
      expect(ladyAvalon.instructions, isNotEmpty);
      expect(ladyAvalon.tools, contains('calculator'));
    });
  });
}
