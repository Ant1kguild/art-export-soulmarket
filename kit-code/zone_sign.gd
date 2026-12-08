## Указатель зоны на карте: сланцевая дощечка с именем. Стяг из ткани остаётся только шапке окна (V3).
extends Label

const ThemeBuilder := preload("res://ui/theme/soulmarked_theme.gd")
const MIN_FONT_RATIO := 0.7
const PAD_PT := 16.0
## Дощечка ниже отведённого места: поле сверху и снизу.
const TRIM_PT := 4.0

var _base := 0

var title := "":
	set(value):
		title = value
		text = value
		_fit()


func _init() -> void:
	theme_type_variation = &"WindowMessage"
	horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_text = true
	text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	resized.connect(_fit)


func _ready() -> void:
	var plate := get_theme_stylebox("panel", &"SlatePanel").duplicate() as StyleBoxTexture
	plate.set_content_margin_all(0.0)
	plate.expand_margin_top = -TRIM_PT * ThemeBuilder.UNITS_PER_PT
	plate.expand_margin_bottom = plate.expand_margin_top
	add_theme_stylebox_override("normal", plate)
	_fit()


func _fit() -> void:
	if not is_node_ready() or size.x <= 0.0:
		return
	if _base <= 0:
		_base = get_theme_font_size("font_size")
	var font := get_theme_font("font")
	var room := size.x - 2.0 * PAD_PT * ThemeBuilder.UNITS_PER_PT
	var fitted := _base
	while fitted > roundi(_base * MIN_FONT_RATIO) and font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fitted).x > room:
		fitted -= 1
	if fitted != get_theme_font_size("font_size"):
		add_theme_font_size_override("font_size", fitted)
