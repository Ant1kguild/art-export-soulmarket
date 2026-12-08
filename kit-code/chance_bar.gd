## Полоса итога «Что внутри» (Р-6): одна полоса «Осколки X % | Целый герой Y %» и подпись «Всего 100,0 %».
## Доли — десятые доли процента из данных пула, сумма всегда 1000 (Н3, Принято). Смысл не только цветом:
## у каждой доли свой значок и подпись.
extends VBoxContainer

const Frame := preload("res://ui/kit/window_frame.gd")
const Locale := preload("res://core/locale.gd")
const ProgressLine := preload("res://ui/kit/progress_line.tscn")
const Showcase := preload("res://core/pack_showcase.gd")
const UNIT := Frame.UNIT
const SHARD_ICON := preload("res://assets/ui/icons/currency_hero_shards_2x.png")
const HERO_ICON := preload("res://assets/ui/icons/tab_squad_2x.png")

var _bar: Control
var _shards := Label.new()
var _heroes := Label.new()
var _shards_value := Label.new()
var _heroes_value := Label.new()
var _total := Label.new()
var _shard_tenths := 0
var _hero_tenths := 0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_constant_override("separation", roundi(4.0 * UNIT))
	_bar = ProgressLine.instantiate() as Control
	_bar.custom_minimum_size.y = 12.0 * UNIT
	add_child(_bar)
	var legend := HBoxContainer.new()
	legend.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(legend)
	_shards.theme_type_variation = &"WindowMessage"
	_heroes.theme_type_variation = &"WindowMessage"
	_total.theme_type_variation = &"ListRowMeta"
	_total.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_heroes.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	legend.add_child(_legend_cell(SHARD_ICON, _shards, _shards_value))
	legend.add_child(_legend_cell(HERO_ICON, _heroes, _heroes_value, true))
	add_child(_total)
	_refresh()


## Ячейка легенды: значок, над числом — подпись, число и «%» всегда на одной строке (поправка 9).
func _legend_cell(icon: Texture2D, label: Label, value: Label, right := false) -> Control:
	var row := HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mark := TextureRect.new()
	mark.texture = icon
	mark.custom_minimum_size = Vector2.ONE * 18.0 * UNIT
	mark.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	mark.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if right:
		row.alignment = BoxContainer.ALIGNMENT_END
	row.add_child(mark)
	var text := VBoxContainer.new()
	text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.add_theme_constant_override("separation", 0)
	# Подпись переносится внутри своей половины: при тексте 130 % колонка окна не расширяется.
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size.x = 1.0
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	value.theme_type_variation = &"WindowMessage"
	value.autowrap_mode = TextServer.AUTOWRAP_OFF
	if right:
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	text.add_child(label)
	text.add_child(value)
	row.add_child(text)
	return row


## shards и heroes — десятые доли процента; вместе 1000.
func set_shares(shards: int, heroes: int) -> void:
	_shard_tenths = shards
	_hero_tenths = heroes
	if is_node_ready():
		_refresh()


func _refresh() -> void:
	var language := Locale.get_language()
	_bar.set_fraction(float(_shard_tenths) / 1000.0)
	_shards.text = Locale.tr_key("pack_vendor.share.name_shards")
	_heroes.text = Locale.tr_key("pack_vendor.share.name_heroes")
	_shards_value.text = _pct(_shard_tenths, language) + "\u00a0%"
	_heroes_value.text = _pct(_hero_tenths, language) + "\u00a0%"
	_total.text = Locale.tr_key("pack_vendor.share.total", {"pct": _pct(_shard_tenths + _hero_tenths, language)})


static func _pct(tenths: int, language: String) -> String:
	var text := Showcase.tenths_text(tenths)
	return text.replace(".", ",") if language == "ru" else text
