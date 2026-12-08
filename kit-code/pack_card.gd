## Карточка набора витрины (Р-5): обложка, название, фраза «что внутри», выгода, цена на кнопке «Купить».
## Слот фиксирован: ширину задаёт витрина (`set_slot_width_pt`), высота одна на все состояния — строки
## резервируются, текст уменьшается или обрезается внутри слота (пункт 14 приёмки).
## Касание обложки или фразы — «Что внутри» (`inside_requested`); кнопка — покупка (`buy_requested`).
extends PanelContainer

signal inside_requested
signal buy_requested
signal sources_requested(currency: String)

const Locale := preload("res://core/locale.gd")
const Money := preload("res://ui/kit/money.gd")
const Primary := preload("res://ui/kit/button_primary.tscn")
const Showcase := preload("res://core/pack_showcase.gd")
const Frame := preload("res://ui/kit/window_frame.gd")
const UNIT := Frame.UNIT
## Поля внутри карточки даёт рамка кита `ListRow`; свои поля — только малый зазор вокруг содержимого.
const PAD_PT := 2.0
const GAP_PT := 4.0
const COVER_RATIO := 0.5
## Поля рамки кита ListRow (inset_x 8 и inset_y 6 с каждой стороны), pt; высота кнопки слота L.
const FRAME_X_PT := 16.0
const FRAME_Y_PT := 12.0
const BUTTON_PT := 56.0
## Высоты зарезервированных строк, pt: название, фраза (три строки), выгода, состояние.
const TITLE_PT := 22.0
const PHRASE_PT := 48.0
const SAVING_PT := 16.0
## Строка состояния («Нужно ещё N. Где взять») — две строки в своём слоте; кегль не ниже нижней границы кита (12 pt).
const STATE_LINES := 2
const STATE_PT := 32.0
const STATE_MIN_PT := 12.0
const MIN_FONT_RATIO := 0.7
const BADGE_KEYS := {"best_value": "pack_vendor.badge.best_value", "select": "pack_vendor.badge.select"}

var _model: Dictionary = {}
var _width_pt := 150.0
var _cover := TextureRect.new()
var _cover_holder := Control.new()
var _badge := PanelContainer.new()
var _badge_icon := TextureRect.new()
var _badge_label := Label.new()
var _title := Label.new()
var _count := Label.new()
var _extra_a := Label.new()
var _extra_b := Label.new()
var _saving := Label.new()
var _state := Button.new()
var _buy: Button
var _tap := Button.new()
var _locked := false


func _init() -> void:
	theme_type_variation = &"ListRow"
	mouse_filter = Control.MOUSE_FILTER_PASS
	clip_contents = true


