import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../core/ads/fullscreen_ads.dart';
import '../core/rating.dart';
import '../data/store.dart';
import 'artwork.dart';
import 'paywall.dart';
import 'wizard.dart';

/// Add or edit one entry, one question per page. The kind decides the
/// questions: a quote asks who quoted, a material asks quantity and
/// price, a task asks who does it. Editing uses the same pages with the
/// answers already filled in.
class RecordEditorPage extends StatefulWidget {
  const RecordEditorPage({super.key, this.record, this.initialKind});

  final Map<String, dynamic>? record;
  final String? initialKind;

  @override
  State<RecordEditorPage> createState() => _RecordEditorPageState();
}

class _RecordEditorPageState extends State<RecordEditorPage> {
  late final String _kind;
  late final TextEditingController _title;
  late final TextEditingController _amount;
  late final TextEditingController _amountPaid;
  late final TextEditingController _contractor;
  late final TextEditingController _room;
  late final TextEditingController _qty;
  late final TextEditingController _unitPrice;
  late final TextEditingController _supplier;
  late final TextEditingController _owner;
  late final TextEditingController _note;
  DateTime _date = DateTime.now();
  String _category = 'other';
  String _status = 'planned';
  String _paidState = 'due';
  bool _approved = false;
  bool _done = false;
  String? _photoPath;

  bool get _isNew => widget.record == null;

  @override
  void initState() {
    super.initState();
    final r = widget.record;
    _kind = '${r?['kind'] ?? widget.initialKind ?? 'payment'}';
    String text(String key) => '${r?[key] ?? ''}';
    _title = TextEditingController(text: text('stage'));
    _amount = TextEditingController(
        text: r?['amount'] == null ? '' : '${r!['amount']}');
    _amountPaid = TextEditingController(
        text: r?['amountPaid'] == null ? '' : '${r!['amountPaid']}');
    _contractor = TextEditingController(text: text('contractor'));
    _room = TextEditingController(text: text('room'));
    _qty = TextEditingController(text: r?['qty'] == null ? '' : '${r!['qty']}');
    _unitPrice = TextEditingController(
        text: r?['unitPrice'] == null ? '' : '${r!['unitPrice']}');
    _supplier = TextEditingController(text: text('supplier'));
    _owner = TextEditingController(text: text('owner'));
    _note = TextEditingController(text: text('note'));
    _date = parseDate(r?['due']) ?? DateTime.now();
    _category = text('category').isEmpty ? 'other' : text('category');
    _status = text('status').isEmpty ? 'planned' : text('status');
    _approved = r?['approved'] == true;
    _done = r?['done'] == true;
    _photoPath = text('invoice').isEmpty ? null : text('invoice');
    if (r?['paid'] == true) {
      _paidState = 'paid';
    } else if ((r?['amountPaid'] as num? ?? 0) > 0) {
      _paidState = 'partial';
    }
  }

