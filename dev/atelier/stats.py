#!/usr/bin/env python3
"""Luminance d'images (captures du jeu) : médiane, % de pixels très noirs (< 4/255), 99e centile,
% de pixels écrêtés (>= 250/255), moyenne.

  python3 -I stats.py <image|dossier> [<image|dossier> …] [--zone=x,y,w,h] [--csv]

  --zone : rectangle mesuré, en pixels (« 100,50,400,300 ») ou en fractions de l'image
           (« 0.25,0.25,0.5,0.5 » = le quart central) ; sans --zone : toute l'image.
  --csv  : sortie CSV (point-virgule) au lieu du tableau.
Luminance Rec. 709 sur les valeurs 8 bits telles qu'enregistrées (sRGB), 0 à 255. Les dossiers sont lus à plat
(*.png, *.jpg, *.jpeg, *.webp), triés par nom.
"""
import os
import sys

import numpy as np
from PIL import Image

EXTS = ('.png', '.jpg', '.jpeg', '.webp')


def images(args):
    out = []
    for a in args:
        if os.path.isdir(a):
            out += [os.path.join(a, f) for f in sorted(os.listdir(a)) if f.lower().endswith(EXTS)]
        elif os.path.isfile(a):
            out.append(a)
        else:
            print(f"introuvable : {a}", file=sys.stderr)
    return out


def zone_box(spec, w, h):
    v = [float(x) for x in spec.split(',')]
    if len(v) != 4:
        raise SystemExit('--zone=x,y,w,h')
    if all(0.0 <= x <= 1.0 for x in v):
        v = [v[0] * w, v[1] * h, v[2] * w, v[3] * h]
    x, y, zw, zh = (int(round(x)) for x in v)
    x, y = max(0, min(x, w - 1)), max(0, min(y, h - 1))
    return x, y, max(1, min(zw, w - x)), max(1, min(zh, h - y))


def stats(path, zone):
    im = Image.open(path).convert('RGB')
    a = np.asarray(im, dtype=np.float32)
    h, w = a.shape[:2]
    if zone:
        x, y, zw, zh = zone_box(zone, w, h)
        a = a[y:y + zh, x:x + zw]
    lum = 0.2126 * a[..., 0] + 0.7152 * a[..., 1] + 0.0722 * a[..., 2]
    n = lum.size
    return {
        'image': path, 'taille': f"{w}x{h}",
        'mediane': float(np.median(lum)), 'moyenne': float(lum.mean()),
        'noirs': 100.0 * float((lum < 4.0).sum()) / n,
        'c99': float(np.percentile(lum, 99)),
        'ecretes': 100.0 * float((lum >= 250.0).sum()) / n,
    }


def main():
    zone = None
    csv = False
    rest = []
    for a in sys.argv[1:]:
        if a.startswith('--zone='):
            zone = a[7:]
        elif a == '--csv':
            csv = True
        elif a in ('-h', '--help'):
            print(__doc__)
            return 0
        else:
            rest.append(a)
    if not rest:
        print(__doc__)
        return 2
    files = images(rest)
    rows = [stats(f, zone) for f in files]
    if not rows:
        print('aucune image')
        return 1
    common = os.path.commonpath([os.path.abspath(r['image']) for r in rows]) if len(rows) > 1 else os.path.dirname(os.path.abspath(rows[0]['image']))
    for r in rows:
        r['nom'] = os.path.relpath(os.path.abspath(r['image']), common)
    if csv:
        print('image;taille;mediane;moyenne;pct_noirs_lt4;c99;pct_ecretes_ge250')
        for r in rows:
            print(f"{r['nom']};{r['taille']};{r['mediane']:.1f};{r['moyenne']:.1f};{r['noirs']:.2f};{r['c99']:.1f};{r['ecretes']:.2f}")
        return 0
    wn = max(5, max(len(r['nom']) for r in rows))
    print(f"dossier : {common}" + (f" · zone {zone}" if zone else ""))
    print(f"{'image':<{wn}}  {'taille':>9}  {'médiane':>7}  {'moyenne':>7}  {'% < 4':>6}  {'c99':>5}  {'% ≥ 250':>7}")
    for r in rows:
        print(f"{r['nom']:<{wn}}  {r['taille']:>9}  {r['mediane']:7.1f}  {r['moyenne']:7.1f}  {r['noirs']:6.2f}  {r['c99']:5.1f}  {r['ecretes']:7.2f}")
    if len(rows) > 1:
        med = np.median([r['mediane'] for r in rows])
        print(f"{'(médiane des médianes)':<{wn}}  {'':>9}  {med:7.1f}")
    return 0


if __name__ == '__main__':
    sys.exit(main())
