#!/usr/bin/env python3
"""Planche avant / après pour l'auteur : grandes images côte à côte, étiquettes lisibles en français, JPEG.

  python3 -I planche.py <sortie.jpg> --avant=<dossier> --maintenant=<dossier> [noms…] [options]
  python3 -I planche.py <sortie.jpg> --paire="Étiquette|avant.png|maintenant.png" [--paire=…] [options]

  noms               : images à mettre (nom de fichier, avec ou sans .png) ; sans noms : toutes celles du
                       dossier « maintenant », dans l'ordre des noms (celles qui manquent d'un côté sont
                       marquées « absente »).
  --titre="…"        : titre en haut de la planche.
  --etiquettes=F     : fichier « nom<tab>Étiquette » (une ligne par image) ; sinon l'étiquette vient du nom
                       du fichier (« 06_couloir_nuit » → « 06 · couloir nuit »).
  --col-avant="…"    : en-tête de la colonne de gauche (défaut « Avant (0.3.3) ») ;
  --col-maintenant="…" : en-tête de la colonne de droite (défaut « Maintenant »).
  --largeur=N        : largeur de la planche en pixels (défaut 2400 : deux images de 1170 px).
  --par-planche=N    : lignes par fichier (défaut 6) ; au-delà : sortie_2.jpg, sortie_3.jpg…
  --stats            : sous chaque image, médiane de luminance et % de pixels très noirs / écrêtés.
  --qualite=N        : qualité JPEG (défaut 90).
"""
import os
import sys

from PIL import Image, ImageDraw, ImageFont

FONT_DIRS = ['/usr/share/fonts/truetype/dejavu', '/usr/share/fonts/dejavu', '/usr/share/fonts/TTF']
BG = (24, 24, 26)
FG = (236, 236, 236)
DIM = (160, 160, 165)
EXTS = ('.png', '.jpg', '.jpeg', '.webp')


def font(size, bold=False):
    name = 'DejaVuSans-Bold.ttf' if bold else 'DejaVuSans.ttf'
    for d in FONT_DIRS:
        p = os.path.join(d, name)
        if os.path.exists(p):
            return ImageFont.truetype(p, size)
    try:
        return ImageFont.load_default(size=size)
    except TypeError:
        return ImageFont.load_default()


def label_of(name):
    base = os.path.splitext(os.path.basename(name))[0]
    parts = base.split('_')
    if parts and parts[0][:2].isdigit():
        return parts[0] + ' · ' + ' '.join(parts[1:])
    return ' '.join(parts)


def find(d, name):
    if not d:
        return None
    for cand in [name] + [name + e for e in EXTS]:
        p = os.path.join(d, cand)
        if os.path.isfile(p):
            return p
    return None


def lum_stats(im):
    h = im.convert('RGB').convert('L', (0.2126, 0.7152, 0.0722, 0)).histogram()
    n = sum(h)
    acc, med = 0, 0
    for v, c in enumerate(h):
        acc += c
        if acc * 2 >= n:
            med = v
            break
    noirs = 100.0 * sum(h[:4]) / n
    ecr = 100.0 * sum(h[250:]) / n
    return f"médiane {med}/255 · noirs {noirs:.1f} % · écrêtés {ecr:.1f} %"


