import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'data.dart';
import 'screens/diffs_screen.dart';
import 'screens/home_screen.dart';
import 'screens/index_screen.dart';
import 'screens/search_screen.dart';
import 'screens/settings_screen.dart';
import 'settings.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const QiraatApp());
}

class QiraatApp extends StatefulWidget {
  const QiraatApp({super.key});
  @override
  State<QiraatApp> createState() => _QiraatAppState();
}

class _QiraatAppState extends State<QiraatApp> {
  late final Future<(QuranData, AppSettings)> _boot =
      Future.wait([QuranData.load(), AppSettings.load()])
          .then((r) => (r[0] as QuranData, r[1] as AppSettings));

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<(QuranData, AppSettings)>(
      future: _boot,
      builder: (context, snap) {
        if (!snap.hasData) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: buildTheme(Brightness.light),
            home: const _Splash(),
          );
        }
        final (data, settings) = snap.data!;
        return AppScope(
          data: data,
          settings: settings,
          child: ListenableBuilder(
            listenable: settings,
            builder: (context, _) => MaterialApp(
              title: 'القراءات',
              debugShowCheckedModeBanner: false,
              locale: const Locale('ar'),
              supportedLocales: const [Locale('ar')],
              localizationsDelegates: const [
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              theme: buildTheme(Brightness.light),
              darkTheme: buildTheme(Brightness.dark),
              themeMode: settings.themeMode,
              home: const RootShell(),
            ),
          ),
        );
      },
    );
  }
}

class _Splash extends StatelessWidget {
  const _Splash();
  @override
  Widget build(BuildContext context) => const Scaffold(
        backgroundColor: brandGreen,
        body: Center(
          child: Text('القراءات',
              textDirection: TextDirection.rtl,
              style: TextStyle(fontFamily: 'Plex', fontSize: 34, fontWeight: FontWeight.w700, color: Color(0xFFF3E3BE))),
        ),
      );
}

class RootShell extends StatefulWidget {
  const RootShell({super.key});
  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    const pages = [HomeScreen(), IndexScreen(), SearchScreen(), DiffsScreen(), SettingsScreen()];
    return Scaffold(
      body: IndexedStack(index: _tab, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'الرئيسية'),
          NavigationDestination(icon: Icon(Icons.format_list_bulleted), label: 'الفهرس'),
          NavigationDestination(icon: Icon(Icons.search), label: 'البحث'),
          NavigationDestination(icon: Icon(Icons.compare_arrows), label: 'الفروق'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings), label: 'الإعدادات'),
        ],
      ),
    );
  }
}
