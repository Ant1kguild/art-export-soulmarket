extends Control

const Parts = preload("res://ui/kit/bar_parts.gd")
const HealthScene := preload("res://ui/kit/health_bar.tscn")
const BossScene := preload("res://ui/kit/boss_health.tscn")
const AbilityScene := preload("res://ui/kit/boss_ability.tscn")
const UNIT := Parts.UNIT
const HEALTH := [
	["Health_full", "Здоровье · 100 %", "Health · 100 %", &"normal", 1.0, "8.40M", &"fire", 12],
	["Health_low", "35 %", "35 %", &"normal", 0.35, "", &"ice", 0],
	["Health_empty", "Пустая", "Empty", &"empty", 0.0, "", &"", 0],
	["Health_loading", "Уточняется", "Loading", &"loading", 0.0, "", &"", 0],
]
const BOSS := [
	["Boss_normal", "Босс", "Boss", 24, true, false, &"normal"],
	["Boss_great", "Великий босс", "Great boss", 40, true, true, &"normal"],
	["Boss_bare", "Без брони", "No armor", 0, false, false, &"normal"],
	["Boss_empty", "Пустая", "Empty", 0, false, false, &"empty"],
	["Boss_loading", "Уточняется", "Loading", 0, false, false, &"loading"],
]
const ABILITIES := [
	["Ability_active", "Способность босса", "Boss ability", &"normal"],
	["Ability_empty", "Нет способности", "No ability", &"empty"],
]

var _language := "ru"
var _variant := &"states"

@onready var _health: Control = $Health
@onready var _boss: Control = $Boss
@onready var _progress: Control = $Progress
@onready var _abilities: Control = $Abilities


func _ready() -> void:
	for row: Array in HEALTH:
		var bar := HealthScene.instantiate()
		bar.name = row[0]
		bar.set_value_text(row[5])
		bar.set_weakness(row[6])
		bar.set_shell_points(row[7])
		_health.add_child(bar)
		_add_caption(_health, row[0])
	for row: Array in BOSS:
		var bar := BossScene.instantiate()
		bar.name = row[0]
		bar.set_value_text("2.10B")
		bar.set_great(row[5])
		_boss.add_child(bar)
		_add_caption(_boss, row[0])
	for row: Array in ABILITIES:
		var ability := AbilityScene.instantiate()
		ability.name = row[0]
		ability.set_remaining("6")
		ability.set_state(row[3])
		_abilities.add_child(ability)
		_add_caption(_abilities, row[0])
	resized.connect(_layout)
	set_language(_language)
	apply_variant(_variant)


func _add_caption(parent: Control, cell: String) -> void:
	var label := Label.new()
	label.name = cell + "_Caption"
	label.theme_type_variation = &"Caption"
	label.mouse_filter = MOUSE_FILTER_IGNORE
	parent.add_child(label)


func set_language(code: String) -> void:
	_language = code
	if not is_node_ready():
		return
	for row: Array in HEALTH:
		_translate(_health, row)
	for row: Array in BOSS:
		_translate(_boss, row)
	for row: Array in ABILITIES:
		_translate(_abilities, row)
	_progress.set_language(code)
	_layout()


func _translate(group: Control, row: Array) -> void:
	group.get_node(row[0]).set_language(_language)
	var label := group.get_node(row[0] + "_Caption") as Label
	label.language = _language
	label.text = row[1 if _language == "ru" else 2]


func apply_variant(variant: StringName) -> void:
	_variant = variant
	if not is_node_ready():
		return
	var state_sample := variant in [&"states", &"blank"]
	var show_text := variant == &"states"
	for row: Array in HEALTH:
		var bar := _health.get_node(row[0])
		bar.set_state(row[3] if state_sample else &"normal")
		bar.set_fraction(_fraction(row[4]))
		bar.set_text_visible(show_text)
		(_health.get_node(row[0] + "_Caption") as Label).modulate.a = float(show_text)
	for row: Array in BOSS:
		var bar := _boss.get_node(row[0])
		bar.set_state(row[6] if state_sample else &"normal")
		bar.set_fraction(_fraction(0.72))
		bar.set_armor(_fraction(0.5), "450 / 900", row[4])
		bar.set_timer(row[3], _fraction(1.0 if row[5] else 0.8), row[4])
		bar.set_text_visible(show_text)
		(_boss.get_node(row[0] + "_Caption") as Label).modulate.a = float(show_text)
	_abilities.modulate.a = float(show_text)
	_progress.apply_variant(variant)
	_layout()


func _fraction(value: float) -> float:
	match _variant:
		&"empty":
			return 0.0
		&"full":
			return 1.0
	return value


func _layout() -> void:
	var wide := size.x >= 1170 * UNIT
	var margin := (40 if wide else 32) * UNIT
	var column := floorf((size.x - 2 * margin) / (3 * UNIT)) * UNIT if wide else 0.0
	var rail_width := minf(310 * UNIT, size.x - 2 * margin)
	var great_width := minf(rail_width, size.x - margin - 60 * UNIT)
	Parts.place(_health, margin, 18 * UNIT, rail_width, 184 * UNIT)
	Parts.place(_boss, margin + column, (18 if wide else 206) * UNIT, rail_width, 244 * UNIT)
	Parts.place(_progress, margin + 2 * column, (18 if wide else 457) * UNIT,
		360 * UNIT if wide else size.x - margin - 10 * UNIT, 406 * UNIT)
	Parts.place(_abilities, margin, (236 if wide else 724) * UNIT, rail_width, 60 * UNIT)
	for index in HEALTH.size():
		_place_cell(_health, HEALTH[index][0], Vector2(0, 26 + 42 * index) * UNIT, rail_width)
	_place_cell(_boss, BOSS[0][0], Vector2(0, 26) * UNIT, rail_width)
	_place_cell(_boss, BOSS[1][0], Vector2(0, 120) * UNIT, great_width)
	var slot := floorf(rail_width / 3.0)
	for index in range(2, BOSS.size()):
		_place_cell(_boss, BOSS[index][0], Vector2((index - 2) * slot, 214 * UNIT), slot - 8 * UNIT)
	for index in ABILITIES.size():
		var ability: Control = _abilities.get_node(ABILITIES[index][0])
		_place_cell(_abilities, ABILITIES[index][0], Vector2(index * 180, 26) * UNIT, ability.get_minimum_size().x)


func _place_cell(group: Control, cell: String, at: Vector2, width: float) -> void:
	var bar := group.get_node(cell) as Control
	var label := group.get_node(cell + "_Caption") as Label
	var caption_size := label.get_minimum_size().ceil()
	var gap := get_theme_constant(&"small_gap", &"KitTokens")
	Parts.place(bar, at.x, at.y, width, bar.get_combined_minimum_size().y)
	Parts.place(label, at.x, at.y - gap - caption_size.y, caption_size.x, caption_size.y)
