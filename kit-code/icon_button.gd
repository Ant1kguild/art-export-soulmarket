extends Button

signal state_rejected(state_name: String, message: String)

const Tip := preload("res://ui/kit/tip.gd")
const Builder = preload("res://ui/theme/soulmarked_theme.gd")
const StateMarks = preload("res://ui/kit/state_marks.gd")
const Locale = preload("res://core/locale.gd")
const TYPE := &"IconButton"
const STATES := ["normal", "pressed", "disabled", "new", "notification", "locked"]
const ICON_RATIO := 0.57
const SCROLL_HEIGHT_RATIO := 124.0 / 128.0

@export var disabled_reason := "kit.action.temporarily_unavailable"
@export var unlock_condition := "kit.icon_button.not_unlocked"
@export var icon_texture: Texture2D
@export var new_mark_texture: Texture2D:
	set(value):
		new_mark_texture = value
		if is_node_ready():
			_apply_new_mark()
@export_enum("44:44", "48:48", "56:56") var medallion_size_pt := 56:
	set(value):
		# Фильтр сборки «Отряд» сохраняет размер своего места по схеме.
		if value not in [34, 44, 48, 56]:
			return
		medallion_size_pt = value
		if is_node_ready():
			_apply_geometry()
			_show_state(_requested_state)

var _requested_state := "normal"
var _state := "normal"
var _accessibility_name_key := ""
var _translated_accessibility_name := ""
var _medallion_style: StyleBoxTexture
@onready var _medallion: NinePatchRect = $Medallion
@onready var _icon: TextureRect = $Icon
@onready var _focus_edge: Panel = $FocusEdge
@onready var _marks: Control = $Marks
@onready var _counter: StateMarks = $Marks/CounterBadge
@onready var _new_mark: TextureRect = $Marks/NewDiamond/NewDiamond/Glyph
@onready var _default_new_mark := _new_mark.texture


func _ready() -> void:
	if Locale.has_key(accessibility_name):
		_accessibility_name_key = accessibility_name
	_apply_geometry()
	_apply_new_mark()
	_counter.minimum_size_changed.connect(_place_marks)
	for event: Signal in [mouse_entered, mouse_exited, focus_entered, focus_exited, button_down, button_up]:
		event.connect(_sync_interaction, CONNECT_DEFERRED)
	pressed.connect(_on_pressed)
	_show_state(_requested_state)


func _apply_new_mark() -> void:
	_new_mark.texture = new_mark_texture if new_mark_texture != null else _default_new_mark


func get_states() -> PackedStringArray:
	return PackedStringArray(STATES)


func set_state(state_name: String) -> bool:
	if state_name not in Builder.COMPONENT_STATES[TYPE]:
		var message := Locale.tr_key("kit.icon_button.unknown_state", {"state": state_name})
		push_error(message)
		state_rejected.emit(state_name, message)
		return false
	_requested_state = state_name
	if is_node_ready():
		_show_state(state_name)
	else:
		_state = state_name
	return true


func get_state() -> String:
	return _state


func get_view_set() -> Dictionary:
	var visible_marks := PackedStringArray()
	for instance in $Marks.get_children():
		if instance.visible:
			visible_marks.append(instance.mark)
	var icon_view := {}
	if _icon.visible:
		icon_view = {
			"texture": _icon.texture.resource_path,
			"muted": _state in ["disabled", "locked"],
			"outline_uv": 0.0,
			"shift_y": (_icon.offset_top + _icon.offset_bottom) * 0.5,
		}
	return {
		"style": _medallion_style,
		"marks": visible_marks,
		"icon": icon_view,
	}


func _sync_interaction() -> void:
	if _requested_state != "normal":
		return
	var next := "normal"
	match get_draw_mode():
		DRAW_PRESSED, DRAW_HOVER_PRESSED:
			next = "pressed"
		DRAW_HOVER:
			next = "hover"
	if next == "normal" and has_focus(true):
		next = "focus"
	if next != _state:
		_show_state(next)


func _on_pressed() -> void:
	if _requested_state == "new":
		set_state("normal")


func _frame_size() -> Vector2:
	if theme_type_variation != TYPE:
		return Vector2(get_theme_constant("frame_width"), get_theme_constant("frame_height"))
	return Vector2.ONE * medallion_size_pt * get_theme_constant("units_per_pt", Builder.TOKEN_TYPE)


func _apply_geometry() -> void:
	var frame := _frame_size()
	var touch := get_theme_constant("touch_target", Builder.TOKEN_TYPE)
	custom_minimum_size = frame.max(Vector2.ONE * touch)
	_center(_focus_edge, frame, Vector2.ZERO)
	_place_marks()


func _place_marks() -> void:
	var frame := _frame_size()
	var reference_side := get_theme_constant("medallion_size", TYPE)
	for state: StringName in StateMarks.MARK_BY_STATE:
		var instance := _marks.get_node(NodePath(StateMarks.MARK_BY_STATE[state])) as StateMarks
		var dimensions := instance.get_combined_minimum_size()
		var center := Vector2.ZERO
		if state != &"loading":
			var reference := Vector2(get_theme_constant(state + "_x", TYPE), get_theme_constant(state + "_y", TYPE))
			center = reference * frame / reference_side
		if state == &"locked":
			# Жетон закрытого (R1) лежит на краю медальона в правом нижнем углу, на 45°.
			center = Vector2.ONE * frame * 0.5 * 0.7071
		if state == &"notification":
			# Широкий счётчик («99+») растёт внутрь медальона: правый край остаётся у круга эталона.
			center.x -= (dimensions.x - dimensions.y) * 0.5
		_center(instance, dimensions, center)


