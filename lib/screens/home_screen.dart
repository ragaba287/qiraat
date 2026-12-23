import 'package:flutter/material.dart';

import '../data.dart';
import '../settings.dart';
import '../theme.dart';
import '../widgets/common.dart';

const _qurra = [
  ('نافع المدني', ['قالون', 'ورش']),
  ('ابن كثير المكي', ['البزّي', 'قنبل']),
  ('أبو عمرو البصري', ['الدوري', 'السوسي']),
  ('ابن عامر الشامي', ['هشام', 'ابن ذكوان']),
  ('عاصم الكوفي', ['شعبة', 'حفص']),
  ('حمزة الكوفي', ['خلف', 'خلّاد']),
  ('الكسائي الكوفي', ['أبو الحارث', 'الدوري']),
  ('أبو جعفر المدني', ['ابن وردان', 'ابن جمّاز']),
];

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final data = scope.data;
    final s = scope.settings;
    final p = Palette.of(context);
    final last = s.lastPage;
    final sura = data.suraOfPage(last);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('السلام عليكم', style: TextStyle(fontSize: 13, color: p.muted)),
              Text('القراءات',
                  style: TextStyle(fontSize: 32, fontWeight: FontWeight.w700, color: Theme.of(context).colorScheme.primary)),
            ]),
          ),
          // تابع القراءة
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(color: brandGreen, borderRadius: BorderRadius.circular(20)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                const Expanded(child: Text('تابع القراءة', style: TextStyle(fontSize: 12, color: Color(0xFFCFE1D8)))),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: const Color(0xFF2A6E5B), borderRadius: BorderRadius.circular(99)),
                  child: const Text('قنبل عن ابن كثير', style: TextStyle(fontSize: 12, color: Color(0xFFF3E3BE))),
                ),
              ]),
              const SizedBox(height: 10),
              Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('سورة ${sura.name}',
                        style: const TextStyle(fontFamily: 'Qumbul', fontSize: 28, height: 1.5, color: Color(0xFFFFFDF8))),
                    Text('الصفحة ${ar(last)} · الجزء ${ar(data.juzOfPage(last))}',
                        style: const TextStyle(fontSize: 13, color: Color(0xFFCFE1D8))),
                  ]),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFF3E3BE),
                    foregroundColor: const Color(0xFF123B30),
                    minimumSize: const Size(0, 46),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: () => openReader(context, last),
                  child: const Text('متابعة', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ]),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: LinearProgressIndicator(
                  value: last / QuranData.pageCount,
                  minHeight: 6,
                  backgroundColor: const Color(0xFF2A6E5B),
                  color: const Color(0xFFE2C27D),
                ),
              ),
            ]),
          ),
          if (s.bookmarks.isNotEmpty) ...[
            const SectionTitle('العلامات'),
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  for (final b in s.bookmarks)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: ActionChip(
                        avatar: const Icon(Icons.bookmark, size: 18),
                        label: Text('${data.suraOfPage(b).name} · ${ar(b)}'),
                        onPressed: () => openReader(context, b),
                      ),
                    ),
                ],
              ),
            ),
          ],
          const SectionTitle('القارئ والرواية'),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.55,
            children: [for (final q in _qurra) _QariCard(name: q.$1, rawis: q.$2)],
          ),
        ],
      ),
    );
  }
}

class _QariCard extends StatelessWidget {
  const _QariCard({required this.name, required this.rawis});
  final String name;
  final List<String> rawis;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final primary = Theme.of(context).colorScheme.primary;
    final active = rawis.contains('قنبل');
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: active ? primary : p.line, width: active ? 2 : 1),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(name, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: active ? primary : p.ink)),
        Row(children: [
          for (final r in rawis)
            Expanded(
              child: Padding(
                padding: const EdgeInsetsDirectional.only(end: 6),
                child: _RawiButton(label: r, selected: r == 'قنبل'),
              ),
            ),
        ]),
      ]),
    );
  }
}

class _RawiButton extends StatelessWidget {
  const _RawiButton({required this.label, required this.selected});
  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final primary = Theme.of(context).colorScheme.primary;
    return Material(
      color: selected ? primary : p.paper,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () {
          if (selected) {
            openReader(context, AppScope.of(context).settings.lastPage);
          } else {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text('رواية $label قريبًا إن شاء الله')));
          }
        },
        child: Container(
          height: 36,
          alignment: Alignment.center,
          child: Text(label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                color: selected ? Theme.of(context).colorScheme.onPrimary : p.muted,
              )),
        ),
      ),
    );
  }
}
