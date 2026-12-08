extends Control

const Parts = preload("res://ui/kit/bar_parts.gd")
const LANDSCAPE_FIT := 720.0 / 780.0

@export var variant: StringName = &"states"
@export_enum("ru", "en") var language := "ru"

@onready var _sheet: Control = $Sheet


func _ready() -> void:
	_sheet.set_language(language)
	_sheet.apply_variant(variant)
	resized.connect(_layout)
	_layout()


func _layout() -> void:
	var fit := LANDSCAPE_FIT if size.x > size.y else 1.0
	_sheet.scale = Vector2.ONE * fit / Parts.UNIT
	_sheet.size = size / _sheet.scale
