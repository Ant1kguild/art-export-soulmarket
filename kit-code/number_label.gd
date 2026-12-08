extends Control

const STATES := [&"normal", &"empty"]
const KINDS := [&"hit", &"crit", &"gold", &"souls"]
const THEME_TYPES := {
	&"hit": &"DamageNumber", &"crit": &"CritNumber",
	&"gold": &"GoldNumber", &"souls": &"SoulNumber",
}

# Высота области вместе с эффектом по Р4. Подложки у этих чисел нет.
const HEIGHT_PT := {&"hit": 20.0, &"crit": 41.4, &"gold": 30.8, &"souls": 30.3}

var _kind := &"hit"
var _state := &"normal"
@onready var _slot: Control = $Row/IconSlot

@onready var _value: Label = $Row/Value
@onready var _shards: TextureRect = $Decor/Shards
@onready var _trail: TextureRect = $Row/IconSlot/Trail
@onready var _icon: TextureRect = $Row/IconSlot/Icon


func _ready() -> void:
	resized.connect(_layout)
	_value.minimum_size_changed.connect(_layout)
	_apply_kind()
	set_state(_state)


func set_kind(kind: StringName) -> void:
	if not THEME_TYPES.has(kind):
		return
	_kind = kind
	if is_node_ready():
		_apply_kind()


func get_kind() -> StringName:
	return _kind


func set_value(text: String) -> void:
	$Row/Value.text = text


func get_states() -> PackedStringArray:
	return PackedStringArray(STATES)


func get_state() -> StringName:
	return _state


func set_state(value: StringName) -> void:
	if value not in STATES:
		return
	_state = value
	set_meta("kit_state", String(value))
	visible = value == &"normal"


func _apply_kind() -> void:
	var variation: StringName = THEME_TYPES[_kind]
	theme_type_variation = variation
	_value.theme_type_variation = variation
	_shards.visible = _kind == &"crit"
	_slot.visible = _kind in [&"gold", &"souls"]
	if _shards.visible:
		var shards := AtlasTexture.new()
		shards.atlas = _value.get_theme_icon("decor")
		shards.region = Rect2(12, 6, 272, 143)
		_shards.texture = shards
	if _slot.visible:
		_icon.texture = _value.get_theme_icon("icon")
		_trail.texture = _value.get_theme_icon("decor")
	_layout()


func _layout() -> void:
	var height := float(HEIGHT_PT[_kind]) * get_theme_constant("units_per_pt", &"KitTokens")
	var value_size := _value.get_combined_minimum_size()
	var flank := height * 24.0 / 149.0 if _shards.visible else 0.0
	var icon_size := Vector2.ZERO
	var gap := 0.0
	if _slot.visible:
		var gold := _kind == &"gold"
		# В исходных PNG монеты и узла силуэт занимает 120 из 128 пикселей.
		var icon_height := height * (49.0 / 111.0 if gold else 51.0 / 109.0)
		icon_size = Vector2.ONE * icon_height * (128.0 / 120.0)
		gap = 0.0 if gold else height * 8.0 / 109.0

	var width := value_size.x + flank * 2.0 + icon_size.x + gap
	if _kind == &"hit":
		# Аванс последнего глифа не включает вынос наклонного штриха.
		var font := _value.get_theme_font("font") as FontVariation
		if font:
			width += absf(font.variation_transform.x.y) * _value.get_theme_font_size("font_size")
	custom_minimum_size = Vector2(ceilf(width), height)
	var origin := (size - Vector2(width, height)) * 0.5
	_value.size = value_size
	var center_y := height * 0.5
	if _slot.visible:
		center_y = height * (0.36 if _kind == &"gold" else 0.32)
	_value.position = origin + Vector2(flank, center_y - value_size.y * 0.5)
	_shards.position = origin
	_shards.size = Vector2(width, height)
	if _slot.visible:
		var icon_center := height * (60.0 / 111.0 if _kind == &"gold" else 40.0 / 109.0)
		_slot.position = origin + Vector2(value_size.x + gap, icon_center - icon_size.y * 0.5)
		_slot.size = icon_size
		# Светлый конец следа подходит к монете снизу, под цифрами остаётся тёмный фон.
		var trail_top := height * 0.32 if _kind == &"gold" else 0.0
		_trail.position = origin + Vector2(0, trail_top) - _slot.position
		_trail.size = Vector2(width, height - trail_top)
