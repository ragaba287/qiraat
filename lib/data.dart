import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// نوع الخلاف عن حفص — نفس ألوان المصحف الورقي.
enum DiffType { none, letter, haKinaya, mimSila }

DiffType diffFromInt(int v) => switch (v) {
      1 => DiffType.letter,
      2 => DiffType.haKinaya,
      3 => DiffType.mimSila,
      _ => DiffType.none,
    };

extension DiffTypeText on DiffType {
  String get label => switch (this) {
        DiffType.letter => 'حرف مخالف لحفص',
        DiffType.haKinaya => 'هاء الضمير المخالفة لحفص',
        DiffType.mimSila => 'صلة ميم الجمع',
        DiffType.none => '',
      };

  String get explanation => switch (this) {
        DiffType.letter =>
          'تُقرأ هذه الكلمة في رواية قنبل بصورة تختلف عن رواية حفص في حرف أو أكثر.',
        DiffType.haKinaya =>
          'يصل قنبل هاء الضمير (هاء الكناية) بواو أو ياء في الوصل في هذا الموضع، ولا يصلها حفص.',
        DiffType.mimSila =>
          'يصل قنبل ميم الجمع بواو مدّية في الوصل، وحفص يُسكّنها.',
        DiffType.none => '',
      };
}

class Word {
  final String text;
  final DiffType diff;
  final String? hafs;
  const Word(this.text, this.diff, this.hafs);
}

class Ayah {
  final int sura;
  final int number;
  final int juz;
  final int page;
  final List<Word> words;
  const Ayah(this.sura, this.number, this.juz, this.page, this.words);

  String get text => words.map((w) => w.text).join(' ');
}

class Sura {
  final int number;
  final String name;
  final int page;
  final int ayat;
  final int juz;
  const Sura(this.number, this.name, this.page, this.ayat, this.juz);

  bool get madani => _madani.contains(number);
  String get type => madani ? 'مدنية' : 'مكية';
}

// تصنيف مصحف المدينة.
const Set<int> _madani = {
  2, 3, 4, 5, 8, 9, 13, 22, 24, 33, 47, 48, 49, 55, 57, 58, 59, 60, 61, 62,
  63, 64, 65, 66, 76, 98, 99, 110,
};

class HafsAyah {
  final int sura;
  final int number;
  final String text;
  const HafsAyah(this.sura, this.number, this.text);
}

class DiffOccurrence {
  final Ayah ayah;
  final Word word;
  const DiffOccurrence(this.ayah, this.word);
}

class QuranData {
  static const int pageCount = 604;

  final List<List<Ayah>> pages;
  final List<Sura> suras;
  final List<int> juzPages;
  List<List<HafsAyah>>? hafsPages;

  QuranData(this.pages, this.suras, this.juzPages);

  late final List<Ayah> allAyat = [for (final p in pages) ...p];

  static Future<QuranData> load() async {
    final pagesJson = await rootBundle.loadString('assets/data/qumbul_pages.json');
    final indexJson = await rootBundle.loadString('assets/data/index.json');
    return compute(_parse, [pagesJson, indexJson]);
  }

  Future<void> loadHafs() async {
    if (hafsPages != null) return;
    final s = await rootBundle.loadString('assets/data/hafs_pages.json');
    hafsPages = await compute(_parseHafs, s);
  }

  Sura sura(int n) => suras[n - 1];

  /// السورة اللي بتبدأ بيها الصفحة.
  Sura suraOfPage(int page) {
    final p = pages[page - 1];
    return sura(p.isNotEmpty ? p.first.sura : 1);
  }

  int juzOfPage(int page) {
    final p = pages[page - 1];
    return p.isNotEmpty ? p.first.juz : 1;
  }

  List<DiffOccurrence> diffsOfSura(int s) {
    final out = <DiffOccurrence>[];
    final start = sura(s).page;
    final end = s < 114 ? sura(s + 1).page : pageCount;
    for (var pg = start; pg <= end; pg++) {
      for (final a in pages[pg - 1]) {
        if (a.sura != s) continue;
        for (final w in a.words) {
          if (w.diff != DiffType.none) out.add(DiffOccurrence(a, w));
        }
      }
    }
    return out;
  }

  /// كل مواضع نفس الكلمة المخالفة في المصحف.
  List<DiffOccurrence> sameWordEverywhere(Word word) {
    final k = stripPauseMarks(word.text);
    final out = <DiffOccurrence>[];
    for (final a in allAyat) {
      for (final w in a.words) {
        if (w.diff != DiffType.none && stripPauseMarks(w.text) == k) {
          out.add(DiffOccurrence(a, w));
        }
      }
    }
    return out;
  }

  // ---------- البحث ----------
  List<String>? _normalized;

  List<Ayah> search(String query, {int limit = 300}) {
    final q = normalizeForSearch(query);
    if (q.length < 2) return const [];
    _normalized ??= [for (final a in allAyat) normalizeForSearch(a.text)];
    final res = <Ayah>[];
    for (var i = 0; i < allAyat.length && res.length < limit; i++) {
      if (_normalized![i].contains(q)) res.add(allAyat[i]);
    }
    return res;
  }
}

final RegExp _pause = RegExp('[\u06D6-\u06DB]');
String stripPauseMarks(String s) => s.replaceAll(_pause, '');

final RegExp _harakat = RegExp('[\u0610-\u061A\u064B-\u065F\u0670\u06D6-\u06ED\u08F0-\u08F2\u0640]');
final RegExp _alef = RegExp('[اأإآٱ]');

/// بيشيل التشكيل والألفات عشان البحث يلاقي الكلمة مهما اختلف رسمها.
String normalizeForSearch(String s) => s
    .replaceAll(_harakat, '')
    .replaceAll(_alef, '')
    .replaceAll('ى', 'ي')
    .replaceAll('ؤ', 'و')
    .replaceAll('ئ', 'ي')
    .replaceAll('ة', 'ه')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

QuranData _parse(List<String> input) {
  final rawPages = jsonDecode(input[0]) as List;
  final pages = <List<Ayah>>[];
  for (var i = 0; i < rawPages.length; i++) {
    final list = <Ayah>[];
    for (final a in rawPages[i] as List) {
      final m = a as Map<String, dynamic>;
      final words = <Word>[
        for (final w in m['w'] as List)
          (w as List).length > 1
              ? Word(w[0] as String, diffFromInt(w[1] as int), w[2] as String?)
              : Word(w[0] as String, DiffType.none, null),
      ];
      list.add(Ayah(m['s'] as int, m['a'] as int, m['j'] as int, i + 1, words));
    }
    pages.add(list);
  }
  final idx = jsonDecode(input[1]) as Map<String, dynamic>;
  final suras = [
    for (final s in idx['suras'] as List)
      Sura(s['n'] as int, s['name'] as String, s['page'] as int, s['ayat'] as int, s['juz'] as int),
  ];
  final juz = [for (final j in idx['juz'] as List) j as int];
  return QuranData(pages, suras, juz);
}

List<List<HafsAyah>> _parseHafs(String s) {
  final raw = jsonDecode(s) as List;
  return [
    for (final p in raw)
      [
        for (final a in p as List)
          HafsAyah((a as Map)['s'] as int, a['a'] as int, a['t'] as String),
      ],
  ];
}

const _arDigits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
String ar(int n) => n.toString().split('').map((c) => _arDigits[int.parse(c)]).join();
