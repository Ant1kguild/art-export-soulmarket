## Состав сета (Св-79, замечание №36): ряд портретов 40 pt — нанятые в цвете, остальные серые; бонус одним числом
## и сколько героев осталось нанять. Касание серого портрета показывает под рядом, как получить героя.
## «Ждёт найма» в сет не считается (правило hero_sets, GDD 04 К5): такой герой серый, с монетой найма в углу.
## Компонент только показывает состав: срабатывание бонуса считает общее правило сетов (core/sets.gd, сервер).
extends VBoxContainer

## Касание портрета участника: `state` — active, waiting, out или пусто (героя нет в профиле).
signal member_pressed(hero_id: String, state: String)

const Builder := preload("res://ui/theme/soulmarked_theme.gd")
const StateMarks := preload("res://ui/kit/state_marks.gd")
const Art := preload("res://core/art_resolver.gd")
const Heroes := preload("res://core/core_heroes.gd")
const Locale := preload("res://core/locale.gd")
const Sets := preload("res://core/sets.gd")
const Source := preload("res://ui/screens/collection_source.gd")
const COIN := preload("res://assets/ui/icons/currency_gold_2x.png")
const UNIT := float(Builder.UNITS_PER_PT)
const PORTRAIT_PT := 40.0
const COIN_PT := 14.0
const GAP_PT := 6.0
const FRAME_PT := 2.0

var language := "ru"
var _definition: Dictionary = {}
var _roster: Dictionary = {}
var _selected := ""
var _title := Label.new()
var _faces := HFlowContainer.new()
var _bonus := Label.new()
var _status := Label.new()
var _how := Label.new()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_PASS
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_theme_constant_override("separation", roundi(4.0 * UNIT))
	_title.theme_type_variation = &"ListRowTitle"
	_bonus.theme_type_variation = &"ListRowAbilityMeta"
	_status.theme_type_variation = &"Caption"
	_how.theme_type_variation = &"Caption"
	_faces.add_theme_constant_override("h_separation", roundi(GAP_PT * UNIT))
	_faces.add_theme_constant_override("v_separation", roundi(GAP_PT * UNIT))
	_faces.mouse_filter = Control.MOUSE_FILTER_PASS
	for label: Label in [_title, _bonus, _status, _how]:
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_how.hide()
	for part: Control in [_title, _faces, _bonus, _status, _how]:
		add_child(part)


## Нанят — только «в строю» (active). Остальные состояния и отсутствие в профиле — не нанят.
static func hired_count(definition: Dictionary, roster: Dictionary) -> int:
	return definition.get("heroes", []).filter(func(id: String) -> bool: return roster.get(id) == "active").size()


func show_set(set_id: String, roster: Dictionary, code: String) -> void:
	language = code
	_definition = Sets.find_set(set_id)
	_roster = roster
	if _selected not in _definition.get("heroes", []):
		_selected = ""
	_render()


func get_selected() -> String:
	return _selected


func how_to_get_text() -> String:
	return _how.text if _how.visible else ""


func _render() -> void:
	for child in _faces.get_children():
		_faces.remove_child(child)
		child.queue_free()
	if _definition.is_empty():
		_title.text = _tr("hero_card.set.unavailable")
		for label: Label in [_bonus, _status, _how]:
			label.hide()
		return
	var members: Array = _definition.heroes
	var hired := hired_count(_definition, _roster)
	_title.text = _tr("hero_card.set.roster_title", {
		"name": str(_definition.text[language].name), "count": hired, "total": members.size(),
	})
	for id: String in members:
		_faces.add_child(_face(id, str(_roster.get(id, ""))))
	_bonus.text = _tr("hero_card.set.bonus", {"effect": _effect()})
	_bonus.show()
	var state := Sets.progress(_definition, _roster)
	if state.active:
		_status.text = _tr("hero_card.set.active")
	elif state.complete:
		_status.text = _tr("hero_card.set.mode_locked")
	else:
		_status.text = _tr("hero_card.set.remaining", {"count": members.size() - hired})
	_status.show()
	_sync_how()


