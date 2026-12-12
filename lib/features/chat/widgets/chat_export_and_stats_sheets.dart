import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:servllama/features/chat/models/chat_message_record.dart';
import 'package:servllama/features/chat/models/chat_session_record.dart';
import 'package:servllama/features/chat/services/conversation_export_service.dart';
import 'package:servllama/l10n/l10n.dart';
import 'package:servllama/shared/widgets/app_message.dart';

Future<void> showConversationExportSheet({
  required BuildContext context,
  required ChatSessionRecord session,
  required List<ChatMessageRecord> messages,
  String? assistantName,
}) async {
  final l = context.l10n;
  final choice = await showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                l.chatExportConversation,
                style: Theme.of(
                  sheetContext,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ),
          ListTile(
            key: const Key('export_copy_markdown'),
            leading: const Icon(Icons.article_outlined),
            title: Text(l.chatExportMarkdown),
            onTap: () => Navigator.of(sheetContext).pop('copy_md'),
          ),
          ListTile(
            key: const Key('export_copy_json'),
            leading: const Icon(Icons.data_object_rounded),
            title: Text(l.chatExportJson),
            onTap: () => Navigator.of(sheetContext).pop('copy_json'),
          ),
          ListTile(
            key: const Key('export_save_markdown'),
            leading: const Icon(Icons.save_alt_rounded),
            title: Text(l.chatExportSaveMarkdown),
            onTap: () => Navigator.of(sheetContext).pop('save_md'),
          ),
          ListTile(
            key: const Key('export_save_json'),
            leading: const Icon(Icons.download_outlined),
            title: Text(l.chatExportSaveJson),
            onTap: () => Navigator.of(sheetContext).pop('save_json'),
          ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
  if (choice == null || !context.mounted) return;

  final isJson = choice.endsWith('json');
  final content = isJson
      ? ConversationExportService.toJson(
          session: session,
          messages: messages,
          assistantName: assistantName,
        )
      : ConversationExportService.toMarkdown(
          session: session,
          messages: messages,
          assistantName: assistantName,
        );

  if (choice.startsWith('copy_')) {
    await Clipboard.setData(ClipboardData(text: content));
    if (context.mounted) {
      AppMessage.show(
        context,
        l.chatExportCopied,
        tone: AppMessageTone.success,
      );
    }
    return;
  }

  final file = await ConversationExportService.saveToExportsDir(
    baseName: session.title,
    extension: isJson ? 'json' : 'md',
    content: content,
  );
  if (context.mounted) {
    AppMessage.show(
      context,
      l.chatExportSaved(file.path),
      tone: AppMessageTone.success,
    );
  }
}

Future<void> showConversationStatsSheet({
  required BuildContext context,
  required List<ChatMessageRecord> messages,
  required int contextCharBudget,
}) {
  final stats = ConversationExportService.computeStats(
    messages,
    contextCharBudget: contextCharBudget,
  );
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) {
      final l = sheetContext.l10n;
      final theme = Theme.of(sheetContext);
      final colors = theme.colorScheme;
      final percent = (stats.contextUsageRatio * 100).round();
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.insights_rounded, color: colors.primary),
                  const SizedBox(width: 10),
                  Text(
                    l.chatConversationStats,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _StatRow(
                label: l.chatStatsMessages,
                value:
                    '${stats.totalMessages} (${stats.userMessages} / ${stats.assistantMessages})',
              ),
              _StatRow(label: l.chatStatsWords, value: '${stats.totalWords}'),
              _StatRow(
                label: l.chatStatsCharacters,
                value: '${stats.totalCharacters}',
              ),
              _StatRow(
                label: l.chatStatsEstimatedTokens,
                value: '~${stats.estimatedTokens}',
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l.chatStatsContextBudget,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                  Text(
                    '$percent%',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: stats.contextUsageRatio > 0.85
                          ? colors.error
                          : colors.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: stats.contextUsageRatio,
                  minHeight: 8,
                  color: stats.contextUsageRatio > 0.85
                      ? colors.error
                      : colors.primary,
                  backgroundColor: colors.surfaceContainerLow,
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _StatRow extends StatelessWidget {
  const _StatRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
