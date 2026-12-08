## Жетон вскрытия (Р-7): рубашка вверх, касание переворачивает. Лицо — портрет героя в рамке по редкости
## (форма рамки и подпись, не только цвет), «+N осколков», полоса до сборки; целый герой — золотая рамка и «Новый спутник».
## Размер задаёт витрина вскрытия (`set_slot_width_pt`), он не зависит от того, лицо или рубашка.
extends Control

signal flipped
signal pressed

const ArtResolver := preload("res://core/art_resolver.gd")
const CoreHeroes := preload("res://core/core_heroes.gd")
const Frame := preload("res://ui/kit/window_frame.gd")
const Locale := preload("res://core/locale.gd")
const Money := preload("res://ui/kit/money.gd")
const UNIT := Frame.UNIT
const DIR := "res://assets/ui/packs/"
const ASPECT := 220.0 / 160.0
## Окно рамки и плашка имени в долях жетона (рисунок 160×220).
const WINDOW := Rect2(13.0 / 160.0, 13.0 / 220.0, 134.0 / 160.0, 155.0 / 220.0)
const PLATE := Rect2(18.0 / 160.0, 172.0 / 220.0, 124.0 / 160.0, 36.0 / 220.0)
const FLIP_SECONDS := 0.16
const HIGH_FROM_RANK := 2
## Имя и подпись в плашке не мельче 11 pt (колонок в ряду столько, чтобы жетон был не уже ~100 pt).
const MIN_TEXT_PT := 11.0

var _model: Dictionary = {}
var _width_pt := 80.0
var _revealed := false
var _back := TextureRect.new()
var _face := Control.new()
var _portrait := TextureRect.new()
var _frame := TextureRect.new()
var _amount := Money.new()
var _name := Label.new()
var _note := Label.new()
var _tween: Tween


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_ALL
	clip_contents = false


func _ready() -> void:
	for texture: TextureRect in [_back, _portrait, _frame]:
		texture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		texture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_back.stretch_mode = TextureRect.STRETCH_SCALE
	_frame.stretch_mode = TextureRect.STRETCH_SCALE
	_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_portrait.clip_contents = true
	_face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_face.add_child(_portrait)
	_face.add_child(_frame)
	_amount.size_pt = 14.0
	_amount.kind = Money.Kind.REWARD
	_amount.alignment = BoxContainer.ALIGNMENT_CENTER
	_face.add_child(_amount)
	for label: Label in [_name, _note]:
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.clip_text = true
		label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.theme_type_variation = &"LabelSmall"
		_face.add_child(label)
	add_child(_back)
	add_child(_face)
	_back.texture = load(DIR + "token_back_2x.png") as Texture2D
	resized.connect(_layout)
	_apply()


func _gui_input(event: InputEvent) -> void:
	var tap: bool = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	if tap or event.is_action_pressed("ui_accept"):
		accept_event()
		pressed.emit()
		reveal()


## Ширина жетона в pt; высота по рисунку.
func set_slot_width_pt(width_pt: float) -> void:
	_width_pt = width_pt
	custom_minimum_size = Vector2(width_pt, roundf(width_pt * ASPECT)) * UNIT
	size = custom_minimum_size
	pivot_offset = size * 0.5
	if is_node_ready():
		_layout()


## model: {hero_id, whole, created, added, stock, required, guaranteed}. Лицо готово сразу, показ — по reveal().
func set_model(model: Dictionary) -> void:
	_model = model
	if is_node_ready():
		_apply()


func model() -> Dictionary:
	return _model


func is_revealed() -> bool:
	return _revealed


func is_whole() -> bool:
	return bool(_model.get("whole", false))


## Переворот: сжатие по ширине до нуля, смена рубашки на лицо, раскрытие. Без анимации — мгновенно.
func reveal(animate := true) -> void:
	if _revealed:
		return
	_revealed = true
	if _tween != null:
		_tween.kill()
	if not animate or not is_inside_tree():
		_show_side()
		flipped.emit()
		return
	pivot_offset = size * 0.5
	_tween = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_tween.tween_property(self, "scale:x", 0.0, FLIP_SECONDS)
	_tween.tween_callback(_show_side)
	_tween.tween_property(self, "scale:x", 1.0, FLIP_SECONDS)
	if is_whole():
		_tween.tween_property(self, "scale", Vector2.ONE * 1.12, FLIP_SECONDS)
		_tween.tween_property(self, "scale", Vector2.ONE, FLIP_SECONDS)
	_tween.tween_callback(flipped.emit)


func _show_side() -> void:
	_back.visible = not _revealed
	_face.visible = _revealed
	scale.x = 1.0 if scale.x <= 0.0 else scale.x


func _apply() -> void:
	if _model.is_empty():
		return
	var hero := CoreHeroes.find_hero(str(_model.get("hero_id", "")))
	var whole := is_whole()
	var tier := "hero" if whole else ("high" if int(hero.get("rank_start", 0)) >= HIGH_FROM_RANK else "common")
	_frame.texture = load("%stoken_face_%s_2x.png" % [DIR, tier]) as Texture2D
	var path := ArtResolver.hero_portrait_path(hero) if not hero.is_empty() else ""
	_portrait.texture = load(path) as Texture2D if not path.is_empty() else null
	_name.text = hero.get("text", {}).get(Locale.get_language(), {}).get("name", str(_model.get("hero_id", "")))
	var added := int(_model.get("added", 0))
	_amount.visible = not whole or not bool(_model.get("created", false))
	_amount.set_money("+%d" % added, "hero_shards")
	var required := int(_model.get("required", 0))
	var stock := int(_model.get("stock", 0))
	if whole:
		_note.text = Locale.tr_key("pack_opening.new_hero" if bool(_model.get("created", false)) else "pack_opening.duplicate_short")
		if int(_model.get("count", 1)) > 1:
			_name.text += " ×%d" % int(_model.count)
	elif required > 0 and stock < required:
		_note.text = "%d/%d" % [stock, required]
	else:
		_note.text = ""
	_show_side()
	_layout()


func _layout() -> void:
	if not is_node_ready():
		return
	var box := Rect2(Vector2.ZERO, size)
	for node: Control in [_back, _face]:
		node.position = Vector2.ZERO
		node.size = size
	_frame.position = Vector2.ZERO
	_frame.size = size
	var hole := Rect2(box.size * WINDOW.position, box.size * WINDOW.size)
	_portrait.position = hole.position
	_portrait.size = hole.size
	var plate := Rect2(box.size * PLATE.position, box.size * PLATE.size)
	_name.position = plate.position
	_name.size = Vector2(plate.size.x, plate.size.y * 0.55)
	_note.position = plate.position + Vector2(0.0, plate.size.y * 0.5)
	_note.size = Vector2(plate.size.x, plate.size.y * 0.5)
	var pill_h := 20.0 * UNIT
	_amount.custom_minimum_size = Vector2(hole.size.x, pill_h)
	_amount.position = Vector2(hole.position.x, hole.end.y - pill_h - 2.0 * UNIT)
	_amount.size = Vector2(hole.size.x, pill_h)
	_amount.size_pt = clampf(size.x / UNIT * 0.17, 10.0, 18.0)
	for label: Label in [_name, _note]:
		label.add_theme_font_size_override("font_size", maxi(roundi(MIN_TEXT_PT * UNIT), roundi(plate.size.y * 0.42)))
