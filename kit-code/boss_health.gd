extends Container

const Locale = preload("res://core/locale.gd")
const Parts = preload("res://ui/kit/bar_parts.gd")
const Health = preload("res://ui/kit/health_bar.gd")
const UNIT := Parts.UNIT
const ARMOR_HEIGHT := Health.BAR_HEIGHT * 28.0 / 31.0
const TIMER_HEIGHT := Health.BAR_HEIGHT * 27.0 / 31.0
const TRACK_HEIGHT_RATIO := 31.0 / 50.0
const Ink = preload("res://ui/kit/kit_ink.gd")
## Значки брони и времени стоят одним столбцом в левом торце полос, как на indicators.webp; полосы одной ширины,
## заливки держатся левым краем у значка и убывают справа налево к нему (решение владельца 30.11.2026).
const ICON_HEIGHT_RATIO := 0.86
## Медальон великого босса слева от стопки полос и заходит на их левые торцы (indicators.webp, «Великий босс»).
const MEDALLION_WIDTH_RATIO := 0.24
const MEDALLION_OVERLAP := 0.28
const MEDALLION_OUTSET := 0.3
const MEDALLION_PATH := "res://assets/ui/icons/great_boss_medallion_2x.png"
const MEDALLION_FRAME := preload("res://assets/ui/materials/medallion_2x.png")
const SKULL := preload("res://assets/ui/icons/stage_skull.png")

var _state := &"normal"
var _fraction := 0.0
var _value_text := ""
var _armor_fraction := 0.0
var _armor_text := ""
var _armor_present := false
var _timer_fraction := 0.0
var _seconds := 0
var _timer_present := false
var _great := false
var _text_visible := true
var _language := "ru"
var _language_explicit := false
var _health_icon: Texture2D
static var _medallion: Texture2D

@onready var _health: Health = $enemy_health
@onready var _armor: Panel = $armor
@onready var _armor_clip: Control = $armor/FillClip
@onready var _armor_fill: Panel = $armor/FillClip/Fill
@onready var _armor_text_label: Label = $armor/Value
@onready var _shield: TextureRect = $armor/Shield
@onready var _timer: Panel = $timer
@onready var _timer_clip: Control = $timer/FillClip
@onready var _timer_fill: Panel = $timer/FillClip/Fill
@onready var _hourglass: TextureRect = $timer/Hourglass
@onready var _timer_text: Label = $timer/Value
@onready var _skull: TextureRect = $Skull
@onready var _skull_fallback: TextureRect = $Skull/Fallback
@onready var _heart: TextureRect = $HealthIcon


func _enter_tree() -> void:
	Locale.bind_language(self, _on_language_changed, false)
	if not _language_explicit:
		var active := Locale.get_language()
		if _language != active:
			_language = active
			if is_node_ready():
				_refresh()


func _exit_tree() -> void:
	Locale.unbind_language(self, _on_language_changed)


func _on_language_changed(code: String) -> void:
	_language = "en" if code.to_lower() == "en" else "ru"
	_language_explicit = false
	if is_node_ready():
		_refresh()


func _active_language() -> String:
	return _language if _language_explicit else Locale.get_language()


func _ready() -> void:
	_armor.add_theme_stylebox_override(&"panel", get_theme_stylebox(&"background", &"BossHealthBar"))
	_armor_fill.add_theme_stylebox_override(&"panel", get_theme_stylebox(&"armor_fill", &"BossHealthBar"))
	_timer_fill.add_theme_stylebox_override(&"panel", get_theme_stylebox(&"timer_fill", &"BossHealthBar"))
	resized.connect(_layout_parts)
	_skull.texture = great_boss_medallion()
	# Пока рисунка медальона нет, череп этапа стоит в медальоне кита.
	_skull_fallback.visible = _skull.texture == MEDALLION_FRAME
	_refresh()


static func great_boss_medallion() -> Texture2D:
	if _medallion == null:
		_medallion = Ink.texture_or(MEDALLION_PATH, MEDALLION_FRAME.resource_path)
	return _medallion


func get_states() -> PackedStringArray:
	return PackedStringArray(Health.STATES)


func get_state() -> StringName:
	return _state


func set_state(value: StringName) -> bool:
	if String(value) not in Health.STATES:
		return false
	_state = value
	_refresh()
	return true


