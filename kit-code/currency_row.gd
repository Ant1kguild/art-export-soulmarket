extends RefCounted
## Ряд валют HUD (Св-73, №1, 45): один на бой и на экраны поверх боя («Отряд»). Слоты постоянной ширины,
## шаг 8 pt, общий центр колонки сцены. Ширина и место плашки не зависят от текста, кегля и открытого окна:
## их задаёт только этот ряд, а не минимальный размер узла.

## Слоты плашек в pt по имени узла валюты.
## QA2 №5: три плашки одной ширины 114 pt: (358 − 2·8) / 3, на других классах тот же слот через screen_fit.
const SLOTS_PT := {"gold": 114, "souls": 114, "crystals": 114}
const GAP_PT := 8.0
## Центр ряда по высоте и высота зоны нажатия, pt.
const ROW_Y_PT := 52.0
const HEIGHT_PT := 48.0


static func slot_pt(chip: Control) -> float:
	return float(SLOTS_PT.get(String(chip.name), 114))


## Задаёт плашкам слот кита: ширина больше не следует за числом.
static func apply_slots(chips: Array) -> void:
	for chip: Control in chips:
		chip.set("slot_width_pt", int(slot_pt(chip)))


## Прямоугольники плашек в pt по порядку массива: видимые стоят рядом по центру `center_x_pt`,
## скрытая получает пустой прямоугольник.
static func rects(chips: Array, center_x_pt: float, y_pt := ROW_Y_PT) -> Array[Rect2]:
	var width := 0.0
	var shown := 0
	for chip: Control in chips:
		if chip.visible:
			shown += 1
			width += slot_pt(chip)
	width += GAP_PT * maxi(0, shown - 1)
	var x := center_x_pt - width * 0.5
	var result: Array[Rect2] = []
	for chip: Control in chips:
		if not chip.visible:
			result.append(Rect2())
			continue
		var slot := slot_pt(chip)
		result.append(Rect2(x, y_pt - HEIGHT_PT * 0.5, slot, HEIGHT_PT))
		x += slot + GAP_PT
	return result
