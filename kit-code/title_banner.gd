## Шапка окна: стяг с заголовком по центру, «×» справа и «←» слева. Есть только у рамы окна.
## Место и размеры задаёт window_frame.gd; экраны не собирают свою шапку и не двигают её части (замечание владельца V3).
extends Control

signal close_requested
signal back_requested

const Builder := preload("res://ui/theme/soulmarked_theme.gd")
const Locale := preload("res://core/locale.gd")
const DeviceSettings = preload("res://core/device_settings.gd")
const Frame := preload("res://ui/kit/window_frame.gd")
## Висячее знамя — рисунок Codex ImageGen (assets/images/ui-title-banner), 1466×228 px в 2x.
const BANNER := preload("res://assets/ui/materials/title_banner_2x.png")
## Поля 9-slice: обтрёпанные концы со швами не растягиваются, середина ткани тянется.
const BANNER_EDGE_PX := 64
## Кромка бахромы снизу: оптический центр ткани выше геометрического.
const FRINGE_RATIO := 0.08
const MIN_FONT_RATIO := 0.6
## Мягкая тень полотна: поле вокруг растра, сдвиг вниз и плотность.
const SHADOW_PAD_PT := 8.0
const SHADOW_DROP_PT := 4.0
const SHADOW_ALPHA := 0.6
static var _scaled: Dictionary = {}
static var _shadows: Dictionary = {}

@export var title := "":
	set(value):
		title = value
		if is_node_ready():
			_apply_title()

@export var show_close := false:
	set(value):
		if show_close == value:
			return
		show_close = value
		update_minimum_size()
		if is_node_ready():
			_layout()

## «←» и «×» вместе не стоят. Снимает флаг только шапка, где «←» — не выход, а вход (значок Коллекции в «Отряде»).
@export var exclusive_exit := true:
	set(value):
		exclusive_exit = value
		if is_node_ready():
			_layout()

@export var show_back := false:
	set(value):
		show_back = value
		update_minimum_size()
		if is_node_ready():
			_layout()

## Поле плиты слева и справа от узла, в единицах темы: по нему кнопки встают на углы плиты.
var plate_fields := Vector2.ZERO:
	set(value):
		if plate_fields != value:
			plate_fields = value
			if is_node_ready():
				_layout()

@export var title_variation: StringName = &"WindowBannerTitle":
	set(value):
		title_variation = value
		if is_node_ready():
			_apply_title()

@export_enum("ru", "en") var language := "ru":
	set(value):
		language = "en" if value.to_lower() == "en" else "ru"
		_language_explicit = true
		if is_node_ready():
			_apply_title()

var _language_explicit := false

var _shadow: NinePatchRect

@onready var _ribbon: NinePatchRect = $Ribbon
@onready var _title: Label = $Title
@onready var _close: Button = $CloseButton
@onready var _back: Button = $BackButton


func _enter_tree() -> void:
	DeviceSettings.shared().changed.connect(_on_device_settings_changed)
	Locale.bind_language(self, _on_language_changed, false)
	if not _language_explicit:
		var active := Locale.get_language()
		if language != active:
			language = active
			_language_explicit = false


func _exit_tree() -> void:
	DeviceSettings.shared().changed.disconnect(_on_device_settings_changed)
	Locale.unbind_language(self, _on_language_changed)


func _on_device_settings_changed(_settings: Dictionary) -> void:
	if is_node_ready():
		_layout()


func _on_language_changed(code: String) -> void:
	language = code
	_language_explicit = false


func _ready() -> void:
	_shadow = NinePatchRect.new()
	_shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shadow.self_modulate.a = SHADOW_ALPHA
	add_child(_shadow)
	move_child(_shadow, 0)
	if not _language_explicit:
		language = Locale.get_language()
		_language_explicit = false
	_close.pressed.connect(close_requested.emit)
	_back.pressed.connect(back_requested.emit)
	resized.connect(_layout)
	_apply_title()


func set_title(text: String) -> void:
	title = text


func get_title_label() -> Label:
	return $Title


func get_close_button() -> Button:
	return $CloseButton


func get_back_button() -> Button:
	return $BackButton


func set_language(code: String) -> void:
	language = code


func _units() -> float:
	return float(Builder.UNITS_PER_PT)


## Внутри рамы лежит только нижняя часть стяга.
func _get_minimum_size() -> Vector2:
	return Vector2(Frame.BANNER_PT, Frame.BANNER_PT - Frame.PERCH_PT) * _units()


## Полотно выступает над узлом: жест «потянуть вниз» начинается с любой его части.
func _has_point(point: Vector2) -> bool:
	var perch := Frame.PERCH_PT * _units()
	return Rect2(0, -perch, size.x, size.y + perch).has_point(point)


func has_global_point(point: Vector2) -> bool:
	return _has_point(get_global_transform().affine_inverse() * point)


func _apply_title() -> void:
	_title.theme_type_variation = title_variation
	_title.text = title
	_title.language = language
	_close.set_locale(language)
	_back.set_locale(language)
	_layout()


