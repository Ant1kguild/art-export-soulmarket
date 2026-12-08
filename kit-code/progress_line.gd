extends Panel

const Parts = preload("res://ui/kit/bar_parts.gd")
const UNIT := Parts.UNIT
const STATES := ["normal", "loading", "empty"]
const HEIGHT := 12 * UNIT
const THIN_HEIGHT := 4 * UNIT
const FILL_HEIGHT := HEIGHT * 20.0 / 50.0
const INSET := HEIGHT * 14.0 / 50.0

var _state := &"normal"
var _fraction := 0.0
var _value_text := ""
var _thin := false
var _limit_visible := false
var _text_visible := true
var _language := "ru"

@export var state: StringName:
	get:
		return get_state()
	set(value):
		set_state(value)

@export_range(0.0, 1.0) var fraction: float:
	get:
		return get_fraction()
	set(value):
		set_fraction(value)

@export var caption: String:
	get:
		return _value_text
	set(value):
		set_caption(value)

@onready var _fill_clip: Control = $FillClip
@onready var _fill: Panel = $FillClip/BodyClip/Fill
@onready var _end_cap: TextureRect = $FillClip/EndCap
@onready var _dash_clip: Control = $DashClip
@onready var _dash: TextureRect = $DashClip/Dash
@onready var _value: Label = $Value
@onready var _loading: Control = $LoadingMark


func _ready() -> void:
	add_theme_stylebox_override(&"panel", get_theme_stylebox(&"panel", &"ProgressLine"))
	_fill.add_theme_stylebox_override(&"panel", get_theme_stylebox(&"fill", &"ProgressLine"))
	resized.connect(_layout_parts)
	_refresh()


func get_states() -> PackedStringArray:
	return PackedStringArray(STATES)


func get_state() -> StringName:
	return _state


func set_state(value: StringName) -> bool:
	if String(value) not in STATES:
		return false
	_state = value
	_refresh()
	return true


func set_fraction(value: float) -> void:
	_fraction = clampf(value, 0.0, 1.0)
	if is_node_ready():
		_layout_parts()


func get_fraction() -> float:
	return _fraction


func set_value_text(text: String) -> void:
	_value_text = text
	_refresh()


func set_caption(text: String) -> void:
	set_value_text(text)


func get_caption() -> String:
	return _value_text


func set_thin(value: bool) -> void:
	if _thin == value:
		return
	_thin = value
	update_minimum_size()
	size.y = _bar_height()
	_refresh()


func set_limit_visible(value: bool) -> void:
	_limit_visible = value
	_refresh()


func set_text_visible(value: bool) -> void:
	_text_visible = value
	_refresh()


func set_language(code: String) -> void:
	_language = code
	_refresh()


func _bar_height() -> float:
	return THIN_HEIGHT if _thin else HEIGHT


func _get_minimum_size() -> Vector2:
	return Vector2(0, _bar_height())


func _refresh() -> void:
	if not is_node_ready():
		return
	_value.language = _language
	_value.text = _value_text
	_value.visible = not _value_text.is_empty()
	_value.modulate.a = float(_text_visible)
	_loading.visible = not _thin and _state == &"loading"
	_layout_parts()


func _layout_parts() -> void:
	var height := _bar_height()
	var inset := 0.0 if _thin else INSET
	var fill_height := float(THIN_HEIGHT) if _thin else FILL_HEIGHT
	var area := Rect2(inset, (height - fill_height) * 0.5, maxf(0, size.x - 2 * inset), fill_height)
	Parts.place_fill(_fill_clip, _fill, area, _fraction if _state == &"normal" else 0.0, _end_cap)
	var remaining := area.size.x - _fill_clip.size.x
	var dash_height := _dash.texture.get_height()
	_dash_clip.visible = _limit_visible and not _thin and remaining > 0.0 and _state != &"loading"
	# Сохраняем фазу плитки при изменении доли. Штрихи видны только после края маски.
	Parts.place(_dash_clip, inset + _fill_clip.size.x, (height - dash_height) * 0.5, remaining, dash_height)
	Parts.place(_dash, -_fill_clip.size.x, 0, area.size.x, dash_height)
	var gap := get_theme_constant(&"small_gap", &"KitTokens")
	Parts.place(_value, 0, height + gap, size.x, _value.get_minimum_size().y)
	var mark_size := _loading.get_combined_minimum_size()
	_loading.position = (Vector2(size.x, height) - mark_size) * 0.5
