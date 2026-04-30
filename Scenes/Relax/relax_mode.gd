extends Control

const TOTAL_SECONDS := 240.0
const CALIBRATION_SECONDS := 120.0
const SUN_INTERVAL := 5.0

@onready var data_source: FocusDataSource = $FocusDataSource
@onready var focus_slider: HSlider = %FocusSlider
@onready var head_slider: HSlider = %HeadSlider
@onready var focus_label: Label = %FocusValue
@onready var head_label: Label = %HeadValue
@onready var time_label: Label = %TimeValue
@onready var phase_label: Label = %PhaseLabel
@onready var instruction_label: Label = %InstructionLabel
@onready var sun_label: Label = %SunValue
@onready var calm_label: Label = %CalmValue
@onready var result_panel: PanelContainer = %ResultPanel
@onready var result_title: Label = %ResultTitle
@onready var result_body: Label = %ResultBody
@onready var sunflower: TextureRect = %Sunflower
@onready var sunflower_glow: ColorRect = %SunflowerGlow
@onready var calming_grass: Control = %CalmingGrass
@onready var logic_vine: Control = %LogicVine
@onready var light_dot: ColorRect = %LightDot
@onready var bird_group: Label = %BirdGroup
@onready var cloud: ColorRect = %Cloud
@onready var blur_overlay: ColorRect = %BlurOverlay
@onready var time_bar: ProgressBar = %TimeBar
@onready var sun_layer: Control = %SunLayer
@onready var next_sun_label: Label = %NextSunValue
@onready var sunflower_progress: ProgressBar = %SunflowerProgress
@onready var grass_progress: ProgressBar = %GrassProgress
@onready var sunflower_status: Label = %SunflowerStatus
@onready var grass_status: Label = %GrassStatus

var elapsed := 0.0
var sun_points := 0
var calm_seconds := 0.0
var nurture_count := 0
var sun_timer := 0.0
var sunflower_ready_seconds := 0.0
var grass_ready_seconds := 0.0
var low_focus_seconds := 0.0
var high_focus_seconds := 0.0
var cloud_response_seconds := 0.0
var phase := "calm_rest"
var finished := false
var sunflower_level := 1
var grass_level := 1
var active_birds := false
var active_cloud := false
var notice_until := 0.0

func _ready() -> void:
	result_panel.visible = false
	bird_group.visible = false
	cloud.visible = false
	blur_overlay.visible = false
	sunflower_glow.visible = false
	focus_slider.value = data_source.focus_value
	head_slider.value = data_source.head_movement
	_update_focus_ui(data_source.focus_value)
	_update_head_ui(data_source.head_movement)
	data_source.focus_changed.connect(_on_focus_changed)
	data_source.head_movement_changed.connect(_on_head_changed)
	focus_slider.value_changed.connect(_on_focus_slider_changed)
	head_slider.value_changed.connect(_on_head_slider_changed)

func _process(delta: float) -> void:
	if finished:
		return

	elapsed += delta
	time_bar.value = elapsed / TOTAL_SECONDS * 100.0
	_update_phase()
	_update_timers(delta)
	_update_scene_motion(delta)
	_update_labels()

	if elapsed >= TOTAL_SECONDS:
		_finish_training()

func _update_phase() -> void:
	if elapsed < 30.0:
		phase = "calm_rest"
		phase_label.text = "阶段一：静息测量"
		_set_default_instruction("保持舒适坐姿，自然呼吸，看向屏幕中心。")
	elif elapsed < 80.0:
		phase = "follow_dot"
		phase_label.text = "阶段一：基础任务校准"
		_set_default_instruction("用视线跟随缓慢移动的光点。")
	elif elapsed < CALIBRATION_SECONDS:
		phase = "transition"
		phase_label.text = "阶段一：游戏状态过渡"
		sunflower_glow.visible = true
		_set_default_instruction("守护开始！请保持专注，让阳光生长。")
	else:
		phase = "training"
		phase_label.text = "阶段二：建设升级"
		sunflower_glow.visible = true
		_set_default_instruction("把专注力保持在平静区间，收集阳光并照料植物。")

