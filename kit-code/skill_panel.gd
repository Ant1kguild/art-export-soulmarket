extends Control

signal skill_pressed(id: StringName)
signal skill_long_pressed(id: StringName)
## Закрытое умение или «Возвращение»: описание, порог, «Глубина» и сброс перезарядок — в w.active_skills.
signal details_requested(id: StringName)
signal expanded_changed(expanded: bool)

const Builder = preload("res://ui/theme/soulmarked_theme.gd")
const Frame := preload("res://ui/kit/window_frame.gd")
const Locale = preload("res://core/locale.gd")
const DeviceSettings = preload("res://core/device_settings.gd")
const Cell = preload("res://ui/kit/skill_panel_cell.gd")
const CellScene := preload("res://ui/kit/skill_panel_cell.tscn")
const SkillTip := preload("res://ui/kit/skill_tip.gd")
const COLUMNS := 5
## Девять умений рядами 5 + 4, «Возвращение» с панели убрано (Св-105); второй ряд сдвинут на полшага.
const CELL_COUNT := 9
const READY_STATES := [&"normal", &"hover", &"pressed", &"focus"]
const PANEL_HEIGHT_PT := 226
const PAD_PT := 8
## Нижняя часть стяга внутри панели и просвет до печатей.
const TITLE_PT := 30
const CAPTION_PT := 12
const CAPTION_HEIGHT_PT := 30
const ROW_GAP_PT := 4
const BOTTOM_PT := 92
const TABS_PT := 80
const SEAL_BOTTOM_PT := 116
const LONG_PRESS_DRAG_SLOP_PT := 8
## Печать боя стоит под последним местом панели: второе касание подряд не должно открыть окно.
const OPEN_GUARD_SEC := 0.3

@export var expanded := false:
	set = set_expanded

var _cells: Array[Cell] = []
var _captions: Array[Label] = []
var _skills: Array[Dictionary] = []
var _state_overrides: Dictionary[int, StringName] = {}
var _language := "ru"
var _language_explicit := false
var _cooldown_progress := 0.0
var _touch_index := -1
var _touch_start := Vector2.ZERO
var _mouse_active := false
var _mouse_start := Vector2.ZERO
var _swiping := false
var _long_press_opened := false
var _open_guard: SceneTreeTimer
## Колонка сцены (R3): панель стоит по её центру, а не по центру всего экрана, чтобы не уходить под
## открытую панель вкладки. Нулевая ширина — колонка во весь узел.
var _column_left := 0.0
var _column_width := 0.0

@onready var _drawer: Panel = $Drawer
@onready var _window: Control = $Drawer/Window
@onready var _grid: Control = $Drawer/Grid
@onready var _seal: Control = $SkillSeal


func _enter_tree() -> void:
	DeviceSettings.shared().changed.connect(_on_device_settings_changed)
	Locale.bind_language(self, _on_language_changed, false)
	if not _language_explicit:
		var active := Locale.get_language()
		if _language != active:
			_language = active
			if is_node_ready():
				_show_skills()


func _exit_tree() -> void:
	DeviceSettings.shared().changed.disconnect(_on_device_settings_changed)
	Locale.unbind_language(self, _on_language_changed)


func _on_device_settings_changed(_settings: Dictionary) -> void:
	if is_node_ready():
		_layout()


func _on_language_changed(code: String) -> void:
	_language = "en" if code.to_lower() == "en" else "ru"
	_language_explicit = false
	if is_node_ready():
		_show_skills()


func _active_language() -> String:
	return _language if _language_explicit else Locale.get_language()


func _ready() -> void:
	resized.connect(_layout)
	_seal.pressed.connect(set_expanded.bind(true))
	_seal.long_pressed.connect(func() -> void: _on_skill_long_pressed(&""))
	_window.close_requested.connect(set_expanded.bind(false))
	for index in CELL_COUNT:
		var cell := CellScene.instantiate() as Cell
		cell.name = "Cell%02d" % (index + 1)
		_grid.add_child(cell)
		_cells.append(cell)
		cell.skill_requested.connect(_request_skill)
		cell.details_requested.connect(_request_details)
		cell.long_pressed.connect(_on_skill_long_pressed)
		var caption := Label.new()
		caption.name = "Caption%02d" % (index + 1)
		caption.theme_type_variation = &"LabelSmall"
		caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
		caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		caption.autowrap_mode = TextServer.AUTOWRAP_WORD
		caption.max_lines_visible = 2
		caption.add_theme_constant_override("line_spacing", -2 * Builder.UNITS_PER_PT)
		_grid.add_child(caption)
		_captions.append(caption)
	_show_position()
	_layout()
	_show_skills()


func set_expanded(value: bool) -> void:
	if expanded == value:
		return
	expanded = value
	var tree := Engine.get_main_loop() as SceneTree
	if tree:
		_open_guard = tree.create_timer(OPEN_GUARD_SEC, true, false, true)
	if is_node_ready():
		_show_position()
	expanded_changed.emit(expanded)


func set_language(language: String) -> void:
	_language = "en" if language.to_lower() == "en" else "ru"
	_language_explicit = true
	if is_node_ready():
		_show_skills()


