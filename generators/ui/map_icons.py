"""Значки карты мира: стрелки к особым точкам, отметка «пройдено». Компаса нет (Св-67)."""

SIZE = 64
OUT = "#142329"; BONE = "#EEE5C9"; GOLD = "#E0A53A"; GREEN = "#6FA85A"

ICONS = {
    "arrow_up": "К особой точке выше",
    "arrow_down": "К особой точке ниже",
    "check": "Пройдено",
    "cross": "Не выполнено",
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


def arrow_up():
    return [P([(32, 8), (58, 44), (46, 52), (32, 32), (18, 52), (6, 44)], OUT),
            P([(32, 15), (51, 42), (46, 46), (32, 27), (18, 46), (13, 42)], GOLD)]


def arrow_down():
    return [P([(32, 56), (58, 20), (46, 12), (32, 32), (18, 12), (6, 20)], OUT),
            P([(32, 49), (51, 22), (46, 18), (32, 37), (18, 18), (13, 22)], GOLD)]


def check():
    return [C(32, 32, 30, OUT), C(32, 32, 26, GREEN),
            P([(14, 33), (21, 26), (28, 33), (44, 17), (51, 24), (28, 47)], OUT),
            P([(18, 33), (21, 30), (28, 37), (44, 21), (47, 24), (28, 43)], BONE)]


def cross():
    return [C(32, 32, 30, OUT), C(32, 32, 26, "#B5473B"),
            P([(16, 24), (24, 16), (32, 24), (40, 16), (48, 24), (40, 32), (48, 40), (40, 48), (32, 40), (24, 48), (16, 40), (24, 32)], OUT),
            P([(20, 24), (24, 20), (32, 28), (40, 20), (44, 24), (36, 32), (44, 40), (40, 44), (32, 36), (24, 44), (20, 40), (28, 32)], BONE)]


FIGURES = {"arrow_up": arrow_up, "arrow_down": arrow_down, "check": check, "cross": cross}


def build(out):
    (out / "icons").mkdir(parents=True, exist_ok=True)
    names = []
    for key in ICONS:
        name = f"icons/map_{key}.svg"
        svg = (f'<svg xmlns="http://www.w3.org/2000/svg" width="{SIZE}" height="{SIZE}" '
               f'viewBox="0 0 {SIZE} {SIZE}">\n' + "\n".join(FIGURES[key]()) + "\n</svg>\n")
        (out / name).write_text(svg, encoding="utf-8")
        names.append(name)
    return names
