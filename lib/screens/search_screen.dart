import 'dart:async';

import 'package:flutter/material.dart';

import '../data.dart';
import '../settings.dart';
import '../theme.dart';
import '../widgets/common.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _ctrl = TextEditingController();
  Timer? _debounce;
  List<Ayah> _results = const [];
  String _query = '';

  @override
  void dispose() {
    _ctrl.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onChanged(String q) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      final data = AppScope.of(context).data;
      setState(() {
        _query = q.trim();
        _results = data.search(_query);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final data = AppScope.of(context).data;
    final p = Palette.of(context);

    return SafeArea(
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
          child: TextField(
            controller: _ctrl,
            onChanged: _onChanged,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'ابحث بكلمة من غير تشكيل… مثلًا: الصراط',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _ctrl.text.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        _ctrl.clear();
                        _onChanged('');
                      }),
              filled: true,
              fillColor: p.card,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: p.line)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: p.line)),
            ),
          ),
        ),
        if (_query.length >= 2)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                _results.isEmpty ? 'مفيش نتائج' : 'النتائج: ${ar(_results.length)}${_results.length >= 300 ? '+' : ''}',
                style: TextStyle(color: p.muted, fontSize: 13),
              ),
            ),
          ),
        Expanded(
          child: _query.length < 2
              ? Center(
                  child: Text('اكتب حرفين أو أكتر للبحث في المصحف',
                      style: TextStyle(color: p.muted)),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  itemCount: _results.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, i) {
                    final a = _results[i];
                    return Material(
                      color: p.card,
                      borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () => openReader(context, a.page),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                            Row(children: [
                              Expanded(
                                child: Text('سورة ${data.sura(a.sura).name} · الآية ${ar(a.number)}',
                                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.primary)),
                              ),
                              Text('صفحة ${ar(a.page)}', style: TextStyle(fontSize: 12, color: p.muted)),
                            ]),
                            Text(a.text, style: quranStyle(context, 20).copyWith(height: 1.9)),
                          ]),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ]),
    );
  }
}
