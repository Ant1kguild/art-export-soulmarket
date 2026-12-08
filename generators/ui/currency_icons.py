"""10 валют GDD 13 §3.2: гравюра, доминанта GDD, силуэт формой."""

SIZE = 64
OUT = "#142329"

# token -> (dominant GDD 13 §3.2, dark engraving, light)
TOKENS = {
    "gold": ("#E0A53A", "#8A5E1E", "#F2E8A0"),
    "souls": ("#CFE7FF", "#5B7FA6", "#FFFFFF"),
    "crystals": ("#3FC7C0", "#176B67", "#9FF0EA"),
    "hero_shards": ("#B7B3C6", "#5F5A70", "#E6E2F0"),
    "rank_dust": ("#C9B79C", "#7A6248", "#EFE3CC"),
    "seal_points": ("#B97A4A", "#6E3F22", "#E0AA77"),
    "glory": ("#D4503F", "#7E2A20", "#F08A7A"),
    "abyss_shards": ("#5B4B8A", "#2E2450", "#E8E4FF"),
    "market_coins": ("#8FA3A8", "#4A5A5E", "#D3DEE0"),
    "season_tokens": ("#8DB36A", "#4C7038", "#C4DEA6"),
}
CURRENCIES = {
    "gold": "Золото", "souls": "Души", "crystals": "Кристаллы",
    "hero_shards": "Осколки героя", "rank_dust": "Пыль ранга",
    "seal_points": "Очки печати", "glory": "Слава",
    "abyss_shards": "Осколки Бездны", "market_coins": "Торговые монеты",
    "season_tokens": "Сезонные жетоны",
}
DOMINANT = {k: v[0] for k, v in TOKENS.items()}


def P(pts, fill):
    d = "M" + "L".join(f"{x:g} {y:g}" for x, y in pts) + "Z"
    return f'  <path d="{d}" fill="{fill}"/>'


def C(cx, cy, r, fill):
    return f'  <circle cx="{cx:g}" cy="{cy:g}" r="{r:g}" fill="{fill}"/>'


def ring_path(cx, cy, r_out, r_in, fill):
    def circ(r):
        return (f"M{cx-r:g} {cy:g}a{r:g} {r:g} 0 1 0 {2*r:g} 0a{r:g} {r:g} 0 1 0 {-2*r:g} 0")
    return f'  <path d="{circ(r_out)}{circ(r_in)}" fill="{fill}" fill-rule="evenodd"/>'


def hole_poly(pts, cx, cy, r, fill):
    d = "M" + "L".join(f"{x:g} {y:g}" for x, y in pts) + "Z"
    d += f"M{cx-r:g} {cy:g}a{r:g} {r:g} 0 1 0 {2*r:g} 0a{r:g} {r:g} 0 1 0 {-2*r:g} 0"
    return f'  <path d="{d}" fill="{fill}" fill-rule="evenodd"/>'


def gold():
    dom, dark, light = TOKENS["gold"]
    e = [C(32, 32, 16, OUT), C(32, 32, 14, dom)]
    for i in range(10):
        import math
        a = math.radians(i * 36)
        x, y = 32 + 11 * math.cos(a), 32 + 11 * math.sin(a)
        e.append(C(x, y, 2.2, OUT))
    e += [C(32, 32, 7, light), P([(32, 28), (34, 32), (32, 36), (30, 32)], dark)]
    return e


def souls():
    dom, dark, light = TOKENS["souls"]
    import math
    def oval(cx, cy, rx, ry):
        return [(round(cx + rx * math.cos(a), 1), round(cy + ry * math.sin(a), 1)) for a in [i * math.pi / 14 for i in range(28)]]
    outer = "M" + "L".join(f"{x:g} {y:g}" for x, y in oval(32, 34, 27, 16)) + "Z"
    inner = "M" + "L".join(f"{x:g} {y:g}" for x, y in oval(32, 34, 17, 8)) + "Z"
    e = [f'  <path d="{outer}{inner}" fill="{OUT}" fill-rule="evenodd"/>',
         f'  <path d="M' + "L".join(f"{x:g} {y:g}" for x, y in oval(32, 34, 24, 13)) + "Z" +
         "M" + "L".join(f"{x:g} {y:g}" for x, y in oval(32, 34, 17, 8)) + f'Z" fill="{dom}" fill-rule="evenodd"/>',
         C(32, 34, 9, dark), C(32, 34, 6, light),
         C(10, 18, 4, dom), C(54, 18, 4, dom), C(32, 10, 4, light)]
    return e


def crystals():
    dom, dark, light = TOKENS["crystals"]
    e = [P([(26, 2), (40, 12), (44, 32), (32, 62), (20, 32), (22, 12)], OUT),
         P([(26, 4), (38, 13), (42, 32), (32, 60), (22, 32), (24, 13)], dom),
         P([(26, 4), (32, 20), (27, 30), (24, 13)], light),
         P([(38, 13), (42, 32), (34, 44), (32, 20)], dark)]
    return e


