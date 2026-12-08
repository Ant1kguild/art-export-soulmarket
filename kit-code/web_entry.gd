extends Control
## Вход отдельного Web-пресета кита и экранов S02; игровой запуск его не использует.

const ShellView := preload("res://ui/screens/shell_view.gd")
const CoreSample := preload("res://ui/samples/core_sample.gd")
const CoreHeroes := preload("res://core/core_heroes.gd")
const PackVendorSample := preload("res://ui/samples/pack_vendor_sample.gd")
const Locale := preload("res://core/locale.gd")
const START_SCENE := preload("res://ui/screens/start.tscn")
const AchievementsPreview := preload("res://diagnostics/achievements_preview.gd")
const StatisticsPreview := preload("res://diagnostics/statistics_preview.gd")
const WindowGallery := preload("res://diagnostics/window_gallery.gd")
const BattleLogPreview := preload("res://diagnostics/battle_log_preview.gd")
const TutorialPreview := preload("res://diagnostics/tutorial_preview.gd")
const ShopPreview := preload("res://diagnostics/shop_preview.gd")
const MailPreview := preload("res://diagnostics/mail_preview.gd")
const CalendarPreview := preload("res://diagnostics/calendar_preview.gd")
const REPLAY_PREVIEW := "battle_log@preview"
const REPLAY_FULL := "battle_log@full"
const REPLAY_LATE := "battle_log@late"
const KitParts := preload("res://diagnostics/kit_parts.gd")
const KIT_PARTS := "kit@parts"
const CoreArtProbe := preload("res://diagnostics/core_art_probe.gd")
const CoreGateway := preload("res://net/gateway.gd")
const OfflineView := preload("res://ui/screens/offline_view.gd")
const SHELL_SCENE := "res://ui/screens/shell.tscn"
const DEFAULT_SCENE := SHELL_SCENE
const ENEMY_REVIEW_SCENE := "res://diagnostics/enemy_review.tscn"
const CORE_SKILL_REVIEW_SCENE := "res://diagnostics/core_skill_review.tscn"
const SHARD_ASSEMBLY_SCENE := "res://ui/screens/shard_assembly.tscn"
const PACK_VENDOR_SCENE := "res://ui/screens/pack_vendor.tscn"
const PACK_OPENING_SCENE := "res://ui/screens/pack_opening.tscn"
const ALTAR_SCENE := "res://ui/screens/altar.tscn"
const SET_CARD_SCENE := "res://ui/screens/set_card.tscn"
const ACHIEVEMENTS_SCENE := "res://ui/screens/achievements.tscn"
const UPDATE_PREVIEWS := ["update@required", "update@soft"]
const OFFLINE_PREVIEWS := ["offline@badge", "offline@window", "offline@paused", "offline@squad"]
const ERROR_PREVIEW := "error@window"
const RANK_PREVIEW := "hero_card@rank"
const GROWTH_PREVIEWS := ["hero_card@development", "hero_card@seals", "hero_card@reforge", "hero_card@stars", "hero_card@seals_confirm"]
const KIT_SCENES := [
	ENEMY_REVIEW_SCENE,
	CORE_SKILL_REVIEW_SCENE,
	SHARD_ASSEMBLY_SCENE,
	PACK_VENDOR_SCENE,
	PACK_OPENING_SCENE,
	ALTAR_SCENE,
	SET_CARD_SCENE,
	"res://diagnostics/enemy_rig_battle.tscn",
	"res://net/net_hero_probe.tscn",
	"res://ui/kit/showcase.tscn",
	"res://ui/kit/kit_s02_sheet.tscn",
	"res://ui/kit/kit_s02_sheet_2.tscn",
	"res://ui/baseline/battle_path.tscn",
	"res://ui/baseline/squad.tscn",
	"res://ui/baseline/return.tscn",
	"res://ui/baseline/daily_boss.tscn",
]
const SCENES := [
	SHELL_SCENE,
	ENEMY_REVIEW_SCENE,
	"res://ui/screens/battle.tscn",
	"res://ui/screens/heroes.tscn",
	"res://ui/screens/collection.tscn",
	"res://ui/screens/hero_card.tscn",
	"res://ui/screens/map.tscn",
	ACHIEVEMENTS_SCENE,
	"res://ui/screens/offline_window.tscn",
	"res://ui/screens/currency_sources.tscn",
	"res://ui/kit/showcase.tscn",
	"res://ui/baseline/battle_path.tscn",
	"res://ui/baseline/squad.tscn",
	"res://ui/baseline/return.tscn",
	"res://ui/baseline/daily_boss.tscn",
]


