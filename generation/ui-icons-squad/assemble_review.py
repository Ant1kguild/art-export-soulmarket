"""Монтаж вырезок двух эталонов и трёх видов мобильного кадра Godot."""
import hashlib
import json
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont, ImageOps

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "tools"))
from squad_icon_measure import ICON_DIR, measure_icon_details

REVIEW = ROOT / "docs/ui/review/S01b/ui-icons-squad"
FRAMES = REVIEW / "frames"
BASELINE = ROOT / "docs/ui/baseline/screens"
# Порядок совпадает с мобильным кадром. Области — x, y, ширина, высота.
REGIONS = [
    ("filter", "Фильтр", "squad", (662, 420, 102, 102), "Фильтр"),
    ("upgrade", "Улучшение", "squad", (712, 563, 66, 64), "Стрела цены"),
    ("ability", "Способность", "squad", (709, 951, 75, 75), "Место способности"),
    ("heal", "Лечение", "squad", (377, 440, 104, 69), "Материал значка"),
    ("wounded", "Ранен", "squad", (48, 419, 73, 95), "Ткань и обвязка"),
    ("gold", "Золото", "return", (51, 932, 128, 132), "Монета"),
    ("hero_levels", "Уровни героев", "return", (201, 926, 104, 148), "Стрела и шевроны"),
    ("mark_level", "Уровень метки", "return", (322, 919, 110, 151), "Ладонь"),
    ("depth", "Глубина", "return", (69, 434, 149, 129), "Сколы камня"),
    ("party", "Отряд", "return", (495, 916, 161, 169), "Портрет"),
    ("ranks", "Ранги и печати", "return", (505, 1018, 138, 72), "Обод и медальон"),
    ("relics", "Реликвии", "return", (657, 912, 96, 161), "Амулет"),
    ("stars", "Звёзды", "squad", (711, 953, 73, 71), "Форма одной звезды"),
    ("gear", "Снаряжение", "squad", (60, 854, 150, 70), "Плечи портрета"),
]
VIEWS = [
    ("Цвет", "ui_icons_squad-390x844-color.png"),
    ("Серый", "ui_icons_squad-390x844-gray.png"),
    ("Силуэт", "ui_icons_squad_silhouette-390x844.png"),
]


def godot_frame(filename):
    path = FRAMES / filename
    record = json.loads(path.with_suffix(".png.provenance.json").read_text())
    if record["method"] != "кадр Godot":
        raise ValueError(f"{filename}: нужен кадр Godot")
    # Серый вид ссылается на SHA-256 цветного кадра.
    if "source_sha256" in record:
        source = FRAMES / record["source_file"]
        if hashlib.sha256(source.read_bytes()).hexdigest() != record["source_sha256"]:
            raise ValueError(f"{filename}: исходный кадр изменился")
    if hashlib.sha256(path.read_bytes()).hexdigest() != record["sha256"]:
        raise ValueError(f"{filename}: кадр изменился")
    return Image.open(path).convert("RGB")


def assemble():
    inset, step = 95, 154
    sheet = Image.new("RGB", (inset + step * len(REGIONS) + 15, 657), "#142329")
    typeface = ROOT / "game/ui/theme/fonts"
    regular = ImageFont.truetype(str(typeface / "NotoSans-Regular.ttf"), 13)
    heading = ImageFont.truetype(str(typeface / "NotoSerif-Bold.ttf"), 20)
    title = ImageFont.truetype(str(typeface / "NotoSerif-Bold.ttf"), 32)
    note = ImageFont.truetype(str(typeface / "NotoSans-Regular.ttf"), 12)
    margin = ImageDraw.Draw(sheet)  # Только подписи полей, все образцы берутся из кадров.
    bone, muted, ochre = "#eee5c9", "#c9c5ad", "#e0ba7e"
    margin.text((20, 8), "Отряд и возвращение", font=title, fill=bone)
    margin.text((20, 56), "В каждой группе слева направо — 64 px, 32 px, 24 pt. Три вида одного игрового PNG.", font=regular, fill=muted)
    for offset, group in ((0, "Действия и состояние"), (5, "Уйдёт"), (9, "Останется")):
        margin.text((inset + offset * step, 94), group, font=heading, fill=ochre)
    for row, (label, filename) in enumerate(VIEWS):
        frame = godot_frame(filename)
        top = 131 + 105 * row
        margin.text((15, top + 32), label, font=regular, fill=bone)
        for i in range(len(REGIONS)):
            x, y = 39 + (i % 2) * 175, 92 + (i // 2) * 104
            cell = frame.crop((x - 6, y - 2, x + 142, y + 93))
            sheet.paste(cell, (inset + step * i, top))
    margin.text((20, 454), "Эталоны", font=heading, fill=ochre)
    margin.text((146, 460), "Область в исходных пикселях: x, y, ширина, высота. Под вырезкой указано, какая деталь взята для сравнения.", font=regular, fill=muted)
    for i, (_, _, screen, (x, y, w, h), subject) in enumerate(REGIONS):
        left = inset + i * step
        with Image.open(BASELINE / f"{screen}.webp") as source:
            crop = source.crop((x, y, x + w, y + h))
        patch = ImageOps.contain(crop, (144, 90), Image.Resampling.LANCZOS)
        sheet.paste(patch, (left + (148 - patch.width) // 2, 487 + (90 - patch.height) // 2))
        center = left + 74
        margin.text((center, 584), subject, font=regular, fill=bone, anchor="mt")
        margin.text((center, 607), f"{screen}.webp", font=note, fill=muted, anchor="mt")
        margin.text((center, 626), f"{x}, {y}, {w}, {h}", font=note, fill=muted, anchor="mt")
    sheet.save(REVIEW / "comparison.png")


def measurements():
    rows = [
        "# Замеры на сетке 32×32 px", "",
        "Маска включает пиксели с альфа ≥ 128. В каждой 8-связной части ищется диск диаметром 4 px. Доля — площадь после размыкания, делённая на исходную площадь. Контраст WCAG усреднён по пикселям маски к сланцу #142329.", "",
        "| Иконка | Частей | Наименьшая часть, px² | Диск в каждой части | Доля | Контраст |",
        "|---|---:|---:|:---:|---:|---:|",
    ]
    for key, label, *_ in REGIONS:
        details, ratio = measure_icon_details(ICON_DIR / f"squad_{key}_1x.png")
        rows.append(f"| {label} | {details.parts} | {details.smallest} | {'да' if details.fits else 'нет'} | {details.retained:.1%} | {ratio:.2f}:1 |")
    (REVIEW / "measurements.md").write_text("\n".join(rows) + "\n")


if __name__ == "__main__":
    assemble()
    measurements()
