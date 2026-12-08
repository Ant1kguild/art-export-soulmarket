"""Лист 5 действующих концептов в 1 ряд на общем фоне.

Входы — принятые файлы концептов в порядке листа: Меченый, Варен,
Осыпник, Затворник, портрет Сухого брода. Скрипт только компонует
готовые изображения: приводит их к общей высоте без смены пропорций,
ставит в 1 ряд с равными полями и ничего не перерисовывает.

Фон — поверхность surface.1 `#263B42` из арт-библии
(docs/art/bible.md, «Токены S01»: окно, карточка, строка).

Запуск:
    python3 assets/concepts/build_concept_sheet.py
Пишет concept-sheet.png и concept-sheet.log рядом со скриптом и
печатает журнал в stdout. --output-dir задаёт другой каталог вывода.
"""
import argparse
import hashlib
from pathlib import Path

from PIL import Image

SCRIPT_DIR = Path(__file__).resolve().parent
ROOT = SCRIPT_DIR.parents[1]

# Порядок листа: Меченый, Варен, Осыпник, Затворник, Сухой брод.
INPUTS = [
    ("Меченый", "assets/models/marked/concept.png"),
    ("Варен", "assets/models/varen/concept.png"),
    ("Осыпник", "assets/models/scree-lurker/concept.png"),
    ("Затворник", "assets/models/ford-recluse/concept.png"),
    ("Сухой брод", "assets/concepts/dry-ford/portrait.png"),
]
BACKGROUND = "#263B42"  # surface.1 арт-библии
GAP = 32  # равные поля: внешние отступы и промежутки между концептами
CONCEPT_HEIGHT = 960  # общая высота концептов на листе


def _rgb(image, background):
    """RGB-картинка; прозрачность, если есть, ложится на фон листа."""
    if image.mode in ("RGBA", "LA") or (image.mode == "P" and "transparency" in image.info):
        base = Image.new("RGB", image.size, background)
        base.paste(image.convert("RGBA"), mask=image.convert("RGBA").split()[3])
        return base
    return image.convert("RGB")


def build_sheet(inputs, background, size):
    """Собирает лист: (картинка, области концептов).

    inputs — список (имя, путь) в порядке листа. Каждый концепт
    масштабируется к общей высоте без смены пропорций (ширина —
    округление до целого пикселя), области не пересекаются и лежат
    внутри листа размером size на фоне background.
    """
    bg = tuple(int(background.lstrip("#")[i:i + 2], 16) for i in (0, 2, 4))
    sources = []
    for name, path in inputs:
        with Image.open(path) as image:
            sources.append((name, Path(path), image.size, _rgb(image, bg)))
    width, height = size
    aspects = [w / h for _, _, (w, h), _ in sources]
    avail_w = width - (len(sources) + 1) * GAP
    avail_h = height - 2 * GAP
    common = min(avail_h, int(avail_w / sum(aspects)))
    if common <= 0:
        raise ValueError("размер листа мал для 5 концептов с полями 32 px")
    sheet = Image.new("RGB", size, bg)
    boxes = []
    x = GAP
    y = (height - common) // 2
    for (name, path, (sw, sh), image), aspect in zip(sources, aspects):
        placed_w = round(aspect * common)
        placed = image.resize((placed_w, common), Image.LANCZOS)
        sheet.paste(placed, (x, y))
        boxes.append({
            "name": name,
            "source": str(path),
            "source_size": (sw, sh),
            "placed_size": (placed_w, common),
            "box": (x, y, x + placed_w, y + common),
        })
        x += placed_w + GAP
    return sheet, boxes


def default_size(inputs):
    """Размер листа под CONCEPT_HEIGHT и равные поля GAP."""
    total_w = (len(inputs) + 1) * GAP
    for _, path in inputs:
        with Image.open(path) as image:
            total_w += round(image.width / image.height * CONCEPT_HEIGHT)
    return (total_w, CONCEPT_HEIGHT + 2 * GAP)


def main(output_dir=SCRIPT_DIR):
    inputs = [(name, ROOT / rel) for name, rel in INPUTS]
    for _, path in inputs:
        if not path.is_file():
            raise SystemExit(f"нет входного файла: {path}")
    size = default_size(inputs)
    sheet, boxes = build_sheet(inputs, BACKGROUND, size)
    output_dir = output_dir.resolve()
    out = output_dir / "concept-sheet.png"
    log = output_dir / "concept-sheet.log"
    sheet.save(out, format="PNG", compress_level=6, optimize=False, pnginfo=None)
    digest = hashlib.sha256(out.read_bytes()).hexdigest()
    lines = [
        "Лист концептов: 5 концептов в 1 ряд, Меченый, Варен, Осыпник, Затворник, Сухой брод",
        f"фон: {BACKGROUND} (surface.1 арт-библии), поля: {GAP} px, размер листа: {size[0]}x{size[1]}",
    ]
    for b in boxes:
        lines.append(
            f"{b['name']}: вход {Path(b['source']).relative_to(ROOT)} "
            f"{b['source_size'][0]}x{b['source_size'][1]} -> "
            f"{b['placed_size'][0]}x{b['placed_size'][1]}, "
            f"область ({b['box'][0]},{b['box'][1]})-({b['box'][2]},{b['box'][3]})"
        )
    output_path = out.relative_to(ROOT) if out.is_relative_to(ROOT) else out
    lines.append(f"итог: {output_path}, sha256 {digest}, ошибок нет")
    log.write_text("\n".join(lines) + "\n", encoding="utf-8")
    print("\n".join(lines))
    return boxes


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Собрать лист концептов и журнал сборки.")
    parser.add_argument("--output-dir", type=Path, default=SCRIPT_DIR, help="Каталог для PNG и журнала")
    main(parser.parse_args().output_dir)
