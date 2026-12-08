extends PanelContainer

const Money := preload("res://ui/kit/money.gd")
const Locale = preload("res://core/locale.gd")
const DeviceSettings = preload("res://core/device_settings.gd")
const Builder = preload("res://ui/theme/soulmarked_theme.gd")

signal pressed
signal action_pressed

enum State { NORMAL, HOVER, PRESSED, DISABLED, FOCUS, SELECTED, LOCKED, NEW, NOTIFICATION, LOADING, EMPTY }
enum RowVariant { ACTIVE, HIRE, WOUNDED }

const HoverLight := preload("res://ui/kit/hover_light.gd")
const NumberFit := preload("res://ui/kit/number_fit.gd")
const THEME_TYPE := &"ListRow"
const ACTION_LABELS := [&"ListRowAction", &"ListRowHireAction", &"ListRowHealAction", &"ListRowAction"]
const STATE_STYLES := {
	State.NORMAL: &"normal",
	State.HOVER: &"hover",
	State.PRESSED: &"pressed",
	State.DISABLED: &"disabled",
	State.FOCUS: &"focus",
	State.SELECTED: &"selected",
	State.LOCKED: &"locked",
	State.NEW: &"new",
	State.NOTIFICATION: &"notification",
	State.LOADING: &"loading",
	State.EMPTY: &"empty",
}
const STATE_CAPTION_KEYS := {
	State.DISABLED: "kit.state.disabled",
	State.SELECTED: "kit.state.selected",
	State.LOCKED: "kit.state.locked",
	State.NEW: "kit.list_row.state.new",
	State.NOTIFICATION: "kit.list_row.state.notification",
	State.LOADING: "kit.state.loading",
	State.EMPTY: "kit.list_row.state.empty",
}
const ELEMENTS: Array[StringName] = [&"neutral", &"fire", &"ice"]
const PRESS_CANCEL_THRESHOLD := 8.0 * 720.0 / 390.0
# Индексы пальцев начинаются с нуля.
const MOUSE_POINTER := -1
const NO_POINTER := -2

var _press_source := NO_POINTER
var _press_origin := Vector2.ZERO
var _resting_state := State.NORMAL
var _language := "ru"
var _language_explicit := false
var _action_type := &"PrimaryButton"
var _leading_key: StringName = &""
## Монета верхней строки: у неё тёмный обод, на охре видна.
## Стрелка «Перейти» — тот же рисунок «←», что у кнопки назад, отражённый.
## Шеврон кита — тот же, что в PlainRow (Св-75), а не отражённая «←» кнопки назад.
const ARROW := preload("res://assets/ui/icons/ui_chevron_right_2x.png")
## Подпись кнопки строки сжимается до этой доли роли, кнопка остаётся 108 pt.
const MIN_ACTION_FONT_RATIO := 0.7
## Подпись ступени строки эталона: 13 pt — не мельче 12 px и на 360.
const REFERENCE_CAPTION_PT := 14.0
var _action_base_size := 0
## Высота кнопки действия в строке эталона (Св-76): строка 64 pt, поля 3 pt.
const ROW_ACTION_PT := 44.0
## Цена в лунке 19 pt Bold, подпись над ней 13 pt (Св-76, решение A арт-ревью).
const PRICE_PT := 12.0
const CAPTION_PT := 14.0
## Урон и следующее усиление: 15 pt Bold против 13 pt Regular отдельной строкой.
const DAMAGE_PT := 15.0
const NEXT_PT := 13.0
## Лунка цены: поля внутри кнопки, pt.
const WELL_MARGIN_X_PT := 6.0
const WELL_MARGIN_Y_PT := 1.0
## Плита строки при нехватке золота темнее, у закрытого героя темнее ещё (тон, а не α всей строки).
const PLATE_SHORT := Color(0.88, 0.88, 0.88)
const PLATE_INACTIVE := Color(0.78, 0.78, 0.78)
## Портрет не нанятого героя: хватает золота — цвет, не хватает — 0,45 насыщенности, закрыт — серый.
const SATURATION_SHORT := 0.45
var _next_row := HBoxContainer.new()
var _next_label := Label.new()
var _overlay: Control
var _well_active := false
@onready var _progress_inset: MarginContainer = %ProgressInset
@onready var _progress: Control = %Progress
var _buff_row := HBoxContainer.new()
var _next_mark := TextureRect.new()
## Уровень героя в своём слоте справа от имени, перед значками усилений (R9: имя и число).
var _level_label := Label.new()
## Полная прибавка строки до подгона числа в слот (number_fit).
var _gain_text := ""
var _fit_key: Array = []

static var _gray := _make_gray(0.0, 0.8)
static var _dim := _make_gray(SATURATION_SHORT, 0.85)

@export var state: State = State.NORMAL:
	get:
		return State.PRESSED if _press_source != NO_POINTER else _resting_state
	set(value):
		if not STATE_STYLES.has(value) or value == _resting_state:
			return
		_press_source = NO_POINTER
		_resting_state = value
		if is_node_ready():
			_apply_state()

@export var variant: RowVariant = RowVariant.ACTIVE:
	set(value):
		if value == variant:
			return
		variant = value
		if is_node_ready():
			_apply_state()

@export var state_detail: String = "":
	set(value):
		if value == state_detail:
			return
		state_detail = value
		if is_node_ready():
			_update_state_caption()

## Подпись строки просмотра, без значка боевой характеристики.
@export var description := "":
	set(value):
		if value == description:
			return
		description = value
		if is_node_ready():
			_update_state_caption()

## Замок запрещает действие в строке, но в каталоге не запрещает открыть просмотр.
@export var opens_preview := false

## Строки без портрета используют ту же раму и текстовые роли.
@export var show_portrait := true

@export var title: String = "":
	set = set_title

## Кегль подписи эффекта и строки значения в pt (реликвии: 12). 0 — по теме.
@export var caption_fixed_pt := 0.0:
	set(value):
		caption_fixed_pt = value
		_fit_key = []
		if is_node_ready():
			_update_state_caption()

## Кегль названия в pt без сжатия по ширине: один на весь список, длинное название — «…» (QA2 №21). 0 — по теме.
@export var title_fixed_pt := 0.0:
	set(value):
		if is_equal_approx(value, title_fixed_pt):
			return
		title_fixed_pt = value
		_fit_key = []
		if is_node_ready():
			_fit_title()

@export_range(1, 11) var rarity: int = 1:
	set = set_rarity

