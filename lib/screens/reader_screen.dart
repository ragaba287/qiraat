import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data.dart';
import '../settings.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'word_sheet.dart';

class ReaderScreen extends StatefulWidget {
  const ReaderScreen({super.key, required this.initialPage});
  final int initialPage;

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  late final PageController _ctrl = PageController(initialPage: widget.initialPage - 1);
  late int _page = widget.initialPage;
  bool _hafs = false;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void jumpTo(int page) {
    _ctrl.jumpToPage(page - 1);
  }

  Future<void> _toggleHafs() async {
    final data = AppScope.of(context).data;
    if (!_hafs && data.hafsPages == null) {
      await data.loadHafs();
      if (!mounted) return;
    }
    setState(() => _hafs = !_hafs);
  }

  void _fontSheet() {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (ctx) => ListenableBuilder(
        listenable: AppScope.of(context).settings,
        builder: (ctx, _) {
          final s = AppScope.of(context).settings;
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Text('حجم الخط', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              Row(children: [
                const Text('أ', style: TextStyle(fontSize: 14)),
                Expanded(
                  child: Slider(
                    value: s.fontSize,
                    min: 18,
                    max: 40,
                    divisions: 11,
                    onChanged: (v) => s.fontSize = v,
                  ),
                ),
                const Text('أ', style: TextStyle(fontSize: 26)),
              ]),
            ]),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final data = scope.data;
    final s = scope.settings;
    final p = Palette.of(context);
    final sura = data.suraOfPage(_page);
    final marked = s.isBookmarked(_page);

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 64,
        title: Column(children: [
          Text('سورة ${sura.name}', style: const TextStyle(fontFamily: 'Qumbul', fontSize: 22, height: 1.4)),
          Text('الجزء ${ar(data.juzOfPage(_page))} · صفحة ${ar(_page)}',
              style: TextStyle(fontSize: 12, color: p.muted)),
        ]),
        actions: [
          IconButton(
            tooltip: marked ? 'إزالة العلامة' : 'علامة على الصفحة',
            icon: Icon(marked ? Icons.bookmark : Icons.bookmark_border),
            onPressed: () => s.toggleBookmark(_page),
          ),
          PopupMenuButton<String>(
            onSelected: (v) {
              switch (v) {
                case 'hafs':
                  _toggleHafs();
                case 'colors':
                  s.showDiffs = !s.showDiffs;
                case 'font':
                  _fontSheet();
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(value: 'hafs', child: Text(_hafs ? 'العودة لرواية قنبل' : 'عرض الصفحة برواية حفص')),
              PopupMenuItem(value: 'colors', child: Text(s.showDiffs ? 'إخفاء تلوين الفروق' : 'إظهار تلوين الفروق')),
              const PopupMenuItem(value: 'font', child: Text('حجم الخط')),
            ],
          ),
        ],
      ),
      body: Column(children: [
        _RiwayaSwitch(hafs: _hafs, onChanged: (h) => h != _hafs ? _toggleHafs() : null),
        Expanded(
          child: PageView.builder(
            controller: _ctrl,
            itemCount: QuranData.pageCount,
            onPageChanged: (i) {
              setState(() => _page = i + 1);
              s.lastPage = i + 1;
            },
            itemBuilder: (_, i) => _hafs
                ? _HafsPage(page: i + 1)
                : MushafPage(page: i + 1, onJump: jumpTo),
          ),
        ),
        if (!_hafs && s.showDiffs)
          Container(
            width: double.infinity,
            color: p.card,
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
            child: SafeArea(
              top: false,
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 14,
                runSpacing: 6,
                children: [
                  for (final t in [DiffType.letter, DiffType.haKinaya, DiffType.mimSila])
                    if (s.showType(t)) LegendDot(t),
                ],
              ),
            ),
          ),
      ]),
    );
  }
}

class _RiwayaSwitch extends StatelessWidget {
  const _RiwayaSwitch({required this.hafs, required this.onChanged});
  final bool hafs;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
      child: SizedBox(
        width: double.infinity,
        child: SegmentedButton<bool>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: false, label: Text('قنبل عن ابن كثير')),
            ButtonSegment(value: true, label: Text('قارن مع: حفص')),
          ],
          selected: {hafs},
          onSelectionChanged: (v) => onChanged(v.first),
        ),
      ),
    );
  }
}

/// إطار الصفحة الذهبي.
class _PageFrame extends StatelessWidget {
  const _PageFrame({required this.page, required this.juz, required this.child});
  final int page;
  final int juz;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: p.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: p.line),
        ),
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(11),
            border: Border.all(color: p.gold, width: 2),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            child,
            const SizedBox(height: 8),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('الجزء ${ar(juz)}', style: TextStyle(fontSize: 12, color: p.muted)),
              Text(ar(page), style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: p.goldInk)),
            ]),
          ]),
        ),
      ),
    );
  }
}

