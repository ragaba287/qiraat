import 'package:flutter/material.dart';

import '../data.dart';
import '../settings.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// كل مواضع الخلاف عن حفص في سورة، مع فلتر بالنوع.
class DiffsScreen extends StatefulWidget {
  const DiffsScreen({super.key});
  @override
  State<DiffsScreen> createState() => _DiffsScreenState();
}

class _DiffsScreenState extends State<DiffsScreen> {
  int? _sura;
  final Set<DiffType> _types = {DiffType.letter, DiffType.haKinaya, DiffType.mimSila};

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final data = scope.data;
    final p = Palette.of(context);
    final suraNo = _sura ?? data.suraOfPage(scope.settings.lastPage).number;
    final all = data.diffsOfSura(suraNo);
    final list = all.where((o) => _types.contains(o.word.diff)).toList();
    int count(DiffType t) => all.where((o) => o.word.diff == t).length;

    return SafeArea(
      child: CustomScrollView(slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text('الفروق مع حفص',
                  style: TextStyle(fontSize: 30, fontWeight: FontWeight.w700, color: Theme.of(context).colorScheme.primary)),
              const SizedBox(height: 12),
              DropdownMenu<int>(
                key: ValueKey(suraNo),
                initialSelection: suraNo,
                expandedInsets: EdgeInsets.zero,
                menuHeight: 380,
                label: const Text('السورة'),
                onSelected: (v) => setState(() => _sura = v),
                dropdownMenuEntries: [
                  for (final su in data.suras) DropdownMenuEntry(value: su.number, label: '${ar(su.number)}. ${su.name}'),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final t in [DiffType.letter, DiffType.haKinaya, DiffType.mimSila])
                  FilterChip(
                    selected: _types.contains(t),
                    showCheckmark: false,
                    avatar: CircleAvatar(backgroundColor: p.diff(t), radius: 5),
                    label: Text('${t.label} (${ar(count(t))})'),
                    onSelected: (v) => setState(() => v ? _types.add(t) : _types.remove(t)),
                  ),
              ]),
            ]),
          ),
        ),
        if (list.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(child: Text('مفيش فروق من النوع ده في السورة', style: TextStyle(color: p.muted))),
          )
        else
          SliverList.separated(
            itemCount: list.length,
            separatorBuilder: (_, __) => Divider(height: 1, indent: 20, endIndent: 20, color: p.line),
            itemBuilder: (_, i) {
              final o = list[i];
              final c = p.diff(o.word.diff);
              return ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                title: Row(children: [
                  Text(stripPauseMarks(o.word.text), style: TextStyle(fontFamily: 'Qumbul', fontSize: 24, height: 1.7, color: c)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Icon(Icons.arrow_back, size: 16, color: p.muted),
                  ),
                  Flexible(
                    child: Text('حفص: ${stripPauseMarks(o.word.hafs ?? '')}',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontFamily: 'Hafs', fontSize: 18, height: 1.7, color: p.muted)),
                  ),
                ]),
                subtitle: Text('الآية ${ar(o.ayah.number)} · ${o.word.diff.label}', style: TextStyle(fontSize: 12, color: p.muted)),
                trailing: Text(ar(o.ayah.page), style: TextStyle(color: p.goldInk, fontWeight: FontWeight.w600)),
                onTap: () => openReader(context, o.ayah.page),
              );
            },
          ),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ]),
    );
  }
}
