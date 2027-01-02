# Resume las fichas del Medidor: python resumir.py respuesta.json [otra.json]   (ver LEEME.md)
import json, sys
grupos, fichas = {}, 0
for ruta in sys.argv[1:]:
    for x in json.load(open(ruta, encoding='utf8'))['items']:
        f = x['value']
        fichas += 1
        for momento, m in f['m'].items():
            g = grupos.setdefault((f['eq'], f.get('mapa', '?'), momento), dict(n=0, s=0, fps=0, peor=999, bajo=0, tirones=0, mb=0))
            g['n'] += 1
            g['s'] += m['s']
            g['fps'] += m['f'] * m['s']
            g['peor'] = min(g['peor'], m['p'])
            g['bajo'] += sum(m['h'][:3])
            g['tirones'] += m['t']
            g['mb'] = max(g['mb'], f['mb'])
print(fichas, 'fichas')
print(f"{'equipo':9}{'mapa':10}{'momento':9}{'fichas':>7}{'seg':>7}{'FPS':>6}{'peor':>6}{'% <30':>7}{'tirones/min':>13}{'MB':>7}")
for (eq, mapa, momento), g in sorted(grupos.items()):
    print(f"{eq:9}{mapa:10}{momento:9}{g['n']:7}{g['s']:7}{g['fps'] / g['s']:6.0f}{g['peor']:6}{100 * g['bajo'] / g['s']:7.0f}{60 * g['tirones'] / g['s']:13.1f}{g['mb']:7}")
