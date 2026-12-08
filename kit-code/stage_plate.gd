extends TextureButton

const ThemeBuilder = preload("res://ui/theme/soulmarked_theme.gd")
const Locale = preload("res://core/locale.gd")
const DeviceSettings = preload("res://core/device_settings.gd")
## Вариант Г (решение владельца 05.12.2026): переключателя движения у плашки нет. Когда отряд стоит,
## дорожка кончается кнопкой «Вызвать» или «Вперёд», и нажатие на плашку возвращает ход.
const TICK = preload("res://assets/ui/icons/hud_stage_tick_2x.png")
const TRACK_TEXTURE = preload("res://assets/ui/materials/stage_track.png")
const MARKS := {
	&"limit": preload("res://assets/ui/icons/hud_limit_2x.png"),
	&"wall": preload("res://assets/ui/icons/hud_stage_wall_2x.png"),
	&"chest": preload("res://assets/ui/icons/mode_arena_chest.svg"),
}
const Ink = preload("res://ui/kit/kit_ink.gd")
const Cells = preload("res://ui/kit/stage_cells.gd")
const STATES := [&"normal", &"hover", &"pressed", &"focus", &"selected"]
## Слот плашки этапа — 180 pt во всех состояниях (battle-ux.html: stage w 180); содержимое по центру.
const SLOT_WIDTH_PT := 180
## Число не уже 60 % роли: пятизначный этап с дорожкой и черепом помещается в слот.
const MIN_NUMBER_RATIO := 0.6
const BOSS_KINDS := [&"none", &"stage", &"great"]
## Череп босса этапа и знак великого босса (рисунок Codex, пока его нет — тот же череп).
const STAGE_SKULL := preload("res://assets/ui/icons/stage_skull.png")
const GREAT_BOSS_PATH := "res://assets/ui/icons/great_boss_2x.png"
const SLOT_COUNT := 5
const WALL_SLOT_COUNT := 7

@export var boss_frame: StyleBoxTexture
## Ширина слота в pt; 0 — ширина по содержимому (прежнее поведение).
@export var slot_width_pt := SLOT_WIDTH_PT:
	set(value):
		slot_width_pt = maxi(0, value)
		if is_node_ready():
			_refresh()

var _state: StringName = &"normal"
var _held := false
var _stage := 124
var _language := "ru"
var _language_explicit := false
var _boss := false
var _boss_kind: StringName = &"none"
static var _great_icon: Texture2D
var _current_slot := 4
var _show_skull := true
var _mark_kind: StringName = &"none"
var _mark_slot := 0
var _mark_stage := 0
var _standalone_wall := false
var _frontier := 0
var _notches: Array[TextureRect] = []
# Засечки пути — наклонные колышки эталона вместо крестиков (рисунки Codex, второй разбор 29.11.2026).
const NOTCHES := {
	&"done": preload("res://assets/ui/icons/stage_notch_done_2x.png"),
	&"current": preload("res://assets/ui/icons/stage_notch_current_2x.png"),
	&"next": preload("res://assets/ui/icons/stage_notch_next_2x.png"),
}
var _fills: Array[TextureRect] = []
## Строка цели пути под плашкой (вариант Г): «Предел 100 · ещё N» до первого возвращения, затем стена
## прошлого пути. Цель достигнута — строки нет.
## Кнопка в конце дорожки, когда отряд стоит: none, boss («Вызвать»), advance («Вперёд»).
var _cross: AtlasTexture
var _link: AtlasTexture
## Клетки врагов этапа и босс отдельно (R13): включаются `set_enemies`, пока врагов больше нуля.
var _cells: Control
var _enemy_count := 0
var _enemies_done := 0
var _chest_at := 0
var _boss_target := 0
var _boss_target_kind: StringName = &"stage"
## Просвет между номером и дорожкой.
const CELLS_GAP_PT := 6.0

@onready var _surface: Panel = $Surface
@onready var _surface_height: float = _surface.offset_bottom - _surface.offset_top
@onready var _surface_top: float = _surface.offset_top
@onready var _row: HBoxContainer = $Surface/Content
@onready var _side: VBoxContainer = _row.get_node("Side")
@onready var _track: HBoxContainer = _side.get_node("Track")
@onready var _mode: Label = _side.get_node("Mode")
@onready var _mark: TextureRect = _track.get_node("Mark")
@onready var _gap := get_theme_constant("small_gap", ThemeBuilder.TOKEN_TYPE)