  @override
  void dispose() {
    for (final controller in [
      _title, _amount, _amountPaid, _contractor, _room, _qty,
      _unitPrice, _supplier, _owner, _note,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  num _num(TextEditingController controller) =>
      num.tryParse(controller.text.trim().replaceAll(',', '')) ?? 0;

  Future<void> _pickPhoto(ImageSource source) async {
    try {
      final picked = await ImagePicker().pickImage(source: source);
      if (picked != null && mounted) {
        setState(() => _photoPath = picked.path);
      }
    } catch (_) {
      // No camera or permission: the entry still saves without a photo.
    }
  }

  Future<void> _save() async {
    final c = AppScope.of(context);
    if (_isNew && c.atFreeLimit) {
      await showPaywall(context);
      return;
    }
    final existing = widget.record;
    final record = <String, dynamic>{
      ...?existing,
      'id': existing?['id'] ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      'createdAt': existing?['createdAt'] ??
          DateTime.now().toIso8601String(),
      'kind': _kind,
      'stage': _title.text.trim(),
      'contractor': _contractor.text.trim(),
      'room': _room.text.trim(),
      'category': _category,
      'due': isoDate(_date),
      'note': _note.text.trim(),
      'invoice': _photoPath ?? '',
    };
    record.remove('example');
    switch (_kind) {
      case 'material':
        final qty = _num(_qty);
        final unitPrice = _num(_unitPrice);
        record['qty'] = qty;
        record['unitPrice'] = unitPrice;
        record['amount'] = qty * unitPrice;
        record['supplier'] = _supplier.text.trim();
        record['status'] = _status;
        record['paid'] = _status == 'bought';
      case 'task':
        record['amount'] = 0;
        record['owner'] = _owner.text.trim();
        record['done'] = _done;
      case 'quote':
        record['amount'] = _num(_amount);
      case 'change':
        record['amount'] = _num(_amount);
        record['approved'] = _approved;
        record['paid'] = _paidState == 'paid';
        record['amountPaid'] =
            _paidState == 'partial' ? _num(_amountPaid) : 0;
      default:
        record['amount'] = _num(_amount);
        record['paid'] = _paidState == 'paid';
        record['amountPaid'] =
            _paidState == 'partial' ? _num(_amountPaid) : 0;
        if (_kind == 'payment') record['approved'] = true;
    }
    await c.saveRecord(record);
    if (!mounted) return;
    Navigator.of(context).pop(true);
    // Natural break after a save, capped inside. Rating only at a real
    // value moment and capped inside Rating.
    FullscreenAds.maybeShowInterstitial();
    await Rating.maybeAskAtValueMoment();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final s = c.strings;
    final theme = Theme.of(context);
    final stageLabel =
        c.spec.field('stage')?.label(c.arabic) ?? s.t('whatFor');
    final rooms = [
      for (final room in c.projectRooms) '${room['name'] ?? ''}',
    ].where((name) => name.isNotEmpty).toList();

    WizardStep textStep(
      String title,
      TextEditingController controller, {
      IconData icon = Icons.edit,
      bool skippable = false,
      TextInputType? keyboardType,
      String? hint,
      int maxLines = 1,
      String? subtitle,
    }) =>
        WizardStep(
          title: title,
          subtitle: subtitle,
          icon: icon,
          skippable: skippable,
          child: BigTextAnswer(
            controller: controller,
            hint: hint,
            keyboardType: keyboardType,
            maxLines: maxLines,
          ),
        );

    final dateStep = WizardStep(
      title: s.t('whenDate'),
      icon: Icons.calendar_month,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: blockColor(3).withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              formatDate(_date, c.arabic),
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineMedium,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: _date,
                firstDate: DateTime(DateTime.now().year - 5),
                lastDate: DateTime(DateTime.now().year + 5),
              );
              if (picked != null && mounted) {
                setState(() => _date = picked);
              }
            },
            icon: const Icon(Icons.calendar_month),
            label: Text(s.t('pickDate')),
          ),
        ],
      ),
    );

    final roomStep = WizardStep(
      title: s.t('whichRoom'),
      icon: Icons.meeting_room,
      skippable: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (rooms.isNotEmpty)
            ChoiceCards(
              options: [
                for (final room in rooms)
                  (id: room, label: room, icon: roomIcon(room)),
                (id: '', label: s.t('wholeHome'), icon: Icons.home),
              ],
              selected: _room.text,
              onChanged: (value) => setState(() => _room.text = value),
            ),
          BigTextAnswer(controller: _room, hint: s.t('roomName')),
        ],
      ),
    );

    final categoryStep = WizardStep(
      title: s.t('whichCategory'),
      icon: Icons.category,
      skippable: true,
      child: ChoiceCards(
        options: [
          (id: 'kitchen', label: s.t('catKitchen'), icon: Icons.kitchen),
          (id: 'bathroom', label: s.t('catBathroom'), icon: Icons.bathtub),
          (id: 'flooring', label: s.t('catFlooring'), icon: Icons.grid_on),
          (id: 'paint', label: s.t('catPaint'), icon: Icons.format_paint),
          (id: 'electrical', label: s.t('catElectrical'), icon: Icons.electrical_services),
          (id: 'plumbing', label: s.t('catPlumbing'), icon: Icons.plumbing),
          (id: 'other', label: s.t('catOther'), icon: Icons.more_horiz),
        ],
        selected: _category,
        onChanged: (value) => setState(() => _category = value),
      ),
    );

    final paidStep = WizardStep(
      title: s.t('isItPaid'),
      icon: Icons.payments,
      child: ChoiceCards(
        options: [
          (id: 'paid', label: s.t('statusPaid'), icon: Icons.check_circle),
          (id: 'partial', label: s.t('statusPartial'), icon: Icons.pie_chart),
          (id: 'due', label: s.t('statusDue'), icon: Icons.schedule),
        ],
        selected: _paidState,
        onChanged: (value) => setState(() => _paidState = value),
      ),
    );

    final photoStep = WizardStep(
      title: s.t('photoQ'),
      icon: Icons.photo_camera,
      skippable: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_photoPath != null && File(_photoPath!).existsSync()) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.file(File(_photoPath!), height: 220, fit: BoxFit.cover),
            ),
            const SizedBox(height: 14),
          ],
          FilledButton.icon(
            onPressed: () => _pickPhoto(ImageSource.camera),
            icon: const Icon(Icons.photo_camera),
            label: Text(s.t('receiptPhoto')),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => _pickPhoto(ImageSource.gallery),
            icon: const Icon(Icons.photo_library),
            label: Text(s.t('choosePhoto')),
          ),
          if (_photoPath != null)
            TextButton(
              onPressed: () => setState(() => _photoPath = null),
              child: Text(s.t('removePhoto')),
            ),
        ],
      ),
    );

    final notesStep = textStep(s.t('notesQ'), _note,
        icon: Icons.note_alt, skippable: true, maxLines: 4);

    final amountStep = textStep(s.t('howMuch'), _amount,
        icon: Icons.attach_money,
        keyboardType: const TextInputType.numberWithOptions(decimal: true));

    final steps = switch (_kind) {
      'quote' => [
          textStep(stageLabel, _title, icon: Icons.request_quote,
              subtitle: s.t('quotesNote')),
          textStep(s.t('quoteFrom'), _contractor, icon: Icons.person),
          amountStep,
          roomStep,
          dateStep,
          notesStep,
        ],
      'change' => [
          textStep(stageLabel, _title, icon: Icons.change_circle),
          textStep(s.t('whoPaid'), _contractor, icon: Icons.person),
          amountStep,
          WizardStep(
            title: s.t('isApproved'),
            icon: Icons.verified,
            subtitle: s.t('committedNote'),
            child: ChoiceCards(
              options: [
                (id: 'yes', label: s.t('approved'), icon: Icons.check_circle),
                (id: 'no', label: s.t('pending'), icon: Icons.schedule),
              ],
              selected: _approved ? 'yes' : 'no',
              onChanged: (value) =>
                  setState(() => _approved = value == 'yes'),
            ),
          ),
          paidStep,
          if (_paidState == 'partial')
            textStep(s.t('paidHowMuch'), _amountPaid,
                icon: Icons.payments,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true)),
          dateStep,
          notesStep,
        ],
      'material' => [
          textStep(s.t('materialWhat'), _title, icon: Icons.inventory_2),
          textStep(s.t('materialQty'), _qty,
              icon: Icons.numbers,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true)),
          textStep(s.t('materialPrice'), _unitPrice,
              icon: Icons.attach_money,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true)),
          textStep(s.t('materialSupplier'), _supplier,
              icon: Icons.store, skippable: true),
          WizardStep(
            title: s.t('materialStatus'),
            icon: Icons.local_shipping,
            child: ChoiceCards(
              options: [
                (id: 'planned', label: s.t('statusPlanned'), icon: Icons.edit_note),
                (id: 'ordered', label: s.t('statusOrdered'), icon: Icons.local_shipping),
                (id: 'bought', label: s.t('statusBought'), icon: Icons.check_circle),
              ],
              selected: _status,
              onChanged: (value) => setState(() => _status = value),
            ),
          ),
          roomStep,
          categoryStep,
          dateStep,
          notesStep,
        ],
      'task' => [
          textStep(s.t('taskWhat'), _title, icon: Icons.task_alt),
          textStep(s.t('taskWho'), _owner, icon: Icons.person),
          roomStep,
          dateStep,
          WizardStep(
            title: s.t('done'),
            icon: Icons.check_circle,
            child: ChoiceCards(
              options: [
                (id: 'yes', label: s.t('done'), icon: Icons.check_circle),
                (id: 'no', label: s.t('pending'), icon: Icons.schedule),
              ],
              selected: _done ? 'yes' : 'no',
              onChanged: (value) => setState(() => _done = value == 'yes'),
            ),
          ),
          notesStep,
        ],
      'expense' => [
          textStep(stageLabel, _title, icon: Icons.receipt_long,
              subtitle: s.t('expensesNote')),
          amountStep,
          categoryStep,
          roomStep,
          textStep(s.t('whoPaid'), _contractor,
              icon: Icons.person, skippable: true),
          dateStep,
          paidStep,
          photoStep,
          notesStep,
        ],
      _ => [
          textStep(stageLabel, _title, icon: Icons.payments,
              subtitle: _isNew && c.freeUsed == 0
                  ? s.t('firstEntryBody')
                  : null),
          textStep(s.t('whoPaid'), _contractor, icon: Icons.person),
          amountStep,
          roomStep,
          dateStep,
          paidStep,
          if (_paidState == 'partial')
            textStep(s.t('paidHowMuch'), _amountPaid,
                icon: Icons.payments,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true)),
          photoStep,
          notesStep,
        ],
    };

    return OneQuestionWizard(
      steps: steps,
      onFinish: _save,
      finishLabel: s.t('saveEntry'),
    );
  }
}