def fit(path, w, h):
    """L'image à la largeur w (proportions gardées), ou une case grise « absente »."""
    if path is None:
        im = Image.new('RGB', (w, h), (60, 60, 64))
        dr = ImageDraw.Draw(im)
        f = font(max(18, h // 14), True)
        t = 'absente'
        tw = dr.textlength(t, font=f)
        dr.text(((w - tw) / 2, h / 2 - f.size / 2), t, font=f, fill=DIM)
        return im, None
    src = Image.open(path).convert('RGB')
    r = w / src.width
    return src.resize((w, max(1, int(round(src.height * r)))), Image.LANCZOS), src


def board(rows, out, title, col_a, col_b, width, with_stats, quality):
    m = 24
    cw = (width - 3 * m) // 2
    ch = int(cw * 9 / 16)
    f_title, f_col, f_lab, f_st = font(44, True), font(34, True), font(32, True), font(22)
    tiles = []
    for lab, pa, pb in rows:
        ia, sa = fit(pa, cw, ch)
        ib, sb = fit(pb, cw, ch)
        tiles.append((lab, ia, ib, sa, sb))
    lab_h = 52
    st_h = 34 if with_stats else 0
    head_h = (70 if title else 0) + 56
    total_h = head_h + sum(lab_h + max(a.height, b.height) + st_h + m for _, a, b, _, _ in tiles) + m
    im = Image.new('RGB', (width, total_h), BG)
    dr = ImageDraw.Draw(im)
    y = m
    if title:
        dr.text((m, y), title, font=f_title, fill=FG)
        y += 70
    for i, t in enumerate((col_a, col_b)):
        x = m + i * (cw + m)
        dr.text((x + (cw - dr.textlength(t, font=f_col)) / 2, y), t, font=f_col, fill=(255, 214, 120) if i else (170, 200, 255))
    y += 56
    for lab, ia, ib, sa, sb in tiles:
        dr.text((m, y + 8), lab, font=f_lab, fill=FG)
        y += lab_h
        im.paste(ia, (m, y))
        im.paste(ib, (2 * m + cw, y))
        hh = max(ia.height, ib.height)
        if with_stats:
            for k, s in enumerate((sa, sb)):
                if s is not None:
                    dr.text((m + k * (cw + m), y + hh + 6), lum_stats(s), font=f_st, fill=DIM)
        y += hh + st_h + m
    im.save(out, 'JPEG', quality=quality, optimize=True)
    print(f"{out} : {width}x{total_h}, {len(rows)} ligne(s)")


def main():
    pos, opt, pairs = [], {}, []
    for a in sys.argv[1:]:
        if a.startswith('--paire='):
            pairs.append(a[len('--paire='):])
        elif a.startswith('--') and '=' in a:
            k, v = a[2:].split('=', 1)
            opt[k] = v
        elif a.startswith('--'):
            opt[a[2:]] = True
        else:
            pos.append(a)
    if not pos or 'help' in opt:
        print(__doc__)
        return 2
    out, names = pos[0], pos[1:]
    labels = {}
    if opt.get('etiquettes'):
        for line in open(opt['etiquettes'], encoding='utf-8'):
            if '\t' in line:
                k, v = line.rstrip('\n').split('\t', 1)
                labels[os.path.splitext(k)[0]] = v
    rows = []
    for p in pairs:
        lab, a, b = (p.split('|') + ['', ''])[:3]
        rows.append((lab, a if os.path.isfile(a) else None, b if os.path.isfile(b) else None))
    da, db = opt.get('avant'), opt.get('maintenant')
    if da or db:
        if not names:
            names = sorted(f for f in os.listdir(db or da) if f.lower().endswith(EXTS))
        for n in names:
            key = os.path.splitext(n)[0]
            rows.append((labels.get(key, label_of(n)), find(da, n), find(db, n)))
    if not rows:
        print('rien à mettre sur la planche')
        return 1
    per = int(opt.get('par-planche', 6))
    width = int(opt.get('largeur', 2400))
    base, ext = os.path.splitext(out)
    ext = ext if ext.lower() in ('.jpg', '.jpeg') else '.jpg'
    chunks = [rows[i:i + per] for i in range(0, len(rows), per)]
    for i, ch in enumerate(chunks):
        name = base + ext if i == 0 else f"{base}_{i + 1}{ext}"
        title = opt.get('titre') if isinstance(opt.get('titre'), str) else ''
        if title and len(chunks) > 1:
            title += f"  ({i + 1}/{len(chunks)})"
        board(ch, name, title, opt.get('col-avant', 'Avant (0.3.3)'), opt.get('col-maintenant', 'Maintenant'),
              width, bool(opt.get('stats')), int(opt.get('qualite', 90)))
    return 0


if __name__ == '__main__':
    sys.exit(main())