def hero_shards():
    dom, dark, light = TOKENS["hero_shards"]
    e = [P([(38, 6), (58, 20), (44, 58), (28, 46), (30, 20)], OUT),
         P([(38, 9), (56, 21), (43, 55), (30, 45), (32, 21)], dom),
         P([(37, 18), (43, 30), (35, 42), (32, 29)], dark),
         P([(37, 20), (40, 29), (35, 36), (33, 28)], light)]
    return e


def rank_dust():
    dom, dark, light = TOKENS["rank_dust"]
    e = [C(20, 26, 6, dom), C(32, 16, 6, light), C(44, 26, 6, dom),
         C(20, 26, 3, dark), C(32, 16, 3, dark), C(44, 26, 3, dark),
         P([(6, 42), (58, 42), (52, 60), (12, 60)], OUT),
         P([(8, 44), (56, 44), (50, 58), (14, 58)], dom),
         P([(14, 50), (50, 50), (48, 54), (16, 54)], dark)]
    return e


def seal_points():
    dom, dark, light = TOKENS["seal_points"]
    e = [P([(23, 10), (33, 15), (35, 26), (28, 34), (17, 32), (11, 21)], OUT), P([(23, 13), (31, 17), (32, 25), (27, 31), (19, 30), (14, 21)], dom), C(23, 37, 4, dom),
         ring_path(23, 22, 6, 3.5, dark), P([(25, 15), (28, 17), (26, 20), (24, 18)], light),
         C(16, 15, 2.5, dark), C(33, 30, 2.5, dark)]
    return e


def glory():
    dom, dark, light = TOKENS["glory"]
    shield = [(10, 8), (54, 8), (54, 32), (32, 60), (10, 32)]
    e = [P([(x + (2 if x > 32 else -2 if x < 32 else 0), y + 1) for x, y in shield], OUT), P(shield, dom),
         P([(18, 16), (46, 16), (46, 30), (32, 50), (18, 30)], dark),
         P([(24, 22), (40, 22), (32, 38)], light)]
    return e


def abyss_shards():
    dom, dark, light = TOKENS["abyss_shards"]
    shard = [(24, 4), (38, 14), (34, 34), (42, 44), (24, 60), (10, 46), (16, 26), (8, 16)]
    e = [P([(8, 16), (24, 4), (28, 8), (16, 22)], light), P([(10, 46), (24, 60), (20, 50), (14, 38)], light), hole_poly(shard, 26, 32, 7, dom), ring_path(26, 32, 10, 7, light),
         P([(18, 20), (24, 14), (22, 28)], dark)]
    return e


def market_coins():
    dom, dark, light = TOKENS["market_coins"]
    sq = [(32, 18), (46, 32), (32, 46), (18, 32)]
    e = [P([(32, 15), (49, 32), (44, 32), (32, 20)], OUT), P([(32, 49), (17, 32), (22, 32), (32, 44)], OUT), hole_poly(sq, 32, 32, 5, dom),
         ring_path(32, 32, 9, 6, dark), P([(25, 25), (29, 25), (25, 29)], light)]
    return e


def season_tokens():
    dom, dark, light = TOKENS["season_tokens"]
    tri = [(10, 12), (54, 12), (32, 58)]
    e = [P([(8, 10), (56, 10), (32, 61)], OUT), P(tri, dom),
         P([(18, 20), (46, 20), (40, 28), (24, 28)], dark),
         P([(28, 36), (36, 36), (32, 46)], light),
         P([(22, 14), (26, 14), (24, 20), (20, 20)], dark), P([(38, 14), (42, 14), (44, 20), (40, 20)], dark)]
    return e


FIGURES = {"gold": gold, "souls": souls, "crystals": crystals, "hero_shards": hero_shards,
           "rank_dust": rank_dust, "seal_points": seal_points, "glory": glory,
           "abyss_shards": abyss_shards, "market_coins": market_coins, "season_tokens": season_tokens}
# совместимость со старым тестом/листом
PALETTE = {"outline": OUT, **{k: v[0] for k, v in TOKENS.items()}}


def build(out):
    (out / "icons").mkdir(parents=True, exist_ok=True)
    names = []
    for cur in CURRENCIES:
        name = f"icons/currency_{cur}.svg"
        svg = (f'<svg xmlns="http://www.w3.org/2000/svg" width="{SIZE}" height="{SIZE}" '
               f'viewBox="0 0 {SIZE} {SIZE}">\n' + "\n".join(FIGURES[cur]()) + "\n</svg>\n")
        (out / name).write_text(svg, encoding="utf-8")
        names.append(name)
    return names
