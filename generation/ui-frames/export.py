"""Копирует мастера рамок в каталог ресурсов клиента."""

import hashlib
import json
from pathlib import Path
from shutil import copyfile


def main():
    source = Path(__file__).resolve().parent
    game_assets = source.parents[2] / "game/assets"
    files = json.loads((source / "provenance.json").read_text())["files"]
    masters = {}
    for relative, digest in files.items():
        target = game_assets / relative
        master = source / "sources" / target.name
        if hashlib.sha256(master.read_bytes()).hexdigest() != digest:
            raise SystemExit(f"SHA-256 мастера не совпал с записью: {master.name}")
        masters[target] = master

    for target, master in masters.items():
        target.parent.mkdir(parents=True, exist_ok=True)
        copyfile(master, target)
    print(f"Скопировано рамок редкости: {len(masters)}")


if __name__ == "__main__":
    main()