@export var element: StringName = &"neutral":
	set = set_element

@export var level: int = 0:
	set = set_level

@export var action_text: String = "":
	set = set_action_text

## Кнопка перехода: подпись действия («Перейти») и стрелка после неё на вторичной кнопке.
@export var action_arrow := false:
	set(value):
		action_arrow = value
		if is_node_ready():
			_update_action()

@export var portrait: Texture2D:
	set = set_portrait

@export_group("Squad data")
@export var power_text := "":
	set(value):
		if value == power_text:
			return
		power_text = value
		if is_node_ready():
			_update_state_caption()
			_update_action()

@export var marked := false:
	set(value):
		if value == marked:
			return
		marked = value
		if is_node_ready():
			_update_state_caption()

@export var show_element := true:
	set(value):
		if value == show_element:
			return
		show_element = value
		if is_node_ready():
			_apply_state()

@export var show_action := true:
	set(value):
		if value == show_action:
			return
		show_action = value
		if is_node_ready():
			_apply_state()

@export var action_available := true:
	set(value):
		if value == action_available:
			return
		action_available = value
		if is_node_ready():
			_apply_state()

## Герой на максимуме уровня: вместо цены неактивная кнопка с замком, ранг — через карточку (QA2 №15).
@export var action_locked := false:
	set(value):
		if value == action_locked:
			return
		action_locked = value
		if is_node_ready():
			_apply_state()

## «Ур. N» в строке: у героя на максимуме уровень уже назван в подписи, второй раз не пишем.
@export var show_level := true:
	set(value):
		if value == show_level:
			return
		show_level = value
		if is_node_ready():
			_update_title()

## Валюта цены в кнопке строки: по умолчанию золото, у реликвий души или слава (QA2 №16, №21).
@export var action_currency := "gold":
	set(value):
		if value == action_currency:
			return
		action_currency = value
		if is_node_ready():
			_update_action()

## Кнопка с ценой без силы героя: подпись действия сверху, значок валюты и цена снизу («Купить», «+10 ур.»).
@export var action_priced := false:
	set(value):
		if value == action_priced:
			return
		action_priced = value
		if is_node_ready():
			_apply_state()

## Запрос по этой строке в пути: кольцо вместо значка, кнопка остаётся нажимаемой, остальная строка работает.
@export var action_busy := false:
	set(value):
		if value == action_busy:
			return
		action_busy = value
		if is_node_ready():
			_update_action()

@export var action_offline := false:
	set(value):
		if value == action_offline:
			return
		action_offline = value
		if is_node_ready():
			_update_action()

## Нехватка золота для кнопки: «не хватает N» вместо цены (Св-76). Пусто — показывается цена.
@export var shortage_text := "":
	set(value):
		if value == shortage_text:
			return
		shortage_text = value
		if is_node_ready():
			_apply_state()

## Герой не за золото: вместо цены счётчик «25/40» со значком и подписью. Золотой цены в строке нет.
@export var status_counter := "":
	set(value):
		if value == status_counter:
			return
		status_counter = value
		if is_node_ready():
			_apply_state()

@export var status_caption := "":
	set(value):
		if value == status_caption:
			return
		status_caption = value
		if is_node_ready():
			_update_action()

var status_icon: Texture2D:
	set(value):
		status_icon = value
		if is_node_ready():
			_update_action()

## Значки усилений отряда, которые герой уже открыл.
var buffs: Array[Texture2D] = []:
	set(value):
		if value == buffs:
			return
		buffs = value
		if is_node_ready():
			_update_buffs()

## Значок следующей способности — справа от подписи.
var next_icon: Texture2D:
	set(value):
		next_icon = value
		_next_mark.texture = value

## Подпись конца полосы: уровень следующей способности, например «ур. 50: урон ×2» (GDD 03 §23, У1; третий разбор 29.11.2026).
var next_ability := "":
	set(value):
		if value == next_ability:
			return
		next_ability = value
		if is_node_ready():
			_update_state_caption()
## Строка по эталону «Отряда» S02: компактная высота (около 50 pt), тонкая длинная полоса до кнопки
## и подпись ступени у её конца на той же оси — отдельного ряда под подпись нет.
## Выключено — схема S01d (squad-limit): высота строки и полоса 150 pt как раньше.
@export var reference_row := false:
	set(value):
		if value == reference_row:
			return
		reference_row = value
		if is_node_ready():
			if reference_row:
				set_compact(false)
				_use_overlay_progress()
			_size_row()
			_update_state_caption()
			_update_action()
			_refresh_press_style()
## Что даёт кнопка улучшения: «+10 ур.». Пусто — «Улучшить».
@export var action_caption := "":
	set(value):
		if value == action_caption:
			return
		action_caption = value
		if is_node_ready():
			_update_action()

@export var ability_ready := false:
	set(value):
		if value == ability_ready:
			return
		ability_ready = value
		if is_node_ready():
			_update_state_caption()
			_update_action()

@export_range(-1.0, 1.0) var ability_progress := -1.0:
	set(value):
		if value == ability_progress:
			return
		ability_progress = clampf(value, -1.0, 1.0)
		if is_node_ready():
			_update_state_caption()


func set_state(value: State, detail: Variant = null) -> void:
	if detail is String and STATE_STYLES.has(value):
		state_detail = detail
	state = value


func _enter_tree() -> void:
	DeviceSettings.shared().changed.connect(_on_device_settings_changed)
	Locale.bind_language(self, _on_language_changed, false)
	if not _language_explicit:
		var active := Locale.get_language()
		if _language != active:
			_language = active
			if is_node_ready():
				_apply_state()


func _exit_tree() -> void:
	DeviceSettings.shared().changed.disconnect(_on_device_settings_changed)
	Locale.unbind_language(self, _on_language_changed)


func _on_device_settings_changed(_settings: Dictionary) -> void:
	if is_node_ready():
		_update_state_caption()
		_update_action()
		_fit_gain()


func _on_language_changed(code: String) -> void:
	_language = "en" if code.to_lower() == "en" else "ru"
	_language_explicit = false
	if is_node_ready():
		_apply_state()


func _active_language() -> String:
	return _language if _language_explicit else Locale.get_language()


func set_language(code: String) -> void:
	var next := "en" if code.to_lower() == "en" else "ru"
	if _language_explicit and next == _language:
		return
	_language = next
	_language_explicit = true
	if is_node_ready():
		_apply_state()


