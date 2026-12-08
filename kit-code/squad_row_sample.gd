extends Control

const Row = preload("res://ui/kit/list_row.gd")
const THEME_BUILDER = preload("res://ui/theme/soulmarked_theme.gd")

@export_enum("ru", "en") var language := "ru"
@export var hide_glyphs := false

var _display_scale := 1.0 / THEME_BUILDER.UNITS_PER_PT

@onready var _rows: VBoxContainer = $Rows


func _ready() -> void:
	_rows.add_theme_constant_override("separation", get_theme_constant("control_gap", THEME_BUILDER.TOKEN_TYPE))
	_rows.size.x = get_theme_constant("width", "ListRow")
	set_language(language)
	_place_rows()
	resized.connect(_place_rows)
	_rows.minimum_size_changed.connect(_place_rows)
	if hide_glyphs:
		for label: Label in _rows.find_children("*", "Label", true, false):
			label.self_modulate.a = 0.0


func use_theme_units() -> void:
	_display_scale = 1.0
	_place_rows()


func set_language(code: String) -> void:
	language = code
	if _rows == null:
		return
	var hero_name := "Varen" if code == "en" else "Варен"
	for row: Row in _rows.get_children():
		row.title = hero_name
		if row.variant == Row.RowVariant.WOUNDED:
			row.state_detail = "6 h" if code == "en" else "6 ч"
		row.set_language(code)


func rows() -> Array[Node]:
	return _rows.get_children()


func _place_rows() -> void:
	_rows.size = Vector2(get_theme_constant("width", "ListRow"), _rows.get_combined_minimum_size().y)
	_rows.scale = Vector2.ONE * _display_scale
	_rows.position = ((size - _rows.size * _display_scale) * 0.5).floor()
