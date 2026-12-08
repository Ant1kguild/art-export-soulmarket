"""Обрезка прозрачного поля и единый масштаб двух игровых PNG."""
import sys
from pathlib import Path

from PIL import Image, ImageOps

SOURCE = Path(__file__).resolve().parent / "sources"
DEST = SOURCE.parents[3] / "game/assets/ui/icons"


def slice_icon(path):
    with Image.open(path) as image:
        if image.mode != "RGBA" or image.size[0] != image.size[1] or image.width < 512:
            raise ValueError(f"{path}: нужен квадратный источник RGBA от 512 px")
        bounds = image.getchannel("A").getbbox()
        if not bounds:
            raise ValueError(f"{path}: пустой рисунок")
        subject = image.crop(bounds)
        for scale in (1, 2):
            side = 64 * scale
            fitted = ImageOps.contain(subject, (60 * scale, 60 * scale), Image.Resampling.LANCZOS)
            tile = Image.new("RGBA", (side, side))
            tile.paste(fitted, ((side - fitted.width) // 2, (side - fitted.height) // 2))
            tile.save(DEST / f"squad_{path.stem}_{scale}x.png")


if __name__ == "__main__":
    for source in (map(Path, sys.argv[1:]) if sys.argv[1:] else sorted(SOURCE.glob("*.png"))):
        slice_icon(source)