func set_fraction(value: float) -> void:
	_fraction = clampf(value, 0.0, 1.0)
	_refresh()


func set_value_text(text: String) -> void:
	_value_text = text
	_refresh()


func set_armor(fraction: float, text: String, present: bool) -> void:
	_armor_fraction = clampf(fraction, 0.0, 1.0)
	_armor_text = text
	_armor_present = present
	_refresh()


func set_timer(seconds: int, fraction: float, present: bool) -> void:
	_seconds = maxi(0, seconds)
	_timer_fraction = clampf(fraction, 0.0, 1.0)
	_timer_present = present
	_refresh()


func set_great(value: bool) -> void:
	_great = value
	_refresh()


## Значок в столбце у полосы здоровья (сердце), если он есть в наборе; иначе место пустое.
func set_health_icon(texture: Texture2D) -> void:
	_health_icon = texture
	_refresh()


func set_text_visible(value: bool) -> void:
	_text_visible = value
	_refresh()


func set_language(code: String) -> void:
	_language = "en" if code.to_lower() == "en" else "ru"
	_language_explicit = true
	_refresh()


func _get_minimum_size() -> Vector2:
	var gap := get_theme_constant(&"small_gap", &"KitTokens")
	var height := Health.BAR_HEIGHT
	if _armor_present:
		height += gap + ARMOR_HEIGHT
	if _timer_present:
		height += gap + TIMER_HEIGHT
	if not is_node_ready():
		return Vector2(0, height)
	var text_width := maxf(_armor_text_label.get_minimum_size().x if _armor_present else 0.0,
		_timer_text.get_minimum_size().x if _timer_present else 0.0)
	var width := _bars_left(height) + 2.0 * (_icon_column() + Health.TRACK_INSET) + text_width
	if _great:
		var side := _medallion_side(height)
		width += maxf(0.0, _medallion_left(side) + _medallion_right(side))
	return Vector2(width, height)


func _stack_height() -> float:
	var gap := get_theme_constant(&"small_gap", &"KitTokens")
	return Health.BAR_HEIGHT + (gap + ARMOR_HEIGHT if _armor_present else 0.0) + (gap + TIMER_HEIGHT if _timer_present else 0.0)


func _medallion_side(stack_height: float) -> float:
	var gap := get_theme_constant(&"small_gap", &"KitTokens")
	var limit := size.x * MEDALLION_WIDTH_RATIO if size.x > 0.0 else INF
	return minf(stack_height + 2.0 * gap, limit)


## Полосы великого босса той же ширины и на том же месте, что у босса этапа (разбор 01.12.2026):
## медальон лежит поверх их левого конца, а не сдвигает их вправо.
func _bars_left(_stack_height: float) -> float:
	return 0.0


## Левый край квадрата медальона: видимый рисунок выступает влево за полосы на MEDALLION_OUTSET своей ширины.
func _medallion_left(side: float) -> float:
	return roundf(-side * (0.5 - 0.5 * _medallion_aspect()) - side * _medallion_aspect() * MEDALLION_OUTSET)


func _medallion_aspect() -> float:
	var texture := _skull.texture
	if texture == null or texture.get_height() <= 0:
		return 1.0
	return minf(1.0, float(texture.get_width()) / texture.get_height())


## Ширина столбца значков: самый широкий из щита, часов и сердца при высоте полосы брони.
func _icon_column() -> float:
	var width := 0.0
	var height := ARMOR_HEIGHT * ICON_HEIGHT_RATIO
	for icon: TextureRect in [_shield, _hourglass, _heart]:
		if icon.texture != null:
			width = maxf(width, height * icon.texture.get_width() / icon.texture.get_height())
	return ceilf(width)


func _refresh() -> void:
	if not is_node_ready():
		return
	_language = _active_language()
	_health.set_state(_state)
	_health.set_fraction(_fraction)
	_health.set_value_text(_value_text)
	_health.set_language(_language)
	_health.set_text_visible(_text_visible)
	_armor.visible = _armor_present
	_skull.visible = _great
	_heart.texture = _health_icon
	_heart.visible = _health_icon != null
	_timer.visible = _timer_present
	_armor_text_label.language = _language
	_armor_text_label.text = _armor_text
	_armor_text_label.visible = _state == &"normal" and not _armor_text.is_empty()
	_armor_text_label.modulate.a = float(_text_visible)
	_timer_text.language = _language
	_timer_text.text = Locale.tr_for(_language, "kit.boss_health.timer", {"seconds": _seconds})
	_timer_text.visible = _timer_present and _state == &"normal"
	_timer_text.modulate.a = float(_text_visible)
	update_minimum_size()
	_layout_parts()


