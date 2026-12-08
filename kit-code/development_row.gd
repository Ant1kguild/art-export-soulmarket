## Строка развития героя (Св-78, замечания №21, 23, 24; QA2 №4): плита строки кита, значок 28 pt в гнезде 36 pt слева,
## название и пояснение, справа слот 24 pt. Кнопок в строке нет: кнопка — действие, строка — переход.
## Переходы в окно «Развитие» делает `plain_row`; здесь остаются сведения и блок сета.
## Виды (`mode`):
## - `info` — открытое направление без своего окна; касание раскрывает пояснение под строкой;
## - `go` — переход: строка целиком, справа шеврон (блок сета с составом);
## - `locked` — ближайшее закрытое направление: замок в гнезде и жетон справа, условие в пояснении;
## - `later` — дальнее закрытое направление одной короткой строкой «Позже: <направление> — этап N» (Н-6: видно всегда);
##   касание раскрывает полное условие под строкой.
extends PanelContainer

## Касание строки.
signal pressed

const Tip := preload("res://ui/kit/tip.gd")
const Builder := preload("res://ui/theme/soulmarked_theme.gd")
const StateMarks := preload("res://ui/kit/state_marks.gd")
const StateMarksScene := preload("res://ui/kit/state_marks.tscn")
const CHEVRON := preload("res://assets/ui/icons/ui_chevron_right_2x.png")
const SOCKET := preload("res://assets/ui/materials/medallion_2x.png")
const UNIT := float(Builder.UNITS_PER_PT)
const MODES := [&"info", &"go", &"locked", &"later"]
const ICON_PT := 28.0
const SOCKET_PT := 36.0
const LATER_SOCKET_PT := 28.0
const TRAIL_PT := 24.0
const CHEVRON_PT := 14.0
const MARK_PT := 22.0
const LATER_MARK_PT := 18.0
const LATER_HEIGHT_PT := 40.0
const PAD_X_PT := 10.0
const PAD_TOP_PT := 4.0
const PAD_BOTTOM_PT := 5.0
const GAP_PT := 10.0

var key := ""
var mode: StringName = &"info"
var _base_style: StringName = &"normal"
var _outer := VBoxContainer.new()
var _row := HBoxContainer.new()
var _socket := TextureRect.new()
var _icon := TextureRect.new()
var _socket_lock: Control = StateMarksScene.instantiate()
var _copy := VBoxContainer.new()
var _title := Label.new()
var _detail := Label.new()
var _slot := CenterContainer.new()
var _lock: Control = StateMarksScene.instantiate()
var _chevron := TextureRect.new()
var _note := Label.new()
var _extra: Control
## Плита строки ставится override темы, а он сам шлёт THEME_CHANGED: без флага уведомление зациклится.
var _styling := false
## Нажатие началось на строке и не отменено прокруткой.
var _armed := false


func _init() -> void:
	theme_type_variation = &"ListRowCompact"
	mouse_filter = Control.MOUSE_FILTER_PASS
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_outer.add_theme_constant_override("separation", roundi(6.0 * UNIT))
	_row.add_theme_constant_override("separation", roundi(GAP_PT * UNIT))
	_socket.texture = SOCKET
	_socket.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_socket.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_socket.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var center := CenterContainer.new()
	_socket.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	center.add_child(_icon)
	_socket_lock.set("mark", &"LockBadge")
	center.add_child(_socket_lock)
	_copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_copy.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_copy.add_theme_constant_override("separation", 0)
	_title.theme_type_variation = &"ListRowTitle"
	_detail.theme_type_variation = &"Caption"
	for label: Label in [_title, _detail, _note]:
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_note.theme_type_variation = &"Caption"
	_note.name = "Note"
	_note.hide()
	_copy.add_child(_title)
	_copy.add_child(_detail)
	_slot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_lock.set("mark", &"LockBadge")
	_slot.add_child(_lock)
	_chevron.texture = CHEVRON
	_chevron.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_chevron.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_chevron.custom_minimum_size = Vector2.ONE * CHEVRON_PT * UNIT
	_chevron.hide()
	_slot.add_child(_chevron)
	_row.add_child(_socket)
	_row.add_child(_copy)
	_row.add_child(_slot)
	_outer.add_child(_row)
	_outer.add_child(_note)
	add_child(_outer)
	for part: Control in [_outer, _row, _socket, center, _icon, _socket_lock, _copy, _title, _detail, _slot, _lock, _chevron, _note]:
		part.mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_entered.connect(_sync_style)
	focus_exited.connect(_sync_style)
	gui_input.connect(_on_input)


func _notification(what: int) -> void:
	if what == NOTIFICATION_THEME_CHANGED and not _styling:
		_sync()