func _layout() -> void:
	if not is_node_ready():
		return
	var units := _units()
	var height := Frame.BANNER_PT * units
	var top := -Frame.PERCH_PT * units
	var frame_left := -plate_fields.x
	var frame_width := size.x + plate_fields.x + plate_fields.y
	var texture := _banner_for(roundi(height))
	var edge := roundi(BANNER_EDGE_PX * float(texture.get_height()) / BANNER.get_height())
	_ribbon.texture = texture
	for side: Side in [SIDE_LEFT, SIDE_RIGHT]:
		_ribbon.set_patch_margin(side, edge)
	var banner_width := maxf(2.0 * edge, frame_width - 2.0 * Frame.BANNER_INSET_PT * units)
	_ribbon.position = Vector2(frame_left + floorf((frame_width - banner_width) * 0.5), top)
	_ribbon.size = Vector2(banner_width, height)
	var pad := roundi(SHADOW_PAD_PT * units)
	_shadow.texture = _shadow_for(texture, roundi(height), pad)
	for side: Side in [SIDE_LEFT, SIDE_RIGHT]:
		_shadow.set_patch_margin(side, edge + pad)
	_shadow.position = _ribbon.position + Vector2(-pad, SHADOW_DROP_PT * units - pad)
	_shadow.size = _ribbon.size + Vector2.ONE * 2.0 * pad
	# Подпись помещается между швами концов и сжимается, а не раздвигает стяг.
	var inner := banner_width - 2.0 * edge
	var base_size := get_theme_font_size("font_size", title_variation)
	var font := get_theme_font("font", title_variation)
	var font_size := base_size
	while font_size > roundi(base_size * MIN_FONT_RATIO) and font.get_string_size(_title.text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > inner:
		font_size -= 1
	var current := _title.get_theme_font_size("font_size")
	if font_size != current:
		if font_size == base_size:
			_title.remove_theme_font_size_override("font_size")
		else:
			_title.add_theme_font_size_override("font_size", font_size)
	_title.clip_text = true
	_title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_title.position = Vector2(_ribbon.position.x + edge, top - roundf(height * FRINGE_RATIO))
	_title.size = Vector2(inner, height)
	var side := float(get_theme_constant("touch_target", Builder.TOKEN_TYPE))
	var inset := Frame.CLOSE_INSET_PT * units + side * 0.5
	var buttons_top := -side * 0.5 - Frame.CLOSE_RISE_PT * units
	# Одна кнопка выхода на всех экранах (К5): «←» гасит «×», пока сцена не сняла exclusive_exit.
	_close.visible = show_close and not (show_back and exclusive_exit)
	_close.size = Vector2.ONE * side
	_close.position = Vector2(frame_left + frame_width - inset, buttons_top)
	_back.visible = show_back
	_back.size = Vector2.ONE * side
	_back.position = Vector2(frame_left + inset - side, buttons_top)


## Концы знамени сохраняют пропорции при любой ширине: 9-slice берёт растр высоты шапки,
## иначе поля в пикселях исходника растягивали бы концы по горизонтали.
static func _banner_for(height: int) -> Texture2D:
	if _scaled.has(height):
		return _scaled[height]
	var result: Texture2D = BANNER
	var image := BANNER.get_image()
	if image != null and not image.is_empty() and height > 0 and height < BANNER.get_height():
		if image.is_compressed():
			image.decompress()
		image.resize(maxi(1, roundi(image.get_width() * float(height) / image.get_height())), height, Image.INTERPOLATE_LANCZOS)
		result = ImageTexture.create_from_image(image)
	_scaled[height] = result
	return result


## Размытый силуэт полотна: уменьшение и обратное увеличение растра дают мягкий край без шейдера.
static func _shadow_for(texture: Texture2D, height: int, pad: int) -> Texture2D:
	if _shadows.has(height):
		return _shadows[height]
	var source := texture.get_image()
	var result: Texture2D = texture
	if source != null and not source.is_empty():
		if source.is_compressed():
			source.decompress()
		source.convert(Image.FORMAT_RGBA8)
		var black := Image.create_empty(source.get_width(), source.get_height(), false, Image.FORMAT_RGBA8)
		black.fill(Color.BLACK)
		var image := Image.create_empty(source.get_width() + 2 * pad, source.get_height() + 2 * pad, false, Image.FORMAT_RGBA8)
		image.blit_rect_mask(black, source, Rect2i(Vector2i.ZERO, source.get_size()), Vector2i(pad, pad))
		var full := image.get_size()
		for step in [2, 4, 8]:
			image.resize(maxi(1, full.x / step), maxi(1, full.y / step), Image.INTERPOLATE_BILINEAR)
		for step in [4, 2, 1]:
			image.resize(full.x / step, full.y / step, Image.INTERPOLATE_BILINEAR)
		result = ImageTexture.create_from_image(image)
	_shadows[height] = result
	return result
