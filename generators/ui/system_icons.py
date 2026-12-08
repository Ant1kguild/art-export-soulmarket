"""Системные значки ревью §6/C7: колокольчик, закрыть, назад, ◀ ▶, +, замок, инфо."""
import math

SIZE = 64
OUT = "#142329"; BONE = "#EEE5C9"; GOLD = "#E0A53A"; SLATE = "#506766"

ICONS = {
    "bell": "Колокольчик уведомлений", "close": "Закрыть", "back": "Назад",
    "prev": "Этап назад", "next": "Этап вперёд", "plus": "Добавить",
    "lock": "Закрыто", "info": "Информация",
}


def P(pts, fill):
    d = "M" + "L".join(f"{x:g} {y:g}" for x, y in pts) + "Z"
    return f'  <path d="{d}" fill="{fill}"/>'


def C(cx, cy, r, fill):
    return f'  <circle cx="{cx:g}" cy="{cy:g}" r="{r:g}" fill="{fill}"/>'


def R(x, y, w, h, fill):
    return P([(x, y), (x + w, y), (x + w, y + h), (x, y + h)], fill)


def ring(cx, cy, ro, ri, fill):
    def c(r):
        return f"M{cx-r:g} {cy:g}a{r:g} {r:g} 0 1 0 {2*r:g} 0a{r:g} {r:g} 0 1 0 {-2*r:g} 0"
    return f'  <path d="{c(ro)}{c(ri)}" fill="{fill}" fill-rule="evenodd"/>'


def rot(cx, cy, w, h, deg, fill):
    a = math.radians(deg); pts = []
    for x, y in [(-w/2, -h/2), (w/2, -h/2), (w/2, h/2), (-w/2, h/2)]:
        pts.append((round(cx + x*math.cos(a) - y*math.sin(a), 1), round(cy + x*math.sin(a) + y*math.cos(a), 1)))
    return P(pts, fill)


def bell():
    return [P([(32, 12), (42, 20), (46, 34), (56, 46), (8, 46), (18, 34), (22, 20)], OUT),
            P([(32, 15), (40, 21), (43, 33), (52, 43), (12, 43), (21, 33), (24, 21)], GOLD),
            C(32, 51, 5, OUT), C(32, 51, 3, BONE)]


def close():
    return [rot(32, 32, 44, 11, 45, "#E5463C"), rot(32, 32, 44, 11, -45, "#E5463C")]


def back():
    return [P([(46, 8), (22, 32), (46, 56), (46, 44), (36, 32), (46, 20)], OUT),
            P([(42, 10), (20, 32), (42, 54), (42, 42), (32, 32), (42, 22)], BONE)]


def prev():
    return [P([(56, 12), (22, 32), (56, 52)], OUT), R(8, 12, 10, 40, OUT), R(11, 15, 5, 34, BONE), P([(53, 15), (25, 32), (53, 49)], GOLD)]


def next():
    return [P([(8, 12), (42, 32), (8, 52)], OUT), R(46, 12, 10, 40, OUT), R(48, 15, 5, 34, BONE), P([(11, 15), (39, 32), (11, 49)], GOLD)]


def plus():
    return [R(24, 8, 16, 48, OUT), R(8, 24, 48, 16, OUT), R(27, 11, 10, 42, "#6FA85A"), R(11, 27, 42, 10, "#6FA85A")]


def lock():
    return [P([(20, 30), (20, 18), (26, 10), (38, 10), (44, 18), (44, 30), (38, 30), (38, 20), (26, 20), (26, 30)], OUT),
            P([(22, 30), (22, 19), (27, 12), (37, 12), (42, 19), (42, 30), (37, 30), (37, 21), (27, 21), (27, 30)], SLATE),
            R(14, 32, 36, 26, OUT), R(16, 34, 32, 22, GOLD), C(32, 44, 6, OUT), R(29, 44, 6, 10, OUT)]


def info():
    return [ring(32, 32, 25, 17, SLATE), C(32, 17, 5, OUT), C(32, 17, 4, BONE), R(28, 27, 8, 24, OUT), R(29, 28, 6, 22, BONE)]


FIGURES = {"bell": bell, "close": close, "back": back, "prev": prev, "next": next,
           "plus": plus, "lock": lock, "info": info}


def build(out):
    (out / "icons").mkdir(parents=True, exist_ok=True)
    names = []
    for key in ICONS:
        name = f"icons/system_{key}.svg"
        svg = (f'<svg xmlns="http://www.w3.org/2000/svg" width="{SIZE}" height="{SIZE}" '
               f'viewBox="0 0 {SIZE} {SIZE}">\n' + "\n".join(FIGURES[key]()) + "\n</svg>\n")
        (out / name).write_text(svg, encoding="utf-8")
        names.append(name)
    return names
