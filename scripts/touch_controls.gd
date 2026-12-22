extends Control

var move_id := -1
var fire_id := -1
var origin := Vector2.ZERO
var stick := Vector2.ZERO
var actions := ["move_left", "move_right", "move_forward", "move_back"]

func _ready() -> void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    mouse_filter = Control.MOUSE_FILTER_IGNORE
    process_mode = Node.PROCESS_MODE_ALWAYS
    hide()

func _input(event: InputEvent) -> void:
    if not visible or get_tree().paused:
        return
    if event is InputEventScreenTouch:
        var extent := get_viewport_rect().size
        if event.pressed:
            if event.position.x < extent.x * 0.4 and event.position.y > extent.y * 0.55 and move_id == -1:
                move_id = event.index
                origin = event.position
                stick = Vector2.ZERO
                queue_redraw()
                get_viewport().set_input_as_handled()
            elif event.position.x > extent.x * 0.8 and event.position.y > extent.y * 0.78 and fire_id == -1:
                fire_id = event.index
                Input.action_press("fire_game")
                queue_redraw()
                get_viewport().set_input_as_handled()
        else:
            if event.index == move_id:
                _release_move()
                get_viewport().set_input_as_handled()
            elif event.index == fire_id:
                fire_id = -1
                Input.action_release("fire_game")
                queue_redraw()
                get_viewport().set_input_as_handled()
    elif event is InputEventScreenDrag and event.index == move_id:
        stick = (event.position - origin).limit_length(55.0)
        var axis := stick / 55.0
        for action in actions:
            Input.action_release(action)
        if axis.x < -0.15:
            Input.action_press("move_left", -axis.x)
        if axis.x > 0.15:
            Input.action_press("move_right", axis.x)
        if axis.y < -0.15:
            Input.action_press("move_forward", -axis.y)
        if axis.y > 0.15:
            Input.action_press("move_back", axis.y)
        queue_redraw()
        get_viewport().set_input_as_handled()

func _release_move() -> void:
    move_id = -1
    stick = Vector2.ZERO
    for action in actions:
        Input.action_release(action)
    queue_redraw()

func release_controls() -> void:
    _release_move()
    fire_id = -1
    Input.action_release("fire_game")
    queue_redraw()

func _draw() -> void:
    var base := origin if move_id != -1 else Vector2(90, size.y - 90)
    draw_circle(base, 55, Color(0.7, 0.85, 1, 0.22))
    draw_circle(base + stick, 22, Color(0.8, 0.9, 1, 0.55))
    var fire := Vector2(size.x - 80, size.y - 75)
    draw_circle(fire, 42, Color(1, 0.55, 0.3, 0.65 if fire_id != -1 else 0.35))
    draw_string(ThemeDB.fallback_font, fire + Vector2(-30, 5), "Действие", HORIZONTAL_ALIGNMENT_LEFT, -1, 14)