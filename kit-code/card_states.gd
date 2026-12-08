extends Control

const Card = preload("res://ui/kit/card.gd")
const CARD := preload("res://ui/kit/card.tscn")
const LANDSCAPE_FIT := 720.0 / 780.0
const SAMPLES := [
	[1, &"neutral", Card.State.NORMAL, "1 · Обычный", "1 · Common"],
	[4, &"fire", Card.State.NORMAL, "4 · Эпический", "4 · Epic"],
	[6, &"ice", Card.State.NORMAL, "6 · Легендарный", "6 · Legendary"],
	[11, &"fire", Card.State.NORMAL, "11 · Галактический", "11 · Galactic"],
	[4, &"fire", Card.State.LOADING, "Загрузка", "Loading"],
	[1, &"neutral", Card.State.EMPTY, "Пусто", "Empty"],
]

@export_enum("ru", "en") var language := "ru"
@export var hide_glyphs := false
var _cards: Array[Card] = []
var _captions: Array[Label] = []


func _ready() -> void:
	for sample: Array in SAMPLES:
		var card := CARD.instantiate() as Card
		card.set_rarity(sample[0])
		card.set_tier(4)
		card.set_level(45)
		card.set_element(sample[1])
		card.set_state(sample[2])
		add_child(card)
		_cards.append(card)
		var label := Label.new()
		label.theme_type_variation = &"LabelSmall"
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(label)
		_captions.append(label)
	set_language(language)
	resized.connect(_layout)
	_layout()
	if hide_glyphs:
		for label: Label in find_children("*", "Label", true, false):
			label.self_modulate.a = 0.0


func cards() -> Array[Card]:
	return _cards.duplicate()


func set_language(code: String) -> void:
	language = code
	for i in _cards.size():
		_cards[i].set_language(code)
		_cards[i].set_hero_name("Varen" if code == "en" else "Варен")
		_captions[i].text = SAMPLES[i][4 if code == "en" else 3]


func _layout() -> void:
	var units := float(get_theme_constant("units_per_pt", "KitTokens"))
	var fit := LANDSCAPE_FIT if size.x > size.y else 1.0
	var layer_size := size / fit
	var inset := get_theme_constant("padding_x", "KitTokens") / units
	var gap := get_theme_constant("small_gap", "KitTokens") / units
	var card_size := _cards[0].get_combined_minimum_size() / units
	var label_height := ceilf(_captions[0].get_line_height() / units)
	var cell := card_size + Vector2(0, gap + label_height)
	var columns := 3 if size.x > size.y else 2
	var grid := Vector2(columns, ceili(float(_cards.size()) / columns))
	var spacing := ((layer_size - grid * cell) / (grid - Vector2.ONE)).clamp(Vector2.ZERO, Vector2.ONE * inset)
	var step := cell + spacing
	var start := ((layer_size - (grid * step - spacing)) * fit / 2).floor()
	for i in _cards.size():
		var point := start + Vector2(i % columns, floori(float(i) / columns)) * step * fit
		var card := _cards[i]
		card.scale = Vector2.ONE * fit / units
		card.position = point
		card.size = card_size * units
		var caption := _captions[i]
		caption.scale = card.scale
		caption.position = point + Vector2(0, card_size.y + gap) * fit
		caption.size = Vector2(card_size.x, label_height) * units
