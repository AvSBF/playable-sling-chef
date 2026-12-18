extends Control

@export var store_url := ""

const GAME_DURATION := 20.0
const MIN_ENDCARD_TIME := 15.0
const FLIGHT_GRAVITY := 1274.0
const FLIGHT_POWER := 3.6
const MIN_PULL_LENGTH := 80.0
const MAX_PULL_LENGTH := 420.0
const PROJECTILE_OFFSET := Vector2(435.0, 335.0)
const CHEF_TOUCH_RADIUS := 260.0
const ATTENTION_DURATION := 3.0
const IDLE_END_CARD_TIME := 25.0

const TEXT := {
	"en": {"hint": "Swipe back and release", "combo": "COMBO ×%d", "cta": "INSTALL", "sub": "Free to play", "more_games": "MORE GAMES"},
	"ru": {"hint": "Потяни назад и отпусти", "combo": "КОМБО ×%d", "cta": "УСТАНОВИТЬ", "sub": "Бесплатно", "more_games": "БОЛЬШЕ ИГР"},
	"pt": {"hint": "Puxe e solte", "combo": "COMBO ×%d", "cta": "INSTALAR", "sub": "Grátis", "more_games": "MAIS JOGOS"},
}

@onready var launcher: Control = $Gameplay/Launcher
@onready var chef: TextureRect = $Gameplay/Launcher/Chef
@onready var projectile_body: RigidBody2D = $Gameplay/ProjectileBody
@onready var target: Control = $Gameplay/Target
@onready var target_ring: TextureRect = $Gameplay/Target/Ring
@onready var bowl: TextureRect = $Gameplay/Target/Bowl
@onready var hit_flash: TextureRect = $Gameplay/Target/HitFlash
@onready var aim_guide: Control = $Gameplay/AimGuide
@onready var static_trajectory: TextureRect = $Gameplay/AimGuide/Trajectory
@onready var trajectory_line: Line2D = $Gameplay/AimGuide/TrajectoryLine
@onready var hint_hand: TextureRect = $Gameplay/AimGuide/HintHand
@onready var hint_arrow: TextureRect = $Gameplay/AimGuide/HintArrow
@onready var hint_text: Label = $Gameplay/AimGuide/HintText
@onready var score_value: Label = $HUD/Score/Value
@onready var timer_value: Label = $HUD/Timer/Value
@onready var combo: Control = $HUD/Combo
@onready var combo_text: Label = $HUD/Combo/Text
@onready var combo_star_first: TextureRect = $HUD/Combo/Stars/First
@onready var combo_star_second: TextureRect = $HUD/Combo/Stars/Second
@onready var combo_star_third: TextureRect = $HUD/Combo/Stars/Third
@onready var cta: Control = $CTA
@onready var cta_text: Label = $CTA/Text
@onready var mute: Control = $Mute
@onready var mute_label: Label = $Mute/Label
@onready var pull_sfx: AudioStreamPlayer = $Audio/Pull
@onready var launch_sfx: AudioStreamPlayer = $Audio/Launch
@onready var hit_sfx: AudioStreamPlayer = $Audio/Hit
@onready var miss_sfx: AudioStreamPlayer = $Audio/Miss
@onready var combo_sfx: AudioStreamPlayer = $Audio/Combo
@onready var end_card_sfx: AudioStreamPlayer = $Audio/EndCard
@onready var jar_teal: TextureRect = $Environment/TopShelf/JarTeal
@onready var jar_yellow: TextureRect = $Environment/TopShelf/JarYellow
@onready var jar_tomato: TextureRect = $Environment/TopShelf/JarTomato
@onready var jar_dark_teal: TextureRect = $Environment/TopShelf/JarDarkTeal
@onready var steam_left: TextureRect = $Environment/SteamLeft
@onready var steam_right: TextureRect = $Environment/SteamRight
@onready var end_card: Control = $EndCard
@onready var end_card_background: TextureRect = $EndCard/Background
@onready var end_card_decor_left: TextureRect = $EndCard/DecorationLeft
@onready var end_card_decor_right: TextureRect = $EndCard/DecorationRight
@onready var end_card_content: Control = $EndCard/Content
@onready var end_card_cta: Control = $EndCard/Content/InstallCTA
@onready var end_card_cta_text: Label = $EndCard/Content/InstallCTA/Text
@onready var end_card_subtitle: Label = $EndCard/Content/Copy/Subtitle
@onready var more_games_text: Label = $EndCard/Content/MoreGamesCTA/Text
@onready var more_games_cta: Control = $EndCard/Content/MoreGamesCTA

