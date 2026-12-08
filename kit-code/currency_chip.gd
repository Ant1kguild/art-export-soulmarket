extends Button

signal state_rejected(state_name: String, message: String)

const Tip := preload("res://ui/kit/tip.gd")
const Builder = preload("res://ui/theme/soulmarked_theme.gd")
const NumberFormat = preload("res://core/number_format.gd")
const Locale = preload("res://core/locale.gd")
const DeviceSettings = preload("res://core/device_settings.gd")
const STATES := ["normal", "empty", "loading", "hover", "pressed", "focus", "disabled"]
# Разбор UI 29.11.2026, эталон battle-path.webp: плита 30 pt, круглое гнездо 36 pt с центром на левом торце
# выходит за плиту сверху и снизу, число сразу за гнездом, «+» — ячейка внутри правого торца плиты кристаллов.
const PLATE_HEIGHT_PT := 30
const MEDALLION_PT := 36.0
const ICON_RATIO := 0.74
const NUMBER_GAP_PT := 6.0
# Поле справа от числа 14 pt: 10 pt выглядели впритык к торцу (третий разбор 29.11.2026).
const RIGHT_PAD_PT := 14.0
# «+» — круглое гнездо на правом торце плиты кристаллов, зеркально значку слева; квадрат выбивался из стиля.
# QA2 №5: «+» — знак 16 pt в правом нижнем углу медальона кристалла; отдельной рамки нет, слот не растёт.
const PLUS_PT := 16.0
## Души: каменная чаша вместо круглого гнезда (рисунок soul_bowl, 44×40 pt), слева в слоте.
const BOWL_FULL := preload("res://assets/ui/icons/soul_bowl_full_2x.png")
const BOWL_EMPTY := preload("res://assets/ui/icons/soul_bowl_empty_2x.png")
const BOWL_SIZE_PT := Vector2(44.0, 40.0)
const TONGUE := preload("res://assets/ui/materials/badge_tongue_2x.png")
const SOUL_INK := Color("#CFE7FF")
const BALANCE_BASELINE_OFFSET_PT := 1
const Ink = preload("res://ui/kit/kit_ink.gd")
const CountUp = preload("res://ui/kit/count_up.gd")
## Жетон «+N» на кромке плашки (души пути, Св-73): высота и поля, pt.
## Язычок 56×20 pt: 12 pt над плитой, 8 pt на ней; поля 8 pt — сколотые торцы 9-slice.
const BADGE_HEIGHT_PT := 20.0
const BADGE_PAD_PT := 8.0
const BADGE_MIN_PT := 56.0
const BADGE_RAISE_PT := 12.0
const PULSE_SCALE := 1.08
const PULSE_SECONDS := 0.18
## «+» — рисунок значка, а не глиф шрифта: центр по чернилам в круглом гнезде (разбор S02).
const PLUS_ICON := preload("res://assets/ui/icons/system_plus.svg")
const PLUS_RATIO := 0.64
const NumberFit = preload("res://ui/kit/number_fit.gd")

