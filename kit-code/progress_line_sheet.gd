extends Control

const LineScene := preload("res://ui/kit/progress_line.tscn")
const Parts = preload("res://ui/kit/bar_parts.gd")
const UNIT := Parts.UNIT
const CELLS := [
	["Line_quarter", "Прогресс · с Пределом", "Progress · with limit", &"normal", 0.25, "25 %", true, false],
	["Line_seventy", "У Предела", "Near limit", &"normal", 0.70, "70 %", true, false],
	["Line_full", "Завершено", "Complete", &"normal", 1.0, "100 %", true, false],
	["Line_no_limit", "Без Предела", "Without limit", &"normal", 0.25, "", false, false],
	["Line_thin", "Тонкая", "Thin", &"normal", 0.70, "", false, true],
	["Line_empty", "Пустая", "Empty", &"empty", 0.0, "", false, false],
	["Line_loading", "Уточняется", "Loading", &"loading", 0.0, "", false, false],
]

@export var embedded := false

var _language := "ru"
var _variant := &"states"


func _ready() -> void:
	for row: Array in CELLS:
		var line := LineScene.instantiate()
		line.name = row[0]
		line.set_thin(row[7])
		line.set_limit_visible(row[6])
		line.set_value_text(row[5])
		add_child(line)
		var label := Label.new()
		label.name = row[0] + "_Caption"
		label.theme_type_variation = &"Caption"
		label.mouse_filter = MOUSE_FILTER_IGNORE
		add_child(label)
	resized.connect(_layout)
	set_language(_language)
	apply_variant(_variant)


func set_language(code: String) -> void:
	_language = code
	if not is_node_ready():
		return
	for row: Array in CELLS:
		get_node(row[0]).set_language(code)
		var label := get_node(row[0] + "_Caption") as Label
		label.language = code
		label.text = row[1 if code == "ru" else 2]
	_layout()


func apply_variant(variant: StringName) -> void:
	_variant = variant
	if not is_node_ready():
		return
	for row: Array in CELLS:
		var line := get_node(row[0])
		line.set_state(&"normal" if variant in [&"empty", &"full"] else row[3])
		line.set_fraction(0.0 if variant == &"empty" else (1.0 if variant == &"full" else row[4]))
		line.set_text_visible(variant == &"states")
		(get_node(row[0] + "_Caption") as Label).modulate.a = float(variant == &"states")


func _layout() -> void:
	var inset := 0 if embedded else 40 * UNIT
	var available := size.x - inset - (0 if embedded else 10 * UNIT)
	var compact := available < 360 * UNIT
	var cell_width := maxf(0.0, (available - 10 * UNIT) * 0.5) if compact else 310.0 * UNIT
	for index in CELLS.size():
		var row: Array = CELLS[index]
		var line := get_node(row[0]) as Panel
		var column := index % 2 if compact else 0
		@warning_ignore("integer_division")
		var row_index := index / 2 if compact else index
		var x := inset + column * (cell_width + 10 * UNIT)
		var y := (26 + 60 * row_index) * UNIT
		var width := minf(cell_width, 150 * UNIT) if row[7] else cell_width
		Parts.place(line, x, y, width, line.get_minimum_size().y)
		var label := get_node(row[0] + "_Caption") as Label
		var label_height := label.get_minimum_size().y
		Parts.place(label, x, y - 6 * UNIT - label_height, width, label_height)