var launcher_home := Vector2.ZERO
var target_positions := [Vector2(1380.0, 470.0), Vector2(1470.0, 370.0), Vector2(1300.0, 430.0)]
var language := "en"
var is_dragging := false
var is_flying := false
var game_started := false
var finish_pending := false
var game_finished := false
var elapsed := 0.0
var idle_time := 0.0
var ambient_time := 0.0
var hits := 0
var misses := 0
var combo_streak := 0
var score := 0
var pull_vector := Vector2.ZERO
var drag_start_screen := Vector2.ZERO
var target_swap_delay := 0.0
var jar_teal_base := Vector2.ZERO
var jar_yellow_base := Vector2.ZERO
var jar_tomato_base := Vector2.ZERO
var jar_dark_teal_base := Vector2.ZERO
var steam_left_base := Vector2.ZERO
var steam_right_base := Vector2.ZERO
var bowl_base := Vector2.ZERO
var hint_hand_base := Vector2.ZERO
var hint_arrow_base := Vector2.ZERO
var end_card_content_base := Vector2.ZERO
var end_card_decor_left_base := Vector2.ZERO
var end_card_decor_right_base := Vector2.ZERO
var attention_active := true
var chef_base_position := Vector2.ZERO
var chef_base_rotation := 0.0
var audio_enabled := true

func _ready() -> void:
	launcher_home = launcher.position
	jar_teal_base = jar_teal.position
	jar_yellow_base = jar_yellow.position
	jar_tomato_base = jar_tomato.position
	jar_dark_teal_base = jar_dark_teal.position
	steam_left_base = steam_left.position
	steam_right_base = steam_right.position
	bowl_base = bowl.position
	hint_hand_base = hint_hand.position
	hint_arrow_base = hint_arrow.position
	end_card_content_base = end_card_content.position
	end_card_decor_left_base = end_card_decor_left.position
	end_card_decor_right_base = end_card_decor_right.position
	target_ring.pivot_offset = target_ring.size * 0.5
	bowl.pivot_offset = bowl.size * 0.5
	hit_flash.pivot_offset = hit_flash.size * 0.5
	for star in [combo_star_first, combo_star_second, combo_star_third]:
		star.pivot_offset = star.size * 0.5
	launcher.pivot_offset = launcher.size * 0.5
	target.pivot_offset = target.size * 0.5
	static_trajectory.pivot_offset = Vector2(20.0, 400.0)
	cta.pivot_offset = cta.size * 0.5
	end_card_content.pivot_offset = end_card_content.size * 0.5
	end_card_cta.pivot_offset = end_card_cta.size * 0.5
	language = _language_key(OS.get_locale())
	_apply_text()
	_reset_round_visuals()

func _process(delta: float) -> void:
	ambient_time += delta
	if attention_active:
		idle_time += delta
		_animate_attention()
		if idle_time >= ATTENTION_DURATION:
			_show_interaction_hint()
	elif game_finished:
		_animate_end_card()

	if game_finished:
		return

	if not game_started and ambient_time >= IDLE_END_CARD_TIME and not is_dragging:
		_show_end_card()
		return

	if game_started:
		elapsed += delta
		_update_timer()
		if elapsed >= GAME_DURATION and not is_dragging and not is_flying:
			_show_end_card()
		elif finish_pending and elapsed >= MIN_ENDCARD_TIME and not is_dragging and not is_flying:
			_show_end_card()

	if target_swap_delay > 0.0:
		target_swap_delay -= delta
		if target_swap_delay <= 0.0:
			_advance_target()

	if is_flying:
		_check_projectile_bounds()