# Размеры гнезда, просвета и полей слева и справа даны в пикселях эталона при высоте 79.
# Область текстуры ограничена силуэтом значка, чтобы прозрачные поля не меняли замер.
const CURRENCIES := {
	"gold": {
		"texture": preload("res://assets/ui/icons/currency_gold_2x.png"),
		"region": Rect2(6, 5, 115, 118),
		"icon_height": 53.0, "gap": 9.0, "padding": Vector2(14, 14), "font_role": &"GoldBalance",
	},
	"souls": {
		"texture": preload("res://assets/ui/icons/currency_souls_2x.png"),
		"region": Rect2(6, 5, 115, 118),
		"icon_height": 51.0, "gap": 12.0, "padding": Vector2(16, 19), "font_role": &"SoulBalance",
	},
	"glory": {
		"texture": preload("res://assets/ui/icons/currency_glory_2x.png"),
		"region": Rect2(5, 9, 117, 109),
		"icon_height": 51.0, "gap": 12.0, "padding": Vector2(16, 19), "font_role": &"SoulBalance",
	},
	"crystals": {
		"texture": preload("res://assets/ui/icons/currency_crystals_2x.png"),
		"region": Rect2(15, 5, 98, 118),
		"icon_height": 60.0, "gap": 18.0, "padding": Vector2(18, 20), "font_role": &"CrystalBalance",
	},
	"rank_dust": {
		"texture": preload("res://assets/ui/icons/currency_rank_dust_2x.png"),
		"region": Rect2(4, 17, 120, 94),
		"icon_height": 44.0, "gap": 14.0, "padding": Vector2(18, 20), "font_role": &"SoulBalance",
	},
	"abyss_shards": {
		"texture": preload("res://assets/ui/icons/currency_abyss_shards_2x.png"),
		"region": Rect2(14, 4, 100, 120),
		"icon_height": 63.0, "gap": 21.0, "padding": Vector2(19, 24), "font_role": &"AbyssShardBalance",
	},
	"market_coins": {
		"texture": preload("res://assets/ui/icons/currency_market_coins_2x.png"),
		"region": Rect2(5, 5, 118, 118),
		"icon_height": 47.0, "gap": 16.0, "padding": Vector2(21, 19), "font_role": &"MarketCoinBalance",
	},
}

@export var disabled_reason := "kit.currency_chip.balance_unavailable"
@export var exact_balance := false
@export var hover_slab: StyleBoxTexture
@export var hover_plus: StyleBoxTexture
@export var show_plus := true
## Ширина слота в pt; 0 — по содержимому (прежнее поведение). Со слотом плашка не меняет ширину
## от числа: длинное число уменьшается до 75 % роли, затем короче мантисса; суффикс не режется (number_fit).
@export var slot_width_pt := 0:
	set(value):
		slot_width_pt = maxi(0, value)
		if is_node_ready():
			_update_value()

var _requested_state := "normal"
var _state := "normal"
var _currency := "gold"
var _amount := 0
## Готовая строка баланса (GDD 12 Ч-7) для чисел вне int64; пустая — число из _amount.
var _amount_text := ""
var _exact_text := ""
var _content_width := 0.0
var _icon_only := false
## Рост числа: показанная строка между шагами; пустая — показана итоговая.
var _count := CountUp.new()
var _anim_text := ""
var _settled: Dictionary = {}
var _pulse: Tween
var _badge: PanelContainer
var _badge_label: Label
var _badge_text := ""
var _bowl: TextureRect

@onready var _plate: Panel = $Plate
@onready var _slab := _plate.get_theme_stylebox("panel")
@onready var _icon: TextureRect = $Plate/Icon
@onready var _number: Label = $Plate/Number
@onready var _plus: Panel = $Plus
@onready var _plus_stone := _plus.get_theme_stylebox("panel")
@onready var _glyph: TextureRect = $Plus/Glyph


func _enter_tree() -> void:
	DeviceSettings.shared().changed.connect(_on_device_settings_changed)
	Locale.bind_language(self, _on_language_changed, false)
	if is_node_ready():
		_update_value()


func _exit_tree() -> void:
	DeviceSettings.shared().changed.disconnect(_on_device_settings_changed)
	Locale.unbind_language(self, _on_language_changed)


func _on_device_settings_changed(_settings: Dictionary) -> void:
	if is_node_ready():
		_update_value()


func _on_language_changed(_code: String) -> void:
	if is_node_ready():
		_update_value()


func _ready() -> void:
	# Корень принимает нажатия, поверхности принадлежат плите и знаку.
	var blank := StyleBoxEmpty.new()
	for slot in ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]:
		add_theme_stylebox_override(slot, blank)
	$Focus.add_theme_stylebox_override("panel", get_theme_stylebox("focus", "SecondaryButton"))
	resized.connect(_layout_content)
	set_process(false)
	for event: Signal in [mouse_entered, mouse_exited, focus_entered, focus_exited, button_down, button_up]:
		event.connect(_sync_interaction, CONNECT_DEFERRED)
	_update_currency()
	_show_state(_requested_state)