func _enter_tree() -> void:
	DeviceSettings.shared().changed.connect(_on_device_settings_changed)
	Locale.bind_language(self, _on_language_changed, false)
	if not _language_explicit:
		var active := Locale.get_language()
		if _language != active:
			_language = active
			if is_node_ready():
				_refresh()


func _exit_tree() -> void:
	DeviceSettings.shared().changed.disconnect(_on_device_settings_changed)
	Locale.unbind_language(self, _on_language_changed)


func _on_device_settings_changed(_settings: Dictionary) -> void:
	if is_node_ready():
		_refresh()


func _on_language_changed(code: String) -> void:
	_language = "en" if code.to_lower() == "en" else "ru"
	_language_explicit = false
	if is_node_ready():
		_refresh()


func _active_language() -> String:
	return _language if _language_explicit else Locale.get_language()


func _ready() -> void:
	# Нажатие на плашку приходит экрану: когда отряд стоит, оно возвращает ход, удержание ведёт на карту.
	# Вид «стоим» задаёт экран через set_state, а не само нажатие.
	focus_mode = Control.FOCUS_NONE
	_track.add_theme_constant_override("separation", 0)
	# Две строки по 14 pt («Стоять» и «фронтир N») стоят в плашке 36 pt: строки Label выше глифов,
	# поэтому шаг между ними отрицательный.
	_side.add_theme_constant_override("separation", -3 * ThemeBuilder.UNITS_PER_PT)
	_row.get_node("FarMark").add_theme_constant_override("separation", _gap / 2)
	_cross = _track_piece(Rect2(0, 0, 21, 29))
	_link = _track_piece(Rect2(25, 0, 5, 29))
	for i in WALL_SLOT_COUNT:
		var notch := TextureRect.new()
		notch.mouse_filter = Control.MOUSE_FILTER_IGNORE
		notch.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		notch.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		_track.add_child(notch)
		_notches.append(notch)
		var fill := TextureRect.new()
		fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		fill.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		fill.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		fill.texture = TICK
		notch.add_child(fill)
		fill.set_anchors_preset(Control.PRESET_CENTER)
		_fills.append(fill)
	_cells = Cells.new()
	_cells.name = "Cells"
	_cells.set_anchors_preset(Control.PRESET_FULL_RECT)
	_cells.visible = false
	_surface.add_child(_cells)
	_surface.resized.connect(func() -> void:
		if _cells.visible:
			_refresh())
	resized.connect(_place_stacked_track)
	_mark.reparent(_notches[0], false)
	_mark.set_anchors_preset(Control.PRESET_CENTER)
	_row.minimum_size_changed.connect(_sync_minimum)
	toggled.connect(func(_selected: bool) -> void: _input_rest())
	button_down.connect(_set_held.bind(true))
	button_up.connect(_set_held.bind(false))
	for event: Signal in [mouse_entered, mouse_exited, focus_entered, focus_exited]:
		event.connect(_input_rest, CONNECT_DEFERRED)
	_refresh()


func _track_piece(region: Rect2) -> AtlasTexture:
	var piece := AtlasTexture.new()
	piece.atlas = TRACK_TEXTURE
	piece.region = region
	piece.filter_clip = true
	return piece


func _get_minimum_size() -> Vector2:
	var target := float(get_theme_constant("touch_target", ThemeBuilder.TOKEN_TYPE))
	if slot_width_pt > 0:
		return Vector2(slot_width_pt * ThemeBuilder.UNITS_PER_PT, target)
	var width := target
	if _row:
		width = maxf(width, _content_width())
	return Vector2(width, target)


func _content_width() -> float:
	return _row.get_combined_minimum_size().x + _row.offset_left - _row.offset_right


func _sync_minimum() -> void:
	custom_minimum_size = _get_minimum_size()


func get_states() -> PackedStringArray:
	return PackedStringArray(STATES)


func get_state() -> StringName:
	return _state


func set_state(value: StringName) -> bool:
	if value not in STATES:
		return false
	set_pressed_no_signal(value == &"selected")
	_apply_state(value)
	return true


func _input_rest() -> void:
	if _held:
		_apply_state(&"pressed")
	elif is_hovered():
		_apply_state(&"hover")
	elif button_pressed:
		_apply_state(&"selected")
	else:
		_apply_state(&"focus" if has_focus(true) else &"normal")


func _set_held(value: bool) -> void:
	_held = value
	_input_rest()


func _apply_state(value: StringName) -> void:
	_state = value
	_refresh()


func set_language(code: String) -> void:
	_language = "en" if code.to_lower() == "en" else "ru"
	_language_explicit = true
	_refresh()


