## Правило окна (замечание владельца V3): одна рама, один стяг, один крестик. Числа в pt живут только здесь.
##   Рама 374 pt шириной, 8 pt от края колонки.
##   Стяг 56 pt по центру рамы, уже её на 42 pt с каждой стороны, 30 pt над верхним краем.
##   Центр «×» на 1 pt выше верхнего края рамы, 20 pt от правого угла; «←» зеркально слева.
##   Между соседними кнопками окна 8 pt.
## Видов два, и отличаются они только высотой: «окно» стоит под строкой этапа боя и растёт по содержимому,
## «экран» начинается у верха и доходит до нижнего края или вкладок.
## Места окон (Св-72): класс экрана, док у рейки, модальное окно и лист считает только этот файл.
## Сцены берут прямоугольник в pt экрана и ставят окно через `place`; своих формул места окна в сценах нет.
extends RefCounted

const ThemeBuilder := preload("res://ui/theme/soulmarked_theme.gd")
const ScreenFit := preload("res://ui/kit/screen_fit.gd")
const CurrencyRow := preload("res://ui/kit/currency_row.gd")
const UNIT := float(ThemeBuilder.UNITS_PER_PT)
const WIDTH_PT := 374.0
const SIDE_PT := 8.0
const BANNER_PT := 56.0
const PERCH_PT := 30.0
const BANNER_INSET_PT := 42.0
const CLOSE_INSET_PT := 20.0
const CLOSE_RISE_PT := 1.0
const BUTTON_GAP_PT := 8.0
## Зазор подсказки `tip` до элемента.
const TIP_GAP_PT := 6.0
## Верхний край рамы от верха экрана.
const SCREEN_TOP_PT := 38.0
## Верх рамы дока вкладки на телефоне и планшете: ниже ряда валют HUD (его низ плюс стяг над рамой), QA2 №39.
const HUD_GAP_PT := 4.0
const WINDOW_TOP_PT := 180.0
const BOTTOM_PT := 10.0
## Док у рейки на ПК (В-2, Св-72): 40 % ширины экрана, не уже окна и не шире 480 pt.
const DOCK_FRACTION := 0.40
const DOCK_MAX_PT := 480.0
## Окно данных в две колонки: 2 × 320 + 24 между ними + поля плиты 18/18.
const TWO_COLUMNS_PT := 700.0
const COLUMN_GAP_PT := 24.0
## Колонка сцены рядом с доком не уже 320 pt.
const SCENE_MIN_PT := 320.0
## Две колонки — если одна колонка занимает больше этой доли доступной высоты.
const TWO_COLUMNS_FILL := 0.75
## Окно не ниже: стяг, одна строка и действие.
const MIN_HEIGHT_PT := 120.0
## Рейка вкладок ПК: левый край, верх и ширина (растёт по подписи до 14 % ширины экрана).
const RAIL_LEFT_PT := 8.0
const RAIL_TOP_PT := 12.0
const RAIL_MIN_PT := 96.0
const RAIL_MAX_FRACTION := 0.14
## Портрет шире этой доли — планшет.
const TABLET_RATIO := 0.66


static func layer_scale(canvas: Vector2) -> float:
	return ScreenFit.units_per_pt(canvas) / UNIT


static func view_pt(canvas: Vector2) -> Vector2:
	return canvas / maxf(0.001, ScreenFit.units_per_pt(canvas))


static func width_pt(room_pt: float) -> float:
	return minf(WIDTH_PT, room_pt - 2.0 * SIDE_PT)


## Ширина рамы дока вкладки: на ПК — ширина дока по `dock_width` (до 480 pt), на телефоне и планшете — как у окна.
static func dock_window_width_pt(room_pt: float) -> float:
	return room_pt if room_pt > WIDTH_PT + 2.0 * SIDE_PT else width_pt(room_pt)


## Ширина содержимого рамы дока вкладки.
static func dock_content_width_pt(room_pt: float) -> float:
	var fields: Array = ThemeBuilder.WINDOW_FIELDS_PT["slate"]
	return dock_window_width_pt(room_pt) - float(fields[0]) - float(fields[2])


