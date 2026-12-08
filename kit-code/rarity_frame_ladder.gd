extends Control

const Frame := preload("res://ui/kit/rarity_frame.gd")
const FrameScene := preload("res://ui/kit/rarity_frame.tscn")
const ThemeBuilder := preload("res://ui/theme/soulmarked_theme.gd")
const Locale := preload("res://core/locale.gd")
const PORTRAIT := preload("res://ui/kit/rarity_frame_ladder_portrait.webp")
const CAPTION := &"RarityCaption"
const ROW_COUNTS := [4, 4, 3]
const LANDSCAPE_FIT := 720.0 / 780.0

@export var start_state := "normal"

var _frames: Array[Frame] = []
var _language := "ru"
var _language_explicit := false
var _state := "normal"
@onready var _sheet: VBoxContainer = $Sheet


func _enter_tree() -> void:
	Locale.bind_language(self, _on_language_changed, false)
	if not _language_explicit:
		var active := Locale.get_language()
		if _language != active:
			_language = active
			if is_node_ready():
				_apply_language()


func _exit_tree() -> void:
	Locale.unbind_language(self, _on_language_changed)


func _on_language_changed(code: String) -> void:
	_language = "en" if code.to_lower() == "en" else "ru"
	_language_explicit = false
	if is_node_ready():
		_apply_language()


func _active_language() -> String:
	return _language if _language_explicit else Locale.get_language()


func _ready() -> void:
	_language = _active_language()
	var gap := get_theme_constant("control_gap", &"KitTokens")
	_sheet.add_theme_constant_override("separation", gap)
	for count: int in ROW_COUNTS:
		var row := HBoxContainer.new()
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", gap)
		_sheet.add_child(row)
		for column in count:
			var frame := FrameScene.instantiate() as Frame
			frame.rarity = _frames.size() + 1
			row.add_child(make_sample(frame, _language))
			_frames.append(frame)
	set_state(start_state)
	resized.connect(_center_sheet)
	_sheet.resized.connect(_center_sheet)
	_center_sheet()


func frames() -> Array[Frame]:
	return _frames.duplicate()


func set_language(language: String) -> void:
	_language = "en" if language.to_lower() == "en" else "ru"
	_language_explicit = true
	_apply_language()


func _apply_language() -> void:
	_language = _active_language()
	for frame in _frames:
		var label := frame.get_parent().get_node("Plaque/Caption") as Label
		_set_caption(label, frame.rarity, _language)
	if _sheet != null:
		_sheet.reset_size()


func set_state(value: String) -> void:
	_state = value if value in Frame.STATES else "normal"
	for frame in _frames:
		frame.state = _state
		frame.get_node("Portrait").visible = _state == "normal"
		frame.get_parent().get_node("Plaque").visible = _state == "normal"


func next_state() -> void:
	set_state(Frame.STATES[(Frame.STATES.find(_state) + 1) % Frame.STATES.size()])


func current_state() -> String:
	return _state


static func make_sample(frame: Frame, language: String) -> VBoxContainer:
	var rank := frame.rarity
	var cell := VBoxContainer.new()
	cell.name = "Rank%02d" % rank
	cell.add_theme_constant_override("separation", 0)
	frame.set_portrait(PORTRAIT)
	cell.add_child(frame)

	var plaque := PanelContainer.new()
	plaque.name = "Plaque"
	plaque.size_flags_horizontal = SIZE_SHRINK_CENTER
	plaque.mouse_filter = MOUSE_FILTER_IGNORE
	var height := 10.0 * frame.get_theme_constant("units_per_pt", &"KitTokens")
	plaque.custom_minimum_size.y = height
	var style_name := "plaque_ascendant" if rank == 10 else "plaque"
	var style := frame.get_theme_stylebox(style_name, CAPTION).duplicate() as StyleBoxTexture
	style.content_margin_left = height * 32 / 34
	style.content_margin_right = height * 23 / 34
	plaque.add_theme_stylebox_override("panel", style)
	cell.add_child(plaque)

	var label := Label.new()
	label.name = "Caption"
	label.theme_type_variation = CAPTION
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	plaque.add_child(label)
	_set_caption(label, rank, language)
	return cell


static func _set_caption(label: Label, rank: int, language: String) -> void:
	var names: Array = ThemeBuilder.RARITIES[rank - 1]
	label.text = "%d %s" % [rank, names[int(language == "ru")]]
	label.language = language


func _center_sheet() -> void:
	var fit := LANDSCAPE_FIT if size.x > size.y else 1.0
	_sheet.scale = Vector2.ONE * fit / get_theme_constant("units_per_pt", &"KitTokens")
	_sheet.position = ((size - _sheet.size * _sheet.scale) * 0.5).round()