const ENTRY_HANDLED_META := &"soulmarked_entry_handled"


static func parse_args(cmdline_args: PackedStringArray, user_args: PackedStringArray) -> Dictionary:
	var parsed := {
		"scene": "",
		"state": "",
		"language": "",
		"stage": 0,
		"profile": CoreSample.DEFAULT_PROFILE,
		"explicit_target": false,
	}
	for args: PackedStringArray in [cmdline_args, user_args]:
		var index := 0
		while index < args.size():
			var arg := args[index]
			if arg in ["--scene", "--state"] or arg.begins_with("--scene=") or arg.begins_with("--state="):
				parsed.explicit_target = true
			if arg.begins_with("--scene="):
				var candidate := arg.trim_prefix("--scene=")
				if candidate != "res://ui/kit/web_entry.tscn" and not candidate.is_empty():
					parsed.scene = candidate
			elif arg == "--scene" and index + 1 < args.size():
				index += 1
				if args[index] != "res://ui/kit/web_entry.tscn" and not args[index].is_empty():
					parsed.scene = args[index]
			elif arg.begins_with("--state="):
				parsed.state = arg.trim_prefix("--state=")
			elif arg == "--state" and index + 1 < args.size():
				index += 1
				parsed.state = args[index]
			elif arg.begins_with("--language="):
				parsed.language = arg.trim_prefix("--language=")
			elif arg == "--language" and index + 1 < args.size():
				index += 1
				parsed.language = args[index]
			elif arg.begins_with("--profile="):
				parsed.profile = arg.trim_prefix("--profile=").strip_edges().to_lower()
			elif arg == "--profile" and index + 1 < args.size():
				index += 1
				parsed.profile = args[index].strip_edges().to_lower()
			elif arg.begins_with("--stage=") and arg.trim_prefix("--stage=").is_valid_int():
				parsed.stage = int(arg.trim_prefix("--stage="))
			elif arg == "--stage" and index + 1 < args.size() and args[index + 1].is_valid_int():
				index += 1
				parsed.stage = int(args[index])
			elif arg.begins_with("res://") and arg.ends_with(".tscn") and arg != "res://ui/kit/web_entry.tscn":
				parsed.scene = arg
				parsed.explicit_target = true
			index += 1
	if String(parsed.scene).is_empty():
		parsed.scene = DEFAULT_SCENE
	elif parsed.scene == "enemy_review":
		parsed.scene = ENEMY_REVIEW_SCENE
	return parsed


static func pick_scene(cmdline_args: PackedStringArray, user_args: PackedStringArray) -> String:
	return String(parse_args(cmdline_args, user_args).scene)


static func pick_state(cmdline_args: PackedStringArray, user_args: PackedStringArray) -> String:
	return String(parse_args(cmdline_args, user_args).state)


static func is_supported_scene(scene: String) -> bool:
	return scene in KIT_SCENES or scene in [KIT_PARTS, REPLAY_PREVIEW, REPLAY_FULL, REPLAY_LATE] or TutorialPreview.supports(scene) \
		or ShopPreview.supports(scene) or CalendarPreview.supports(scene) \
		or scene.trim_prefix(WindowGallery.PREFIX) in WindowGallery.ids() or scene.trim_prefix(WindowGallery.PREFIX) in WindowGallery.scene_ids() or ShellView.supports_target(scene) \
		or scene in UPDATE_PREVIEWS or scene in OFFLINE_PREVIEWS or scene == ERROR_PREVIEW