## Зазор между кнопками столбиком и в ряд.
static func space_buttons(box: BoxContainer) -> void:
	box.add_theme_constant_override("separation", roundi(BUTTON_GAP_PT * UNIT))


## Ширина содержимого рамы: по ней стоят кнопки во всю ширину.
static func content_width_pt(room_pt: float) -> float:
	var fields: Array = ThemeBuilder.WINDOW_FIELDS_PT["slate"]
	return width_pt(room_pt) - float(fields[0]) - float(fields[2])


## Ставит раму «экрана» в область host: верх и низ по правилу, ширина рамы постоянная.
## clear_bottom_pt — место под рамой до нижнего края области.
static func place_screen(window: Control, host: Vector2, canvas: Vector2, clear_bottom_pt := BOTTOM_PT) -> void:
	var fit := layer_scale(canvas)
	var area := host / (fit * UNIT)
	var width := width_pt(area.x)
	window.scale = Vector2.ONE * fit
	window.size = Vector2(width, maxf(0.0, area.y - SCREEN_TOP_PT - clear_bottom_pt)) * UNIT
	window.position = (Vector2((area.x - width) * 0.5, SCREEN_TOP_PT) * UNIT * fit).round()


## Окно поверх всего экрана: затемнение на всю область, раму внутри ставит само окно.
static func cover(window: Control, host: Vector2, canvas: Vector2) -> void:
	var fit := layer_scale(canvas)
	if fit <= 0.0:
		return
	window.set_anchors_preset(Control.PRESET_TOP_LEFT)
	window.position = Vector2.ZERO
	window.scale = Vector2.ONE * fit
	window.size = host / fit


## Класс экрана по виду в pt: &"phone", &"tablet" (портрет, доля ≥ 0,66) или &"desktop" (ширина больше высоты).
static func screen_class(view: Vector2) -> StringName:
	if view.x > view.y:
		return &"desktop"
	return &"tablet" if view.y > 0.0 and view.x / view.y >= TABLET_RATIO else &"phone"


static func is_desktop(view: Vector2) -> bool:
	return screen_class(view) == &"desktop"


## Рейка вкладок ПК; label_pt — ширина самой длинной кнопки рейки.
static func rail_rect(view: Vector2, label_pt := 0.0) -> Rect2:
	var width := minf(maxf(RAIL_MIN_PT, label_pt), maxf(RAIL_MIN_PT, view.x * RAIL_MAX_FRACTION))
	return Rect2(RAIL_LEFT_PT, RAIL_TOP_PT, width, maxf(160.0, view.y - 2.0 * RAIL_TOP_PT))


## Верх рамы дока, под которым остаётся виден ряд валют HUD (телефон, планшет): низ ряда, зазор и стяг над рамой.
static func top_below_currencies() -> float:
	return CurrencyRow.ROW_Y_PT + CurrencyRow.HEIGHT_PT * 0.5 + HUD_GAP_PT + PERCH_PT


## Ширина окна вида kind: &"list" (Отряд, Реликвии, карточка), &"menu" («Ещё»), &"data" (Статистика, Настройки),
## &"catalog" (Коллекция). На телефоне — 374, на планшете — до 480, на ПК список — 40 % не шире 480.
static func dock_width(view: Vector2, kind: StringName, columns := 1) -> float:
	var room := view.x - 2.0 * SIDE_PT
	match screen_class(view):
		&"desktop":
			if kind == &"list":
				return clampf(roundf(view.x * DOCK_FRACTION), WIDTH_PT, DOCK_MAX_PT)
			if columns >= 2 and kind in [&"data", &"catalog"]:
				return TWO_COLUMNS_PT
			return WIDTH_PT
		&"tablet":
			return clampf(room, minf(WIDTH_PT, room), DOCK_MAX_PT) if kind != &"menu" else minf(WIDTH_PT, room)
	return minf(WIDTH_PT, room)


