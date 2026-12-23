import 'package:flutter/material.dart';

import '../data.dart';
import '../settings.dart';
import '../theme.dart';
import '../widgets/common.dart';

class IndexScreen extends StatelessWidget {
  const IndexScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final data = scope.data;
    final s = scope.settings;
    final p = Palette.of(context);

    return DefaultTabController(
      length: 3,
      child: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
            child: Row(children: [
              Expanded(
                child: Text('الفهرس',
                    style: TextStyle(fontSize: 30, fontWeight: FontWeight.w700, color: Theme.of(context).colorScheme.primary)),
              ),
              Text('العدّ المكي', style: TextStyle(fontSize: 12, color: p.muted)),
            ]),
          ),
          const TabBar(tabs: [Tab(text: 'السور'), Tab(text: 'الأجزاء'), Tab(text: 'العلامات')]),
          Expanded(
            child: TabBarView(children: [
              ListView.separated(
                itemCount: data.suras.length,
                separatorBuilder: (_, __) => Divider(height: 1, indent: 20, endIndent: 20, color: p.line),
                itemBuilder: (_, i) {
                  final su = data.suras[i];
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                    leading: NumberDiamond(su.number),
                    title: Text(su.name, style: const TextStyle(fontFamily: 'Qumbul', fontSize: 22, height: 1.5)),
                    subtitle: Text('${su.type} · ${ar(su.ayat)} آية · الجزء ${ar(su.juz)}',
                        style: TextStyle(fontSize: 12, color: p.muted)),
                    trailing: Text(ar(su.page), style: TextStyle(color: p.goldInk, fontWeight: FontWeight.w600)),
                    onTap: () => openReader(context, su.page),
                  );
                },
              ),
              ListView.separated(
                itemCount: data.juzPages.length,
                separatorBuilder: (_, __) => Divider(height: 1, indent: 20, endIndent: 20, color: p.line),
                itemBuilder: (_, i) {
                  final pg = data.juzPages[i];
                  return ListTile(
                    leading: NumberDiamond(i + 1),
                    title: Text('الجزء ${ar(i + 1)}', style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text('يبدأ في سورة ${data.suraOfPage(pg).name}', style: TextStyle(fontSize: 12, color: p.muted)),
                    trailing: Text(ar(pg), style: TextStyle(color: p.goldInk, fontWeight: FontWeight.w600)),
                    onTap: () => openReader(context, pg),
                  );
                },
              ),
              s.bookmarks.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Text('مفيش علامات لسه.\nاضغط على أيقونة العلامة جوه المصحف عشان تحفظ صفحة.',
                            textAlign: TextAlign.center, style: TextStyle(color: p.muted, height: 1.8)),
                      ),
                    )
                  : ListView(children: [
                      for (final b in s.bookmarks)
                        ListTile(
                          leading: Icon(Icons.bookmark, color: Theme.of(context).colorScheme.primary),
                          title: Text('سورة ${data.suraOfPage(b).name}', style: const TextStyle(fontFamily: 'Qumbul', fontSize: 20, height: 1.5)),
                          subtitle: Text('صفحة ${ar(b)} · الجزء ${ar(data.juzOfPage(b))}'),
                          trailing: IconButton(
                            tooltip: 'حذف العلامة',
                            icon: const Icon(Icons.close),
                            onPressed: () => s.toggleBookmark(b),
                          ),
                          onTap: () => openReader(context, b),
                        ),
                    ]),
            ]),
          ),
        ]),
      ),
    );
  }
}
