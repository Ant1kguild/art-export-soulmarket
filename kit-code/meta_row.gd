extends HBoxContainer
## Ряд равных признаков вместо «·» и «•» (R9): «Обычный ▏ Ранг I ▏ Огонь».
## Между частями стоит насечка 12 pt (генератор `assets/src/ui/separator_notch.py`), по 8 pt с боков; не больше двух насечек.
## Части равны: все 12 pt `text_secondary` (`MetaSecondary`). При `equal = false` первая ярче (`MetaPrimary`).
## Не помещается — последняя часть обрезается «…». Одну-две части с именем и пояснением ставьте в две строки, а не в MetaRow.

const Builder := preload("res://ui/theme/soulmarked_theme.gd")
## Насечка К2: вертикальная зарубка в камне, рисует `assets/src/ui/separator_notch.py`. Два тона: сланец и кость.
const NOTCHES := {
	&"slate": preload("res://assets/ui/icons/ui_separator_notch_slate_2x.png"),
	&"bone": preload("res://assets/ui/icons/ui_separator_notch_bone_2x.png"),
}
const TICK_SIZE_PT := Vector2(3.5, 12.0)
const SIDE_GAP_PT := 8.0

## Все части одного веса (равные признаки). Выключите, чтобы первая была главной.
@export var equal := true:
	set(value):
		equal = value
		_rebuild()
## Тон насечки: на сланце — `slate`, на кости и пергаменте (светлые плиты) — `bone`.
@export var tone: StringName = &"slate":
	set(value):
		tone = value if NOTCHES.has(value) else &"slate"
		_rebuild()
@export var parts: PackedStringArray = PackedStringArray():
	set(value):
		parts = value
		_rebuild()

var _labels: Array[Label] = []
var _ticks: Array[TextureRect] = []


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_constant_override("separation", 0)
	resized.connect(_fit)
	_rebuild()


## Части одной строкой: `set_parts(["Обычный", "Ранг I"])`. Пустые части пропускаются.
func set_parts(values: Array) -> void:
	var clean := PackedStringArray()
	for value: Variant in values:
		if not str(value).is_empty():
			clean.append(str(value))
	parts = clean


func get_parts() -> PackedStringArray:
	return parts


func _rebuild() -> void:
	if not is_node_ready():
		return
	for child in get_children():
		remove_child(child)
		child.queue_free()
	_labels.clear()
	_ticks.clear()
	var units := float(Builder.UNITS_PER_PT)
	for index in parts.size():
		if index > 0:
			_add_tick(units)
		var label := Label.new()
		label.theme_type_variation = &"MetaPrimary" if index == 0 and not equal else &"MetaSecondary"
		label.text = parts[index]
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.clip_text = true
		label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		add_child(label)
		_labels.append(label)
	update_minimum_size()
	_fit.call_deferred()


func _add_tick(units: float) -> void:
	var holder := Control.new()
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.custom_minimum_size = Vector2((TICK_SIZE_PT.x + 2.0 * SIDE_GAP_PT) * units, TICK_SIZE_PT.y * units)
	holder.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var tick := TextureRect.new()
	tick.texture = NOTCHES[tone]
	tick.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tick.stretch_mode = TextureRect.STRETCH_SCALE
	tick.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tick.position = Vector2(SIDE_GAP_PT * units, 0.0)
	tick.size = TICK_SIZE_PT * units
	holder.add_child(tick)
	add_child(holder)
	_ticks.append(tick)


## Подпись берёт ширину текста; когда ряд уже суммы, сжимается последняя часть.
func _fit() -> void:
	if _labels.is_empty():
		return
	var total := 0.0
	var widths: Array[float] = []
	for label in _labels:
		var font := label.get_theme_font("font")
		var width := ceilf(font.get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, label.get_theme_font_size("font_size")).x)
		widths.append(width)
		total += width
	for tick in _ticks:
		total += tick.get_parent_control().custom_minimum_size.x
	var over := total - size.x if size.x > 0.0 else 0.0
	for index in range(_labels.size() - 1, -1, -1):
		var take := clampf(over, 0.0, maxf(0.0, widths[index] - 24.0))
		widths[index] -= take
		over -= take
	for index in _labels.size():
		_labels[index].custom_minimum_size.x = widths[index]
	update_minimum_size()
