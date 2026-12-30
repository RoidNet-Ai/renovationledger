import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../core/theme.dart';
import '../core/ads/native_ad_card.dart';
import '../data/spec.dart';
import 'artwork.dart';
import 'widgets.dart';

/// The renovation library: 11 chapters of checklists and clauses,
/// searchable, each chapter in its own colour.
class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key});

  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final s = c.strings;
    final theme = Theme.of(context);
    final arabic = c.arabic;
    final query = _query.trim().toLowerCase();
    bool matches(ChapterSpec chapter) {
      if (query.isEmpty) return true;
      final haystack = [
        chapter.title(arabic),
        chapter.subtitle(arabic),
        chapter.title(!arabic),
        for (final item in chapter.items) item.title(arabic),
        for (final item in chapter.items) item.body(arabic),
      ].join(' ').toLowerCase();
      return haystack.contains(query);
    }

    final chapters = c.content.chapters.where(matches).toList();
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
        PageHeader(
          kicker: s.t('reference'),
          title: s.t('tabLibrary'),
          subtitle: s.t('libraryIntro'),
          trailing: Pill(
            text: s.tn('itemsCount', c.content.itemCount),
            tone: PillTone.quiet,
          ),
        ),
        const SizedBox(height: 14),
        const HeroArt(motif: 'hammer', height: 130),
        const SizedBox(height: 14),
        TextField(
          onChanged: (value) => setState(() => _query = value),
          decoration: InputDecoration(
            hintText: s.t('librarySearchHint'),
            prefixIcon: const Icon(Icons.search),
          ),
        ),
        const SizedBox(height: 16),
        if (chapters.isEmpty)
          SectionCard(
            child: EmptyState(
              title: s.t('noResults'),
              body: s.t('tryOtherWord'),
              icon: Icons.search_off,
            ),
          )
        else
          for (var i = 0; i < chapters.length; i++) ...[
            Container(
              decoration: BoxDecoration(
                color: blockColor(i).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
                border:
                    Border.all(color: blockColor(i).withValues(alpha: 0.35)),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ChapterPage(chapter: chapters[i]),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: blockColor(i),
                            child: const Icon(Icons.menu_book,
                                color: Colors.white),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              chapters[i].title(arabic),
                              style: theme.textTheme.titleLarge
                                  ?.copyWith(fontWeight: FontWeight.w900),
                            ),
                          ),
                          const Icon(Icons.chevron_right),
                        ],
                      ),
                      if (chapters[i].subtitle(arabic).isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(chapters[i].subtitle(arabic),
                            style: theme.textTheme.bodyMedium),
                      ],
                      const SizedBox(height: 12),
                      ProgressLine(
                        value: chapters[i].taskCount == 0
                            ? 0
                            : c.chapterDone(chapters[i]) /
                                chapters[i].taskCount,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        s.tn('stepsDone', chapters[i].taskCount, {
                          'done': '${c.chapterDone(chapters[i])}',
                          'total': '${chapters[i].taskCount}',
                        }),
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (i == 2) NativeAdCard(arabic: arabic),
          ],
        ],
      ),
    );
  }
}

class ChapterPage extends StatelessWidget {
  const ChapterPage({super.key, required this.chapter});
  final ChapterSpec chapter;

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final s = c.strings;
    final theme = Theme.of(context);
    final p = Palette.of(c.spec, theme.brightness);
    final arabic = c.arabic;

    return Scaffold(
      appBar: AppBar(title: Text(chapter.title(arabic))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          if (chapter.subtitle(arabic).isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 4, 4, 12),
              child: Text(chapter.subtitle(arabic), style: theme.textTheme.bodyMedium),
            ),
          for (final item in chapter.items)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              child: Material(
                color: p.card,
                clipBehavior: Clip.antiAlias,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: p.line),
                ),
              child: Theme(
                data: theme.copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  tilePadding: const EdgeInsets.symmetric(horizontal: 14),
                  childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
                  title: Text(item.title(arabic), style: theme.textTheme.titleMedium),
                  children: [
                    if (item.body(arabic).isNotEmpty)
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Text(
                            item.body(arabic),
                            style: theme.textTheme.bodyLarge,
                          ),
                        ),
                      ),
                    for (final task in item.tasks)
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        controlAffinity: ListTileControlAffinity.leading,
                        value: c.taskDone(task.id),
                        onChanged: (_) => c.toggleTask(task.id),
                        title: Text(task.label(arabic), style: theme.textTheme.bodyLarge),
                      ),
                  ],
                ),
              ),
              ),
            ),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: () => c.markChapter(chapter, true),
            child: Text(s.t('markAll')),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => c.markChapter(chapter, false),
            child: Text(s.t('resetProgress')),
          ),
        ],
      ),
    );
  }
}