func _center(node: Control, dimensions: Vector2, center: Vector2) -> void:
	node.offset_left = center.x - dimensions.x * 0.5
	node.offset_right = center.x + dimensions.x * 0.5
	node.offset_top = center.y - dimensions.y * 0.5
	node.offset_bottom = center.y + dimensions.y * 0.5


func _show_state(state_name: String) -> void:
	_state = state_name
	set_meta("kit_state", state_name)
	disabled = state_name in ["disabled", "locked", "loading"]
	for instance in _marks.get_children():
		instance.visible = instance.mark == StateMarks.MARK_BY_STATE.get(StringName(state_name), &"")
	_place_marks()

	var surface: String = {"pressed": "medallion_pressed", "disabled": "medallion_disabled"}.get(state_name, "medallion")
	if state_name == "hover" and has_theme_stylebox("medallion_hover"):
		surface = "medallion_hover"
	var glyph: String = {"pressed": "scroll_pressed", "disabled": "scroll_disabled", "locked": "scroll_locked"}.get(state_name, "scroll")
	var shift := 0
	if state_name == "pressed":
		shift = get_theme_constant("press_shift")
	var center := Vector2(0, shift)
	_medallion_style = get_theme_stylebox(surface) as StyleBoxTexture
	_medallion.texture = _medallion_style.texture
	_medallion.self_modulate = _medallion_style.modulate_color
	for side: int in Builder.SLICE_SIDES:
		_medallion.set_patch_margin(side, int(_medallion_style.get_texture_margin(side)))
	var icon_style := get_theme_stylebox(glyph) as StyleBoxTexture
	_icon.texture = icon_texture if icon_texture != null else icon_style.texture
	_icon.self_modulate = icon_style.modulate_color
	# Закрытое выглядит одинаково (R1): серый рисунок яркостью 0,55, свиток остаётся на месте.
	var locked := state_name == "locked"
	StateMarks.apply_locked_look(_medallion, locked, _medallion_style.modulate_color)
	StateMarks.apply_locked_look(_icon, locked, icon_style.modulate_color)
	var frame := _frame_size()
	_center(_medallion, frame, center)
	var icon_side := minf(frame.x, frame.y) * ICON_RATIO
	if theme_type_variation != TYPE:
		icon_side = get_theme_constant("icon_width", Builder.TOKEN_TYPE)
	elif icon_texture == null:
		icon_side /= SCROLL_HEIGHT_RATIO
	_center(_icon, Vector2.ONE * icon_side, center)
	_icon.visible = state_name != "loading"
	_focus_edge.visible = state_name == "focus" and has_theme_stylebox("medallion_focus")
	if _focus_edge.visible:
		_focus_edge.add_theme_stylebox_override("panel", get_theme_stylebox("medallion_focus"))

	match state_name:
		"disabled": accessibility_description = Locale.tr_key(disabled_reason) if Locale.has_key(disabled_reason) else disabled_reason
		"locked": accessibility_description = Locale.tr_key(unlock_condition) if Locale.has_key(unlock_condition) else unlock_condition
		"selected": accessibility_description = Locale.tr_key("kit.state.selected")
		"new": accessibility_description = Locale.tr_key("kit.icon_button.new_action")
		"notification": accessibility_description = Locale.tr_key("kit.icon_button.notifications", {"count": _counter.count})
		"loading": accessibility_description = Locale.tr_key("kit.action.confirming")
		_: accessibility_description = ""
	if not _accessibility_name_key.is_empty():
		if accessibility_name == _accessibility_name_key or accessibility_name == _translated_accessibility_name:
			_translated_accessibility_name = Locale.tr_key(_accessibility_name_key)
			accessibility_name = _translated_accessibility_name
		else:
			_accessibility_name_key = ""
	var hint := accessibility_name
	if not accessibility_description.is_empty():
		hint += ", " + accessibility_description
	Tip.bind(self, "" if _has_visible_caption(accessibility_name) else hint, [], true)


## Подсказка не раньше, чем сцена разложит медальон. В Chrome указатель стоит в (0, 0), а до первой
## раскладки там же стоит медальон: подсказка чата всплывала текстом «Чат · 5 непрочитанных» в левом
## верхнем углу кадра battle_path и не уходила без движения мыши (журнал Chrome 30.11.2026).
const TOOLTIP_SETTLE_FRAMES := 5
var _ready_frame := -1


## Имя уже написано под значком: подсказка с тем же словом только закрывала бы кнопку.
func _has_visible_caption(text: String) -> bool:
	if get_parent() == null:
		return false
	for node: Node in get_parent().find_children("*", "Label", true, false):
		if (node as Label).text == text and (node as Label).is_visible_in_tree():
			return true
	return false


func _enter_tree() -> void:
	_ready_frame = Engine.get_process_frames()
	Locale.bind_language(self, _on_language_changed, false)
	if is_node_ready():
		_show_state(_state)


func _exit_tree() -> void:
	Locale.unbind_language(self, _on_language_changed)


func _on_language_changed(_code: String) -> void:
	if is_node_ready():
		_show_state(_state)