## Значение бонуса одним числом: «+20 % урона отряда в секунду».
func _effect() -> String:
	var bonus: Dictionary = _definition.bonus
	var multiplier: bool = bonus.type == "CRIT_MULT"
	var value := String.num(float(bonus.value) * (1.0 if multiplier else 100.0), 2).trim_suffix(".0")
	if language == "ru":
		value = value.replace(".", ",")
	return _tr("set_card.effect." + str(bonus.type).to_lower(), {"value": value})


func _face(id: String, state: String) -> Control:
	var hero := Heroes.find_hero(id, false)
	var face := Button.new()
	face.custom_minimum_size = Vector2.ONE * PORTRAIT_PT * UNIT
	face.focus_mode = Control.FOCUS_ALL
	face.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	face.set_meta("set_member", id)
	face.set_meta("set_state", state)
	for slot: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed", &"disabled"]:
		face.add_theme_stylebox_override(slot, StyleBoxEmpty.new())
	var socket := Panel.new()
	socket.mouse_filter = Control.MOUSE_FILTER_IGNORE
	socket.add_theme_stylebox_override("panel", get_theme_stylebox("panel", &"ProgressLine"))
	face.add_child(socket)
	socket.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var picture := TextureRect.new()
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	var path := Art.hero_portrait_path(hero) if not hero.is_empty() else ""
	picture.texture = load(path) as Texture2D if not path.is_empty() and ResourceLoader.exists(path) else null
	face.add_child(picture)
	picture.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var inset := roundi(FRAME_PT * UNIT)
	picture.offset_left = inset
	picture.offset_top = inset
	picture.offset_right = -inset
	picture.offset_bottom = -inset
	var hired := state == "active"
	StateMarks.apply_locked_look(picture, not hired)
	if state == "waiting":
		var coin := TextureRect.new()
		coin.texture = COIN
		coin.mouse_filter = Control.MOUSE_FILTER_IGNORE
		coin.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		coin.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		face.add_child(coin)
		coin.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
		coin.offset_left = -COIN_PT * UNIT
		coin.offset_top = -COIN_PT * UNIT
		coin.offset_right = 0.0
		coin.offset_bottom = 0.0
	var title := str(hero.get("text", {}).get(language, {}).get("name", id))
	face.accessibility_name = title.left(1).to_upper() + title.substr(1)
	# Состояние читается по цвету и по строке под рядом; всплывающая подсказка ложилась на строку бонуса (поправка 07.12.2026).
	face.accessibility_description = _state_text(state)
	face.pressed.connect(_on_face_pressed.bind(id, state))
	return face


func _on_face_pressed(id: String, state: String) -> void:
	_selected = "" if _selected == id or state == "active" else id
	_sync_how()
	member_pressed.emit(id, state)


## Под рядом — как получить выбранного серого героя: канал из каталога, без счётчика, пока его не даёт сервер.
func _sync_how() -> void:
	_how.visible = not _selected.is_empty()
	if not _how.visible:
		return
	var hero := Heroes.find_hero(_selected, false)
	var title := str(hero.get("text", {}).get(language, {}).get("name", _selected))
	var state := str(_roster.get(_selected, ""))
	var way := _tr("hero_card.set.waiting_way") if state == "waiting" else (
		_tr("set_card.out") if state == "out" else _way(hero))
	_how.text = _tr("hero_card.set.how", {"name": title.left(1).to_upper() + title.substr(1), "way": way})


func _way(hero: Dictionary) -> String:
	if hero.is_empty():
		return _tr("hero_card.status.progress_unavailable")
	return Source.condition(hero, language)


func _state_text(state: String) -> String:
	match state:
		"active": return _tr("collection.in_squad")
		"waiting": return _tr("kit.state.awaiting_hire")
		"out": return _tr("set_card.out")
	return _tr("collection.preview.unowned")


func _tr(key: String, params: Dictionary = {}) -> String:
	return Locale.tr_for(language, key, params)