func _metric(key: StringName) -> int:
	# Тип называем явно: кэш темы обновляется после смены вида с задержкой, а размеры нужны сразу.
	return get_theme_constant(key, theme_type_variation if not theme_type_variation.is_empty() else THEME_TYPE)


func _set_icon(target: TextureRect, key: StringName) -> void:
	target.visible = not key.is_empty()
	if target.visible:
		target.texture = Money.icon(key) if String(key) in ["gold", "crystals"] else get_theme_icon(key, THEME_TYPE)
	else:
		target.texture = null


func _apply_state() -> void:
	var empty := state == State.EMPTY
	%PortraitBox.visible = not empty and show_portrait
	%Portrait.visible = state not in [State.LOADING, State.EMPTY]
	%RarityFrame.visible = not empty
	%Element.visible = not empty and show_element
	# Ненанятый герой: состояние несут плита, портрет и кнопка; текст строки не тускнеет (Св-76).
	var recruit := variant == RowVariant.HIRE and reference_row
	var inactive := not status_counter.is_empty()
	var short := recruit and not inactive and not action_available
	%Portrait.material = _gray if inactive else (_dim if short else null)
	self_modulate = PLATE_INACTIVE if inactive else (PLATE_SHORT if short else Color.WHITE)
	%Title.self_modulate.a = 1.0
	%Lock.visible = state == State.LOCKED
	%ActionSlot.visible = not empty and state != State.LOCKED and show_action
	%Action.disabled = action_locked or not action_available or state in [State.DISABLED, State.LOCKED, State.LOADING]
	set_title(title)
	_update_state_caption()
	_update_action()
	_refresh_press_style()


func _refresh_press_style() -> void:
	set_meta("kit_state", String(STATE_STYLES[state]))
	queue_sort()
	# Живое нажатие не меняет поля строки: её утапливает HoverLight, раскладка стоит на месте (R10).
	var style := get_theme_stylebox(STATE_STYLES[_resting_state])
	if reference_row:
		# Строка эталона ниже: поля сверху и снизу по 3 pt (сдвиг нажатия сохраняется),
		# промежутки между строками текста убраны — около 52 pt вместо 64.
		var units := float(get_theme_constant("units_per_pt", "KitTokens"))
		style = style.duplicate()
		var middle := (style.content_margin_top + style.content_margin_bottom) * 0.5
		style.content_margin_top = style.content_margin_top - middle + 3.0 * units
		style.content_margin_bottom = style.content_margin_bottom - middle + 3.0 * units
	for box: BoxContainer in [$Content/Text, $Content/Text/Info]:
		if reference_row:
			box.add_theme_constant_override("separation", 0)
		else:
			box.remove_theme_constant_override("separation")
	add_theme_stylebox_override("panel", style)


func get_state() -> State:
	return state


func state_style() -> StyleBox:
	return state_stylebox()


func state_stylebox() -> StyleBox:
	return get_theme_stylebox(STATE_STYLES[state])


func set_title(text: String) -> void:
	title = text
	if is_node_ready():
		_update_title()


func set_rarity(value: int) -> void:
	rarity = clampi(value, 1, 11)
	if is_node_ready():
		%RarityFrame.rarity = rarity


func set_element(value: StringName) -> void:
	if value not in ELEMENTS:
		return
	element = value
	if is_node_ready():
		%Element.show_variant(element)


func set_level(value: int) -> void:
	level = value
	if is_node_ready():
		_update_title()


func _update_title() -> void:
	var active_lang := _active_language()
	var heading := title
	if state == State.EMPTY:
		heading = Locale.tr_for(active_lang, "kit.list_row.empty_title")
	%Title.language = active_lang
	%Title.text = heading
	%Title.visible = not heading.is_empty()
	var shows_level := show_level and level > 0 and variant != RowVariant.HIRE and state != State.EMPTY
	_level_label.visible = shows_level
	if shows_level:
		_level_label.text = Locale.tr_for(active_lang, "kit.list_row.level", {"level": str(level)})
	_sync_buff_row()
	_fit_title()


func set_action_text(text: String) -> void:
	if text == action_text:
		return
	action_text = text
	if is_node_ready():
		_update_action()


func set_portrait(texture: Texture2D) -> void:
	portrait = texture
	if is_node_ready():
		%Portrait.texture = portrait


## Дополнительная строка данных и правый слот для списка без боевого действия.
func add_detail(control: Control) -> void:
	%Title.get_parent().add_child(control)


## Строка «подпись — значение» под названием (К2): подпись слева, значение отдельно справа в слоте 64 pt.
## Склеивать «Подпись: 12» в одну строку нельзя; слот постоянный, от текста значения ширина не меняется.
const VALUE_SLOT_PT := 64.0


func add_value_line(caption: String, value_text: String) -> void:
	var line := HBoxContainer.new()
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var left := Label.new()
	left.theme_type_variation = &"ListRowMeta"
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	left.text = caption
	line.add_child(left)
	var right := Label.new()
	right.theme_type_variation = &"ListRowMeta"
	right.custom_minimum_size.x = VALUE_SLOT_PT * float(Builder.UNITS_PER_PT)
	right.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	right.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	right.text = value_text
	line.add_child(right)
	add_detail(line)


func set_trailing_content(control: Control) -> void:
	show_action = false
	%ActionSlot.get_parent().add_child(control)