func _ready() -> void:
	var parsed := parse_args(OS.get_cmdline_args(), OS.get_cmdline_user_args())
	if OS.has_feature("web") and not bool(parsed.explicit_target):
		parsed.core_art_run = "--core-art-run" in OS.get_cmdline_user_args() or bool(
			JavaScriptBridge.eval("new URLSearchParams(location.search).get('core_art_run') === '1'", true)
		)
		if parsed.core_art_run:
			parsed.profile = "early"
		if bool(JavaScriptBridge.eval(
			"new URLSearchParams(location.search).get('verify') === 'skill_use'", true,
		)):
			parsed.scene = CORE_SKILL_REVIEW_SCENE
	var scene := String(parsed.scene)
	if not is_supported_scene(scene):
		print("SOULMARKED_KIT_SCENE error unknown ", scene)
		push_error("Неизвестная сцена кита: " + scene)
		return
	CoreSample.game_stage = int(parsed.stage)
	# Явная сцена — кадр образца: окна показывают итог, а не середину анимации (матрица снимает сразу).
	OfflineView.still_frames = bool(parsed.explicit_target)
	if not CoreSample.set_profile(String(parsed.profile)):
		print("SOULMARKED_KIT_SCENE error profile ", parsed.profile)
		push_error("Неизвестный профиль образца: %s (есть: %s)" % [parsed.profile, ", ".join(PackedStringArray(CoreSample.PROFILES))])
		return
	_open_scene.call_deferred(parsed, get_tree())


