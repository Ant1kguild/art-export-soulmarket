extends RefCounted
## Число в слоте кита (Св-73, №41, №19): слот не растёт от числа. Сначала кегль уменьшается до 75 % роли,
## затем мантисса теряет знаки после точки («1.01K» → «1.0K» → «1K»), и только потом кегль идёт до 60 %.
## Суффикс порядка («K», «af», «e15») и знак не обрезаются никогда: «1.01» вместо «1.01K» — неверное число.

const MIN_RATIO := 0.75
const LAST_RATIO := 0.6

static var _decimal := RegEx.create_from_string("(\\d+)\\.(\\d+)")


## Записи числа от полной к самой короткой. В каждой следующей у всех дробных частей на знак меньше;
## нули в конце дроби и пустая дробь убираются вместе с точкой. Суффикс и знак остаются.
static func shorter_forms(text: String) -> PackedStringArray:
	var forms := PackedStringArray([text])
	var current := text
	while true:
		var next := _drop_digit(current)
		if next == current:
			break
		forms.append(next)
		current = next
	return forms


static func _drop_digit(text: String) -> String:
	var result := ""
	var cursor := 0
	for found: RegExMatch in _decimal.search_all(text):
		result += text.substr(cursor, found.get_start() - cursor)
		var fraction := found.get_string(2)
		fraction = fraction.substr(0, fraction.length() - 1).rstrip("0")
		result += found.get_string(1) + ("" if fraction.is_empty() else "." + fraction)
		cursor = found.get_end()
	return result + text.substr(cursor)


## Подбор записи и кегля для места `room` (в пикселях темы): {"text": String, "size": int}.
## Если не помещается и самая короткая запись на 60 %, возвращается она: суффикс важнее поля.
static func fit(font: Font, text: String, base_size: int, room: float) -> Dictionary:
	var width := func(copy: String, font_size: int) -> float:
		return font.get_string_size(copy, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var font_size := base_size
	var floor_size := roundi(base_size * MIN_RATIO)
	while font_size > floor_size and width.call(text, font_size) > room:
		font_size -= 1
	if width.call(text, font_size) <= room:
		return {"text": text, "size": font_size}
	var forms := shorter_forms(text)
	for copy: String in forms:
		if width.call(copy, font_size) <= room:
			return {"text": copy, "size": font_size}
	var shortest: String = forms[forms.size() - 1]
	var last_size := roundi(base_size * LAST_RATIO)
	while font_size > last_size and width.call(shortest, font_size) > room:
		font_size -= 1
	return {"text": shortest, "size": font_size}


## Ставит подобранное число в подпись: перенос и многоточие выключены, чтобы движок не срезал суффикс.
static func apply(label: Label, text: String, base_size: int, room: float) -> void:
	var fitted := fit(label.get_theme_font("font"), text, base_size, room)
	label.text = fitted.text
	label.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	label.clip_text = false
	label.add_theme_font_size_override("font_size", int(fitted.size))
