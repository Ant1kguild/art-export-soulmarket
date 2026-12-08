## Лист расширений кита S02 для кадров Chrome 390×844: шапка окна, «×», плашки с постоянным слотом,
## полосы босса, «Реликвии», шаг, вкладки с закрытым местом. Только образцы, данные синтетические.
extends Control

const Samples := preload("res://ui/kit/showcase_samples.gd")
const Builder := preload("res://ui/theme/soulmarked_theme.gd")
const WIDTH_PT := 390.0
const SIDE_PT := 12.0

@export_range(1, 2) var page := 1
@export_enum("ru", "en") var locale := "ru"

var _column: VBoxContainer


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var background := ColorRect.new()
	background.color = get_theme_color("surface_0", Builder.TOKEN_TYPE)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)
	_column = VBoxContainer.new()
	_column.add_theme_constant_override("separation", 6 * Builder.UNITS_PER_PT)
	_column.position = Vector2.ONE * SIDE_PT * Builder.UNITS_PER_PT
	add_child(_column)
	if page == 1:
		_page_one()
	else:
		_page_two()
	resized.connect(_fit)
	_fit()


func set_state(value: String) -> void:
	if value in ["ru", "en"]:
		locale = value


func _fit() -> void:
	var units := float(Builder.UNITS_PER_PT)
	var scale_factor := size.x / (WIDTH_PT * units) if size.x > 0 else 1.0
	_column.scale = Vector2.ONE * scale_factor
	_column.size.x = (WIDTH_PT - 2.0 * SIDE_PT) * units


func _caption(text: String) -> void:
	var label := Label.new()
	label.text = text
	label.language = locale
	label.theme_type_variation = &"Caption"
	_column.add_child(label)


func _row(items: Array, gap_pt := 8.0) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", roundi(gap_pt * Builder.UNITS_PER_PT))
	for item: Control in items:
		row.add_child(item)
	_column.add_child(row)
	return row


func _sample(group: String, id: String) -> Control:
	var sample := Samples.make(group, id, locale)
	sample.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	sample.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return sample


func _sized(control: Control, width_pt: float, height_pt: float) -> Control:
	var holder := Control.new()
	holder.custom_minimum_size = Vector2(width_pt, height_pt) * Builder.UNITS_PER_PT
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(control)
	control.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	control.position = Vector2.ZERO
	control.size = holder.custom_minimum_size
	return holder


func _copy(ru: String, en: String) -> String:
	return en if locale == "en" else ru


func _page_one() -> void:
	_caption(_copy("Окно экрана: знамя и «×» кита, своё содержимое", "Screen window: kit banner and ×, own content"))
	_column.add_child(Samples.make("window", "normal_framed", locale))
	_caption(_copy("«×» · обычное, наведение, нажатие, фокус, недоступно", "× · normal, hover, pressed, focus, disabled"))
	var closes: Array = []
	for state in ["normal", "hover", "pressed", "focus", "disabled"]:
		closes.append(_sample("close_button", state))
	_row(closes, 12)
	_caption(_copy("Этап · слот 180 pt: 124, 12345, босс, великий босс", "Stage · 180 pt slot: 124, 12345, boss, great boss"))
	_row([_sample("stage_plate", "normal_path"), _sample("stage_plate", "normal_five_digits")], 6)
	_row([_sample("stage_plate", "normal_boss"), _sample("stage_plate", "normal_great")], 6)
	_caption(_copy("Валюты · «+» значком · кристалл в гнезде", "Currencies · «+» as icon · crystal in socket"))
	_row([_sample("currency_chip", "normal_gold"), _sample("currency_chip", "normal_crystals"),
		_sample("currency_chip", "normal_icon_only")], 6)
	_caption(_copy("Босс и великий босс · 310 pt, полосы одной ширины", "Boss and great boss · 310 pt, equal bars"))
	for great in [false, true]:
		var bars: Control = Samples.SCENES["boss_health"].instantiate()
		bars.set_language(locale)
		bars.set_fraction(0.72)
		bars.set_value_text("41.2M")
		bars.set_great(great)
		bars.set_armor(0.5, "450 / 900", true)
		bars.set_timer(30, 0.6, true)
		_column.add_child(_sized(bars, 310, 76))


func _page_two() -> void:
	_caption(_copy("Сила · бой 170 pt и «Отряд» 112 pt, число от левого края", "Power · battle 170 pt and squad 112 pt, left-aligned"))
	_row([_sample("power_plate", "normal"), _sample("power_plate", "normal_squad")], 8)
	_row([_sample("power_plate", "normal_long_number")], 8)
	_caption(_copy("Реликвии · сведения, касание открывает вкладку", "Relics · info, tap opens the tab"))
	_column.add_child(_sample("relic_plate", "normal"))
	_column.add_child(_sample("relic_plate", "empty"))
	_caption(_copy("Шаг · постоянные 100 pt", "Step · fixed 100 pt"))
	var steps: Array = []
	for step in Samples.STEPS.slice(0, 3):
		steps.append(_sample("step_button", step))
	_row(steps, 6)
	var more: Array = []
	for step in Samples.STEPS.slice(3):
		more.append(_sample("step_button", step))
	_row(more, 6)
	_caption(_copy("Вкладки · закрытые места с замком", "Tabs · locked slots with a lock"))
	var tabs := Samples.make("tab_bar", "normal_locked", locale)
	tabs.custom_minimum_size.x = 366 * Builder.UNITS_PER_PT
	_column.add_child(tabs)
	Samples.finish("tab_bar", "normal_locked", tabs)
	_caption(_copy("Строки · кнопка 108 pt, «Перейти»", "Rows · 108 pt button, «Go»"))
	for id in ["normal", "normal_navigate"]:
		var row := Samples.make("list_row", id, locale)
		row.custom_minimum_size.x = 366 * Builder.UNITS_PER_PT
		_column.add_child(row)
	_caption(_copy("Кнопка со знаком «←» · окно «Повышение ранга» с шапкой-знаменем", "Button with «←» · rank-up window with banner header"))
	_column.add_child(_sample("button_secondary", "normal_back"))
	_column.add_child(Samples.make("window", "normal", locale))
