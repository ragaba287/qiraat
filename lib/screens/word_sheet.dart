import 'package:flutter/material.dart';

import '../data.dart';
import '../settings.dart';
import '../theme.dart';

/// بتظهر لما تدوس على كلمة متلوّنة: الكلمة في قنبل وفي حفص ونوع الخلاف ومواضعها.
void showWordSheet(BuildContext context, Ayah ayah, Word word, {required ValueChanged<int> onJump}) {
  final data = AppScope.of(context).data;
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: .62,
      maxChildSize: .92,
      minChildSize: .4,
      builder: (ctx, scroll) => _WordSheet(
        data: data,
        ayah: ayah,
        word: word,
        scroll: scroll,
        onJump: (pg) {
          Navigator.pop(ctx);
          onJump(pg);
        },
      ),
    ),
  );
}

class _WordSheet extends StatelessWidget {
  const _WordSheet({required this.data, required this.ayah, required this.word, required this.scroll, required this.onJump});
  final QuranData data;
  final Ayah ayah;
  final Word word;
  final ScrollController scroll;
  final ValueChanged<int> onJump;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final color = p.diff(word.diff);
    final places = data.sameWordEverywhere(word);

    return ListView(
      controller: scroll,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
      children: [
        Text('سورة ${data.sura(ayah.sura).name} · الآية ${ar(ayah.number)}',
            style: TextStyle(fontSize: 13, color: p.muted)),
        Text(stripPauseMarks(word.text),
            style: TextStyle(fontFamily: 'Qumbul', fontSize: 42, height: 1.7, color: color)),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withValues(alpha: .08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withValues(alpha: .35)),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
              const SizedBox(width: 6),
              Text(word.diff.label, style: TextStyle(fontWeight: FontWeight.w700, color: color)),
            ]),
            const SizedBox(height: 6),
            Text(word.diff.explanation, style: TextStyle(fontSize: 13, height: 1.7, color: p.ink)),
          ]),
        ),
        const SizedBox(height: 16),
        const Text('الكلمة في الروايتين', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
        const SizedBox(height: 8),
        _RiwayaRow(name: 'قنبل عن ابن كثير', note: 'روايتك', word: stripPauseMarks(word.text), font: 'Qumbul', color: color, selected: true),
        const SizedBox(height: 8),
        _RiwayaRow(name: 'حفص عن عاصم', note: null, word: stripPauseMarks(word.hafs ?? '—'), font: 'Hafs', color: p.ink, selected: false),
        const SizedBox(height: 18),
        Text('مواضع هذه الكلمة في رواية قنبل (${ar(places.length)})',
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
        const SizedBox(height: 4),
        for (final o in places.take(60))
          ListTile(
            contentPadding: EdgeInsets.zero,
            dense: true,
            selected: identical(o.ayah, ayah),
            title: Text('سورة ${data.sura(o.ayah.sura).name} · الآية ${ar(o.ayah.number)}'),
            subtitle: Text('صفحة ${ar(o.ayah.page)}'),
            trailing: const Icon(Icons.chevron_left),
            onTap: () => onJump(o.ayah.page),
          ),
        if (places.length > 60)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text('و${ar(places.length - 60)} مواضع أخرى', style: TextStyle(color: p.muted, fontSize: 12)),
          ),
      ],
    );
  }
}

class _RiwayaRow extends StatelessWidget {
  const _RiwayaRow({required this.name, required this.note, required this.word, required this.font, required this.color, required this.selected});
  final String name;
  final String? note;
  final String word;
  final String font;
  final Color color;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final primary = Theme.of(context).colorScheme.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: selected ? primary.withValues(alpha: .07) : p.paper,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: selected ? primary : p.line, width: selected ? 2 : 1),
      ),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
            if (note != null) Text(note!, style: TextStyle(fontSize: 11, color: primary)),
          ]),
        ),
        Text(word, style: TextStyle(fontFamily: font, fontSize: 26, height: 1.8, color: color)),
      ]),
    );
  }
}