const _basmala = 'بِسۡمِ ٱللَّهِ ٱلرَّحۡمَٰنِ ٱلرَّحِيمِ';

class MushafPage extends StatefulWidget {
  const MushafPage({super.key, required this.page, required this.onJump});
  final int page;
  final ValueChanged<int> onJump;

  @override
  State<MushafPage> createState() => _MushafPageState();
}

class _MushafPageState extends State<MushafPage> {
  final List<TapGestureRecognizer> _recs = [];

  void _clear() {
    for (final r in _recs) {
      r.dispose();
    }
    _recs.clear();
  }

  @override
  void dispose() {
    _clear();
    super.dispose();
  }

  TapGestureRecognizer _tap(VoidCallback f) {
    final r = TapGestureRecognizer()..onTap = f;
    _recs.add(r);
    return r;
  }

  @override
  Widget build(BuildContext context) {
    _clear();
    final scope = AppScope.of(context);
    final data = scope.data;
    final s = scope.settings;
    final p = Palette.of(context);
    final base = quranStyle(context, s.fontSize);
    final ayat = data.pages[widget.page - 1];

    final blocks = <Widget>[];
    var spans = <InlineSpan>[];

    void flush() {
      if (spans.isEmpty) return;
      blocks.add(Text.rich(TextSpan(style: base, children: spans), textAlign: TextAlign.justify));
      spans = <InlineSpan>[];
    }

    for (final a in ayat) {
      if (a.number == 1) {
        flush();
        blocks.add(SuraHeader(sura: data.sura(a.sura)));
        if (a.sura != 1 && a.sura != 9) {
          blocks.add(Text(_basmala, textAlign: TextAlign.center, style: base));
        }
      }
      for (final w in a.words) {
        if (s.colors(w.diff)) {
          final c = p.diff(w.diff);
          spans.add(TextSpan(
            text: w.text,
            style: TextStyle(color: c),
            recognizer: _tap(() => showWordSheet(context, a, w, onJump: widget.onJump)),
          ));
          spans.add(const TextSpan(text: ' '));
        } else {
          spans.add(TextSpan(text: '${w.text} '));
        }
      }
      spans.add(TextSpan(
        text: '\u00A0${ar(a.number)} ',
        style: TextStyle(color: p.goldInk),
        recognizer: _tap(() => _ayahSheet(context, a)),
      ));
    }
    flush();

    return _PageFrame(
      page: widget.page,
      juz: data.juzOfPage(widget.page),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: blocks),
    );
  }

  void _ayahSheet(BuildContext context, Ayah a) {
    final data = AppScope.of(context).data;
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('سورة ${data.sura(a.sura).name} · الآية ${ar(a.number)}',
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
          const SizedBox(height: 8),
          Text(a.text, style: quranStyle(context, 22)),
          const SizedBox(height: 12),
          FilledButton.icon(
            icon: const Icon(Icons.copy),
            label: const Text('نسخ الآية'),
            onPressed: () {
              Clipboard.setData(ClipboardData(
                  text: '${a.text} ﴿${ar(a.number)}﴾\n[سورة ${data.sura(a.sura).name} — رواية قنبل عن ابن كثير]'));
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم نسخ الآية')));
            },
          ),
        ]),
      ),
    );
  }
}

class _HafsPage extends StatelessWidget {
  const _HafsPage({required this.page});
  final int page;

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final data = scope.data;
    final p = Palette.of(context);
    final base = quranStyle(context, scope.settings.fontSize, family: 'Hafs');
    final ayat = data.hafsPages?[page - 1] ?? const <HafsAyah>[];

    final blocks = <Widget>[
      Container(
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(color: p.paper, borderRadius: BorderRadius.circular(8)),
        child: Text('هذه الصفحة برواية حفص عن عاصم — للمقارنة',
            textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: p.muted)),
      ),
    ];
    var spans = <InlineSpan>[];
    void flush() {
      if (spans.isEmpty) return;
      blocks.add(Text.rich(TextSpan(style: base, children: spans), textAlign: TextAlign.justify));
      spans = <InlineSpan>[];
    }

    for (final a in ayat) {
      if (a.number == 1) {
        flush();
        final su = data.sura(a.sura);
        blocks.add(SuraHeader(sura: su, showCount: false));
        if (a.sura != 1 && a.sura != 9) {
          blocks.add(Text(_basmala, textAlign: TextAlign.center, style: base));
        }
      }
      spans.add(TextSpan(text: '${a.text}\u00A0'));
      spans.add(TextSpan(text: '${ar(a.number)} ', style: TextStyle(color: p.goldInk)));
    }
    flush();
    return _PageFrame(page: page, juz: data.juzOfPage(page), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: blocks));
  }
}