func _ready() -> void:
	_size_row()
	var badge_offset := get_theme_constant("small_gap", "KitTokens")
	# Значок стихии лежит на раме в нижнем правом углу: лицо героя открыто (замечание владельца 03.12.2026).
	var badge_side := _metric("element_size") * 0.8
	%Element.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	%Element.offset_left = badge_offset - badge_side
	%Element.offset_right = badge_offset
	%Element.offset_top = badge_offset - badge_side
	%Element.offset_bottom = badge_offset
	_next_label.resized.connect(_fit_gain, CONNECT_DEFERRED)
	%Title.resized.connect(_fit_gain, CONNECT_DEFERRED)
	%Gain.resized.connect(_fit_gain, CONNECT_DEFERRED)
	_buff_row.mouse_filter = MOUSE_FILTER_IGNORE
	_buff_row.add_theme_constant_override("separation", 4)
	# Открытые усиления — справа от имени: подписи способности остаётся вся ширина строки.
	%Title.add_child(_buff_row)
	_buff_row.alignment = BoxContainer.ALIGNMENT_END
	_level_label.theme_type_variation = &"ListRowMeta"
	# Уровень — 14 Bold главным тоном: «Ур. 54» не серее имени (Св-76).
	_level_label.add_theme_color_override("font_color", get_theme_color("font_color", &"ListRowTitle"))
	_level_label.mouse_filter = MOUSE_FILTER_IGNORE
	_level_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_buff_row.add_child(_level_label)
	_buff_row.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_update_buffs()
	_next_mark.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_next_mark.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_next_mark.custom_minimum_size = Vector2.ONE * 15.0 * float(get_theme_constant("units_per_pt", "KitTokens"))
	_next_mark.mouse_filter = MOUSE_FILTER_IGNORE
	# Следующее усиление — своя строка под уроном: 13 Regular, без обрезки (Св-76).
	_next_row.name = "NextRow"
	_next_row.mouse_filter = MOUSE_FILTER_IGNORE
	_next_row.theme_type_variation = &"ListRowInline"
	_next_row.visible = false
	%Meta.get_parent().add_child(_next_row)
	_next_row.add_child(_next_mark)
	_next_label.mouse_filter = MOUSE_FILTER_IGNORE
	_next_label.size_flags_horizontal = SIZE_EXPAND_FILL
	_next_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_next_label.add_theme_font_override("font", get_theme_font("font", &"MetaSecondary"))
	var gold := get_theme_color("accent_gold", "KitTokens")
	_next_label.add_theme_color_override("font_color", Color(gold.r, gold.g, gold.b, 0.9))
	_next_row.add_child(_next_label)
	_setup_price_well()
	if reference_row:
		_use_overlay_progress()
	_progress.set_thin(true)
	_progress.set_text_visible(false)
	_progress.custom_minimum_size = Vector2(_metric("progress_width"), _metric("progress_height"))
	_progress_inset.add_theme_constant_override("margin_left", badge_offset)
	%Lock.set_state(&"locked")
	%ActionMark.set_state(&"loading")
	var empty_style := StyleBoxEmpty.new()
	for slot: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed", &"focus", &"disabled"]:
		%Action.add_theme_stylebox_override(slot, empty_style)
	%Action.pressed.connect(action_pressed.emit)
	if opens_preview:
		mouse_default_cursor_shape = CURSOR_POINTING_HAND
		focus_entered.connect(queue_redraw)
		focus_exited.connect(queue_redraw)
	%Price.minimum_size_changed.connect(_size_action)
	for event: Signal in [%Action.button_down, %Action.button_up, %Action.focus_entered, %Action.focus_exited,
			%Action.mouse_entered, %Action.mouse_exited]:
		event.connect(_refresh_action_visuals, CONNECT_DEFERRED)
	set_rarity(rarity)
	set_element(element)
	set_level(level)
	set_portrait(portrait)
	_apply_state()


func set_compact(compact: bool) -> void:
	# Строка эталона всегда 64 pt, в том числе в широком макете (Св-76).
	var variation := &"ListRowCompact" if compact and not reference_row else THEME_TYPE
	if theme_type_variation == variation:
		return
	theme_type_variation = variation
	if is_node_ready():
		_size_row()
		_update_state_caption()
		_update_action()
		_refresh_press_style()


func _size_row() -> void:
	custom_minimum_size.y = _metric("height")
	%PortraitBox.custom_minimum_size = Vector2.ONE * _metric("portrait_size")


