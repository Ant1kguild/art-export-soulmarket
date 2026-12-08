extends Panel

const Parts = preload("res://ui/kit/bar_parts.gd")
const UNIT := Parts.UNIT
const BAR_HEIGHT := 24 * UNIT
const TRACK_INSET := BAR_HEIGHT * 14.0 / 63.0
const FILL_HEIGHT := BAR_HEIGHT * 32.0 / 63.0
const BOSS_FILL_HEIGHT := BAR_HEIGHT * 31.0 / 50.0
const TRAIL_SPEED := 9.0
const STATES := ["normal", "loading", "empty"]
const ELEMENTS := {
	&"fire": preload("res://assets/ui/icons/element_fire_2x.png"),
	&"ice": preload("res://assets/ui/icons/element_ice_2x.png"),
}

var _state := &"normal"
var _fraction := 0.0
var _weakness: Texture2D
var _shell_points := 0
var _text_visible := true
var _value_text := ""
var _language := "ru"
# След потерянного здоровья догоняет край с задержкой.
var _trail := 0.0
var _fill_material := ShaderMaterial.new()

@export var boss_variant := false

@onready var _fill_clip: Control = $FillClip
@onready var _fill: Panel = $FillClip/BodyClip/Fill
@onready var _value: Label = $Value
@onready var _loading: Control = $LoadingMark
@onready var _weakness_slot: Control = $Weakness
@onready var _element: TextureRect = $Weakness/Element
@onready var _shell: Control = $Shell
@onready var _shell_icon: TextureRect = $Shell/Icon
@onready var _points: Label = $Shell/Points


func _ready() -> void:
	add_theme_stylebox_override(&"panel", get_theme_stylebox(&"panel", &"HealthBar"))
	_fill.add_theme_stylebox_override(&"panel", get_theme_stylebox(&"fill", &"HealthBar"))
	_fill_material.shader = preload("res://ui/kit/health_fill.gdshader")
	_fill.material = _fill_material
	if boss_variant:
		_value.theme_type_variation = &"BossHealthNumber"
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
	value = clampf(value, 0.0, 1.0)
	# Новый враг начинает с чистой полосы.
	_trail = value if value > _fraction else maxf(_trail, value)
	_fraction = value
	if is_node_ready():
		_layout_parts()


func set_value_text(text: String) -> void:
	_value_text = text
	_refresh()


func set_weakness(element: StringName) -> void:
	_weakness = ELEMENTS.get(element)
	_refresh()


func set_shell_points(points: int) -> void:
	_shell_points = maxi(0, points)
	_refresh()


func set_text_visible(value: bool) -> void:
	_text_visible = value
	_refresh()


func set_language(code: String) -> void:
	_language = code
	_refresh()


func _process(delta: float) -> void:
	if _trail == _fraction:
		return
	_trail = move_toward(lerpf(_trail, _fraction, 1.0 - exp(-TRAIL_SPEED * delta)), _fraction, 0.02 * delta)
	_fill_material.set_shader_parameter("trail", _trail * _fill.size.x)


func _get_minimum_size() -> Vector2:
	return Vector2(0, BAR_HEIGHT)


func _refresh() -> void:
	if not is_node_ready():
		return
	_value.language = _language
	_points.language = _language
	_value.text = _value_text
	_value.visible = _state == &"normal" and not _value_text.is_empty()
	_value.modulate.a = float(_text_visible)
	_points.text = str(_shell_points)
	_points.modulate.a = float(_text_visible)
	_loading.visible = _state == &"loading"
	_element.texture = _weakness
	_weakness_slot.visible = _weakness != null
	_shell.visible = _shell_points > 0
	_layout_parts()


func _layout_parts() -> void:
	var gap := get_theme_constant(&"small_gap", &"KitTokens")
	var fill_height := BOSS_FILL_HEIGHT if boss_variant else FILL_HEIGHT
	var area := Rect2(TRACK_INSET, (BAR_HEIGHT - fill_height) * 0.5,
		maxf(0.0, size.x - 2.0 * TRACK_INSET), fill_height)
	# Заливка лежит целиком, а край рисует шейдер: он живой и не сдвигает фактуру.
	var shown := _fraction if _state == &"normal" else 0.0
	Parts.place_fill(_fill_clip, _fill, area, 1.0 if _state == &"normal" else 0.0)
	Parts.place(_fill.get_parent() as Control, 0, 0, area.size.x, area.size.y)
	_fill_material.set_shader_parameter("extent", area.size)
	_fill_material.set_shader_parameter("edge", shown * area.size.x)
	_fill_material.set_shader_parameter("trail", _trail * area.size.x)
	Parts.center_label(_value, size.x * 0.5, BAR_HEIGHT * 0.5)
	var mark_size := _loading.get_combined_minimum_size()
	_loading.position = (Vector2(size.x, BAR_HEIGHT) - mark_size) * 0.5
	var weakness_size := 24 * UNIT
	Parts.place(_weakness_slot, -gap - weakness_size, 0, weakness_size, weakness_size)
	var shell_width := maxf(32 * UNIT, _points.get_minimum_size().x)
	var icon_size := 20 * UNIT
	Parts.place(_shell, size.x + gap, 0, shell_width, icon_size + _points.get_minimum_size().y)
	Parts.place(_shell_icon, floorf((shell_width - icon_size) * 0.5), 0, icon_size, icon_size)
	Parts.place(_points, 0, icon_size, shell_width, _points.get_minimum_size().y)