## Задаёт строку целиком: `{key, mode, title, detail, icon, note, focusable}`.
func configure(config: Dictionary) -> void:
	key = str(config.get("key", key))
	var next: StringName = StringName(config.get("mode", &"info"))
	mode = next if next in MODES else &"info"
	_title.text = str(config.get("title", ""))
	_detail.text = str(config.get("detail", ""))
	_icon.texture = config.get("icon") as Texture2D
	_note.text = str(config.get("note", ""))
	_note.hide()
	var interactive := mode in [&"info", &"later"] and not _note.text.is_empty()
	var focusable: bool = config.get("focusable", interactive or mode == &"go")
	focus_mode = Control.FOCUS_ALL if focusable else Control.FOCUS_NONE
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if interactive or mode == &"go" else Control.CURSOR_ARROW
	Tip.bind(self, _note.text, [_title.text, _detail.text])
	set_meta("dev_key", key)
	var parts := [_title.text, _detail.text].filter(func(part: String) -> bool: return not part.is_empty())
	accessibility_name = ", ".join(PackedStringArray(parts))
	_sync()


## Содержимое под строкой: слоты звезды и снаряжения, полоса осколков.
func set_extra(control: Control) -> void:
	if is_instance_valid(_extra):
		_outer.remove_child(_extra)
		_extra.queue_free()
	_extra = control
	if control != null:
		control.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_outer.add_child(control)
		_outer.move_child(_note, -1)


func is_note_visible() -> bool:
	return _note.visible


func toggle_note() -> void:
	if not _note.text.is_empty():
		_note.visible = not _note.visible


func _sync() -> void:
	var later := mode == &"later"
	var closed := mode == &"locked" or later
	var socket_pt := LATER_SOCKET_PT if later else SOCKET_PT
	_socket.custom_minimum_size = Vector2.ONE * socket_pt * UNIT
	_icon.custom_minimum_size = Vector2.ONE * socket_pt * (ICON_PT / SOCKET_PT) * UNIT
	# Закрытое направление узнаётся по своему значку, приглушённому; замок — один, в правом слоте.
	_icon.visible = _icon.texture != null
	StateMarks.apply_locked_look(_icon, closed)
	_socket_lock.visible = _icon.texture == null
	_socket_lock.set("mark_size", socket_pt * 0.5)
	_lock.visible = closed
	_lock.set("mark_size", LATER_MARK_PT if later else MARK_PT)
	var go := mode == &"go"
	_chevron.visible = go
	_slot.visible = closed or go
	_slot.custom_minimum_size.x = TRAIL_PT * UNIT
	_detail.visible = not _detail.text.is_empty() and not later
	# Короткая строка не обрезается многоточием: длинное условие переносится на вторую строку (высота растёт).
	_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_title.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	_title.clip_text = false
	_title.theme_type_variation = &"Caption" if later else &"ListRowTitle"
	custom_minimum_size.y = LATER_HEIGHT_PT * UNIT if later else 0.0
	if not is_inside_tree():
		return
	var muted := get_theme_color("text_disabled", Builder.TOKEN_TYPE)
	var secondary := get_theme_color("text_secondary", Builder.TOKEN_TYPE)
	if closed:
		_title.add_theme_color_override("font_color", muted)
	else:
		_title.remove_theme_color_override("font_color")
	_detail.add_theme_color_override("font_color", secondary)
	_note.add_theme_color_override("font_color", secondary)
	_base_style = &"disabled" if closed else &"normal"
	_sync_style()


func _sync_style() -> void:
	if not is_inside_tree():
		return
	var box := get_theme_stylebox(&"focus" if has_focus() else _base_style, &"ListRowCompact").duplicate() as StyleBox
	box.content_margin_left = PAD_X_PT * UNIT
	box.content_margin_right = PAD_X_PT * UNIT
	box.content_margin_top = PAD_TOP_PT * UNIT
	box.content_margin_bottom = PAD_BOTTOM_PT * UNIT
	_styling = true
	add_theme_stylebox_override("panel", box)
	_styling = false


## Прокрутка списка пальцем или мышью отменяет начатое нажатие (drag_scroll.gd): отпускание после неё — не касание.
func cancel_press() -> void:
	_armed = false


func _on_input(event: InputEvent) -> void:
	var pointer: bool = (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT) \
		or event is InputEventScreenTouch
	if pointer and event.pressed:
		_armed = true
		return
	var released: bool = pointer and not event.pressed and _armed
	if pointer and not event.pressed:
		_armed = false
	if released or event.is_action_released("ui_accept"):
		if mode in [&"info", &"later"]:
			toggle_note()
		pressed.emit()
		accept_event()
