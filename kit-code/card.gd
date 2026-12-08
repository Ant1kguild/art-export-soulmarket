extends PanelContainer

signal pressed

enum State { NORMAL, HOVER, PRESSED, DISABLED, FOCUS, SELECTED, LOCKED, NEW, NOTIFICATION, LOADING, EMPTY }

const Tip := preload("res://ui/kit/tip.gd")
const Frame = preload("res://ui/kit/rarity_frame.gd")
const Locale = preload("res://core/locale.gd")
const DeviceSettings = preload("res://core/device_settings.gd")
const SILHOUETTE := preload("res://assets/ui/card/hire_silhouette.png")
const ROMAN_TIERS := ["I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X"]
# Доли ряда 2 от высоты корпуса. Значок стихии сам оставляет поля вокруг медальона.
const MEDALLION_RATIO := 0.17
const ELEMENT_MEDALLION_RATIO := 49.0 / 55.0
const ART_INSETS := Vector4(0.05, 0.09, 0.13, 0.07)
const INSCRIPTION_GAP_RATIO := 0.01
const CAPTION_KEYS := {
	State.DISABLED: "kit.state.disabled",
	State.SELECTED: "kit.state.selected",
	State.LOCKED: "kit.state.locked",
	State.NEW: "kit.card.state.new",
	State.NOTIFICATION: "kit.card.state.notification",
	State.EMPTY: "kit.state.awaiting_hire",
}

@export_range(1, 11) var rarity: int = Frame.MIN_RARITY:
	set = set_rarity

var _state := State.NORMAL
var _detail := ""
var _hero_name := ""
var _caption := ""
var _level := 1
var _portrait: Texture2D = preload("res://ui/kit/rarity_frame_ladder_portrait.webp")
var _language := ""
var _language_explicit := false
var _name_font_size := 0
## Нижний предел кегля подписи имени на экране, px.
const MIN_NAME_PX := 12.0
## Ширина плашки имени — доля проёма рамки; не зависит от длины имени.
const NAME_PLATE_RATIO := 0.86
## Ширина плашки имени и поле подписи в единицах карточки; 0 — по проёму рамки. Экран может задать
## ширину под самое длинное имя каталога: плашка тогда шире рамки и выступает за её края поровну.
var name_plate_width := 0.0
var name_plate_pad := 0.0
## Плашки имени и уровня на портрете. В окне героя имя стоит на стяге, а уровень рядом, портрету остаются
## рамка, ранг и стихия (R11); в других местах карточка-аватар прежняя.
var show_plates := true:
	set(value):
		show_plates = value
		if is_node_ready():
			_apply_state()


func set_name_plate(width: float, pad: float) -> void:
	name_plate_width = maxf(0.0, width)
	name_plate_pad = maxf(0.0, pad)
	if is_node_ready():
		_place_parts()
@onready var _frame: Frame = %RarityFrame


func set_rarity(value: int) -> void:
	rarity = clampi(value, Frame.MIN_RARITY, Frame.MAX_RARITY)
	if is_node_ready():
		_apply_state()


func border_style() -> StyleBox:
	return _frame.border_style()


func border_color() -> Color:
	return _frame.border_color()


func set_state(value: State, detail: String = "") -> void:
	_state = value
	_detail = detail
	if is_node_ready():
		_apply_state()


func set_tier(value: int) -> void:
	%Tier.text = roman(value)
	if is_node_ready():
		_place_parts()


static func roman(value: int) -> String:
	return ROMAN_TIERS[value - 1] if value >= 1 and value <= ROMAN_TIERS.size() else ""


func set_element(value: StringName) -> void:
	%Element.show_variant(value)


func set_level(value: int) -> void:
	_level = value
	if is_node_ready():
		_place_parts()


func set_portrait(texture: Texture2D) -> void:
	_portrait = texture
	if _state != State.EMPTY:
		%Portrait.texture = texture


func set_hero_name(value: String) -> void:
	_hero_name = value
	if is_node_ready():
		_apply_state()


func _enter_tree() -> void:
	DeviceSettings.shared().changed.connect(_on_device_settings_changed)
	Locale.bind_language(self, _on_language_changed, false)
	if not _language_explicit:
		var active := Locale.get_language()
		if _language != active:
			_language = active
			if is_node_ready():
				_apply_state()


func _exit_tree() -> void:
	DeviceSettings.shared().changed.disconnect(_on_device_settings_changed)
	Locale.unbind_language(self, _on_language_changed)


