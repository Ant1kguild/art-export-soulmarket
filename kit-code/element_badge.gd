extends Control

const Locale = preload("res://core/locale.gd")

signal state_rejected(state_name: String, message: String)

const SIDE_PT := 18
const ICONS := {
	&"fire": preload("res://assets/ui/icons/element_fire_2x.png"),
	&"ice": preload("res://assets/ui/icons/element_ice_2x.png"),
	&"neutral": preload("res://assets/ui/icons/element_neutral_2x.png"),
}
# Вырез 54×55 px. Оси огибающих взяты между полями строки 22.
const GLYPH_BOUNDS := {
	&"fire": Rect2(17, 9, 25, 31),
	&"ice": Rect2(13, 9, 30, 32),
	# Нейтральная стихия (рисунок 30.11.2026) — светлый каменный диск во весь кадр: в медальоне он
	# меньше огня и льда, чтобы вокруг читалось тёмное поле гнезда (замечание к «Отряду», круг 3).
	&"neutral": Rect2(12.65, 12.65, 29.7, 29.7),
}
## Нейтральный диск — светлый камень с синей нижней половиной: на тёмном поле медальона он светлее
## (×1,3), чтобы на 24 px читался так же, как огонь и лёд (замечание к «Отряду», круг 4).
const NEUTRAL_BRIGHTNESS := 1.3
const CROP_SIZE := Vector2(54, 55)
const ICON_INK_HEIGHT := 120.0 # Видимый силуэт внутри PNG 128×128.
const STATES := ["normal_fire", "normal_ice", "normal_neutral", "empty"]

var _state := "normal"
var _element := &"neutral"

@onready var _medallion: TextureRect = $Medallion
@onready var _icon: TextureRect = $Icon


func _ready() -> void:
	resized.connect(_apply_proportions)
	_apply_variant()
	_apply_state()


func _get_minimum_size() -> Vector2:
	return Vector2.ONE * SIDE_PT * get_theme_constant("units_per_pt", &"KitTokens")


func get_states() -> PackedStringArray:
	return PackedStringArray(STATES)


func set_state(state_name: String) -> bool:
	if state_name != "normal" and state_name not in STATES:
		state_rejected.emit(state_name, Locale.tr_key("kit.element_badge.unknown_state", {"state": state_name}))
		return false
	if state_name.begins_with("normal_"):
		show_variant(StringName(state_name.trim_prefix("normal_")))
	_state = "empty" if state_name == "empty" else "normal"
	set_meta("kit_state", _state)
	if is_node_ready():
		_apply_state()
	return true


func get_state() -> String:
	return "empty" if _state == "empty" else "normal_%s" % _element


func show_variant(element: StringName, kind: StringName = &"hero") -> bool:
	if not ICONS.has(element) or kind not in [&"hero", &"weakness"]:
		return false
	_element = element
	if is_node_ready():
		_apply_variant()
	return true


func _apply_variant() -> void:
	_icon.texture = ICONS[_element]
	_icon.self_modulate = Color(NEUTRAL_BRIGHTNESS, NEUTRAL_BRIGHTNESS, NEUTRAL_BRIGHTNESS) if _element == &"neutral" else Color.WHITE
	_apply_proportions()


func _apply_proportions() -> void:
	var side := minf(size.x, size.y)
	var origin := (size - Vector2.ONE * side) * 0.5
	var diameter := 48.0 if _element == &"neutral" else 49.0
	_medallion.size = Vector2.ONE * side * diameter / CROP_SIZE.y
	_medallion.position = (size - _medallion.size) * 0.5
	var bounds: Rect2 = GLYPH_BOUNDS[_element]
	_icon.size = _icon.texture.get_size() * side * bounds.size.y / (CROP_SIZE.y * ICON_INK_HEIGHT)
	_icon.position = origin + side * bounds.get_center() / CROP_SIZE - _icon.size * 0.5


func _apply_state() -> void:
	_medallion.visible = _state != "empty"
	_icon.visible = _medallion.visible
