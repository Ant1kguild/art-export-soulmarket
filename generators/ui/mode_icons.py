"""19 значков режимов GDD 12 §3.4: тонкое кольцо и разный внутренний знак."""
import math

SIZE = 64
OUT = "#142329"; BONE = "#EEE5C9"; GOLD = "#E0A53A"; SLATE = "#718783"; CLAY = "#DED1AD"

MODES = [
    ("first_steps", "Первые шаги"), ("limit", "Предел"), ("tasks", "Задания"),
    ("login_calendar", "Календарь входа"), ("daily_boss", "Ежедневный босс"),
    ("offer", "Предложение"), ("weekly_ranking", "Рейтинг недели"),
    ("event_boss", "Босс события"), ("sieges", "Осады"), ("card_league", "Карточная лига"),
    ("draft", "Драфт"), ("arena", "Арена"), ("arena_chest", "Сундук арены"),
    ("challenge", "Вызов на бой"), ("citadel", "Цитадель"), ("market", "Рынок"),
    ("expeditions", "Экспедиции"), ("lair_hunt", "Охота на логова"), ("pantheon", "Пантеон"),
]


def P(pts, fill):
    d = "M" + "L".join(f"{x:g} {y:g}" for x, y in pts) + "Z"
    return f'  <path d="{d}" fill="{fill}"/>'


def C(cx, cy, r, fill):
    return f'  <circle cx="{cx:g}" cy="{cy:g}" r="{r:g}" fill="{fill}"/>'


def R(x, y, w, h, fill):
    return P([(x, y), (x + w, y), (x + w, y + h), (x, y + h)], fill)


def ring(fill="#506766"):
    def c(r):
        return f"M{32-r:g} 32a{r:g} {r:g} 0 1 0 {2*r:g} 0a{r:g} {r:g} 0 1 0 {-2*r:g} 0"
    return f'  <path d="{c(26)}{c(23)}" fill="{fill}" fill-rule="evenodd"/>'


def rot(cx, cy, w, h, deg, fill):
    a = math.radians(deg); pts = []
    for x, y in [(-w/2, -h/2), (w/2, -h/2), (w/2, h/2), (-w/2, h/2)]:
        pts.append((round(cx + x*math.cos(a) - y*math.sin(a), 1), round(cy + x*math.sin(a) + y*math.cos(a), 1)))
    return P(pts, fill)


def base(motif):
    return [ring()] + motif


def first_steps():
    return base([P([(22, 18), (30, 18), (30, 34), (22, 34)], GOLD), C(20, 14, 3, GOLD), C(25, 13, 3, GOLD), C(31, 14, 3, GOLD),
                 P([(36, 34), (44, 34), (44, 50), (36, 50)], SLATE), C(34, 30, 3, SLATE), C(39, 29, 3, SLATE), C(45, 30, 3, SLATE)])


def limit():
    return base([P([(22, 28), (42, 28), (39, 46), (25, 46)], GOLD), C(20, 20, 4, SLATE), C(32, 17, 4, SLATE), C(44, 20, 4, SLATE)])


def tasks():
    return base([R(18, 20, 28, 5, SLATE), R(18, 30, 28, 5, SLATE), R(18, 40, 20, 5, SLATE), C(16, 22, 3, GOLD), C(16, 32, 3, GOLD), C(16, 42, 3, GOLD)])


def login_calendar():
    return base([R(16, 18, 32, 5, GOLD), R(16, 43, 32, 5, CLAY), R(16, 18, 5, 30, CLAY), R(43, 18, 5, 30, CLAY),
                 R(21, 12, 5, 10, OUT), R(38, 12, 5, 10, OUT),
                 C(26, 32, 3, GOLD), C(38, 32, 3, GOLD), C(26, 39, 3, CLAY), C(38, 39, 3, CLAY)])


def daily_boss():
    return base([P([(14, 14), (25, 25), (17, 29)], GOLD), P([(50, 14), (39, 25), (47, 29)], GOLD),
                 C(32, 36, 11, "#C2552B"), C(32, 36, 7, OUT), C(27, 34, 3, BONE), C(37, 34, 3, BONE), C(32, 40, 3, "#C2552B")])


def offer():
    return base([P([(18, 18), (38, 18), (42, 22), (24, 24), (18, 24)], CLAY), P([(42, 22), (48, 28), (44, 32), (38, 26)], CLAY),
                 P([(38, 26), (32, 48), (28, 42), (34, 28)], CLAY), P([(18, 24), (24, 24), (28, 42), (22, 36)], CLAY),
                 C(25, 26, 3, OUT), P([(30, 34), (38, 34), (34, 42)], GOLD)])


def weekly_ranking():
    return base([P([(18, 44), (22, 24), (28, 36), (32, 20), (36, 36), (42, 24), (46, 44)], GOLD), R(18, 44, 28, 5, OUT)])


def event_boss():
    return base([P([(32, 12), (36, 20), (32, 26), (28, 20)], BONE),
                 P([(12, 30), (22, 34), (14, 40)], "#E5463C"), P([(52, 30), (42, 34), (50, 40)], "#E5463C"),
                 C(32, 42, 9, "#5B4B8A"), C(32, 42, 5, OUT), C(32, 42, 3, BONE)])


