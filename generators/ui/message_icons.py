"""Пять значков сообщений S01 на прозрачном холсте 64×64.

Общие system_* из system_icons.py остаются без изменений: это действия
интерфейса, а здесь — типы сообщения. Форма и цвет вместе передают смысл.
Цвета, подписи и контуры хранятся в game/ui/theme/kit_data.json.
Награда получает ближайший разрешённый акцент accent.gold (награда золотом).
Галочка и косой крест зарезервированы здесь за успехом и ошибкой по плану;
в остальных значках эти формы не используются. Общей подложки нет.

build(out) пишет только messages/message_<type>.svg; check(out) сравнивает
пиксели с построенными в памяти значками. Случайности, даты и сети нет.
"""
import argparse
import io
import json
from pathlib import Path
import sys

SIZE = 64
ROOT = Path(__file__).resolve().parents[3]
DEFAULT_OUT = ROOT / "game/assets/ui"
KIT_DATA = json.loads((ROOT / "game/ui/theme/kit_data.json").read_text(encoding="utf-8"))


def render(message_type):
    """SVG в памяти: единственная краска — семантический токен типа."""
    message = KIT_DATA["messages"][message_type]
    label, token, path = message["label"], message["ink"], message["svg_path"]
    color = KIT_DATA["tokens"][token]["color"]
    return (
        f'<svg xmlns="http://www.w3.org/2000/svg" width="{SIZE}" height="{SIZE}" '
        f'viewBox="0 0 {SIZE} {SIZE}">\n'
        f'  <title>{label}</title>\n'
        f'  <desc>{token}</desc>\n'
        f'  <path d="{path}" fill="{color}" fill-rule="evenodd"/>\n'
        '</svg>\n'
    )


def build(out):
    (Path(out) / "messages").mkdir(parents=True, exist_ok=True)
    names = []
    for message_type in KIT_DATA["messages"]:
        name = f"messages/message_{message_type}.svg"
        (Path(out) / name).write_text(render(message_type), encoding="utf-8")
        names.append(name)
    return names


def check(out=DEFAULT_OUT):
    """Сверка всех RGBA-пикселей 64×64; возвращает число несовпадений."""
    sys.path.insert(0, str(ROOT / "tools"))
    from icon_measure import rasterize

    matched = 0
    message_types = KIT_DATA["messages"]
    for message_type in message_types:
        path = Path(out) / "messages" / f"message_{message_type}.svg"
        expected = rasterize(io.StringIO(render(message_type)), SIZE)
        same = path.is_file() and rasterize(path, SIZE).tobytes() == expected.tobytes()
        matched += int(same)
        print(f"{path.name}: {'совпадает' if same else 'НЕ СОВПАДАЕТ'}")
    print(f"Сообщения: {matched} совпадений из {len(message_types)} (RGBA, {SIZE}×{SIZE})")
    return len(message_types) - matched


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("command", choices=("build", "check"))
    parser.add_argument("--out", type=Path, default=DEFAULT_OUT)
    args = parser.parse_args()
    if args.command == "check":
        return int(check(args.out) != 0)
    print(f"Собрано значков сообщений: {len(build(args.out))}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
