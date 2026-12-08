extends Control
## Действующие умения вне панели (R4, F26): столбец значков 40 pt с кольцом остатка и временем 11 pt под ними.
## Первым внизу стоит то, что кончится раньше. Не помещаются все — последний значок «+N». Пока ничего не
## действует, узел пуст и скрыт. Нажатие просит открыть панель умений.

const Builder := preload("res://ui/theme/soulmarked_theme.gd")
const Locale := preload("res://core/locale.gd")
const SOCKET := preload("res://assets/ui/materials/stone_socket_2x.png")
const RingClock := preload("res://ui/kit/ring_clock.gd")

signal pressed

const ICON_PT := 40.0
const TIME_PT := 11.0
const TIME_HEIGHT_PT := 13.0
## Шаг по высоте: значок, время и зазор.
const STEP_PT := 52.0
const TOUCH_PT := 44.0
const RING_WIDTH_PT := 2.5

## Записи: {id, icon: Texture2D, remaining_s: int, duration_s: int}.
var _entries: Array[Dictionary] = []
var _slots := 4
var _language := "ru"
var _labels: Array[Label] = []
var _shown: Array[Dictionary] = []
var _extra := 0
## Часы колец по id умения: кольцо идёт плавно между целыми секундами сервера (Св-82).
var _clocks: Dictionary = {}
var horizontal := false:
	set(value):
		horizontal = value
		_refresh()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_PASS
	visible = false
	set_process(false)


func _units() -> float:
	return float(Builder.UNITS_PER_PT)


## Сколько значков помещается в `height_pt` (включая значок «+N»).
static func slots_for(height_pt: float) -> int:
	return maxi(0, floori(height_pt / STEP_PT))


## Сколько значков помещается в строку шириной `width_pt`.
static func slots_across(width_pt: float) -> int:
	return maxi(0, floori(width_pt / TOUCH_PT))


func set_language(code: String) -> void:
	_language = "en" if code.to_lower() == "en" else "ru"
	_refresh()


## Записи в любом порядке; узел сам ставит ближайшие к окончанию первыми.
func set_entries(entries: Array[Dictionary]) -> void:
	_entries = entries.duplicate()
	_entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a.get("remaining_s", 0)) < int(b.get("remaining_s", 0)))
	var now := Time.get_ticks_msec()
	var seen := {}
	for entry: Dictionary in _entries:
		var key := str(entry.get("id", ""))
		var duration := maxf(1.0, float(entry.get("duration_s", 1)))
		if not _clocks.has(key):
			_clocks[key] = RingClock.new()
		_clocks[key].set_target(clampf(float(entry.get("remaining_s", 0)) / duration, 0.0, 1.0), -1.0 / duration, now)
		seen[key] = true
	for key: String in _clocks.keys():
		if not seen.has(key):
			_clocks.erase(key)
	_refresh()


func set_slots(count: int) -> void:
	_slots = maxi(0, count)
	_refresh()


func entry_count() -> int:
	return _entries.size()


## Значки, показанные сейчас (без «+N»), по порядку снизу вверх.
func shown_entries() -> Array[Dictionary]:
	return _shown


## Сколько действующих умений не поместилось и свёрнуто в «+N».
func extra_count() -> int:
	return _extra


## Высота столбца в pt по числу показанных мест.
func height_pt() -> float:
	return extent_pt().y


## Размер узла в pt: столбец 44 × (52 на место) или строка (44 на место) × 53.
func extent_pt() -> Vector2:
	var places := _shown.size() + (1 if _extra > 0 else 0)
	if horizontal:
		return Vector2(TOUCH_PT * places, ICON_PT + TIME_HEIGHT_PT)
	return Vector2(TOUCH_PT, STEP_PT * places)


static func format_time(seconds: int) -> String:
	if seconds >= 3600:
		return "%d:%02d:%02d" % [floori(seconds / 3600.0), floori((seconds % 3600) / 60.0), seconds % 60]
	return "%d:%02d" % [floori(seconds / 60.0), seconds % 60]


