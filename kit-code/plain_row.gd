## Строка списка на плите окна (замечание владельца K4): своей плиты и тени у неё нет, от строки выше её отделяет линия.
## Сведения и настройки: название слева, значение или кнопка справа. Пункт меню (`pressable`): значок слева,
## шеврон справа, подсветка при нажатии, высота ровно 52 pt (Св-75). Закрытый пункт тусклый: под названием причина,
## вместо шеврона жетон закрытого. Шеврон и жетон делят один правый слот 24 pt: текст строки не сдвигается.
extends Control

signal pressed

const Builder := preload("res://ui/theme/soulmarked_theme.gd")
const StateMarks := preload("res://ui/kit/state_marks.gd")
const StateMarksScene := preload("res://ui/kit/state_marks.tscn")
const HoverLight := preload("res://ui/kit/hover_light.gd")
const CHEVRON := preload("res://assets/ui/icons/ui_chevron_right_2x.png")
const DOT := preload("res://assets/ui/icons/tab_notification_dot_2x.png")
const UNIT := float(Builder.UNITS_PER_PT)
const HEIGHT_PT := 48.0
## Пункт меню — ровно 52 pt, от текста и причины закрытия не зависит.
const MENU_HEIGHT_PT := 52.0
const GAP_PT := 12.0
const ICON_PT := 30.0
const MARK_PT := 18.0
## Шеврон 14 pt в правом слоте 24 pt; тот же слот держит жетон закрытого.
const CHEVRON_PT := 14.0
const TRAIL_PT := 24.0
const DOT_PT := 10.0
const LINE_PT := 1.0
## Подсветка нажатия шире строки: текст стоит на поле окна и не упирается в её край.
const BLEED_PT := 8.0
const LINE_INK := Color(0.93, 0.9, 0.79, 0.22)
const PRESS_INK := Color(0.93, 0.9, 0.79, 0.12)

@export var title := "":
	set(value):
		title = value
		_title.text = value
		_hit.accessibility_name = value
@export var trim_title := false:
	set(flag):
		trim_title = flag
		_title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS if flag else TextServer.OVERRUN_NO_TRIMMING
		_sync_state()
## Вторая строка: причина закрытия или пояснение.
@export var detail := "":
	set(value):
		detail = value
		_detail.text = value
		_detail.visible = not value.is_empty()
		_hit.accessibility_description = value
## У длинного пояснения высота строки растёт, а ширина остаётся в слоте списка.
@export var wrap_detail := false:
	set(flag):
		wrap_detail = flag
		_detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if flag else TextServer.AUTOWRAP_OFF
		_detail.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING if flag else TextServer.OVERRUN_TRIM_ELLIPSIS
## Тон второй строки: «good» — мох (лучше), «bad» — text_secondary (хуже); пусто — как у остальных строк.
@export var detail_tone: StringName = &"":
	set(tone):
		detail_tone = tone
		_sync_detail_ink()
@export var detail_above_title := false:
	set(flag):
		detail_above_title = flag
		_detail.get_parent().move_child(_detail, 0 if flag else 1)
@export var vertical_padding_pt := 0.0:
	set(points):
		vertical_padding_pt = points
		update_minimum_size()
		_place()
## Значение справа.
@export var value := "":
	set(text):
		value = text
		_value.text = text
		_value.visible = not text.is_empty()
@export var value_accent := true:
	set(flag):
		value_accent = flag
		_sync_value_ink()
@export var value_icon: Texture2D:
	set(texture):
		value_icon = texture
		_value_icon.texture = texture
		_value_icon.visible = texture != null
@export var icon: Texture2D:
	set(texture):
		icon = texture
		_icon.texture = texture
		_icon.visible = texture != null
## Значок сразу после названия.
@export var mark: Texture2D:
	set(texture):
		mark = texture
		_mark.texture = texture
		_mark.visible = texture != null
		_sync_state()
## Строка нажимается целиком.
@export var pressable := false:
	set(flag):
		pressable = flag
		_hit.visible = flag
		_sync_state()
		update_minimum_size()
@export var locked := false:
	set(flag):
		locked = flag
		_sync_state()
## Красная точка: внутри ждёт награда или новость.
@export var notify := false:
	set(flag):
		notify = flag
		_sync_state()