func _update_timers(delta: float) -> void:
	var focus := data_source.focus_value
	var head := data_source.head_movement

	if focus >= 30.0 and focus <= 60.0:
		calm_seconds += delta

	if elapsed >= CALIBRATION_SECONDS:
		sun_timer += delta
		if sun_timer >= SUN_INTERVAL:
			sun_timer -= SUN_INTERVAL
			_collect_sun(focus)

		if focus >= 21.0 and focus <= 70.0:
			sunflower_ready_seconds += delta
		else:
			sunflower_ready_seconds = 0.0

		if focus >= 51.0 and focus <= 70.0 and head < 10.0:
			grass_ready_seconds += delta
		else:
			grass_ready_seconds = 0.0

		if sunflower_level == 1 and sun_points >= 25 and sunflower_ready_seconds >= 5.0:
			sun_points -= 25
			sunflower_level = 2
			nurture_count += 1
			sunflower_glow.visible = true
			sunflower.modulate = Color(1.35, 1.15, 0.55, 1.0)
			_spawn_feedback("向日葵升级", sunflower.position + Vector2(110.0, -10.0), Color(1.0, 0.86, 0.22))
			_show_notice("专注向日葵升级了，花瓣正在发光。")

		if grass_level == 1 and sun_points >= 20 and grass_ready_seconds >= 3.0:
			sun_points -= 20
			grass_level = 2
			nurture_count += 1
			calming_grass.set("level", 2)
			logic_vine.visible = true
			logic_vine.set("level", 2)
			_spawn_feedback("静心草升级", calming_grass.position + Vector2(40.0, -30.0), Color(0.48, 1.0, 0.62))
			_show_notice("静心草升级了，继续稳定呼吸。")

	if focus < 30.0:
		low_focus_seconds += delta
	else:
		low_focus_seconds = 0.0
		if active_birds:
			_resolve_birds(true)

	if focus > 70.0:
		high_focus_seconds += delta
	else:
		high_focus_seconds = 0.0

	if low_focus_seconds >= 5.0 and not active_birds:
		active_birds = true
		bird_group.visible = true
		_show_notice("消息鸟群来了，保持头部稳定，不要追着它们看。", 5.0)

	if high_focus_seconds >= 8.0 and not active_cloud:
		active_cloud = true
		cloud_response_seconds = 0.0
		cloud.visible = true
		_show_notice("思维飘云出现了，试着放松，把分数降到 60 以下。", 5.0)

	if active_cloud:
		cloud_response_seconds += delta
		if focus < 60.0:
			_resolve_cloud(true)
		elif cloud_response_seconds >= 5.0:
			_resolve_cloud(false)

func _collect_sun(focus: float) -> void:
	var amount := 1
	if focus >= 30.0 and focus <= 60.0:
		amount = 8
	elif focus >= 21.0 and focus <= 70.0:
		amount = 4
	sun_points += amount
	_spawn_sun(amount)

func _resolve_birds(success: bool) -> void:
	active_birds = false
	low_focus_seconds = 0.0
	bird_group.visible = false
	if success:
		sun_points += 3
		_show_notice("很好，请继续深呼吸保持平静。")

func _resolve_cloud(success: bool) -> void:
	active_cloud = false
	high_focus_seconds = 0.0
	cloud.visible = false
	blur_overlay.visible = not success
	if success:
		_show_notice("放松得很好，飘云已经散开。")
	else:
		_show_notice("云朵停留了一会儿，慢慢把注意力放轻。")
		await get_tree().create_timer(2.0).timeout
		blur_overlay.visible = false

func _set_default_instruction(text: String) -> void:
	if elapsed >= notice_until and not active_birds and not active_cloud:
		instruction_label.text = text

func _show_notice(text: String, duration: float = 3.0) -> void:
	instruction_label.text = text
	notice_until = elapsed + duration

func _update_scene_motion(delta: float) -> void:
	var breathe := 1.0 + sin(elapsed * 2.5) * 0.035
	sunflower.scale = Vector2(breathe, breathe)
	sunflower_glow.scale = Vector2(breathe, breathe)

	if phase == "follow_dot":
		light_dot.visible = true
		light_dot.position = Vector2(920.0 + sin(elapsed * 1.2) * 280.0, 430.0 + cos(elapsed * 0.9) * 110.0)
	elif phase == "transition":
		light_dot.visible = true
		light_dot.position = light_dot.position.lerp(Vector2(930.0, 520.0), delta * 2.0)
	else:
		light_dot.visible = false

	if active_birds:
		bird_group.position.x = fposmod(bird_group.position.x + delta * 110.0, 1980.0)

	if active_cloud:
		cloud.position.x = 720.0 + sin(elapsed * 0.45) * 90.0