func set_stage(stage: int) -> void:
	_stage = stage
	_refresh()


## Совместимость: true — босс этапа, false — без босса.
func set_boss(value: bool) -> void:
	set_boss_kind(&"stage" if value else &"none")


## none — обычный этап, stage — босс этапа (череп), great — великий босс (свой знак, решение владельца 30.11.2026).
func set_boss_kind(kind: StringName) -> void:
	_boss_kind = kind if kind in BOSS_KINDS else &"none"
	_boss = _boss_kind != &"none"
	_refresh()


func get_boss_kind() -> StringName:
	return _boss_kind


static func great_boss_icon() -> Texture2D:
	if _great_icon == null:
		_great_icon = Ink.texture_or(GREAT_BOSS_PATH, STAGE_SKULL.resource_path)
	return _great_icon


## Дорожка пяти этапов (вариант Г). `count` — число врагов этапа из состава, `done` — убитые, `chest` —
## позиция сундука или 0. `boss_stage` — последний этап пятёрки, `kind` — stage, great, limit, wall или
## passed (пятёрка ниже фронтира, босса нет). Нулевое `count` возвращает прежний вид с насечками.
func set_enemies(count: int, done: int, chest: int, boss_stage: int, kind: StringName = &"stage") -> void:
	_enemy_count = maxi(0, count)
	_enemies_done = clampi(done, 0, _enemy_count)
	_chest_at = chest
	_boss_target = maxi(0, boss_stage)
	_boss_target_kind = kind
	_refresh()


func get_enemy_cells() -> Vector3i:
	return Vector3i(_enemy_count, _enemies_done, _chest_at)


func get_boss_target() -> int:
	return _boss_target


func get_boss_target_kind() -> StringName:
	return _boss_target_kind


## Клетки видны, когда есть враги этапа, нет босса и это не стена прошлого пути.
func cells_visible() -> bool:
	return _cells != null and _cells.visible


## Нулевой слот — все насечки пусты. -1 — вид переключателя без дорожки (ряд 8).
func set_track(current_slot: int, skull: bool) -> void:
	_current_slot = clampi(current_slot, -1, SLOT_COUNT)
	_show_skull = skull
	_refresh()


## Слоты дорожки нумеруются с 1. Отметка за дорожкой (слот 0) показывает этап справа.
func set_mark(kind: StringName, slot: int, stage: int, standalone_wall := true) -> void:
	_mark_kind = kind if MARKS.has(kind) else &"none"
	_mark_slot = clampi(slot, 0, SLOT_COUNT)
	_mark_stage = stage
	_standalone_wall = standalone_wall and _mark_kind == &"wall" and _mark_slot > 0
	_refresh()


func set_frontier(stage: int) -> void:
	_frontier = stage
	_refresh()


