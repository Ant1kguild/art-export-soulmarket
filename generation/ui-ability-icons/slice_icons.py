"""Нарезка рисунков S02 (Codex ImageGen) в игровые PNG: способности, снаряжение, реликвии, великий босс.

Код только режет и масштабирует ответы генератора: обрезка по альфе, вписывание с прозрачным полем,
очистка почти прозрачной дымки фона (альфа ≤ 8 → 0). Рисунок не меняется.

Запуск из корня репозитория: python3 assets/images/ui-ability-icons/slice_icons.py
"""
from pathlib import Path

import numpy as np
from PIL import Image, ImageOps
from scipy import ndimage

IMAGES = Path(__file__).resolve().parents[1]
ICONS = IMAGES.parents[1] / "game/assets/ui/icons"
HAZE = 8
BBOX_ALPHA = 24

# Порядок листа ability_sheet: 4 столбца × 5 рядов, слева направо, сверху вниз (GDD 04 §2).
ABILITY_CODES = (
    "SELF_X", "SELF_LVL", "SELF_RAMP", "SQUAD_PCT",
    "SQUAD_RAMP", "TAP_PCT", "CRIT_CHANCE", "CRIT_MULT",
    "GOLD_PCT", "SOUL_PCT", "DAILY_GIFT", "EVENT_PCT",
    "SIEGE_PCT", "HUNT_PCT", "WELL_PCT", "GUILD_PCT",
    "SCIENCE_PCT", "MINE_PCT", "UNLOCK_SKILL", "SET_BONUS",
)
# Порядок листа equip_sheet: 3 столбца × 2 ряда (GDD 03 З1).
EQUIP_SLOTS = ("helmet", "armour", "weapon", "boots", "ring", "amulet")


def load(path):
    image = Image.open(path).convert("RGBA")
    alpha = image.getchannel("A").point(lambda a: 0 if a <= HAZE else a)
    image.putalpha(alpha)
    return image


def subject(image):
    bounds = image.getchannel("A").point(lambda a: 255 if a > BBOX_ALPHA else 0).getbbox()
    if not bounds:
        raise ValueError("пустой рисунок")
    return image.crop(bounds)


def isolate(piece, own):
    alpha = Image.fromarray(np.minimum(np.asarray(piece.getchannel("A")), np.asarray(own)))
    piece = piece.copy()
    piece.putalpha(alpha)
    return subject(piece)


def place(item, canvas, box):
    """Вписать item в box (w, h) по центру холста canvas (w, h)."""
    fitted = ImageOps.contain(item, box, Image.Resampling.LANCZOS)
    tile = Image.new("RGBA", canvas)
    tile.paste(fitted, ((canvas[0] - fitted.width) // 2, (canvas[1] - fitted.height) // 2))
    return tile


def pieces(image, count, rows, join):
    """Предметы листа по связным областям альфы (join — px склейки частей), по рядам слева направо; ждём ровно count."""
    mask = np.asarray(image.getchannel("A")) > BBOX_ALPHA
    labels, found = ndimage.label(ndimage.binary_dilation(mask, iterations=join))
    boxes = []
    for index, area in enumerate(ndimage.sum(mask, labels, range(1, found + 1)), 1):
        if area < mask.size * 0.004:
            continue
        ys, xs = np.nonzero((labels == index) & mask)
        boxes.append((xs.min(), ys.min(), xs.max() + 1, ys.max() + 1, index))
    if len(boxes) != count:
        raise ValueError(f"на листе {len(boxes)} предметов вместо {count}")
    row_h = image.height / rows
    boxes.sort(key=lambda b: (int(((b[1] + b[3]) / 2) // row_h), b[0]))
    for left, top, right, bottom, index in boxes:
        piece = image.crop((left, top, right, bottom))
        # Прямоугольник может захватить край соседа: оставляем только свою область.
        own = Image.fromarray(((labels[top:bottom, left:right] == index) * 255).astype("uint8"))
        yield piece, own


def save_square(item, name, margin=2):
    for scale in (1, 2):
        side = 64 * scale
        inner = side - 2 * margin * scale
        place(item, (side, side), (inner, inner)).save(ICONS / f"{name}_{scale}x.png")


def main():
    sheet = load(IMAGES / "ui-ability-icons/sources/ability_sheet.webp")
    cells = [isolate(piece, own) for piece, own in pieces(sheet, 20, 5, join=3)]
    # Перерисованные отдельно медальоны заменяют ячейку листа в её же размере.
    for index, code in enumerate(ABILITY_CODES):
        redraw = IMAGES / f"ui-ability-icons/sources/ability_{code.lower()}.webp"
        if redraw.is_file():
            cells[index] = ImageOps.contain(subject(load(redraw)), cells[index].size, Image.Resampling.LANCZOS)
    # Единый масштаб: медальоны одного диаметра, берём наибольшую сторону.
    side = max(max(cell.size) for cell in cells)
    for code, cell in zip(ABILITY_CODES, cells):
        square = Image.new("RGBA", (side, side))
        square.paste(cell, ((side - cell.width) // 2, (side - cell.height) // 2))
        save_square(square, f"ability_{code.lower()}", margin=1)

    sheet = load(IMAGES / "ui-equip-slots/sources/equip_sheet.webp")
    for slot, (piece, own) in zip(EQUIP_SLOTS, pieces(sheet, 6, 2, join=12)):
        save_square(isolate(piece, own), f"equip_{slot}")

    for name in ("relic_health", "relic_time"):
        save_square(subject(load(IMAGES / f"ui-relic-effects/sources/{name}.webp")), name)

    skull = subject(load(IMAGES / "ui-great-boss/sources/great_boss.webp"))
    # Размер плашки этапа как у stage_skull.png (55×63) в 1x.
    for scale in (1, 2):
        size = (55 * scale, 63 * scale)
        place(skull, size, size).save(ICONS / f"great_boss_{scale}x.png")
    medallion = subject(load(IMAGES / "ui-great-boss/sources/great_boss_medallion.webp"))
    for scale in (1, 2):
        size = (64 * scale, 88 * scale)
        place(medallion, size, size).save(ICONS / f"great_boss_medallion_{scale}x.png")

    # Второй заход S02: валюта, источники кристаллов, нейтральная стихия — поле 4 px на 2x, как у currency_* и element_*.
    for name in ("currency_rank_dust", "source_events", "source_purchase", "element_neutral", "rank_badge"):
        save_square(subject(load(IMAGES / f"ui-icons-s02/sources/{name}.webp")), name)
    # Календарь входа: холст и поле как у прежнего hud_calendar (2 px на 2x, 1 px на 1x).
    save_square(subject(load(IMAGES / "ui-icons-s02/sources/hud_calendar.webp")), "hud_calendar", margin=1)


if __name__ == "__main__":
    main()
