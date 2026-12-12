import 'package:flutter/material.dart';
import 'package:servllama/features/chat/services/prompt_spells_service.dart';
import 'package:servllama/l10n/l10n.dart';

Future<String?> showPromptSpellsSheet(
  BuildContext context, {
  PromptSpellsService? service,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (_) =>
        _PromptSpellsSheet(service: service ?? PromptSpellsService()),
  );
}

class _PromptSpellsSheet extends StatefulWidget {
  const _PromptSpellsSheet({required this.service});

  final PromptSpellsService service;

  @override
  State<_PromptSpellsSheet> createState() => _PromptSpellsSheetState();
}

class _PromptSpellsSheetState extends State<_PromptSpellsSheet> {
  List<PromptSpell> _custom = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final loaded = await widget.service.loadCustom();
    if (!mounted) return;
    setState(() {
      _custom = loaded;
      _loading = false;
    });
  }

  Future<void> _addSpell() async {
    final l = context.l10n;
    final titleController = TextEditingController();
    final bodyController = TextEditingController();
    final created = await showDialog<PromptSpell>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l.chatPromptSpellAdd),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                key: const Key('prompt_spell_title_input'),
                controller: titleController,
                autofocus: true,
                maxLength: 60,
                decoration: InputDecoration(
                  hintText: l.chatPromptSpellTitleHint,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                key: const Key('prompt_spell_body_input'),
                controller: bodyController,
                minLines: 3,
                maxLines: 6,
                decoration: InputDecoration(
                  hintText: l.chatPromptSpellBodyHint,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l.commonCancel),
          ),
          FilledButton(
            key: const Key('prompt_spell_save_button'),
            onPressed: () {
              final title = titleController.text.trim();
              final body = bodyController.text.trim();
              if (title.isEmpty || body.isEmpty) return;
              Navigator.of(
                dialogContext,
              ).pop(PromptSpell(id: '', title: title, body: body));
            },
            child: Text(l.commonSave),
          ),
        ],
      ),
    );
    titleController.dispose();
    bodyController.dispose();
    if (created == null || !mounted) return;
    final updated = await widget.service.saveCustom(created);
    if (!mounted) return;
    setState(() => _custom = updated);
  }

  Future<void> _deleteSpell(PromptSpell spell) async {
    final updated = await widget.service.deleteCustom(spell.id);
    if (!mounted) return;
    setState(() => _custom = updated);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.65,
      minChildSize: 0.4,
      maxChildSize: 0.9,
      builder: (context, scrollController) => SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 12, 8),
              child: Row(
                children: [
                  Icon(Icons.auto_awesome_rounded, color: colors.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      l.chatPromptSpells,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  FilledButton.tonalIcon(
                    key: const Key('prompt_spell_add_button'),
                    onPressed: _addSpell,
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: Text(l.v2Add),
                  ),
                ],
              ),
            ),
            if (_loading) const LinearProgressIndicator(),
            Expanded(
              child: ListView(
                controller: scrollController,
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  if (_custom.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        l.chatPromptSpellCustom,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: colors.primary,
                        ),
                      ),
                    ),
                    ..._custom.map(
                      (spell) => Card(
                        child: ListTile(
                          title: Text(spell.title),
                          subtitle: Text(
                            spell.body.trim(),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline_rounded),
                            tooltip: l.commonDelete,
                            onPressed: () => _deleteSpell(spell),
                          ),
                          onTap: () => Navigator.of(context).pop(spell.body),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      l.chatPromptSpellBuiltin,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: colors.primary,
                      ),
                    ),
                  ),
                  ...PromptSpellsService.builtinSpells.map(
                    (spell) => Card(
                      child: ListTile(
                        leading: Icon(
                          Icons.auto_fix_high_rounded,
                          color: colors.primary,
                          size: 20,
                        ),
                        title: Text(spell.title),
                        subtitle: Text(
                          spell.body.trim(),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        onTap: () => Navigator.of(context).pop(spell.body),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