var _press := ColorRect.new()
var _line := ColorRect.new()
var _content := HBoxContainer.new()
var _icon := _picture(ICON_PT)
var _title := Label.new()
var _mark := _picture(MARK_PT)
var _detail := Label.new()
var _value_icon := _picture(MARK_PT)
var _value := Label.new()
var _dot := _picture(DOT_PT, DOT)
var _arrow := _picture(CHEVRON_PT, CHEVRON)
var _trail := CenterContainer.new()
var _hit := Button.new()
var _lock: Control = StateMarksScene.instantiate()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_PASS
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_press.color = PRESS_INK
	_press.hide()
	_line.color = LINE_INK
	_title.theme_type_variation = &"MetaPrimary"
	_detail.theme_type_variation = &"MetaSecondary"
	_detail.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_detail.hide()
	_value.theme_type_variation = &"MetaPrimary"
	_value.hide()
	_arrow.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_trail.custom_minimum_size = Vector2.ONE * TRAIL_PT * UNIT
	_trail.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_trail.add_child(_arrow)
	_trail.add_child(_lock)
	var name_line := HBoxContainer.new()
	name_line.add_theme_constant_override("separation", roundi(4.0 * UNIT))
	name_line.add_child(_title)
	name_line.add_child(_mark)
	var copy := VBoxContainer.new()
	copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	copy.alignment = BoxContainer.ALIGNMENT_CENTER
	copy.add_theme_constant_override("separation", 0)
	copy.add_child(name_line)
	copy.add_child(_detail)
	_content.add_theme_constant_override("separation", roundi(GAP_PT * UNIT))
	_lock.set("mark", &"LockBadge")
	for part: Control in [_icon, copy, _value_icon, _value, _dot, _trail]:
		_content.add_child(part)
	for part: Control in [_press, _line, _content, name_line, copy, _title, _detail, _value, _lock, _trail]:
		part.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Имя HitTarget: HoverLight ведёт нажатие всей строкой.
	_hit.name = "HitTarget"
	_hit.set_meta(HoverLight.SCALE_META, HoverLight.SCALE_ROW)
	_hit.mouse_filter = Control.MOUSE_FILTER_PASS
	for slot: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed", &"disabled"]:
		_hit.add_theme_stylebox_override(slot, StyleBoxEmpty.new())
	_hit.button_down.connect(_press.show)
	_hit.button_up.connect(_press.hide)
	_hit.pressed.connect(func() -> void: pressed.emit())
	_hit.hide()
	for part: Control in [_press, _line, _content, _hit]:
		add_child(part)
	_content.minimum_size_changed.connect(update_minimum_size)
	resized.connect(_place)
	item_rect_changed.connect(_sync_line)
	visibility_changed.connect(_sync_line)


func _ready() -> void:
	_sync_state()
	_place()


func _notification(what: int) -> void:
	if what == NOTIFICATION_THEME_CHANGED:
		_hit.add_theme_stylebox_override("focus", get_theme_stylebox("focus", &"SecondaryButton"))
		_sync_value_ink()
		_sync_detail_ink()
		_sync_state()
		update_minimum_size()


func _get_minimum_size() -> Vector2:
	if pressable and not wrap_detail:
		return Vector2(0.0, MENU_HEIGHT_PT * UNIT * Builder.preview_text_scale())
	var height := HEIGHT_PT * UNIT * Builder.preview_text_scale()
	return Vector2(0.0, maxf(height, _content.get_combined_minimum_size().y + 2.0 * vertical_padding_pt * UNIT))


func _sync_detail_ink() -> void:
	match detail_tone:
		&"good":
			_detail.add_theme_color_override("font_color", get_theme_color("state_success", Builder.TOKEN_TYPE))
		&"bad":
			_detail.add_theme_color_override("font_color", get_theme_color("text_secondary", Builder.TOKEN_TYPE))
		_:
			_detail.remove_theme_color_override("font_color")


func _sync_value_ink() -> void:
	if value_accent:
		_value.add_theme_color_override("font_color", get_theme_color("accent_gold", Builder.TOKEN_TYPE))
	else:
		_value.remove_theme_color_override("font_color")


## Кнопка или переключатель справа.
func add_trailing(control: Control) -> void:
	control.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if control.get_parent() != null:
		control.reparent(_content, false)
	else:
		_content.add_child(control)


## Движение списка отменяет нажатие (drag_scroll.gd).
func cancel_press() -> void:
	_press.hide()
	HoverLight.press_cancel(self)


func grab_row_focus() -> void:
	_hit.grab_focus(true)


func _sync_state() -> void:
	if not is_inside_tree():
		return
	# Длинное название настройки переносится; у пункта меню и строки со значком оно в одну строку.
	var single := pressable
	_title.autowrap_mode = TextServer.AUTOWRAP_OFF if single else TextServer.AUTOWRAP_WORD_SMART
	_title.size_flags_horizontal = Control.SIZE_FILL if single and not trim_title else Control.SIZE_EXPAND_FILL
	_title.add_theme_color_override("font_color", get_theme_color("text_secondary" if locked else "text_primary", Builder.TOKEN_TYPE))
	_title.modulate.a = 0.8 if locked else 1.0
	_arrow.visible = pressable and not locked
	_dot.visible = notify and not locked
	StateMarks.apply_locked_look(_icon, locked)
	_lock.visible = locked
	_trail.visible = pressable or locked
	update_minimum_size()


## Линия стоит только между соседними строками: первая в группе её не имеет.
func _sync_line() -> void:
	var above: Control = null
	if get_parent() != null:
		for index in range(get_index() - 1, -1, -1):
			var sibling := get_parent().get_child(index) as Control
			if sibling != null and sibling.visible:
				above = sibling
				break
	_line.visible = above != null and above.get_script() == get_script()


func _place() -> void:
	var bleed := BLEED_PT * UNIT
	if not is_inside_tree():
		return
	_press.position = Vector2(-bleed, 0.0)
	_press.size = size + Vector2(2.0 * bleed, 0.0)
	# На узком экране 1 pt меньше пикселя: линия не тоньше пикселя, иначе часть линий пропадает.
	var screen := get_viewport().get_final_transform() * get_global_transform_with_canvas()
	var pixel := 1.01 / maxf(0.01, screen.get_scale().y)
	_line.size = Vector2(size.x, maxf(LINE_PT * UNIT, pixel))
	var top := vertical_padding_pt * UNIT
	_content.position.y = top
	_content.size = Vector2(size.x, maxf(0.0, size.y - 2.0 * top))
	_hit.size = size


static func _picture(side_pt: float, texture: Texture2D = null) -> TextureRect:
	var rect := TextureRect.new()
	rect.texture = texture
	rect.visible = texture != null
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rect.custom_minimum_size = Vector2.ONE * side_pt * UNIT
	rect.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return rect
