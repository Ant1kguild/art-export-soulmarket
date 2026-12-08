extends Control

const Tab = preload("res://ui/kit/tab.gd")
const TAB := preload("res://ui/kit/tab.tscn")
const TOKENS := &"KitTokens"
const LANDSCAPE_FIT := 720.0 / 780.0
const CAPTIONS := [
	"Обычная\nNormal", "Наведение\nHover", "Нажатие\nPressed",
	"Фокус\nFocus", "Активная\nSelected", "Уведомление\nNotification",
]

@onready var _canvas: VBoxContainer = $Canvas
@onready var _grid: GridContainer = $Canvas/States


func _ready() -> void:
	var gap := get_theme_constant("small_gap", TOKENS)
	_grid.add_theme_constant_override("h_separation", gap)
	_grid.add_theme_constant_override("v_separation", gap)
	_canvas.add_theme_constant_override("separation", gap)
	for index in Tab.SUPPORTED_STATES.size():
		var state: StringName = Tab.SUPPORTED_STATES[index]
		var cell := VBoxContainer.new()
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_grid.add_child(cell)

		var tab := TAB.instantiate() as Tab
		tab.name = "Tab_" + state
		tab.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tab.focus_mode = Control.FOCUS_NONE
		tab.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		if index % 2:
			tab.set_label("Squad", "en")
		else:
			tab.set_label("Отряд")
		tab.counter_value = 2 if state == &"notification" else 0
		tab.set_state(state)
		cell.add_child(tab)

		var caption := Label.new()
		caption.text = CAPTIONS[index]
		caption.theme_type_variation = &"Caption"
		caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cell.add_child(caption)

	resized.connect(_layout)
	_canvas.minimum_size_changed.connect(_layout)
	_layout()


func _layout() -> void:
	var landscape := size.x > size.y
	var fit := LANDSCAPE_FIT if landscape else 0.5
	var width := minf(size.x - 2.0 * get_theme_constant("small_gap", TOKENS) * fit, 1040.0 if landscape else 370.0)
	_grid.columns = 6 if landscape else 3
	for bar: Control in [$Canvas/BarRu, $Canvas/BarEn]:
		bar.custom_minimum_size.x = minf(740.0, width / fit)
	_canvas.scale = Vector2.ONE * fit
	_canvas.size = Vector2(width, _canvas.get_combined_minimum_size().y)
	_canvas.position = ((size - _canvas.size * fit) * 0.5).floor()