## Данные открытых навыков. Остальные умения каталога панель показывает закрытыми (GDD 12 П-1).
## Место умения постоянное: после применения соседи не сдвигаются под палец (П-5).
func set_skills(skills: Array[Dictionary]) -> void:
	_skills.clear()
	_state_overrides.clear()
	var opened := {}
	for skill: Dictionary in skills:
		opened[String(skill.get("id", ""))] = skill
	for id: String in panel_ids():
		if opened.has(id):
			var entry: Dictionary = opened[id].duplicate()
			entry["state"] = entry.get("state", &"normal")
			_skills.append(entry)
		else:
			_skills.append({"id": StringName(id), "state": &"locked",
				"icon": load("res://assets/ui/icons/skill_%s.png" % id)})
	if _skills.size() > CELL_COUNT:
		_skills.resize(CELL_COUNT)
	if is_node_ready():
		_show_skills()


## Умения панели по порядку каталога: все, кроме «Возвращения» — его вызывает кнопка на сцене.
static func panel_ids() -> Array[String]:
	var ids: Array[String] = []
	for id: String in SkillTip.skill_ids():
		if id != "return":
			ids.append(id)
	return ids


## Кольцо печати боя: доля ближайшей перезарядки. Остаток каждого умения — на его печати.
func set_cooldown_progress(progress: float) -> void:
	_cooldown_progress = clampf(progress, 0.0, 1.0)
	if is_node_ready():
		_seal.set_cooldown_progress(_cooldown_progress)


static func format_countdown(seconds: int) -> String:
	return "%02d:%02d" % [floori(seconds / 60.0), seconds % 60]


static func format_cell_countdown(seconds: int, language: String) -> String:
	if seconds >= 3600:
		return Locale.tr_for(language, "kit.time.hours_short", {"value": ceili(seconds / 3600.0)})
	if seconds >= 60:
		return Locale.tr_for(language, "kit.time.minutes_short", {"value": floori(seconds / 60.0)})
	return Locale.tr_for(language, "kit.time.seconds_short", {"value": seconds})


func get_states() -> PackedStringArray:
	return PackedStringArray(Cell.STATES)


func get_state(index := 0) -> StringName:
	if index < 0 or index >= CELL_COUNT:
		return &""
	return _state_overrides.get(index, _skills[index].state if index < _skills.size() else &"empty")


func set_state(state: StringName, index := 0) -> bool:
	if index < 0 or index >= CELL_COUNT or state not in Cell.STATES:
		return false
	_state_overrides[index] = state
	if is_node_ready():
		_show_skills()
	return true


func _show_skills() -> void:
	_language = _active_language()
	var ready_count := 0
	for index in _cells.size():
		var cell := _cells[index]
		var data := _skills[index] if index < _skills.size() else {}
		var id := String(data.get("id", ""))
		var state := get_state(index)
		var locked := state == &"locked"
		var about := SkillTip.describe(id, _language, -1, -1, locked)
		if not about.is_empty():
			data = data.merged({_language: about.name}, true)
		cell.set_skill(data, _language)
		if cell.get_state() != state:
			cell.set_state(state)
		cell.visible = not data.is_empty() and state != &"empty"
		if cell.visible and state in READY_STATES:
			ready_count += 1
		var caption := _captions[index]
		caption.visible = cell.visible
		caption.language = _language
		caption.text = about.get("unlock_short", "") if locked else data.get(_language, id)
		caption.add_theme_color_override("font_color",
				get_theme_color("text_secondary" if locked else "text_primary", Builder.TOKEN_TYPE))
		if cell.visible:
			cell.accessibility_description = about.get("unlock", "") if locked else cell.accessibility_description
	_seal.set_count(ready_count)
	_seal.set_state(&"calm" if ready_count > 0 else &"none_ready")
	_seal.set_cooldown_progress(_cooldown_progress)
	var title := Locale.tr_for(_language, "kit.skill_panel.skills")
	_window.set_title(title)
	_seal.get_node("HitTarget").accessibility_name = title
	_layout_drawer()


## Отступ нижнего ряда. В широком окне вкладки стоят сбоку, и место под ними ряду не нужно.
static func bottom_pt(canvas: Vector2, above_tabs: int) -> float:
	return float(above_tabs - TABS_PT) if canvas.x > canvas.y else float(above_tabs)


func _layout() -> void:
	_layout_drawer()
	var units := Builder.UNITS_PER_PT
	_seal.position = Vector2(size.x - get_theme_constant("padding_x", Builder.TOKEN_TYPE) - _seal.size.x,
			size.y - bottom_pt(size, SEAL_BOTTOM_PT) * units - _seal.size.y).round()


## Колонка сцены в единицах узла: левый край и ширина.
func set_column(left: float, width: float) -> void:
	if is_equal_approx(left, _column_left) and is_equal_approx(width, _column_width):
		return
	_column_left = left
	_column_width = width
	if is_node_ready():
		_layout_drawer()


