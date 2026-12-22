extends CharacterBody3D

var look_scale := 1.0
@export var speed := 6.0
@export var jump_velocity := 4.5
@export var mouse_sensitivity := 0.0022
@export var touch_look_sensitivity := 0.006
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var look_touch_id := -1
var last_touch := Vector2.ZERO
var health := 100
var score := 0

@onready var head: Node3D = $Head
@onready var camera: Camera3D = $Head/Camera3D
@onready var ray: RayCast3D = $Head/Camera3D/RayCast3D


func _unhandled_input(event: InputEvent) -> void:
    if not OS.has_feature("mobile") and event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        rotate_y(-event.relative.x * mouse_sensitivity * look_scale)
        head.rotate_x(-event.relative.y * mouse_sensitivity * look_scale)
        head.rotation.x = clamp(head.rotation.x, deg_to_rad(-80), deg_to_rad(80))
    # On touchscreen, drag the right half of the screen to look around.
    if event is InputEventScreenTouch:
        if event.pressed and event.position.x > get_viewport().get_visible_rect().size.x * 0.42 and event.position.y < get_viewport().get_visible_rect().size.y * 0.78:
            look_touch_id = event.index
            last_touch = event.position
        elif not event.pressed and event.index == look_touch_id:
            look_touch_id = -1
    if event is InputEventScreenDrag and event.index == look_touch_id:
        var delta = event.position - last_touch
        rotate_y(-delta.x * touch_look_sensitivity * look_scale)
        head.rotate_x(-delta.y * touch_look_sensitivity * look_scale)
        head.rotation.x = clamp(head.rotation.x, deg_to_rad(-80), deg_to_rad(80))
        last_touch = event.position

func _physics_process(delta: float) -> void:
    if Input.is_action_just_pressed("fire_game"):
        fire()
    if not is_on_floor():
        velocity.y -= gravity * delta
    var input_dir := Vector2(
        Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
        Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
    )
    var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
    if direction:
        velocity.x = direction.x * speed
        velocity.z = direction.z * speed
    else:
        velocity.x = move_toward(velocity.x, 0, speed)
        velocity.z = move_toward(velocity.z, 0, speed)
    move_and_slide()

func fire() -> void:
    ray.force_raycast_update()
    if ray.is_colliding():
        var hit = ray.get_collider()
        if hit and hit.has_method("take_hit"):
            hit.take_hit()
            score += 10
            get_tree().call_group("hud", "set_score", score)