/// Ask what to add (one question), then open that wizard. The free
/// limit and the rewarded entry are explained before the paywall.
Future<void> addEntryFlow(BuildContext context) async {
  final c = AppScope.of(context);
  final s = c.strings;
  if (c.atFreeLimit) {
    await showPaywall(context);
    return;
  }
  final kind = await Navigator.of(context).push<String>(
    MaterialPageRoute(
      builder: (routeContext) => _KindPickerPage(title: s.t('kindQ')),
    ),
  );
  if (kind == null || !context.mounted) return;
  await Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => RecordEditorPage(initialKind: kind),
    ),
  );
}

class _KindPickerPage extends StatelessWidget {
  const _KindPickerPage({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context).strings;
    final kinds = <({String id, String label, IconData icon})>[
      (id: 'payment', label: s.t('kindPayment'), icon: Icons.payments),
      (id: 'expense', label: s.t('kindExpense'), icon: Icons.receipt_long),
      (id: 'quote', label: s.t('kindQuote'), icon: Icons.request_quote),
      (id: 'change', label: s.t('kindChange'), icon: Icons.change_circle),
      (id: 'material', label: s.t('kindMaterial'), icon: Icons.inventory_2),
      (id: 'task', label: s.t('kindTask'), icon: Icons.task_alt),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: ChoiceCards(
          options: kinds,
          selected: '',
          onChanged: (kind) => Navigator.of(context).pop(kind),
        ),
      ),
    );
  }
}
