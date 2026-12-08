extends Control
## Дорожка пяти этапов в плашке этапа (вариант Г, решение владельца 05.12.2026).
## Один ряд справа от номера: четыре отрезка — обычные этапы пятёрки, в конце знак её босса. Пройденные этапы
## золотые, текущий заполняется по убитым врагам и обведён светлой кромкой, будущие тёмные. Сундук отмечен
## значком над текущим отрезком. Когда отряд стоит, вместо знака босса — кнопка «Вызвать» или «Вперёд».
## Пятёрка ниже фронтира без босса (01 Б-7) — пять отрезков без знака. Рисуется кодом и не ловит нажатия:
## нажатие принимает плашка целиком.

const Builder := preload("res://ui/theme/soulmarked_theme.gd")
const Locale := preload("res://core/locale.gd")
const CHEST := preload("res://assets/ui/icons/mode_arena_chest.svg")
const SKULL := preload("res://assets/ui/icons/stage_skull.png")
const LIMIT := preload("res://assets/ui/icons/hud_limit_2x.png")
const WALL := preload("res://assets/ui/icons/hud_stage_wall_2x.png")

const BAR_HEIGHT_PT := 8.0
const BAR_MAX_PT := 22.0
const BAR_MIN_PT := 6.0
const GAP_PT := 3.0
const END_GAP_PT := 4.0
const CHEST_PT := 11.0
const ICON_PT := 20.0
const HALO_PT := 13.0
const CYCLE := 5

## Враги текущего этапа: всего, убито, позиция сундука (0 — нет).
var count := 0
var done := 0
var chest_position := 0
## Этап текущего врага и последний этап его пятёрки.
var stage := 0
var cycle_end := 0
## Вид конца пятёрки: stage, great, limit, wall — босс впереди; passed — пятёрка ниже фронтира, босса нет.
var boss_kind: StringName = &"stage"
var language := "ru"
## Ряд в локальных единицах узла (задаёт плашка): левый край после номера, правый край и середина по высоте.
var left_edge := 0.0
var right_edge := 0.0
var center_y := 0.0
var font: Font
## Знак великого босса: рисунок даёт плашка (у него запасной череп).
var great_icon: Texture2D


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## Последний этап пятёрки, в которой стоит `level`: 66…70 → 70, 70 → 70.
static func cycle_end_for(level: int, boss_every: int = CYCLE) -> int:
	var every := maxi(1, boss_every)
	return maxi(1, ceili(maxi(1, level) / float(every))) * every


## Ближайший босс пятёрки на пути игрока: {stage, great}. На этапе босса — он сам.
static func boss_target(level: int, boss_every: int, great_every: int) -> Dictionary:
	var end := cycle_end_for(level, boss_every)
	return {"stage": end, "great": great_every > 0 and end % great_every == 0}


## Номер этапа в пятёрке, с 1.
func position_in_cycle() -> int:
	return clampi(stage - (cycle_end - CYCLE), 1, CYCLE)


func boss_ahead() -> bool:
	return boss_kind != &"passed"


## Число отрезков: четыре перед знаком босса, пять в пятёрке без босса.
func bar_count() -> int:
	return CYCLE - 1 if boss_ahead() else CYCLE


func configure(enemies: int, killed: int, chest: int, current_stage: int, end_stage: int, kind: StringName,
		language_code: String) -> void:
	count = maxi(0, enemies)
	done = clampi(killed, 0, count)
	chest_position = chest if chest >= 1 and chest <= count else 0
	stage = current_stage
	cycle_end = end_stage if end_stage > 0 else cycle_end_for(current_stage)
	boss_kind = kind
	language = language_code
	queue_redraw()


func _units() -> float:
	return float(Builder.UNITS_PER_PT)


func _end_icon() -> Texture2D:
	match boss_kind:
		&"limit": return LIMIT
		&"wall": return WALL
		&"great": return great_icon if great_icon != null else SKULL
	return SKULL


func _draw() -> void:
	if count <= 0 or cycle_end <= 0:
		return
	var units := _units()
	var gold := get_theme_color("accent_gold", Builder.TOKEN_TYPE)
	var sunk := get_theme_color("surface_0", Builder.TOKEN_TYPE)
	var rim := get_theme_color("text_secondary", Builder.TOKEN_TYPE)
	var light := get_theme_color("text_primary", Builder.TOKEN_TYPE)
	var right := right_edge
	# Конец ряда: знак босса. Кнопок «Вызвать»/«Вперёд» в плашке нет (QA2 №10, Св-103).
	if boss_ahead():
		var side := ICON_PT * units
		var icon_rect := Rect2(right - side, center_y - side * 0.5, side, side)
		if position_in_cycle() == CYCLE - 1:
			# Следующий этап — босс: золотой ореол за знаком.
			draw_circle(icon_rect.get_center(), HALO_PT * units, Color(gold, 0.35))
		draw_texture_rect(_end_icon(), icon_rect, false)
		right -= side + END_GAP_PT * units
	var bars := bar_count()
	var gap := GAP_PT * units
	var width := clampf((right - left_edge - gap * (bars - 1)) / bars, BAR_MIN_PT * units, BAR_MAX_PT * units)
	var height := BAR_HEIGHT_PT * units
	var start := right - bars * width - (bars - 1) * gap
	var current := position_in_cycle()
	for index in bars:
		var slot := index + 1
		var bar := Rect2(start + index * (width + gap), center_y - height * 0.5, width, height)
		draw_rect(bar, sunk)
		if slot < current:
			draw_rect(bar, gold)
		elif slot == current:
			var filled := bar
			filled.size.x = bar.size.x * float(done) / maxf(1.0, count)
			draw_rect(filled, gold)
			draw_rect(bar.grow(units), light, false, units * 1.5)
			if chest_position > done:
				var chest_side := CHEST_PT * units
				var x := bar.position.x + bar.size.x * (chest_position - 0.5) / maxf(1.0, count)
				draw_texture_rect(CHEST, Rect2(Vector2(x - chest_side * 0.5, bar.position.y - chest_side - units), Vector2.ONE * chest_side), false)
		else:
			draw_rect(bar, Color(rim, 0.25))
		if slot != current:
			draw_rect(bar, Color(rim, 0.9), false, units)
