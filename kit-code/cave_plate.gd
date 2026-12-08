extends PanelContainer

## Плашка пещеры на карте (QA2 №6, GDD 12 `map`): сланец кита `slate_edge_light`, строка 1 — имя,
## строка 2 — значок валюты или реликвии в слоте слева и число (без «·» и без слова «кристалла»).
## Ширина — слот 200 pt, высота не меньше 48 pt; длинное имя сначала уменьшается до 12 pt, затем переносится.
## Состояния: `normal`, `done` (награда приглушена), `locked` (строка условия без значка).

const Builder := preload("res://ui/theme/soulmarked_theme.gd")

const SLOT_WIDTH_PT := 200.0
const MIN_HEIGHT_PT := 48.0
const PAD_X_PT := 14.0
const PAD_Y_PT := 6.0
const NAME_PT := 14.0
const NAME_MIN_PT := 12.0
const LINE_PT := 14.0
const ICON_PT := 18.0
const ICON_GAP_PT := 4.0
const DONE_ALPHA := 0.6

const UNIT := float(Builder.UNITS_PER_PT)

var _rows: VBoxContainer
var _line_row: HBoxContainer


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rows = VBoxContainer.new()
	_rows.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rows.add_theme_constant_override("separation", 0)
	_rows.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(_rows)


## Заполняет плашку; вызывать, когда узел уже в дереве (шрифты берутся из темы).
## `reward_icon` — значок слева во второй строке, `reward_text` — число или короткое имя, `state` — normal | done | locked.
func setup(title: String, reward_icon: Texture2D, reward_text: String, state: StringName = &"normal") -> void:
	for child: Node in _rows.get_children():
		_rows.remove_child(child)
		child.queue_free()
	var slate := get_theme_stylebox("panel", &"ModeAttempts").duplicate() as StyleBox
	slate.content_margin_left = PAD_X_PT * UNIT
	slate.content_margin_right = PAD_X_PT * UNIT
	slate.content_margin_top = PAD_Y_PT * UNIT
	slate.content_margin_bottom = PAD_Y_PT * UNIT
	add_theme_stylebox_override("panel", slate)

	var inner := (SLOT_WIDTH_PT - 2.0 * PAD_X_PT) * UNIT
	var name_label := _name_label(title, inner)
	_rows.add_child(name_label)
	if not reward_text.is_empty():
		_line_row = HBoxContainer.new()
		_line_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_line_row.alignment = BoxContainer.ALIGNMENT_CENTER
		_line_row.add_theme_constant_override("separation", roundi(ICON_GAP_PT * UNIT))
		_rows.add_child(_line_row)
		if reward_icon != null:
			# Значок стоит слева в своём слоте, число идёт за ним.
			var icon := TextureRect.new()
			icon.texture = reward_icon
			icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
			icon.custom_minimum_size = Vector2.ONE * ICON_PT * UNIT
			if state == &"done":
				icon.modulate.a = DONE_ALPHA
			_line_row.add_child(icon)
		var line := Label.new()
		line.theme_type_variation = &"LabelSmall"
		line.add_theme_font_size_override("font_size", roundi(LINE_PT * UNIT))
		line.text = reward_text
		line.mouse_filter = Control.MOUSE_FILTER_IGNORE
		line.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		line.add_theme_color_override("font_color", _line_color(state))
		_line_row.add_child(line)
	custom_minimum_size = Vector2(SLOT_WIDTH_PT * UNIT, MIN_HEIGHT_PT * UNIT)
	reset_size()
	size = Vector2(SLOT_WIDTH_PT * UNIT, maxf(MIN_HEIGHT_PT * UNIT, get_combined_minimum_size().y))


func _line_color(state: StringName) -> Color:
	var color := get_theme_color("accent_gold", Builder.TOKEN_TYPE)
	match state:
		&"done":
			color.a = DONE_ALPHA
		&"locked":
			color = get_theme_color("font_color", &"LabelSmall")
	return color


func _name_label(title: String, inner: float) -> Label:
	var label := Label.new()
	label.theme_type_variation = &"LabelSmall"
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	var font := label.get_theme_font("font")
	var size_units := roundi(NAME_PT * UNIT)
	if font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, size_units).x > inner:
		size_units = roundi(NAME_MIN_PT * UNIT)
	label.add_theme_font_size_override("font_size", size_units)
	label.text = "\n".join(_wrap_words(title, font, size_units, inner))
	return label


## Перенос по словам вручную: строки без автопереноса не раздувают высоту плашки.
static func _wrap_words(text: String, font: Font, font_size: int, width: float) -> PackedStringArray:
	var lines: PackedStringArray = []
	var current := ""
	for word in text.split(" ", false):
		var candidate := word if current.is_empty() else current + " " + word
		if current.is_empty() or font.get_string_size(candidate, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x <= width:
			current = candidate
		else:
			lines.append(current)
			current = word
	if not current.is_empty():
		lines.append(current)
	return lines
