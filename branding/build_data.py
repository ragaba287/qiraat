import json, re, sys, difflib, collections
src = sys.argv[1]; out = sys.argv[2]
q = json.load(open(f'{src}/qumbul/data/QumbulData_v07.json'))
h = json.load(open(f'{src}/hafs/data/hafsData_v18.json'))
WAQF = re.compile('[\u06D6-\u06DB\u06DD\u06DE\u06E9]')   # pause marks, ayah/hizb signs
DIGITS = re.compile('^[\u0660-\u0669]+$')
def toks(t): return t.replace('\u00a0', ' ').split()
def key(w): return WAQF.sub('', w)
COSMETIC = re.compile('[\u0653\u0651\u06E2\u06ED\u0640]')
TAN = str.maketrans({'\u06E7':'\u064A','\u08F0':'\u064B','\u08F1':'\u064C','\u08F2':'\u064D'})
def cosmetic_only(qw, hw):
    a = COSMETIC.sub('', key(qw)).translate(TAN); b = COSMETIC.sub('', key(hw or '')).translate(TAN)
    return a == b
def classify(qw, hw):
    k = key(qw); hk = key(hw or '')
    if re.search('مُ\u06e5$', k) and not re.search('مُ\u06e5$', hk): return 3   # صلة ميم الجمع
    if re.search('ه[\u064e-\u0650]?[\u06e5\u06e6]', k) and not re.search('ه[\u064e-\u0650]?[\u06e5\u06e6]', hk): return 2  # هاء الكناية
    return 1
# words per sura, with (aya index, word index)
def by_sura(data, skey):
    d = collections.defaultdict(list)
    for a in data:
        ws = [w for w in toks(a['aya_text']) if not DIGITS.match(w)]
        for i, w in enumerate(ws): d[a[skey]].append((a['aya_no'], i, w))
    return d
qs, hs = by_sura(q, 'sura_no'), by_sura(h, 'sora')
tags = {}   # (sura, aya, idx) -> (tag, hafs word)
for s in qs:
    A = [key(w) for _, _, w in qs[s]]; B = [key(w) for _, _, w in hs[s]]
    sm = difflib.SequenceMatcher(None, A, B, autojunk=False)
    for op, i1, i2, j1, j2 in sm.get_opcodes():
        if op == 'equal' or i1 == i2: continue
        hw = ' '.join(hs[s][j][2] for j in range(j1, j2))
        for i in range(i1, i2):
            aya, idx, w = qs[s][i]
            single = hs[s][j1 + (i - i1)][2] if (i2 - i1) == (j2 - j1) else hw
            if cosmetic_only(w, single): continue
            tags[(s, aya, idx)] = (classify(w, single), single)
pages = [[] for _ in range(604)]
suras = {}
for a in q:
    s, n = a['sura_no'], a['aya_no']
    p = int(str(a['page']).split('-')[0])
    words = [w for w in toks(a['aya_text']) if not DIGITS.match(w)]
    W = []
    for i, w in enumerate(words):
        t = tags.get((s, n, i))
        W.append([w, t[0], t[1]] if t else [w])
    pages[p - 1].append({'s': s, 'a': n, 'j': a['jozz'], 'w': W})
    if s not in suras: suras[s] = {'n': s, 'name': a['sura_name_ar'], 'page': p, 'ayat': 0, 'juz': a['jozz']}
    suras[s]['ayat'] = max(suras[s]['ayat'], n)
hafs_pages = [[] for _ in range(604)]
for a in h:
    p = int(str(a['page']).split('-')[0])
    hafs_pages[p - 1].append({'s': a['sora'], 'a': a['aya_no'], 't': ' '.join(w for w in toks(a['aya_text']) if not DIGITS.match(w))})
juz = {}
for a in q: juz.setdefault(a['jozz'], int(str(a['page']).split('-')[0]))
json.dump(pages, open(f'{out}/qumbul_pages.json', 'w'), ensure_ascii=False, separators=(',', ':'))
json.dump(hafs_pages, open(f'{out}/hafs_pages.json', 'w'), ensure_ascii=False, separators=(',', ':'))
json.dump({'suras': [suras[k] for k in sorted(suras)], 'juz': [juz[k] for k in sorted(juz)]}, open(f'{out}/index.json', 'w'), ensure_ascii=False, separators=(',', ':'))
c = collections.Counter(v[0] for v in tags.values()); print('diff words', len(tags), c)
