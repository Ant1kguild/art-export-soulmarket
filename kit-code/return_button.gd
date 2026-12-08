## Кнопка «Вернуться» на сцене боя (Св-104, решение №29): медальон, подпись, метка причины в углу и жетон «сколько».
## Слоты постоянные: медальон 56 pt, подпись 72×22, метка 24 pt, жетон 56×20 — от состояния и текста не меняются.
## Доступно — в жетоне «+105». Недоступно — в углу кто или что мешает, в жетоне сколько: «40/75», «04:12», «12/100».
## Касание всегда нажимает: доступное открывает окно «Счёт пути», недоступное — лист «Почему недоступно».
extends Control

signal pressed

const Builder := preload("res://ui/theme/soulmarked_theme.gd")
const Locale := preload("res://core/locale.gd")
const IconButtonScene := preload("res://ui/kit/icon_button.tscn")
const ICON := preload("res://assets/ui/icons/return_palm_soul_2x.png")
const SOCKET := preload("res://assets/ui/materials/stone_socket_2x.png")
## Жетон «сколько»: каменный язычок 56×20 pt, растягивается по горизонтали (поля 8 pt).
## Кольцо метки кита: у доступной кнопки тихо пульсирует по альфе (без анимации при «меньше движения»).
const GLOW := preload("res://assets/ui/icons/hud_loading_2x.png")
const GLOW_PERIOD_S := 2.4
const GLOW_MIN := 0.25
const GLOW_MAX := 0.7
const StateMarks := preload("res://ui/kit/state_marks.gd")
const TONGUE := preload("res://assets/ui/materials/badge_tongue_2x.png")
## Метка причины: кто или что мешает.
const CORNER_ICONS := {
	&"hero": preload("res://assets/ui/icons/squad_party_2x.png"),
	&"injured": preload("res://assets/ui/icons/squad_wounded_2x.png"),
	&"cooldown": preload("res://assets/ui/icons/relic_time_2x.png"),
	&"stage": preload("res://assets/ui/icons/stage_notch_current_2x.png"),
	&"ready": preload("res://assets/ui/icons/currency_souls_2x.png"),
}
## Состояние -> метка в углу.
const CORNER_BY_STATE := {
	&"available": &"ready", &"hero_hire": &"hero", &"hero_level": &"hero",
	&"injured": &"injured", &"cooldown": &"cooldown", &"below_limit": &"stage",
}
const STATES: Array[StringName] = [&"available", &"hero_hire", &"hero_level", &"injured", &"cooldown", &"below_limit"]
const WIDTH_PT := 72.0
const MEDALLION_PT := 56.0
const CORNER_PT := 24.0
const CAPTION_Y_PT := 58.0
const CAPTION_H_PT := 22.0
const TOKEN_Y_PT := 84.0
const TOKEN_W_PT := 56.0
const TOKEN_H_PT := 20.0
const HEIGHT_PT := 104.0
const UNIT := float(Builder.UNITS_PER_PT)

var state: StringName = &"below_limit"
var token := ""
var _button: Button
var _caption: Panel
var _caption_label: Label
var _token_plate: Panel
var _token_label: Label
var _corner: Control
var _corner_icon: TextureRect
var _glow: TextureRect
var _glow_time := 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(WIDTH_PT, HEIGHT_PT) * UNIT
	size = custom_minimum_size
	set_meta("sign_id", "sign.limit")
	_button = IconButtonScene.instantiate() as Button
	_button.name = "Medallion"
	_button.set("medallion_size_pt", 56)
	_button.set("icon_texture", ICON)
	add_child(_button)
	_button.pressed.connect(func() -> void: pressed.emit())
	_glow = TextureRect.new()
	_glow.name = "Glow"
	_glow.texture = GLOW
	_glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_glow.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_glow.hide()
	add_child(_glow)
	_caption = _plate("Caption", &"BattleModeLabel")
	_caption_label = _caption.get_child(0) as Label
	add_child(_caption)
	_token_plate = _plate("Token", &"BattleModeLabel")
	var tongue := StyleBoxTexture.new()
	tongue.texture = TONGUE
	tongue.texture_margin_left = 16.0
	tongue.texture_margin_right = 16.0
	_token_plate.add_theme_stylebox_override("panel", tongue)
	_token_label = _token_plate.get_child(0) as Label
	_token_label.add_theme_font_size_override("font_size", 12 * Builder.UNITS_PER_PT)
	_corner = Control.new()
	_corner.name = "Corner"
	_corner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var socket := TextureRect.new()
	socket.texture = SOCKET
	socket.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	socket.stretch_mode = TextureRect.STRETCH_SCALE
	socket.mouse_filter = Control.MOUSE_FILTER_IGNORE
	socket.set_anchors_preset(Control.PRESET_FULL_RECT)
	_corner.add_child(socket)
	_corner_icon = TextureRect.new()
	_corner_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_corner_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_corner_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_corner_icon.anchor_left = 0.16
	_corner_icon.anchor_top = 0.16
	_corner_icon.anchor_right = 0.84
	_corner_icon.anchor_bottom = 0.84
	_corner.add_child(_corner_icon)
	add_child(_token_plate)
	add_child(_corner)
	resized.connect(_layout)
	Locale.bind_language(self, func(_code: String) -> void: _show(), false)
	_layout()
	_show()


