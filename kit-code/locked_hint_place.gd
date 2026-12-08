extends RefCounted
## Где стоит плашка закрытого (R2). Чистая арифметика в pt, без узлов: оболочка собирает состояние экрана,
## плашка кита ставится по результату. Плашка 300×36, низ на 8 pt выше самой высокой открытой поверхности,
## действующие умения (R4) она не закрывает.

const WIDTH_PT := 300.0
const HEIGHT_PT := 36.0
const GAP_PT := 8.0
const EDGE_PT := 8.0
const STRIP_GAP_PT := 4.0

enum Mode { ABOVE, BELOW }


## Параметры `state`:
## - kind: &"scene" (бой, умения закрыты), &"drawer" (панель умений), &"panel" (панель отряда),
##   &"full" (карта, настройки, статистика, реликвии и всё окно во всю высоту);
## - view: Vector2 размер поля в pt;
## - column: Vector2(левый край, ширина) колонки сцены (портрет: 0, ширина экрана);
## - surface_top: верх поверхности в pt (ряд чата и печати, панель умений или панель вкладки);
## - banner_bottom: низ стяга для kind = full;
## - strip: Rect2 столбца значков действующих умений в pt или пустой Rect2().
## Возвращает {mode, rect}: прямоугольник плашки в pt; mode ABOVE — низ на 8 pt выше surface_top,
## BELOW — верх на 8 pt ниже стяга.
static func rect(state: Dictionary) -> Dictionary:
	var kind: StringName = state.get("kind", &"scene")
	var view: Vector2 = state.get("view", Vector2(390, 844))
	var column: Vector2 = state.get("column", Vector2(0.0, view.x))
	var strip: Rect2 = state.get("strip", Rect2())
	var width := minf(WIDTH_PT, view.x - 2.0 * EDGE_PT)
	var center_x := column.x + column.y * 0.5
	if kind == &"full":
		var top := float(state.get("banner_bottom", 0.0)) + GAP_PT
		return {"mode": Mode.BELOW, "rect": _clamp(Rect2(center_x - width * 0.5, top, width, HEIGHT_PT), view)}
	var bottom := float(state.get("surface_top", view.y)) - GAP_PT
	var plate := Rect2(center_x - width * 0.5, bottom - HEIGHT_PT, width, HEIGHT_PT)
	if strip.size != Vector2.ZERO and plate.grow(STRIP_GAP_PT).intersects(strip):
		# Рядом со столбцом: прижата к левому краю колонки, если там хватает ширины.
		var left_plate := Rect2(column.x + EDGE_PT, plate.position.y, width, HEIGHT_PT)
		if kind == &"scene" and left_plate.end.x + STRIP_GAP_PT <= strip.position.x:
			plate = left_plate
		else:
			# Иначе над столбцом: выше строки действующих умений.
			plate.position.y = strip.position.y - GAP_PT - HEIGHT_PT
	return {"mode": Mode.ABOVE, "rect": _clamp(plate, view)}


static func _clamp(plate: Rect2, view: Vector2) -> Rect2:
	plate.position.x = clampf(plate.position.x, 0.0, maxf(0.0, view.x - plate.size.x))
	plate.position.y = maxf(0.0, plate.position.y)
	return plate
