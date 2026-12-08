## Валюта в интерфейсе (замечание владельца V4): значок и число без подложки.
## Виды: цена, награда «+N», «Не хватает N». Баланс показывают currency_chip и balance_tile с тем же значком.
## Значок у всех валют один: рисунок заполняет одинаковое место, тень снизу одна и та же.
extends HBoxContainer

const Builder := preload("res://ui/theme/soulmarked_theme.gd")
const Locale := preload("res://core/locale.gd")
const ICON_PATH := "res://assets/ui/icons/currency_%s_2x.png"
## Не валюта, но тоже цена: билет удвоения.
const ICON_PATHS := {"double_ticket": "res://assets/ui/icons/hud_scroll_2x.png"}
const SHORT_KEY := "kit.money.short"
const REWARD_INK := Color(0.96, 0.78, 0.36)
const SHORT_INK := Color(1.0, 0.5, 0.4)
## Рисунок занимает 0,86 стороны значка; тень ниже рисунка на 0,05 и размыта на 0,04 стороны.
const ICON_RATIO := 1.35
const SIDE := 128
const FILL := 0.86
const SHADOW_DROP := 0.05
const SHADOW_BLUR := 0.04
const SHADOW_ALPHA := 0.6
static var _icons: Dictionary = {}

enum Kind { PRICE, REWARD, SHORT }

@export var kind := Kind.PRICE:
	set(value):
		kind = value
		_refresh()
@export var currency := "crystals":
	set(value):
		currency = value
		_refresh()
@export var amount := "":
	set(value):
		amount = value
		_refresh()
@export var size_pt := 16.0:
	set(value):
		size_pt = value
		_refresh()
## Подпись с единицей цены может переноситься, не расширяя строку каталога.
@export var wrap_amount := false:
	set(value):
		wrap_amount = value
		_refresh()
## В узком слоте переносится подпись нехватки, сумма остаётся целой.
@export var wrap_caption := false:
	set(value):
		wrap_caption = value
		_refresh()

## Цвет числа; без него — цвет вида.
var ink: Variant = null:
	set(value):
		ink = value
		_refresh()

var _caption := Label.new()
var _icon := TextureRect.new()
var _value := Label.new()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	alignment = BoxContainer.ALIGNMENT_CENTER
	_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	for node: Control in [_caption, _icon, _value]:
		node.mouse_filter = Control.MOUSE_FILTER_IGNORE
		node.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		add_child(node)
	for label: Label in [_caption, _value]:
		label.theme_type_variation = &"WindowMessage"


func _ready() -> void:
	_refresh()


func _enter_tree() -> void:
	Locale.bind_language(self, _on_language_changed, false)


func _exit_tree() -> void:
	Locale.unbind_language(self, _on_language_changed)


func _on_language_changed(_code: String) -> void:
	_refresh()


func set_money(value: String, id: String) -> void:
	currency = id
	amount = value


func _refresh() -> void:
	if not is_node_ready():
		return
	var units := float(Builder.UNITS_PER_PT)
	add_theme_constant_override("separation", roundi(size_pt * 0.25 * units))
	_icon.texture = icon(currency)
	_icon.visible = _icon.texture != null
	_icon.custom_minimum_size = Vector2.ONE * roundf(size_pt * ICON_RATIO * units)
	_caption.visible = kind == Kind.SHORT
	_caption.text = Locale.tr_key(SHORT_KEY) if kind == Kind.SHORT else ""
	_caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if wrap_caption else TextServer.AUTOWRAP_OFF
	_caption.size_flags_horizontal = Control.SIZE_EXPAND_FILL if wrap_caption else Control.SIZE_FILL
	_value.text = ("+" if kind == Kind.REWARD and not amount.begins_with("+") else "") + amount
	_value.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if wrap_amount else TextServer.AUTOWRAP_OFF
	_value.size_flags_horizontal = Control.SIZE_EXPAND_FILL if wrap_amount else Control.SIZE_FILL
	var color := Color.WHITE
	match kind:
		Kind.PRICE: color = get_theme_color("text_primary", Builder.TOKEN_TYPE)
		Kind.REWARD: color = REWARD_INK
		Kind.SHORT: color = SHORT_INK
	if ink is Color:
		color = ink
	for label: Label in [_caption, _value]:
		label.add_theme_font_size_override("font_size", roundi(size_pt * units))
		label.add_theme_color_override("font_color", color)


## Значок валюты с общей тенью. Любой рисунок currency_* приводится к одному месту.
static func icon(id: String) -> Texture2D:
	if _icons.has(id):
		return _icons[id]
	var path: String = ICON_PATHS.get(id, ICON_PATH % id)
	var source := load(path) as Texture2D if ResourceLoader.exists(path) else null
	_icons[id] = _with_shadow(source)
	return _icons[id]


static func _with_shadow(source: Texture2D) -> Texture2D:
	var image := source.get_image() if source != null else null
	if image == null or image.is_empty():
		return source
	if image.is_compressed():
		image.decompress()
	image.convert(Image.FORMAT_RGBA8)
	image = image.get_region(image.get_used_rect())
	var fit := SIDE * FILL / maxf(image.get_width(), image.get_height())
	image.resize(maxi(1, roundi(image.get_width() * fit)), maxi(1, roundi(image.get_height() * fit)), Image.INTERPOLATE_LANCZOS)
	var rect := Rect2i(Vector2i.ZERO, image.get_size())
	var origin := (Vector2i.ONE * SIDE - image.get_size()) / 2
	origin.y -= roundi(SIDE * SHADOW_DROP * 0.5)
	var black := Image.create_empty(rect.size.x, rect.size.y, false, Image.FORMAT_RGBA8)
	black.fill(Color(0, 0, 0, SHADOW_ALPHA))
	var result := Image.create_empty(SIDE, SIDE, false, Image.FORMAT_RGBA8)
	result.fill(Color(0, 0, 0, 0))
	result.blit_rect_mask(black, image, rect, origin + Vector2i(0, roundi(SIDE * SHADOW_DROP)))
	var small := maxi(1, roundi(1.0 / SHADOW_BLUR))
	result.resize(small, small, Image.INTERPOLATE_BILINEAR)
	result.resize(SIDE, SIDE, Image.INTERPOLATE_CUBIC)
	result.blend_rect(image, rect, origin)
	result.generate_mipmaps()
	return ImageTexture.create_from_image(result)
