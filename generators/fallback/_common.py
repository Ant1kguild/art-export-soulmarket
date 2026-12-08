"""Общие помощники генераторов запасных ресурсов (S06b работа 7)."""
from __future__ import annotations

import json
import sys
from pathlib import Path
from typing import Any

from PIL import Image

ROOT = Path(__file__).resolve().parents[3]
TOOLS_DIR = ROOT / "tools"
if str(TOOLS_DIR) not in sys.path:
    sys.path.insert(0, str(TOOLS_DIR))

import tail_art_common  # noqa: E402
import tail_art_sprite  # noqa: E402

CONTENT_DIR = ROOT / "shared" / "content"
EXCLUDED_ENEMY_KINDS = frozenset(("story",))
EXCLUDED_ENEMY_RACES = frozenset(("currency",))
S06_ZONE_IDS = frozenset(("dry_ford", "silent_fields", "nameless_barrows"))


def load_enemy_races(path: Path | None = None) -> list[str]:
    """Возвращает 14 игровых рас врагов из monsters.json (без сюжетных и валютных) и 'default'."""
    target = path or (CONTENT_DIR / "monsters.json")
    data = json.loads(target.read_text(encoding="utf-8"))
    monsters = data["monsters"] if isinstance(data, dict) else data
    races = sorted(
        {
            str(item["race"]).strip()
            for item in monsters
            if item.get("race")
            and str(item.get("kind", "")).strip() not in EXCLUDED_ENEMY_KINDS
            and str(item.get("race", "")).strip() not in EXCLUDED_ENEMY_RACES
        }
    )
    if "default" not in races:
        races.append("default")
    return races


def load_fallback_zones(path: Path | None = None) -> list[dict[str, Any]]:
    """Возвращает описания 8 зон (зоны 4–11) из zones.json."""
    target = path or (CONTENT_DIR / "zones.json")
    data = json.loads(target.read_text(encoding="utf-8"))
    zones = data["zones"] if isinstance(data, dict) else data
    return [z for z in zones if str(z.get("id", "")).strip() not in S06_ZONE_IDS]


def load_hero_races(path: Path | None = None) -> list[str]:
    """Возвращает 10 рас героев из heroes.json."""
    target = path or (CONTENT_DIR / "heroes.json")
    data = json.loads(target.read_text(encoding="utf-8"))
    heroes = data["heroes"] if isinstance(data, dict) else data
    return sorted({str(item["race"]).strip() for item in heroes if item.get("race")})


def save_webp(
    image: Image.Image,
    dst: str | Path,
    *,
    quality: int = 85,
    method: int = tail_art_common.WEBP_METHOD,
    alpha_quality: int | None = tail_art_common.WEBP_ALPHA_QUALITY,
    exact: bool = tail_art_common.WEBP_EXACT,
    lossless: bool = False,
) -> bytes:
    """Кодирует изображение через tail_art_sprite.encode_webp_bytes и сохраняет на диск."""
    payload = tail_art_sprite.encode_webp_bytes(
        image,
        quality=quality,
        method=method,
        alpha_quality=alpha_quality,
        exact=exact,
        lossless=lossless,
    )
    out_path = Path(dst)
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_bytes(payload)
    return payload
