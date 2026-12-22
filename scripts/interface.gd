extends CanvasLayer

var overlay: ColorRect
var column: VBoxContainer
var state := "menu"
var settings := ConfigFile.new()
var sensitivity := 1.0
var low_quality := false
var touch_controls: Control
var pause_button: Button

func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    layer = 10
    settings.load("user://settings.cfg")
    sensitivity = float(settings.get_value("controls", "sensitivity", 1.0))
    low_quality = bool(settings.get_value("graphics", "low", OS.has_feature("mobile")))
    _apply_settings()
    touch_controls = preload("res://scripts/touch_controls.gd").new()
    add_child(touch_controls)
    overlay = ColorRect.new()
    overlay.color = Color(0.035, 0.065, 0.09, 0.93)
    overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(overlay)
    var center := CenterContainer.new()
    center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    overlay.add_child(center)
    var panel := PanelContainer.new()
    panel.custom_minimum_size.x = 340
    center.add_child(panel)
    var margin := MarginContainer.new()
    for side in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
        margin.add_theme_constant_override(side, 24)
    panel.add_child(margin)
    column = VBoxContainer.new()
    column.add_theme_constant_override("separation", 12)
    margin.add_child(column)
    pause_button = Button.new()
    pause_button.text = "Ⅱ"
    pause_button.custom_minimum_size = Vector2(60, 52)
    add_child(pause_button)
    pause_button.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
    pause_button.offset_left = -76
    pause_button.offset_top = 12
    pause_button.offset_right = -12
    pause_button.offset_bottom = 64
    pause_button.pressed.connect(_show_pause)
    _show_menu()

func _input(event: InputEvent) -> void:
    if event is InputEventKey and event.keycode == KEY_ESCAPE and event.pressed and not event.echo:
        if state == "playing":
            _show_pause()
        elif state == "pause":
            _play()
        elif state == "settings":
            _return_from_settings()
        get_viewport().set_input_as_handled()

func _clear() -> void:
    for child in column.get_children():
        column.remove_child(child)
        child.queue_free()

func _title(text: String) -> void:
    var label := Label.new()
    label.text = text
    label.add_theme_font_size_override("font_size", 26)
    column.add_child(label)

func _button(text: String, callback: Callable) -> void:
    var button := Button.new()
    button.text = text
    button.custom_minimum_size.y = 44
    button.pressed.connect(callback)
    column.add_child(button)

func _modal(next: String) -> void:
    state = next
    pause_button.hide()
    get_tree().paused = true
    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    overlay.show()
    touch_controls.hide()
    touch_controls.call("release_controls")
    get_parent().get_node("HUD").hide()
    _clear()

func _show_menu() -> void:
    _modal("menu")
    _title("ACTER SHOOTER")
    _button("Начать", _play)
    _button("Настройки", _show_settings.bind("menu"))
    _button("Выход", _quit)

func _show_pause() -> void:
    _modal("pause")
    _title("Пауза")
    _button("Продолжить", _play)
    _button("Настройки", _show_settings.bind("pause"))
    _button("Начать заново", _restart)
    _button("Главное меню", _restart)

var settings_origin := "menu"

func _show_settings(origin: String) -> void:
    settings_origin = origin
    _modal("settings")
    _title("Настройки")
    var label := Label.new()
    label.text = "Чувствительность"
    column.add_child(label)
    var slider := HSlider.new()
    slider.min_value = 0.4
    slider.max_value = 2.0
    slider.step = 0.1
    slider.value = sensitivity
    slider.value_changed.connect(_set_sensitivity)
    column.add_child(slider)
    var quality := CheckButton.new()
    quality.text = "Низкое качество"
    quality.button_pressed = low_quality
    quality.toggled.connect(_set_quality)
    column.add_child(quality)
    _button("Назад", _return_from_settings)

func _return_from_settings() -> void:
    if settings_origin == "pause":
        _show_pause()
    else:
        _show_menu()

func _set_sensitivity(value: float) -> void:
    sensitivity = value
    _apply_settings()
    _save()

func _set_quality(value: bool) -> void:
    low_quality = value
    _apply_settings()
    _save()

func _apply_settings() -> void:
    var player = get_parent().get_node("Player")
    player.look_scale = sensitivity
    get_parent().get_node("DirectionalLight3D").shadow_enabled = not low_quality
    get_viewport().scaling_3d_scale = 0.75 if low_quality else 1.0

func _save() -> void:
    settings.set_value("controls", "sensitivity", sensitivity)
    settings.set_value("graphics", "low", low_quality)
    settings.save("user://settings.cfg")

func _play() -> void:
    state = "playing"
    pause_button.visible = OS.has_feature("mobile")
    overlay.hide()
    get_parent().get_node("HUD").show()
    touch_controls.visible = OS.has_feature("mobile")
    get_tree().paused = false
    if not OS.has_feature("mobile"):
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _restart() -> void:
    get_tree().paused = false
    get_tree().reload_current_scene()

func _quit() -> void:
    get_tree().quit()