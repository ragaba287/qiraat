import 'package:flutter/material.dart';

import '../data.dart';
import '../settings.dart';
import '../theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context).settings;
    final p = Palette.of(context);

    Widget card(List<Widget> children) => Container(
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 14),
          decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(16), border: Border.all(color: p.line)),
          child: Column(children: children),
        );

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
            child: Text('الإعدادات',
                style: TextStyle(fontSize: 30, fontWeight: FontWeight.w700, color: Theme.of(context).colorScheme.primary)),
          ),
          card([
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
              child: Row(children: [
                const Expanded(child: Text('حجم خط المصحف', style: TextStyle(fontWeight: FontWeight.w600))),
                Text(ar(s.fontSize.round()), style: TextStyle(color: p.muted)),
              ]),
            ),
            Slider(value: s.fontSize, min: 18, max: 40, divisions: 11, onChanged: (v) => s.fontSize = v),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Text('ٱهۡدِنَا ٱلصِّۜرَٰطَ ٱلۡمُسۡتَقِيمَ ٦',
                  textAlign: TextAlign.center, style: quranStyle(context, s.fontSize)),
            ),
          ]),
          card([
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                const Text('المظهر', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 10),
                SegmentedButton<ThemeMode>(
                  segments: const [
                    ButtonSegment(value: ThemeMode.system, label: Text('تلقائي')),
                    ButtonSegment(value: ThemeMode.light, label: Text('فاتح')),
                    ButtonSegment(value: ThemeMode.dark, label: Text('ليلي')),
                  ],
                  selected: {s.themeMode},
                  onSelectionChanged: (v) => s.themeMode = v.first,
                ),
              ]),
            ),
          ]),
          card([
            SwitchListTile(
              title: const Text('تلوين مواضع الخلاف', style: TextStyle(fontWeight: FontWeight.w600)),
              subtitle: const Text('نفس ألوان المصحف الورقي'),
              value: s.showDiffs,
              onChanged: (v) => s.showDiffs = v,
            ),
            for (final t in [DiffType.letter, DiffType.haKinaya, DiffType.mimSila])
              CheckboxListTile(
                enabled: s.showDiffs,
                value: s.showType(t),
                onChanged: (v) => s.setShowType(t, v ?? true),
                secondary: CircleAvatar(radius: 7, backgroundColor: p.diff(t)),
                title: Text(t.label),
                subtitle: Text(t.explanation, style: TextStyle(fontSize: 12, color: p.muted)),
              ),
          ]),
          card([
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('عن التطبيق'),
              subtitle: Text(
                'نص المصحف برواية قنبل عن ابن كثير وخطه من إصدار مجمع الملك فهد لطباعة المصحف الشريف. '
                'مواضع الخلاف مستخرجة بمقارنة النص كلمة بكلمة مع رواية حفص من نفس المصدر.',
                style: TextStyle(fontSize: 12, height: 1.7, color: p.muted),
              ),
            ),
          ]),
        ],
      ),
    );
  }
}
