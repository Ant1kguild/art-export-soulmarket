extends Control

const Row = preload("res://ui/kit/list_row.gd")
const ROW_SCENE := preload("res://ui/kit/list_row.tscn")
const PORTRAIT := preload("res://assets/portraits/v3/varen.webp")
const SILHOUETTE := preload("res://assets/ui/card/hire_silhouette.png")
const PortraitCrop := preload("res://core/portrait_crop.gd")
const LANDSCAPE_FIT := 720.0 / 780.0

const SAMPLES := [
	[Row.RowVariant.ACTIVE, Row.State.NORMAL, "Варен", "Varen"],
	[Row.RowVariant.HIRE, Row.State.NORMAL, "", ""],
	[Row.RowVariant.WOUNDED, Row.State.NORMAL, "Варен", "Varen"],
	[Row.RowVariant.ACTIVE, Row.State.HOVER, "Наведение", "Hover"],
	[Row.RowVariant.ACTIVE, Row.State.PRESSED, "Нажатие", "Pressed"],
	[Row.RowVariant.ACTIVE, Row.State.FOCUS, "Фокус", "Focus"],
	[Row.RowVariant.ACTIVE, Row.State.DISABLED, "Варен", "Varen"],
	[Row.RowVariant.ACTIVE, Row.State.LOADING, "Варен", "Varen"],
	[Row.RowVariant.ACTIVE, Row.State.LOCKED, "Варен", "Varen"],
	[Row.RowVariant.ACTIVE, Row.State.NEW, "Варен", "Varen"],
	[Row.RowVariant.ACTIVE, Row.State.NOTIFICATION, "Варен", "Varen"],
]

@export_enum("ru", "en") var language := "ru"
var _rows: Array[Row] = []
@onready var _grid: GridContainer = $Rows


func _ready() -> void:
	var gap := get_theme_constant("small_gap", &"KitTokens")
	_grid.add_theme_constant_override("h_separation", 2 * gap)
	_grid.add_theme_constant_override("v_separation", gap)
	for sample: Array in SAMPLES:
		var row := ROW_SCENE.instantiate() as Row
		row.variant = sample[0]
		row.state = sample[1]
		row.title = sample[3 if language == "en" else 2]
		row.rarity = 1 if row.variant == Row.RowVariant.HIRE else 4
		row.element = &"fire"
		row.show_element = row.variant != Row.RowVariant.HIRE
		row.level = 45 if sample[2] == "Варен" else 0
		row.portrait = SILHOUETTE if row.variant == Row.RowVariant.HIRE else PortraitCrop.head_texture(PORTRAIT, "varen")
		match row.variant:
			Row.RowVariant.ACTIVE:
				row.power_text = "120K → +9.4K"
				row.ability_progress = 0.72
				row.action_text = "1.25K"
			Row.RowVariant.HIRE:
				row.action_text = "50"
			Row.RowVariant.WOUNDED:
				row.action_text = "8"
				row.state_detail = "6 h" if language == "en" else "6 ч"
		row.set_language(language)
		_grid.add_child(row)
		_rows.append(row)
		row.custom_minimum_size.x = get_theme_constant("width", &"ListRow")
	resized.connect(_layout)
	_grid.minimum_size_changed.connect(_fit_grid, CONNECT_DEFERRED)
	_layout()


func rows() -> Array[Row]:
	return _rows.duplicate()


func _layout() -> void:
	var wide := size.x > size.y
	var fit := LANDSCAPE_FIT if wide else 1.0
	_grid.columns = 3 if wide else 1
	_grid.scale = Vector2.ONE * fit / get_theme_constant("units_per_pt", &"KitTokens")
	_fit_grid()


func _fit_grid() -> void:
	_grid.reset_size()
	_grid.position = ((size - _grid.size * _grid.scale) * 0.5).floor()