func _on_device_settings_changed(_settings: Dictionary) -> void:
	if is_node_ready():
		_place_parts()


func _on_language_changed(code: String) -> void:
	var normalized := Locale.normalize_language(code)
	_language = normalized if not normalized.is_empty() else Locale.get_language()
	_language_explicit = false
	if is_node_ready():
		_apply_state()


func _active_language() -> String:
	return _language if _language_explicit else Locale.get_language()


func set_language(code: String) -> void:
	var normalized := Locale.normalize_language(code)
	if normalized.is_empty():
		_language_explicit = false
		_language = Locale.get_language()
	else:
		_language = normalized
		_language_explicit = true
	if is_node_ready():
		_apply_state()


func _metric(key: StringName) -> int:
	return get_theme_constant(key, &"Card")


func _get_minimum_size() -> Vector2:
	return Vector2(_metric("width"), _metric("height"))


func _ready() -> void:
	$Art.custom_minimum_size = _get_minimum_size()
	%TierSeal.add_theme_stylebox_override("panel", get_theme_stylebox("medallion", "IconButton"))
	%SealMask.texture = (%TierSeal.get_theme_stylebox("panel") as StyleBoxTexture).texture
	for plaque: Panel in [%LevelPlate, %NamePlate, %BoneFace]:
		plaque.add_theme_stylebox_override("panel", get_theme_stylebox("plaque", "RarityCaption"))
	%Focus.add_theme_stylebox_override("panel", get_theme_stylebox("focus", "SecondaryButton"))
	%Target.focus_entered.connect(_update_focus)
	%Target.focus_exited.connect(_update_focus)
	%Target.pressed.connect(pressed.emit)
	resized.connect(_place_parts)
	_apply_state()


func _apply_state() -> void:
	var empty := _state == State.EMPTY
	_frame.rarity = Frame.MIN_RARITY if empty else rarity
	%Portrait.texture = SILHOUETTE if empty else _portrait
	%Portrait.visible = _state != State.LOCKED
	var dim := _state in [State.LOADING, State.DISABLED, State.LOCKED]
	%ImageLayers.modulate.v = _metric("dim_percent") / 100.0 if dim else 1.0
	%TierSeal.visible = not empty
	%LevelPlate.visible = not empty and show_plates
	%NamePlate.visible = show_plates
	%Element.visible = not empty
	%Mark.visible = _state in [State.LOADING, State.LOCKED, State.NEW, State.NOTIFICATION]
	if %Mark.visible:
		%Mark.set_state(StringName(State.find_key(_state).to_lower()))
	_update_focus()
	%Target.disabled = dim or empty
	var lang := _active_language()
	var caption := _hero_name
	if caption.is_empty():
		caption = Locale.tr_for(lang, "kit.card.default_hero_name")
	if CAPTION_KEYS.has(_state):
		caption = Locale.tr_for(lang, CAPTION_KEYS[_state])
	if not _detail.is_empty() and _state in [State.EMPTY, State.DISABLED, State.LOCKED]:
		caption = _detail
	_caption = caption
	%HeroName.language = lang
	%Target.accessibility_name = caption
	_place_parts()


func _update_focus() -> void:
	%Focus.visible = _state == State.FOCUS or %Target.has_focus(true)


func _place_parts() -> void:
	var bounds := _get_minimum_size()
	var touch := float(get_theme_constant("touch_target", "KitTokens"))
	%Target.size = bounds.max(Vector2.ONE * touch)
	%Target.position = (bounds - %Target.size) * 0.5
	var gap := float(get_theme_constant("small_gap", "KitTokens"))
	_frame.position = Vector2.ZERO
	_frame.size = bounds
	var opening := _frame.portrait_rect()
	%Portrait.position = opening.position.floor()
	%Portrait.size = opening.end.ceil() - %Portrait.position
	var insets := ART_INSETS * bounds.y
	var medallion := bounds.y * MEDALLION_RATIO
	%TierSeal.position = Vector2(insets.x, insets.y).round()
	%TierSeal.size = Vector2.ONE * roundf(medallion)
	var tier: Label = %Tier
	var tier_width := tier.get_minimum_size().x
	var squeeze := minf(1.0, (medallion - gap) / maxf(tier_width, 1.0))
	tier.scale = Vector2(squeeze, 1.0)
	tier.size = Vector2(%TierSeal.size.x / squeeze, %TierSeal.size.y)
	_fit_name(gap, bounds.x - insets.x - insets.z)
	var name_bottom: float = bounds.y - insets.w + %HeroName.get_line_height() * 0.5
	%NamePlate.position = Vector2((bounds.x - %NamePlate.size.x) * 0.5, name_bottom - %NamePlate.size.y).round()
	var badge_side := medallion / ELEMENT_MEDALLION_RATIO
	var badge_center := Vector2(insets.x + medallion * 0.5, %NamePlate.position.y - medallion * 0.42)
	%Element.size = Vector2.ONE * badge_side
	%Element.position = (badge_center - %Element.size * 0.5).round()
	_fit_inscription(%Level, %LevelPlate, str(_level), gap, bounds.x - insets.x - medallion - insets.z, _metric("level_height"))
	%LevelPlate.position = Vector2(insets.x + medallion + bounds.y * INSCRIPTION_GAP_RATIO - gap,
		badge_center.y - %LevelPlate.size.y * 0.5).round()
	%Mark.reset_size()
	%Mark.position = (opening.get_center() - %Mark.size / 2).round()
	%Focus.size = bounds
	%Decor.position.y = (int(_state == State.PRESSED) - int(_state == State.HOVER)) * gap * 0.5