func _layout_parts() -> void:
	var gap := get_theme_constant(&"small_gap", &"KitTokens")
	var stack_height := _stack_height()
	var left := _bars_left(stack_height)
	var bar_width := maxf(0.0, size.x - left)
	var armor_y := Health.BAR_HEIGHT + gap
	var timer_y := armor_y + (ARMOR_HEIGHT + gap if _armor_present else 0.0)
	Parts.place(_health, left, 0, bar_width, Health.BAR_HEIGHT)
	Parts.place(_armor, left, armor_y, bar_width, ARMOR_HEIGHT)
	Parts.place(_timer, left, timer_y, bar_width, TIMER_HEIGHT)
	# Медальон внутри прямоугольника компонента: группа не выходит за правый край колонки боя.
	var side := _medallion_side(stack_height)
	Parts.place(_skull, _medallion_left(side), floorf((stack_height - side) * 0.5), side, side)
	var skull_height := side * 0.56
	var skull_width := skull_height * SKULL.get_width() / SKULL.get_height()
	Parts.place(_skull_fallback, (side - skull_width) * 0.5, (side - skull_height) * 0.5, skull_width, skull_height)
	var column := _icon_column()
	var icon_left := Health.TRACK_INSET * 0.5
	if _great:
		# Медальон накрывает левые торцы полос, а столбец значков стоит сразу за его правым краем:
		# щит и часы не заходят на рисунок (indicators.webp, «Великий босс»).
		icon_left = maxf(icon_left, _medallion_left(side) + _medallion_right(side) - left + gap * 0.5)
	if _heart.visible:
		_place_icon(_heart, Vector2(left + icon_left, 0), column, Health.BAR_HEIGHT)
	var normal := _state == &"normal"
	_layout_track(_armor_clip, _armor_fill, _shield, _armor_text_label, _armor.size, icon_left, column,
		_armor_fraction if normal else 0.0)
	_layout_track(_timer_clip, _timer_fill, _hourglass, _timer_text, _timer.size, icon_left, column,
		_timer_fraction if normal else 0.0)


## Правый край видимого рисунка медальона: он вписан в квадрат side по высоте и стоит по центру.
func _medallion_right(side: float) -> float:
	var texture := _skull.texture
	var aspect := 1.0
	if texture != null and texture.get_height() > 0:
		aspect = minf(1.0, float(texture.get_width()) / texture.get_height())
	return ceilf(side * (0.5 + 0.5 * aspect))


func _place_icon(icon: TextureRect, origin: Vector2, column: float, track_height: float) -> void:
	var height := ARMOR_HEIGHT * ICON_HEIGHT_RATIO
	var width := height * icon.texture.get_width() / icon.texture.get_height()
	Parts.place(icon, origin.x + floorf((column - width) * 0.5), origin.y + floorf((track_height - height) * 0.5), width, height)


func _layout_track(clip: Control, fill: Panel, icon: TextureRect, label: Label,
		track_size: Vector2, icon_left: float, column: float, fraction: float) -> void:
	var inset := Health.TRACK_INSET
	var fill_height := track_size.y * TRACK_HEIGHT_RATIO
	_place_icon(icon, Vector2(icon_left, 0), column, track_size.y)
	var fill_left := icon_left + column + inset * 0.5
	var area := Rect2(fill_left, (track_size.y - fill_height) * 0.5,
		maxf(0.0, track_size.x - fill_left - inset), fill_height)
	# Заливка держится левым краем у значка (bar_parts.place_fill) и убывает справа налево.
	Parts.place_fill(clip, fill, area, fraction)
	# Числа всех полос стоят на одной оси — середине полосы, но не заходят на значок.
	var half_text := ceilf(label.get_minimum_size().x * 0.5)
	Parts.center_label(label, maxf(track_size.x * 0.5, fill_left + half_text), track_size.y * 0.5)