func _input(event: InputEvent) -> void:
	if _is_cta_press(event, mute):
		_toggle_mute()
		return

	if game_finished:
		if _is_cta_press(event, end_card_cta) or _is_cta_press(event, more_games_cta):
			_open_store()
		return

	if _is_cta_press(event, cta):
		_open_store()
		return

	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed and not finish_pending and not is_flying and target_swap_delay <= 0.0 and _can_start_drag(event.position):
			_start_drag(event.position)
		elif not event.pressed and is_dragging:
			_release_drag()
	elif event is InputEventMouseMotion and is_dragging:
		_update_drag(event.position)
	elif event is InputEventScreenTouch:
		if event.pressed and not finish_pending and not is_flying and target_swap_delay <= 0.0 and _can_start_drag(event.position):
			_start_drag(event.position)
		elif not event.pressed and is_dragging:
			_release_drag()
	elif event is InputEventScreenDrag and is_dragging:
		_update_drag(event.position)

func _can_start_drag(screen_position: Vector2) -> bool:
	return screen_position.distance_to(launcher.get_global_rect().get_center()) <= CHEF_TOUCH_RADIUS

func _start_drag(screen_position: Vector2) -> void:
	game_started = true
	attention_active = false
	_stop_attention_animations()
	is_dragging = true
	drag_start_screen = screen_position
	_play_sfx(pull_sfx)
	static_trajectory.hide()
	trajectory_line.show()
	_update_drag(screen_position)

func _update_drag(screen_position: Vector2) -> void:
	var touch_pull := drag_start_screen - screen_position
	pull_vector = touch_pull.limit_length(MAX_PULL_LENGTH)
	if pull_vector.x < 0.0:
		pull_vector.x = 0.0

	launcher.position = launcher_home - pull_vector * 0.18
	_park_projectile(true)
	_draw_trajectory(projectile_body.global_position, pull_vector * FLIGHT_POWER)

func _release_drag() -> void:
	is_dragging = false
	trajectory_line.hide()
	if pull_vector.length() < MIN_PULL_LENGTH or pull_vector.x < 40.0:
		static_trajectory.show()
		_reset_launcher()
		return

	static_trajectory.hide()
	is_flying = true
	_reset_launcher(true)
	projectile_body.freeze = false
	projectile_body.sleeping = false
	projectile_body.linear_velocity = pull_vector * FLIGHT_POWER
	projectile_body.angular_velocity = 8.0
	_play_sfx(launch_sfx)

func _on_score_zone_body_entered(body: Node2D) -> void:
	if is_flying and body == projectile_body:
		is_flying = false
		call_deferred("_register_hit")

func _check_projectile_bounds() -> void:
	var projectile_position := projectile_body.global_position
	if projectile_position.x < -100.0 or projectile_position.x > 2020.0 or projectile_position.y > 1180.0:
		_register_miss()

func _register_hit() -> void:
	hits += 1
	combo_streak += 1
	score += combo_streak * 100
	_park_projectile(false)
	_update_hud()
	_play_sfx(hit_sfx)
	if combo_streak >= 2:
		_play_sfx(combo_sfx)
	_play_hit_feedback()

	if hits >= target_positions.size():
		finish_pending = true
	else:
		target_swap_delay = 0.5

func _register_miss() -> void:
	is_flying = false
	misses += 1
	combo_streak = 0
	_update_hud()
	_play_sfx(miss_sfx)
	_park_projectile(true)
	static_trajectory.show()
	if misses >= 3:
		finish_pending = true

func _advance_target() -> void:
	target.position = target_positions[hits]
	_park_projectile(true)

