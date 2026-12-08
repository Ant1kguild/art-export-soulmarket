extends HBoxContainer
## Карточка умения в подсказке: рисунок, имя, что делает, длительность с откатом, кто открыл.

const ContentData := preload("res://core/content_data.gd")
const CoreSkills := preload("res://core/core_skills.gd")
const Locale := preload("res://core/locale.gd")
const Builder := preload("res://ui/theme/soulmarked_theme.gd")
const WIDTH_PT := 220
const ICON_PT := 44
const NAME_KEY := "skill.%s.name"
const ABOUT_KEY := "skill.%s.about"
const UNLOCK_KEY := "active_skills.unlock.unlocked_by"
const LOCKED_KEY := "active_skills.unlock.unlocks_by"
const LOCKED_SHORT_KEY := "kit.skill_panel.locked"
const TIMING_KEY := "skill.tip.timing"
const TIMING_INSTANT_KEY := "skill.tip.timing_instant"

static var _skills: Dictionary = {}


## Все умения каталога по порядку, «Возвращение» последним.
static func skill_ids() -> Array:
	_load_rules()
	return _skills.keys()


## Длительность и откат приходят из боя с учётом реликвий. Без них берутся базовые.
static func describe(id: String, language: String, duration_s := -1, cooldown_s := -1, locked := false) -> Dictionary:
	_load_rules()
	if not _skills.has(id):
		return {}
	var skill: Dictionary = _skills[id]
	var unlock := CoreSkills.skill_unlock(skill)
	var hero_id := String(unlock.get("hero_id", ""))
	var hero_names: Dictionary = unlock.get("hero_names", {})
	var duration := int(skill.duration_s) if duration_s < 0 else duration_s
	var opener := {"hero": String(hero_names.get(language, hero_id)), "level": int(unlock.get("level", 0))}
	var name_key := CoreSkills.skill_name_key(skill)
	return {
		"name": Locale.tr_for(language, name_key if not name_key.is_empty() else NAME_KEY % id),
		"about": Locale.tr_for(language, ABOUT_KEY % id, {"value": _effect_value(skill.effect, language)}),
		"timing": Locale.tr_for(language, TIMING_INSTANT_KEY if duration == 0 else TIMING_KEY, {
			"duration": duration_text(duration, language),
			"cooldown": duration_text(int(skill.cooldown_s) if cooldown_s < 0 else cooldown_s, language),
		}),
		"unlock": Locale.tr_for(language, LOCKED_KEY if locked else UNLOCK_KEY, opener),
		"unlock_short": Locale.tr_for(language, LOCKED_SHORT_KEY, opener),
	}


## Фраза плашки закрытого (R2): «{Герой} откроет на ур. N». Пусто, если умения нет в каталоге.
static func locked_hint(id: String, language: String) -> String:
	_load_rules()
	if not _skills.has(id):
		return ""
	var skill: Dictionary = _skills[id]
	var unlock := CoreSkills.skill_unlock(skill)
	var hero_id := String(unlock.get("hero_id", ""))
	var hero_names: Dictionary = unlock.get("hero_names", {})
	return Locale.tr_for(language, "kit.locked_hint.hero_level",
		{"hero": String(hero_names.get(language, hero_id)), "level": int(unlock.get("level", 0))})


static func duration_text(seconds: int, language: String) -> String:
	if seconds == 0:
		return Locale.tr_for(language, "active_skills.duration.instant")
	if seconds % 3600 == 0:
		return Locale.tr_for(language, "active_skills.duration.hours", {"value": floori(seconds / 3600.0)})
	if seconds % 60 == 0:
		return Locale.tr_for(language, "active_skills.duration.minutes", {"value": floori(seconds / 60.0)})
	return Locale.tr_for(language, "active_skills.duration.seconds", {"value": seconds})


## Подсказка встаёт над кнопкой, а не на соседние умения.
func place_above(button: Control) -> void:
	var popup := get_window()
	if not is_instance_valid(button) or popup == null or popup == button.get_window():
		return
	var rect := button.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, button.size)
	var area := button.get_viewport_rect().size
	popup.position = Vector2i(
		clampi(roundi(rect.get_center().x - popup.size.x * 0.5), 0, maxi(0, roundi(area.x) - popup.size.x)),
		maxi(0, roundi(rect.position.y) - popup.size.y - 6 * Builder.UNITS_PER_PT))


func show_skill(id: String, language: String, icon: Texture2D, duration_s := -1, cooldown_s := -1,
		locked := false) -> void:
	var text := describe(id, language, duration_s, cooldown_s, locked)
	if text.is_empty():
		return
	add_theme_constant_override("separation", 8 * Builder.UNITS_PER_PT)
	var picture := TextureRect.new()
	picture.texture = icon
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.custom_minimum_size = Vector2.ONE * ICON_PT * Builder.UNITS_PER_PT
	picture.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	add_child(picture)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 3 * Builder.UNITS_PER_PT)
	add_child(column)
	for line: Array in [
		[text.name, &"TitleSmall", "accent_gold"], [text.about, &"", "text_primary"],
		[text.timing, &"Caption", "text_secondary"], [text.unlock, &"Caption", "text_secondary"],
	]:
		var label := Label.new()
		label.text = line[0]
		label.theme_type_variation = line[1]
		label.add_theme_color_override("font_color", get_theme_color(line[2], Builder.TOKEN_TYPE))
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.custom_minimum_size.x = WIDTH_PT * Builder.UNITS_PER_PT
		column.add_child(label)


static func _effect_value(effect: Dictionary, language: String) -> String:
	var value := float(effect.value)
	match effect.kind:
		"crit_chance_add", "tap_gold_share":
			return str(roundi(value * 100.0))
		"reduce_last_cooldown_s":
			return duration_text(int(value), language)
	var text := String.num(value).trim_suffix(".0")
	return text.replace(".", ",") if language == "ru" else text


static func _load_rules() -> void:
	if not _skills.is_empty():
		return
	for skill: Dictionary in ContentData.read_json("active_skills.json").get("skills", []):
		_skills[skill.id] = skill