func _update_state_caption() -> void:
	var copy := ""
	var gain := ""
	var icon: StringName = &""
	var role := &"ListRowMeta"
	var active_lang := _active_language()
	var show_progress := variant != RowVariant.WOUNDED and ability_progress >= 0.0 and state not in [State.EMPTY, State.LOADING]
	# Полоса накопления — только у найма при нехватке золота; у уровня полосы нет (Св-76).
	if reference_row and variant != RowVariant.HIRE:
		show_progress = false
	if not description.is_empty():
		copy = description
	elif STATE_CAPTION_KEYS.has(_resting_state):
		copy = Locale.tr_for(active_lang, STATE_CAPTION_KEYS[_resting_state])
		if not state_detail.is_empty() and _resting_state in [State.DISABLED, State.LOCKED, State.NOTIFICATION, State.EMPTY]:
			copy = state_detail
	elif variant == RowVariant.HIRE and not power_text.is_empty():
		# До найма — что герой даст отряду.
		copy = power_text
		icon = &"swords"
	elif variant == RowVariant.HIRE:
		copy = state_detail if not state_detail.is_empty() else Locale.tr_for(active_lang, "kit.state.awaiting_hire")
		role = &"ListRowMeta" if show_progress else &"ListRowHireStatus"
	elif variant == RowVariant.WOUNDED:
		copy = Locale.tr_for(active_lang, "kit.list_row.wounded")
		if not state_detail.is_empty():
			copy += ", " + state_detail
		icon = &"wounded"
		role = &"ListRowWoundedStatus"
	elif action_arrow and power_text.is_empty():
		# Строка перехода («Перейти»): подпись — описание цели, без значка статуса.
		copy = state_detail
	elif not power_text.is_empty():
		copy = power_text
		icon = &"palm" if marked else &"swords"
		if ability_ready and not state_detail.is_empty() and " → " not in power_text:
			copy = state_detail
			icon = &""
			role = &"ListRowAbilityMeta"
		elif " → " in power_text:
			copy = power_text.get_slice(" → ", 0)
			gain = "→ " + power_text.get_slice(" → ", 1)
			# ГДД 03 §23: подсказка о способности добавляется к строке прибавки, а не заменяет её.
			if ability_ready and not state_detail.is_empty() and next_ability.is_empty():
				gain += "  ✦ " + state_detail
	# Строка отряда: что и на каком уровне герой откроет дальше — отдельная третья строка.
	var tells_next := reference_row and variant != RowVariant.WOUNDED and not next_ability.is_empty() \
		and state not in [State.EMPTY, State.LOADING]
	_sync_buff_row()
	_next_row.visible = tells_next
	_next_label.text = next_ability if tells_next else ""
	_next_mark.visible = tells_next and next_icon != null
	%Gain.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	%StatusMark.visible = _resting_state in [State.NEW, State.NOTIFICATION]
	if %StatusMark.visible:
		%StatusMark.set_state(STATE_STYLES[_resting_state])
	_gain_text = gain
	%Gain.text = gain
	# Длинная подсказка обрезается, а не растягивает все строки списка.
	%Gain.clip_text = true
	%Gain.size_flags_horizontal = SIZE_EXPAND_FILL
	%Gain.visible = not gain.is_empty()
	_fit_gain()
	%StateCaption.language = active_lang
	%StateCaption.text = copy
	%StateCaption.size_flags_horizontal = SIZE_EXPAND_FILL if gain.is_empty() else SIZE_FILL
	%StateCaption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if gain.is_empty() else TextServer.AUTOWRAP_OFF
	%StateCaption.theme_type_variation = role
	# Урон — главная цифра строки: 15 pt Bold главным тоном, не серый вторичный (Св-76).
	var damage := reference_row and icon in [&"swords", &"palm"] and role == &"ListRowMeta"
	if damage:
		var units_now := float(get_theme_constant("units_per_pt", "KitTokens"))
		%StateCaption.add_theme_color_override("font_color", get_theme_color("font_color", &"ListRowTitle"))
		%StateCaption.add_theme_font_size_override("font_size", roundi(DAMAGE_PT * units_now * Builder.preview_text_scale()))
	else:
		%StateCaption.remove_theme_color_override("font_color")
		%StateCaption.remove_theme_font_size_override("font_size")
		if caption_fixed_pt > 0.0:
			%StateCaption.add_theme_font_size_override("font_size",
				roundi(caption_fixed_pt * float(get_theme_constant("units_per_pt", "KitTokens")) * Builder.preview_text_scale()))
	%Meta.visible = not copy.is_empty()
	# Доли ряда 3 относятся к силуэту. У мечей он занимает 117 px из 128 px PNG.
	var icon_ratio := 0.34 if variant == RowVariant.WOUNDED else 0.19 * 128.0 / 117.0
	%StatusIcon.custom_minimum_size = Vector2.ONE * roundf(_metric("height") * icon_ratio)
	# Место значка остаётся и без значка: подписи всех строк начинаются с одной вертикали.
	%StatusIcon.texture = get_theme_icon(icon, THEME_TYPE) if not icon.is_empty() else null
	# Мечи нарисованы умброй для костяной плашки; на сланце строки — тот же светлый тон, что у силы «Отряда».
	%StatusIcon.self_modulate = get_theme_color("icon_color", &"SquadPower") if icon == &"swords" else Color.WHITE
	# Строка «Перейти» без силы показывает описание вместо значка состояния (лист «Кристаллы: где взять»).
	%StatusIcon.visible = description.is_empty() and not (action_arrow and power_text.is_empty())
	_progress_inset.visible = show_progress
	var caption := _next_ability_label()
	caption.text = next_ability
	caption.visible = show_progress and not next_ability.is_empty() and not reference_row
	var units := float(get_theme_constant("units_per_pt", "KitTokens"))
	if reference_row:
		_place_overlay_progress()
		_next_label.add_theme_font_size_override("font_size",
			roundi((caption_fixed_pt if caption_fixed_pt > 0.0 else NEXT_PT) * units * Builder.preview_text_scale()))
	else:
		caption.theme_type_variation = &"Caption"
		caption.remove_theme_font_size_override("font_size")
		caption.offset_right = 52.0 * units
		caption.offset_top = -10.0 * units
		caption.offset_bottom = 10.0 * units
		_progress_inset.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		_progress_inset.add_theme_constant_override("margin_right", 0)
		_progress_inset.add_theme_constant_override("margin_bottom", 0)
		_progress_inset.remove_theme_constant_override("margin_top")
		# Схема S01d: подпись у конца тонкой линии, полоса короче на 52 pt.
		_progress.custom_minimum_size.x = _metric("progress_width") - (52.0 * units if caption.visible else 0.0)
	_progress.set_fraction(ability_progress)
	_progress.set_state(&"normal" if ability_ready or ability_progress >= 0.0 else &"empty")


static func _make_gray(saturation: float, brightness: float) -> ShaderMaterial:
	var material_gray := ShaderMaterial.new()
	material_gray.shader = preload("res://ui/kit/grayscale.gdshader")
	material_gray.set_shader_parameter("saturation", saturation)
	material_gray.set_shader_parameter("brightness", brightness)
	return material_gray


func _sync_buff_row() -> void:
	_buff_row.visible = _level_label.visible or (reference_row and variant == RowVariant.ACTIVE and not buffs.is_empty())


func _update_buffs() -> void:
	for icon in _buff_row.get_children():
		if icon == _level_label:
			continue
		_buff_row.remove_child(icon)
		icon.queue_free()
	for texture in buffs:
		var icon := TextureRect.new()
		icon.texture = texture
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.custom_minimum_size = Vector2.ONE * 15.0 * float(get_theme_constant("units_per_pt", "KitTokens"))
		icon.mouse_filter = MOUSE_FILTER_IGNORE
		_buff_row.add_child(icon)
	# Уровень — у правого края всех строк в одной колонке, значки усилений левее.
	_buff_row.move_child(_level_label, _buff_row.get_child_count() - 1)