func _notification(what: int) -> void:
	if what == NOTIFICATION_ENTER_TREE or what == NOTIFICATION_THEME_CHANGED:
		_show()


func _process(delta: float) -> void:
	_glow_time += delta
	var wave := 0.5 - 0.5 * cos(TAU * _glow_time / GLOW_PERIOD_S)
	_glow.modulate.a = lerpf(GLOW_MIN, GLOW_MAX, wave)


func get_state() -> StringName:
	return state


func get_token() -> String:
	return token


func get_medallion() -> Button:
	return _button


## Состояние кнопки и текст жетона. Пустой жетон прячет его плашку, место остаётся.
func set_info(new_state: StringName, new_token: String) -> void:
	if new_state not in STATES:
		return
	state = new_state
	token = new_token
	_show()


static func _plate(plate_name: String, label_type: StringName) -> Panel:
	var plate := Panel.new()
	plate.name = plate_name
	plate.theme_type_variation = &"BattleModeCaption"
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var label := Label.new()
	label.theme_type_variation = label_type
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.set_anchors_preset(Control.PRESET_FULL_RECT)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.clip_text = true
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	plate.add_child(label)
	return plate


func _show() -> void:
	if _caption_label == null:
		return
	var available := state == &"available"
	_caption_label.text = Locale.tr_key("return.button")
	_token_label.text = token
	_token_plate.visible = not token.is_empty()
	_token_label.add_theme_color_override("font_color",
			get_theme_color("currency_souls" if available else "text_primary", Builder.TOKEN_TYPE))
	_corner_icon.texture = CORNER_ICONS[CORNER_BY_STATE[state]]
	# Недоступная кнопка приглушена, но нажимается: касание открывает лист причины.
	_button.modulate = Color.WHITE if available else Color(0.72, 0.74, 0.78, 1.0)
	_corner.visible = true
	_glow.visible = available
	_glow.modulate.a = GLOW_MAX if StateMarks.reduce_motion() else GLOW_MIN
	set_process(available and not StateMarks.reduce_motion() and is_inside_tree())
	_button.set("accessibility_name", Locale.tr_key("return.sign.ready" if available else "return.button.blocked"))


func _layout() -> void:
	var width := size.x
	var medallion := MEDALLION_PT * UNIT
	_button.position = Vector2((width - medallion) * 0.5, 0.0).round()
	_button.size = Vector2.ONE * medallion
	_glow.size = Vector2.ONE * (MEDALLION_PT + 8.0) * UNIT
	_glow.position = (_button.position - Vector2.ONE * 4.0 * UNIT).round()
	_corner.size = Vector2.ONE * CORNER_PT * UNIT
	_corner.position = (_button.position + Vector2(medallion - CORNER_PT * UNIT * 0.75, -CORNER_PT * UNIT * 0.25)).round()
	_caption.size = Vector2(WIDTH_PT, CAPTION_H_PT) * UNIT
	_caption.position = Vector2((width - _caption.size.x) * 0.5, CAPTION_Y_PT * UNIT).round()
	_token_plate.size = Vector2(TOKEN_W_PT, TOKEN_H_PT) * UNIT
	_token_plate.position = Vector2((width - _token_plate.size.x) * 0.5, TOKEN_Y_PT * UNIT).round()