def sieges():
    return base([R(20, 18, 5, 32, CLAY), R(39, 18, 5, 32, CLAY), R(20, 45, 24, 5, CLAY),
                 R(20, 16, 6, 8, CLAY), R(29, 16, 6, 8, CLAY), R(38, 16, 6, 8, CLAY), P([(32, 32), (37, 42), (27, 42)], OUT)])


def card_league():
    return base([rot(32, 20, 22, 5, 12, SLATE), rot(32, 44, 22, 5, 12, SLATE), rot(22, 32, 28, 5, 102, SLATE), rot(42, 32, 28, 5, 102, SLATE),
                 P([(32, 24), (38, 32), (32, 40), (26, 32)], GOLD)])


def draft():
    return base([rot(24, 22, 18, 5, -10, SLATE), rot(40, 42, 18, 5, 12, CLAY), rot(20, 36, 22, 5, 80, SLATE), rot(44, 28, 22, 5, 102, CLAY), C(36, 34, 5, GOLD)])


def arena():
    return base([P([(18, 26), (24, 18), (40, 18), (46, 26), (46, 30), (40, 24), (24, 24), (18, 30)], CLAY),
                 R(18, 30, 5, 16, CLAY), R(41, 30, 5, 16, CLAY), R(18, 42, 28, 4, CLAY), R(27, 34, 4, 8, OUT), R(36, 34, 4, 8, OUT)])


def arena_chest():
    return base([P([(18, 28), (46, 28), (42, 21), (22, 21)], GOLD), R(16, 30, 32, 5, "#8A5E1E"), R(16, 43, 32, 5, "#8A5E1E"),
                 R(16, 30, 5, 18, "#8A5E1E"), R(43, 30, 5, 18, "#8A5E1E"), R(28, 35, 8, 8, BONE)])


def challenge():
    return base([P([(28, 12), (18, 32), (25, 32), (20, 50), (36, 26), (28, 26)], GOLD)])


def citadel():
    return base([R(14, 20, 6, 30, SLATE), R(44, 20, 6, 30, SLATE), R(29, 16, 6, 34, CLAY),
                 R(14, 46, 36, 4, SLATE), R(20, 30, 24, 4, SLATE), P([(32, 38), (36, 46), (28, 46)], OUT)])


def market():
    return base([R(30, 18, 4, 22, BONE), R(20, 18, 24, 4, BONE),
                 P([(22, 24), (28, 24), (25, 31)], GOLD), P([(36, 24), (42, 24), (39, 31)], GOLD),
                 P([(19, 33), (31, 33), (28, 36), (22, 36)], SLATE), P([(33, 33), (45, 33), (42, 36), (36, 36)], SLATE), R(22, 42, 20, 4, OUT)])


def expeditions():
    return base([P([(32, 14), (37, 27), (32, 32), (27, 27)], GOLD), P([(50, 32), (37, 37), (32, 32), (37, 27)], GOLD),
                 P([(32, 50), (27, 37), (32, 32), (37, 37)], CLAY), P([(14, 32), (27, 27), (32, 32), (27, 37)], CLAY), C(32, 32, 3, OUT)])


def lair_hunt():
    return base([C(32, 38, 12, BONE), C(32, 38, 10, "#C2552B"), C(20, 24, 7, BONE), C(20, 24, 5, "#C2552B"), C(30, 18, 7, BONE), C(30, 18, 5, "#C2552B"), C(41, 20, 7, BONE), C(41, 20, 5, "#C2552B"), C(46, 28, 6, BONE), C(46, 28, 4, "#C2552B")])


def pantheon():
    return base([P([(14, 22), (32, 12), (50, 22)], GOLD), R(16, 24, 32, 4, SLATE),
                 R(18, 30, 5, 16, SLATE), R(26, 30, 5, 16, SLATE), R(34, 30, 5, 16, SLATE), R(42, 30, 5, 16, SLATE), R(16, 46, 32, 4, SLATE)])


FIGURES = {"first_steps": first_steps, "limit": limit, "tasks": tasks, "login_calendar": login_calendar,
           "daily_boss": daily_boss, "offer": offer, "weekly_ranking": weekly_ranking,
           "event_boss": event_boss, "sieges": sieges, "card_league": card_league, "draft": draft,
           "arena": arena, "arena_chest": arena_chest, "challenge": challenge, "citadel": citadel,
           "market": market, "expeditions": expeditions, "lair_hunt": lair_hunt, "pantheon": pantheon}


def build(out):
    (out / "icons").mkdir(parents=True, exist_ok=True)
    names = []
    for key, _label in MODES:
        name = f"icons/mode_{key}.svg"
        svg = (f'<svg xmlns="http://www.w3.org/2000/svg" width="{SIZE}" height="{SIZE}" '
               f'viewBox="0 0 {SIZE} {SIZE}">\n' + "\n".join(FIGURES[key]()) + "\n</svg>\n")
        (out / name).write_text(svg, encoding="utf-8")
        names.append(name)
    return names
