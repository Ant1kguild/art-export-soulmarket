#!/usr/bin/env python3
"""Пакет экспорта картинок и UI кита Soulmarked для перегенерации арта.

Запуск: python3 export_art_package.py <рабочая копия Soulmarked> <каталог пакета> [<каталог кадров Chrome>]
"""
import csv
import html
import json
import os
import re
import shutil
import subprocess
import sys
from collections import defaultdict
from pathlib import Path

from PIL import Image

IMAGE_EXT = {".png", ".webp", ".svg", ".jpg", ".jpeg"}
SCAN_EXT = {".gd", ".tscn", ".tres", ".json", ".gdshader", ".cfg"}

# Разделы каталога: (id, заголовок, правило по пути относительно game/assets).
SECTIONS = [
    ("kit-forms", "Кит · формы: рамки, карточка, полосы, материалы, печать навыков, плашки",
     lambda p: p.startswith(("ui/frames/", "ui/card/", "ui/bars/", "ui/materials/", "ui/badges/",
                             "ui/messages/", "ui/return/"))),
    ("skills", "Навыки, способности героев и босса",
     lambda p: p.startswith("ui/icons/") and re.match(r"(skill|ability|boss)_", Path(p).name)),
    ("currency", "Валюты и ценники",
     lambda p: p.startswith("ui/icons/") and re.match(r"(currency|price|soul)_", Path(p).name)),
    ("hud", "HUD, вкладки, режимы, сообщения, этап",
     lambda p: p.startswith("ui/icons/") and re.match(
         r"(hud|tab|mode|system|ui|message|number|stage|tutorial|source|map|great|combat|return|zone|quests)_",
         Path(p).name)),
    ("squad", "Отряд: стихии, ранги, снаряжение, отряд",
     lambda p: p.startswith("ui/icons/") and re.match(r"(squad|element|rank|equip)_", Path(p).name)),
    ("relics", "Реликвии", lambda p: p.startswith("ui/icons/") and Path(p).name.startswith("relic_")),
    ("shop", "Магазин: VIP, наборы", lambda p: p.startswith("ui/icons/") and re.match(r"(vip|pack)_", Path(p).name)),
    ("items", "Предметы: материалы, вещи, ключи, сундуки, задания",
     lambda p: p.startswith(("ui/icons/materials/", "ui/icons/items/", "ui/icons/keys/", "ui/icons/chests/",
                             "ui/icons/quests/"))),
    ("packs", "Наборы: обложки, жетон вскрытия, значки бейджей", lambda p: p.startswith("ui/packs/")),
    ("ui-other", "Прочие значки UI", lambda p: p.startswith("ui/") and not p.startswith("ui/portraits/")),
    ("map", "Карта", lambda p: p.startswith("map/")),
    ("backgrounds", "Фоны зон", lambda p: p.startswith(("backgrounds/", "fallback/"))),
    ("portraits-v3", "Портреты героев v3 — действующие (Св-112, 07.12, 480 героев)",
     lambda p: p.startswith("portraits/v3/")),
    ("portraits-fallback", "Запасные портреты рас", lambda p: p.startswith("portraits/fallback/")),
    ("portraits-old", "Портреты до v3 (S06, P1, отряд бейзлайна) — в игре заменены v3",
     lambda p: p.startswith(("portraits/", "ui/portraits/"))),
    ("sprites", "Спрайты врагов и героев", lambda p: p.startswith(("sprites/", "art/"))),
    ("fx", "Эффекты", lambda p: p.startswith("fx/")),
    ("other", "Прочее", lambda p: True),
]


def section_of(rel):
    for sid, _title, rule in SECTIONS:
        if rule(rel):
            return sid
    return "other"


def norm_key(key):
    key = key.replace("\\", "/")
    for prefix in ("res://assets/", "game/assets/", "assets/"):
        if key.startswith(prefix):
            return key[len(prefix):]
    return key