func _update_labels() -> void:
	var remaining := maxf(TOTAL_SECONDS - elapsed, 0.0)
	var minutes := floori(remaining / 60.0)
	var seconds := int(remaining) % 60
	time_label.text = "%02d:%02d" % [minutes, seconds]
	sun_label.text = str(sun_points)
	next_sun_label.text = _next_sun_text()
	var calm_ratio := calm_seconds / maxf(elapsed, 1.0) * 100.0
	calm_label.text = "%.0f%%" % calm_ratio
	sunflower_progress.value = minf(sunflower_ready_seconds / 5.0 * 100.0, 100.0)
	grass_progress.value = minf(grass_ready_seconds / 3.0 * 100.0, 100.0)
	sunflower_status.text = _upgrade_text("Lv%d 专注向日葵" % sunflower_level, 25, sunflower_ready_seconds, 5.0, sunflower_level >= 2)
	grass_status.text = _upgrade_text("Lv%d 静心草" % grass_level, 20, grass_ready_seconds, 3.0, grass_level >= 2)

func _next_sun_text() -> String:
	if elapsed < CALIBRATION_SECONDS:
		return "训练阶段开始后生产"
	return "%.1f 秒" % maxf(SUN_INTERVAL - sun_timer, 0.0)

func _upgrade_text(title: String, cost: int, ready_seconds: float, required_seconds: float, upgraded: bool) -> String:
	if upgraded:
		return "%s 已升级" % title
	return "%s：需要 %d 阳光，条件保持 %.1f/%.1f 秒" % [title, cost, minf(ready_seconds, required_seconds), required_seconds]

func _spawn_sun(amount: int) -> void:
	var label := Label.new()
	label.text = "阳光 +%d" % amount
	label.add_theme_font_size_override("font_size", 34)
	label.modulate = Color(1.0, 0.82, 0.14, 1.0)
	label.position = Vector2(860.0 + randf_range(-80.0, 80.0), 360.0 + randf_range(-40.0, 40.0))
	sun_layer.add_child(label)
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(label, "position", label.position + Vector2(0.0, -95.0), 1.2)
	tween.tween_property(label, "modulate:a", 0.0, 1.2)
	tween.finished.connect(label.queue_free)

func _spawn_feedback(text: String, position: Vector2, color: Color) -> void:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", 34)
	label.modulate = color
	label.position = position
	sun_layer.add_child(label)
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(label, "position", position + Vector2(0.0, -80.0), 1.6)
	tween.tween_property(label, "modulate:a", 0.0, 1.6)
	tween.finished.connect(label.queue_free)

func _on_focus_changed(value: float) -> void:
	if not is_equal_approx(focus_slider.value, value):
		focus_slider.value = value
	_update_focus_ui(value)

func _on_head_changed(value: float) -> void:
	if not is_equal_approx(head_slider.value, value):
		head_slider.value = value
	_update_head_ui(value)

func _on_focus_slider_changed(value: float) -> void:
	data_source.focus_value = value

func _on_head_slider_changed(value: float) -> void:
	data_source.head_movement = value

func _update_focus_ui(value: float) -> void:
	focus_label.text = "%.0f" % value

func _update_head_ui(value: float) -> void:
	head_label.text = "%.1f°" % value

func _finish_training() -> void:
	finished = true
	var calm_ratio := calm_seconds / TOTAL_SECONDS
	var nurture_ratio := minf(float(nurture_count) / 2.0, 1.0)
	var total_score := calm_ratio * 70.0 + nurture_ratio * 30.0
	var grade := "C"
	var reward := "无奖励"
	if total_score >= 80.0:
		grade = "S"
		reward = "3 朵宁静系观赏花卉"
	elif total_score >= 60.0:
		grade = "A"
		reward = "2 朵宁静系观赏花卉"
	elif total_score >= 40.0:
		grade = "B"
		reward = "1 朵宁静系观赏花卉"

	result_title.text = "%s 级训练完成" % grade
	result_body.text = "总分：%.0f\n平静时长：%.0f%%\n培育次数：%d\n获得奖励：%s" % [total_score, calm_ratio * 100.0, nurture_count, reward]
	result_panel.visible = true

func _on_restart_pressed() -> void:
	get_tree().reload_current_scene()

func _on_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/UI/main_menu.tscn")

func _on_skip_to_training_pressed() -> void:
	elapsed = CALIBRATION_SECONDS
	sun_timer = 0.0
	_update_phase()
