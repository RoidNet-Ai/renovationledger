import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../data/store.dart';
import 'artwork.dart';
import 'project_wizard.dart';
import 'widgets.dart';

/// The project on one page: budget, rooms, and the facts you are asked
/// for on the phone (contract, contractor, permit, drawings). Edit and
/// Delete for the project itself live here, with visible text buttons.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final s = c.strings;
    final theme = Theme.of(context);
    final project = c.activeProject;
    final profile = c.spec.profile;
    String money(num value) =>
        formatAmount(value, c.currency, arabic: c.arabic);

    return Scaffold(
      appBar: AppBar(title: Text(s.t('projectDetails'))),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
          const HeroArt(motif: 'hammer', height: 140),
          const SizedBox(height: 14),
          if (project != null) ...[
            SectionCard(
              title: '${project['name'] ?? ''}',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FactRow(
                      label: s.t('budgetTarget'),
                      value: money(c.budgetTarget)),
                  FactRow(
                      label: s.t('contingency'),
                      value: '${c.contingencyPct}%'),
                  FactRow(
                      label: s.t('budgetWithSafety'),
                      value: money(c.budgetWithSafety)),
                  const SizedBox(height: 8),
                  EditDeleteButtons(
                    onEdit: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            ProjectWizardPage(project: project),
                      ),
                    ),
                    onDelete: () async {
                      if (await confirmDelete(
                          context, '${project['name'] ?? ''}')) {
                        await c.deleteProject('${project['id']}');
                        if (context.mounted) {
                          Navigator.of(context).maybePop();
                        }
                      }
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (c.projectRooms.isNotEmpty)
              SectionCard(
                title: s.t('rooms'),
                child: Column(
                  children: [
                    for (var i = 0; i < c.projectRooms.length; i++)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          backgroundColor: blockColor(i),
                          child: Icon(
                              roomIcon('${c.projectRooms[i]['name']}'),
                              color: Colors.white),
                        ),
                        title: Text('${c.projectRooms[i]['name']}',
                            style: theme.textTheme.titleMedium),
                        trailing: Text(
                          money(c.projectRooms[i]['budget'] is num
                              ? c.projectRooms[i]['budget'] as num
                              : 0),
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                  ],
                ),
              ),
            const SizedBox(height: 12),
          ],
          if (profile != null) ...[
            PageHeader(
              kicker: s.t('projectDetails'),
              title: profile.title(c.arabic),
              subtitle: profile.intro(c.arabic),
            ),
            const SizedBox(height: 14),
            for (final group in profile.groups) ...[
              SectionCard(
                title: group.title(c.arabic),
                child: Column(
                  children: [
                    for (final field in group.fields)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(field.label(c.arabic),
                            style: theme.textTheme.titleMedium),
                        subtitle: Text(
                          c.profileValue(field.id).isEmpty
                              ? s.t('notFilled')
                              : c.profileValue(field.id),
                        ),
                        trailing: const Icon(Icons.edit_outlined),
                        onTap: () => _editField(
                            context, field.id, field.label(c.arabic)),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
            FilledButton.icon(
              onPressed: () async {
                final lines = <String>[
                  profile.title(c.arabic),
                  for (final field in profile.fields)
                    if (c.profileValue(field.id).isNotEmpty)
                      '${field.label(c.arabic)}: ${c.profileValue(field.id)}',
                ];
                await Clipboard.setData(
                    ClipboardData(text: lines.join('\n')));
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(s.t('copied'))),
                  );
                }
              },
              icon: const Icon(Icons.copy),
              label: Text(s.t('copyAsText')),
            ),
          ],
          ],
        ),
      ),
    );
  }

  Future<void> _editField(
      BuildContext context, String fieldId, String label) async {
    final c = AppScope.of(context);
    final s = c.strings;
    final controller =
        TextEditingController(text: c.profileValue(fieldId));
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(label),
        content: TextField(controller: controller, maxLines: 3),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(s.t('cancel')),
          ),
          FilledButton(
            onPressed: () async {
              await c.saveProfileValue(fieldId, controller.text);
              if (dialogContext.mounted) {
                Navigator.of(dialogContext).pop();
              }
            },
            child: Text(s.t('save')),
          ),
        ],
      ),
    );
    controller.dispose();
  }
}