static func _open_scene(parsed: Dictionary, tree: SceneTree) -> void:
	var scene := String(parsed.scene)
	var state := String(parsed.state)
	# Статическая корутина продолжает проверку после удаления входной сцены.
	if scene in KIT_SCENES:
		var kit_error := tree.change_scene_to_file(scene)
		if kit_error != OK:
			print("SOULMARKED_KIT_SCENE error load ", scene)
			push_error("Не удалось открыть сцену кита: " + scene)
			return
		await tree.scene_changed
		var current := tree.current_scene
		if not is_instance_valid(current) or current.scene_file_path != scene:
			print("SOULMARKED_KIT_SCENE error mismatch ", scene)
			push_error("Открыта другая сцена вместо: " + scene)
			return
		if not state.is_empty() and current.has_method("set_state"):
			current.call("set_state", state)
		if scene == SHARD_ASSEMBLY_SCENE:
			# Визуальный образец не входит в игровой профиль и не вызывает API.
			var hero := CoreHeroes.find_hero("kibbit")
			if not String(parsed.language).is_empty():
				Locale.set_language(String(parsed.language))
			current.call("open_hero", hero)
			current.call("show_stock", {"state": "ready", "can_spend": not CoreSample.profile_id.begins_with("early"),
				"stock": 19 if CoreSample.profile_id.begins_with("early") else 23})
		if scene == PACK_VENDOR_SCENE:
			if not String(parsed.language).is_empty():
				Locale.set_language(String(parsed.language))
			if state.begins_with("open_"):
				var kind := state.trim_prefix("open_").trim_suffix("_reveal")
				var short := kind == "short"
				var shown_kind := "mixed" if short else kind
				var sample := PackVendorSample.opening(false, shown_kind)
				var snapshot := PackVendorSample.snapshot(short or CoreSample.profile_id.begins_with("early"))
				current.call("set_opening_sample", snapshot, sample.stack, sample.result, "reveal" if state.ends_with("_reveal") else "result")
			else:
				current.call("set_sample", PackVendorSample.snapshot(CoreSample.profile_id.begins_with("early")), state)
		if scene == ALTAR_SCENE:
			if not String(parsed.language).is_empty():
				Locale.set_language(String(parsed.language))
			current.call("set_sample", CoreSample.profile_id.begins_with("early"), state)
		if scene == SET_CARD_SCENE:
			if not String(parsed.language).is_empty():
				Locale.set_language(String(parsed.language))
			var early := CoreSample.profile_id.begins_with("early")
			var roster := {"varen": "active", "jessa": "active", "tobin": "active", "selia": "waiting"} if not early else {"varen": "active"}
			current.call("open_set", "set_first_camp", roster, Locale.get_language())
		if scene == PACK_OPENING_SCENE:
			if not String(parsed.language).is_empty():
				Locale.set_language(String(parsed.language))
			var kind := "ten" if state.begins_with("ten") else ("hero" if state.begins_with("hero") else "one")
			var sample := PackVendorSample.opening(CoreSample.profile_id.begins_with("early"), kind)
			current.call("set_sample", sample.stack, sample.result, "reveal" if state.ends_with("reveal") else "result")
		await tree.process_frame
		print("SOULMARKED_KIT_SCENE opened ", current.scene_file_path)
		return

	tree.root.set_meta(ENTRY_HANDLED_META, true)
	var error := tree.change_scene_to_file(SHELL_SCENE)
	if error != OK:
		if tree.root.has_meta(ENTRY_HANDLED_META):
			tree.root.remove_meta(ENTRY_HANDLED_META)
		print("SOULMARKED_KIT_SCENE error load ", scene)
		push_error("Не удалось открыть оболочку S02: " + SHELL_SCENE)
		return
	await tree.scene_changed
	if tree.root.has_meta(ENTRY_HANDLED_META):
		tree.root.remove_meta(ENTRY_HANDLED_META)
	var shell := tree.current_scene
	if not is_instance_valid(shell) or shell.scene_file_path != SHELL_SCENE:
		print("SOULMARKED_KIT_SCENE error mismatch ", scene)
		push_error("Открыта другая сцена вместо оболочки: " + SHELL_SCENE)
		return
	var update_preview := scene in UPDATE_PREVIEWS
	var offline_preview := scene in OFFLINE_PREVIEWS
	var entry_scene := scene
	if scene == RANK_PREVIEW or scene in GROWTH_PREVIEWS:
		entry_scene = "hero.card"
	if ShopPreview.supports(scene):
		entry_scene = "shop"
	if scene == KIT_PARTS:
		await KitParts.export_all(shell)
		print("SOULMARKED_KIT_SCENE opened ", scene)
		return
	if scene.begins_with(WindowGallery.PREFIX):
		if not String(parsed.language).is_empty():
			shell.call("set_language", String(parsed.language))
		await _open_gallery_window(shell, scene.trim_prefix(WindowGallery.PREFIX))
		print("SOULMARKED_KIT_SCENE opened ", scene)
		return
	var achievements_preview := ShellView.normalize_target(scene) == "tab.achievements"
	var mail_preview := ShellView.normalize_target(scene) == "tab.mail"
	var calendar_preview := CalendarPreview.supports(scene)
	var achievements_state := ""
	if mail_preview:
		entry_scene = "tab.more"
	if calendar_preview:
		entry_scene = "battle"
	if achievements_preview:
		var split := ShellView.split_target_and_state(scene)
		achievements_state = state if not state.is_empty() else String(split.state)
		AchievementsPreview.enable_preview_tab(shell)
		entry_scene = "tab.achievements"
	if update_preview or offline_preview or TutorialPreview.supports(scene) or scene in [ERROR_PREVIEW, REPLAY_PREVIEW, REPLAY_FULL, REPLAY_LATE]:
		entry_scene = "tab.squad" if scene == "offline@squad" else "battle"
	var entry_state := "" if achievements_preview or mail_preview or calendar_preview else state
	if not shell.open_from_entry(entry_scene, entry_state, parsed):
		print("SOULMARKED_KIT_SCENE error state ", scene, " ", state)
		push_error("Не удалось открыть экран или состояние S02: %s (%s)" % [scene, state])
		return
	if TutorialPreview.supports(scene):
		if not await TutorialPreview.show_on(shell, scene, parsed):
			print("SOULMARKED_KIT_SCENE error state ", scene)
			return
	if scene in [REPLAY_PREVIEW, REPLAY_FULL, REPLAY_LATE] and not BattleLogPreview.show_on(
			shell, scene != REPLAY_PREVIEW, 0.55 if scene == REPLAY_LATE else 0.0):
		print("SOULMARKED_KIT_SCENE error state ", scene)
		return
	if ShopPreview.supports(scene) and not ShopPreview.apply(shell, scene):
		print("SOULMARKED_KIT_SCENE error state ", scene)
		return
	if scene == RANK_PREVIEW and not shell.call("_hero_card_node").open_rank():
		print("SOULMARKED_KIT_SCENE error state ", scene)
		return
	if scene in GROWTH_PREVIEWS:
		await tree.process_frame
		var card: Node = shell.call("_hero_card_node")
		if not card.open_growth_preview(scene.get_slice("@", 1)):
			print("SOULMARKED_KIT_SCENE error state ", scene)
			return
	if ShellView.normalize_target(scene) == "tab.statistics":
		StatisticsPreview.attach(shell)
	if achievements_preview:
		AchievementsPreview.attach(shell, achievements_state)
		await tree.process_frame
		if achievements_state.to_lower() == "scrolled":
			await tree.process_frame
	if mail_preview:
		var mail_state := state if not state.is_empty() else str(ShellView.split_target_and_state(scene).state)
		MailPreview.attach(shell, mail_state)
	if calendar_preview:
		var calendar_state := state if not state.is_empty() else str(ShellView.split_target_and_state(scene).state)
		if not await CalendarPreview.attach(shell, calendar_state):
			print("SOULMARKED_KIT_SCENE error state ", scene)
			return
	if update_preview:
		shell.call("_on_core_client_update", "0.2.0", scene == "update@required")
	elif offline_preview:
		var gateway := CoreGateway.new()
		var clock_ms := 301_000 if scene == "offline@paused" else (31_000 if scene == "offline@window" else 1_000)
		gateway._monotonic_ms = func() -> int: return clock_ms
		shell.set("_core_gateway", gateway)
		shell.add_child(gateway)
		shell.call("_connect_core_gateway")
		gateway.net_link.note_unanswered_since(1_000)
		await tree.process_frame
	elif scene == ERROR_PREVIEW:
		shell.call("_ensure_service_windows")
		shell.get("_service_windows").show_error(shell.get("_current_stage_level"))
	if OS.has_feature("web") and not bool(parsed.explicit_target):
		var layer := CanvasLayer.new()
		layer.layer = 100
		var start := START_SCENE.instantiate()
		Locale.bind_language(start)
		start.call("bind_source", shell)
		start.connect("started", layer.queue_free, CONNECT_ONE_SHOT)
		layer.add_child(start)
		shell.add_child(layer)
		if parsed.get("core_art_run", false):
			var probe := CoreArtProbe.new()
			var use_sample := bool(JavaScriptBridge.eval(
				"new URLSearchParams(location.search).get('core_art_sample') === '1'", true
			))
			probe.configure(shell, start, use_sample)
			shell.add_child(probe)
	await tree.process_frame
	print("SOULMARKED_KIT_SCENE opened ", scene)


static func _open_gallery_window(shell: Control, id: String) -> void:
	if not await WindowGallery.open(shell, id):
		push_error("Не удалось открыть окно: " + id)
		return
	await shell.get_tree().create_timer(0.8).timeout
	print("SOULMARKED_WINDOW ", JSON.stringify({"id": id, "parts": WindowGallery.measure(shell)}))