def provenance_index(root):
    index = {}
    for prov in sorted((root / "assets/images").glob("*/provenance.json")):
        try:
            data = json.loads(prov.read_text())
        except (OSError, ValueError):
            continue
        files = data.get("files") or {}
        keys = files.keys() if isinstance(files, dict) else [
            f if isinstance(f, str) else f.get("path", "") for f in files]
        for key in keys:
            index[norm_key(key)] = {
                "group": prov.parent.name,
                "model": data.get("model", ""),
                "date": data.get("date", ""),
            }
    return index


def art_status_final(root):
    """Файлы записей, которые выигрывают в игре: art_resolver.gd читает сборки по алфавиту, поздняя запись побеждает."""
    winners = {}
    for path in sorted((root / "shared/content/art_status").glob("*.json")):
        if path.name == "schema.json":
            continue
        try:
            assembly = json.loads(path.read_text())
        except (OSError, ValueError):
            continue
        for record in assembly.get("objects", []) if isinstance(assembly, dict) else []:
            if isinstance(record, dict) and record.get("type") and record.get("id"):
                winners[f'{record["type"]}:{record["id"]}'] = record
    active = set()
    for record in winners.values():
        if record.get("state") == "final" and isinstance(record.get("files"), dict):
            active.update(norm_key(k) for k in record["files"])
    return active


def license_index(root):
    index = {}
    for frag in sorted((root / "assets/licenses").glob("*.md")):
        text = frag.read_text(errors="ignore")
        for match in re.finditer(r"game/assets/([\w./@-]+\.(?:png|webp|svg|jpg))", text):
            index.setdefault(match.group(1), frag.name)
    return index


def usage_index(root, rels):
    """Один проход по исходникам: точные пути res://assets/… и индекс слов для поиска по id."""
    res_refs = defaultdict(set)
    word_refs = defaultdict(set)
    for base in ("game", "shared/content"):
        for path in (root / base).rglob("*"):
            if path.suffix not in SCAN_EXT or "/.godot/" in str(path) or "/tests/" in str(path):
                continue
            name = str(path.relative_to(root))
            if name.startswith("game/assets/"):
                continue
            try:
                text = path.read_text(errors="ignore")
            except OSError:
                continue
            for ref in re.findall(r"res://assets/[\w./@-]+", text):
                res_refs[ref].add(name)
            for word in set(re.findall(r"[a-z0-9_]+", text)):
                word_refs[word].add(name)
    usage = {}
    for rel in rels:
        exact = sorted(res_refs.get("res://assets/" + rel, ()))
        loose = []
        if not exact:
            stem = re.sub(r"_(1x|2x|3x)$", "", Path(rel).stem)
            keys = [stem]
            if "_" in stem and len(stem.split("_", 1)[1]) >= 5:
                keys.append(stem.split("_", 1)[1])
            for key in keys:
                loose = sorted(word_refs.get(key, ()))
                if loose:
                    break
        usage[rel] = (exact, loose)
    return usage


def image_info(path):
    if path.suffix == ".svg":
        return "", "", "svg"
    with Image.open(path) as im:
        alpha = "да" if im.mode in ("RGBA", "LA", "PA") or "transparency" in im.info else "нет"
        return im.width, im.height, alpha


def copytree(src, dst, ignore=None):
    if src.exists():
        shutil.copytree(src, dst, dirs_exist_ok=True, ignore=ignore)