## Окно у рейки (ПК) или по центру (телефон, планшет). rail_right — правый край рейки в pt (на ПК);
## content_h — высота окна по содержимому; bottom_limit — нижняя граница области (вкладки на телефоне).
## Верх — 38 pt, у «Ещё» на телефоне — 180 pt, под плашкой этапа. Высота по содержимому, не выше места.
static func dock_rect(view: Vector2, kind: StringName, rail_right := 0.0, content_h := INF, columns := 1,
		bottom_limit := -1.0) -> Rect2:
	var desktop := is_desktop(view)
	var width := dock_width(view, kind, columns)
	var left := rail_right + SIDE_PT if desktop else roundf((view.x - width) * 0.5)
	var top := SCREEN_TOP_PT if desktop or kind != &"menu" else WINDOW_TOP_PT
	var bottom := bottom_limit if bottom_limit >= 0.0 else view.y - BOTTOM_PT
	return Rect2(left, top, width, _fit_height(content_h, bottom - top))


## Витрина карточек («Наборы», решение Р-5 от 07.12.2026): колонок 2 на телефоне, 3 на планшете и на ПК.
## Окно стоит там же и такой же ширины, как окно списка («Отряд»): на ПК оно не заходит на HUD и закрывает «Отряд» целиком.
const SHELF_GAP_PT := 8.0


static func shelf_columns(view: Vector2) -> int:
	match screen_class(view):
		&"desktop", &"tablet":
			return 3
	return 2


static func shelf_width(view: Vector2) -> float:
	return dock_width(view, &"list")


## Окно витрины: док у рейки (ПК) или по центру, ширина по числу колонок, высота до низа области.
static func shelf_rect(view: Vector2, rail_right := 0.0, bottom_limit := -1.0) -> Rect2:
	var rect := dock_rect(view, &"list", rail_right, INF, 1, bottom_limit)
	var width := shelf_width(view)
	var left := rail_right + SIDE_PT if is_desktop(view) else roundf((view.x - width) * 0.5)
	return Rect2(left, rect.position.y, width, rect.size.y)


## Ширина одной карточки в pt по ширине окна витрины и числу колонок.
static func shelf_card_width_pt(window_width_pt: float, columns: int) -> float:
	var fields: Array = ThemeBuilder.WINDOW_FIELDS_PT["slate"]
	var content := window_width_pt - float(fields[0]) - float(fields[2])
	return floorf((content - SHELF_GAP_PT * float(columns - 1)) / float(columns))


## Сколько колонок у окна данных: две — только на ПК, если одна колонка выше 0,75 доступной высоты
## и колонка сцены рядом остаётся не уже 320 pt.
static func columns_for(view: Vector2, kind: StringName, rail_right: float, one_column_h: float) -> int:
	if not is_desktop(view) or kind not in [&"data", &"catalog"]:
		return 1
	var room := view.y - SCREEN_TOP_PT - BOTTOM_PT
	var scene := view.x - (rail_right + SIDE_PT) - TWO_COLUMNS_PT - SIDE_PT
	return 2 if one_column_h > room * TWO_COLUMNS_FILL and scene >= SCENE_MIN_PT else 1


## Левый край колонки сцены рядом с доком (бой, значок связи).
static func scene_left(rail_right: float, dock_w: float) -> float:
	return rail_right + SIDE_PT + dock_w + SIDE_PT


## Модальное окно в прямоугольнике хозяина host (pt экрана): по центру по ширине, верх 180 pt
## (или 38, если выше места нет), высота по содержимому.
static func modal_rect(view: Vector2, host: Rect2, content_h: float) -> Rect2:
	if not host.has_area():
		host = Rect2(Vector2.ZERO, view)
	var width := minf(WIDTH_PT, host.size.x - 2.0 * SIDE_PT)
	var bottom := host.end.y - BOTTOM_PT
	var top := maxf(host.position.y, WINDOW_TOP_PT)
	if content_h > bottom - top:
		top = maxf(host.position.y, SCREEN_TOP_PT)
	return Rect2(host.position.x + roundf((host.size.x - width) * 0.5), top, width, _fit_height(content_h, bottom - top))


