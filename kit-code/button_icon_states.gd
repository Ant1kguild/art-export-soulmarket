extends Control

const ButtonScene := preload("res://ui/kit/icon_button.tscn")
const IconButton := preload("res://ui/kit/icon_button.gd")
const Builder := preload("res://ui/theme/soulmarked_theme.gd")
const CAPTIONS := {
	"ru": ["Обычная", "Нажата", "Недоступна", "Новое", "Уведомление", "Закрыта"],
	"en": ["Normal", "Pressed", "Disabled", "New", "Notification", "Locked"],
}

@export var show_counter_text := true

var _buttons: Array[IconButton] = []
var _captions: Array[Label] = []
var _pixels_per_pt := 1.0
var _row_width := 0.0
@onready var grid: GridContainer = $Grid


func _ready() -> void:
	if size == Vector2.ZERO:
		set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var tokens := Builder.TOKEN_TYPE
	var gap := get_theme_constant("padding_x", tokens)
	grid.add_theme_constant_override("h_separation", gap)
	grid.add_theme_constant_override("v_separation", gap)
	var font := get_theme_font("font", "Caption")
	var font_size := get_theme_font_size("font_size", "Caption")
	var cell_width := 0.0
	for language: String in CAPTIONS:
		for caption: String in CAPTIONS[language]:
			cell_width = maxf(cell_width, font.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x)
	# Ширина ячейки одинакова на обоих языках и кратна целому pt.
	var units := get_theme_constant("units_per_pt", tokens)
	cell_width = ceilf(cell_width / units) * units
	for state: String in IconButton.STATES:
		var cell := VBoxContainer.new()
		cell.name = "Cell_" + state
		cell.custom_minimum_size.x = cell_width
		cell.add_theme_constant_override("separation", get_theme_constant("small_gap", tokens))
		grid.add_child(cell)

		var button := ButtonScene.instantiate() as IconButton
		button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		cell.add_child(button)
		button.set_state(state)
		_buttons.append(button)

		var caption := Label.new()
		caption.name = "Caption"
		caption.theme_type_variation = &"Caption"
		caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cell.add_child(caption)
		_captions.append(caption)

	if not show_counter_text:
		$Grid/Cell_notification/IconButton/Marks/CounterBadge/CounterBadge/Count.hide()
	_row_width = cell_width * _buttons.size() + gap * (_buttons.size() - 1)
	set_language("ru")
	resized.connect(_place_grid)
	grid.resized.connect(_place_grid)
	_place_grid()


func set_language(language: String) -> void:
	for index in _captions.size():
		_captions[index].language = language
		_captions[index].text = CAPTIONS[language][index]


func set_pixels_per_pt(value: float) -> void:
	_pixels_per_pt = value
	_place_grid()


func _place_grid() -> void:
	var ratio := _pixels_per_pt / get_theme_constant("units_per_pt", Builder.TOKEN_TYPE)
	grid.columns = _buttons.size() if size.x >= _row_width * ratio else 3
	grid.scale = Vector2.ONE * ratio
	grid.reset_size()
	grid.position = ((size - grid.size * ratio) * 0.5).floor()


func buttons() -> Array[IconButton]:
	return _buttons.duplicate()