func _ready() -> void:
	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_PASS
	box.add_theme_constant_override("separation", roundi(GAP_PT * UNIT))
	var margin := MarginContainer.new()
	for side: String in ["left", "top", "right", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, roundi(PAD_PT * UNIT))
	add_child(margin)
	margin.add_child(box)

	_cover_holder.clip_contents = true
	_cover_holder.mouse_filter = Control.MOUSE_FILTER_PASS
	_cover.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_cover.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_cover.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cover.set_anchors_preset(Control.PRESET_FULL_RECT)
	_cover_holder.add_child(_cover)
	var badge_back := StyleBoxFlat.new()
	badge_back.bg_color = Color(0.05, 0.09, 0.1, 0.78)
	badge_back.set_corner_radius_all(roundi(4.0 * UNIT))
	badge_back.set_content_margin_all(roundi(2.0 * UNIT))
	badge_back.content_margin_left = roundi(4.0 * UNIT)
	badge_back.content_margin_right = roundi(6.0 * UNIT)
	_badge.add_theme_stylebox_override("panel", badge_back)
	_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var badge_row := HBoxContainer.new()
	badge_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge_row.add_theme_constant_override("separation", roundi(2.0 * UNIT))
	_badge_icon.custom_minimum_size = Vector2.ONE * 16.0 * UNIT
	_badge_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_badge_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_badge_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_badge_label.theme_type_variation = &"LabelSmall"
	_badge_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge_row.add_child(_badge_icon)
	badge_row.add_child(_badge_label)
	_badge.add_child(badge_row)
	_badge.position = Vector2(4.0, 4.0) * UNIT
	_cover_holder.add_child(_badge)
	box.add_child(_cover_holder)

	for label: Label in [_title, _count, _extra_a, _extra_b, _saving]:
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.clip_text = true
		label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title.theme_type_variation = &"ListRowTitle"
	_count.theme_type_variation = &"WindowMessage"
	_extra_a.theme_type_variation = &"ListRowMeta"
	_extra_b.theme_type_variation = &"ListRowMeta"
	_saving.theme_type_variation = &"ListRowMeta"
	_title.custom_minimum_size.y = TITLE_PT * UNIT
	_saving.custom_minimum_size.y = SAVING_PT * UNIT
	_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var phrase := VBoxContainer.new()
	phrase.mouse_filter = Control.MOUSE_FILTER_IGNORE
	phrase.add_theme_constant_override("separation", 0)
	phrase.custom_minimum_size.y = PHRASE_PT * UNIT
	phrase.add_child(_count)
	phrase.add_child(_extra_a)
	phrase.add_child(_extra_b)
	box.add_child(_title)
	box.add_child(phrase)
	box.add_child(_saving)

	_state.flat = true
	_state.focus_mode = Control.FOCUS_ALL
	_state.add_theme_font_override("font", get_theme_font("font", &"LabelSmall"))
	_state.alignment = HORIZONTAL_ALIGNMENT_LEFT
	_state.clip_text = true
	_state.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_state.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_state.custom_minimum_size.y = STATE_PT * UNIT
	_state.pressed.connect(func() -> void: sources_requested.emit(str(_model.get("currency", ""))))
	box.add_child(_state)

	_buy = Primary.instantiate() as Button
	_buy.compact_label = true
	_buy.stack_price = true
	_buy.frame_height_pt = int(BUTTON_PT)
	_buy.price = ""
	_buy.pressed.connect(buy_requested.emit)
	box.add_child(_buy)

	# Касание обложки и фразы «что внутри»: прозрачная кнопка поверх верхней половины карточки.
	_tap.flat = true
	_tap.focus_mode = Control.FOCUS_ALL
	_tap.mouse_filter = Control.MOUSE_FILTER_STOP
	_tap.modulate.a = 0.0
	_tap.pressed.connect(inside_requested.emit)
	_cover_holder.add_child(_tap)
	_tap.set_anchors_preset(Control.PRESET_FULL_RECT)
	_apply()


## Ширина слота карточки в pt: от неё считаются обложка и кнопка.
func set_slot_width_pt(width_pt: float) -> void:
	_width_pt = width_pt
	custom_minimum_size = Vector2(_width_pt, 0.0) * UNIT
	if is_node_ready():
		_apply()


## Высота слота при данной ширине, pt: одна для всех состояний.
static func slot_height_pt(width_pt: float) -> float:
	var inner := width_pt - 2.0 * PAD_PT - FRAME_X_PT
	return 2.0 * PAD_PT + FRAME_Y_PT + inner * COVER_RATIO + TITLE_PT + PHRASE_PT + SAVING_PT + STATE_PT \
		+ BUTTON_PT + 5.0 * GAP_PT


## model: {pack_id, title, count, extra (до двух строк), saving, badge, currency, price, missing, state (Showcase.Card),
## unlock_stage, enabled, loading}. Все тексты — готовые строки на языке клиента.
func set_model(model: Dictionary) -> void:
	_model = model
	if is_node_ready():
		_apply()


func buy_button() -> Button:
	return _buy


func inside_button() -> Button:
	return _tap


## Ширина содержимого в pt: слот минус поля рамки кита и зазор.
func inner_width_pt() -> float:
	return _width_pt - FRAME_X_PT - 2.0 * PAD_PT