func _refresh() -> void:
	if not _row:
		return
	_language = _active_language()
	var type := &"DangerButton" if _boss else &"SecondaryButton"
	var surface := &"normal" if _state in [&"selected", &"focus"] else _state
	var style := boss_frame if _boss else get_theme_stylebox(surface, type)
	_surface.add_theme_stylebox_override("panel", style)
	$Surface/Focus.add_theme_stylebox_override("panel", get_theme_stylebox("focus", type))
	var focused := _state == &"focus" or has_focus(true)
	$Surface/Focus.visible = focused
	var shift := 2.0 * get_theme_constant("units_per_pt", ThemeBuilder.TOKEN_TYPE) if _state == &"pressed" else 0.0
	_surface.offset_top = _surface_top + shift
	_surface.offset_bottom = _surface.offset_top + _surface_height
	var switch_only := not _boss and _current_slot < 0
	var wall_only := not switch_only and not _boss and _standalone_wall
	var height := _surface_height
	_row.offset_left = roundf(height * 36.0 / 80.0)
	_row.offset_right = -roundf(height * 26.0 / 80.0)
	var number: Label = _row.get_node("Number")
	number.visible = not wall_only
	number.theme_type_variation = &"FrontierLabel" if switch_only else &"StageLabel"
	number.text = str(_stage)
	var skull := _row.get_node("Skull") as TextureRect
	skull.texture = great_boss_icon() if _boss_kind == &"great" else STAGE_SKULL
	skull.visible = not wall_only and (_boss or _show_skull)
	var skull_height := height * (60.0 / 84.0 if _boss else 38.0 / 80.0)
	skull.custom_minimum_size = Vector2(skull_height * skull.texture.get_size().aspect(), skull_height)
	# Плашка одинакова во всех состояниях (правило 13): «Стоять» не теснит номер и дорожку, а стоит
	# в подписи под плашкой вместе с фронтиром — «Стоять · фронтир 125» (разбор 01.12.2026).
	_mode.visible = false
	_mode.text = Locale.tr_for(_language, "kit.stage_plate.stay")
	var frontier := _side.get_node("Frontier") as Label
	frontier.visible = false
	var far := _row.get_node("FarMark") as HBoxContainer
	# На этапе босса отметки за дорожкой нет: она ужимала номер этапа (аудит 05.12.2026, п. 1–2).
	# Предел и стену за дорожкой называет строка цели под плашкой (Св-74, №2): вторая надпись «Предел 100»
	# в самой плашке не нужна и выталкивала число за край.
	far.visible = _mark_kind == &"chest" and _mark_slot == 0 and not _boss
	var compact := far.visible
	var separation := roundi(height * (21.0 / 93.0 if switch_only else 12.0 / 80.0))
	_row.add_theme_constant_override("separation", _gap / 2 if compact else separation)
	far.get_node("Icon").texture = MARKS.get(_mark_kind)
	far.get_node("Caption").text = str(_mark_stage) if _mark_stage > 0 else ""
	var ink := get_theme_color(ThemeBuilder.button_text_key(_state), type)
	for label: Label in [number, frontier, far.get_node("Caption"), _mode]:
		label.language = _language
		label.add_theme_color_override("font_color", ink)
	_stacked = false
	_update_track(wall_only)
	_stack_rows(_stacked, number, switch_only)
	_side.visible = _mode.visible or (_track.visible and _track.get_parent() == _side)
	_apply_cells(switch_only, wall_only, number, far, skull)
	_fit_number(number)
	_sync_minimum()
	if wall_only:
		accessibility_name = Locale.tr_for(_language, "kit.stage_plate.previous_path_wall")
	else:
		var parts: PackedStringArray = [Locale.tr_for(_language, "kit.stage_plate.stage", {"stage": _stage})]
		if _boss_kind == &"great":
			parts.append(Locale.tr_for(_language, "kit.stage_plate.great_boss"))
		elif _boss:
			parts.append(Locale.tr_for(_language, "kit.stage_plate.boss"))
		if _cells != null and _cells.visible:
			parts.append(Locale.tr_for(_language, "kit.stage_plate.enemies", {"done": _enemies_done, "count": _enemy_count}))
			if _boss_target > 0 and _boss_target_kind != &"passed":
				parts.append(Locale.tr_for(_language, "kit.stage_plate.boss_at", {"stage": _boss_target}))
		if _mark_kind == &"chest":
			parts.append(Locale.tr_for(_language, "kit.stage_plate.chest"))
		elif _mark_kind == &"limit":
			parts.append(Locale.tr_for(_language, "kit.stage_plate.limit", {"stage": _mark_stage}))
		elif _mark_kind == &"wall":
			parts.append(Locale.tr_for(_language, "return.hud.previous_wall", {"stage": _mark_stage}))
		accessibility_name = ", ".join(parts)


## Одна строка (вариант Г): номер этапа слева, справа дорожка пяти этапов со знаком босса или кнопкой.
func _apply_cells(switch_only: bool, wall_only: bool, number: Label, far: Control, skull: Control) -> void:
	var on := _enemy_count > 0 and not _boss and not switch_only and not wall_only
	_cells.visible = on
	_row.alignment = BoxContainer.ALIGNMENT_BEGIN if on else BoxContainer.ALIGNMENT_CENTER
	if not on:
		return
	var units := float(ThemeBuilder.UNITS_PER_PT)
	_track.visible = false
	skull.visible = false
	far.visible = false
	_side.visible = false
	_row.offset_top = 0.0
	_row.offset_bottom = 0.0
	_cells.font = number.get_theme_font("font")
	_cells.great_icon = great_boss_icon()
	_cells.left_edge = _row.offset_left + number.get_combined_minimum_size().x + CELLS_GAP_PT * units
	_cells.right_edge = _surface.size.x + _row.offset_right
	_cells.center_y = _surface_height * 0.5
	_cells.configure(_enemy_count, _enemies_done, _chest_at, _stage, _boss_target, _boss_target_kind, _language)


