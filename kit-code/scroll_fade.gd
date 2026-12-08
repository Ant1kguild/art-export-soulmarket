## Край прокрутки кита (Св-78, замечания №21, 23, 24): содержимое гаснет к верхнему и нижнему краю,
## только если в эту сторону ещё есть что прокрутить. Конец списка виден: у последней строки края нет.
## Исключение кита: это маска прозрачности самого списка (`clip_children`), а не рисунок поверхности
## и не градиент поверх плиты — фон окна под краем остаётся своей текстурой.
## Полоса прокрутки — тема кита `VScrollBar`; на касании она гаснет через 1,2 с после прокрутки,
## мышью видна всё время, пока содержимое длиннее окна.
## Подключение: `var fade := ScrollFade.new(); add_child(fade); fade.attach(scroll)`.
## Полоса в правом поле окна: ScrollContainer внутри MarginContainer, `fade.place_bar_in_field(field)`.
extends Node

const Builder := preload("res://ui/theme/soulmarked_theme.gd")
const UNIT := float(Builder.UNITS_PER_PT)
const EDGE_PT := 16.0
const HIDE_DELAY_S := 1.2
const BAR_FADE_S := 0.25
const OPAQUE := Color(1, 1, 1, 1)
const CLEAR := Color(1, 1, 1, 0)

## Высота края, pt.
var edge_pt := EDGE_PT
## Полоса гаснет без прокрутки: по умолчанию на устройствах с касанием.
var autohide := DisplayServer.is_touchscreen_available()
var scroll: ScrollContainer
var _bar: VScrollBar
var _idle := HIDE_DELAY_S


func attach(target: ScrollContainer) -> void:
	scroll = target
	_bar = scroll.get_v_scroll_bar()
	scroll.clip_children = CanvasItem.CLIP_CHILDREN_ONLY
	scroll.draw.connect(_draw_mask)
	scroll.resized.connect(scroll.queue_redraw)
	_bar.value_changed.connect(_on_scrolled)
	_bar.changed.connect(scroll.queue_redraw)
	_bar.visibility_changed.connect(scroll.queue_redraw)
	set_process(autohide)
	_sync_bar(0.0 if autohide else 1.0)
	scroll.queue_redraw()


## Полоса стоит в правом поле окна и не сужает строки: поле прокрутки заходит в поле окна на ширину полосы.
func place_bar_in_field(field: MarginContainer) -> void:
	var width := roundi(Builder.SCROLL_BAR_PT * UNIT)
	field.add_theme_constant_override("margin_right", -width)
	reserve_bar()


## Место под полосу занято всегда: ширина содержимого не зависит от того, видна полоса или нет.
func reserve_bar() -> void:
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_RESERVE
	scroll.add_theme_constant_override("scrollbar_h_separation", 0)


## Есть ли содержимое выше и ниже видимой части.
func edges() -> Dictionary:
	if scroll == null or _bar == null:
		return {"top": false, "bottom": false}
	var hidden := _bar.max_value - _bar.page
	return {"top": _bar.value > 0.5, "bottom": hidden > 0.5 and _bar.value < hidden - 0.5}


func _on_scrolled(_value: float) -> void:
	_idle = 0.0
	if autohide:
		_sync_bar(1.0)
	scroll.queue_redraw()


func _process(delta: float) -> void:
	if scroll == null or not is_instance_valid(scroll) or not scroll.is_visible_in_tree():
		return
	_idle += delta
	if _idle > HIDE_DELAY_S:
		_sync_bar(maxf(0.0, _bar.modulate.a - delta / BAR_FADE_S))


func _sync_bar(alpha: float) -> void:
	if _bar != null:
		_bar.modulate.a = alpha


## Маска рисуется на самом ScrollContainer: с CLIP_CHILDREN_ONLY её не видно, она только задаёт прозрачность детей.
func _draw_mask() -> void:
	var size := scroll.size
	if size.x <= 0.0 or size.y <= 0.0:
		return
	var state := edges()
	var edge := minf(edge_pt * UNIT, size.y * 0.25)
	var top := edge if state.top else 0.0
	var bottom := edge if state.bottom else 0.0
	scroll.draw_rect(Rect2(0.0, top, size.x, size.y - top - bottom), OPAQUE)
	if top > 0.0:
		scroll.draw_polygon(
			PackedVector2Array([Vector2.ZERO, Vector2(size.x, 0.0), Vector2(size.x, top), Vector2(0.0, top)]),
			PackedColorArray([CLEAR, CLEAR, OPAQUE, OPAQUE]))
	if bottom > 0.0:
		var start := size.y - bottom
		scroll.draw_polygon(
			PackedVector2Array([Vector2(0.0, start), Vector2(size.x, start), Vector2(size.x, size.y), Vector2(0.0, size.y)]),
			PackedColorArray([OPAQUE, OPAQUE, CLEAR, CLEAR]))
