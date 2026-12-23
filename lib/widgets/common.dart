import 'package:flutter/material.dart';

import '../data.dart';
import '../screens/reader_screen.dart';
import '../theme.dart';

void openReader(BuildContext context, int page) {
  Navigator.of(context).push(MaterialPageRoute(builder: (_) => ReaderScreen(initialPage: page)));
}

/// شريط اسم السورة زي المصحف.
class SuraHeader extends StatelessWidget {
  const SuraHeader({super.key, required this.sura, this.showCount = true});
  final Sura sura;
  final bool showCount;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Container(
      margin: const EdgeInsets.only(top: 8, bottom: 4),
      height: 48,
      decoration: BoxDecoration(
        color: brandGreen,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: p.gold, width: 1.5),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        children: [
          Text(sura.type, style: const TextStyle(color: Color(0xFFCFE1D8), fontSize: 12)),
          Expanded(
            child: Text(
              'سُورَةُ ${sura.name}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontFamily: 'Qumbul', fontSize: 24, height: 1.3, color: Color(0xFFF3E3BE)),
            ),
          ),
          Text(showCount ? 'آياتها ${ar(sura.ayat)}' : '', style: const TextStyle(color: Color(0xFFCFE1D8), fontSize: 12)),
        ],
      ),
    );
  }
}

/// رقم السورة داخل معيّن ذهبي.
class NumberDiamond extends StatelessWidget {
  const NumberDiamond(this.n, {super.key});
  final int n;
  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return SizedBox(
      width: 44,
      height: 44,
      child: Center(
        child: Transform.rotate(
          angle: .785398,
          child: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              border: Border.all(color: p.gold, width: 1.5),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Transform.rotate(
                angle: -.785398,
                child: Text(ar(n), style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: p.goldInk)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class LegendDot extends StatelessWidget {
  const LegendDot(this.type, {super.key});
  final DiffType type;
  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Container(width: 10, height: 10, decoration: BoxDecoration(color: p.diff(type), shape: BoxShape.circle)),
      const SizedBox(width: 5),
      Text(type.label, style: TextStyle(fontSize: 12, color: p.muted)),
    ]);
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
        child: Row(children: [
          Expanded(child: Text(text, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700))),
          if (trailing != null) trailing!,
        ]),
      );
}