## Слот не расширяется: длинное число уменьшается, пока ряд не поместится между полями плашки.
func _fit_number(number: Label) -> void:
	number.remove_theme_font_size_override("font_size")
	if slot_width_pt <= 0 or not number.visible:
		return
	var slot := slot_width_pt * ThemeBuilder.UNITS_PER_PT
	var base := number.get_theme_font_size("font_size")
	var font_size := base
	var excess := _content_width() - slot
	var font := number.get_theme_font("font")
	while excess > 0.0 and font_size > roundi(base * MIN_NUMBER_RATIO):
		var before := font.get_string_size(number.text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
		font_size -= 1
		excess -= before - font.get_string_size(number.text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	if font_size != base:
		number.add_theme_font_size_override("font_size", font_size)


## «Стоять» с дорожкой (эталон boss_fail): верхняя строка «124 ‖ Стоять» одним кеглем, дорожка под всей
## группой; поля сверху и снизу не меньше STACK_PAD_PT внутри плашки 36 pt (разбор 01.12.2026).
const STACK_PAD_PT := 4.0
const STACK_GAP_PT := 1.0
## В две строки насечки и знак ‖ мельче: строка «124 ‖ Стоять» и дорожка помещаются с полями 4 pt.
const STACK_TRACK_SCALE := 0.55
var _stacked := false


func _stack_rows(stacked: bool, number: Label, switch_only: bool) -> void:
	var units := float(ThemeBuilder.UNITS_PER_PT)
	if stacked:
		if _track.get_parent() != _surface:
			_track.reparent(_surface, false)
		number.theme_type_variation = &"TabLabel"
		var track_height := _track.get_combined_minimum_size().y
		_row.offset_top = STACK_PAD_PT * units
		_row.offset_bottom = -(STACK_PAD_PT + STACK_GAP_PT) * units - track_height
	else:
		if _track.get_parent() != _side:
			_track.reparent(_side, false)
			_side.move_child(_track, 1)
		number.theme_type_variation = &"FrontierLabel" if switch_only else &"StageLabel"
		_row.offset_top = 0.0
		_row.offset_bottom = 0.0
	_place_stacked_track.call_deferred()


func _place_stacked_track() -> void:
	if _track.get_parent() != _surface:
		return
	var units := float(ThemeBuilder.UNITS_PER_PT)
	var extent := _track.get_combined_minimum_size()
	_track.size = extent
	_track.position = Vector2(roundf((_surface.size.x - extent.x) * 0.5),
		roundf(_surface_height - STACK_PAD_PT * units - extent.y))


func _update_track(wall_only: bool) -> void:
	var wall_on_track := _mark_kind == &"wall" and _mark_slot > 0 and not _standalone_wall
	_track.visible = (not _boss or wall_on_track) and _current_slot >= 0
	var has_mark := _mark_kind != &"none" and _mark_slot > 0
	_mark.visible = has_mark
	var slot_count := WALL_SLOT_COUNT if wall_only else SLOT_COUNT
	var cross_height := roundf(_surface_height * (29.0 / 79.0 if wall_only else 29.0 / 80.0))
	var cross_width := roundf(_surface_height * (39.0 / 79.0 if wall_only else 21.0 / 80.0))
	for i in _notches.size():
		var slot := i + 1
		var notch := _notches[i]
		var fill := _fills[i]
		var marked := has_mark and slot == _mark_slot
		notch.visible = slot <= slot_count
		notch.texture = _link if marked else _cross
		notch.custom_minimum_size = Vector2(cross_width, cross_height)
		fill.visible = not wall_only and not marked and slot <= _current_slot
		if not wall_only and not marked:
			var step := &"done" if slot < _current_slot else (&"current" if slot == _current_slot else &"next")
			notch.texture = NOTCHES[step]
			notch.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			var k := STACK_TRACK_SCALE if _stacked else 1.0
			notch.custom_minimum_size = Vector2(roundf(_surface_height * 0.24 * k), roundf(_surface_height * 0.56 * k))
			fill.visible = false
		var fill_height := cross_height * (14.0 / 29.0 if slot == _current_slot else 9.0 / 29.0)
		_center_piece(fill, Vector2(cross_width, fill_height))
		if marked:
			if notch != _mark.get_parent():
				_mark.reparent(notch, false)
			_mark.texture = MARKS[_mark_kind]
			var mark_size := get_theme_constant("icon_width", ThemeBuilder.TOKEN_TYPE)
			if wall_only:
				mark_size = roundi(_surface_height * 75.0 / 79.0)
			else:
				notch.custom_minimum_size.x = mark_size
			_center_piece(_mark, Vector2.ONE * mark_size)


func _center_piece(piece: TextureRect, extent: Vector2) -> void:
	piece.offset_left = -extent.x * 0.5
	piece.offset_right = extent.x * 0.5
	piece.offset_top = -extent.y * 0.5
	piece.offset_bottom = extent.y * 0.5
