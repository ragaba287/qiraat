import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data.dart';

class AppSettings extends ChangeNotifier {
  AppSettings._(this._p);
  final SharedPreferences _p;

  static Future<AppSettings> load() async =>
      AppSettings._(await SharedPreferences.getInstance());

  double get fontSize => _p.getDouble('fontSize') ?? 25;
  set fontSize(double v) => _set(() => _p.setDouble('fontSize', v));

  ThemeMode get themeMode => ThemeMode.values[_p.getInt('themeMode') ?? 0];
  set themeMode(ThemeMode v) => _set(() => _p.setInt('themeMode', v.index));

  bool get showDiffs => _p.getBool('showDiffs') ?? true;
  set showDiffs(bool v) => _set(() => _p.setBool('showDiffs', v));

  bool showType(DiffType t) => _p.getBool('type_${t.name}') ?? true;
  void setShowType(DiffType t, bool v) => _set(() => _p.setBool('type_${t.name}', v));

  /// هل الكلمة دي تتلوّن دلوقتي؟
  bool colors(DiffType t) => t != DiffType.none && showDiffs && showType(t);

  int get lastPage => _p.getInt('lastPage') ?? 1;
  set lastPage(int v) {
    if (v == lastPage) return;
    _set(() => _p.setInt('lastPage', v));
  }

  List<int> get bookmarks =>
      (_p.getStringList('bookmarks') ?? const []).map(int.parse).toList()..sort();
  bool isBookmarked(int page) => bookmarks.contains(page);
  void toggleBookmark(int page) {
    final b = bookmarks;
    b.contains(page) ? b.remove(page) : b.add(page);
    _set(() => _p.setStringList('bookmarks', b.map((e) => '$e').toList()));
  }

  void _set(Future<bool> Function() write) {
    write();
    notifyListeners();
  }
}

/// بيوصّل البيانات والإعدادات لكل الشاشات من غير أي package.
class AppScope extends InheritedNotifier<AppSettings> {
  const AppScope({super.key, required this.data, required AppSettings settings, required super.child})
      : super(notifier: settings);

  final QuranData data;

  static AppScope of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!;

  AppSettings get settings => notifier!;
}