## Ширина панели в pt для колонки `column_pt`: та же рама, что у окон.
static func drawer_width_pt(column_pt: float) -> float:
	return Frame.width_pt(column_pt)


func _layout_drawer() -> void:
	var units := Builder.UNITS_PER_PT
	var column_left := _column_left if _column_width > 0.0 else 0.0
	var column_width := _column_width if _column_width > 0.0 else size.x
	var width := drawer_width_pt(column_width / units) * units
	_drawer.size = Vector2(width, PANEL_HEIGHT_PT * units)
	_drawer.position = Vector2(column_left + (column_width - width) * 0.5, size.y - bottom_pt(size, BOTTOM_PT) * units - _drawer.size.y).round()
	_grid.position = Vector2(PAD_PT * 0.5, PAD_PT * 0.5 + TITLE_PT) * units
	_grid.size = Vector2(width - PAD_PT * units, 2 * (Cell.SIDE_PT + CAPTION_HEIGHT_PT + ROW_GAP_PT) * units)
	var slot := Vector2(_grid.size.x / COLUMNS, (Cell.SIDE_PT + CAPTION_HEIGHT_PT + ROW_GAP_PT) * units)
	for index in _cells.size():
		var corner := Vector2(index % COLUMNS, floori(index / float(COLUMNS))) * slot
		if index >= COLUMNS:
			corner.x += slot.x * 0.5
		# Печати разного размера стоят на одной линии: центр общий, подпись на своём месте.
		_cells[index].size = Vector2.ONE * Cell.SIDE_PT * units
		_cells[index].position = (corner + Vector2((slot.x - _cells[index].size.x) * 0.5, 0)).round()
		_place_caption(_captions[index], Rect2(corner + Vector2(0, Cell.SIDE_PT * units),
				Vector2(slot.x, CAPTION_HEIGHT_PT * units)))


## Слово длиннее слота уменьшает кегль, а не ширину места.
func _place_caption(caption: Label, rect: Rect2) -> void:
	var font := caption.get_theme_font("font")
	var font_size := roundi(CAPTION_PT * Builder.UNITS_PER_PT * Builder.preview_text_scale())
	var widest := 0.0
	for word: String in caption.text.replace("\n", " ").split(" ", false):
		widest = maxf(widest, font.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x)
	if widest > rect.size.x:
		font_size = floori(font_size * rect.size.x / widest)
	caption.add_theme_font_size_override("font_size", font_size)
	caption.position = rect.position.round()
	caption.size = rect.size


func _show_position() -> void:
	_drawer.visible = expanded
	_seal.visible = not expanded


func _request_skill(id: StringName) -> void:
	if not _swiping and not _long_press_opened:
		skill_pressed.emit(id)


func _request_details(id: StringName) -> void:
	if not _swiping and not _long_press_opened and (_open_guard == null or _open_guard.time_left <= 0.0):
		details_requested.emit(id)


func _on_skill_long_pressed(id: StringName) -> void:
	if _swiping:
		return
	_long_press_opened = true
	_cancel_long_presses()
	skill_long_pressed.emit(id)


func _cancel_long_presses(suppress := true) -> void:
	for cell: Cell in _cells:
		cell.cancel_long_press(suppress)
	_seal.cancel_long_press(suppress)


func _clear_long_press_flags() -> void:
	for cell: Cell in _cells:
		cell.clear_long_press_flags()
	_seal.clear_long_press_flags()


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	var area := _drawer if expanded else _seal
	if event is InputEventScreenTouch:
		if event.pressed and _touch_index == -1 and area.get_global_rect().has_point(event.position):
			_long_press_opened = false
			_touch_index = event.index
			_touch_start = event.position
		elif not event.pressed and event.index == _touch_index:
			_touch_index = -1
			_cancel_long_presses(false)
			# Сначала BaseButton обрабатывает отпускание с подавлением, затем жест полностью сбрасывается.
			call_deferred("_clear_long_press_flags")
			if _long_press_opened:
				_long_press_opened = false
				return
			var travel: Vector2 = event.position - _touch_start
			var threshold := get_theme_constant("touch_target", Builder.TOKEN_TYPE)
			if not event.canceled and absf(travel.y) >= threshold and absf(travel.y) > absf(travel.x):
				_swiping = true
				set_expanded(travel.y < 0.0)
				set_deferred("_swiping", false)
	elif event is InputEventScreenDrag and event.index == _touch_index:
		if event.position.distance_to(_touch_start) > LONG_PRESS_DRAG_SLOP_PT * Builder.UNITS_PER_PT:
			_cancel_long_presses()
	elif event is InputEventMouseMotion and _mouse_active \
			and (event.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
		if event.position.distance_to(_mouse_start) > LONG_PRESS_DRAG_SLOP_PT * Builder.UNITS_PER_PT:
			_cancel_long_presses()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_long_press_opened = false
			_mouse_active = area.get_global_rect().has_point(event.position)
			if _mouse_active:
				_mouse_start = event.position
		else:
			_mouse_active = false
			_cancel_long_presses(false)
			call_deferred("_clear_long_press_flags")
			if _long_press_opened:
				_long_press_opened = false