func get_states() -> PackedStringArray:
	return PackedStringArray(STATES)


func set_state(state_name: String) -> bool:
	if state_name not in STATES:
		var message := Locale.tr_key("kit.currency_chip.unknown_state", {"state": state_name})
		push_error(message)
		state_rejected.emit(state_name, message)
		return false
	_requested_state = state_name
	_state = state_name
	if is_node_ready():
		_show_state(state_name)
	return true


func get_state() -> String:
	return _state


func get_currencies() -> PackedStringArray:
	return PackedStringArray(CURRENCIES.keys())


func set_currency(id: String) -> bool:
	if not CURRENCIES.has(id):
		push_error(Locale.tr_key("kit.currency_chip.unknown_currency", {"currency": id}))
		return false
	_currency = id
	if is_node_ready():
		_update_currency()
	return true


func get_currency() -> String:
	return _currency


func set_amount(value: int) -> void:
	_stop_count()
	_amount = value
	_amount_text = ""
	_exact_text = ""
	if is_node_ready():
		_update_value()


func get_amount() -> int:
	return _amount


## Баланс готовой строкой (GDD 12 Ч-7): сервер присылает точное число мантиссой и порядком,
## клиент только показывает короткую запись и не пропускает её через int или float.
## exact — точная запись для подсказки; пустая — та же строка.
func set_amount_text(text: String, exact := "") -> void:
	_stop_count()
	_settled = {}
	_amount_text = text
	_exact_text = exact if not exact.is_empty() else text
	if is_node_ready():
		_update_value()


## Баланс числом BigNum с ростом при начислении (Св-83): число бежит 0,45 с, плашка пульсирует 0,18 с.
## Первое значение, уменьшение и скрытая плашка меняют число сразу. Слот и ширина не меняются.
func set_amount_value(value: Variant, exact := "", animate := true) -> void:
	var target := CountUp.to_big(value)
	if target.is_empty():
		set_amount_text(NumberFormat.format(value, "own"), exact)
		return
	var from: Dictionary = _count.current() if _count.running else _settled
	_stop_count()
	_amount_text = NumberFormat.format(target, "own")
	_exact_text = exact if not exact.is_empty() else _amount_text
	_amount = 0
	var grew := animate and not from.is_empty() and is_visible_in_tree() and _state not in ["disabled", "loading", "empty"] \
		and _count.start(from, target, _now())
	_settled = target
	if grew:
		_anim_text = NumberFormat.format(from, "own")
		set_process(true)
		pulse()
	if is_node_ready():
		_update_value()


## Пульс плашки 1,0 → 1,08 → 1,0 за 0,18 с: слот не меняется, масштаб идёт от центра.
func pulse() -> void:
	if not is_inside_tree():
		return
	if _pulse != null and _pulse.is_valid():
		_pulse.kill()
	pivot_offset = size * 0.5
	_pulse = create_tween()
	_pulse.tween_property(self, "scale", Vector2.ONE * PULSE_SCALE, PULSE_SECONDS * 0.5).set_ease(Tween.EASE_OUT)
	_pulse.tween_property(self, "scale", Vector2.ONE, PULSE_SECONDS * 0.5).set_ease(Tween.EASE_IN)


## Жетон «+N» на верхней кромке плашки у правого торца. Пустая строка прячет его.
func set_badge_text(text: String) -> void:
	_badge_text = text
	if is_node_ready():
		_update_badge()


func get_badge_text() -> String:
	return _badge_text


func _now() -> float:
	return Time.get_ticks_msec() / 1000.0


func _stop_count() -> void:
	_count.stop()
	_anim_text = ""
	set_process(false)


func _process(_delta: float) -> void:
	if not _count.running:
		_stop_count()
		_update_value()
		return
	var next := _count.sample(_now())
	if next.is_empty():
		return
	if _count.running:
		_anim_text = NumberFormat.format(next, "own")
		_number.text = _anim_text
		_fit_number()
	else:
		_stop_count()
		_update_value()