def main():
    root = Path(sys.argv[1]).resolve()
    out = Path(sys.argv[2]).resolve()
    screens = Path(sys.argv[3]).resolve() if len(sys.argv) > 3 else None
    kit_sheets = Path(sys.argv[4]).resolve() if len(sys.argv) > 4 else None
    if out.exists():
        shutil.rmtree(out)
    out.mkdir(parents=True)
    commit = subprocess.run(["git", "-C", str(root), "log", "-1", "--format=%h %cd %s", "--date=short"],
                            capture_output=True, text=True).stdout.strip()

    assets = root / "game/assets"
    rels = sorted(str(p.relative_to(assets)) for p in assets.rglob("*")
                  if p.is_file() and p.suffix.lower() in IMAGE_EXT)
    prov = provenance_index(root)
    lic = license_index(root)
    usage = usage_index(root, rels)
    accepted = art_status_final(root)
    skipped = [rel for rel in rels if section_of(rel) == "portraits-old" and rel not in accepted]
    rels = [rel for rel in rels if rel not in set(skipped)]

    rows = []
    for rel in rels:
        src = assets / rel
        dst = out / "game-assets" / rel
        dst.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(src, dst)
        width, height, alpha = image_info(src)
        p = prov.get(rel, {})
        exact, loose = usage[rel]
        rows.append({
            "file": rel,
            "section": section_of(rel),
            "width": width,
            "height": height,
            "alpha": alpha,
            "bytes": src.stat().st_size,
            "group": p.get("group", ""),
            "prompt": f"generation/{p['group']}/prompt.md" if p and (root / "assets/images" / p["group"] / "prompt.md").exists() else "",
            "model": p.get("model", ""),
            "date": p.get("date", ""),
            "license_fragment": lic.get(rel, ""),
            "art_status_final": "да" if rel in accepted else "",
            "used_in": "; ".join(exact[:6]),
            "used_by_name": "" if exact else "; ".join(loose[:6]),
        })

    # Записи генерации: запросы, эталоны, мастера; скрипты нарезки.
    group_files = defaultdict(set)
    for rel, info in prov.items():
        group_files[info["group"]].add(rel)
    skipped_set = set(skipped)
    old_groups = {g for g, files in group_files.items() if files and files <= skipped_set}
    images_root = str(root / "assets/images")
    copytree(root / "assets/images", out / "generation",
             ignore=lambda d, names: [n for n in names if d == images_root and n in old_groups])
    copytree(root / "assets/src", out / "generators", ignore=shutil.ignore_patterns("audio", "__pycache__"))
    copytree(root / "assets/concepts", out / "style/concepts")
    copytree(root / "docs/ui/baseline", out / "baseline")
    copytree(root / "game/ui/theme/fonts", out / "style/fonts", ignore=shutil.ignore_patterns("*.import"))
    for rel in ("game/ui/theme/kit_data.json", "docs/ui/kit.md", "docs/gdd/13-art-audio.md",
                "docs/gdd/12-screens-service.md", "assets/src/README.md", "assets/LICENSES.md"):
        if (root / rel).exists():
            (out / "style").mkdir(exist_ok=True)
            shutil.copy2(root / rel, out / "style" / Path(rel).name)
    art_docs = root / "docs/art"
    if art_docs.exists():
        copytree(art_docs, out / "style/art", ignore=shutil.ignore_patterns("review", "tail-reference",
                                                                            "reference-v3", "silhouettes"))
    kit_dir = out / "kit-code"
    copytree(root / "game/ui/kit", kit_dir, ignore=shutil.ignore_patterns("*.uid", "*.import"))
    if screens and screens.exists():
        (out / "screens").mkdir()
        for png in sorted(screens.glob("stage-*/*/*.png")):
            shutil.copy2(png, out / "screens" / png.name)
    if kit_sheets and kit_sheets.exists():
        (out / "kit-sheets").mkdir()
        for png in sorted(kit_sheets.glob("*.png")):
            shutil.copy2(png, out / "kit-sheets" / png.name)

    fields = list(rows[0].keys())
    with open(out / "catalog.csv", "w", newline="") as fh:
        writer = csv.DictWriter(fh, fieldnames=fields)
        writer.writeheader()
        writer.writerows(rows)
    (out / "catalog.json").write_text(json.dumps({"commit": commit, "files": rows}, ensure_ascii=False, indent=1))
    write_html(out, rows, commit)
    shutil.copy2(__file__, out / "export_art_package.py")

    by_section = defaultdict(int)
    for row in rows:
        by_section[row["section"]] += 1
    (out / "skipped-superseded.txt").write_text(
        "Не вошли: портреты до v3, в игре их перекрывают записи art_status/V3-portraits.json\n"
        + "\n".join(skipped) + "\n\nГруппы генерации этих портретов:\n" + "\n".join(sorted(old_groups)) + "\n")
    print(json.dumps({"commit": commit, "files": len(rows), "skipped_superseded": len(skipped), "skipped_groups": sorted(old_groups), "sections": by_section,
                      "with_group": sum(1 for r in rows if r["group"]),
                      "with_license_only": sum(1 for r in rows if not r["group"] and r["license_fragment"]),
                      "no_record": sum(1 for r in rows if not r["group"] and not r["license_fragment"]),
                      "no_reference_found": sum(1 for r in rows if not r["used_in"] and not r["used_by_name"])},
                     ensure_ascii=False, indent=1))