## Окно действия в рамке хозяина host (К5, Кл-4; pt экрана): ширина и стяг хозяина, верх по верху хозяина,
## высота по содержимому (верх — по anchor_h, если задан). Не помещается до низа хозяина — окно поднимается, но не выше 38 pt, остаток прокручивается.
static func action_rect(view: Vector2, host: Rect2, content_h: float, anchor_h := -1.0) -> Rect2:
	if not host.has_area():
		host = dock_rect(view, &"list")
	var bottom := host.end.y
	var top := maxf(host.position.y, SCREEN_TOP_PT)
	# Верх считается по anchor_h (самая высокая вкладка окна), высота — по content_h (открытая вкладка):
	# верх и полоса вкладок не двигаются при переключении.
	var anchor := content_h if anchor_h < 0.0 else maxf(anchor_h, content_h)
	if anchor > bottom - top:
		top = maxf(SCREEN_TOP_PT, bottom - anchor)
	return Rect2(host.position.x, top, host.size.x, _fit_height(content_h, bottom - top))


## Лист в прямоугольнике хозяина host (pt экрана): ширина хозяина, верх не выше 38 pt,
## высота по содержимому (fit_content) или до низа хозяина. Без хозяина — док списка.
static func sheet_rect(view: Vector2, host: Rect2, content_h := INF, fit_content := false) -> Rect2:
	if not host.has_area():
		host = dock_rect(view, &"list")
	var top := maxf(host.position.y, SCREEN_TOP_PT)
	var room := host.end.y - top
	return Rect2(host.position.x, top, host.size.x, _fit_height(content_h, room) if fit_content else maxf(0.0, room))


## Ставит окно в прямоугольник rect_pt (pt экрана, от левого верхнего угла вида): масштаб слоя из ScreenFit,
## единицы окна — UNIT на pt. Стяг и «×» сидят на PERCH_PT выше рамы: верх рамы не выше SCREEN_TOP_PT,
## иначе окно сдвигается вниз с предупреждением. Возвращает итоговый прямоугольник в pt.
static func place(window: Control, rect_pt: Rect2, canvas: Vector2) -> Rect2:
	var rect := rect_pt
	if rect.position.y < SCREEN_TOP_PT:
		# Нулевой верх — хозяин ещё не разложен (первый кадр); остальное — ошибка места окна в сцене.
		if rect.position.y > 0.0:
			push_warning("Frame.place: верх окна %s на %.1f pt, выше %.0f pt — стяг вышел бы из кадра" % [window.name, rect.position.y, SCREEN_TOP_PT])
		rect.position.y = SCREEN_TOP_PT
	var units := ScreenFit.units_per_pt(canvas)
	var parent := window.get_parent() as CanvasItem
	var to_parent := Transform2D.IDENTITY
	if parent != null and parent.is_inside_tree():
		to_parent = parent.get_global_transform_with_canvas().affine_inverse()
	var origin := to_parent * (rect.position * units)
	# Обратное преобразование родителя несёт 1 / масштаб родителя: окно получает свой масштаб слоя поверх него.
	var fit := units / UNIT * maxf(0.0001, to_parent.get_scale().x)
	window.set_anchors_preset(Control.PRESET_TOP_LEFT)
	window.scale = Vector2.ONE * fit
	window.size = rect.size * UNIT
	window.position = origin.round()
	return rect