func _play_hit_feedback() -> void:
	hit_flash.show()
	hit_flash.modulate.a = 0.9
	hit_flash.scale = Vector2.ONE
	var bowl_tween := create_tween()
	bowl_tween.tween_property(bowl, "scale", Vector2(1.15, 1.15), 0.1)
	bowl_tween.tween_property(bowl, "scale", Vector2.ONE, 0.1)
	var flash_tween := create_tween()
	flash_tween.parallel().tween_property(hit_flash, "modulate:a", 0.0, 0.24)
	flash_tween.parallel().tween_property(hit_flash, "scale", Vector2(1.8, 1.8), 0.24)
	flash_tween.tween_callback(hit_flash.hide)
	var filled_star := _combo_star_for(combo_streak)
	filled_star.scale = Vector2.ONE
	var star_tween := create_tween()
	star_tween.tween_property(filled_star, "scale", Vector2(1.25, 1.25), 0.12)
	star_tween.tween_property(filled_star, "scale", Vector2.ONE, 0.12)

func _draw_trajectory(origin: Vector2, velocity: Vector2) -> void:
	var points := PackedVector2Array()
	var point := origin
	var speed := velocity
	for step in 16:
		points.append(point - aim_guide.global_position)
		point += speed * 0.05
		speed.y += FLIGHT_GRAVITY * 0.05
	trajectory_line.points = points

func _park_projectile(is_visible: bool) -> void:
	projectile_body.freeze = true
	projectile_body.sleeping = true
	projectile_body.linear_velocity = Vector2.ZERO
	projectile_body.angular_velocity = 0.0
	projectile_body.rotation = 0.0
	projectile_body.position = launcher.position + PROJECTILE_OFFSET
	projectile_body.visible = is_visible

func _reset_launcher(animated := false) -> void:
	if animated:
		var tween := create_tween()
		tween.tween_property(launcher, "position", launcher_home, 0.18)
	else:
		launcher.position = launcher_home

func _show_interaction_hint() -> void:
	hint_hand.show()
	hint_arrow.show()
	hint_text.show()
	hint_hand.scale = Vector2.ONE * (1.0 + sin(ambient_time * 5.0) * 0.08)
	hint_arrow.modulate.a = 0.7 + sin(ambient_time * 5.0) * 0.3

func _animate_attention() -> void:
	launcher.position = launcher_home + Vector2(sin(ambient_time * 1.8) * 10.0, cos(ambient_time * 2.1) * 4.0)
	launcher.rotation = sin(ambient_time * 1.8) * 0.035
	target.position = target_positions[0] + Vector2(sin(ambient_time * 1.5) * 12.0, cos(ambient_time * 1.9) * 6.0)
	target.scale = Vector2.ONE * (1.0 + sin(ambient_time * 2.0) * 0.025)
	static_trajectory.rotation = sin(ambient_time * 2.2) * 0.04
	static_trajectory.scale = Vector2.ONE * (1.0 + sin(ambient_time * 2.8) * 0.025)
	static_trajectory.modulate.a = 0.72 + sin(ambient_time * 2.8) * 0.13

func _stop_attention_animations() -> void:
	launcher.position = launcher_home
	launcher.rotation = 0.0
	target.position = target_positions[hits]
	target.scale = Vector2.ONE
	static_trajectory.rotation = 0.0
	static_trajectory.scale = Vector2.ONE
	static_trajectory.modulate.a = 1.0
	hint_hand.hide()
	hint_arrow.hide()
	hint_text.hide()

func _animate_end_card() -> void:
	end_card_background.modulate.a = 0.94 + sin(ambient_time * 1.4) * 0.06
	end_card_decor_left.position = end_card_decor_left_base + Vector2(sin(ambient_time * 0.9) * 18.0, cos(ambient_time * 1.1) * 12.0)
	end_card_decor_right.position = end_card_decor_right_base + Vector2(sin(ambient_time * 1.1 + 2.0) * 16.0, cos(ambient_time * 0.8) * 14.0)
	end_card_decor_left.rotation = sin(ambient_time * 0.8) * 0.08
	end_card_decor_right.rotation = sin(ambient_time * 0.9 + 1.0) * -0.08
	end_card_cta.scale = Vector2.ONE * (1.0 + sin(ambient_time * 3.2) * 0.03)

func _update_timer() -> void:
	var seconds_left: int = maxi(0, ceili(GAME_DURATION - elapsed))
	timer_value.text = "0:%02d" % seconds_left

