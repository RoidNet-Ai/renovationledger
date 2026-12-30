import 'package:material_ui/material_ui.dart';

import '../app.dart';
import 'artwork.dart';
import 'paywall.dart';
import 'wizard.dart';

/// Add or edit a project, one question per page: name, budget target,
/// safety extra percent, then the rooms with a budget for each.
class ProjectWizardPage extends StatefulWidget {
  const ProjectWizardPage({super.key, this.project});
  final Map<String, dynamic>? project;

  @override
  State<ProjectWizardPage> createState() => _ProjectWizardPageState();
}

class _ProjectWizardPageState extends State<ProjectWizardPage> {
  late final TextEditingController _name;
  late final TextEditingController _budget;
  late final TextEditingController _contingency;
  late final TextEditingController _roomName;
  late final TextEditingController _roomBudget;
  late List<Map<String, dynamic>> _rooms;

  @override
  void initState() {
    super.initState();
    final p = widget.project;
    _name = TextEditingController(text: '${p?['name'] ?? ''}');
    _budget = TextEditingController(
        text: p?['budget'] == null ? '' : '${p!['budget']}');
    _contingency = TextEditingController(
        text: p?['contingencyPct'] == null ? '10' : '${p!['contingencyPct']}');
    _roomName = TextEditingController();
    _roomBudget = TextEditingController();
    final rooms = p?['rooms'];
    _rooms = rooms is List
        ? rooms
            .whereType<Map>()
            .map((e) => e.cast<String, dynamic>())
            .toList()
        : [];
  }

  @override
  void dispose() {
    for (final controller in [_name, _budget, _contingency, _roomName, _roomBudget]) {
      controller.dispose();
    }
    super.dispose();
  }

  num _num(TextEditingController controller) =>
      num.tryParse(controller.text.trim().replaceAll(',', '')) ?? 0;

  Future<void> _save() async {
    final c = AppScope.of(context);
    if (widget.project == null && c.atProjectLimit) {
      await showPaywall(context);
      return;
    }
    final project = <String, dynamic>{
      ...?widget.project,
      'id': widget.project?['id'] ??
          'project-${DateTime.now().microsecondsSinceEpoch}',
      'name': _name.text.trim(),
      'budget': _num(_budget),
      'contingencyPct': _num(_contingency),
      'rooms': _rooms,
    };
    project.remove('example');
    await c.saveProject(project);
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final s = c.strings;
    final theme = Theme.of(context);
    return OneQuestionWizard(
      finishLabel: s.t('save'),
      onFinish: _save,
      steps: [
        WizardStep(
          title: s.t('projectNameQ'),
          icon: Icons.home_work,
          child: BigTextAnswer(controller: _name, hint: s.t('projectName')),
        ),
        WizardStep(
          title: s.t('budgetQ'),
          icon: Icons.savings,
          skippable: true,
          child: BigTextAnswer(
            controller: _budget,
            hint: s.t('budgetTarget'),
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
          ),
        ),
        WizardStep(
          title: s.t('contingencyQ'),
          icon: Icons.shield,
          subtitle: s.t('contingency'),
          skippable: true,
          child: BigTextAnswer(
            controller: _contingency,
            hint: '10',
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
          ),
        ),
        WizardStep(
          title: s.t('roomsQ'),
          icon: Icons.meeting_room,
          skippable: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(s.t('setupHint'), style: theme.textTheme.bodyLarge),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final roomName in [
                    s.t('catKitchen'),
                    s.t('catBathroom'),
                    s.t('roomLiving'),
                    s.t('roomBedroom'),
                    s.t('catPaint'),
                    s.t('catFlooring'),
                  ])
                    ActionChip(
                      avatar: Icon(roomIcon(roomName), size: 18),
                      label: Text(roomName),
                      onPressed: () {
                        if (_rooms.any((r) => r['name'] == roomName)) return;
                        setState(() => _rooms = [
                              ..._rooms,
                              {'name': roomName, 'budget': 0},
                            ]);
                      },
                    ),
                ],
              ),
              const SizedBox(height: 16),
              for (var i = 0; i < _rooms.length; i++)
                Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: blockColor(i).withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Icon(roomIcon('${_rooms[i]['name']}'),
                          color: blockColor(i)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text('${_rooms[i]['name']}',
                            style: theme.textTheme.titleMedium),
                      ),
                      Text('${_rooms[i]['budget'] ?? 0}',
                          style: theme.textTheme.titleMedium),
                      IconButton(
                        icon: const Icon(Icons.delete_outline),
                        tooltip: s.t('delete'),
                        onPressed: () =>
                            setState(() => _rooms.removeAt(i)),
                      ),
                    ],
                  ),
                ),
              BigTextAnswer(controller: _roomName, hint: s.t('addRoomHint')),
              const SizedBox(height: 12),
              BigTextAnswer(
                controller: _roomBudget,
                hint: s.t('roomBudget'),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () {
                  final name = _roomName.text.trim();
                  if (name.isEmpty) return;
                  setState(() {
                    _rooms = [
                      ..._rooms,
                      {'name': name, 'budget': _num(_roomBudget)},
                    ];
                    _roomName.clear();
                    _roomBudget.clear();
                  });
                },
                icon: const Icon(Icons.add),
                label: Text(s.t('addRoom')),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