## Окно данных (Статистика, Настройки): док у рейки, на ПК одна или две колонки (`columns_for`),
## высота по содержимому. list — список plain_list в теле окна; window — окно кита с `full_screen`.
static func place_data(window: Control, list: Control, canvas: Vector2, rail_right := 0.0, bottom_limit := -1.0) -> Rect2:
	var view := view_pt(canvas)
	var panel := window.get_node("Panel") as Control
	var scroll := list.get_child(0) as Control
	var chrome := (panel.get_combined_minimum_size().y - scroll.get_combined_minimum_size().y) / UNIT
	var columns := columns_for(view, &"data", rail_right, chrome + float(list.call("one_column_height_pt")))
	list.call("set_columns", columns)
	var content := chrome + float(list.call("content_height_pt"))
	return place(window, dock_rect(view, &"data", rail_right, content, columns, bottom_limit), canvas)


## Место подсказки `tip` (К3) в pt экрана. Порядок: над элементом, сбоку в той же строке, под элементом.
## Берётся первое место внутри рамы bounds, где подсказка не закрывает элемент, шапку окна (`header`)
## и нажимаемое из `avoid`. Если ни одно не подошло, строка у низа рамы над кнопками.
static func tip_rect(anchor: Rect2, tip_size: Vector2, bounds: Rect2, header := Rect2(), avoid: Array = [], gap := TIP_GAP_PT) -> Rect2:
	var centered_x := clampf(anchor.get_center().x - tip_size.x * 0.5, bounds.position.x, maxf(bounds.position.x, bounds.end.x - tip_size.x))
	var middle_y := anchor.get_center().y - tip_size.y * 0.5
	var spots := [
		Rect2(Vector2(centered_x, anchor.position.y - gap - tip_size.y), tip_size),
		Rect2(Vector2(anchor.end.x + gap, middle_y), tip_size),
		Rect2(Vector2(anchor.position.x - gap - tip_size.x, middle_y), tip_size),
		Rect2(Vector2(centered_x, anchor.end.y + gap), tip_size),
	]
	for spot: Rect2 in spots:
		if not bounds.encloses(spot) or spot.intersects(anchor) or (header.has_area() and spot.intersects(header)):
			continue
		var blocked := false
		for other: Rect2 in avoid:
			if spot.intersects(other):
				blocked = true
				break
		if not blocked:
			return spot
	# Свободная полоса по высоте рамы, ближайшая к элементу: подсказка не ложится ни на нажимаемое, ни на подписи.
	var best := Rect2()
	var best_distance := INF
	var step := maxf(1.0, tip_size.y * 0.5)
	var y := bounds.position.y
	while y + tip_size.y <= bounds.end.y:
		var spot := Rect2(Vector2(centered_x, y), tip_size)
		var free := not spot.intersects(anchor) and not (header.has_area() and spot.intersects(header))
		if free:
			for other: Rect2 in avoid:
				if spot.intersects(other):
					free = false
					break
		if free:
			var distance := absf(spot.get_center().y - anchor.get_center().y)
			if distance < best_distance:
				best_distance = distance
				best = spot
		y += step
	if best.has_area():
		return best
	# Запасное место: строка у низа рамы выше самого высокого нажимаемого в нижней части.
	var bottom_y := bounds.end.y - gap - tip_size.y
	for other: Rect2 in avoid:
		var spot := Rect2(Vector2(centered_x, bottom_y), tip_size)
		if spot.intersects(other) and other.position.y > bounds.position.y + bounds.size.y * 0.5:
			bottom_y = minf(bottom_y, other.position.y - gap - tip_size.y)
	var fallback := Rect2(Vector2(centered_x, bottom_y), tip_size)
	if fallback.intersects(anchor):
		# Подсказка не ложится на свою кнопку: вплотную над ней, а если сверху рама кончилась, то под ней.
		var above := Rect2(Vector2(centered_x, anchor.position.y - gap - tip_size.y), tip_size)
		var below := Rect2(Vector2(centered_x, anchor.end.y + gap), tip_size)
		fallback = above if above.position.y >= bounds.position.y or not bounds.encloses(below) else below
	return fallback


static func _fit_height(content_h: float, room: float) -> float:
	room = maxf(0.0, room)
	if is_inf(content_h) or content_h <= 0.0:
		return room
	return minf(room, maxf(MIN_HEIGHT_PT, ceilf(content_h)))
