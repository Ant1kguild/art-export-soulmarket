## Сколько единиц холста приходится на pt экрана (Р9).
##
## Проект растягивает холст от базы 720×1280 (canvas_items, expand), поэтому на 390 pt
## телефона в браузере приходится 720 единиц, а в кадре Godot на холсте 390 px — 390.
## Слой сборки масштабируется так, чтобы 390 pt занимали ширину холста в портрете
## (не меньше 640 pt по высоте, как компактный экран схем) и 780 pt — высоту в широком окне.
## Кадры Godot 390×844 и 1280×720 получают прежние 1,0 и 720/780 единицы на pt.
extends RefCounted

const PORTRAIT_WIDTH_PT := 390.0
const COMPACT_HEIGHT_PT := 640.0
const LANDSCAPE_HEIGHT_PT := 780.0


static func units_per_pt(canvas: Vector2) -> float:
	if canvas.x > canvas.y:
		return canvas.y / LANDSCAPE_HEIGHT_PT
	return minf(canvas.x / PORTRAIT_WIDTH_PT, canvas.y / COMPACT_HEIGHT_PT)


## Нижний системный отступ телефона в pt (полоса «домой» iOS, жесты Android). В браузере и кадрах Godot — 0.
static func bottom_inset_pt(canvas: Vector2) -> float:
	if not OS.has_feature("mobile"):
		return 0.0
	var screen := Vector2(DisplayServer.screen_get_size())
	var safe := DisplayServer.get_display_safe_area()
	if screen.x <= 0.0:
		return 0.0
	var inset_px := maxf(0.0, screen.y - float(safe.end.y))
	var pt_per_px := (canvas.x / units_per_pt(canvas)) / screen.x if canvas.y >= canvas.x else (canvas.y / units_per_pt(canvas)) / screen.y
	return inset_px * pt_per_px
