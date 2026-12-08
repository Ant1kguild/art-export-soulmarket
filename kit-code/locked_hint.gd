extends Control
## Подсказка закрытого (R2): одна плашка 300×36 pt на одном месте для всей игры.
## Один экземпляр принадлежит оболочке; бой и вкладки просят её показать. Новая плашка заменяет старую,
## живёт 2,5 с, нажатия проходят сквозь неё. Одна строка 14 pt, сжатие до 75 %, затем «…».
## Куда её ставить, решает вызывающий: `place_above(top_y, center_x)` — низ плашки на 8 pt выше поверхности.

const Builder := preload("res://ui/theme/soulmarked_theme.gd")
const Locale := preload("res://core/locale.gd")
const ToastScene := preload("res://ui/kit/toast.tscn")

const SLOT_PT := 300.0
const HEIGHT_PT := 36.0
const GAP_PT := 8.0
const MIN_FONT_PT := 12.0
const HOLD_SECONDS := 2.5
const FADE_SECONDS := 0.12
## Фразы кита. Один ключ на тип условия.
const KEY_STAGE := "hud.slot.opens_at_stage"
const KEY_HERO := "kit.locked_hint.hero_level"
const KEY_AFTER_RETURN := "hud.slot.opens_after_first_return"
const KEY_SOON := "hud.slot.soon"

signal shown(text: String)
signal hint_hidden

var _toast: PanelContainer
var _hold: SceneTreeTimer
var _tween: Tween
var _text := ""


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast = ToastScene.instantiate()
	_toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast.compact = true
	_toast.slot_width_pt = SLOT_PT
	_toast.message_type = &"info"
	add_child(_toast)
	_toast.custom_minimum_size.y = HEIGHT_PT * _units()
	visible = false
	modulate.a = 0.0


## Показать текст. Ключ локализации или готовая строка. `lines` больше 1 — пояснение до трёх строк
## (удержание вкладки стойки, R12): плашка растёт вниз по тексту, ширина прежняя.
func show_text(text: String, lines: int = 1) -> void:
	if not is_node_ready():
		await ready
	_text = Locale.tr_key(text) if Locale.has_key(text) else text
	_toast.slot_wrap = lines > 1
	_toast.set_message(_text)
	_toast.custom_minimum_size.y = HEIGHT_PT * _units()
	_toast.size = Vector2(SLOT_PT * _units(), 0.0)
	_enforce_min_font.call_deferred()
	_toast.reset_size()
	size = _toast.size
	custom_minimum_size = _toast.size
	_toast.position = Vector2.ZERO
	visible = true
	_fade_to(1.0)
	_restart_timer()
	shown.emit(_text)


## Текст плашки не мельче 12 pt: если Toast сжал глубже, кегль поднимается, остаток обрезается «…».
func _enforce_min_font() -> void:
	var label := _toast.get_node_or_null("Content/Message") as Label
	if label == null:
		return
	var floor_size := roundi(MIN_FONT_PT * _units())
	if label.get_theme_font_size("font_size") < floor_size:
		label.add_theme_font_size_override("font_size", floor_size)
		label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		label.clip_text = true


func show_stage(stage: int) -> void:
	show_text(Locale.tr_key(KEY_STAGE, {"stage": stage}))


## «{Герой} откроет на ур. {N}».
func show_hero_level(hero_name: String, level: int) -> void:
	show_text(Locale.tr_key(KEY_HERO, {"hero": hero_name, "level": level}))


func show_after_first_return() -> void:
	show_text(Locale.tr_key(KEY_AFTER_RETURN))


func show_soon() -> void:
	show_text(Locale.tr_key(KEY_SOON))


func hide_hint() -> void:
	_hold = null
	_fade_to(0.0)


func get_text() -> String:
	return _text


func is_showing() -> bool:
	return visible and modulate.a > 0.0 and _hold != null


## Низ плашки на 8 pt выше `surface_top_y` (верхний край самой высокой открытой поверхности), центр по `center_x`.
## Координаты в системе родителя. Плашка не выходит за ширину родителя.
func place_above(surface_top_y: float, center_x: float) -> void:
	_place(Vector2(center_x, surface_top_y - GAP_PT * _units() - size.y))


## Плашка под стягом экрана во всю высоту: верх на 8 pt ниже `banner_bottom_y`.
func place_below(banner_bottom_y: float, center_x: float) -> void:
	_place(Vector2(center_x, banner_bottom_y + GAP_PT * _units()))


## Плашка рядом со столбцом значков (R4): левый край на `left_x`, низ на `bottom_y`.
func place_left_aligned(left_x: float, bottom_y: float) -> void:
	position = Vector2(left_x, bottom_y - size.y)
	_clamp()


func _place(point: Vector2) -> void:
	position = Vector2(roundf(point.x - size.x * 0.5), roundf(point.y))
	_clamp()


func _clamp() -> void:
	var parent := get_parent_control()
	if parent == null:
		return
	position.x = clampf(position.x, 0.0, maxf(0.0, parent.size.x - size.x))
	position.y = maxf(0.0, position.y)


func _units() -> float:
	return float(Builder.UNITS_PER_PT)


func _restart_timer() -> void:
	_hold = get_tree().create_timer(HOLD_SECONDS)
	var mine := _hold
	mine.timeout.connect(func() -> void:
		if _hold == mine:
			hide_hint())


func _fade_to(alpha: float) -> void:
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(self, "modulate:a", alpha, FADE_SECONDS)
	if alpha <= 0.0:
		_tween.tween_callback(func() -> void:
			if _hold == null:
				visible = false
				hint_hidden.emit())