func _update_hud() -> void:
	score_value.text = str(score)
	combo.show()
	combo_text.text = TEXT[language]["combo"] % maxi(1, combo_streak)
	_update_combo_stars()

func _update_combo_stars() -> void:
	var stars: Array[TextureRect] = [combo_star_first, combo_star_second, combo_star_third]
	for index in stars.size():
		stars[index].modulate.a = 1.0 if combo_streak > index else 0.22

func _combo_star_for(streak: int) -> TextureRect:
	if streak <= 1:
		return combo_star_first
	if streak == 2:
		return combo_star_second
	return combo_star_third

func _apply_text() -> void:
	hint_text.text = TEXT[language]["hint"]
	cta_text.text = TEXT[language]["cta"]
	end_card_cta_text.text = TEXT[language]["cta"]
	end_card_subtitle.text = TEXT[language]["sub"]
	more_games_text.text = TEXT[language]["more_games"]

func _reset_round_visuals() -> void:
	launcher.position = launcher_home
	target.position = target_positions[0]
	combo.show()
	combo_streak = 0
	_update_combo_stars()
	hit_flash.hide()
	end_card.hide()
	hint_hand.hide()
	hint_arrow.hide()
	hint_text.hide()
	_park_projectile(true)
	_update_hud()
	_update_timer()

func _show_end_card() -> void:
	game_finished = true
	is_dragging = false
	is_flying = false
	aim_guide.hide()
	_park_projectile(false)
	cta.hide()
	end_card.show()
	_play_sfx(end_card_sfx)
	end_card_background.modulate.a = 0.0
	end_card_content.modulate.a = 0.0
	end_card_content.position = end_card_content_base + Vector2(0.0, 32.0)
	end_card_content.scale = Vector2.ONE * 0.82
	end_card_decor_left.modulate.a = 0.0
	end_card_decor_right.modulate.a = 0.0
	var intro_tween := create_tween()
	intro_tween.tween_property(end_card_background, "modulate:a", 1.0, 0.24)
	intro_tween.parallel().tween_property(end_card_content, "modulate:a", 1.0, 0.26)
	intro_tween.parallel().tween_property(end_card_content, "position", end_card_content_base, 0.32)
	intro_tween.parallel().tween_property(end_card_content, "scale", Vector2.ONE, 0.32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	intro_tween.parallel().tween_property(end_card_decor_left, "modulate:a", 1.0, 0.4)
	intro_tween.parallel().tween_property(end_card_decor_right, "modulate:a", 1.0, 0.4)

func _play_sfx(player: AudioStreamPlayer) -> void:
	if not audio_enabled:
		return
	player.play()

func _toggle_mute() -> void:
	audio_enabled = not audio_enabled
	mute_label.text = "♪" if audio_enabled else "×"
	if not audio_enabled:
		for player in [pull_sfx, launch_sfx, hit_sfx, miss_sfx, combo_sfx, end_card_sfx]:
			player.stop()

func _open_store() -> void:
	if store_url.is_empty():
		push_warning("store_url is empty: CTA does nothing in this build.")
		return
	if OS.has_feature("web"):
		# MRAID first: ironSource needs the network click, not a plain window.
		JavaScriptBridge.eval(
			"(function(u){if(window.mraid&&mraid.open){mraid.open(u);}else{window.open(u,'_blank');}})(%s)"
			% JSON.stringify(store_url)
		)
		return
	OS.shell_open(store_url)

func _is_cta_press(event: InputEvent, control: Control) -> bool:
	if event is InputEventMouseButton:
		return event.button_index == MOUSE_BUTTON_LEFT and event.pressed and _is_inside(event.position, control)
	if event is InputEventScreenTouch:
		return event.pressed and _is_inside(event.position, control)
	return false

func _is_inside(screen_position: Vector2, control: Control) -> bool:
	return control.get_global_rect().has_point(screen_position)

func _language_key(locale: String) -> String:
	var normalized := locale.to_lower()
	if normalized.begins_with("ru"):
		return "ru"
	if normalized.begins_with("pt"):
		return "pt"
	return "en"