func _refresh() -> void:
	if not is_node_ready():
		return
	_shown.clear()
	_extra = 0
	if _entries.size() <= _slots:
		_shown = _entries.duplicate()
	elif _slots >= 1:
		_shown = _entries.slice(0, _slots - 1)
		_extra = _entries.size() - _shown.size()
	visible = not _shown.is_empty() or _extra > 0
	set_process(visible)
	var units := _units()
	custom_minimum_size = extent_pt() * units
	size = custom_minimum_size
	while _labels.size() < _shown.size():
		var label := Label.new()
		label.theme_type_variation = &"SkillSealTime"
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		add_child(label)
		_labels.append(label)
	for index in _labels.size():
		var label := _labels[index]
		label.visible = index < _shown.size()
		if not label.visible:
			continue
		label.language = _language
		label.text = format_time(int(_shown[index].get("remaining_s", 0)))
		label.add_theme_font_size_override("font_size", roundi(TIME_PT * units * Builder.preview_text_scale()))
		var rect := chip_rect(index)
		label.position = Vector2(rect.position.x - 4.0 * units, rect.end.y) * 1.0
		label.size = Vector2(rect.size.x + 8.0 * units, TIME_HEIGHT_PT * units)
	queue_redraw()


## Рисунок значка с номером `index` снизу, в локальных единицах узла. Первый стоит внизу столбца.
func chip_rect(index: int) -> Rect2:
	var units := _units()
	var total := _shown.size() + (1 if _extra > 0 else 0)
	var side := ICON_PT * units
	if horizontal:
		# Первым справа стоит то, что кончится раньше.
		return Rect2(Vector2((total - 1 - index) * TOUCH_PT * units + (TOUCH_PT * units - side) * 0.5, 0.0), Vector2.ONE * side)
	var slot_from_top := total - 1 - index
	return Rect2(Vector2((TOUCH_PT * units - side) * 0.5, slot_from_top * STEP_PT * units), Vector2.ONE * side)


func _draw() -> void:
	var units := _units()
	var gold := get_theme_color("accent_gold", Builder.TOKEN_TYPE)
	var dim := get_theme_color("surface_2", Builder.TOKEN_TYPE)
	for index in _shown.size():
		var entry := _shown[index]
		var rect := chip_rect(index)
		draw_texture_rect(SOCKET, rect, false)
		var icon := entry.get("icon") as Texture2D
		if icon != null:
			var inner := rect.grow(-rect.size.x * 0.21)
			draw_texture_rect(icon, inner, false)
		var duration := maxf(1.0, float(entry.get("duration_s", 1)))
		var clock: RingClock = _clocks.get(str(entry.get("id", "")))
		var fraction := clock.at(Time.get_ticks_msec()) if clock != null and clock.is_running() \
			else clampf(float(entry.get("remaining_s", 0)) / duration, 0.0, 1.0)
		var center := rect.get_center()
		var radius := rect.size.x * 0.5 - RING_WIDTH_PT * units * 0.5
		draw_arc(center, radius, 0.0, TAU, 48, dim, RING_WIDTH_PT * units, true)
		if fraction > 0.0:
			draw_arc(center, radius, -PI * 0.5, -PI * 0.5 + TAU * fraction, 48, gold, RING_WIDTH_PT * units, true)
	if _extra > 0:
		var rect := chip_rect(_shown.size())
		draw_texture_rect(SOCKET, rect, false)
		var font := get_theme_default_font()
		var font_size := roundi(14.0 * units * Builder.preview_text_scale())
		var text := "+%d" % _extra
		var extent := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
		draw_string(font, rect.get_center() + Vector2(-extent.x * 0.5, extent.y * 0.3), text,
			HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, get_theme_color("text_primary", Builder.TOKEN_TYPE))


func _process(_delta: float) -> void:
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	var released: bool = (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed) \
		or (event is InputEventScreenTouch and not event.pressed)
	if released:
		pressed.emit()
		accept_event()
