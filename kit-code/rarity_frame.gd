extends PanelContainer

const DeviceSettings := preload("res://core/device_settings.gd")
const MIN_RARITY := 1
const MAX_RARITY := 11
const CELESTIAL_RARITY := 8
const GLOW_HALF_CYCLE := 1.0
const GLOW_PEAK := Color(1.14, 1.14, 1.14)
# Внешний силуэт и просвет в пикселях мастеров работы 23 (x, y, w, h).
const FRAME_CROPS := [
	[Rect2(32, 34, 416, 412), Rect2(66, 71, 348, 338)],
	[Rect2(12, 34, 456, 411), Rect2(73, 73, 333, 334)],
	[Rect2(8, 22, 463, 436), Rect2(61, 61, 357, 353)],
	[Rect2(7, 22, 466, 436), Rect2(55, 62, 369, 362)],
	[Rect2(7, 21, 466, 438), Rect2(68, 68, 345, 342)],
	[Rect2(8, 23, 464, 433), Rect2(71, 79, 337, 326)],
	[Rect2(4, 43, 471, 393), Rect2(86, 93, 306, 294)],
	[Rect2(7, 46, 466, 387), Rect2(93, 107, 293, 267)],
	[Rect2(7, 30, 466, 419), Rect2(93, 93, 295, 262)],
	[Rect2(20, 7, 439, 466), Rect2(98, 124, 283, 260)],
	[Rect2(3, 2, 474, 475), Rect2(94, 113, 295, 265)],
]
const RARITY_TYPES := [
	"RarityFrameCommon", "RarityFrameUncommon", "RarityFrameRare",
	"RarityFrameEpic", "RarityFrameHeroic", "RarityFrameLegendary",
	"RarityFrameMythic", "RarityFrameCelestial", "RarityFramePrimordial",
	"RarityFrameAscendant", "RarityFrameGalactic",
]
const DEFAULT_SIZE_PT := 52
const SIZES_PT := [48, 52, 96, 160]
const STATES := ["normal", "loading", "empty"]

@export_range(1, 11) var rarity: int = MIN_RARITY:
	set = set_rarity

var size_pt: int = 0:
	set = set_size_pt

var state: String = "normal":
	set = set_state

var _device := DeviceSettings.shared()
var _glow_tween: Tween
var _static_tint := Color.WHITE


func set_rarity(value: int) -> void:
	rarity = clampi(value, MIN_RARITY, MAX_RARITY)
	if is_node_ready():
		_apply()


func set_size_pt(value: int) -> void:
	size_pt = value if value in SIZES_PT else 0
	if is_node_ready():
		custom_minimum_size = _get_minimum_size()
		size = custom_minimum_size


func set_state(value: String) -> void:
	state = value if value in STATES else "normal"
	if is_node_ready():
		_apply()


func _get_minimum_size() -> Vector2:
	var side := size_pt if size_pt > 0 else DEFAULT_SIZE_PT
	return Vector2.ONE * side * get_theme_constant("units_per_pt", &"KitTokens")


func border_style() -> StyleBox:
	return get_theme_stylebox("panel")


func border_color() -> Color:
	return get_theme_color(&"border_color")


func portrait_rect() -> Rect2:
	if rarity == MIN_RARITY:
		# Обод образца 15 / 15 / 15 / 13 px при высоте 178 px.
		var rim := size.y * 15.0 / 178.0
		var bottom := size.y * 13.0 / 178.0
		return Rect2(rim, rim, size.x - 2 * rim, size.y - rim - bottom)
	# Плотный кроп мастера оставляет на старших рангах место шипам и лучам.
	var outer: Rect2 = FRAME_CROPS[rarity - 1][0]
	var aperture: Rect2 = FRAME_CROPS[rarity - 1][1]
	var factor := size / outer.size
	return Rect2((aperture.position - outer.position) * factor, aperture.size * factor)


func set_portrait(texture: Texture2D) -> void:
	var portrait := get_node_or_null("Portrait") as TextureRect
	if portrait == null:
		portrait = TextureRect.new()
		portrait.name = "Portrait"
		portrait.mouse_filter = MOUSE_FILTER_IGNORE
		portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		portrait.show_behind_parent = true
		add_child(portrait)
	portrait.texture = texture


func _enter_tree() -> void:
	_device.changed.connect(_on_device_settings_changed)


func _exit_tree() -> void:
	_device.changed.disconnect(_on_device_settings_changed)
	_stop_glow()


func _ready() -> void:
	# Носитель может передать портрет дочерним TextureRect. Обод виден поверх него.
	var portrait := get_node_or_null("Portrait") as TextureRect
	if portrait != null:
		portrait.show_behind_parent = true
	custom_minimum_size = _get_minimum_size()
	if size_pt > 0:
		size = custom_minimum_size
	resized.connect(_fit_border)
	visibility_changed.connect(_refresh_glow)
	_apply()


func _apply() -> void:
	theme_type_variation = RARITY_TYPES[rarity - MIN_RARITY]
	if state != "normal":
		add_theme_stylebox_override("panel", theme.get_stylebox(state, &"RarityFrame"))
		_refresh_glow()
		return
	var style := theme.get_stylebox("panel", theme_type_variation).duplicate() as StyleBoxTexture
	style.region_rect = FRAME_CROPS[rarity - 1][0]
	if theme_type_variation == &"RarityFrameHeroic":
		# У мастера цветная вставка внизу, а на эталоне оттенок виден по всему ободу.
		style.modulate_color = Color.WHITE.lerp(border_color(), 0.36)
	add_theme_stylebox_override("panel", style)
	_fit_border()
	_refresh_glow()


func _on_device_settings_changed(_settings: Dictionary) -> void:
	_refresh_glow()


func _refresh_glow() -> void:
	if state != "normal" or rarity < CELESTIAL_RARITY or not is_visible_in_tree() \
			or _device.get_settings()["quality_preset"] == "low":
		_stop_glow()
		return
	if _glow_tween != null:
		return
	# Меняется яркость обода, дочерний портрет сохраняет свой цвет.
	_static_tint = self_modulate
	_glow_tween = create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_glow_tween.tween_property(self, "self_modulate", _static_tint * GLOW_PEAK, GLOW_HALF_CYCLE)
	_glow_tween.tween_property(self, "self_modulate", _static_tint, GLOW_HALF_CYCLE)


func _stop_glow() -> void:
	if _glow_tween != null:
		_glow_tween.kill()
		_glow_tween = null
		self_modulate = _static_tint


func _fit_border() -> void:
	if state != "normal" or not has_theme_stylebox_override("panel"):
		return
	var style := border_style()
	var opening := portrait_rect()
	style.content_margin_left = opening.position.x
	style.content_margin_top = opening.position.y
	style.content_margin_right = size.x - opening.end.x
	style.content_margin_bottom = size.y - opening.end.y