## Кегль подписи имени на рамке; 0 — роль темы. Экран, где карточка уменьшена, задаёт кегль крупнее.
func set_name_font_size(value: int) -> void:
	_name_font_size = maxi(0, value)
	if is_node_ready():
		_place_parts()


## Подпись имени на рамке — одна строка: уменьшается до 12 px на экране, дальше многоточие;
## на рисунок не переносится (замечание QA к карточке, 01.12.2026).
func _fit_name(inset: float, max_width: float) -> void:
	var label: Label = %HeroName
	var base := _name_font_size if _name_font_size > 0 else get_theme_font_size("font_size", label.theme_type_variation if not label.theme_type_variation.is_empty() else &"Label")
	var font := label.get_theme_font("font")
	# Плашка имени постоянной ширины (правило 14): 86 % проёма рамки, поля внутри — малый промежуток.
	var plate_width := name_plate_width if name_plate_width > 0.0 else roundf(max_width * NAME_PLATE_RATIO)
	var pad := name_plate_pad if name_plate_pad > 0.0 else inset
	var room := maxf(1.0, plate_width - 2.0 * pad)
	var screen_scale := absf(get_global_transform_with_canvas().get_scale().y)
	if get_viewport() != null:
		screen_scale *= absf(get_viewport().get_final_transform().get_scale().y)
	var minimum := ceili(MIN_NAME_PX / screen_scale) if screen_scale > 0.0 else base
	minimum = mini(minimum, base)
	var fitted := base
	while fitted > minimum and font.get_string_size(_caption, HORIZONTAL_ALIGNMENT_LEFT, -1, fitted).x > room:
		fitted -= 1
	label.add_theme_font_size_override("font_size", fitted)
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	label.clip_text = true
	# Многоточие ставим сами: обрезка Label в Web-кадре отрезала букву без знака «…».
	var shown := _caption
	if font.get_string_size(shown, HORIZONTAL_ALIGNMENT_LEFT, -1, fitted).x > room:
		while shown.length() > 1 and font.get_string_size(shown + "…", HORIZONTAL_ALIGNMENT_LEFT, -1, fitted).x > room:
			shown = shown.left(shown.length() - 1)
		shown = shown.strip_edges() + "…"
	label.text = shown
	Tip.bind(label, _caption, [shown])
	var line_height := font.get_height(fitted)
	%NamePlate.size = Vector2(plate_width, ceilf(maxf(_metric("name_height"), line_height + inset)))
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.position = Vector2(pad, 0)
	label.size = Vector2(room, %NamePlate.size.y)


func _fit_inscription(label: Label, plaque: Panel, copy: String, inset: float, max_width: float, min_height: float) -> void:
	var paragraph := TextParagraph.new()
	paragraph.break_flags = TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE
	paragraph.add_string(copy, label.get_theme_font("font"), label.get_theme_font_size("font_size"))
	paragraph.width = max_width - 2 * inset
	var lines := PackedStringArray()
	for index in paragraph.get_line_count():
		var span := paragraph.get_line_range(index)
		lines.append(copy.substr(span.x, span.y - span.x).strip_edges())
	label.text = "\n".join(lines)
	var text_size := label.get_minimum_size()
	plaque.size = Vector2(text_size.x + 2 * inset, maxf(min_height, text_size.y + inset)).ceil()
	label.position = Vector2(inset, 0)
	label.size = Vector2(text_size.x, plaque.size.y)
