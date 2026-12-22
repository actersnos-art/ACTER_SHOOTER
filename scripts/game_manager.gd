extends Node

var score := 0
var targets_remaining := 0

func _ready() -> void:
    await get_tree().process_frame
    targets_remaining = get_tree().get_nodes_in_group("practice_targets").size()
