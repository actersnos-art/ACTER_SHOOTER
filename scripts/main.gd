extends Node3D

var materials: Dictionary = {}

const TARGET_SCENE = preload("res://scenes/Target.tscn")

func _ready() -> void:
    _build_city()
    _spawn_targets()
    var interface = preload("res://scripts/interface.gd").new()
    add_child(interface)

func _build_city() -> void:
    _box("Ground", Vector3(0, -0.25, 0), Vector3(70, 0.5, 70), Color("#687b78"))
    # Stylized low-poly buildings around a broad central street.
    var blocks = [
        [Vector3(-13, 3, -12), Vector3(8, 6, 8), Color("#d68b62")],
        [Vector3(13, 4, -13), Vector3(9, 8, 8), Color("#7796b5")],
        [Vector3(-15, 5, 12), Vector3(7, 10, 9), Color("#d5b86d")],
        [Vector3(15, 3, 13), Vector3(9, 6, 8), Color("#8a80ad")],
        [Vector3(-25, 4, -2), Vector3(7, 8, 12), Color("#bd796e")],
        [Vector3(25, 5, 1), Vector3(7, 10, 12), Color("#6e9e91")]
    ]
    for item in blocks:
        _box("Building", item[0], item[1], item[2])
    # Road markings and simple street props.
    for z in range(-25, 30, 8):
        _box("RoadMark", Vector3(0, 0.02, z), Vector3(0.22, 0.04, 3.2), Color("#f3d77b"), false)
    for x in [-5.0, 5.0]:
        for z in [-18.0, 0.0, 18.0]:
            _box("StreetProp", Vector3(x, 0.8, z), Vector3(0.35, 1.6, 0.35), Color("#344b55"))

func _box(label: String, pos: Vector3, size: Vector3, tint: Color, solid := true) -> void:
    var body := StaticBody3D.new()
    body.name = label
    body.position = pos
    var mesh_instance := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = size
    mesh_instance.mesh = mesh
    if not materials.has(tint):
        var material := StandardMaterial3D.new()
        material.albedo_color = tint
        material.roughness = 0.9
        materials[tint] = material
    mesh_instance.material_override = materials[tint]
    body.add_child(mesh_instance)
    if solid:
        var collision := CollisionShape3D.new()
        var shape := BoxShape3D.new()
        shape.size = size
        collision.shape = shape
        body.add_child(collision)
    $City.add_child(body)

func _spawn_targets() -> void:
    for p in [Vector3(-4, 1.1, -10), Vector3(4, 1.1, -17), Vector3(0, 1.1, -25), Vector3(-8, 1.1, 4)]:
        var target = TARGET_SCENE.instantiate()
        target.position = p
        get_node("Targets").add_child(target)