func get_amount_text() -> String:
	return _amount_text


## Одиночный значок валюты (строки источников, цена) стоит в том же круглом гнезде, что и у плашки,
## с поправкой по центру масс рисунка: кристалл тяжелее внизу и без неё висел низко.
func set_icon_only(value: bool) -> void:
	_icon_only = value
	if is_node_ready():
		_show_state(_state)


func is_icon_only() -> bool:
	return _icon_only


func get_exact_text() -> String:
	if not _amount_text.is_empty():
		return _exact_text
	return str(_amount).replace("-", "−")


func _get_minimum_size() -> Vector2:
	var currency: Dictionary = CURRENCIES[_currency]
	var role: StringName = currency.font_role
	var font := get_theme_font("font", role)
	var font_size := get_theme_font_size("font_size", role)
	var number_width := font.get_string_size(_balance_text(), HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var units := get_theme_constant("units_per_pt", Builder.TOKEN_TYPE)
	var touch := float(get_theme_constant("touch_target", Builder.TOKEN_TYPE))
	if _icon_only:
		return Vector2(maxf(touch, MEDALLION_PT * units), touch)
	if slot_width_pt > 0:
		return Vector2(slot_width_pt * units, touch)
	var content_width := (_lead_pt() + NUMBER_GAP_PT + RIGHT_PAD_PT) * units + number_width
	return Vector2(ceilf(content_width + _shop_width()), touch)


func _round_plus_style(brightness: float) -> StyleBoxTexture:
	# Гнездо «+» — тот же медальон, что держит значок валюты слева.
	var style := StyleBoxTexture.new()
	style.texture = $Plate/Medallion.texture
	style.modulate_color = Color(brightness, brightness, brightness)
	return style


func _update_currency() -> void:
	var currency: Dictionary = CURRENCIES[_currency]
	var icon_region := AtlasTexture.new()
	icon_region.atlas = currency.texture
	icon_region.region = currency.region
	icon_region.filter_clip = true
	_icon.texture = icon_region
	_number.theme_type_variation = currency.font_role
	_plus.visible = _has_plus()
	_update_value()


func _shop_width() -> float:
	var units := get_theme_constant("units_per_pt", Builder.TOKEN_TYPE)
	return 0.0


## Ширина левого значка слота: чаша душ шире круглого гнезда.
func _lead_pt() -> float:
	return BOWL_SIZE_PT.x if _uses_bowl() else MEDALLION_PT


func _uses_bowl() -> bool:
	return _currency == "souls" and not _icon_only


## Души 0: чаша пустая, «0» приглушён (QA2 №5). Жетон пути на это не влияет.
func is_empty_souls() -> bool:
	return _uses_bowl() and _state in ["normal", "hover", "pressed", "focus"] and _balance_text() == "0"


func _has_plus() -> bool:
	return show_plus and _currency == "crystals" and not _icon_only


func _layout_content() -> void:
	var units := get_theme_constant("units_per_pt", Builder.TOKEN_TYPE)
	var currency: Dictionary = CURRENCIES[_currency]
	var medallion := MEDALLION_PT * units
	var plate_height := PLATE_HEIGHT_PT * units
	var shift := Builder.PRESS_SHIFT_PT * units if _state == "pressed" else 0
	# Плита начинается под центром гнезда; гнездо и значок — дети плиты и выступают за её левый торец.
	var left := floorf((_content_width - medallion) * 0.5) if _icon_only else 0.0
	_plate.position = Vector2(left + medallion * 0.5, floorf((size.y - plate_height) * 0.5))
	# У кристаллов плита кончается под центром гнезда «+», как слева под центром значка.
	_plate.size = Vector2(_content_width - medallion * 0.5 - _shop_width() * 0.5, plate_height)
	var medallion_position := Vector2(-medallion * 0.5, (plate_height - medallion) * 0.5)
	$Plate/Medallion.size = Vector2.ONE * medallion
	$Plate/Medallion.position = medallion_position
	$Plate/Socket.position = medallion_position - Vector2.ONE * units
	$Plate/Socket.size = Vector2.ONE * (medallion + units * 2)
	var region: Rect2 = currency.region
	var icon_height := medallion * ICON_RATIO
	_icon.size = Vector2(icon_height * region.size.x / region.size.y, icon_height)
	_icon.position = medallion_position + (Vector2.ONE * medallion - _icon.size) * 0.5 + Vector2(0, shift)
	_icon.position = (_icon.position + Ink.ink_shift(_icon.texture) * _icon.size).round()
	_number.position = Vector2((_lead_pt() - MEDALLION_PT * 0.5 + NUMBER_GAP_PT) * units, shift + BALANCE_BASELINE_OFFSET_PT * units)
	_number.size = Vector2(_plate.size.x - _number.position.x - RIGHT_PAD_PT * units, plate_height)
	var plus_side := PLUS_PT * units
	_plus.position = (_plate.position + medallion_position + Vector2.ONE * (medallion - plus_side * 0.85)).round()
	_place_bowl(medallion_position, plate_height, shift, units)
	_plus.size = Vector2.ONE * plus_side
	var glyph_side := roundf(plus_side * PLUS_RATIO)
	Ink.place_centered(_glyph, Rect2((Vector2.ONE * (plus_side - glyph_side) * 0.5).floor() + Vector2(0, shift),
		Vector2.ONE * glyph_side))
	$Focus.position = _plate.position
	$Focus.size = _plate.size
	_update_badge()
	if _icon_only:
		$Focus.position = _plate.position + medallion_position
		$Focus.size = Vector2.ONE * medallion


func _place_bowl(medallion_position: Vector2, plate_height: float, shift: float, units: float) -> void:
	var on := _uses_bowl()
	$Plate/Medallion.visible = not on
	$Plate/Socket.visible = not on
	_icon.visible = not on
	if not on:
		if _bowl != null:
			_bowl.hide()
		return
	if _bowl == null:
		_bowl = TextureRect.new()
		_bowl.name = "Bowl"
		_bowl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_bowl.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_bowl.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_plate.add_child(_bowl)
	_bowl.show()
	_bowl.texture = BOWL_EMPTY if is_empty_souls() else BOWL_FULL
	_bowl.size = BOWL_SIZE_PT * units
	_bowl.position = Vector2(-MEDALLION_PT * 0.5 * units, (plate_height - _bowl.size.y) * 0.5 + units + shift).round()


func _sync_interaction() -> void:
	if _requested_state != "normal":
		return
	var next := "focus" if has_focus(true) else "normal"
	match get_draw_mode():
		DRAW_PRESSED, DRAW_HOVER_PRESSED:
			next = "pressed"
		DRAW_HOVER:
			next = "hover"
	if next != _state:
		_show_state(next)


func _show_state(state_name: String) -> void:
	_state = state_name
	disabled = state_name in ["disabled", "loading"]
	var style := _slab
	if state_name == "hover":
		style = hover_slab
	elif state_name in ["pressed", "disabled"]:
		style = get_theme_stylebox(state_name, "SecondaryButton")
	_plate.add_theme_stylebox_override("panel", StyleBoxEmpty.new() if _icon_only else style)
	_number.visible = not _icon_only
	_plus.visible = _has_plus()
	$Focus.visible = state_name == "focus"
	_plus.add_theme_stylebox_override("panel", _round_plus_style(1.0))
	_icon.self_modulate = get_theme_color("text_disabled", Builder.TOKEN_TYPE) if disabled else Color.WHITE
	_glyph.self_modulate = _icon.self_modulate
	_update_value()


func _balance_text() -> String:
	match _state:
		"loading": return "…"
		"empty": return "0"
	if not _anim_text.is_empty():
		return _anim_text
	if not _amount_text.is_empty():
		return _exact_text if exact_balance else _amount_text
	return get_exact_text() if exact_balance else NumberFormat.format(str(_amount), "own")


func _update_value() -> void:
	var hint := ""
	_number.text = _balance_text()
	match _state:
		"loading": hint = ""
		"empty": hint = ""
		"disabled": hint = Locale.tr_key(disabled_reason) if Locale.has_key(disabled_reason) else disabled_reason
		_: hint = get_exact_text()
	accessibility_description = hint
	var muted := is_empty_souls()
	_number.add_theme_color_override("font_color", get_theme_color(
		"text_secondary" if _state == "disabled" else ("text_disabled" if muted else "text_primary"), Builder.TOKEN_TYPE))
	# Точное число — новое сведение, только если короткая запись его теряет (К3).
	Tip.bind(self, hint, [_number.text])
	# Зона нажатия лежит поверх плашки и показывает её же точное число.
	if has_node("HitTarget"):
		Tip.bind(get_node("HitTarget") as Control, hint, [_number.text])
	var minimum := _get_minimum_size()
	_content_width = minimum.x
	custom_minimum_size = minimum
	_fit_number()
	_layout_content()


## Со слотом число не раздвигает плашку: шрифт уменьшается до 75 % роли, затем мантисса теряет знаки,
## суффикс порядка остаётся всегда (kit number_fit, №41). Промежуточные числа роста идут тем же путём.
func _fit_number() -> void:
	_number.remove_theme_font_size_override("font_size")
	_number.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	_number.clip_text = false
	if slot_width_pt <= 0 or _icon_only:
		return
	var units := get_theme_constant("units_per_pt", Builder.TOKEN_TYPE)
	var room := slot_width_pt * units - (_lead_pt() + NUMBER_GAP_PT + RIGHT_PAD_PT) * units
	var role: StringName = CURRENCIES[_currency].font_role
	NumberFit.apply(_number, _balance_text(), get_theme_font_size("font_size", role), room)


## Жетон «+N» — каменный язычок цветом души, справа сверху: 12 pt над плитой, 8 pt на ней. Растёт влево
## вокруг текста, правый торец стоит у торца слота; ширину слота жетон не меняет.
func _update_badge() -> void:
	if _badge_text.is_empty() or _icon_only:
		if _badge != null:
			_badge.hide()
		return
	var units := get_theme_constant("units_per_pt", Builder.TOKEN_TYPE)
	if _badge == null:
		_badge = PanelContainer.new()
		_badge.name = "Badge"
		_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var face := StyleBoxTexture.new()
		face.texture = TONGUE
		face.texture_margin_left = 16.0
		face.texture_margin_right = 16.0
		face.content_margin_left = BADGE_PAD_PT * units
		face.content_margin_right = BADGE_PAD_PT * units
		face.content_margin_top = 0
		face.content_margin_bottom = 0
		_badge.add_theme_stylebox_override("panel", face)
		_badge_label = Label.new()
		_badge_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_badge_label.theme_type_variation = &"SoulBalance"
		_badge_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_badge_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_badge_label.add_theme_color_override("font_color", SOUL_INK)
		_badge_label.add_theme_color_override("font_outline_color", Color("#0A1114"))
		_badge_label.add_theme_constant_override("outline_size", units)
		_badge_label.add_theme_font_size_override("font_size", roundi(12.0 * units))
		_badge.add_child(_badge_label)
		add_child(_badge)
	_badge_label.text = _badge_text
	_badge.show()
	_badge.custom_minimum_size = Vector2(BADGE_MIN_PT * units, BADGE_HEIGHT_PT * units)
	_badge.reset_size()
	var width := minf(maxf(_badge.size.x, BADGE_MIN_PT * units), _content_width - 8.0 * units)
	_badge.size = Vector2(width, BADGE_HEIGHT_PT * units)
	_badge.position = Vector2(_content_width - width, _plate.position.y - BADGE_RAISE_PT * units).round()