func _update_action() -> void:
	var active_lang := _active_language()
	var copy := action_text
	var leading: StringName = &""
	var trailing: StringName = &""
	var name_of_action := Locale.tr_for(active_lang, "kit.list_row.upgrade")
	var counter := not status_counter.is_empty()
	# Хватает золота — охра, не хватает — сланец; вид действия говорит подпись («Нанять», «+1 ур.») — Св-76.
	var short := not shortage_text.is_empty() and not action_available and not action_offline and not counter
	var secondary := action_locked or not action_available or counter \
		or (variant == RowVariant.ACTIVE and power_text.is_empty() and not action_priced)
	_action_type = &"SecondaryButton" if secondary else &"PrimaryButton"
	%ActionLabel.theme_type_variation = ACTION_LABELS[variant]
	if action_locked:
		# Замок вместо цены: кнопка M тех же размеров, что у «+N ур.» (К1), подпись для доступности — в описании.
		name_of_action = Locale.tr_for(active_lang, "heroes.max.row_locked")
		# Подпись «Максимум» вместо замка, если её задал экран (реликвии, QA2 №21).
		copy = action_caption
		leading = &"" if not action_caption.is_empty() else &"lock"
	elif counter:
		# Не за золото: счётчик условия вместо цены, золотой цены нет.
		name_of_action = status_caption
		copy = status_counter
		leading = &"counter"
	elif action_priced and variant == RowVariant.ACTIVE and not action_text.is_empty():
		leading = &"gold"
		name_of_action = action_caption if not action_caption.is_empty() else name_of_action
	elif variant == RowVariant.HIRE:
		# Две строки: слово «Нанять» сверху, монета и цена снизу — кнопка остаётся 108 pt.
		name_of_action = Locale.tr_for(active_lang, "kit.button.primary.action")
		copy = action_text
		if not action_text.is_empty():
			leading = &"gold"
	elif variant == RowVariant.WOUNDED:
		name_of_action = Locale.tr_for(active_lang, "kit.list_row.heal")
		leading = &"heal"
		trailing = &"crystals"
	elif not power_text.is_empty() and not action_text.is_empty():
		# «+10 ур.» сверху, монета и цена снизу: стрелка и звезда ничего не говорили игроку.
		leading = &"gold"
		if not action_caption.is_empty():
			name_of_action = action_caption
	elif action_arrow:
		trailing = &"arrow"
	if short and leading == &"gold":
		name_of_action = Locale.tr_for(active_lang, "kit.list_row.short")
		copy = shortage_text
	if action_offline and not action_locked:
		leading = &""
		trailing = &""
	if state == State.LOADING:
		leading = &""
		trailing = &""
		copy = ""
	# Запрос в пути: кольцо стоит на месте значка валюты, подпись и цена остаются.
	var busy := action_busy and state != State.LOADING and not action_locked
	if busy:
		leading = &""
	%ActionMark.visible = state == State.LOADING or busy
	%ActionLabel.text = copy
	%ActionLabel.visible = not copy.is_empty()
	var two_line := (leading in [&"gold", &"counter"] or (action_offline and not action_locked) or (busy and not copy.is_empty())) and state != State.LOADING
	_well_active = two_line and not action_offline and reference_row
	%HireCaption.visible = two_line
	%HireCaption.language = active_lang
	%HireCaption.text = name_of_action
	%ActionStack.add_theme_constant_override("separation", 0)
	for label: Label in [%HireCaption, %ActionLabel]:
		label.remove_theme_font_size_override("font_size")
	var units := float(get_theme_constant("units_per_pt", "KitTokens"))
	if two_line:
		%HireCaption.add_theme_font_size_override("font_size", roundi((CAPTION_PT if reference_row else 12.0) * units * Builder.preview_text_scale()))
		%ActionLabel.add_theme_font_size_override("font_size", roundi((PRICE_PT if reference_row else 15.0) * units * Builder.preview_text_scale()))
	_apply_well()
	_action_base_size = %ActionLabel.get_theme_font_size("font_size")
	%Action.accessibility_name = Locale.tr_for(active_lang, "kit.state.loading") if state == State.LOADING else (
		(name_of_action + " " + copy).strip_edges() if two_line
		else copy if leading.is_empty() else (name_of_action + " " + copy).strip_edges())
	# Монета одного размера у найма и улучшения, вплотную к цене и по её центру.
	%ActionLeading.custom_minimum_size = Vector2.ONE * roundf(_metric("height") * (0.3 if leading in [&"gold", &"counter"] else (0.42 if action_locked else 0.24)))
	%ActionTrailing.custom_minimum_size = Vector2.ONE * roundf(_metric("height") * (0.34 * 128.0 / 117.0 if variant == RowVariant.WOUNDED else 0.32))
	%Price.add_theme_constant_override("separation", roundi(_metric("height") * (0.12 if variant == RowVariant.WOUNDED else 0.07)))
	_leading_key = leading
	_set_icon(%ActionLeading, leading)
	if leading == &"gold":
		%ActionLeading.texture = Money.icon(action_currency)
	elif leading == &"counter":
		%ActionLeading.visible = true
		%ActionLeading.texture = status_icon if status_icon != null else get_theme_icon(&"lock", THEME_TYPE)
	%ActionTrailing.flip_h = false
	if trailing == &"arrow":
		%ActionTrailing.visible = true
		%ActionTrailing.texture = ARROW
		%ActionTrailing.custom_minimum_size = Vector2.ONE * roundf(_metric("height") * 0.28)
	else:
		_set_icon(%ActionTrailing, trailing)
	_refresh_action_visuals()
	_size_action()


## Лунка цены: тёмная вставка из текстуры плиты кита (slate_slab_dark), α 0,85. Одинакова на охре и сланце.
func _setup_price_well() -> void:
	%PriceWell.add_theme_stylebox_override("panel", StyleBoxEmpty.new())


func _apply_well() -> void:
	var units := float(get_theme_constant("units_per_pt", "KitTokens"))
	var style: StyleBox = StyleBoxEmpty.new()
	if _well_active:
		var slab := get_theme_stylebox("normal", THEME_TYPE).duplicate() as StyleBox
		slab.content_margin_left = WELL_MARGIN_X_PT * units
		slab.content_margin_right = WELL_MARGIN_X_PT * units
		slab.content_margin_top = WELL_MARGIN_Y_PT * units
		slab.content_margin_bottom = WELL_MARGIN_Y_PT * units
		style = slab
	%PriceWell.add_theme_stylebox_override("panel", style)
	%PriceWell.self_modulate = Color(0.62, 0.66, 0.7, 0.88) if _well_active else Color.WHITE


func _size_action() -> void:
	# Кнопка строки — постоянные 108 pt (action_width): цена «50», «1.25K» и «Перейти» не двигают текст строки.
	var units := float(get_theme_constant("units_per_pt", "KitTokens"))
	var width := float(_metric("action_width"))
	# Поля внутри кнопки 10 pt с каждой стороны: цена не касается края плиты (замечание A9, 30.11.2026).
	# Отступ M одинаков для всех материалов: 13 pt (К1).
	var padding := 2.0 * 13.0 * units
	if _well_active:
		padding += 2.0 * WELL_MARGIN_X_PT * units
	_fit_action_label(width - padding)
	var body := Vector2(width, maxf(float(_metric("action_height")), ROW_ACTION_PT * units if reference_row else 0.0))
	var touch := float(get_theme_constant("touch_target", "KitTokens"))
	var target := body.max(Vector2.ONE * touch)
	%ActionSlot.custom_minimum_size = body
	%Action.size = target
	%Action.position = (body - target) * 0.5
	for part: Control in [%ActionFrame, %ActionFocus, %ActionCenter]:
		part.position = -%Action.position
		part.size = body


