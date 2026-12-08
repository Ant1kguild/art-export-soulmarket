extends Control

const BadgeScene := preload("res://ui/kit/element_badge.tscn")
const FrameScene := preload("res://ui/kit/rarity_frame.tscn")
const Portrait := preload("res://ui/kit/rarity_frame_ladder_portrait.webp")
const Silhouette := preload("res://assets/ui/card/hire_silhouette.png")
const BADGE_OFFSET_PT := Vector2(38, 34)
const Badge := preload("res://ui/kit/element_badge.gd")
const CAPTIONS := [["Огонь", "Fire"], ["Лёд", "Ice"], ["Нейтраль", "Neutral"], ["Пусто", "Empty"]]
const LANDSCAPE_FIT := 720.0 / 780.0

@export var empty := false
@export var include_empty := false

@onready var _row: HBoxContainer = $Row
var _captions: Array[Label] = []


func _ready() -> void:
	var gap := get_theme_constant("control_gap", &"KitTokens")
	_row.add_theme_constant_override("separation", gap)
	for index in (Badge.STATES.size() if include_empty else Badge.STATES.size() - 1):
		var cell := VBoxContainer.new()
		cell.add_theme_constant_override("separation", gap)
		_row.add_child(cell)
		var badge := BadgeScene.instantiate()
		var sample := portrait_sample(badge, "empty" if empty else Badge.STATES[index])
		sample.size_flags_horizontal = SIZE_SHRINK_CENTER
		cell.add_child(sample)
		var caption := Label.new()
		caption.theme_type_variation = &"LabelSmall"
		caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cell.add_child(caption)
		_captions.append(caption)
		caption.text = "\n".join(CAPTIONS[3 if empty else index])
	resized.connect(_center_row)
	_row.resized.connect(_center_row)
	_center_row()


static func portrait_sample(badge: Badge, state: String) -> Control:
	var units := badge.get_theme_constant("units_per_pt", &"KitTokens")
	var frame := FrameScene.instantiate()
	frame.rarity = {"normal_fire": 4, "normal_ice": 3, "normal_neutral": 2}.get(state, 1)
	frame.set_portrait(Silhouette if state == "empty" else Portrait)
	var sample := Control.new()
	sample.name = "Sample"
	sample.mouse_filter = MOUSE_FILTER_IGNORE
	sample.add_child(frame)
	badge.name = "Component"
	badge.set_state(state)
	sample.add_child(badge)
	badge.reset_size()
	badge.position = BADGE_OFFSET_PT * units
	sample.custom_minimum_size = (badge.position + badge.size).max(frame.get_combined_minimum_size())
	return sample


func set_language(language: String) -> void:
	for index in _captions.size():
		_captions[index].text = CAPTIONS[3 if empty else index][int(language == "en")]
		_captions[index].language = language
	if _row != null:
		_row.reset_size()


func _center_row() -> void:
	var fit := LANDSCAPE_FIT if size.x > size.y else 1.0
	_row.scale = Vector2.ONE * fit / get_theme_constant("units_per_pt", &"KitTokens")
	_row.position = ((size - _row.size * _row.scale) * 0.5).round()
