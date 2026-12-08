extends Control

const ChipScene := preload("res://ui/kit/currency_chip.tscn")
const Chip := preload("res://ui/kit/currency_chip.gd")
const Builder := preload("res://ui/theme/soulmarked_theme.gd")
const MAX_WIDTH_PT := 1024
const LANDSCAPE_FIT := 720.0 / 780.0
const CURRENCIES := [
	["gold", "normal_gold", 12400, "Золото", "Gold"],
	["souls", "normal_souls", 340, "Души", "Souls"],
	["crystals", "normal_crystals", 25, "Кристаллы", "Crystals"],
	["abyss_shards", "normal_abyss_shards", 8, "Осколки Бездны", "Abyss shards"],
	["market_coins", "normal_trade_coins", 1210, "Торговые монеты", "Trade coins"],
]
const STATE_CAPTIONS := {
	"normal": ["Обычная", "Normal"],
	"empty": ["Пустая", "Empty"],
	"loading": ["Загрузка", "Loading"],
	"hover": ["Наведение", "Hover"],
	"pressed": ["Нажатие", "Pressed"],
	"focus": ["Фокус", "Focus"],
	"disabled": ["Недоступна", "Disabled"],
}

@export var text_visible := true

# В кадрах один пиксель на pt. Проверка раскладки использует родные единицы темы.
var pixels_per_pt := 1.0:
	set(value):
		pixels_per_pt = value
		if is_node_ready():
			_layout()

var _captions: Dictionary[Label, Array] = {}

@onready var _sheet: VBoxContainer = $Sheet
@onready var _units := get_theme_constant("units_per_pt", Builder.TOKEN_TYPE)
@onready var _gap := get_theme_constant("control_gap", Builder.TOKEN_TYPE)
@onready var _small_gap := get_theme_constant("small_gap", Builder.TOKEN_TYPE)
@onready var _padding := get_theme_constant("padding_x", Builder.TOKEN_TYPE)


func _ready() -> void:
	_sheet.add_theme_constant_override("separation", _gap)
	var row := _section("Normal", ["Валюты", "Currencies"])
	for entry: Array in CURRENCIES:
		_add_chip(row, entry[1], entry[0], entry[2], "normal", [entry[3], entry[4]])
	for amount: int in [888888, 811118]:
		row = _section("Digits%d" % amount, ["Шесть цифр · %d" % amount, "Six digits · %d" % amount])
		for entry: Array in CURRENCIES:
			_add_chip(row, entry[0], entry[0], amount, "normal")
	row = _section("States", ["Состояния", "States"])
	for state: String in Chip.STATES:
		_add_chip(row, state, "crystals", 25, state, STATE_CAPTIONS[state], true)

	resized.connect(_layout)
	_layout()


func set_language(language: String) -> void:
	var index := 1 if language == "en" else 0
	for label: Label in _captions:
		label.text = _captions[label][index]
		label.language = language


func _layout() -> void:
	var fit := LANDSCAPE_FIT if size.x > size.y else 1.0
	var scale_factor := pixels_per_pt * fit / _units
	_sheet.scale = Vector2.ONE * scale_factor
	var available_width := size.x * _units / pixels_per_pt - 2 * _padding
	var width := minf(available_width, MAX_WIDTH_PT * _units) / fit
	_sheet.position = Vector2(floorf((size.x - width * scale_factor) * 0.5), _padding * scale_factor)
	_sheet.size.x = width


func _section(id: String, caption: Array) -> HFlowContainer:
	var section := VBoxContainer.new()
	section.name = id
	section.mouse_filter = Control.MOUSE_FILTER_IGNORE
	section.add_theme_constant_override("separation", _small_gap)
	_sheet.add_child(section)
	_add_label(section, caption, &"TitleSmall", HORIZONTAL_ALIGNMENT_LEFT)
	var flow := HFlowContainer.new()
	flow.name = "Samples"
	flow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flow.add_theme_constant_override("h_separation", _gap)
	flow.add_theme_constant_override("v_separation", _small_gap)
	section.add_child(flow)
	return flow


func _add_chip(row: HFlowContainer, id: String, currency: String, amount: int, state: String,
		caption: Array = [], bilingual: bool = false) -> void:
	var parent: Container = row
	if not caption.is_empty():
		var cell := VBoxContainer.new()
		cell.name = "Cell_" + id
		cell.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cell.add_theme_constant_override("separation", _small_gap)
		row.add_child(cell)
		parent = cell

	var chip := ChipScene.instantiate() as Chip
	chip.name = id
	chip.exact_balance = row.get_parent().name.begins_with("Digits")
	chip.set_currency(currency)
	chip.set_amount(amount)
	chip.set_state(state)
	parent.add_child(chip)
	if not text_visible:
		chip.get_node("Plate/Number").self_modulate.a = 0.0
		chip.get_node("Plus/Glyph").self_modulate.a = 0.0
	if not caption.is_empty():
		var label := _add_label(parent, caption, &"Caption", HORIZONTAL_ALIGNMENT_CENTER)
		if bilingual:
			label.text = "%s / %s" % caption


func _add_label(parent: Control, caption: Array, variation: StringName, alignment: HorizontalAlignment) -> Label:
	var label := Label.new()
	label.name = "Caption"
	label.text = caption[0]
	label.language = "ru"
	label.theme_type_variation = variation
	label.horizontal_alignment = alignment
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_color_override("font_color", get_theme_color("text_primary", Builder.TOKEN_TYPE))
	if not text_visible:
		label.self_modulate.a = 0.0
	parent.add_child(label)
	_captions[label] = caption
	return label
