## Подложка модального окна (Св-81, замечание владельца №32): один слой на весь экран под верхним модальным окном.
## Цвет #0A1114, 72 %, без размытия; появление 0,15 с. Сцена окна поднимается над HUD, вкладками, рейкой
## и стрелками карты (z_index), поэтому они затемнены вместе с экраном.
## Окно поверх окна: подложка одна и стоит под верхним окном, нижнее окно — под ней, затемнение не складывается.
## Подложку ставит окно кита (`window.gd`, свойство `scrim`): своих затемнений в сценах нет.
## Слой лежит первым потомком сцены окна (владельца окна кита) — под плитой и под всем, что сцена рисует поверх.
extends ColorRect

## Касание подложки вне окна.
signal pressed

const COLOR := Color(0x0A / 255.0, 0x11 / 255.0, 0x14 / 255.0, 0.72)
const FADE_IN_S := 0.15
## Группа окон с подложкой; верхнее по порядку дерева — то, что видит игрок.
const GROUP := &"kit_modal_scrim_window"
## Сцена окна с подложкой рисуется над HUD и вкладками оболочки.
const Z_WINDOW := 100
const NODE_NAME := &"ModalScrim"
const HOST_META := &"kit_modal_scrim"

## Кадр, в котором подложка была показана: смена верхнего окна не мигает затемнением.
static var _shown_frame := -10

var _host: Control
var _windows: Array[Control] = []
var _on := false
var _tween: Tween


func _init() -> void:
	name = NODE_NAME
	color = COLOR
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	# Сцена под окном может стоять на паузе (окно над Коллекцией): подложка всё равно следит за верхним окном.
	process_mode = Node.PROCESS_MODE_ALWAYS


## Верхнее видимое окно с подложкой в дереве или null.
static func top_window(tree: SceneTree) -> Control:
	if tree == null:
		return null
	var top: Control = null
	for node: Node in tree.get_nodes_in_group(GROUP):
		var window := node as Control
		if window == null or not window.is_visible_in_tree():
			continue
		if top == null or window.is_greater_than(top):
			top = window
	return top


## Сцена, в которой лежит подложка окна: владелец окна кита (сцена экрана) или само окно.
static func host_of(window: Control) -> Control:
	return window.owner as Control if window.owner is Control else window


## Ставит подложку окну: первым потомком сцены окна. Возвращает подложку.
static func attach(window: Control) -> Control:
	var host := host_of(window)
	var scrim: Control = host.get_meta(HOST_META) if host.has_meta(HOST_META) else null
	if not is_instance_valid(scrim):
		scrim = (load("res://ui/kit/modal_scrim.gd") as GDScript).new()
		host.set_meta(HOST_META, scrim)
		# Сцена окна ещё раскладывает своих потомков: подложка входит в неё следующим вызовом.
		if host == window or host.is_node_ready():
			host.add_child(scrim, false, Node.INTERNAL_MODE_FRONT)
		else:
			host.add_child.call_deferred(scrim, false, Node.INTERNAL_MODE_FRONT)
	scrim.call("_add_window", window)
	return scrim


## Снимает подложку окна.
static func detach(window: Control) -> void:
	var host := host_of(window)
	var scrim: Control = host.get_meta(HOST_META) if host.has_meta(HOST_META) else null
	if is_instance_valid(scrim):
		scrim.call("_remove_window", window)


func _add_window(window: Control) -> void:
	if window in _windows:
		return
	_windows.append(window)
	window.add_to_group(GROUP)
	if not window.visibility_changed.is_connected(_sync_process):
		window.visibility_changed.connect(_sync_process)
	if is_inside_tree():
		_sync_process()


func _remove_window(window: Control) -> void:
	if window not in _windows:
		return
	_windows.erase(window)
	window.remove_from_group(GROUP)
	if window != _host and window.visibility_changed.is_connected(_sync_process):
		window.visibility_changed.disconnect(_sync_process)
	if _windows.is_empty():
		_set_on(false)
		if _host != null:
			_host.remove_meta(HOST_META)
		if get_parent() != null:
			get_parent().remove_child(self)
		queue_free()
	else:
		_sync_process()


func _ready() -> void:
	_host = get_parent() as Control
	if not _host.visibility_changed.is_connected(_sync_process):
		_host.visibility_changed.connect(_sync_process)
	_sync_process()


func _sync_process() -> void:
	var shown := _windows.any(func(window: Control) -> bool: return is_instance_valid(window) and window.is_visible_in_tree())
	set_process(shown)
	if shown:
		_update()
	else:
		_set_on(false)


func _process(_delta: float) -> void:
	_update()


func _update() -> void:
	if _host == null or not is_inside_tree():
		return
	_set_on(top_window(get_tree()) in _windows)
	if _on:
		_shown_frame = Engine.get_process_frames()
		_cover()


func _set_on(on: bool) -> void:
	if on == _on:
		return
	_on = on
	if _host != null:
		_host.z_index = Z_WINDOW if on else 0
	if _tween != null:
		_tween.kill()
		_tween = null
	visible = on
	if not on:
		return
	# Первое окно появляется плавно; переход подложки к другому окну — без вспышки.
	if Engine.get_process_frames() - _shown_frame > 1:
		modulate.a = 0.0
		_tween = create_tween()
		_tween.tween_property(self, "modulate:a", 1.0, FADE_IN_S)
	else:
		modulate.a = 1.0


## Слой на весь видимый экран в координатах сцены окна, как бы она ни была сдвинута и масштабирована.
func _cover() -> void:
	var to_local := _host.get_global_transform_with_canvas().affine_inverse()
	var area := to_local * get_viewport_rect()
	if position != area.position or size != area.size:
		position = area.position
		size = area.size


func _gui_input(event: InputEvent) -> void:
	var released: bool = (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed) \
		or (event is InputEventScreenTouch and not event.pressed)
	if released:
		accept_event()
		pressed.emit()
