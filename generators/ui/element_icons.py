"""Стихии GDD 13 §2.7: герой и слабость различаются формой."""
import math

SIZE = 64
OUT = "#142329"
ELEMENTS = {
    "neutral": ("#B8B2A3", "Кольцо"),
    "fire": ("#F47A20", "Пламя остриём вверх"),
    "ice": ("#7CC6EE", "Шестилучевая снежинка"),
}


def P(pts, fill):
    d = "M" + "L".join(f"{x:g} {y:g}" for x, y in pts) + "Z"
    return f'  <path d="{d}" fill="{fill}"/>'


def C(cx, cy, r, fill):
    return f'  <circle cx="{cx:g}" cy="{cy:g}" r="{r:g}" fill="{fill}"/>'


def ring(cx, cy, ro, ri, fill):
    def c(r):
        return f"M{cx-r:g} {cy:g}a{r:g} {r:g} 0 1 0 {2*r:g} 0a{r:g} {r:g} 0 1 0 {-2*r:g} 0"
    return f'  <path d="{c(ro)}{c(ri)}" fill="{fill}" fill-rule="evenodd"/>'


def rot(cx, cy, w, h, deg, fill):
    a = math.radians(deg); pts = []
    for x, y in [(-w/2, -h/2), (w/2, -h/2), (w/2, h/2), (-w/2, h/2)]:
        pts.append((round(cx + x*math.cos(a) - y*math.sin(a), 1), round(cy + x*math.sin(a) + y*math.cos(a), 1)))
    return P(pts, fill)


def neutral_hero():
    dom, _ = ELEMENTS["neutral"]
    return [ring(32, 32, 26, 20, OUT), ring(32, 32, 23, 14, dom), C(32, 32, 6, OUT), C(32, 32, 4, dom)]


def neutral_weakness():
    dom, _ = ELEMENTS["neutral"]
    # ломаная рамка: кольцо из двух дуг-сегментов с разрывами + трещина
    return [P([(12, 16), (24, 8), (32, 15), (20, 28)], OUT), P([(14, 18), (24, 10), (30, 16), (20, 26)], dom),
            P([(40, 10), (50, 18), (44, 26), (36, 18)], dom),
            P([(12, 36), (20, 32), (26, 42), (18, 50)], dom),
            P([(38, 42), (46, 34), (52, 40), (44, 52), (36, 48)], dom),
            P([(28, 28), (36, 34), (30, 38), (38, 46), (26, 40), (32, 34), (24, 30)], OUT),
            C(32, 32, 4, dom)]


def fire_hero():
    dom, _ = ELEMENTS["fire"]
    flame = [(32, 2), (38, 20), (41, 34), (37, 52), (32, 60), (27, 52), (23, 34), (26, 20)]
    return [P(flame, OUT), P([(32, 5), (36, 21), (38, 34), (35, 50), (32, 57), (29, 50), (26, 34), (28, 21)], dom),
            P([(32, 24), (36, 36), (34, 48), (32, 52), (30, 48), (28, 36)], "#F2E8A0")]


def fire_weakness():
    dom, _ = ELEMENTS["fire"]
    left = [(30, 6), (22, 22), (16, 36), (22, 52), (30, 56)]
    right = [(36, 18), (46, 30), (48, 42), (40, 56), (35, 50), (38, 32)]
    return [P(left, dom), P(right, dom), P([(31, 24), (37, 32), (32, 38), (37, 46), (29, 38), (34, 32)], OUT)]


def _flake(cx, cy, scale, dom, broken=False):
    e = []
    arms = [0, 60, 120] if not broken else [0, 60]
    for deg in arms:
        e.append(rot(cx, cy, 46 * scale, 11 * scale, deg, OUT))
    for deg in arms:
        e.append(rot(cx, cy, 44 * scale, 7 * scale, deg, dom))
    if broken:
        e.append(rot(cx + 14, cy + 12, 20 * scale, 6 * scale, 120, dom))
        e.append(P([(cx + 16, cy + 20), (cx + 22, cy + 26), (cx + 15, cy + 28)], dom))
    e.append(C(cx, cy, 6 * scale, OUT))
    e.append(C(cx, cy, 4 * scale, dom))
    return e


def ice_hero():
    dom, _ = ELEMENTS["ice"]
    return _flake(32, 32, 1.0, dom)


def ice_weakness():
    dom, _ = ELEMENTS["ice"]
    return _flake(28, 28, 0.82, dom, broken=True)


FIGURES = {"neutral_hero": neutral_hero, "neutral_weakness": neutral_weakness,
           "fire_hero": fire_hero, "fire_weakness": fire_weakness,
           "ice_hero": ice_hero, "ice_weakness": ice_weakness}


def build(out):
    (out / "icons").mkdir(parents=True, exist_ok=True)
    names = []
    for el in ELEMENTS:
        for var in ("hero", "weakness"):
            name = f"icons/element_{el}_{var}.svg"
            svg = (f'<svg xmlns="http://www.w3.org/2000/svg" width="{SIZE}" height="{SIZE}" '
                   f'viewBox="0 0 {SIZE} {SIZE}">\n' + "\n".join(FIGURES[f"{el}_{var}"]()) + "\n</svg>\n")
            (out / name).write_text(svg, encoding="utf-8")
            names.append(name)
    return names
