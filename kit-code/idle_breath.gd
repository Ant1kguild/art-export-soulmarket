## Дыхание в покое для спрайта врага или босса: лёгкий вдох от ног по синусоиде.
## Фаза вида стабильна между запусками; на время удара EnemyFx приостанавливает только этот твин.
extends RefCounted

const PERIOD_S := 3.2
const STRETCH := Vector2(0.99, 1.022)


static func phase_for_id(enemy_id: String) -> float:
	if enemy_id.is_empty():
		return 0.0
	return float(posmod(enemy_id.hash(), int(PERIOD_S * 1000.0))) / 1000.0


static func start(target: Control, enemy_id: String = "") -> Tween:
	anchor(target)
	var previous: Variant = target.get_meta("idle_breath_tween") if target.has_meta("idle_breath_tween") else null
	if previous is Tween and previous.is_valid():
		previous.kill()
	var phase := phase_for_id(enemy_id)
	target.set_meta("idle_breath_phase", phase)
	target.set_meta("idle_breath_enemy_id", enemy_id)
	var tween := target.create_tween().set_loops()
	tween.tween_method(_apply.bind(target, phase), 0.0, PERIOD_S, PERIOD_S)
	target.set_meta("idle_breath_tween", tween)
	_apply(0.0, target, phase)
	return tween


static func set_hit_response(target: Control, active: bool) -> void:
	# Таймеры сцены и ввод продолжают работать: пропускаются только записи scale дыхания.
	target.set_meta("enemy_fx_response_active", active)


static func _apply(elapsed: float, target: Control, phase: float) -> void:
	if not is_instance_valid(target):
		return
	if target.has_meta("enemy_fx_response_active") and bool(target.get_meta("enemy_fx_response_active")):
		return
	var angle := TAU * fposmod(elapsed + phase, PERIOD_S) / PERIOD_S
	var weight := (sin(angle - PI * 0.5) + 1.0) * 0.5
	target.scale = Vector2.ONE.lerp(STRETCH, weight)


## Точка опоры — середина нижнего края, чтобы ноги стояли на месте.
static func anchor(target: Control) -> void:
	target.pivot_offset = Vector2(target.size.x * 0.5, target.size.y)
