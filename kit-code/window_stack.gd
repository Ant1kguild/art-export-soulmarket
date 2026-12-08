## Стек уровней окна (К5, Св-101): три рода поверхностей и одна кнопка выхода на каждом.
##   - `DOCK` — док вкладки (Отряд, Реликвии, «Ещё»): лежит поверх боя, в шапке «×». Не модален.
##   - `SHEET` — лист в той же раме (карточка героя, витрина, карточка реликвии): в шапке «←». Не модален.
##   - `ACTION` — окно действия под подложкой (`w.*`, «Развитие»): в шапке «×», закрывает только себя.
## Esc, свайп вниз по шапке и касание подложки равны той кнопке выхода, что есть у верхнего уровня.
## Подложка и удержание фокуса — только у окна действия (`is_modal`). Прокрутка и строка в фокусе уровня
## запоминаются при уходе и возвращаются при возврате (`remember` / `recall`).
## Стек не двигает узлы и не решает место: уровень сам показывает и прячет свою поверхность
## через `on_exit`, место ему считает `window_frame.gd`.
extends RefCounted

signal changed

const DOCK := &"dock"
const SHEET := &"sheet"
const ACTION := &"action"
const KINDS := [DOCK, SHEET, ACTION]
## Глубина по Н-5: док, лист, окно действия.
const MAX_DEPTH := 3
const EXIT_CLOSE := &"close"
const EXIT_BACK := &"back"

var _levels: Array[Dictionary] = []
var _memory: Dictionary = {}


## Какая кнопка выхода у поверхности рода kind: «←» только у листа.
static func exit_for(kind: StringName) -> StringName:
	return EXIT_BACK if kind == SHEET else EXIT_CLOSE


## Ставит кнопки шапки (`title_banner.gd`) по роду: у листа «←», у дока и окна «×». Две кнопки не стоят.
static func apply_header(header: Control, kind: StringName) -> void:
	var back := kind == SHEET
	header.set("show_back", back)
	header.set("show_close", not back)


## Кладёт уровень. `id` — стабильное имя («hero.card», «w.growth»); `on_exit` — что делает кнопка выхода
## (прячет поверхность и возвращает прежнюю); `opener` — элемент, на который вернётся фокус.
func push(id: StringName, kind: StringName, on_exit: Callable = Callable(), opener: Control = null, header: Control = null) -> bool:
	if kind not in KINDS or has_level(id) or _levels.size() >= MAX_DEPTH:
		return false
	_levels.append({"id": id, "kind": kind, "on_exit": on_exit, "opener": opener, "header": header})
	_sync_headers()
	changed.emit()
	return true


## Снимает верхний уровень без вызова `on_exit`: поверхность уже закрыта. Возвращает снятый уровень.
func pop() -> Dictionary:
	if _levels.is_empty():
		return {}
	var level: Dictionary = _levels.pop_back()
	_reveal(level)
	_sync_headers()
	changed.emit()
	return level


## Снимает уровень `id` и всё, что выше него; `on_exit` не вызывается.
func remove(id: StringName) -> void:
	for index in _levels.size():
		if _levels[index].id == id:
			var removed := _levels.slice(index)
			_levels.resize(index)
			for level: Dictionary in removed:
				_reveal(level)
			_sync_headers()
			changed.emit()
			return


func clear() -> void:
	if not _levels.is_empty():
		var removed := _levels.duplicate()
		_levels.clear()
		for level: Dictionary in removed:
			_reveal(level)
		changed.emit()


func depth() -> int:
	return _levels.size()


func top() -> Dictionary:
	return _levels.back() if not _levels.is_empty() else {}


func top_id() -> StringName:
	return top().get("id", &"")


func has_level(id: StringName) -> bool:
	for level: Dictionary in _levels:
		if level.id == id:
			return true
	return false


## Уровень под верхним: к нему ведёт «←».
func below() -> Dictionary:
	return _levels[_levels.size() - 2] if _levels.size() >= 2 else {}


## Верхний уровень — окно действия: подложка и удержание фокуса.
func is_modal() -> bool:
	return not _levels.is_empty() and _levels.back().kind == ACTION


func exit_button() -> StringName:
	return exit_for(top().get("kind", DOCK))


## Нажатие выхода верхнего уровня: Esc, свайп, подложка и кнопка шапки идут сюда. Возвращает, было ли что закрывать.
func exit_top() -> bool:
	if _levels.is_empty():
		return false
	var level: Dictionary = _levels.back()
	var opener: Control = level.opener
	var on_exit: Callable = level.on_exit
	_levels.pop_back()
	_reveal(level)
	_sync_headers()
	changed.emit()
	if on_exit.is_valid():
		on_exit.call()
	if is_instance_valid(opener) and opener.is_inside_tree() and opener.is_visible_in_tree() and opener.focus_mode != Control.FOCUS_NONE:
		opener.grab_focus(true)
	return true


## Запоминает состояние уровня: `{scroll, focus_key, tab}`. Живёт до `forget`, то есть до конца сессии объекта.
func remember(id: StringName, state: Dictionary) -> void:
	_memory[id] = state.duplicate()


func recall(id: StringName) -> Dictionary:
	return _memory.get(id, {})


## Сброс к верху — только при смене объекта (другой герой, другая реликвия).
func forget(id: StringName) -> void:
	_memory.erase(id)


## Пока сверху окно действия, кнопки выхода нижних уровней скрыты: на экране одна кнопка выхода (К5, №18).
func _sync_headers() -> void:
	var covered := is_modal()
	for index in _levels.size() - 1:
		_set_header_buttons(_levels[index].get("header"), not covered)


func _reveal(level: Dictionary) -> void:
	_set_header_buttons(level.get("header"), true)


static func _set_header_buttons(header: Variant, shown: bool) -> void:
	if not is_instance_valid(header):
		return
	for button: Control in [header.get_back_button(), header.get_close_button()]:
		button.modulate.a = 1.0 if shown else 0.0