func _fit_action_label(available: float) -> void:
	var label: Label = %ActionLabel
	var price: HBoxContainer = %Price
	var base := _action_base_size if _action_base_size > 0 else label.get_theme_font_size("font_size")
	var font := label.get_theme_font("font")
	var font_size := base
	var others := 0.0
	var gaps := -1
	for child: Control in price.get_children():
		if child.visible:
			gaps += 1
			if child != label:
				others += child.get_combined_minimum_size().x
	others += maxi(0, gaps) * price.get_theme_constant("separation")
	# Цена по GDD 12 §4.1 — три значащие цифры и суффикс: размер подбирается по самой длинной форме,
	# поэтому «6» и «1.06ac» набраны одним кеглем во всех строках.
	var sample := label.text
	if _is_price_text(label.text):
		sample = PRICE_SAMPLE
	while font_size > roundi(base * MIN_ACTION_FONT_RATIO) and others + font.get_string_size(sample, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > available:
		font_size -= 1
	if font_size != label.get_theme_font_size("font_size"):
		label.add_theme_font_size_override("font_size", font_size)


## Самая широкая цена формата GDD 12 §4.1: «8.88» и двухбуквенный суффикс.
const PRICE_SAMPLE := "8.88am"


static func _is_price_text(text: String) -> bool:
	var clean := text.strip_edges()
	if clean.is_empty() or clean.length() > PRICE_SAMPLE.length():
		return false
	return clean.left(1).is_valid_int()


func _refresh_action_visuals() -> void:
	var button: Button = %Action
	button.set_meta(&"ochre", _action_type == &"PrimaryButton")
	var mode := button.get_draw_mode()
	var face := &"normal"
	var ink := &"font_color"
	var focused := button.has_focus(true) or _resting_state == State.FOCUS
	if button.disabled:
		face = &"disabled"
		ink = &"font_disabled_color"
	elif mode in [Button.DRAW_PRESSED, Button.DRAW_HOVER_PRESSED] or _resting_state == State.PRESSED:
		face = &"pressed"
		ink = &"font_pressed_color"
	elif mode == Button.DRAW_HOVER or _resting_state == State.HOVER:
		face = &"hover"
	elif focused:
		ink = &"font_focus_color"
	%ActionFrame.add_theme_stylebox_override("panel", get_theme_stylebox(face, _action_type))
	%ActionFocus.add_theme_stylebox_override("panel", get_theme_stylebox("focus", _action_type))
	%ActionFocus.visible = focused and not button.disabled
	var color := get_theme_color(ink, _action_type)
	if %HireCaption.visible:
		%HireCaption.add_theme_color_override("font_color", color)
	var active_primary: bool = _action_type == &"PrimaryButton" and not button.disabled
	%ActionLeading.self_modulate = color if active_primary and _leading_key != &"gold" else Color.WHITE
	if _well_active:
		# Цифры в лунке главным тоном (контраст ≈ 13:1 на охре и сланце); при нехватке — вторичным, монета серая.
		var bone := get_theme_color("font_color", &"ListRowTitle")
		var muted := button.disabled
		%ActionLabel.add_theme_color_override("font_color", get_theme_color("text_secondary", "KitTokens") if muted else bone)
		%ActionLeading.self_modulate = Color(0.62, 0.64, 0.66) if muted else Color.WHITE
	elif ink == &"font_color" and _action_type == &"PrimaryButton":
		%ActionLabel.remove_theme_color_override(ink)
	else:
		%ActionLabel.add_theme_color_override("font_color", color)


func _draw() -> void:
	if opens_preview and has_focus():
		draw_style_box(get_theme_stylebox("focus", "SecondaryButton"), Rect2(Vector2.ZERO, size))


func _gui_input(event: InputEvent) -> void:
	if state in [State.LOADING, State.EMPTY] or (_resting_state == State.LOCKED and not opens_preview) \
		or event.device == InputEvent.DEVICE_ID_EMULATION:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_pointer_button(MOUSE_POINTER, event.position, event.pressed, event.is_canceled())
	elif event is InputEventScreenTouch:
		_pointer_button(event.index, event.position, event.pressed, event.is_canceled())
	elif event is InputEventMouseMotion:
		_pointer_motion(MOUSE_POINTER, event.position)
	elif event is InputEventScreenDrag:
		_pointer_motion(event.index, event.position)
	elif event.is_action_released("ui_accept"):
		pressed.emit()
		accept_event()


func _pointer_button(source: int, position_in_row: Vector2, down: bool, canceled: bool) -> void:
	if down and not canceled:
		# Нажатие на кнопку цены — не нажатие строки, даже когда кнопка недоступна.
		if %ActionSlot.is_visible_in_tree() and %Action.get_global_rect().has_point(get_global_transform() * position_in_row):
			return
		if _press_source == NO_POINTER:
			_press_source = source
			_press_origin = position_in_row
			# Строка утопает и от касания расходится свет (R10); раскладка не двигается.
			HoverLight.press_down(self, get_global_transform() * position_in_row, true)
		return
	_pointer_motion(source, position_in_row)
	if source != _press_source:
		return
	_press_source = NO_POINTER
	if _resting_state in [State.HOVER, State.PRESSED, State.FOCUS]:
		_resting_state = State.NORMAL
	if canceled:
		HoverLight.press_cancel(self)
	else:
		HoverLight.press_up(self)
		_apply_state()
		pressed.emit()
		accept_event()
		return
	_apply_state()


func _pointer_motion(source: int, position_in_row: Vector2) -> void:
	if source != _press_source:
		return
	var offset := position_in_row - _press_origin
	if offset.length() <= PRESS_CANCEL_THRESHOLD:
		return
	# Сравниваем с точкой на пороге в той же точности Vector2, что и координаты события.
	var boundary := _press_origin + offset.limit_length(PRESS_CANCEL_THRESHOLD)
	if position_in_row != boundary:
		cancel_press()


## Покупка в строке: рамка портрета вспыхивает охрой на 250 мс (R10).
func flash_portrait() -> void:
	HoverLight.flash(%RarityFrame)


## Движение ушло в прокрутку или за строку: нажатие отпускается без действия (R10, F28).
func cancel_press() -> void:
	if _press_source == NO_POINTER:
		return
	_press_source = NO_POINTER
	if _resting_state in [State.HOVER, State.PRESSED, State.FOCUS]:
		_resting_state = State.NORMAL
	HoverLight.press_cancel(self)
	_apply_state()


## Строка следующего усиления: кегль уменьшается до 80 %, дальше многоточие. Прибавка «→ +32.5K» — число:
## сначала кегль до 75 %, затем короче мантисса, суффикс не режется (kit number_fit, №19).
## Уровень героя виден всегда (Св-76): места не хватает — прячутся только значки усилений, имя уменьшается
## до 75 % и дальше получает многоточие, но не наезжает на уровень.
func _fit_gain() -> void:
	# Подгон меняет кегль и поля, а это снова зовёт resized: тот же вход — тот же итог, второй проход не нужен.
	var key := [_next_label.text, _next_label.size, _next_row.visible, _gain_text, %Gain.size, %Gain.visible,
		%Title.text, %Title.size, _level_label.text, _level_label.visible, _buff_row.get_child_count(),
		reference_row, Builder.preview_text_scale()]
	if key == _fit_key:
		return
	_fit_key = key
	if _next_row.visible and _next_label.size.x > 0.0:
		var font := _next_label.get_theme_font("font")
		var base := roundi((caption_fixed_pt if caption_fixed_pt > 0.0 else NEXT_PT) * float(get_theme_constant("units_per_pt", "KitTokens")) * Builder.preview_text_scale())
		var needed := font.get_string_size(_next_label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, base).x
		var fitted := base
		if needed > _next_label.size.x:
			fitted = maxi(floori(base * 0.8), floori(base * _next_label.size.x / needed))
		if fitted != _next_label.get_theme_font_size("font_size"):
			_next_label.add_theme_font_size_override("font_size", fitted)
	_fit_gain_number()
	_fit_title()


func _fit_gain_number() -> void:
	var gain: Label = %Gain
	if not gain.visible or _gain_text.is_empty() or gain.size.x <= 0.0:
		return
	gain.remove_theme_font_size_override("font_size")
	var base := gain.get_theme_font_size("font_size")
	# Хвост подсказки способности («  ✦ …») обрезается краем, число перед ним — нет.
	var number := _gain_text.get_slice("  ✦ ", 0)
	var tail := _gain_text.substr(number.length())
	var fitted := NumberFit.fit(gain.get_theme_font("font"), number, base, gain.size.x)
	if tail.is_empty() or fitted.text != number or int(fitted.size) != base:
		tail = ""
	gain.text = String(fitted.text) + tail
	if int(fitted.size) != base:
		gain.add_theme_font_size_override("font_size", int(fitted.size))


func _fit_title() -> void:
	var title: Label = %Title
	var units := float(get_theme_constant("units_per_pt", "KitTokens"))
	var gap := 8.0 * units
	var level_width := _level_label.get_combined_minimum_size().x if _level_label.visible else 0.0
	var icons_width := 0.0
	var icons := 0
	for icon: Node in _buff_row.get_children():
		if icon != _level_label:
			icons_width += (icon as Control).custom_minimum_size.x
			icons += 1
	icons_width += float(_buff_row.get_theme_constant("separation")) * icons
	title.remove_theme_font_size_override("font_size")
	var font: Font = title.get_theme_font("font")
	var base := title.get_theme_font_size("font_size")
	var title_width := font.get_string_size(title.text, HORIZONTAL_ALIGNMENT_LEFT, -1, base).x
	var show_icons := icons > 0 and title_width + level_width + icons_width + gap <= title.size.x
	for icon: Node in _buff_row.get_children():
		if icon != _level_label:
			(icon as Control).visible = show_icons
	var reserved := level_width + (icons_width if show_icons else 0.0)
	_set_title_reserve(reserved + gap if reserved > 0.0 else 0.0)
	if not reference_row or title.size.x <= 0.0:
		return
	# Имя в одну строку: уменьшение до 75 %, затем многоточие в своём поле левее уровня.
	var room := title.size.x - (reserved + gap if reserved > 0.0 else 0.0)
	var font_size := base
	if title_fixed_pt > 0.0:
		font_size = roundi(title_fixed_pt * units * Builder.preview_text_scale())
	else:
		while font_size > roundi(base * NumberFit.MIN_RATIO) and font.get_string_size(title.text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > room:
			font_size -= 1
	if font_size != base:
		title.add_theme_font_size_override("font_size", font_size)
	title.autowrap_mode = TextServer.AUTOWRAP_OFF
	title.clip_text = true
	title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS


## Правое поле имени под уровнем и значками: текст имени кончается левее них.
func _set_title_reserve(reserve: float) -> void:
	var title: Label = %Title
	var current := title.get_theme_stylebox("normal")
	if current != null and is_equal_approx(current.content_margin_right, reserve):
		return
	var style: StyleBox = current.duplicate() if current != null else StyleBoxEmpty.new()
	style.content_margin_right = reserve
	title.add_theme_stylebox_override("normal", style)


## Полоса накопления строки эталона лежит поверх нижнего края текстовой колонки и высоты строке не прибавляет.
func _use_overlay_progress() -> void:
	if _overlay != null:
		return
	_overlay = Control.new()
	_overlay.name = "ProgressOverlay"
	_overlay.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_overlay)
	_progress_inset.reparent(_overlay, false)
	_progress_inset.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_progress_inset.size_flags_horizontal = Control.SIZE_FILL
	for side: String in ["left", "right", "top", "bottom"]:
		_progress_inset.add_theme_constant_override("margin_" + side, 0)
	_progress.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_place_overlay_progress()


func _place_overlay_progress() -> void:
	if _overlay == null:
		return
	var units := float(get_theme_constant("units_per_pt", "KitTokens"))
	var gap := float(get_theme_constant("separation", &"ListRowContent"))
	var thickness := float(_metric("progress_height"))
	_progress_inset.offset_left = float(_metric("portrait_size")) + gap
	_progress_inset.offset_right = -(float(_metric("action_width")) + gap)
	_progress_inset.offset_top = -thickness + 2.0 * units
	_progress_inset.offset_bottom = 2.0 * units
	_progress.custom_minimum_size = Vector2(0.0, thickness)


func _next_ability_label() -> Label:
	return _thin_caption()


## Подпись у конца тонкой линии (схема S01d, высота строки не меняется).
func _thin_caption() -> Label:
	var label := _progress.get_node_or_null("NextAbility") as Label
	if label != null:
		return label
	var units := float(get_theme_constant("units_per_pt", "KitTokens"))
	label = Label.new()
	label.name = "NextAbility"
	label.theme_type_variation = &"Caption"
	label.add_theme_color_override("font_color", get_theme_color("accent_gold", "KitTokens"))
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_progress.add_child(label)
	label.anchor_left = 1.0
	label.anchor_right = 1.0
	label.anchor_top = 0.5
	label.anchor_bottom = 0.5
	label.offset_left = 6.0 * units
	label.offset_right = 52.0 * units
	label.offset_top = -10.0 * units
	label.offset_bottom = 10.0 * units
	return label