def write_html(out, rows, commit):
    esc = html.escape
    parts = [f"""<!DOCTYPE html><html lang="ru"><meta charset="utf-8"><title>Soulmarked · экспорт арта</title>
<style>
body{{font:14px/1.4 -apple-system,system-ui,sans-serif;margin:24px;background:#1b1d21;color:#e8e4da}}
a{{color:#e5b93c}} h2{{margin-top:40px;border-bottom:1px solid #444;padding-bottom:6px}}
nav a{{margin-right:14px}} .grid{{display:flex;flex-wrap:wrap;gap:10px}}
.c{{width:150px;background:#26292e;border-radius:6px;padding:6px;font-size:11px;word-break:break-all}}
.t{{height:130px;display:flex;align-items:center;justify-content:center;border-radius:4px;
background:conic-gradient(#3a3d42 25%,#2d3035 0 50%,#3a3d42 0 75%,#2d3035 0) 0 0/16px 16px}}
.t img{{max-width:138px;max-height:126px;image-rendering:auto}}
.m{{color:#9a958a}} .w{{color:#d8354a}} input{{width:320px;padding:6px;background:#26292e;color:#eee;border:1px solid #555}}
</style>
<h1>Soulmarked · картинки и UI кит</h1>
<p>Коммит: {esc(commit)}. Файлов: {len(rows)}. Таблица: <a href="catalog.csv">catalog.csv</a>.
Порядок перегенерации — <a href="README.md">README.md</a>. Эталоны стиля — <a href="baseline/README.md">baseline/</a>.
Кадры экранов — <a href="screens/">screens/</a>, листы кита — <a href="kit-sheets/">kit-sheets/</a>.
<span class="w">Красным</span> — ссылка в коде не найдена: путь собирается из id или файл запасной.</p>
<p><input id="q" placeholder="Фильтр по имени файла" oninput="f(this.value)"></p><nav>"""]
    for sid, title, _ in SECTIONS:
        n = sum(1 for r in rows if r["section"] == sid)
        if n:
            parts.append(f'<a href="#{sid}">{esc(title.split(" ·")[0].split(":")[0])} ({n})</a>')
    parts.append("</nav>")
    for sid, title, _ in SECTIONS:
        sec = [r for r in rows if r["section"] == sid]
        if not sec:
            continue
        parts.append(f'<h2 id="{sid}">{esc(title)} · {len(sec)}</h2><div class="grid">')
        for r in sec:
            size = f'{r["width"]}×{r["height"]}' if r["width"] else "svg"
            group = (f'<a href="{esc(r["prompt"])}">{esc(r["group"])}</a>' if r["prompt"]
                     else esc(r["group"] or r["license_fragment"] or "генератор/нет записи"))
            cls = "" if (r["used_in"] or r["used_by_name"] or r["art_status_final"]) else " w"
            parts.append(f'<div class="c" data-n="{esc(r["file"])}"><div class="t"><img loading="lazy" '
                         f'src="game-assets/{esc(r["file"])}"></div><div class="{cls.strip()}">{esc(r["file"])}</div>'
                         f'<div class="m">{size} · альфа {r["alpha"]}</div><div class="m">{group}</div></div>')
        parts.append("</div>")
    parts.append("""<script>function f(q){q=q.toLowerCase();document.querySelectorAll('.c').forEach(
e=>e.style.display=e.dataset.n.toLowerCase().includes(q)?'':'none')}</script></html>""")
    (out / "index.html").write_text("\n".join(parts))


if __name__ == "__main__":
    main()