func _apply() -> void:
	if _model.is_empty():
		return
	var inner := inner_width_pt()
	var locked_now := int(_model.get("state", Showcase.Card.AFFORDABLE)) == Showcase.Card.LOCKED
	add_theme_stylebox_override("panel", get_theme_stylebox(&"locked" if locked_now else &"normal", &"ListRow"))
	custom_minimum_size = Vector2(_width_pt, slot_height_pt(_width_pt)) * UNIT
	_cover_holder.custom_minimum_size = Vector2(inner, inner * COVER_RATIO) * UNIT
	var path: String = Showcase.cover_path(str(_model.get("pack_id", "")))
	_cover.texture = load(path) as Texture2D if not path.is_empty() else null
	_locked = int(_model.get("state", Showcase.Card.AFFORDABLE)) == Showcase.Card.LOCKED
	_cover.modulate = Color(0.55, 0.55, 0.6) if _locked else Color.WHITE
	var badge_id := str(_model.get("badge", ""))
	_badge.visible = not badge_id.is_empty()
	if _badge.visible:
		var icon_path := Showcase.badge_icon_path(badge_id)
		_badge_icon.texture = load(icon_path) as Texture2D if ResourceLoader.exists(icon_path) else null
		_badge_label.text = Locale.tr_key(BADGE_KEYS.get(badge_id, ""))
	_title.text = str(_model.get("title", ""))
	_count.text = str(_model.get("count", ""))
	var extra: Array = _model.get("extra", [])
	_extra_a.text = str(extra[0]) if extra.size() > 0 else ""
	_extra_b.text = str(extra[1]) if extra.size() > 1 else ""
	_fit(_extra_a, inner)
	_fit(_extra_b, inner)
	_saving.text = str(_model.get("saving", ""))
	_fit(_title, inner)
	_fit(_count, inner)
	_fit(_saving, inner)
	var card_state: int = int(_model.get("state", Showcase.Card.AFFORDABLE))
	_state.text = str(_model.get("note", ""))
	_state.disabled = card_state != Showcase.Card.SHORT
	_state.mouse_filter = Control.MOUSE_FILTER_STOP if card_state == Showcase.Card.SHORT else Control.MOUSE_FILTER_IGNORE
	_state.focus_mode = Control.FOCUS_ALL if card_state == Showcase.Card.SHORT else Control.FOCUS_NONE
	for color_name: String in ["font_color", "font_disabled_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		_state.add_theme_color_override(color_name, get_theme_color("font_color", &"LabelSmall"))
	_fit_lines(_state, inner - 4.0, &"LabelSmall", STATE_LINES, STATE_MIN_PT)
	_buy.set_frame_width_pt(roundi(inner))
	_buy.action_label = "pack_vendor.buy"
	_buy.currency = str(_model.get("currency", "crystals"))
	_buy.price = str(_model.get("price", ""))
	_buy.price_short = false
	var loading: bool = bool(_model.get("loading", false))
	_buy.state = &"loading" if loading else (&"normal" if bool(_model.get("enabled", false)) else &"disabled")
	# Условие («С этапа N») уже стоит на карточке: подсказка его только повторяла бы.
	_buy.disabled_reason = ""


## Многострочный текст: кегль падает от роли не ниже floor_pt, пока текст не уложится в max_lines строк по ширине слота.
func _fit_lines(control: Control, width_pt: float, role: StringName, max_lines: int, floor_pt: float) -> void:
	var text: String = control.get("text")
	var base := get_theme_font_size("font_size", role)
	control.remove_theme_font_size_override("font_size")
	control.add_theme_font_size_override("font_size", base)
	if text.is_empty():
		return
	var font := get_theme_font("font", role)
	var size := base
	var floor_size := mini(base, roundi(floor_pt * UNIT))
	while size > floor_size:
		var box := font.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, width_pt * UNIT, size,
			-1, TextServer.BREAK_WORD_BOUND | TextServer.BREAK_MANDATORY)
		if box.y <= font.get_height(size) * float(max_lines) + 0.5:
			break
		size -= 1
	control.add_theme_font_size_override("font_size", size)


## Строка уменьшается до 70 % кегля роли, затем обрезается многоточием: ширина слота не меняется.
func _fit(control: Control, width_px_pt: float, role: StringName = &"") -> void:
	var text: String = control.get("text")
	if role.is_empty():
		role = control.theme_type_variation
	var base := get_theme_font_size("font_size", role)
	control.remove_theme_font_size_override("font_size")
	control.add_theme_font_size_override("font_size", base)
	if text.is_empty():
		return
	var font := get_theme_font("font", role)
	var limit := width_px_pt * UNIT - (4.0 * UNIT if control is Button else 0.0)
	var size := base
	var floor_size := floori(base * MIN_FONT_RATIO)
	while size > floor_size and font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > limit:
		size -= 1
	control.add_theme_font_size_override("font_size", size)
