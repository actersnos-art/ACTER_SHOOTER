extends StaticBody3D

var hits_left := 3

func _ready() -> void:
    add_to_group("practice_targets")
    var material := StandardMaterial3D.new()
    material.albedo_color = Color("#ef8c58")
    material.roughness = 0.75
    $MeshInstance3D.material_override = material

func take_hit() -> void:
    hits_left -= 1
    if hits_left <= 0:
        queue_free()
        get_tree().call_group("hud", "target_removed")
    else:
        var mat := StandardMaterial3D.new()
        mat.albedo_color = Color("#e9c46a")
        $MeshInstance3D.material_override = mat
