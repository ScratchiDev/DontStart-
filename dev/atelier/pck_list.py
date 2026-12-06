#!/usr/bin/env python3
"""Liste le contenu d'un paquet Godot 4 (.pck, ou .exe / binaire Linux avec le paquet intégré ;
formats de paquet 2, 3 et 4 — Godot 4.7.2 écrit le format 4).

  python3 -I pck_list.py <fichier.pck> [--fichiers] [--profondeur=N] [--top=N]

  sans option  : en-tête, total par dossier (profondeur 2), les 25 plus gros fichiers, alertes ;
  --fichiers   : en plus, tous les fichiers (taille, chemin) ;
  --profondeur : niveau des dossiers du total (défaut 2 : « assets/textures ») ;
  --top=N      : nombre de plus gros fichiers listés (défaut 25).
Les données importées (.godot/imported/…) sont comptées dans le dossier de leur source, retrouvé par le
fichier .import exporté (sinon dans « .godot/imported »). ALERTE si le paquet contient tests/ ou tools/
(ces dossiers sont exclus de l'export : export_presets.cfg, exclude_filter).
Code de sortie : 0, ou 3 s'il y a une alerte.
"""
import os
import re
import struct
import sys

MAGIC = 0x43504447  # "GDPC"
PACK_DIR_ENCRYPTED = 1
PACK_REL_FILEBASE = 2


def human(n):
    for u in ('o', 'Ko', 'Mo', 'Go'):
        if n < 1024 or u == 'Go':
            return f"{n:.0f} {u}" if u == 'o' else f"{n:.1f} {u}"
        n /= 1024.0


def find_pack(f, size):
    f.seek(0)
    if struct.unpack('<I', f.read(4))[0] == MAGIC:
        return 0
    # paquet intégré à l'exécutable : … [paquet] [u64 taille du paquet] ["GDPC"]
    f.seek(size - 4)
    if struct.unpack('<I', f.read(4))[0] == MAGIC:
        f.seek(size - 12)
        psize = struct.unpack('<Q', f.read(8))[0]
        start = size - 12 - psize
        f.seek(start)
        if struct.unpack('<I', f.read(4))[0] == MAGIC:
            return start
    raise SystemExit("pas de paquet Godot (GDPC) dans ce fichier")


def read_pack(path):
    size = os.path.getsize(path)
    f = open(path, 'rb')
    start = find_pack(f, size)
    f.seek(start + 4)
    fmt, vmaj, vmin, vpat, flags, file_base = struct.unpack('<IIIIIQ', f.read(28))
    dir_offset = None
    if fmt >= 3:
        dir_offset = struct.unpack('<Q', f.read(8))[0]
    f.read(16 * 4)
    if flags & PACK_DIR_ENCRYPTED:
        raise SystemExit("répertoire du paquet chiffré : illisible sans la clé")
    if flags & PACK_REL_FILEBASE or fmt >= 3:
        file_base += start
    if dir_offset is not None:
        f.seek(start + dir_offset)
    count = struct.unpack('<I', f.read(4))[0]
    entries = []
    for _ in range(count):
        ln = struct.unpack('<I', f.read(4))[0]
        name = f.read(ln).rstrip(b'\0').decode('utf-8', 'replace')
        off, sz = struct.unpack('<QQ', f.read(16))
        f.read(16)  # md5
        fl = struct.unpack('<I', f.read(4))[0]
        if name.startswith('res://'):
            name = name[6:]
        entries.append({'path': name, 'offset': file_base + off, 'size': sz, 'flags': fl})
    head = {'format': fmt, 'godot': f"{vmaj}.{vmin}.{vpat}", 'flags': flags, 'start': start,
            'file_size': size}
    return f, head, entries


def import_owner(f, entries):
    """chemin importé (.godot/imported/…) -> fichier source, d'après les .import du paquet."""
    owner = {}
    pat = re.compile(r'^(?:path|path\.[a-z0-9_]+)="res://(\.godot/imported/[^"]+)"', re.M)
    for e in entries:
        if not e['path'].endswith('.import') or e['size'] > 65536 or e['flags'] & 1:
            continue
        f.seek(e['offset'])
        txt = f.read(e['size']).decode('utf-8', 'replace')
        src = e['path'][:-len('.import')]
        for m in pat.finditer(txt):
            owner[m.group(1)] = src
    return owner


def main():
    args = [a for a in sys.argv[1:] if not a.startswith('--')]
    opts = [a for a in sys.argv[1:] if a.startswith('--')]
    if not args or '--help' in opts or '-h' in args:
        print(__doc__)
        return 2
    depth, top, all_files = 2, 25, False
    for o in opts:
        if o.startswith('--profondeur='):
            depth = int(o.split('=', 1)[1])
        elif o.startswith('--top='):
            top = int(o.split('=', 1)[1])
        elif o == '--fichiers':
            all_files = True
    f, head, entries = read_pack(args[0])
    owner = import_owner(f, entries)
    total = sum(e['size'] for e in entries)
    print(f"{args[0]} : {human(head['file_size'])} sur le disque · paquet format {head['format']}, Godot {head['godot']}, "
          f"début à l'octet {head['start']} · {len(entries)} fichiers, {human(total)} ({total} octets) de données")
    by_dir = {}
    for e in entries:
        src = owner.get(e['path'], e['path'])
        parts = src.split('/')[:-1]
        key = '/'.join(parts[:depth]) if parts else '(racine)'
        if e['path'].startswith('.godot/imported/') and e['path'] not in owner:
            key = '.godot/imported (source inconnue)'
        d = by_dir.setdefault(key, [0, 0])
        d[0] += e['size']
        d[1] += 1
    print(f"\nTotal par dossier (profondeur {depth}, données importées rangées avec leur source) :")
    print(f"{'dossier':<48} {'taille':>10} {'%':>6} {'fichiers':>8}")
    for k, (sz, n) in sorted(by_dir.items(), key=lambda kv: -kv[1][0]):
        print(f"{k:<48} {human(sz):>10} {100.0 * sz / max(1, total):6.1f} {n:8d}")
    print(f"\nLes {top} plus gros fichiers :")
    for e in sorted(entries, key=lambda e: -e['size'])[:top]:
        src = owner.get(e['path'])
        print(f"{human(e['size']):>10}  {e['path']}" + (f"  ← {src}" if src else ""))
    if all_files:
        print("\nTous les fichiers :")
        for e in sorted(entries, key=lambda e: e['path']):
            print(f"{e['size']:>12}  {e['path']}" + ("  [chiffré]" if e['flags'] & 1 else ""))
    bad = [e['path'] for e in entries if re.match(r'^(tests|tools)/', owner.get(e['path'], e['path']))]
    print()
    if bad:
        print(f"ALERTE : {len(bad)} fichier(s) de tests/ ou tools/ dans le paquet, ex. : {', '.join(bad[:8])}")
        return 3
    print("tests/ et tools/ : absents du paquet (OK)")
    return 0


if __name__ == '__main__':
    sys.exit(main())
