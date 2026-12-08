"""Вкладки GDD 12 §3.5 + More: гравюра, исправления ревью §6.1."""
import math

SIZE = 64
OUT = "#142329"
BONE = "#EEE5C9"; GOLD = "#E0A53A"; GDARK = "#8A5E1E"; SLATE = "#506766"; SLIGHT = "#718783"; CLAY = "#DED1AD"

TABS = {
    "squad": {"label": "Отряд", "file": "tab_squad.svg", "motif": "Клин капюшона и два спутника"},
    "relics": {"label": "Реликвии", "file": "tab_relics.svg", "motif": "Реликварий-сосуд со светом"},
    "inventory": {"label": "Инвентарь", "file": "tab_inventory.svg", "motif": "Сундук с диагональным ремнём"},
    "workshop": {"label": "Мастерская", "file": "tab_workshop.svg", "motif": "Молот 45° над наковальней, искра"},
    "achievements": {"label": "Достижения", "file": "tab_achievements.svg", "motif": "Стела с зарубками"},
    "statistics": {"label": "Статистика", "file": "tab_statistics.svg", "motif": "Три столбца"},
    "mail": {"label": "Почта", "file": "tab_mail.svg", "motif": "Конверт, клапан негативом"},
    "guild": {"label": "Гильдия", "file": "tab_guild.svg", "motif": "Знамя, ласточкин хвост"},
    "settings": {"label": "Настройки", "file": "tab_settings.svg", "motif": "Три ползунка"},
    "more": {"label": "Ещё", "file": "tab_more.svg", "motif": "Три точки в кольце"},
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


def squad():
    return [P([(32, 4), (42, 20), (40, 30), (24, 30), (22, 20)], OUT),
            P([(32, 6), (40, 20), (38, 28), (26, 28), (24, 20)], CLAY),
            C(13, 22, 7, OUT), C(13, 22, 6, BONE), C(51, 22, 7, OUT), C(51, 22, 6, BONE),
            P([(20, 34), (44, 34), (47, 58), (17, 58)], GOLD),
            P([(4, 38), (20, 34), (20, 58), (6, 58)], SLIGHT),
            P([(44, 34), (60, 38), (58, 58), (44, 58)], SLIGHT),
            P([(48, 30), (58, 14), (61, 16), (52, 32)], GDARK)]


def relics():
    return [R(24, 10, 16, 9, OUT), R(26, 12, 12, 6, GOLD),
            P([(20, 22), (44, 22), (49, 36), (43, 54), (21, 54), (15, 36)], OUT),
            P([(22, 24), (42, 24), (46, 36), (41, 51), (23, 51), (18, 36)], SLATE),
            C(32, 37, 9, GDARK), C(32, 37, 6, "#F2E8A0")]


def inventory():
    return [P([(14, 36), (50, 36), (46, 29), (18, 29)], OUT),
            P([(16, 35), (48, 35), (45, 30), (19, 30)], CLAY),
            R(12, 38, 40, 20, OUT), R(14, 40, 36, 16, GDARK),
            P([(14, 40), (32, 56), (39, 56), (21, 40)], GOLD),
            R(29, 44, 7, 8, BONE)]


def workshop():
    # наковальня внизу, молот по диагонали: ручка длинная, боёк крупный светлее
    return [P([(8, 44), (56, 44), (48, 52), (38, 52), (38, 58), (26, 58), (26, 52), (16, 52)], OUT),
            P([(10, 45), (54, 45), (47, 51), (17, 51)], SLIGHT),
            rot(36, 24, 40, 7, -38, GDARK), rot(20, 12, 20, 13, -38, SLIGHT),
            C(46, 42, 4, "#F2E8A0"), P([(44, 36), (48, 40), (42, 40)], "#F2E8A0")]


def achievements():
    return [P([(20, 4), (44, 4), (48, 58), (16, 58)], OUT),
            P([(22, 6), (42, 6), (45, 55), (19, 55)], SLATE),
            R(24, 14, 16, 5, BONE), R(24, 26, 12, 5, BONE), R(24, 38, 16, 5, GOLD),
            R(14, 56, 36, 6, OUT), R(16, 57, 32, 4, GDARK)]


def statistics():
    return [R(8, 36, 13, 22, OUT), R(10, 38, 9, 18, SLATE),
            R(25, 24, 13, 34, OUT), R(27, 26, 9, 30, CLAY),
            R(42, 10, 13, 48, OUT), R(44, 12, 9, 44, GOLD), R(6, 58, 52, 4, BONE)]


def mail():
    return [R(4, 22, 56, 26, OUT), R(6, 24, 52, 22, CLAY),
            P([(6, 24), (58, 24), (32, 40)], BONE), P([(6, 46), (24, 34), (28, 37), (10, 46)], GDARK),
            P([(58, 46), (40, 34), (36, 37), (54, 46)], GDARK), C(32, 34, 5, "#B97A4A")]


def guild():
    return [R(10, 6, 6, 52, OUT), R(12, 8, 3, 48, GOLD),
            P([(18, 10), (56, 14), (47, 26), (56, 38), (18, 40)], OUT),
            P([(20, 12), (53, 15), (45, 26), (53, 36), (20, 37)], SLATE),
            R(24, 18, 10, 12, CLAY)]


def settings():
    e = []
    for y, kx in [(14, 20), (30, 42), (46, 26)]:
        e += [R(8, y, 48, 6, OUT), R(9, y + 1, 46, 4, SLATE), R(kx, y - 4, 12, 14, OUT), R(kx + 2, y - 2, 8, 10, BONE if kx != 42 else GOLD)]
    return e


def more():
    return [ring(32, 32, 27, 21, SLATE), C(18, 32, 6, GOLD), C(32, 32, 6, BONE), C(46, 32, 6, GOLD)]


FIGURES = {"squad": squad, "relics": relics, "inventory": inventory, "workshop": workshop,
           "achievements": achievements, "statistics": statistics, "mail": mail,
           "guild": guild, "settings": settings, "more": more}


def build(out):
    (out / "icons").mkdir(parents=True, exist_ok=True)
    names = []
    for key, data in TABS.items():
        name = "icons/" + data["file"]
        svg = (f'<svg xmlns="http://www.w3.org/2000/svg" width="{SIZE}" height="{SIZE}" '
               f'viewBox="0 0 {SIZE} {SIZE}">\n' + "\n".join(FIGURES[key]()) + "\n</svg>\n")
        (out / name).write_text(svg, encoding="utf-8")
        names.append(name)
    return names
