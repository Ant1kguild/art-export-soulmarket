## Кнопка оплаты (Св-80, замечание №22): плита — кнопка кита (охра — основная оплата, сланец — замена или нехватка),
## внутри своя строка: значок ресурса 24 pt в слоте 32 слева, название и запас под ним, справа цена.
## Одно нажатие — одно действие; до ответа сервера на месте цены кольцо ожидания, размер кнопки не меняется.
## Использование: `var button := PaymentButton.create(true); box.add_child(button); PaymentButton.show_payment(button, {...})`.
extends HBoxContainer

const Builder := preload("res://ui/theme/soulmarked_theme.gd")
const StateMarks := preload("res://ui/kit/state_marks.gd")
const StateMarksScene := preload("res://ui/kit/state_marks.tscn")
const Money := preload("res://ui/kit/money.gd")
const PrimaryScene := preload("res://ui/kit/button_primary.tscn")
const SecondaryScene := preload("res://ui/kit/button_secondary.tscn")
const UNIT := float(Builder.UNITS_PER_PT)
const HEIGHT_PT := 56
const ICON_PT := 24.0
const ICON_SLOT_PT := 32.0
const INSET_PT := 12.0
const PRICE_PT := 16.0
const RING_PT := 16.0
const CONTENT_NAME := "PaymentContent"

var _slot := CenterContainer.new()
var _icon := TextureRect.new()
var _copy := VBoxContainer.new()
var _title := Label.new()
var _detail := Label.new()
var _money: Money = Money.new()
var _ring: Control = StateMarksScene.instantiate()


## Кнопка кита нужного вида с этой строкой внутри.
static func create(primary: bool) -> Button:
	var button: Button = (PrimaryScene if primary else SecondaryScene).instantiate()
	button.frame_height_pt = HEIGHT_PT
	button.action_label = ""
	button.price = ""
	var content: Control = load("res://ui/kit/payment_button.gd").new()
	content.name = CONTENT_NAME
	button.add_child(content)
	return button


static func is_primary(button: Button) -> bool:
	return button.theme_type_variation == &"PrimaryButton"


## `{icon, title, detail, price, currency, state, short}`: state — normal, disabled или loading.
static func show_payment(button: Button, data: Dictionary) -> void:
	var content = button.get_node(CONTENT_NAME)
	var state: StringName = data.get("state", &"normal")
	# Плита кита: ожидание держит вид обычной кнопки, но не нажимается.
	button.set_state(&"disabled" if state == &"disabled" else &"normal")
	button.disabled = state != &"normal"
	content.call("_show", data, state)
	button.accessibility_name = ("%s %s %s" % [data.get("title", ""), data.get("detail", ""), data.get("price", "")]).strip_edges()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_constant_override("separation", roundi(8.0 * UNIT))
	_slot.custom_minimum_size = Vector2.ONE * ICON_SLOT_PT * UNIT
	_icon.custom_minimum_size = Vector2.ONE * ICON_PT * UNIT
	_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_slot.add_child(_icon)
	_copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_copy.alignment = BoxContainer.ALIGNMENT_CENTER
	_copy.add_theme_constant_override("separation", 0)
	_title.theme_type_variation = &"ListRowTitle"
	_detail.theme_type_variation = &"Caption"
	for label: Label in [_title, _detail]:
		label.clip_text = true
		label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		_copy.add_child(label)
	_money.size_pt = PRICE_PT
	_ring.set("mark", &"LoadingRing")
	_ring.set("mark_size", RING_PT)
	_ring.hide()
	for part: Control in [_slot, _icon, _copy, _title, _detail, _money, _ring]:
		part.mouse_filter = Control.MOUSE_FILTER_IGNORE
		part.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_copy.size_flags_vertical = Control.SIZE_FILL
	add_child(_slot)
	add_child(_copy)
	add_child(_money)
	add_child(_ring)


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	offset_left = INSET_PT * UNIT
	offset_right = -INSET_PT * UNIT


func _show(data: Dictionary, state: StringName) -> void:
	var button := get_parent() as Button
	var type := button.theme_type_variation
	var ink := button.get_theme_color(Builder.button_text_key(&"disabled" if state == &"disabled" else &"normal"), type)
	_icon.texture = data.get("icon") as Texture2D
	# Слот значка стоит и без рисунка: названия всех оплат начинаются с одной линии.
	StateMarks.apply_locked_look(_icon, state == &"disabled")
	_title.text = str(data.get("title", ""))
	_detail.text = str(data.get("detail", ""))
	_detail.visible = not _detail.text.is_empty()
	_title.add_theme_color_override("font_color", ink)
	_detail.add_theme_color_override("font_color", ink)
	var price := str(data.get("price", ""))
	_money.visible = not price.is_empty() and state != &"loading"
	_money.set_money(price, str(data.get("currency", "")))
	_money.ink = Money.SHORT_INK if bool(data.get("short", false)) and state != &"disabled" else ink
	_ring.visible = state == &"loading"
	if _ring.visible:
		_ring.call("set_state", &"loading")
